"""Read and write the normalized detail rows that make up a current résumé."""

from collections.abc import Mapping

from sqlalchemy import select, update

from app.common.util.resume_crypto_util import ResumeCrypto
from app.common.util.resume_profile_util import (
    decode_education_flag,
    detail_database_fields,
    detail_profile_fields,
    normalize_contact_value,
)
from app.dao.resume.archive import ResumeDAO
from app.dao.resume.contacts import pack_resume_contacts, unpack_resume_contacts
from app.dao.resume.skill_levels import skill_archive_code, skill_evidence_code
from app.models import resume as model
from app.schemas.common.model import ApiModel
from app.schemas.resume.profile import Award, Certificate, Contact, ResumeProfile

# Projects refer to the row IDs returned when the work section is synchronized.
_COLLECTION_TABLES = {
    "education": model.resume_education,
    "intents": model.resume_intent,
    "work": model.resume_work_experience,
    "projects": model.resume_project_experience,
    "certificates": model.resume_award,
    "awards": model.resume_award,
    "languages": model.resume_language,
    "skills": model.resume_skill,
    "links": model.resume_link,
}
_AWARD_KINDS = {"awards": 1, "certificates": 2}
_EDUCATION_FLAGS = ("is_ongoing", "is_full_time", "is_unified_admission")


def _read_basic(dao: ResumeDAO, row: Mapping, crypto: ResumeCrypto) -> dict:
    resume_id = row["id"]
    entries = dao.details(model.resume_basic, resume_id)
    if not entries:
        return {}

    basic = entries[0]
    evaluation = {
        key: value
        for key, value in (row.get("evaluation_metadata") or {}).items()
        if key != "source_id"
    }
    return {
        "basic": detail_profile_fields(
            {
                key: value
                for key, value in basic.items()
                if key not in {"self_evaluation", "contact_entries"}
            }
        ),
        "evaluation": {**evaluation, "summary": basic["self_evaluation"]},
        "contacts": [
            Contact(
                contact_type=entry["contact_type"],
                value=crypto.decrypt(entry["value_cipher"], b"contact:").decode(),
            )
            for entry in unpack_resume_contacts(basic["contact_entries"], resume_id)
        ],
    }


def _read_detail(section: str, row: Mapping, work_positions: dict[int, int]) -> dict:
    fields = detail_profile_fields(row)
    if section in _AWARD_KINDS:
        if section == "certificates":
            fields["certificate_name"] = fields["award_name"]
            fields["issued_on"] = fields["awarded_on"]
        schema = Certificate if section == "certificates" else Award
        return {key: fields[key] for key in schema.model_fields}
    if section == "skills":
        archive_level = fields["proficiency_code"]
        source_level = fields.pop("source_proficiency_code")
        fields["archive_proficiency_code"] = archive_level
        fields["proficiency_code"] = (
            source_level
            if source_level is not None
            else skill_evidence_code(archive_level)
        )
    elif section == "education":
        for flag in _EDUCATION_FLAGS:
            fields[flag] = decode_education_flag(fields[flag])
    elif section == "projects":
        fields["work_index"] = work_positions.get(row["work_experience_id"])
    return fields


def read_profile(
    dao: ResumeDAO,
    row: Mapping,
    crypto: ResumeCrypto,
    *,
    record_ids: dict[str, list[str]] | None = None,
) -> ResumeProfile | None:
    """Rebuild the profile, using zero-based work positions for project links."""
    resume_id = row["id"]
    payload = _read_basic(dao, row, crypto)
    work = dao.details(model.resume_work_experience, resume_id)
    positions = {entry["id"]: index for index, entry in enumerate(work)}
    for section, table in _COLLECTION_TABLES.items():
        entries = (
            work
            if section == "work"
            else dao.details(table, resume_id, award_kind=_AWARD_KINDS.get(section))
        )
        if record_ids is not None:
            record_ids[section] = [str(entry["id"]) for entry in entries]
        payload[section] = [
            _read_detail(section, entry, positions) for entry in entries
        ]
    return ResumeProfile.model_validate(payload) if any(payload.values()) else None


def _write_basic(
    dao: ResumeDAO,
    resume_id: int,
    profile: ResumeProfile,
    crypto: ResumeCrypto,
    actor: str,
) -> None:
    existing = dao.details(model.resume_basic, resume_id)
    old_contacts = (
        unpack_resume_contacts(existing[0]["contact_entries"], resume_id)
        if existing
        else []
    )
    state = model.resume_archive_state
    sequence = (
        dao.connection.scalar(
            select(state.c.contact_sequence).where(state.c.resume_id == resume_id)
        )
        or 0
    )
    contacts, new_sequence = pack_resume_contacts(
        old_contacts,
        sequence,
        profile.contacts,
        crypto,
        normalize_contact_value,
        resume_id,
    )
    evaluation = profile.evaluation.model_dump(exclude={"summary"}, exclude_none=True)
    has_evaluation = bool(evaluation)
    # The source ID belongs to the archive and must survive profile-only edits.
    source_id = dao.connection.scalar(
        select(state.c.evaluation_metadata["source_id"].as_string()).where(
            state.c.resume_id == resume_id
        )
    )
    if source_id:
        evaluation["source_id"] = source_id
    dao.connection.execute(
        update(state)
        .where(state.c.resume_id == resume_id)
        .values(contact_sequence=new_sequence, evaluation_metadata=evaluation or None)
    )
    basic = detail_database_fields(profile.basic.model_dump(exclude={"reported_age"}))
    basic.update(
        contact_entries=contacts or None, self_evaluation=profile.evaluation.summary
    )
    present = any(value is not None for value in basic.values()) or has_evaluation
    basic["gender_code"] = basic.get("gender_code") or 3
    dao.sync_details(model.resume_basic, resume_id, actor, [basic] if present else [])


def _write_detail(section: str, item: ApiModel, work_ids: list[int]) -> dict:
    fields = detail_database_fields(item.model_dump())
    if section in _AWARD_KINDS:
        fields["perpetual"] = fields["perpetual"] or 0
        if section == "certificates":
            fields["award_name"] = fields.pop("certificate_name")
            fields["awarded_on"] = fields.pop("issued_on")
    elif section == "skills":
        # Keep the finer source scale unless a reviewer changed the archive level.
        archive_level = fields.pop("archive_proficiency_code")
        evidence_level = fields["proficiency_code"]
        previous_archive = skill_archive_code(evidence_level)
        if archive_level is None:
            archive_level = previous_archive
        elif archive_level != previous_archive:
            evidence_level = skill_evidence_code(archive_level)
        fields["proficiency_code"] = archive_level
        fields["source_proficiency_code"] = evidence_level
    elif section == "education":
        for flag in _EDUCATION_FLAGS:
            fields[flag] = 2 if fields[flag] is None else int(fields[flag])
    elif section == "projects":
        index = fields.pop("work_index")
        fields["work_experience_id"] = work_ids[index] if index is not None else None
    return fields


def write_profile_rows(
    dao: ResumeDAO,
    resume_id: int,
    profile: ResumeProfile,
    crypto: ResumeCrypto,
    actor: str,
) -> None:
    """Synchronize all detail rows in the caller's locked résumé transaction."""
    _write_basic(dao, resume_id, profile, crypto, actor)
    work_ids = []
    for section, table in _COLLECTION_TABLES.items():
        entries = [
            _write_detail(section, item, work_ids) for item in getattr(profile, section)
        ]
        row_ids = dao.sync_details(
            table, resume_id, actor, entries, award_kind=_AWARD_KINDS.get(section)
        )
        if section == "work":
            work_ids = row_ids
