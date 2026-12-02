"""Resolve current published summaries for an entire directory page at once."""

from sqlalchemy import select, tuple_

from app.common.enums.resume_enums import ResumeStatus
from app.common.enums.talent_enums import ProfileState, TalentState
from app.models.resume import resume
from app.models.talent import talent_profile_supplement, talent_resume
from app.models.talent.profile_versioning import talent_profile_version as edition


def current_editions(connection, rows):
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
    versions = (
        connection.execute(
            select(
                edition.c.talent_id,
                edition.c.profile_version,
                edition.c.source_manifest,
                edition.c.summary["strengths"].label("strengths"),
                edition.c.summary["skills"].label("skills"),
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
    return available
