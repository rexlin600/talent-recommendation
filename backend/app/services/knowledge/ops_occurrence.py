"""Store the operations lifecycle while old locators keep domain revision fences.

The tables share a stable occurrence ID during the compatible migration. This
module does not replace the source checks or receipt replay in existing writers.
"""

from collections import defaultdict

from sqlalchemy import case, func, or_, select, tuple_
from sqlalchemy.dialects.mysql import insert

from app.models.knowledge import (
    CATALOGS,
)
from app.models.knowledge import (
    audit_kb_mapping_occurrence as locator,
)
from app.models.knowledge import (
    audit_kb_mapping_review as review,
)
from app.models.knowledge import (
    ops_kb_term_occurrence as record,
)

_STATUS = {
    "pending": "pending_auto",
    "manual": "pending_manual",
    "deferred": "pending_manual",
    "mapped": "resolved",
    "ignored": "ignored",
}
_LEGACY_STATUS = {v: k for k, v in _STATUS.items() if k != "deferred"}


def status_for_queries():
    """Expose the established wire status while preferring the operations row."""
    value = case(_LEGACY_STATUS, value=record.c.status, else_=locator.c.status)
    return func.coalesce(value, locator.c.status)


def available_for_queries():
    # During rollout, isolated fixtures or a pre-cutover source may not yet have
    # a projection. A projected, retired record is never resurrected by fallback.
    return or_(record.c.id.is_(None), record.c.is_deleted == 0)


def status_filter(value):
    if value == "manual":
        return status_for_queries().in_(("manual", "deferred"))
    return status_for_queries() == value


def _label_lookup(c, locators):
    by_catalog = defaultdict(set)
    for row in locators:
        if row["reference"] and row["catalog"] in CATALOGS:
            by_catalog[row["catalog"]].add(str(row["reference"]))
    result = {}
    for name, refs in by_catalog.items():
        spec = CATALOGS[name]
        key = spec.table.c[spec.reference]
        if spec.reference == "id":
            refs = {
                int(ref)
                for ref in refs
                if ref.isascii() and ref.isdecimal() and int(ref) < 2**63
            }
        if not refs:
            continue
        for ref, label in c.execute(
            select(key, spec.table.c[spec.label]).where(key.in_(refs))
        ):
            result[name, str(ref)] = label
    return result


def _historic_automatic(c, locators, existing, applied):
    wanted = {
        (row["catalog"], str(row["auto_revision"]), row["id"])
        for row in locators
        if row["auto_revision"]
        and row["review_id"] is None
        and row["id"] not in applied
        and not existing.get(row["id"], {}).get("decision_action")
    }
    if not wanted:
        return {}
    revision = func.json_unquote(func.json_extract(review.c.result, "$.revision"))
    rows = c.execute(
        select(
            review.c.catalog,
            revision,
            review.c.action,
            review.c.decision_source,
            review.c.result,
            review.c.created_at,
        )
        .where(
            review.c.subject_type.in_(("mapping", "catalog")),
            tuple_(review.c.catalog, revision).in_(
                {(cat, revision) for cat, revision, _ in wanted}
            ),
            review.c.action.in_(("create", "bind", "alias", "ignore")),
        )
        .order_by(review.c.id)
    )
    result = {}
    for cat, version, action, origin, receipt, at in rows:
        for item in (receipt or {}).get("items", ()):
            if not str(item).isdecimal():
                continue
            id_ = int(item)
            if (cat, version, id_) in wanted:
                result[id_] = (
                    "bind" if action == "alias" else action,
                    "judge" if origin == "judge" else "direct",
                    action == "alias",
                    at,
                )
    return result


def _decision(row, old_review, applied):
    state, ref = row["status"], row["reference"]
    if applied:
        action, origin, alias, decided_at = applied
        return action, origin, alias, decided_at or row["updated_at"]
    if state not in ("mapped", "ignored") or (state == "mapped" and not ref):
        return None, None, False, None
    method = row["mapping_method"]
    if old_review:
        action = old_review["action"]
        return (
            action if action in ("create", "bind", "ignore") else None,
            "manual",
            bool((old_review["result"] or {}).get("publishAlias")),
            old_review["created_at"],
        )
    if method in ("name", "alias") or (method == "rule" and not row["auto_revision"]):
        return "bind", "direct", False, row["updated_at"]
    # Old automatic decisions did not always store a per-row action pointer.
    # Preserve known channel and target rather than invent historical actions.
    origin = (
        "judge"
        if method == "judge"
        else "direct"
        if method == "rule"
        else method
        if method == "manual"
        else None
    )
    return "ignore" if state == "ignored" else None, origin, False, row["updated_at"]


def sync(
    c,
    *,
    ids=(),
    subjects=(),
    actor="system:kb",
    applied=None,
    active_only=False,
    originals=None,
    inherited=None,
):
    """Mirror only the changed occurrences inside the source/decision transaction."""
    clauses = []
    if ids:
        clauses.append(locator.c.id.in_(ids))
    if subjects:
        clauses.append(
            tuple_(locator.c.subject_type, locator.c.subject_id).in_(subjects)
        )
    if not clauses:
        return 0
    query = select(locator).where(or_(*clauses))
    if active_only:
        query = query.where(locator.c.is_active.is_(True))
    source = c.execute(query).mappings().all()
    if not source:
        return 0
    existing = {
        row["id"]: row
        for row in c.execute(
            select(record).where(record.c.id.in_([r["id"] for r in source]))
        ).mappings()
    }
    ancestors = (
        {
            row["id"]: row
            for row in c.execute(
                select(record).where(record.c.id.in_(set(inherited.values())))
            ).mappings()
        }
        if inherited
        else {}
    )
    review_ids = {row["review_id"] for row in source if row["review_id"] is not None}
    receipts = (
        {
            row["id"]: row
            for row in c.execute(
                select(review).where(review.c.id.in_(review_ids))
            ).mappings()
        }
        if review_ids
        else {}
    )
    labels = _label_lookup(c, source)
    historical = _historic_automatic(c, source, existing, applied or {})
    values = []
    for row in source:
        catalog = CATALOGS.get(row["catalog"])
        if catalog is None:
            continue
        old = existing.get(row["id"])
        receipt = receipts.get(row["review_id"])
        exact = (applied or {}).get(row["id"])
        recovered = exact or historical.get(row["id"])
        action, origin, alias, decided_at = _decision(row, receipt, recovered)
        status = _STATUS[row["status"]]
        ref = (
            str(row["reference"])
            if status == "resolved" and row["reference"] is not None
            else None
        )
        name = labels.get((row["catalog"], ref))
        raw_key = (row["subject_type"], row["subject_id"], row["path"])
        parent = ancestors.get((inherited or {}).get(raw_key))
        if (
            not old
            and exact is None
            and parent
            and status in ("resolved", "ignored")
            and (parent["status"], parent["target_table"], parent["target_ref"])
            == (status, catalog.table.name if ref else None, ref)
        ):
            if parent["decision_action"] is not None:
                action, origin, alias, decided_at = (
                    parent["decision_action"],
                    parent["decision_source"],
                    parent["publish_alias"],
                    parent["decided_at"],
                )
            name = parent["target_name"] or name
        if (
            old
            and exact is None
            and (old["status"], old["target_table"], old["target_ref"])
            == (status, catalog.table.name if ref else None, ref)
        ):
            if old["decision_action"] is not None:
                action, origin, alias, decided_at = (
                    old["decision_action"],
                    old["decision_source"],
                    old["publish_alias"],
                    old["decided_at"],
                )
            name = old["target_name"] or name
        raw = (originals or {}).get(raw_key, {})
        reason = (receipt or {}).get("reason") or row["review_note"]
        payload = {
            "id": row["id"],
            "source_type": row["subject_type"],
            "source_id": row["subject_id"],
            "source_path": row["path"],
            # Legacy locators are already redacted. Never fabricate an unredacted
            # copy or expose source snippets to new audiences during migration.
            "source_text": raw.get("source")
            if raw.get("source") is not None
            else old["source_text"]
            if old
            else row["context"],
            "term_text": raw.get("term")
            if raw.get("term") is not None
            else old["term_text"]
            if old
            else row["original"],
            "term_text_masked": row["original"],
            "catalog": row["catalog"],
            "status": status,
            "status_reason": reason[:512] if reason else None,
            "decision_action": action,
            "decision_source": origin,
            "target_table": catalog.table.name if ref else None,
            "target_ref": ref,
            "target_name": name[:192] if name else None,
            "publish_alias": int(alias),
            "decided_at": decided_at,
            "is_deleted": 0 if row["is_active"] else row["id"],
        }
        if old and all(old[key] == value for key, value in payload.items()):
            continue
        payload.update(
            created_by=actor,
            created_at=row["created_at"],
            updated_by=actor,
            updated_at=row["updated_at"],
        )
        values.append(payload)
    if values:
        stmt = insert(record).values(values)
        c.execute(
            stmt.on_duplicate_key_update(
                **{
                    key: stmt.inserted[key]
                    for key in values[0]
                    if key not in ("id", "created_by", "created_at")
                }
            )
        )
    return len(values)


def backfill(engine, *, batch=400):
    """Idempotent batched replay; keep old locators/receipts for comparison."""
    cursor = 0
    count = 0
    while True:
        with engine.begin() as c:
            ids = list(
                c.scalars(
                    select(locator.c.id)
                    .where(locator.c.id > cursor)
                    .order_by(locator.c.id)
                    .limit(batch)
                    .with_for_update()
                )
            )
            if not ids:
                return count
            count += sync(c, ids=ids, actor="system:kb-backfill")
        cursor = ids[-1]
