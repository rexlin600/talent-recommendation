"""Routing for protected source facts; an edit guard is not a Judge decision."""

from sqlalchemy import String, and_, cast, func, select

from app.models.knowledge import CATALOGS
from app.models.knowledge import ops_kb_mapping_occurrence as occurrence
from app.models.resume import resume_archive_state

PROTECTED_REASON = "此来源受人工编辑保护，不自动归一，请核对后处理"
_EMPTY_PROTECTION = (None, "null", "{}", {})


def has_manual_edit_protection(value):
    """Driver rows may expose JSON as either a mapping or its SQL text."""
    return value not in _EMPTY_PROTECTION


def automatic_mention():
    """A sibling can publish the draft while its exact occurrence is still pending.

    Catalog-only human decisions retain their separate, explicit binding step.
    """
    o = occurrence.c
    skill = CATALOGS["skill"].table.c
    return and_(
        o.review_id.is_(None),
        o.source_hash.is_not(None),
        o.reference.is_(None),
        o.mapping_method.is_distinct_from("manual"),
        o.decision_source.is_distinct_from("manual"),
        select(skill.id)
        .where(
            skill.concept_code == func.substr(o.path, 9),
            (skill.state == 3)
            | and_(
                skill.state == 1,
                skill.updated_by == "kb-judge",
                skill.concept_name == o.original,
            ),
            skill.is_deleted == 0,
        )
        .correlate(occurrence)
        .exists(),
    )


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
            func.coalesce(
                cast(archive.c.manual_profile_protection, String), "null"
            ).not_in(("null", "{}")),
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
