"""Remember deliberate blanks and row removals across reparses and later edits."""

import re
from collections import defaultdict

from app.common.util.resume_backfill import ROW_IDENTITY_FIELDS
from app.common.util.resume_profile_util import normalize_contact_value
from app.common.util.resume_text_util import resume_lookup_key
from app.schemas.resume.profile import Contact, ResumeProfile


def _blank(key, value):
    if value is None or value == "":
        return True
    return (key == "genderCode" and value == 3) or (
        key == "proficiencyCode" and value == 0
    )


def _identity(section, row):
    if section == "contacts":
        contact = Contact.model_validate(row)
        return {
            "contact": f"{contact.contact_type}/{normalize_contact_value(contact) or contact.value}"
        }
    result = {}
    for key in ROW_IDENTITY_FIELDS[section]:
        value = row.get(key)
        if _blank(key, value):
            continue
        value = resume_lookup_key(str(value))
        if key == "positionTitle":
            value = re.sub(r"\s*\([^()]+\)$", "", value) or value
        if key in {"startDate", "endDate"}:
            precision = row.get(key.replace("Date", "Precision")) or 3
            # Only compare the parts disclosed on both sides (year vs. month).
            for level, length in enumerate((4, 7, 10)[:precision], 1):
                result[f"{key}{level}"] = value[:length]
        else:
            result[key] = value
    if not result:
        # Some confirmed fragments only have a department or description.
        # Unknown numeric flags are never sufficient to identify another row.
        for key, value in row.items():
            if isinstance(value, str) and value and not key.endswith(("Id", "Code")):
                result[key] = resume_lookup_key(value)
    return result


def _match(first, second):
    common = first.keys() & second.keys()
    return bool(common) and all(first[key] == second[key] for key in common)


def _pair_rows(section, before, after):
    """First pair unchanged rows, then match edits without relying on list order."""
    left = set(range(len(before)))
    right = set(range(len(after)))
    pairs = {}
    for old in sorted(left):
        equal = next((i for i in sorted(right) if before[old] == after[i]), None)
        if equal is not None:
            pairs[old] = equal
            left.remove(old)
            right.remove(equal)
    old_ids = {i: _identity(section, before[i]) for i in left}
    new_ids = {i: _identity(section, after[i]) for i in right}
    options = {i: [j for j in right if _match(old_ids[i], new_ids[j])] for i in left}
    for i, choices in options.items():
        if len(choices) == 1 and sum(choices[0] in js for js in options.values()) == 1:
            j = choices[0]
            pairs[i] = j
            left.remove(i)
            right.remove(j)
    return pairs, left, right


class ManualEditProtection:
    def __init__(self, crypto, resume_id, stored=None):
        self.crypto = crypto
        self.resume_id = resume_id
        stored = stored or {}
        self.fields = set(stored.get("fields", ()))
        self.deleted = {
            section: list(rows) for section, rows in stored.get("deleted", {}).items()
        }
        self.unknown_history = bool(stored.get("unknownHistory"))
        self.work_start_edited = bool(stored.get("workStartEdited"))
        self.unknown_contacts = bool(stored.get("unknownContacts"))

    def payload(self):
        return {
            "fields": sorted(self.fields),
            "deleted": self.deleted,
            "unknownHistory": self.unknown_history,
            "workStartEdited": self.work_start_edited,
            "unknownContacts": self.unknown_contacts,
        }

    def blocks_field(self, path: str) -> bool:
        return self.unknown_history or path in self.fields

    def _tokens(self, section, row):
        return {
            key: self.crypto.identity_hash(
                "resume-manual-removal", f"{self.resume_id}/{section}/{key}", value
            ).hex()
            for key, value in _identity(section, row).items()
        }

    def blocks_row(self, section: str, incoming: dict) -> bool:
        if self.unknown_history or (section == "contacts" and self.unknown_contacts):
            return True
        signatures = self.deleted.get(section)
        if not signatures:
            return False
        observed = self._tokens(section, incoming)
        return any(_match(signature, observed) for signature in signatures)

    def record(self, before: ResumeProfile, after: ResumeProfile):
        old = before.model_dump(mode="json", by_alias=True, exclude_none=True)
        new = after.model_dump(mode="json", by_alias=True, exclude_none=True)
        if any(
            old["basic"].get(key) != new["basic"].get(key)
            for key in ("workStartYear", "workStartMonth")
        ):
            self.work_start_edited = True
        saved_fields = self.fields
        self.fields = set()

        def track_fields(prefix, previous, current, old_prefix):
            for key in (
                previous.keys() | current.keys() | protected.get(old_prefix, set())
            ):
                if _blank(key, current.get(key)) and (
                    not _blank(key, previous.get(key))
                    or f"{old_prefix}.{key}" in saved_fields
                ):
                    self.fields.add(f"{prefix}.{key}")

        protected = defaultdict(set)
        for path in saved_fields:
            prefix, _, field = path.rpartition(".")
            protected[prefix].add(field)
        for section in ("basic", "evaluation"):
            track_fields(section, old[section], new[section], section)
        for section in (*ROW_IDENTITY_FIELDS, "contacts"):
            previous, current = old[section], new[section]
            if previous == current:
                self.fields.update(
                    p for p in saved_fields if p.startswith(section + ".")
                )
                continue
            pairs, removed, added = _pair_rows(section, previous, current)
            signatures = self.deleted.get(section, [])
            # A user can add back a formerly deleted row and fill it again.
            if signatures and added:
                restored = [self._tokens(section, current[i]) for i in added]
                signatures = [
                    s
                    for s in signatures
                    if not any(s.items() <= token.items() for token in restored)
                ]
            # Full-form edits have no detail IDs. Carry blanks across a changed
            # identity only where another actual identifier corroborates it.
            # A replacement at the same index can be an entirely new job.
            for j in added:
                new_identity = _identity(section, current[j])
                for i in removed:
                    old_identity = _identity(section, previous[i])
                    if old_identity.items() & new_identity.items():
                        track_fields(
                            f"{section}.{j}", previous[i], current[j], f"{section}.{i}"
                        )
            for i, j in pairs.items():
                track_fields(
                    f"{section}.{j}", previous[i], current[j], f"{section}.{i}"
                )
                if (
                    not _identity(section, previous[i]).items()
                    <= _identity(section, current[j]).items()
                ):
                    # A later parse may only recognise the row by the field that
                    # the editor removed. It must not reappear as a new row.
                    removed.add(i)
            for i in removed:
                signature = self._tokens(section, previous[i])
                if signature and signature not in signatures:
                    signatures.append(signature)
            if signatures:
                self.deleted[section] = signatures
            else:
                self.deleted.pop(section, None)
