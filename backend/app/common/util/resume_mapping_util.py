"""Normalize resume profile fields and check quoted evidence."""

import json
import re
from dataclasses import dataclass
from datetime import date
from decimal import Decimal
from functools import lru_cache
from typing import Any

from pydantic import ValidationError

from app.common.constants import resume_parser_constants as constants
from app.common.constants.validation_constants import EMAIL_RE
from app.common.util.resume_demographics import (
    gender_from_text,
    reconcile_demographics,
    reported_age_from_quote,
)
from app.common.util.resume_detail_mapping import (
    DETAIL_ALIASES,
    DETAIL_FAMILIES,
    DETAIL_SECTIONS,
    apply_resume_details,
    parse_notice_days,
    parse_perpetual,
    parse_team_size,
)
from app.common.util.resume_education_mode import (
    EDUCATION_MODES,
    education_mode_is_negated,
    education_mode_offset,
    education_modes,
)
from app.common.util.resume_file_util import SourceText, source_text
from app.common.util.resume_header_identity import (
    reconcile_html_contacts,
    scoped_biography,
)
from app.common.util.resume_html_mapping import apply_html_mapping
from app.common.util.resume_layout_mapping import (
    enrich_document_identity,
    enrich_layout_fields,
    enrich_pdf_fields,
    enrich_word_export,
)
from app.common.util.resume_paired_pdf import enrich_paired_pdf
from app.common.util.resume_platform_work import platform_descriptions
from app.common.util.resume_profile_util import is_salutation, mobile_matches
from app.common.util.resume_recovery import validate_extracted_profile
from app.common.util.resume_text_util import (
    is_employer_placeholder,
    resume_compact_key,
    resume_lookup_key,
    resume_text,
    same_work_list,
)
from app.common.util.resume_timeline import timeline_evidence
from app.common.util.text_util import normalize_phone
from app.common.util.work_pattern_util import resume_travel_declaration
from app.exception.resume_errors import ParseFailure
from app.prompts.resume import read_prompt
from app.schemas.resume.parsing import ParseOutcome
from app.schemas.resume.profile import ResumeProfile
from app.schemas.resume.response import EvidenceItem


@dataclass(frozen=True)
class _Tag:
    key: str
    value: str
    quote: str
    offset: int
    scope: str | None = None


_INTENT_DETAIL_KEYS = {
    "intent_available_on",
    "intent_reported_on",
    "intent_work_arrangement",
    "intent_preference_note",
    "intent_travel",
}
_TRAVEL_FIELDS = ("travelAcceptance", "maxTravelDaysPerMonth")
_NOTICE_DURATION_LABELS = {"到岗天数", "到岗所需天数", "到岗所需时间", "到岗周期"}
_APPLICATION_TITLE = re.compile(r"^\s*(?:应聘|投递|申请)(?:职位|岗位)\s*[:：]")
_APPLICATION_METADATA = re.compile(
    r"^\s*(?:(?:应聘|投递|申请)(?:企业|公司|时间|日期|地点|城市)|工作地点)"
    r"\s*[:：]"
)
_INLINE_FAMILIES = (
    frozenset(
        {
            "name",
            "gender",
            "birthday",
            "native_place",
            "political_status",
            "ethnicity",
            "city",
            "phone",
            "email",
            "wechat",
            "work_year",
        }
    ),
    frozenset(
        {
            "school",
            "major",
            "education_level",
            "degree",
            "education_period",
            "education_mode",
            "education_admission",
            "coursework",
            "education_activities",
        }
    ),
    frozenset(
        {
            "expected_title",
            "expected_city",
            "expected_industry",
            "salary",
            "expected_job_type",
            "intent_notice",
            "primary_intent",
            *_INTENT_DETAIL_KEYS,
        }
    ),
    frozenset(
        {
            "company",
            "position",
            "department",
            "work_period",
            "industry",
            "work_city",
            "employment_type",
            "work_role",
            "work_team_size",
        }
    ),
) + DETAIL_FAMILIES
_MAPPING_ALIASES = constants.ALIAS | {
    alias.casefold(): key
    for key, aliases in DETAIL_ALIASES.items()
    for alias in aliases
}
_MAPPING_LABELS = constants.labelled_pattern(_MAPPING_ALIASES)
_TAG_SECTIONS = {
    "workexperience": "work",
    "employmenthistory": "work",
    "jobpreferences": "intents",
    "personalinformation": "basic",
    **dict.fromkeys(("项目经历", "项目经验", "项目经验及成果"), "projects"),
    **dict.fromkeys(("求职意向", "求职目标", "职业意向"), "intents"),
    **dict.fromkeys(constants.WORK_SECTION_HEADINGS, "work"),
    **dict.fromkeys(("教育经历", "教育背景", "学习经历", "毕业院校"), "education"),
    **dict.fromkeys(("基本资料", "基本信息", "个人资料"), "basic"),
    **dict.fromkeys(
        ("自我评价", "自我评价及总结", "自我介绍", "个人总结", "个人优势"),
        "evaluation",
    ),
    **dict.fromkeys(("其他信息", "技能证书"), "other"),
    "技能": "skill",
    "专业技能": "skill",
    "职业技能": "skill",
    "个人技能": "skill",
    "工具": "tool",
    "软件工具": "tool",
    "开发工具": "tool",
    "语言": "language",
    "语言能力": "language",
    "外语水平": "language",
    "证书": "certificate",
    "资格证书": "certificate",
    "证书与资质": "certificate",
    "获奖经历": "award",
    "荣誉奖项": "award",
    **DETAIL_SECTIONS,
}
_SECTION_TAGS = {
    "projects": {
        "company": "project_company",
        "position": "project_position",
        "work_role": "project_role",
        "industry": "project_industry",
        "responsibilities": "project_responsibilities",
        "work_period": "project_period",
        "work_achievements": "project_achievements",
        "work_content": "project_content",
    },
    "intents": {
        "position": "expected_title",
        "industry": "expected_industry",
    },
}
_LIST_HEADERS = {"skill", "tool", "language", "certificate", "award"}
_LIST_ITEM = re.compile(r"^[\w+#.·&()/\- ]{1,72}$")
_HOMETOWN_COLUMN = re.compile(r"籍[ \t]*贯[ \t]*:[ \t]*(.+)$")
_LOCATION_NOTE = re.compile(
    r"(?:北京|上海|天津|重庆|香港|澳门|[\u3400-\u9fff]{1,14}(?:省|自治区|州|市|区|县))"
)


def _joined_labels(first: str, next_label: str) -> bool:
    return any(first in family and next_label in family for family in _INLINE_FAMILIES)


def _label_key(label: str) -> str:
    normalized = " ".join(label.casefold().split())
    return (
        _MAPPING_ALIASES.get(normalized)
        or _MAPPING_ALIASES[normalized.replace(" ", "")]
    )


def _layout_intent_values(source: SourceText) -> dict[str, str]:
    return {
        resume_compact_key(line): line.split(":", 1)[1].strip()
        for line in map(resume_text, source.layout_lines)
        if ":" in line
        and line.split(":", 1)[0].strip() in constants.LABELS["expected_title"]
    }


def _layout_hometown_values(source: SourceText) -> dict[str, tuple[str, str]]:
    values = {}
    for line in map(resume_text, source.layout_lines):
        if not (match := _HOMETOWN_COLUMN.search(line)):
            continue
        parts = re.split(r"[ \t]{2,}", match[1].strip(), maxsplit=1)
        if len(parts) == 2 and _LOCATION_NOTE.fullmatch(parts[1]):
            values[resume_compact_key(line)] = (parts[0], parts[1])
    return values


def _application_spans(lines):
    """Detect a platform's applied job header and its adjoining metadata."""
    spans = []
    start = None
    for offset, line in lines:
        if start is not None and (
            not line.strip() or _APPLICATION_METADATA.match(line)
        ):
            continue
        if start is not None:
            spans.append((start, offset))
        start = offset if _APPLICATION_TITLE.match(line) else None
    if start is not None:
        offset, line = lines[-1]
        spans.append((start, offset + len(line)))
    return spans


def _source_line_offsets(value):
    offset = 0
    for line in value.splitlines(keepends=True):
        yield offset, line
        offset += len(line)


def apply_source_demographics(data, source, evidence, warnings, *, tags=None):
    tags = _tags(source) if tags is None else tags
    names = [tag for tag in tags if tag.key == "name" and tag.scope in {None, "basic"}]
    basic_names = [tag for tag in names if tag.scope == "basic"]
    names = basic_names or names
    if len({resume_lookup_key(tag.value) for tag in names}) > 1:
        return
    name_lines = {source.value.rfind("\n", 0, tag.offset) for tag in names}
    joined_gender = []
    for tag in tags:
        if (
            tag.key == "gender"
            and tag.scope in {None, "basic"}
            and source.value.rfind("\n", 0, tag.offset) in name_lines
            and (gender := gender_from_text(tag.quote)) is not None
        ):
            joined_gender.append(
                (gender, source.evidence("basic.genderCode", tag.quote, tag.offset))
            )
    reconcile_demographics(
        data, source, evidence, warnings, joined_gender=joined_gender
    )


def _tags(source: SourceText) -> list[_Tag]:
    result = []
    intent_layout = _layout_intent_values(source)
    hometown_layout = _layout_hometown_values(source)
    scope = None
    lines = list(_source_line_offsets(source.value))
    application = _application_spans(lines)
    for offset, raw_line in lines:
        if any(start <= offset < end for start, end in application):
            continue
        raw = raw_line.rstrip("\r\n")
        normalized = []
        spans = []
        for index, char in enumerate(raw):
            replacement = resume_text(char)
            normalized.append(replacement)
            spans.extend([index] * len(replacement))
        line = "".join(normalized)
        spans.append(len(raw))
        if heading := _TAG_SECTIONS.get(resume_compact_key(line).strip(":")):
            scope = heading
            continue
        if constants.SUPPLEMENTAL_WORK_LABEL.fullmatch(line.strip()):
            scope = "work"
            continue
        recognized = []
        for match in _MAPPING_LABELS.finditer(line):
            key = _label_key(match["label"])
            if key == "city" and scope in {"work", "projects", "education", "intents"}:
                continue
            if key == "intent_travel" and scope not in {
                None,
                "basic",
                "intents",
                "evaluation",
            }:
                continue
            if (
                key == "intent_work_arrangement"
                and resume_compact_key(match["label"]) in {"工作安排", "工作方式"}
                and scope != "intents"
                and not any(found == "expected_title" for _, found in recognized)
            ):
                continue
            before = line[: match.start()]
            if (
                before.strip()
                and not recognized
                and not before.rstrip().endswith((";", "|"))
            ):
                continue
            if recognized:
                same_family = _joined_labels(recognized[-1][1], key)
                separated = before and (before[-1].isspace() or before[-1] in ";|")
                if not separated and (not same_family or ":" not in match.group()):
                    continue
                # Generic labels within prose require an explicit column gap.
                if (
                    not same_family
                    and not before.rstrip().endswith((";", "|"))
                    and not re.search(r"[ \t]{2,}$", before)
                ):
                    continue
            recognized.append((match, key))
        for index, (match, key) in enumerate(recognized):
            boundary = (
                recognized[index + 1][0].start()
                if index + 1 < len(recognized)
                else len(line)
            )
            value = raw[spans[match.end()] : spans[boundary]].strip(" \t;；|｜")
            if not value:
                continue
            left = spans[match.start()]
            quote = raw[left : spans[boundary]].strip(" \t;；|｜")[:1000]
            if key == "expected_title":
                value = intent_layout.get(resume_compact_key(quote), value)
            if key == "native_place" and (
                columns := hometown_layout.get(resume_compact_key(line))
            ):
                hometown, note = columns
                value = hometown
                if note in raw:
                    result.append(
                        _Tag(
                            "source_location_note",
                            note,
                            note,
                            offset + raw.rindex(note),
                            scope,
                        )
                    )
            result.append(
                _Tag(
                    _SECTION_TAGS.get(scope, {}).get(key, key),
                    value,
                    quote,
                    offset + left,
                    scope,
                )
            )
        if (
            not recognized
            and (
                scope == "intents"
                or scope is None
                and result
                and result[-1].key == "expected_title"
            )
            and resume_travel_declaration(raw)
        ):
            value = raw.strip()
            result.append(
                _Tag("intent_travel", value, value, offset + raw.index(value), scope)
            )
        if not recognized and scope in _LIST_HEADERS:
            value = raw.strip(" \t•·●▪")
            parts = re.split(r"[,，、;；]", resume_text(value))
            if value and all(_LIST_ITEM.fullmatch(part.strip()) for part in parts):
                result.append(
                    _Tag(scope, value, value, offset + raw.index(value), scope)
                )
        elif (
            not recognized and scope == "link" and constants.URL.fullmatch(raw.strip())
        ):
            value = raw.strip()
            result.append(
                _Tag("link_address", value, value, offset + raw.index(value), scope)
            )
    return result


def _translated(value: str) -> str:
    return resume_text(value).strip()


def _date_info(value: str) -> tuple[str, int] | None:
    match = constants.DATE.fullmatch(re.sub(r"\s", "", _translated(value)))
    if not match:
        return None
    year, month, day = match.groups()
    if not 1900 <= int(year) <= 2100:
        return None
    try:
        parsed = date(int(year), int(month or 1), int(day or 1))
    except ValueError:
        return None
    return parsed.isoformat(), 3 if day else 2 if month else 1


def _intent_date(value: str, field: str) -> dict[str, str]:
    parsed = _date_info(value)
    return {field: parsed[0]} if parsed and parsed[1] == 3 else {}


def _range(value: str) -> dict[str, Any]:
    value = _translated(value)
    start, *rest = re.split(
        r"\s*(?:至(?!今)|到|[~—–]|(?<=\d)-(?=\d{4}(?!\d))|\s+-\s+)\s*",
        value,
        maxsplit=1,
    )
    if not rest and value.endswith("至今"):
        start, rest = value[:-2].rstrip("- ~—–"), ["至今"]
    result = {}
    if parsed := _date_info(start):
        result["startDate"], result["startPrecision"] = parsed
    if rest and rest[0].casefold() in {"至今", "现在", "present", "ongoing"}:
        result["isOngoing"] = True
    elif rest and (parsed := _date_info(rest[0])):
        if (
            "startDate" in result
            and result["startDate"][: (4, 7, 10)[parsed[1] - 1]]
            > parsed[0][: (4, 7, 10)[parsed[1] - 1]]
        ):
            return {}
        result["endDate"], result["endPrecision"] = parsed
        result["isOngoing"] = False
    return result


def _salary_fields(value: str) -> dict[str, Any]:
    text = _translated(value).casefold().replace(",", "")
    result: dict[str, Any] = {"salaryText": value[:128]}
    currency = (
        "CNY"
        if re.search(r"人民币|(?<!美)元|cny|rmb|¥", text)
        else ("USD" if re.search(r"美金|美元|usd", text) else None)
    )
    if currency:
        result["salaryCurrency"] = currency
    for pattern, period in (
        (r"月薪|(?:/|每|按)月|/m(?:onth)?\b", 1),
        (r"年薪|(?:/|每|按)年|/y(?:ear)?\b", 2),
        (r"日薪|(?:/|每|按)[日天]|/d(?:ay)?\b", 3),
        (r"时薪|(?:/|每|按)小时|/(?:h|hour)\b", 4),
    ):
        if re.search(pattern, text):
            result["salaryPeriod"] = period
            break
    months = constants.SALARY_MONTHS.search(text)
    if months and int(months[1]):
        result["salaryMonths"] = int(months[1])
    match = constants.SALARY.search(text[: months.start()] if months else text)
    if match is None:
        return result
    first, low_unit, second, high_unit = match.groups()
    multiplier = {"": 1, "k": 1000, "千": 1000, "w": 10000, "万": 10000}
    low = Decimal(first) * multiplier[low_unit or high_unit or ""]
    high = Decimal(second) * multiplier[high_unit or low_unit or ""] if second else low
    if 0 <= low <= high < 10**10 and all(
        item == item.quantize(Decimal("0.01")) for item in (low, high)
    ):
        result["salaryMin"], result["salaryMax"] = low, high
    return result


def _work_start(value: str) -> dict[str, int]:
    for candidate in _date_candidates(value):
        if parsed := _date_info(candidate):
            start, precision = parsed
            result = {"workStartYear": int(start[:4])}
            if precision > 1:
                result["workStartMonth"] = int(start[5:7])
            return result
    return {}


def _birth(value: str) -> dict[str, int]:
    parts = _date_info(value)
    if parts is None:
        return {}
    born, precision = parts
    result = {"birthYear": int(born[:4])}
    if precision > 1:
        result["birthMonth"] = int(born[5:7])
    if precision == 3:
        result["birthDay"] = int(born[8:10])
    return result


def _education(value: str) -> dict[str, int | str]:
    result: dict[str, int | str] = {**education_modes(value)}
    value = _translated(value)
    for name, code in constants.EDUCATION.items():
        if name in value:
            result["educationLevel"] = code
            break
    return result


def _exact_enum(value: str, field: str) -> dict:
    normalized = resume_lookup_key(value)
    return next(
        (
            {field: code}
            for code, labels in constants.ENUM_PROOF[field].items()
            if normalized in labels
        ),
        {},
    )


def _intent_titles(value: str) -> list[str]:
    return [
        part.strip()
        for part in re.split(r"[,，、;；|｜]|[ \t]{2,}", value)
        if part.strip()
    ]


def restore_paired_pdf_rows(
    data: dict, source: SourceText, evidence: list[EvidenceItem]
):
    """A nonempty model response can still omit a whole visually paired entry.

    Restore only adjacent, dated, same-page pairs, preserving the model's
    existing rows, project indices and all of their evidence.
    """
    if (
        not source.pdf_layout_recovered
        or not source.extraction_complete
        or source.warnings
    ):
        return
    observed = {}
    proofs: list[EvidenceItem] = []
    enrich_layout_fields(observed, source, proofs, _range)
    for group, owner, role in (
        ("education", "schoolName", "majorName"),
        ("work", "companyName", "positionTitle"),
    ):
        rows = data.setdefault(group, [])
        mapped = list(rows)
        owners = [resume_compact_key(row.get(owner, "")) for row in mapped]
        observed_owners = [
            resume_compact_key(row.get(owner, "")) for row in observed[group]
        ]
        for index, candidate in enumerate(observed[group]):
            if not all(candidate.get(field) for field in (owner, role, "startDate")):
                continue
            prefix = f"{group}.{index}."
            proof = [item for item in proofs if item.field.startswith(prefix)]
            fields = {item.field[len(prefix) :]: item for item in proof}
            if not set(candidate) <= fields.keys() or len(evidence) + len(proof) > 400:
                continue
            heading, detail = fields[owner], fields[role]
            if (
                heading.location != detail.location
                or fields["startDate"].quote != heading.quote
                or heading.quote + "\n" + detail.quote not in source.value
                or source.value.count(heading.quote) != 1
            ):
                continue
            key = observed_owners[index]
            if key in owners:
                # An employer or school by itself is not an episode ID.
                if owners.count(key) != 1 or observed_owners.count(key) != 1:
                    continue
                position = owners.index(key)
                row = rows[position]
                if (
                    row.get(role)
                    and resume_compact_key(row[role])
                    != resume_compact_key(candidate[role])
                ) or any(
                    field in row and row[field] != candidate.get(field)
                    for field in ("startDate", "endDate", "isOngoing", "educationLevel")
                ):
                    continue
                additions = candidate.keys() - row.keys()
                if row.get("responsibilities") or row.get("workAchievements"):
                    additions.discard("workContent")
                row.update({field: candidate[field] for field in additions})
                proof = [
                    item for item in proof if item.field[len(prefix) :] in additions
                ]
            else:
                if len(rows) >= 100 or any(
                    row.get("startDate") == candidate["startDate"]
                    or (not row.get(owner) and not row.get("startDate"))
                    for row in mapped
                ):
                    continue
                position = len(rows)
                rows.append(candidate)
            target = f"{group}.{position}."
            evidence.extend(
                item.model_copy(update={"field": target + item.field[len(prefix) :]})
                for item in proof
            )


def map_local_profile(
    source: SourceText,
) -> tuple[ResumeProfile, list[EvidenceItem], list[str]]:
    source = scoped_biography(source)
    tags = _tags(source)
    data: dict[str, Any] = {}
    evidence: list[EvidenceItem] = []
    warnings = (
        [constants.BIRTH_CONFLICT]
        if constants.BIRTH_CONFLICT in source.warnings
        else []
    )
    conflicting_modes: set[str] = set()
    conflicting_travel: set[str] = set()

    def put(section: dict, prefix: str, values: dict, tag: _Tag) -> None:
        for key, value in values.items():
            path = f"{prefix}.{key}"
            if key in _TRAVEL_FIELDS and key in section and section[key] != value:
                conflicting_travel.add(prefix)
            if key in EDUCATION_MODES:
                if path in conflicting_modes:
                    continue
                if key in section and section[key] != value:
                    conflicting_modes.add(path)
                    del section[key]
                    evidence[:] = [item for item in evidence if item.field != path]
                    continue
            if key not in section:
                section[key] = value
                evidence.append(source.evidence(path, tag.quote, tag.offset))

    basic_simple = {
        "name": ("name", 128),
        "ethnicity": ("ethnicity", 64),
        "city": ("currentLocation", 128),
        "native_place": ("nativePlace", 128),
        "political_status": ("politicalStatus", 64),
        "source_location_note": ("sourceLocationNote", 128),
    }
    general = {"birthday": _birth, "work_year": _work_start}
    section_fields = {
        "education": {
            "school": ("schoolName", 192),
            "major": ("majorName", 192),
            "degree": ("degreeName", 80),
            "coursework": ("coursework", 16000),
            "education_activities": ("activityDescription", 16000),
        },
        "work": {
            "company": ("companyName", 192),
            "position": ("positionTitle", 192),
            "work_role": ("roleName", 192),
            "department": ("departmentName", 128),
            "industry": ("industryName", 128),
            "work_city": ("workCity", 128),
            "responsibilities": ("responsibilities", 16000),
            "work_content": ("workContent", 16000),
            "work_achievements": ("workAchievements", 16000),
        },
        "projects": {
            "project": ("projectName", 192),
            "project_content": ("projectContent", 16000),
            "project_role": ("roleName", 192),
            "project_stack": ("techStack", 16000),
            "project_company": ("companyName", 192),
            "project_position": ("positionTitle", 192),
            "project_industry": ("industryName", 128),
            "project_responsibilities": ("responsibilities", 16000),
            "project_achievements": ("projectAchievements", 16000),
        },
        "intents": {
            "expected_title": ("expectedTitle", 192),
            "expected_city": ("expectedCity", 128),
            "expected_industry": ("expectedIndustry", 128),
            "intent_work_arrangement": ("workArrangement", 128),
            "intent_preference_note": ("preferenceNote", 500),
        },
    }
    encounters = {
        "education_level": ("education", _education),
        "education_period": ("education", _range),
        "work_period": ("work", _range),
        "work_team_size": ("work", parse_team_size),
        "project_period": ("projects", _range),
        "salary": ("intents", _salary_fields),
        "intent_available_on": (
            "intents",
            lambda value: _intent_date(value, "availableOn"),
        ),
        "intent_reported_on": (
            "intents",
            lambda value: _intent_date(value, "reportedOn"),
        ),
        "education_mode": ("education", education_modes),
        "education_admission": ("education", education_modes),
        "expected_job_type": (
            "intents",
            lambda value: _exact_enum(value, "expectedJobType"),
        ),
        "employment_type": ("work", lambda value: _exact_enum(value, "employmentType")),
    }
    labels = {
        name: (section, spec)
        for section, entries in section_fields.items()
        for name, spec in entries.items()
    }
    used_fields: dict[str, set[str]] = {}
    intent_group_start = 0
    max_items = {"intents": 30, "work": 100, "education": 100, "projects": 100}

    def add_experience(section: str, values: dict, tag: _Tag, *, field=None) -> None:
        if not values:
            return
        field = field or tag.key
        items = data.setdefault(section, [])
        seen = used_fields.setdefault(section, set())
        if (
            field in seen
            and field not in _INTENT_DETAIL_KEYS
            and field not in {"education_mode", "education_admission"}
        ):
            seen.clear()
        if not seen:
            if len(items) >= max_items[section]:
                return
            items.append({})
        seen.add(field)
        start = (
            intent_group_start
            if section == "intents" and tag.key != "expected_title"
            else len(items) - 1
        )
        for index in range(start, len(items)):
            put(items[index], f"{section}.{index}", values, tag)

    names = {tag.value for tag in tags if tag.key == "name"}
    if len(names) > 1:
        warnings.append("检测到多个不同姓名，请核对是否为多人合件。")
    for tag in tags:
        key, value = tag.key, tag.value
        if key in {"education_mode", "education_admission"} and (
            tag.scope not in {None, "education"}
            or (tag.scope is None and not data.get("education"))
        ):
            continue
        if key in basic_simple:
            name, limit = basic_simple[key]
            put(data.setdefault("basic", {}), "basic", {name: value[:limit]}, tag)
        elif key in general:
            put(data.setdefault("basic", {}), "basic", general[key](value), tag)
        elif key == "expected_title":
            intent_group_start = len(data.get("intents", []))
            if intent_group_start and "expected_title" not in used_fields.get(
                "intents", ()
            ):
                intent_group_start -= 1
            for title in _intent_titles(value):
                add_experience("intents", {"expectedTitle": title[:192]}, tag)
        elif key == "primary_intent":
            items = data.get("intents", [])
            if len(items) == intent_group_start + 1 and not any(
                row.get("isPrimary") for row in items
            ):
                marker = _translated(value)
                if marker in {"是", "否", "首选", "主要"}:
                    put(
                        items[-1],
                        f"intents.{len(items) - 1}",
                        {"isPrimary": marker != "否"},
                        tag,
                    )
        elif key == "intent_travel":
            add_experience("intents", resume_travel_declaration(tag.quote), tag)
        elif key == "intent_notice":
            available = _date_info(value)
            if available and available[1] == 3:
                add_experience(
                    "intents",
                    {"availableOn": available[0]},
                    tag,
                    field="intent_available_on",
                )
            elif not available or (
                resume_compact_key(_translated(tag.quote).partition(":")[0])
                in _NOTICE_DURATION_LABELS
            ):
                add_experience("intents", parse_notice_days(value), tag)
        elif key in labels:
            section, (name, limit) = labels[key]
            add_experience(section, {name: value[:limit]}, tag)
        elif key in encounters:
            section, convert = encounters[key]
            add_experience(section, convert(value), tag)
        elif key in {
            "strengths",
            "weaknesses",
            "specialties",
            "hobbies",
            "evaluation_summary",
        }:
            put(
                data.setdefault("evaluation", {}),
                "evaluation",
                {"summary" if key == "evaluation_summary" else key: value[:16000]},
                tag,
            )
        elif key in constants.CONTACT_TYPE:
            _add_local_contact(data, evidence, source, tag)

    apply_resume_details(data, tags, source, evidence)
    enrich_pdf_fields(data, source, evidence, _range, _salary_fields)
    enrich_paired_pdf(data, source, evidence, _range)
    enrich_word_export(data, source, evidence, _range)
    enrich_layout_fields(data, source, evidence, _range)
    for path in conflicting_modes:
        _, index, field = path.split(".")
        data["education"][int(index)].pop(field, None)
    if conflicting_modes:
        evidence[:] = [item for item in evidence if item.field not in conflicting_modes]
    for index, intent in enumerate(data.get("intents", [])):
        prefix = f"intents.{index}"
        days = intent.get("maxTravelDaysPerMonth")
        accepted = intent.get("travelAcceptance")
        if prefix in conflicting_travel or (
            days is not None and accepted is not None and accepted != (days > 0)
        ):
            for key in _TRAVEL_FIELDS:
                intent.pop(key, None)
            paths = {f"{prefix}.{key}" for key in _TRAVEL_FIELDS}
            evidence[:] = [item for item in evidence if item.field not in paths]
            warnings.append("出差意愿或每月可出差天数有冲突，已保留其余求职意向。")

    for key, matches in (
        ("phone", mobile_matches(source.value)),
        ("email", EMAIL_RE.finditer(source.value)),
    ):
        for match in matches:
            _add_local_contact(
                data,
                evidence,
                source,
                _Tag(key, match.group(), match.group(), match.start()),
            )
            if len(data.get("contacts", [])) >= 30:
                break
    apply_html_template_fields(data, source, evidence)
    enrich_document_identity(data, source, evidence)
    apply_source_demographics(data, source, evidence, warnings, tags=tags)
    if not any(
        "多人" in text or "非简历" in text for text in (*source.warnings, *warnings)
    ):
        timeline = timeline_evidence(data, source, _range, fill=True)
        if timeline:
            evidence = [item for item in evidence if item.field not in timeline]
            evidence.extend(timeline.values())
    validated = validate_extracted_profile(data)
    validated.retain(evidence)
    validated.warn(warnings)
    if validated.issues and not evidence:
        raise ParseFailure("STRUCTURE_INVALID", source)
    reconcile_html_contacts(validated.profile, evidence, source)
    return validated.profile, evidence, warnings


def apply_html_template_fields(data, source, evidence, *, cloud_result=False):
    apply_html_mapping(
        data,
        source,
        evidence,
        parse_range=_range,
        parse_salary=_salary_fields,
        parse_education=_education,
        parse_job_type=lambda value: _exact_enum(value, "expectedJobType"),
        cloud_result=cloud_result,
    )


def _add_local_contact(
    data: dict[str, Any], evidence: list[EvidenceItem], source: SourceText, tag: _Tag
) -> None:
    key, value = tag.key, tag.value
    if key == "phone":
        cleaned = normalize_phone(value)
    elif key == "email":
        cleaned = value if len(value) <= 320 and EMAIL_RE.fullmatch(value) else None
    else:
        cleaned = value if constants.WECHAT.fullmatch(value) else None
    if cleaned:
        items = data.setdefault("contacts", [])
        row = {"contactType": constants.CONTACT_TYPE[key], "value": cleaned}
        if len(items) < 30 and row not in items:
            evidence.append(
                source.evidence(f"contacts.{len(items)}.value", tag.quote, tag.offset)
            )
            items.append(row)


def _leaves(value: Any, prefix: str = ""):
    if isinstance(value, dict):
        for key, part in value.items():
            yield from _leaves(part, f"{prefix}.{key}" if prefix else key)
    elif isinstance(value, list):
        for index, part in enumerate(value):
            yield from _leaves(part, f"{prefix}.{index}")
    elif value is not None and value != "":
        yield prefix, value


def parse_structured_profile(content: Any) -> ParseOutcome:
    try:
        profile = ResumeProfile.model_validate(content)
    except ValidationError:
        raise ParseFailure("STRUCTURE_INVALID") from None
    document = profile.model_dump(
        mode="json", by_alias=True, exclude_unset=True, exclude_none=True
    )
    source = source_text(json.dumps(document, ensure_ascii=False, indent=2))
    evidence = []
    for key, value in _leaves(document):
        if len(evidence) >= 300:
            break
        rendered = json.dumps(value, ensure_ascii=False)
        if rendered and len(rendered) <= 1000 and rendered in source.value:
            evidence.append(source.evidence(key, rendered))
    if any(is_employer_placeholder(row.company_name) for row in profile.work):
        # Keep the submitted JSON as source, with proofs aligned to surviving rows.
        cleaned = validate_extracted_profile(document)
        cleaned.retain(evidence)
        profile = cleaned.profile
        links = {
            f"projects.{i}.workIndex": str(project.work_index)
            for i, project in enumerate(profile.projects)
        }
        evidence = [
            item
            for item in evidence
            if item.field not in links or item.quote == links[item.field]
        ]
    if not profile.basic.name:
        source.warnings.append(constants.REVIEW_MISSING)
    elif is_salutation(profile.basic.name):
        source.warnings.append(constants.REVIEW_SALUTATION)
    return ParseOutcome(
        profile=profile,
        raw_text=source.value,
        evidence=evidence,
        warnings=source.warnings,
        parser_version=constants.STRUCTURED_PROFILE_PARSER_VERSION,
    )


@lru_cache(maxsize=1)
def _mapping_schema() -> dict[str, Any]:
    schema = ResumeProfile.model_json_schema()
    # Only send extraction hints to the model. API and storage documentation
    # should not alter the prompt or consume the input budget.
    hints = {
        ("Basic", "genderCode"),
        ("Education", "isUnifiedAdmission"),
        ("Intent", "expectedCityCode"),
    }
    schema.pop("description", None)
    for field in schema["properties"].values():
        field.pop("description", None)
    for name, section in schema.get("$defs", {}).items():
        section.pop("description", None)
        properties = section.get("properties", {})
        for key in constants.DO_NOT_PREDICT:
            properties.pop(key, None)
        for key, field in properties.items():
            if (name, key) not in hints:
                field.pop("description", None)
    return schema


@lru_cache(maxsize=1)
def mapping_instruction() -> str:
    return read_prompt("struct_mapping").replace(
        "{profile_schema}",
        json.dumps(_mapping_schema(), ensure_ascii=False, separators=(",", ":")),
    )


@lru_cache(maxsize=1)
def _mapping_fields() -> dict[str, frozenset[str]]:
    schema = _mapping_schema()
    sections = {}
    for name, section in schema["properties"].items():
        reference = section.get("items", section)["$ref"]
        definition = schema["$defs"][reference.rsplit("/", 1)[-1]]
        sections[name] = frozenset(definition["properties"])
    return sections


def _supported_model_fields(document: dict[str, Any]) -> dict[str, Any]:
    def project(value: Any, fields: frozenset[str]) -> Any:
        if not isinstance(value, dict):
            return value
        return {key: item for key, item in value.items() if key in fields}

    supported = {}
    sections = _mapping_fields()
    for name, value in document.items():
        if name not in sections:
            continue
        fields = sections[name]
        supported[name] = (
            [project(item, fields) for item in value]
            if isinstance(value, list)
            else project(value, fields)
        )
    return supported


def _key_text(value: Any) -> str:
    return re.sub(r"\s+", "", _translated(str(value)).casefold())


def _canonical_path(value: str) -> str:
    normal = re.sub(r"\[(\d+)\]", r".\1", value)
    return re.sub(r"_([a-z])", lambda match: match[1].upper(), normal)


def _phone_quote_offset(body: str, quote: str, phone: str) -> int:
    # A model can quote only the digits of a WeChat ID or email. Check the
    # surrounding text and locate the independent occurrence, if there is one.
    literal = resume_text(quote)
    for hit in re.finditer(re.escape(quote), body):
        head = resume_text(body[max(0, hit.start() - 32) : hit.start()])
        tail = resume_text(body[hit.end() : hit.end() + 32])
        if any(
            len(head) < m.end() <= len(head) + len(literal)
            and normalize_phone(m.group()) == phone
            for m in mobile_matches(head + literal + tail)
        ):
            return hit.start()
    return -1


def _value_evidence(path: str, value: Any, quote: str, leaves: dict[str, Any]) -> bool:
    parent, _, key = path.rpartition(".")
    normalized = _key_text(quote)
    if key == "reportedAge":
        return reported_age_from_quote(quote) == value
    if key == "genderCode":
        return gender_from_text(quote) == value
    if key in _TRAVEL_FIELDS:
        return resume_travel_declaration(quote).get(key) == value
    if key in constants.ENUM_PROOF:
        proof = constants.ENUM_PROOF[key].get(value, ())
        return bool(proof) and any(phrase in normalized for phrase in proof)
    if key == "contactType":
        return {
            1: any(mobile_matches(_translated(quote))),
            2: bool(EMAIL_RE.search(quote)),
            3: "微信" in normalized or "wechat" in normalized,
        }.get(value, False)
    if (
        key == "value"
        and path.startswith("contacts.")
        and leaves.get(parent + ".contactType") == 1
    ):
        return any(
            normalize_phone(candidate.group()) == value
            for candidate in mobile_matches(_translated(quote))
        )
    if key == "isOngoing":
        active = any(
            phrase in normalized for phrase in ("至今", "现在", "present", "ongoing")
        )
        return active if value else bool(_range(normalized).get("endDate"))
    if key in EDUCATION_MODES:
        return education_modes(quote).get(key) is value
    if key == "isPrimary":
        return value is True and any(
            phrase in normalized for phrase in ("主要", "第一意向", "首选")
        )
    if key in {"startPrecision", "endPrecision"}:
        return _range(normalized).get(key) == value or any(
            info[1] == value
            for candidate in _date_candidates(quote)
            if (info := _date_info(candidate))
        )
    if key in {
        "startDate",
        "endDate",
        "issuedOn",
        "validFrom",
        "validUntil",
        "awardedOn",
        "lastUsedDate",
        "availableOn",
        "reportedOn",
    }:
        degree = (
            leaves.get(parent + "." + key.replace("Date", "Precision"))
            if key in {"startDate", "endDate"}
            else 3
        )
        return any(
            info[0] == value and (degree is None or info[1] == degree)
            for candidate in _date_candidates(quote)
            if (info := _date_info(candidate))
        )
    if key in {
        "salaryMin",
        "salaryMax",
        "salaryCurrency",
        "salaryPeriod",
        "salaryMonths",
    }:
        expected = _salary_fields(quote).get(key)
        if key in {"salaryMin", "salaryMax"}:
            return expected is not None and expected == Decimal(value)
        return expected == value
    if key in {"birthYear", "birthMonth", "birthDay"}:
        return any(
            _birth(candidate).get(key) == value for candidate in _date_candidates(quote)
        )
    if key in {"workStartYear", "workStartMonth"}:
        return any(
            values.get(key) == value
            and (
                key == "workStartYear"
                or values.get("workStartYear") == leaves.get(parent + ".workStartYear")
            )
            for candidate in _date_candidates(quote)
            if (values := _work_start(candidate))
        )
    if key == "perpetual":
        validity = {
            typed
            for clause in re.split(r"[\n；;，,。]", _translated(quote))
            if (typed := parse_perpetual(clause.partition(":")[2] or clause))
            is not None
        }
        return validity == {value}
    if key in {"teamSize", "noticePeriodDays"}:
        parser = parse_team_size if key == "teamSize" else parse_notice_days
        return parser(normalized.partition(":")[2] or normalized).get(key) == value
    if key == "workIndex":
        company = leaves.get(f"work.{value}.companyName")
        return bool(company and _key_text(company) in normalized)
    # The quote itself must still be a verbatim excerpt of the source.
    if path.startswith("work.") and same_work_list(key, value, quote):
        return True
    return _key_text(value) in normalized


def _date_candidates(quote: str) -> list[str]:
    return re.findall(
        r"(?<!\d)\d{4}(?:[年./-]\d{1,2}(?:[月./-]\d{1,2}日?)?月?|年)?(?!\d)",
        _translated(quote),
    )


_DRIVER_CREDENTIAL = re.compile(
    r"驾驶证|驾照|驾驶执照|driv(?:er(?:['’]s)?|ing)\s+licen[cs]e", re.IGNORECASE
)
_UNSUPPORTED_DRIVER_CLAIM = re.compile(
    r"未持有?|未取得|未考取|没有|无[\sA-Z0-9]*驾[照驶]|不持有|不具备|"
    r"报考|备考|学车|计划|希望|准备|正在考|报名|需持|须持|优先|"
    r"岗位要求|职位要求|任职要求|招聘要求|客户持有|同事持有|"
    r"\b(?:no|without|require[sd]?)\b",
    re.IGNORECASE,
)
_DRIVER_CLAUSE_BOUNDARY = re.compile(r"[\n。；;，,！？]")


def _supports_driver_credential(value: str, quote: str, source_text: str) -> bool:
    if not _DRIVER_CREDENTIAL.search(value):
        return True
    if _UNSUPPORTED_DRIVER_CLAIM.search(quote):
        return False
    return any(
        quote in clause and not _UNSUPPORTED_DRIVER_CLAIM.search(clause)
        for clause in _DRIVER_CLAUSE_BOUNDARY.split(source_text)
    )


def _quote_offsets(text, quote):
    start = 0
    while (offset := text.find(quote, start)) >= 0:
        yield offset
        start = offset + len(quote)


def _supports_current_location(value, quote, source):
    """A shared city name alone does not identify the applicant's current address."""
    offsets = list(_quote_offsets(source.value, quote))
    if any(
        tag.key == "city"
        and _key_text(tag.value) == _key_text(value)
        and any(
            start < tag.offset + len(tag.quote) and start + len(quote) > tag.offset
            for start in offsets
        )
        for tag in _tags(source)
    ):
        return True
    # Verify the whole line so “not based in X” cannot be abbreviated to “based in X”.
    statement = re.compile(
        r"(?:(?:本人)?(?:现居(?:住)?|现住|目前居住|当前居住)(?:在|于)?\s*"
        r"|(?:i\s+(?:am\s+)?)?(?:currently\s+)?(?:live|reside|based)\s+in\s+)"
        + re.escape(value),
        re.IGNORECASE,
    )
    return any(
        quote in line and statement.fullmatch(line.strip().rstrip("。."))
        for line in source.value.splitlines()
    )


def _intent_title_positions(text, title, quote, offsets):
    """Locate every line that supports the title in the cited source text."""
    title = _key_text(title)
    relative = [
        offset
        for offset, line in _source_line_offsets(quote)
        if title in _key_text(line)
    ]
    return {
        text.rfind("\n", 0, start + offset) + 1
        for start in offsets
        for offset in relative
    }


def application_header_intent_indexes(
    profile: ResumeProfile, raw_text: str | None, parsed: dict | None
) -> list[int]:
    """Identify unchanged legacy intent titles quoted only from a platform header."""
    if not raw_text or not isinstance(parsed, dict):
        return []
    application = _application_spans(list(_source_line_offsets(raw_text)))
    archived_profile = parsed.get("profile")
    if not application or not isinstance(archived_profile, dict):
        return []
    archived_intents = archived_profile.get("intents")
    evidence = parsed.get("evidence")
    if not isinstance(archived_intents, list) or not isinstance(evidence, list):
        return []
    indexes = []
    for index, (current, archived) in enumerate(zip(profile.intents, archived_intents)):
        if (
            not current.expected_title
            or not current.expected_title.strip()
            or not isinstance(archived, dict)
        ):
            continue
        title = archived.get("expected_title", archived.get("expectedTitle"))
        if title != current.expected_title:
            continue
        path = f"intents.{index}.expectedTitle"
        quotes = [
            item["quote"]
            for item in evidence
            if isinstance(item, dict)
            and isinstance(item.get("field"), str)
            and _canonical_path(item["field"]) == path
            and isinstance(item.get("quote"), str)
            and _key_text(title) in _key_text(item["quote"])
        ]
        positions = [
            _intent_title_positions(
                raw_text, title, quote, _quote_offsets(raw_text, quote)
            )
            for quote in quotes
        ]
        if positions and all(
            locations
            and all(
                any(start <= position < end for start, end in application)
                for position in locations
            )
            for locations in positions
        ):
            indexes.append(index)
    return indexes


def _scope_intent_proof(proof, leaves, source):
    """Keep intent evidence within the candidate's own option and source section."""
    paths = [path for path in proof if path.startswith("intents.")]
    if not paths:
        return False
    travel = (
        {tag.offset: tag.quote for tag in _tags(source) if tag.key == "intent_travel"}
        if any(path.rsplit(".", 1)[1] in _TRAVEL_FIELDS for path in paths)
        else {}
    )
    text = source.value
    lines = list(_source_line_offsets(text))
    application = _application_spans(lines)
    headings = [
        (offset, scope)
        for offset, line in lines
        if (scope := _TAG_SECTIONS.get(resume_compact_key(line).strip(":")))
    ]
    anchors = {}
    excluded = set()
    offsets = {}
    for path in paths:
        quote = proof[path].quote
        offsets[path] = list(_quote_offsets(text, quote))
        if not path.endswith(".expectedTitle"):
            continue
        prefix = path.rsplit(".", 1)[0]
        positions = _intent_title_positions(
            text, leaves[path], quote, offsets[path]
        ) or {text.rfind("\n", 0, offset) + 1 for offset in offsets[path]}
        candidate_positions = {
            position
            for position in positions
            if not any(start <= position < end for start, end in application)
        }
        if not candidate_positions:
            excluded.add(prefix)
        elif len(candidate_positions) == 1:
            anchors[prefix] = candidate_positions.pop()

    selected = sorted(set(anchors.values()))
    bounds = {}
    for prefix, anchor in anchors.items():
        start = anchor
        previous = max(
            ((offset, scope) for offset, scope in headings if offset <= anchor),
            default=None,
        )
        if (
            previous
            and previous[1] == "intents"
            and not any(previous[0] <= offset < anchor for offset in selected)
        ):
            start = previous[0]
        end = min((offset for offset in selected if offset > anchor), default=len(text))
        bounds[prefix] = (
            start,
            min(
                (offset for offset, _ in headings if anchor < offset < end),
                default=end,
            ),
        )

    changed = False
    for path in paths:
        prefix = path.rsplit(".", 1)[0]
        quote = proof[path].quote
        supported = False
        if prefix not in excluded:
            start, end = bounds.get(prefix, (0, len(text)))
            for offset in offsets[path]:
                left, right = max(start, offset), min(end, offset + len(quote))
                if left >= right or any(
                    left < app_end and right > app_start
                    for app_start, app_end in application
                ):
                    continue
                local = text[left:right]
                # An extracted substring such as “接受出差” in “不接受出差”
                # or in a past assignment cannot establish current willingness.
                if (
                    path.rsplit(".", 1)[1] in _TRAVEL_FIELDS
                    and travel.get(left) != local
                ):
                    continue
                if _value_evidence(path, leaves[path], local, leaves):
                    proof[path] = source.evidence(path, local, left)
                    supported = True
                    break
        if not supported:
            del proof[path]
            changed = True
    return changed


def _scope_education_mode_proof(proof, leaves, source):
    paths = [
        path
        for path in proof
        if path.startswith("education.") and path.rsplit(".", 1)[-1] in EDUCATION_MODES
    ]
    if not paths:
        return False
    text = source.value
    headings = [
        (offset, scope)
        for offset, line in _source_line_offsets(text)
        if (scope := _TAG_SECTIONS.get(resume_compact_key(line).strip(":")))
    ]
    anchors: dict[int, set[str]] = {}
    for path, item in proof.items():
        if path.startswith("education.") and path.endswith(".schoolName"):
            start = text.index(item.quote)
            within_quote = item.quote.find(leaves[path])
            start += max(0, within_quote)
            line = text.rfind("\n", 0, start) + 1
            anchors.setdefault(line, set()).add(path.rsplit(".", 1)[0])

    changed = False
    for path in paths:
        prefix, field = path.rsplit(".", 1)
        quote = proof[path].quote
        flag = leaves[path]
        span = education_mode_offset(quote, field, flag)
        if span:
            position = text.index(quote) + span[0]
            heading, scope = max(
                ((offset, scope) for offset, scope in headings if offset <= position),
                default=(0, None),
            )
            owner_line = max(
                (line for line in anchors if heading <= line <= position),
                default=None,
            )
            if (
                scope in {None, "education"}
                and (owner_line is None or anchors[owner_line] == {prefix})
                and not education_mode_is_negated(text, position)
            ):
                continue
        del proof[path]
        changed = True
    return changed


def validate_mapped_profile(
    raw: str, source: SourceText
) -> tuple[ResumeProfile, list[EvidenceItem], list[str]]:
    result = validate_structured_mapping(raw, source)
    assert result.profile is not None
    return result.profile, result.evidence, result.warnings


def preserves_verified_fields(previous: ParseOutcome, repaired: ParseOutcome) -> bool:
    """A fresh full mapping must not replace proven values with unrelated facts."""

    def facts(outcome: ParseOutcome):
        assert outcome.profile is not None
        paths = {item.field for item in outcome.evidence}
        data = outcome.profile.model_dump(
            mode="json", by_alias=True, exclude_unset=True, exclude_none=True
        )
        return {(path, value) for path, value in _leaves(data) if path in paths}

    return facts(previous) <= facts(repaired)


_CONTACT_REFRESH = re.compile(
    r"将在\s*\d{4}[./-]\d{1,2}[./-]\d{1,2}(?:\s+\d{1,2}[:：]\d{2})?\s*后更新"
)


def _employment_date_source(source: SourceText) -> str:
    """Exclude header dates even if the model quoted only the numeric substring."""
    body = source.value
    for item in source.html_observations:
        if (item.section, item.field) in {
            ("contacts", "notice"),
            ("basic", "birthYear"),
        } or (
            item.section == "education"
            and item.field == "_period"
            and body.count(item.quote) == 1
        ):
            body = body.replace(item.quote, "\0" * len(item.quote), 1)
    # A raw-text replay can lack DOM observations.
    return _CONTACT_REFRESH.sub(lambda m: "\0" * len(m[0]), body)


def validate_structured_mapping(raw: str, source: SourceText) -> ParseOutcome:
    payload = json.loads(raw)
    if not isinstance(payload, dict) or not isinstance(payload.get("profile"), dict):
        raise TypeError("Model response missing profile")
    supplied = payload.get("evidence")
    if not isinstance(supplied, list) or len(supplied) > 400:
        raise ValueError("Model response missing bounded evidence")
    normalized, contact_indexes = _normalize_model(payload["profile"])
    supported = _supported_model_fields(normalized)
    validated = validate_extracted_profile(supported)
    profile = validated.profile
    document = profile.model_dump(
        mode="json", by_alias=True, exclude_unset=True, exclude_none=True
    )
    timeline = {}
    platform = {}
    if not (payload.get("multiplePeople") or payload.get("notResume")) and not any(
        "多人" in notice or "非简历" in notice for notice in source.warnings
    ):
        timeline = timeline_evidence(document, source, _range, fill=True)
        if timeline:
            profile = ResumeProfile.model_validate(document)
        if source.extraction_complete:
            platform = platform_descriptions(source.value, document.get("work"))
    leaves = dict(_leaves(document))
    # Compare original row numbers before compaction. A removed row's proof
    # must never be attributed to the next row at its new index.
    omitted_paths = {path for path, _ in _leaves(normalized)} - {
        path for path, _ in _leaves(supported)
    }
    removed_contacts = None in contact_indexes.values()
    employment_source = _employment_date_source(source)
    proof = timeline.copy()
    # A cloud mapper returns decoded JSON string values. Retain a literal
    # scalar proof only when the platform row and the field agree exactly.
    for index, desc in platform.items():
        path = f"work.{index}.responsibilities"
        if leaves.get(path) == desc.value:
            proof[path] = source.evidence(path, desc.quote, desc.offset)
    mismatch = False
    for item in supplied:
        if (
            not isinstance(item, dict)
            or not isinstance(item.get("field"), str)
            or not isinstance(item.get("quote"), str)
        ):
            mismatch = True
            continue
        path = _canonical_path(item["field"])
        if not constants.CLEAN_EVIDENCE_PATH.fullmatch(path):
            mismatch = True
            continue
        if path.rsplit(".", 1)[-1] in constants.DO_NOT_PREDICT:
            continue
        if path.startswith("contacts."):
            index, dot, field = path.removeprefix("contacts.").partition(".")
            if not dot or not index.isdecimal() or int(index) not in contact_indexes:
                mismatch = True
                continue
            new_index = contact_indexes[int(index)]
            if new_index is None:
                continue
            path = f"contacts.{new_index}.{field}"
        if path in omitted_paths:
            continue
        path = validated.path(path)
        if (
            path is None
            or path in timeline
            or (path in proof and path.endswith(".responsibilities") and platform)
        ):
            continue
        evidence = item["quote"]
        employment_date = path in {"basic.workStartYear", "basic.workStartMonth"} or (
            path.startswith("work.")
            and path.endswith(
                (".startDate", ".endDate", ".startPrecision", ".endPrecision")
            )
        )
        body = employment_source if employment_date else source.value
        if (
            path not in leaves
            or not evidence.strip()
            or len(evidence) > 1000
            or evidence not in body
            or not _value_evidence(path, leaves[path], evidence, leaves)
        ):
            mismatch = True
            continue
        if body.count(evidence) > 1 and path.startswith(
            ("work.", "education.", "projects.")
        ):
            mismatch = True
            continue
        if (
            path.startswith("certificates.")
            and path.endswith(".certificateName")
            and not _supports_driver_credential(leaves[path], evidence, source.value)
        ):
            mismatch = True
            continue
        if path == "basic.currentLocation" and not _supports_current_location(
            leaves[path], evidence, source
        ):
            mismatch = True
            continue
        offset = body.find(evidence)
        if (
            path.startswith("contacts.")
            and path.endswith(".value")
            and leaves.get(path.removesuffix("value") + "contactType") == 1
        ):
            offset = _phone_quote_offset(body, evidence, leaves[path])
            if offset < 0:
                mismatch = True
                continue
        proof[path] = source.evidence(path, evidence, offset)
    mismatch = _scope_intent_proof(proof, leaves, source) or mismatch
    mismatch = _scope_education_mode_proof(proof, leaves, source) or mismatch
    _complete_proof(proof, leaves)
    warnings = []
    if payload.get("multiplePeople") is True:
        warnings.append("转写内容疑似多人合件，请核对姓名与经历归属。")
    if payload.get("notResume") is True:
        return ParseOutcome(
            profile=ResumeProfile(),
            failure_code="NOT_RESUME",
            failure_reason=constants.FAILURES["NOT_RESUME"],
        )
    if removed_contacts:
        warnings.append(constants.REVIEW_INVALID_CONTACT)
    removed_fields = bool(omitted_paths)
    if removed_fields:
        warnings.append(constants.REVIEW_UNSUPPORTED_FIELDS)
    validated.warn(warnings)
    expected = {
        name
        for name, value in leaves.items()
        if not (
            value in (False, 0) and name.endswith((".isPrimary", ".proficiencyCode"))
        )
    }
    gaps = expected - proof.keys()
    if (
        mismatch
        or gaps
        or (not proof and (removed_contacts or removed_fields or validated.issues))
    ):
        warnings.append(constants.REVIEW_PROOF)
        profile, proof = _remove_unverified(document, proof)
    return ParseOutcome(
        profile=profile,
        evidence=list(proof.values()),
        warnings=warnings,
        validation_issues=validated.issues
        + tuple(f"{path}:unverified" for path in sorted(gaps)),
    )


def _normalize_model(
    document: dict[str, Any],
) -> tuple[dict[str, Any], dict[int, int | None]]:
    def normalize(value: Any) -> Any:
        if isinstance(value, dict):
            return {
                _canonical_path(key): normalize(item) for key, item in value.items()
            }
        if isinstance(value, list):
            return [normalize(item) for item in value]
        return value.strip() if isinstance(value, str) else value

    document = normalize(document)

    def rows(section):
        items = document.get(section)
        return items if isinstance(items, list) else ()

    for section in ("education", "work", "projects"):
        for item in rows(section):
            if not isinstance(item, dict):
                continue
            for endpoint in ("start", "end"):
                date_field, precision = f"{endpoint}Date", f"{endpoint}Precision"
                source = item.get(date_field)
                if isinstance(source, str) and (typed := _date_info(source)):
                    item[date_field] = typed[0]
                    if precision not in item or item[precision] is None:
                        item[precision] = typed[1]
    for section in ("certificates", "awards"):
        for item in rows(section):
            if (
                isinstance(item, dict)
                and item.get("validUntil")
                and item.get("perpetual") == 1
            ):
                item.pop("perpetual")
    for item in rows("intents"):
        if isinstance(item, dict) and isinstance(item.get("salaryText"), str):
            for key in (
                "salaryCurrency",
                "salaryPeriod",
                "salaryMin",
                "salaryMax",
                "salaryMonths",
            ):
                item.pop(key, None)
            item.update(_salary_fields(item["salaryText"]))
    index_by_contact = {}
    if isinstance(contacts := document.get("contacts"), list):
        retained = []
        for index, contact in enumerate(contacts):
            if not isinstance(contact, dict) or not (
                value := _model_contact_value(contact)
            ):
                index_by_contact[index] = None
                continue
            index_by_contact[index] = len(retained)
            retained.append({**contact, "value": value})
        document["contacts"] = retained
    return document, index_by_contact


def _model_contact_value(contact: dict) -> str | None:
    value, kind = contact.get("value"), contact.get("contactType")
    if (
        not isinstance(value, str)
        or not value
        or len(value) > 320
        or type(kind) is not int
    ):
        return None
    if kind == 1:
        return normalize_phone(value)
    if (kind == 2 and EMAIL_RE.fullmatch(value)) or (
        kind == 3 and constants.WECHAT.fullmatch(value)
    ):
        return value
    return None


def _complete_proof(proof: dict[str, EvidenceItem], leaves: dict[str, Any]) -> None:
    rules = {
        "birthYear": ("birthMonth", "birthDay"),
        "birthMonth": ("birthYear", "birthDay"),
        "birthDay": ("birthYear", "birthMonth"),
        "workStartYear": ("workStartMonth",),
        "workStartMonth": ("workStartYear",),
        "startPrecision": ("startDate",),
        "endPrecision": ("endDate",),
        "isOngoing": ("startDate", "endDate"),
        "contactType": ("value",),
        "salaryCurrency": ("salaryText",),
        "salaryPeriod": ("salaryText",),
        "salaryMin": ("salaryText",),
        "salaryMax": ("salaryText",),
        "salaryMonths": ("salaryText",),
    }
    for path, value in leaves.items():
        parent, _, key = path.rpartition(".")
        if path in proof:
            continue
        for sibling in rules.get(key, ()):
            existing = proof.get(f"{parent}.{sibling}")
            if existing and _value_evidence(path, value, existing.quote, leaves):
                proof[path] = existing.model_copy(update={"field": path})
                break


def _remove_unverified(
    document: dict[str, Any], proof: dict[str, EvidenceItem]
) -> tuple[ResumeProfile, dict[str, EvidenceItem]]:
    required = {
        "contacts": {"contactType", "value"},
        "certificates": {"certificateName"},
        "awards": {"awardName"},
        "languages": {"languageName"},
        "skills": {"skillType", "skillName"},
        "links": {"linkType", "url"},
    }
    verified: dict[str, Any] = {}
    retained: dict[str, EvidenceItem] = {}
    work_indexes: dict[int, int] = {}

    def filter_fields(value: dict, prefix: str) -> dict:
        fields = {
            key: item for key, item in value.items() if f"{prefix}.{key}" in proof
        }
        for endpoint in ("start", "end"):
            day, precision = f"{endpoint}Date", f"{endpoint}Precision"
            if (day in fields) != (precision in fields):
                fields.pop(day, None)
                fields.pop(precision, None)
        return fields

    for section, content in document.items():
        if isinstance(content, dict):
            group = filter_fields(content, section)
            if section == "basic":
                if not {"birthYear", "birthMonth"} <= group.keys():
                    group.pop("birthDay", None)
                if "workStartYear" not in group:
                    group.pop("workStartMonth", None)
            verified[section] = group
            for key in group:
                path = f"{section}.{key}"
                retained[path] = proof[path]
    for section in (
        "contacts",
        "education",
        "intents",
        "work",
        "projects",
        "certificates",
        "awards",
        "languages",
        "skills",
        "links",
    ):
        group = verified[section] = []
        for index, candidate in enumerate(document.get(section, [])):
            prefix = f"{section}.{index}"
            fields = filter_fields(candidate, prefix)
            if not fields or required.get(section, set()) - fields.keys():
                continue
            if section == "work":
                work_indexes[index] = len(group)
            if section == "projects" and "workIndex" in fields:
                target = fields.pop("workIndex")
                if target in work_indexes:
                    fields["workIndex"] = work_indexes[target]
                elif not fields:
                    continue
            for key in fields:
                path = f"{section}.{len(group)}.{key}"
                retained[path] = proof[f"{prefix}.{key}"].model_copy(
                    update={"field": path}
                )
            group.append(fields)
    return ResumeProfile.model_validate(verified), retained
