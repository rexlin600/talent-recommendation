"""Normalize, redact and map structured resume profile values."""

import json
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
from app.common.util.resume_identity_conflict import birth_conflict
from app.common.util.resume_recovery import optional_field_notices
from app.common.util.resume_text_util import resume_compact_key
from app.common.util.text_util import clean_keyword, normalize_phone, scrub
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.schemas.resume.profile import Contact, ResumeProfile
from app.schemas.resume.response import EvidenceItem

_IDENTITY_CLEANUP_WARNINGS = frozenset(
    {
        REVIEW_INVALID_CONTACT,
        REVIEW_PROOF,
        REVIEW_UNSUPPORTED_FIELDS,
        IMAGE_ENCODING_NOTICE,
    }
)
_VIRTUAL_BEFORE = re.compile(r"虚拟(?:号(?:码)?|(?:电话|手机)(?:号码?)?)\s*:?\s*$")
_VIRTUAL_AFTER = re.compile(
    r"(?:[ \t]*|\s*\(\s*|\s+(?=[该此]))[该此为是]?虚拟(?:号|电话|手机)"
)
_WECHAT_BEFORE = re.compile(r"(?:微信号?|wechat)\s*:?\s*$", re.IGNORECASE)
_WECHAT_COPY_AFTER = re.compile(r"[ \t]*\n[^\n]{1,32}的微信号\s*:\s*(\d{11})(?!\d)")
_ACCOUNT_BEFORE = re.compile(r"[A-Za-z0-9_@][.+%-]?\Z")
_ACCOUNT_AFTER = re.compile(r"[A-Za-z_@]|[.+%-][A-Za-z0-9_@]")
_NUMBER_LABEL = re.compile(
    r"(?<![a-z0-9_@.+%-])(?:(?:tel(?:ephone)?|mobile(?:phone)?|cell(?:phone)?|phone)[.-]?|wechat)\Z",
    re.IGNORECASE,
)


def is_salutation(name: str | None) -> bool:
    return bool(name and name.strip().endswith(("先生", "女士", "小姐", "同学")))


def mobile_matches(body: str) -> Iterable[re.Match[str]]:
    """Reject digits embedded in an account or email, preserving source offsets."""
    for match in MOBILE_RE.finditer(body):
        before = unicodedata.normalize(
            "NFKC", body[max(0, match.start() - 32) : match.start()]
        )
        after = unicodedata.normalize("NFKC", body[match.end() : match.end() + 2])
        if _ACCOUNT_AFTER.match(after):
            continue
        if _ACCOUNT_BEFORE.search(before) and not _NUMBER_LABEL.search(before):
            continue
        yield match


def contact_number_evidence(body: str) -> tuple[set[str], set[str]]:
    """Distinguish mobile numbers from mobile-shaped WeChat IDs and proxy lines."""
    phones, wechat, virtual = set(), set(), set()
    if body.lstrip().startswith("{"):
        try:
            document = json.loads(body)
        except (ValueError, RecursionError):
            document = None
        if isinstance(document, dict) and isinstance(document.get("contacts"), list):
            for entry in document["contacts"]:
                if not isinstance(entry, dict) or not isinstance(
                    entry.get("value"), str
                ):
                    continue
                if number := normalize_phone(entry["value"]):
                    if entry.get("contactType") == 1:
                        phones.add(number)
                    elif entry.get("contactType") == 3:
                        wechat.add(number)
            return phones, wechat

    body = unicodedata.normalize("NFKC", body)
    for match in mobile_matches(body):
        value = normalize_phone(match.group())
        before = body[max(0, match.start() - 32) : match.start()]
        if _VIRTUAL_BEFORE.search(before) or _VIRTUAL_AFTER.match(body, match.end()):
            virtual.add(value)
        elif _WECHAT_BEFORE.search(before):
            wechat.add(value)
        else:
            # A system card renders the naked copy value just before its title.
            copy = _WECHAT_COPY_AFTER.match(body, match.end())
            if not copy or copy[1] != value or before.rsplit("\n", 1)[-1].strip():
                phones.add(value)
    # The same proxy may be repeated without its notice in another layout.
    return phones - virtual, wechat


def supported_number_type(contact: Contact, phones: set[str], wechat: set[str]) -> bool:
    if contact.contact_type == 1:
        return normalize_phone(contact.value) in phones
    if contact.contact_type == 3 and (number := normalize_phone(contact.value)):
        return number in wechat
    return True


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
    numbers = contact_number_evidence(raw_text)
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
            has_support |= _contact_evidence(
                profile.contacts, path, item.quote, numbers
            )
        elif group in ("work", "education", "projects"):
            has_support |= _experience_evidence(getattr(profile, group), path, quote)
    return has_name and has_support


def has_reviewable_details(
    profile: ResumeProfile, evidence: list[EvidenceItem], raw_text: str
) -> bool:
    """Allow independent, quoted résumé details to survive without an identity."""
    fields = {
        "work": {"company_name", "position_title"},
        "education": {"school_name", "major_name"},
        "projects": {"project_name"},
        "skills": {"skill_name"},
        "certificates": {"certificate_name"},
        "awards": {"award_name"},
        "languages": {"language_name"},
        "intents": {"expected_title"},
    }
    for item in evidence:
        path = item.field.split(".")
        if len(path) != 3 or path[0] not in fields:
            continue
        group, index, key = path
        field = to_snake(key)
        if field not in fields[group] or not index.isdecimal() or len(index) > 3:
            continue
        rows = getattr(profile, group)
        if int(index) < len(rows) and item.quote and item.quote in raw_text:
            value = getattr(rows[int(index)], field)
            if value and resume_compact_key(value) in resume_compact_key(item.quote):
                return True
    return False


def _indexed_evidence(items, path):
    if path and path[0].isascii() and path[0].isdecimal() and len(path[0]) <= 3:
        index = int(path[0])
        return (items[index],) if index < len(items) else ()
    return items if not path else ()


def _contact_candidates(indexed, source_contacts, path):
    if source_contacts is None:
        yield from _indexed_evidence(indexed, path)
        return
    # A manual deletion can move a surviving contact to a different index.
    # A former phone can supply the digits of a corrected WeChat ID only
    # when the original text separately establishes the WeChat label.
    for original in _indexed_evidence(source_contacts, path):
        value = normalize_contact_value(original)
        if not value:
            continue
        for index, current in indexed:
            if (
                current.contact_type == original.contact_type
                or (original.contact_type, current.contact_type) == (1, 3)
            ) and normalize_contact_value(current) == value:
                yield index, current


def identity_match_profile(
    profile: ResumeProfile,
    evidence: list[EvidenceItem],
    raw_text: str | None,
    warnings: Iterable[str],
    *,
    source_contacts: list[Contact] | None = None,
) -> tuple[ResumeProfile, bool]:
    """Keep source-backed contacts for lookup and decide if the result may auto-confirm."""
    if birth_conflict(raw_text):
        # Old snapshots can have the name of one biography and the phone of
        # another. Neither a missing warning nor a manual edit proves the pair.
        return profile.model_copy(update={"contacts": []}), False
    body = clean_keyword(raw_text)
    name = resume_compact_key(profile.basic.name or "")
    name_proven = False
    covered = set()
    indexed = tuple(enumerate(profile.contacts))
    # Historical quotes may omit the account prefix, WeChat label or proxy notice.
    numbers = contact_number_evidence(raw_text or "")
    for item in evidence:
        field, *path = re.findall(r"[\w]+", item.field) or ("",)
        quote = clean_keyword(item.quote)
        if not quote or quote not in body:
            continue
        if name and (field == "name" or field == "basic" and path == ["name"]):
            name_proven |= name in resume_compact_key(quote)
        elif field == "contacts":
            for index, contact in _contact_candidates(indexed, source_contacts, path):
                if _contact_evidence([contact], [], item.quote, numbers):
                    covered.add(index)
    contacts = [contact for index, contact in indexed if index in covered]
    selected = profile.model_copy(update={"contacts": contacts})
    verified = normalize_profile_contacts(selected, strict=False)
    eligible = (
        name_proven
        and not is_salutation(name)
        and bool(verified.contacts)
        and all(
            isinstance(warning, str)
            and (
                warning in _IDENTITY_CLEANUP_WARNINGS
                or warning in optional_field_notices()
            )
            for warning in warnings
        )
    )
    return verified, eligible


def _contact_evidence(contacts, path, quote: str, numbers) -> bool:
    phones = {normalize_phone(match.group()) for match in mobile_matches(quote)}
    emails = {clean_keyword(match.group()) for match in EMAIL_RE.finditer(quote)}
    for item in _indexed_evidence(contacts, path):
        value = normalize_contact_value(item)
        if not value or not supported_number_type(item, *numbers):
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
        key: (
            int(value)
            if value is not None and key.endswith("_id") and key != "file_id"
            else value
        )
        for key, value in values.items()
    }


def decode_education_flag(value: int | None) -> bool | None:
    return bool(value) if value in (0, 1) else None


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
