"""Bridge the four-level résumé UI and the finer-grained evidence scale."""

from sqlalchemy import case, func


def skill_archive_code(evidence_level: int) -> int:
    return (0, 1, 2, 2, 3, 3)[evidence_level]


def skill_evidence_code(archive_level: int) -> int:
    # A manual claim of familiarity never promotes to a stronger legacy level.
    return (0, 1, 2, 4)[archive_level]


def proficiency_evidence(columns):
    return func.coalesce(
        columns.source_proficiency_code,
        case((columns.proficiency_code == 3, 4), else_=columns.proficiency_code),
    ).label("proficiency_code")
