"""Normalize, redact and map structured resume profile values."""

import re
import unicodedata
from calendar import monthrange
from collections.abc import Iterable
from datetime import date, timedelta

from pydantic.alias_generators import to_snake

from app.common.constants.resume_parser_constants import (
    IMAGE_ENCODING_NOTICE,
    REVIEW_INVALID_CONTACT,
    REVIEW_PROOF,
    REVIEW_UNSUPPORTED_FIELDS,
)
from app.common.constants.validation_constants import EMAIL_RE, MOBILE_RE
from app.common.util.resume_text_util import resume_compact_key
from app.common.util.text_util import clean_keyword, normalize_phone, scrub
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.schemas.resume.profile import Contact, ResumeProfile
from app.schemas.resume.response import EvidenceItem

_IDENTITY_CLEANUP_WARNINGS = frozenset(
    {REVIEW_INVALID_CONTACT, REVIEW_PROOF, REVIEW_UNSUPPORTED_FIELDS, IMAGE_ENCODING_NOTICE}
)


def normalize_contact_value(contact: Contact) -> str | None:
    if contact.contact_type == 1:
        return normalize_phone(contact.value)
    if contact.contact_type == 2:
        email = clean_keyword(contact.value)
        return email if EMAIL_RE.fullmatch(email) else None
    return (
        contact.value.strip()
        if re.fullmatch(r"[\w.-]{2,64}", contact.value.strip())
        else None
    )


def redact_resume_text(value: str | None, secrets: tuple[str, ...] = ()) -> str | None:
    if value is None:
        return None
    for secret in sorted(set(secrets), key=len, reverse=True):
        if secret:
            value = re.sub(re.escape(secret), "[联系方式]", value, flags=re.IGNORECASE)
    return scrub(value)


def has_candidate_name(profile: ResumeProfile) -> bool:
    return bool((profile.basic.name or "").strip())


def derive_resume_work_duration(
    profile: ResumeProfile, as_of: date, *, preserve_start: bool = False
) -> ResumeProfile:
    """Compute the first work month and whole months in known work intervals."""
    intervals = []
    earliest_month = None
    for work in profile.work:
        start = work.start_date
        if start is None or not 1900 <= start.year <= 2100 or start > as_of:
            continue
        month = start.replace(day=1)
        if earliest_month is None or month < earliest_month:
            earliest_month = month
        end = as_of if work.is_ongoing else work.end_date
        if end is None:
            continue
        if work.end_precision == 1:
            end = end.replace(month=12, day=31)
        elif work.end_precision == 2:
            end = end.replace(day=monthrange(end.year, end.month)[1])
        intervals.append((start, min(end, as_of) + timedelta(days=1)))

    # Use half-open intervals, merging both overlap and uninterrupted employment.
    merged = []
    for start, end in sorted(intervals):
        if merged and start <= merged[-1][1]:
            first, previous_end = merged[-1]
            merged[-1] = (first, max(end, previous_end))
        else:
            merged.append((start, end))

    supplied_month = None
    supplied_year = profile.basic.work_start_year
    if supplied_year is not None and not profile.basic.work_start_year_inferred:
        supplied_month = date(supplied_year, profile.basic.work_start_month or 1, 1)
        if supplied_month > as_of:
            supplied_month = None
    inferred = earliest_month is not None and (
        supplied_month is None or earliest_month < supplied_month
    )
    start_month = earliest_month if inferred else supplied_month
    basic = profile.basic.model_copy(
        update={
            **(
                {}
                if preserve_start
                else {
                    "work_start_year": start_month.year if start_month else None,
                    "work_start_month": start_month.month if start_month else None,
                    "work_start_year_inferred": inferred if start_month else None,
                }
            ),
            "total_work_months": sum(_whole_months(*period) for period in merged)
            if merged
            else None,
        }
    )
    return profile.model_copy(update={"basic": basic})


def _whole_months(start: date, end: date) -> int:
    months = (end.year - start.year) * 12 + end.month - start.month
    anniversary = min(start.day, monthrange(end.year, end.month)[1])
    return months - int(end.day < anniversary)


def profile_has_sufficient_evidence(
    profile: ResumeProfile, evidence: list[EvidenceItem], raw_text: str | None
) -> bool:
    if not has_candidate_name(profile) or not raw_text:
        return False
    body = clean_keyword(raw_text)
    name = resume_compact_key(profile.basic.name)
    has_name = False
    has_support = False
    for item in evidence:
        quote = clean_keyword(item.quote)
        if not quote or quote not in body:
            continue
        tokens = re.findall(r"[\w]+", item.field)
        if not tokens:
            continue
        group, *path = tokens
        if group == "name" or group == "basic" and path == ["name"]:
            has_name |= name in resume_compact_key(quote)
        elif group == "contacts":
            has_support |= _contact_evidence(profile.contacts, path, item.quote)
        elif group in ("work", "education", "projects"):
            has_support |= _experience_evidence(getattr(profile, group), path, quote)
    return has_name and has_support


def _indexed_evidence(items, path):
    if path and path[0].isascii() and path[0].isdecimal() and len(path[0]) <= 3:
        index = int(path[0])
        return (items[index],) if index < len(items) else ()
    return items if not path else ()


def identity_match_profile(
    profile: ResumeProfile,
    evidence: list[EvidenceItem],
    raw_text: str | None,
    warnings: Iterable[str],
) -> tuple[ResumeProfile, bool]:
    """Keep source-backed contacts for lookup and decide if the result may auto-confirm."""
    body = clean_keyword(raw_text)
    name = resume_compact_key(profile.basic.name or "")
    name_proven = False
    covered = set()
    indexed = tuple(enumerate(profile.contacts))
    for item in evidence:
        field, *path = re.findall(r"[\w]+", item.field) or ("",)
        quote = clean_keyword(item.quote)
        if not quote or quote not in body:
            continue
        if name and (field == "name" or field == "basic" and path == ["name"]):
            name_proven |= name in resume_compact_key(quote)
        elif field == "contacts":
            for index, contact in _indexed_evidence(indexed, path):
                if _contact_evidence([contact], [], item.quote):
                    covered.add(index)
    selected = profile.model_copy(
        update={"contacts": [contact for index, contact in indexed if index in covered]}
    )
    verified = normalize_profile_contacts(selected, strict=False)
    eligible = (
        name_proven
        and bool(verified.contacts)
        and all(
            isinstance(warning, str) and warning in _IDENTITY_CLEANUP_WARNINGS
            for warning in warnings
        )
    )
    return verified, eligible


def _contact_evidence(contacts, path, quote: str) -> bool:
    phones = {normalize_phone(match.group()) for match in MOBILE_RE.finditer(quote)}
    emails = {clean_keyword(match.group()) for match in EMAIL_RE.finditer(quote)}
    for item in _indexed_evidence(contacts, path):
        value = normalize_contact_value(item)
        if not value:
            continue
        if item.contact_type == 1 and value in phones:
            return True
        if item.contact_type == 2 and value in emails:
            return True
        if item.contact_type == 3 and re.search(
            rf"(?<![\w.-]){re.escape(value)}(?![\w.-])", quote, re.IGNORECASE
        ):
            return True
    return False


def _experience_evidence(items, path, quote: str) -> bool:
    fields = (
        "school_name",
        "major_name",
        "company_name",
        "position_title",
        "project_name",
    )
    if len(path) > 1:
        fields = tuple(field for field in fields if field == to_snake(path[1]))
    return any(
        value and clean_keyword(value) in quote
        for item in _indexed_evidence(items, path)
        for field in fields
        if (value := getattr(item, field, None))
    )


def detail_profile_fields(row) -> dict:
    omitted = {
        "id",
        "resume_id",
        "sort_no",
        "work_experience_id",
        "is_deleted",
        "created_at",
        "updated_at",
        "created_by",
        "updated_by",
    }
    return {
        key: (str(value) if value is not None and key.endswith("_id") else value)
        for key, value in row.items()
        if key not in omitted
    }


def detail_database_fields(values: dict) -> dict:
    return {
        key: (int(value) if value is not None and key.endswith("_id") else value)
        for key, value in values.items()
    }


def decode_education_flag(value: int | None) -> bool | None:
    return bool(value) if value in (0, 1) else None


def talent_profile_fields(profile: ResumeProfile | None) -> dict:
    education = (
        max(profile.education, key=lambda item: item.education_level or 0, default=None)
        if profile
        else None
    )
    work = (
        max(
            profile.work,
            key=lambda item: (
                bool(item.is_ongoing),
                item.start_date is not None,
                item.start_date,
            ),
            default=None,
        )
        if profile
        else None
    )
    intent = (
        next((item for item in profile.intents if item.is_primary), None)
        if profile
        else None
    )
    basic = profile.basic if profile else None
    return detail_database_fields(
        {
            "name": basic.name if basic else None,
            "gender_code": basic.gender_code if basic else None,
            "birth_year": basic.birth_year if basic else None,
            "birth_month": basic.birth_month if basic else None,
            "current_location": basic.current_location if basic else None,
            "work_start_year": basic.work_start_year if basic else None,
            "graduated_school_id": education.school_id if education else None,
            "graduated_school_name": education.school_name if education else None,
            "highest_degree_name": education.degree_name if education else None,
            "highest_education_level": education.education_level if education else None,
            "latest_company_id": work.company_id if work else None,
            "latest_company_name": work.company_name if work else None,
            "latest_position_title": work.position_title if work else None,
            "latest_job_start_date": work.start_date if work else None,
            "latest_job_start_precision": work.start_precision if work else None,
            "latest_job_end_date": work.end_date if work else None,
            "latest_job_end_precision": work.end_precision if work else None,
            "latest_job_is_ongoing": work.is_ongoing if work else None,
            "expected_title": intent.expected_title if intent else None,
            "expected_city": intent.expected_city if intent else None,
            "salary_text": intent.salary_text if intent else None,
            "salary_min": intent.salary_min if intent else None,
            "salary_max": intent.salary_max if intent else None,
            "salary_currency": intent.salary_currency if intent else None,
            "salary_period": intent.salary_period if intent else None,
            "notice_period_days": intent.notice_period_days if intent else None,
        }
    )


def normalize_profile_contacts(
    profile: ResumeProfile, *, strict: bool
) -> ResumeProfile:
    seen = set()
    contacts = []
    for contact in profile.contacts:
        value = normalize_contact_value(contact)
        if not value:
            if strict:
                raise BusinessError(ErrorCode.INVALID_REQUEST, "请核对联系方式格式")
            continue
        if contact.contact_type == 2:
            local, domain = (
                unicodedata.normalize("NFKC", contact.value).strip().rsplit("@", 1)
            )
            value = f"{local}@{domain.lower()}"
        identity = (contact.contact_type, value)
        if identity not in seen:
            seen.add(identity)
            contacts.append(Contact(contact_type=contact.contact_type, value=value))
    return profile.model_copy(update={"contacts": contacts})
