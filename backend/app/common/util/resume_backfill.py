"""Add source-backed facts to a confirmed profile without replacing existing facts."""

import json
import re
from bisect import bisect_right
from collections import Counter
from dataclasses import dataclass
from decimal import Decimal
from typing import Protocol

from pydantic import ValidationError

from app.common.constants.resume_parser_constants import DO_NOT_PREDICT
from app.common.util.resume_contact_mask import MASKED_CONTACT, ResumeContactMask
from app.common.util.resume_detail_mapping import _valid_url
from app.common.util.resume_education_mode import (
    EDUCATION_MODES,
    education_mode_is_negated,
    education_mode_offset,
)
from app.common.util.resume_file_util import SourceText
from app.common.util.resume_mapping_util import _leaves, _range, _value_evidence
from app.common.util.resume_platform_work import platform_descriptions
from app.common.util.resume_profile_util import normalize_contact_value
from app.common.util.resume_text_util import resume_lookup_key, same_work_list
from app.common.util.resume_timeline import periods_overlap, timeline_evidence
from app.schemas.resume.profile import ResumeProfile
from app.schemas.resume.response import (
    EvidenceItem,
    ParseBackfill,
    ParseComparisonValue,
    ParseFieldComparison,
)


class ManualProtection(Protocol):
    def blocks_field(self, path: str) -> bool: ...

    def blocks_row(self, section: str, incoming: dict) -> bool: ...


@dataclass(frozen=True)
class BackfillResult:
    profile: ResumeProfile
    filled: tuple[str, ...]
    conflicts: tuple[str, ...]
    paths: dict[str, str]


# The first key identifies a complete row. The remaining keys distinguish repeated
# entries or match an older fragment which has lost its company or school.
ROW_IDENTITY_FIELDS = {
    "work": ("companyName", "positionTitle", "startDate", "endDate"),
    "education": ("schoolName", "majorName", "startDate", "endDate"),
    "projects": ("projectName", "companyName", "startDate", "endDate"),
    "intents": ("expectedTitle", "expectedCity", "expectedIndustry", "expectedJobType"),
    "certificates": ("certificateName", "issuerName", "issuedOn"),
    "awards": ("awardName", "issuerName", "awardedOn"),
    "languages": ("languageName", "abilityName"),
    "skills": ("skillName", "skillType"),
    "links": ("url", "linkType"),
}
START_DATE_FIELDS = ("startDate", "startPrecision")
END_DATE_FIELDS = ("endDate", "endPrecision", "isOngoing")
VALIDITY_FIELDS = ("validFrom", "validUntil")
_ATOMIC = (
    START_DATE_FIELDS,
    END_DATE_FIELDS,
    ("birthYear", "birthMonth", "birthDay"),
    ("workStartYear", "workStartMonth"),
    (
        "salaryText",
        "salaryMin",
        "salaryMax",
        "salaryCurrency",
        "salaryPeriod",
        "salaryMonths",
    ),
    VALIDITY_FIELDS,
)
_SKIPPED = DO_NOT_PREDICT | {
    "expectedCityCode",
    "ethnicityRaw",
    "currentLocationRaw",
    "expectedCityRaw",
}
_UNKNOWN = {"genderCode": 3, "proficiencyCode": 0}
_RAW_FIELDS = {"ethnicity", "currentLocation", "expectedCity"}
_WORK_TEXT_PEER = {"responsibilities": "workContent", "workContent": "responsibilities"}
_FRAGMENT_KEYS = {"work": "positionTitle", "education": "majorName"}
_PERIOD_FIELDS = {"startDate", "endDate", "isOngoing", "startPrecision", "endPrecision"}
_HEADER_LABEL = re.compile(
    r"^(?:公司(?:名称)?|工作单位|学校(?:名称)?|院校(?:名称)?|项目名称)\s*[:：]\s*"
)


def _missing(field, value):
    return (
        value is None
        or isinstance(value, str)
        and not value.strip()
        or (field in _UNKNOWN and value == _UNKNOWN[field])
    )


def _equal(field, left, right):
    if (
        field in {"salaryMin", "salaryMax", "yearsOfExperience"}
        and left is not None
        and right is not None
    ):
        return Decimal(left) == Decimal(right)
    if (
        isinstance(left, str)
        and isinstance(right, str)
        and field not in {"url", "value"}
    ):
        return resume_lookup_key(left) == resume_lookup_key(right)
    return left == right


def _source_value(row, field):
    if field in _RAW_FIELDS and row.get(field + "Raw"):
        return row[field + "Raw"]
    return row.get(field)


def same_homepage(left, right):
    """An explicit homepage label and its hosting platform can describe the same URL."""
    return (
        {left.get("linkType"), right.get("linkType")} == {1, 2}
        and not left.get("fileId")
        and not left.get("fileName")
        and _valid_url(left.get("url") or "") in {"github.com", "www.github.com"}
        and left | {"linkType": right["linkType"]} == right
    )


def _rank(section, incoming, existing):
    anchor, *qualifiers = ROW_IDENTITY_FIELDS[section]
    common = {
        field
        for field in qualifiers
        if _source_value(incoming, field) and _source_value(existing, field)
    }
    equal = {
        field
        for field in common
        if _equal(field, _source_value(incoming, field), _source_value(existing, field))
    }
    if incoming.get(anchor) and existing.get(anchor):
        if not _equal(anchor, incoming[anchor], existing[anchor]):
            # An editor can correct the name of the employer/school without changing the tenure.
            return int("startDate" in equal and len(equal) >= 2)
        if section in {"education", "work", "projects"} and not periods_overlap(
            incoming, existing
        ):
            return 0
        if section == "links" and same_homepage(incoming, existing):
            return 4
        if section in {"skills", "languages"} and common - equal:
            return 0
        if common - equal and not equal:
            return (
                1  # possible same record, insufficient agreement for an automatic merge
            )
        return 4 + len(equal)
    fragment = _FRAGMENT_KEYS.get(section)
    if fragment in equal and not (common - equal):
        return 2 + len(equal)
    return 0


def _best(section, incoming, existing):
    ranks = [_rank(section, incoming, row) for row in existing]
    best = max(ranks, default=0)
    return [index for index, score in enumerate(ranks) if score == best and score], best


def _match_rows(section, rows, existing):
    options = [_best(section, row, existing) for row in rows]
    resolved = {
        i: matches[0]
        for i, (matches, score) in enumerate(options)
        if len(matches) == 1
        and score > 1
        and not any(
            matches[0] in other and priority >= score
            for peer, (other, priority) in enumerate(options)
            if peer != i
        )
    }
    return options, resolved


def _review_fields(row, prefix):
    return [
        f"{prefix}.{key}"
        for key, value in row.items()
        if key not in _SKIPPED
        and not _missing(key, value)
        and not (key == "isPrimary" and value is False)
    ]


def _quote_line(raw, offsets, item):
    """Locate a repeated quote only when its evidence identifies a matching source line."""
    quote = item.quote
    match = re.fullmatch(r"第\s*(\d{1,9})\s*行", item.location or "")
    if match:
        line = int(match[1]) - 1
        if line < 0 or line >= len(offsets) - 1:
            return None
        bound = offsets[line + 1] + len(quote) - 1
        start = raw.find(quote, offsets[line], bound)
        if start < 0 or raw.find(quote, start + 1, bound) >= 0:
            return None
        return start
    first = raw.find(quote)
    if first < 0 or raw.find(quote, first + 1) >= 0:
        return None
    return first


def _headers(parsed, lines):
    """Use standalone organization/project names as boundaries, including repeated print copies."""
    names = [resume_lookup_key(_HEADER_LABEL.sub("", line.strip())) for line in lines]
    sections = {}
    for section in ("education", "work", "projects"):
        key = ROW_IDENTITY_FIELDS[section][0]
        anchors = {
            resume_lookup_key(row[key]) for row in parsed[section] if row.get(key)
        }
        indices = [i for i, name in enumerate(names) if name in anchors]
        owners = [names[i] for i in indices]
        if len(set(owners)) > 1:
            sections[section] = (indices, owners, set(owners))
    return sections


def _outside_row(headers, lines, section, field, line, anchor):
    if section not in headers or not anchor:
        return False
    positions, owners, found = headers[section]
    name = resume_lookup_key(anchor)
    index = bisect_right(positions, line) - 1
    if name not in found or index < 0 or owners[index] == name:
        return False
    # Some timelines put the period immediately above the employer or school.
    if (
        field in _PERIOD_FIELDS
        and index + 1 < len(positions)
        and owners[index + 1] == name
    ):
        return any(value.strip() for value in lines[line + 1 : positions[index + 1]])
    return True


def _proof_paths(parsed, evidence, raw_text):
    leaves = dict(_leaves(parsed))
    valid = set()
    if not raw_text:
        return valid
    # Structured imports supply JSON scalars as their evidence, including numeric
    # enums. Verify the scalar at its actual object path before accepting it.
    structured = {}
    if raw_text.lstrip().startswith("{"):
        try:
            structured = dict(_leaves(json.loads(raw_text)))
        except (ValueError, RecursionError):
            pass
    offsets = [
        0,
        *(match.end() for match in re.finditer("\n", raw_text)),
        len(raw_text) + 1,
    ]
    lines = raw_text.split("\n")
    headers = _headers(parsed, lines)
    timeline = timeline_evidence(parsed, SourceText(raw_text), _range)
    platform = {
        f"work.{index}.responsibilities": desc
        for index, desc in platform_descriptions(raw_text, parsed.get("work")).items()
    }
    for item in evidence:
        path, quote = item.field, item.quote
        if path not in leaves or not quote.strip() or quote not in raw_text:
            continue
        value = leaves[path]
        desc = platform.get(path)
        if desc and desc.value == value and desc.quote == quote:
            valid.add(path)
            continue
        if (
            path in structured
            and structured[path] == value
            and quote == json.dumps(value, ensure_ascii=False)
        ):
            valid.add(path)
            continue
        parts = path.split(".")
        if len(parts) == 3 and parts[0] in {"work", "education", "projects"}:
            section, row, field = parts
            position = _quote_line(raw_text, offsets, item)
            if position is None:
                continue
            # Recompute the dated header and its project link from the actual
            # source. The first line of a split period precedes its employer.
            if path in timeline and quote == timeline[path].quote:
                valid.add(path)
                continue
            if section == "education" and field in EDUCATION_MODES:
                span = education_mode_offset(quote, field, value)
                if not span or education_mode_is_negated(raw_text, position + span[0]):
                    continue
                position += span[0]
            # A quoted fact on another employer's/school's header is not evidence for this row.
            head = ROW_IDENTITY_FIELDS[section][0]
            anchor = parsed[section][int(row)].get(head)
            # A broad quote may begin on the preceding row. Locate the value itself when possible.
            if isinstance(value, str) and value in quote:
                position += quote.index(value)
            number = bisect_right(offsets, position) - 1
            line = lines[number]
            if _outside_row(headers, lines, section, field, number, anchor):
                continue
            if (
                anchor
                and anchor not in line
                and any(
                    other.get(head) and other[head] != anchor and other[head] in line
                    for other in parsed[section]
                )
            ):
                continue
            # Validate the named endpoint when the excerpt contains an entire date range.
            span = _range(re.sub(r"\s*[（(][^()（）]*[)）]\s*$", "", quote))
            if field in _PERIOD_FIELDS and field in span:
                if span[field] == value:
                    valid.add(path)
                continue
            if field == "workIndex":
                work = parsed["work"][value]
                peers = [
                    other
                    for index, other in enumerate(parsed["work"])
                    if index != value
                    and _equal(
                        "companyName", work.get("companyName"), other.get("companyName")
                    )
                ]
                # A project naming the employer alone cannot select between two tenures there.
                if any(
                    not any(
                        work.get(key)
                        and work[key] != other.get(key)
                        and _value_evidence(
                            f"work.{value}.{key}", work[key], quote, leaves
                        )
                        for key in ("positionTitle", "startDate", "endDate")
                    )
                    for other in peers
                ):
                    continue
        if _value_evidence(path, value, quote, leaves) or (
            isinstance(value, str)
            and len(value) > 1000
            and quote in value
            and value in raw_text
        ):
            valid.add(path)
            if path.startswith("contacts.") and path.endswith(".value"):
                type_path = path.removesuffix(".value") + ".contactType"
                if _value_evidence(type_path, leaves[type_path], quote, leaves):
                    valid.add(type_path)
    return valid


def _document(profile):
    return profile.model_dump(mode="json", by_alias=True, exclude_none=True)


class _Backfill:
    def __init__(self, current, parsed, proof, baseline, manual_edits, protection):
        self.current = current
        self.parsed = parsed
        self.proof = proof
        self.baseline = baseline
        self.unknown_history = manual_edits and baseline is None and protection is None
        self.protection = protection
        self.paths = {}
        self.filled = []
        self.conflicts = []
        self.work_indexes = {}

    def blocked(self, path, section, row):
        if self.unknown_history:
            return True
        return self.protection is not None and (
            self.protection.blocks_field(path)
            if row is None
            else self.protection.blocks_row(section, row)
        )

    def fields(self, section, row_type, incoming, old, baseline, src, dest):
        original = old.copy()
        groups = [
            group for group in _ATOMIC if any(field in incoming for field in group)
        ]
        grouped = {key for group in groups for key in group}
        groups.extend((field,) for field in incoming if field not in grouped)
        for group in groups:
            patch, pairs, unchanged = {}, {}, {}
            disputed = False
            for field in group:
                value = incoming.get(field)
                if field in _SKIPPED or _missing(field, value):
                    continue
                origin, target = f"{src}.{field}", f"{dest}.{field}"
                previous = _source_value(old, field)
                # The same source paragraph can be extracted into both work text fields.
                # If it already exists in the other field, preserve both archive values.
                peer = _WORK_TEXT_PEER.get(field) if section == "work" else None
                if (
                    peer
                    and not _equal(field, previous, value)
                    and _equal(field, incoming.get(peer), value)
                    and _equal(field, original.get(peer), value)
                ):
                    if origin in self.proof:
                        unchanged[origin] = f"{dest}.{peer}"
                    continue
                if origin not in self.proof:
                    if not _equal(field, previous, value) and not (
                        field == "isPrimary" and not value
                    ):
                        self.conflicts.append(origin)
                    # A date without its precision, or half a verified date range, cannot be copied.
                    if field in {
                        "startDate",
                        "startPrecision",
                        "endDate",
                        "endPrecision",
                    }:
                        disputed = True
                    continue
                if field == "workIndex":
                    if value not in self.work_indexes:
                        self.conflicts.append(origin)
                        continue
                    value = self.work_indexes[value]
                if _equal(field, previous, value) or (
                    section == "work"
                    and isinstance(previous, str)
                    and isinstance(value, str)
                    and same_work_list(field, previous, value)
                ):
                    unchanged[origin] = target
                    continue
                if (
                    field == "linkType"
                    and f"{src}.url" in self.proof
                    and not self.blocked(target, section, None)
                    and same_homepage(incoming, original)
                ):
                    # Keep the archive's label. Both citations refer to the same
                    # address, and no other metadata differs.
                    unchanged[origin] = target
                    continue
                if (
                    not _missing(field, previous)
                    or self.blocked(target, section, None)
                    or not _missing(field, _source_value(baseline, field))
                    or (
                        field == "isPrimary"
                        and value
                        and any(row.get("isPrimary") for row in self.current["intents"])
                    )
                ):
                    self.conflicts.append(origin)
                    disputed = True
                    continue
                patch[field] = value
                pairs[origin] = target
            if patch and not disputed:
                try:
                    row_type.model_validate(old | patch)
                except ValidationError:
                    disputed = True
            if disputed:
                self.conflicts.extend(pairs)
                continue
            self.paths.update(unchanged)
            old.update(patch)
            self.paths.update(pairs)
            self.filled.extend(pairs.values())

    def singleton(self, section):
        schema = ResumeProfile.model_fields[section].annotation
        self.fields(
            section,
            schema,
            self.parsed[section],
            self.current[section],
            (self.baseline or {}).get(section, {}),
            section,
            section,
        )

    def collection(self, section):
        prior = self.current[section]
        original = list(prior)
        rows = self.parsed[section]
        schema = ResumeProfile.model_fields[section].annotation.__args__[0]
        limit = ResumeProfile.model_fields[section].metadata[0].max_length
        baseline = (self.baseline or {}).get(section, [])
        grounded = [
            {
                key: value
                for key, value in row.items()
                if f"{section}.{i}.{key}" in self.proof
            }
            for i, row in enumerate(rows)
        ]
        options, resolved = _match_rows(section, grounded, original)
        matched_targets = set(resolved.values())
        for index, incoming in enumerate(rows):
            src = f"{section}.{index}"
            matches, _ = options[index]
            trusted = grounded[index]
            anchor = ROW_IDENTITY_FIELDS[section][0]
            before, _ = _best(section, trusted, baseline)
            base = baseline[before[0]] if len(before) == 1 else {}
            if self.protection is not None and self.protection.blocks_row(
                section, incoming
            ):
                self.conflicts.extend(_review_fields(incoming, src))
                continue
            if matches:
                # A weaker fragment must not steal a row from a better, uniquely anchored match.
                if len(matches) != 1 or index not in resolved or len(before) > 1:
                    self.conflicts.extend(_review_fields(incoming, src))
                    continue
                target = matches[0]
                self.fields(
                    section,
                    schema,
                    incoming,
                    prior[target],
                    base,
                    src,
                    f"{section}.{target}",
                )
            else:
                duplicate = any(
                    _rank(section, trusted, peer)
                    for i, peer in enumerate(grounded)
                    if i != index
                )
                unidentified = any(
                    i not in matched_targets
                    and not row.get(anchor)
                    and periods_overlap(trusted, row)
                    for i, row in enumerate(original)
                )
                if (
                    before
                    or duplicate
                    or unidentified
                    or not trusted.get(anchor)
                    or len(prior) >= limit
                    or self.unknown_history
                ):
                    self.conflicts.extend(_review_fields(incoming, src))
                    continue
                target = len(prior)
                dest = f"{section}.{target}"
                required = {anchor} | {
                    field.alias
                    for field in schema.model_fields.values()
                    if field.is_required()
                }
                if any(
                    key not in trusted or self.blocked(f"{dest}.{key}", section, None)
                    for key in required
                ):
                    self.conflicts.extend(_review_fields(incoming, src))
                    continue
                new = {key: trusted[key] for key in required}
                self.fields(section, schema, incoming, new, {}, src, dest)
                prior.append(new)
                self.filled.extend(f"{dest}.{key}" for key in sorted(required))
            if section == "work":
                self.work_indexes[index] = target

    def contacts(self, current, incoming, allow_new):
        valid_types = Counter()
        values = {}
        for i, item in enumerate(incoming):
            value = normalize_contact_value(item)
            if (
                value
                and f"contacts.{i}.value" in self.proof
                and f"contacts.{i}.contactType" in self.proof
            ):
                values[i] = (item.contact_type, value)
                valid_types[item.contact_type] += 1
        saved = [(item.contact_type, normalize_contact_value(item)) for item in current]
        for i, pair in values.items():
            src = f"contacts.{i}"
            if pair in saved and saved.count(pair) == 1:
                dest = f"contacts.{saved.index(pair)}"
            elif (
                allow_new
                and valid_types[pair[0]] == 1
                and len(saved) < 30
                and all(kind != pair[0] for kind, _ in saved)
                and not self.blocked(src, "contacts", self.parsed["contacts"][i])
                and not any(
                    row["contactType"] == pair[0]
                    for row in (self.baseline or {}).get("contacts", [])
                )
            ):
                dest = f"contacts.{len(saved)}"
                self.current["contacts"].append(self.parsed["contacts"][i].copy())
                saved.append(pair)
                self.filled.extend([f"{dest}.contactType", f"{dest}.value"])
            else:
                self.conflicts.append(f"{src}.value")
                continue
            for field in ("contactType", "value"):
                self.paths[f"{src}.{field}"] = f"{dest}.{field}"


def backfill_profile(
    current: ResumeProfile,
    parsed: ResumeProfile,
    evidence: list[EvidenceItem],
    raw_text: str | None,
    *,
    baseline: ResumeProfile | None = None,
    manual_edits: bool = False,
    protection: ManualProtection | None = None,
    allow_new_contacts: bool = False,
) -> BackfillResult:
    """Return the evidence-backed additions and paths. Existing list indexes remain stable."""
    incoming = _document(parsed)
    # The snapshot may already contain dictionary labels. Proof and row matching
    # must use the original disclosure; confirmed labels and region codes stay intact.
    for row in (incoming["basic"], *incoming["intents"]):
        for field in _RAW_FIELDS:
            if row.get(field + "Raw"):
                row[field] = row[field + "Raw"]
    if parsed.basic.work_start_year_inferred:
        incoming["basic"].pop("workStartYear", None)
        incoming["basic"].pop("workStartMonth", None)
    merge = _Backfill(
        _document(current),
        incoming,
        _proof_paths(incoming, evidence, raw_text),
        _document(baseline) if baseline is not None else None,
        manual_edits,
        protection,
    )
    for section in ("basic", "evaluation"):
        merge.singleton(section)
    for section in ROW_IDENTITY_FIELDS:
        merge.collection(section)
    merge.contacts(current.contacts, parsed.contacts, allow_new_contacts)
    return BackfillResult(
        ResumeProfile.model_validate(merge.current),
        tuple(dict.fromkeys(merge.filled)),
        tuple(dict.fromkeys(merge.conflicts)),
        merge.paths,
    )


def _match_contacts(rows, existing):
    options = {}
    for index, contact in enumerate(rows):
        same_type = [
            i
            for i, other in enumerate(existing)
            if other["contactType"] == contact["contactType"]
        ]
        exact = [i for i in same_type if existing[i]["value"] == contact["value"]]
        options[index] = exact or same_type
    targets = Counter(target for matches in options.values() for target in matches)
    return {
        index: matches[0]
        for index, matches in options.items()
        if len(matches) == 1 and targets[matches[0]] == 1
    }


def _comparison_row_matches(incoming, existing, sections):
    return {
        section: _match_rows(section, incoming[section], existing[section])[1]
        if section != "contacts"
        else _match_contacts(incoming[section], existing[section])
        for section in sections
        if section in ROW_IDENTITY_FIELDS or section == "contacts"
    }


def _comparison_paths(incoming, existing, paths):
    matches = _comparison_row_matches(
        incoming, existing, {path.split(".")[0] for path in paths}
    )
    result = {}
    for path in paths:
        group, *rest = path.split(".")
        if len(rest) == 1 and isinstance(existing.get(group), dict):
            result[path] = path
        elif len(rest) == 2 and group in matches and rest[0].isdigit():
            index = matches[group].get(int(rest[0]))
            if index is not None:
                result[path] = f"{group}.{index}.{rest[1]}"
    return result


def _comparison_value(document, path):
    if document is None or path is None:
        return None
    group, *rest = path.split(".")
    field = rest[-1]
    row = document.get(group)
    if len(rest) == 2:
        index = int(rest[0])
        row = row[index] if isinstance(row, list) and index < len(row) else None
    if not isinstance(row, dict):
        return None
    value = _source_value(row, field)
    if value is not None and field in {"startDate", "endDate"}:
        precision = row.get(field.replace("Date", "Precision"))
        size = {1: 4, 2: 7, 3: 10}.get(precision, 10)
        value = value[:size]
    if value is not None and field == "workIndex":
        work = document["work"][value]
        label = " / ".join(
            filter(None, (work.get("companyName"), work.get("positionTitle")))
        )
        value = label or str(value + 1)
    return ParseComparisonValue(field=path, value=value)


def mask_comparison_value(masker, value):
    if masker is None or value is None or not isinstance(value.value, str):
        return value
    text = (
        MASKED_CONTACT
        if value.field.startswith("contacts.") and value.field.endswith(".value")
        else masker.text(value.value)
    )
    return value.model_copy(update={"value": text}) if text != value.value else value


def compare_backfill_fields(
    parsed: ResumeProfile,
    previous: ResumeProfile | None,
    archive: ResumeProfile | None,
    backfill: ParseBackfill,
    *,
    mask_contacts: bool,
) -> tuple[list[ParseFieldComparison], bool]:
    filled = set(backfill.filled)
    paths = dict.fromkeys(backfill.conflicts, "conflict")
    for source, target in backfill.paths.items():
        # A redundant work description can point to a different field in the same row.
        if target in filled and source.rsplit(".", 1)[-1] == target.rsplit(".", 1)[-1]:
            paths.setdefault(source, "filled")
    incoming = _document(parsed)
    before = _document(previous) if previous is not None else None
    current = _document(archive) if archive is not None else None
    previous_paths = _comparison_paths(incoming, before, paths) if before else {}
    archive_paths = _comparison_paths(incoming, current, paths) if current else {}
    masker = (
        ResumeContactMask(
            [
                contact
                for profile in (parsed, previous, archive)
                if profile is not None
                for contact in profile.contacts
            ]
        )
        if mask_contacts
        else None
    )
    masked = False

    def hide(value):
        nonlocal masked
        safe = mask_comparison_value(masker, value)
        masked |= safe is not value
        return safe

    fields = []
    for path, kind in paths.items():
        new = _comparison_value(incoming, path)
        if new is None:
            continue
        old = _comparison_value(before, previous_paths.get(path))
        saved = _comparison_value(current, archive_paths.get(path))
        fields.append(
            ParseFieldComparison(
                field=path,
                kind=kind,
                previous=hide(old),
                parsed=hide(new),
                archive=hide(saved),
                changed=old.value != new.value if old is not None else None,
            )
        )
    return fields, masked
