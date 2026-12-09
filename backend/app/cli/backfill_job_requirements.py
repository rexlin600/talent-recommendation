"""Backfill the current job portraits during the unified-facet cutover."""

import argparse
import json
from collections import defaultdict
from pathlib import Path

from sqlalchemy import func, inspect, select, update

from app.core.config import Settings
from app.core.database.engine import database_engine
from app.dao.job_portrait import JobPortraitDAO
from app.dao.job_requirements import requirement_uses
from app.models.job_portrait import (
    PORTRAIT_CONDITION_TABLES,
    job_portrait,
    job_portrait_requirement,
    portrait_conditions,
)
from app.schemas.job_portrait import PORTRAIT_KIND_DIMENSIONS, canonical_portrait_tier
from app.services.job.portrait_rules import condition_metadata

_PORTRAIT = job_portrait.c
_ACTIVE_PORTRAITS = (
    _PORTRAIT.change_token.is_not(None),
    _PORTRAIT.is_deleted == 0,
)
_PENDING = (*_ACTIVE_PORTRAITS, _PORTRAIT.facet_version.is_(None))


def _legacy_row(item):
    row = dict(item)
    try:
        row["tier"] = canonical_portrait_tier(row["tier"])
    except KeyError:
        row["tier"] = "tag"
    terms = (row.get("rule") or {}).get("terms", ())
    if row["kind"] not in PORTRAIT_KIND_DIMENSIONS or any(
        term.get("kind") not in PORTRAIT_KIND_DIMENSIONS for term in terms
    ):
        row["unmapped_kind"] = row["kind"]
        row["unmapped_gate"] = row["tier"] == "hard" and row.get("basis") == "explicit"
        row.update(kind="other", rule=None, concept_code=None, certificate_id=None)
    return row


def _batch(connection, last, batch_size, *, pending=_PENDING, lock=False):
    p = _PORTRAIT
    query = (
        select(p.id, p.job_id, p.change_token)
        .where(*pending, p.id > last)
        .order_by(p.id)
        .limit(batch_size)
    )
    portraits = (
        connection.execute(query.with_for_update() if lock else query).mappings().all()
    )
    if not portraits:
        return [], {}
    ids = [row["id"] for row in portraits]
    legacy = portrait_conditions(
        lambda fields: fields.job_profile_id.in_(ids),
        lambda fields: fields.is_deleted == 0,
    ).c
    rows = connection.execute(
        select(legacy).order_by(
            legacy.job_profile_id, legacy.sort_order, legacy.legacy_table, legacy.id
        )
    ).mappings()
    originals = defaultdict(list)
    for row in rows:
        originals[row["job_profile_id"]].append(_legacy_row(row))
    return portraits, originals


def _review_only_gates(profile, conditions):
    for row in conditions:
        if row.get("enabled", True) and (
            row.get("unmapped_gate")
            or condition_metadata(row)["use"] == "qualification"
            and not requirement_uses(row)[0]
        ):
            yield {
                "key": f"{profile['job_id']}:{profile['change_token']}:{row['legacy_table']}:{row['id']}",
                "job_id": profile["job_id"],
                "job_profile_id": profile["id"],
                "kind": row.get("unmapped_kind", row["kind"]),
                "label": row["label"],
            }


def audit_job_requirements(engine, *, batch_size=200):
    """List effective legacy gates that the active facet policy sends to review."""
    if batch_size < 1:
        raise ValueError("batch_size must be positive")
    gates = []
    last = 0
    with engine.connect() as connection:
        schema = inspect(connection)
        columns = {item["name"] for item in schema.get_columns(job_portrait.name)}
        pending = _PENDING if "facet_version" in columns else _ACTIVE_PORTRAITS
        if (
            connection.scalar(
                select(func.count()).select_from(job_portrait).where(*pending)
            )
            == 0
        ):
            return gates
        missing = [
            table.name
            for table in dict.fromkeys(PORTRAIT_CONDITION_TABLES.values())
            if not schema.has_table(table.name)
        ]
        if missing:
            raise RuntimeError(
                f"Legacy job requirement tables are missing: {', '.join(missing)}"
            )
        dao = JobPortraitDAO(connection)
        while True:
            profiles, originals = _batch(connection, last, batch_size, pending=pending)
            if not profiles:
                return gates
            for profile in profiles:
                conditions = dao.prepare_conditions(
                    profile["job_id"], originals[profile["id"]]
                )
                gates.extend(_review_only_gates(profile, conditions))
            last = profiles[-1]["id"]


def _verify_approvals(gates, approved):
    missing = {row["key"] for row in gates} - approved
    if missing:
        raise RuntimeError(
            f"{len(missing)} legacy gates require a reviewed cutover list. Run the job requirement audit first."
        )


def backfill_job_requirements(
    engine, *, actor="facet-migration", batch_size=200, approved_review_only=()
):
    """Migrate each effective token once, in a transaction with its evidence and version."""
    approved = set(approved_review_only)
    reviewed = audit_job_requirements(engine, batch_size=batch_size)
    _verify_approvals(reviewed, approved)
    p, r = _PORTRAIT, job_portrait_requirement.c
    counts = {
        "portraits": 0,
        "legacy_conditions": 0,
        "requirements": 0,
        "filtered_or_merged": 0,
        "review_only_gates": len(reviewed),
    }
    last = 0
    while True:
        with engine.begin() as connection:
            portraits, originals = _batch(connection, last, batch_size, lock=True)
            if not portraits:
                return counts
            dao = JobPortraitDAO(connection)
            for profile in portraits:
                profile_id = profile["id"]
                token = profile["change_token"]
                rows = originals[profile_id]
                conditions = dao.prepare_conditions(profile["job_id"], rows)
                _verify_approvals(_review_only_gates(profile, conditions), approved)
                versions = dao._publish_conditions(
                    profile_id,
                    profile["job_id"],
                    token,
                    conditions,
                    actor,
                    resolve=False,
                )
                connection.execute(
                    update(job_portrait).where(p.id == profile_id).values(**versions)
                )
                migrated = connection.scalar(
                    select(func.count())
                    .select_from(job_portrait_requirement)
                    .where(r.job_profile_id == profile_id, r.portrait_token == token)
                )
                counts["legacy_conditions"] += len(rows)
                counts["requirements"] += migrated
                counts["filtered_or_merged"] += len(rows) - migrated
            counts["portraits"] += len(portraits)
            last = portraits[-1]["id"]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--batch-size", type=int, default=200)
    parser.add_argument(
        "--audit",
        action="store_true",
        help="List legacy gates requiring review without writing",
    )
    parser.add_argument(
        "--approved-review-only",
        type=Path,
        help="JSON array of approved keys from the audit output",
    )
    args = parser.parse_args()
    engine = database_engine(Settings())
    try:
        if args.audit:
            result = audit_job_requirements(engine, batch_size=args.batch_size)
        else:
            approved = (
                json.loads(args.approved_review_only.read_text())
                if args.approved_review_only
                else []
            )
            if not isinstance(approved, list) or any(
                not isinstance(key, str) for key in approved
            ):
                parser.error(
                    "--approved-review-only requires a JSON array of audit keys"
                )
            result = backfill_job_requirements(
                engine, batch_size=args.batch_size, approved_review_only=approved
            )
        print(json.dumps(result, ensure_ascii=False))
    finally:
        engine.dispose()


if __name__ == "__main__":
    main()
