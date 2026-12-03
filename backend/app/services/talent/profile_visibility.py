"""Resolve current published summaries for an entire directory page at once."""

from sqlalchemy import func, literal, select, tuple_, union_all

from app.common.enums.resume_enums import ResumeStatus
from app.common.enums.talent_enums import ProfileState, TalentState
from app.common.util.resume_contact_mask import ResumeContactMask
from app.models.resume import resume
from app.models.talent import talent_profile_supplement, talent_resume
from app.models.talent.profile_versioning import DIMENSION_TABLES
from app.models.talent.profile_versioning import talent_profile_version as edition
from app.services.talent.profile_display import DIMENSION_LABELS, FACET_LIMIT


def _legacy_facets(connection, owners):
    """Read at most two representative labels per dimension for the whole legacy page."""
    facets = {
        owner: {
            key: {"key": key, "label": label, "values": [], "count": 0}
            for key, label in DIMENSION_LABELS.items()
        }
        for owner, _ in owners
    }
    grouped = []
    for key, table in DIMENSION_TABLES.items():
        c = table.c
        label = c.payload["label"].as_string()
        grouped.append(
            select(
                c.talent_id,
                literal(key).label("dimension"),
                label.label("value"),
                func.min(c.item_no).label("first_item"),
                func.count().label("items"),
            )
            .where(tuple_(c.talent_id, c.profile_version).in_(owners))
            .group_by(c.talent_id, label)
        )
    labels = union_all(*grouped).subquery()
    group = [labels.c.talent_id, labels.c.dimension]
    ranked = select(
        *group,
        labels.c.value,
        func.sum(labels.c["items"]).over(partition_by=group).label("total"),
        func.row_number()
        .over(partition_by=group, order_by=labels.c.first_item)
        .label("rank_no"),
    ).subquery()
    mask = ResumeContactMask([])
    for row in connection.execute(
        select(ranked).where(ranked.c.rank_no <= FACET_LIMIT).order_by(ranked.c.rank_no)
    ).mappings():
        facet = facets[row["talent_id"]][row["dimension"]]
        facet["count"] = int(row["total"])
        if row["value"]:
            facet["values"].append(mask.text(row["value"]))
    return {owner: list(items.values()) for owner, items in facets.items()}


def current_editions(connection, rows, *, directory=False):
    candidates = {
        (row["id"], row["profile_version"]): row["primary_resume_id"]
        for row in rows
        if row["state"] == TalentState.ACTIVE
        and row["profile_state"] == ProfileState.AVAILABLE
        and row["primary_resume_id"]
        and row["profile_version"]
    }
    if not candidates:
        return {}
    preview_column = (
        [edition.c.summary["directory"].label("directory")] if directory else []
    )
    versions = (
        connection.execute(
            select(
                edition.c.talent_id,
                edition.c.profile_version,
                edition.c.source_manifest,
                edition.c.summary["strengths"].label("strengths"),
                edition.c.summary["skills"].label("skills"),
                *preview_column,
            ).where(
                tuple_(edition.c.talent_id, edition.c.profile_version).in_(candidates)
            )
        )
        .mappings()
        .all()
    )
    ids = {row["talent_id"] for row in versions}
    if not ids:
        return {}
    link, r = talent_resume.c, resume.c
    live_sources = set(
        connection.execute(
            select(link.talent_id, r.id, r.revision)
            .select_from(talent_resume.join(resume, r.id == link.resume_id))
            .where(
                link.talent_id.in_(ids),
                link.is_deleted == 0,
                r.is_deleted == 0,
                r.confirmed_at.is_not(None),
                r.status != ResumeStatus.INVALID,
            )
        )
    )
    s = talent_profile_supplement.c
    live_adoptions = set(
        connection.execute(
            select(s.talent_id, s.id).where(
                s.talent_id.in_(ids), s.is_deleted == 0, s.revoked_at.is_(None)
            )
        )
    )
    available = {}
    legacy = []
    for version in versions:
        owner = version["talent_id"]
        primary = candidates[owner, version["profile_version"]]
        manifest = version["source_manifest"]
        sources = manifest["sources"]
        if (
            manifest["primary_resume_id"] == primary
            and any(source["resume_id"] == primary for source in sources)
            and all(
                (owner, source["resume_id"], source["revision"]) in live_sources
                for source in sources
            )
            and all(
                (owner, key) in live_adoptions for key in manifest["supplement_ids"]
            )
        ):
            available[owner] = {
                "summary": {
                    "strengths": version["strengths"] or [],
                    "skills": version["skills"] or [],
                }
            }
            if directory:
                if version["directory"] is None:
                    legacy.append((owner, version["profile_version"]))
                else:
                    available[owner]["summary"]["directory"] = version["directory"]
    if legacy:
        for owner, facets in _legacy_facets(connection, legacy).items():
            available[owner]["summary"]["directory"] = {"facets": facets, "risk": None}
    return available
