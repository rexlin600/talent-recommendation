"""Routing for protected source facts; an edit guard is not a Judge decision."""

from sqlalchemy import String, and_, cast, func, select

from app.models.knowledge import ops_kb_mapping_occurrence as occurrence
from app.models.resume import resume_archive_state

PROTECTED_REASON = "此来源受人工编辑保护，不自动归一，请核对后处理"
_EMPTY_PROTECTION = (None, "null", "{}", {})


def has_manual_edit_protection(value):
    """Driver rows may expose JSON as either a mapping or its SQL text."""
    return value not in _EMPTY_PROTECTION


def protected_business_source():
    o = occurrence.c
    archive = resume_archive_state.alias("kb_protected_archive")
    return and_(
        o.subject_type.in_(("resume", "talent")),
        ~o.path.startswith("mention."),
        select(archive.c.resume_id)
        .where(
            archive.c.resume_id == func.coalesce(o.source_resume_id, o.subject_id),
            archive.c.confirmed_at.is_not(None),
            func.coalesce(cast(archive.c.manual_profile_protection, String), "null").not_in(
                ("null", "{}")
            ),
        )
        .correlate(occurrence)
        .exists(),
    )


def is_protected_source(row, document):
    return (
        row["subject_type"] in ("resume", "talent")
        and not row["path"].startswith("mention.")
        and document.get("confirmed_at") is not None
        and has_manual_edit_protection(document.get("manual_profile_protection"))
    )
