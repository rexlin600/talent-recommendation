"""Backfill facet signals from published résumé editions without running a model."""

from argparse import ArgumentParser
from collections import Counter

from sqlalchemy import or_, select, update

from app.common.enums.talent_enums import ProfileState
from app.common.facets import FACET_VERSION, RISK_FACETS
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.dao.talent_construction import lock_talents
from app.dao.talent_profile import freeze_inputs, validate_evidence
from app.dao.talent_search import mark_search_dirty
from app.models.talent import talent, talent_portrait, talent_portrait_finding
from app.services.concepts import current_lexicon_version
from app.services.talent.profile_dimensions import generate_dimensions
from app.services.talent.profile_display import restore_published_semantics
from app.services.talent.profile_facts import backfill_facet_facts
from app.services.talent.profile_findings import summarize
from app.services.talent.profile_occupational_facts import occupational_facts
from app.services.talent.profile_visibility import current_publications


def backfill(connection, *, after=0, limit=100, apply=False, actor="9527"):
    """Operate on one keyset page and return its cursor and observable outcomes."""
    t, p = talent.c, talent_portrait.c
    candidates = (
        connection.execute(
            select(
                t.id,
                t.state,
                t.resume_primary_id.label("primary_resume_id"),
                p.profile_version,
                p.state.label("profile_state"),
            )
            .select_from(talent.join(talent_portrait, p.talent_id == t.id))
            .where(
                t.id > after,
                t.is_deleted == 0,
                p.is_deleted == 0,
                p.state == ProfileState.AVAILABLE,
                or_(p.facet_version.is_(None), p.facet_version < FACET_VERSION),
            )
            .order_by(t.id)
            .limit(limit)
        )
        .mappings()
        .all()
    )
    if not candidates:
        return after, {"ready": 0, "stale": 0, "scanned": 0}
    if apply:
        lock_talents(connection, [row["id"] for row in candidates])
    lexicon = current_lexicon_version(connection)
    publications = current_publications(connection, candidates)
    counts = Counter(ready=0, stale=0, scanned=len(candidates))
    for row in candidates:
        owner = row["id"]
        publication = publications.get(owner)
        if publication is None:
            counts["stale"] += 1
            continue
        manifest = publication["source_manifest"]
        frozen = freeze_inputs(connection, owner, published_manifest=manifest)
        if not frozen or frozen["sources"] != manifest["sources"]:
            counts["stale"] += 1
            continue
        frozen = restore_published_semantics(connection, publication, frozen)
        assessed = publication["assessed_at"]
        dimensions = generate_dimensions(frozen, assessed)
        validate_evidence(frozen, dimensions)
        summary = summarize(frozen, dimensions, assessed)
        occupation = occupational_facts(frozen, dimensions, assessed).model_dump(
            mode="json", by_alias=True, exclude_none=True
        )
        counts["ready"] += 1
        if not apply:
            continue
        profile_id, profile_version = (
            publication["profile_id"],
            publication["profile_version"],
        )
        changed = connection.execute(
            update(talent_portrait)
            .where(
                p.id == profile_id,
                p.profile_version == profile_version,
                or_(p.facet_version.is_(None), p.facet_version < FACET_VERSION),
            )
            .values(
                facet_version=FACET_VERSION,
                lexicon_version=lexicon,
                updated_at=p.updated_at,
            )
        )
        if changed.rowcount != 1:
            raise RuntimeError(f"人才画像在回填时已改变: {owner}")
        backfill_facet_facts(
            connection,
            frozen,
            summary,
            occupation,
            publication,
            profile_id=profile_id,
            profile_version=profile_version,
            lexicon_version=lexicon,
            actor=actor,
        )
        f = talent_portrait_finding.c
        for key, (code, _) in RISK_FACETS.items():
            connection.execute(
                update(talent_portrait_finding)
                .where(
                    f.profile_id == profile_id,
                    ((f.finding_type == 3) & (f.finding_code == key))
                    | ((f.finding_type == 2) & (f.verdict == key)),
                    f.facet_code.is_(None),
                )
                .values(facet_code=code, updated_at=f.updated_at)
            )
        mark_search_dirty(connection, owner)
    return candidates[-1]["id"], dict(counts)


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true", help="保存投影并登记索引刷新")
    parser.add_argument("--after", type=int, default=0, help="从此人才 ID 之后恢复")
    parser.add_argument("--limit", type=int, default=100, help="每批画像数量")
    args = parser.parse_args()
    if args.after < 0 or not 1 <= args.limit <= 1000:
        parser.error("人才 ID 必须为非负整数，每批数量须在 1–1000 之间")
    settings = Settings()
    engine = database_engine(settings)
    cursor = args.after
    total = Counter()
    try:
        while True:
            with engine.begin() as connection:
                cursor, counts = backfill(
                    connection,
                    after=cursor,
                    limit=args.limit,
                    apply=args.apply,
                    actor=settings.resume_actor,
                )
            total.update(counts)
            if counts["scanned"] == 0:
                break
            print({"after": cursor, **counts}, flush=True)
        print({"after": cursor, "totals": dict(total)})
    finally:
        engine.dispose()


if __name__ == "__main__":
    main()
