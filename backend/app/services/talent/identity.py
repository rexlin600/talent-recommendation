"""Generate comparable, purpose-specific résumé identity evidence."""

import unicodedata
from dataclasses import dataclass
from datetime import date, datetime

from app.common.constants.validation_constants import EMAIL_RE
from app.common.util.resume_crypto_util import ResumeCrypto
from app.common.util.resume_profile_util import normalize_contact_value
from app.common.util.resume_text_util import is_employer_placeholder
from app.common.util.text_util import clean_keyword
from app.dao.resume.contacts import resume_contact_rows
from app.models import resume as model
from app.schemas.resume.profile import Contact

CONTACT_TYPES = ("PHONE", "EMAIL", "WECHAT")
EXPERIENCES = (
    ("SCHOOL_NAME", "education", model.resume_education, "school_name", 3),
    ("COMPANY_NAME", "work", model.resume_work_experience, "company_name", 3),
    ("PROJECT_NAME", "projects", model.resume_project_experience, "project_name", 2),
)


@dataclass(frozen=True)
class Fingerprint:
    key_type: str
    key_variant: str
    key_hash: bytes
    strength: int
    source_type: str
    source_record_id: int | None
    period_start: int | None = None
    period_end: int | None = None
    is_ongoing: int | None = None

    @property
    def key(self):
        return self.key_type, self.key_variant, self.key_hash


def contact_prints(crypto: ResumeCrypto, contact: Contact, record_id=None):
    normalized = normalize_contact_value(contact)
    if not normalized:
        return []
    if contact.contact_type == 1:
        values = [("PHONE", "E164", "+86" + normalized)]
    elif contact.contact_type == 2:
        # Domain labels are case-insensitive. Preserve local-part case in EXACT.
        local, domain = (
            unicodedata.normalize("NFKC", contact.value).strip().rsplit("@", 1)
        )
        exact = f"{local}@{domain.lower()}"
        if not EMAIL_RE.fullmatch(exact):
            return []
        values = [("EMAIL", "EXACT", exact), ("EMAIL", "CASEFOLD", exact.casefold())]
    else:
        values = [("WECHAT", "EXACT", normalized)]
    return [
        Fingerprint(
            kind,
            variant,
            crypto.identity_hash(kind, variant, value),
            1,
            "resume_contact",
            record_id,
        )
        for kind, variant, value in values
    ]


def _year_month(day: date | None, precision: int | None):
    if day is None or precision not in (1, 2, 3):
        return None
    return day.year * 100 + (0 if precision == 1 else day.month)


def month_bounds(start, end, ongoing, observed_at: datetime):
    # Unknown endpoints cannot establish an unbounded interval. When only one
    # endpoint is known, only the precision interval of that endpoint is usable.
    if start is None and end is None:
        return None
    if ongoing == 1:
        end = observed_at.year * 100 + observed_at.month
    if any(
        value is not None and not (100 <= value < 1_000_000 and value % 100 <= 12)
        for value in (start, end)
    ):
        return None
    left = start if start is not None else end
    right = end if end is not None else start
    first = left if left % 100 else left + 1
    last = right if right % 100 else right + 12
    return (first, last) if first <= last else None


def experience_print(crypto, kind, table, name_field, strength, fields, observed_at):
    name = clean_keyword(fields[name_field])
    if kind == "COMPANY_NAME" and is_employer_placeholder(name):
        return None
    start = _year_month(fields["start_date"], fields["start_precision"])
    end = _year_month(fields["end_date"], fields["end_precision"])
    ongoing = fields["is_ongoing"]
    ongoing = int(ongoing) if ongoing in (0, 1) else None
    if ongoing:
        end = None
    if not name or (start is None and end is None):
        return None
    if not month_bounds(start, end, ongoing, observed_at):
        return None
    return Fingerprint(
        kind,
        "TEXT_EXACT",
        crypto.identity_hash(kind, "TEXT_EXACT", name),
        strength,
        table.name,
        fields.get("id"),
        start,
        end,
        ongoing,
    )


def profile_prints(crypto, profile, observed_at):
    result = [
        item for contact in profile.contacts for item in contact_prints(crypto, contact)
    ]
    for kind, section, table, field, strength in EXPERIENCES:
        for entry in getattr(profile, section):
            mark = experience_print(
                crypto, kind, table, field, strength, entry.model_dump(), observed_at
            )
            if mark is not None:
                result.append(mark)
    return result


def stored_prints(dao, crypto, row):
    result = []
    for entry in resume_contact_rows(dao.connection, row["id"]):
        contact = Contact(
            contact_type=entry["contact_type"],
            value=crypto.decrypt(entry["value_cipher"], b"contact:").decode(),
        )
        result.extend(contact_prints(crypto, contact, entry["id"]))
    for kind, _section, table, field, strength in EXPERIENCES:
        for entry in dao.details(table, row["id"]):
            mark = experience_print(
                crypto, kind, table, field, strength, entry, row["fetched_at"]
            )
            if mark is not None:
                result.append(mark)
    return result
