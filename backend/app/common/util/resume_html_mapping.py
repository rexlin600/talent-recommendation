"""Read field boundaries exposed by recognized HTML resume templates."""

from __future__ import annotations

import re
from collections import defaultdict
from collections.abc import Callable
from dataclasses import dataclass
from typing import TYPE_CHECKING
from urllib.parse import urlsplit

from lxml.html import HtmlElement
from pydantic import ValidationError

from app.common.constants import resume_parser_constants as constants
from app.common.util.resume_demographics import (
    DEMOGRAPHIC_FIELDS,
    HTML_GENDER_ICON_LOCATION,
    gender_from_text,
    html_age_values,
)
from app.common.util.resume_detail_mapping import PROFICIENCY_PROOF
from app.common.util.resume_education_mode import (
    EDUCATION_MODES,
    education_mode_proofs,
    education_modes,
    split_education_mode_suffix,
)
from app.common.util.resume_text_util import (
    resume_compact_key,
    resume_lookup_key,
    resume_text,
)
from app.schemas.resume.profile import Education, Work

if TYPE_CHECKING:
    from app.common.util.resume_file_util import SourceText
    from app.schemas.resume.response import EvidenceItem


@dataclass(frozen=True)
class HtmlObservation:
    section: str
    row: int
    field: str
    value: str | int
    quote: str
    location: str | None = None
    row_quote: str | None = None


# Each template variant lists a record container and its exact descendant class names.
_RECIPES = {
    "intents": (
        (
            "new-resume-purposes__item",
            {
                "expectedTitle": "new-resume-purposes__item-job",
                "expectedCity": "new-resume-purposes__item-city",
                "_job_type": "new-resume-purposes__item-type",
                "_salary": "new-resume-purposes__item-salary",
                "expectedIndustry": "new-resume-purposes__item-industry",
            },
        ),
        (
            "new-resume-purposes-print__item",
            {
                "expectedTitle": "new-resume-purposes-print__item-job",
                "expectedCity": "new-resume-purposes-print__item-city",
                "_job_type": "new-resume-purposes-print__item-type",
                "_salary": "new-resume-purposes-print__item-salaryprint",
                "expectedIndustry": "new-resume-purposes-print__item-industryprint",
            },
        ),
    ),
    "education": (
        (
            "new-education-experiences__item",
            {
                "schoolName": "new-education-experiences__item-name",
                "_period": "new-education-experiences__item-time",
                "_education_details": "new-education-experiences__item-bottom",
            },
        ),
        (
            "new-education-experiences-print__itemprintedu",
            {
                "schoolName": "new-education-experiences-print__itemprintedu-name",
                "_period": "new-education-experiences-print__itemprintedu-time",
                "_education_details": "new-education-experiences-print__itemprintedu-topp-bottom",
            },
        ),
    ),
    "work": (
        (
            "new-work-experiences__item",
            {
                "companyName": "new-work-experiences__work-name",
                "positionTitle": "new-work-experiences__work-job-title",
                "_period": "new-work-experiences__work-time",
                "workContent": "new-work-experiences__desc",
            },
        ),
        (
            "new-work-experiences-print__item",
            {
                "companyName": "new-work-experiences-print__workprint-title",
                "positionTitle": "new-work-experiences-print__workprint-jobp-title",
                "_period": "new-work-experiences-print__workprint-timeprint",
                "workContent": "new-work-experiences-print__descprint",
            },
        ),
    ),
    "projects": (
        (
            "new-project-experiences__item",
            {
                "projectName": "new-project-experiences__item-name",
                "_period": "new-project-experiences__item-time",
                "projectContent": "new-project-experiences__item-desc",
            },
        ),
        (
            "new-project-experiences-print__item",
            {
                "projectName": "new-project-experiences-print__item-name",
                "_period": "new-project-experiences-print__item-timeprint",
                "projectContent": "new-project-experiences-print__item-descprint",
            },
        ),
    ),
    "languages": (
        (
            "new-language-skills__item",
            {
                "languageName": "new-language-skills__item-name",
                "proficiencyText": "new-language-skills__item-content",
            },
        ),
        (
            "new-language-skills-print__itemprintlang",
            {
                "languageName": "new-language-skills-print__itemprintlang-name",
                "proficiencyText": "new-language-skills-print__itemprintlang-content",
            },
        ),
    ),
    "certificates": (
        (
            "new-resume-certificates__item",
            {"certificateName": "new-resume-certificates__item-name"},
        ),
        (
            "new-resume-certificates-print__item",
            {"certificateName": "new-resume-certificates-print__item-name"},
        ),
    ),
    "skills": (
        (
            "new-professional-skills__item",
            {
                "skillName": "new-professional-skills__item-name",
                "_proficiency": "new-professional-skills__item-tag",
                "_duration": "new-professional-skills__item-label",
            },
        ),
        (
            "new-professional-skills-print__itemprint",
            {
                "skillName": "new-professional-skills-print__itemprint-name",
                "_proficiency": "new-professional-skills-print__itemprint-tag",
                "_duration": "new-professional-skills-print__itemprint-label",
            },
        ),
    ),
}
_ANCHORS = {
    "intents": "expectedTitle",
    "education": "schoolName",
    "work": "companyName",
    "projects": "projectName",
    "languages": "languageName",
    "certificates": "certificateName",
    "skills": "skillName",
}
_ANCHOR_LABELS = {
    "intents": ("expected_title",),
    "education": ("school",),
    "work": ("company",),
    "projects": ("project",),
    "languages": ("language",),
    "certificates": ("certificate",),
    "skills": ("skill", "tool"),
}
_ANCHOR_PATTERNS = {
    section: constants.labelled_pattern(
        {label.casefold(): key for key in keys for label in constants.LABELS[key]}
    )
    for section, keys in _ANCHOR_LABELS.items()
}
_QUALIFIERS = {
    "work": ("startDate", "endDate", "positionTitle"),
    "education": ("startDate", "endDate", "majorName"),
    "projects": ("startDate", "endDate", "companyName"),
    "certificates": ("issuerName", "issuedOn"),
    "skills": ("skillType",),
}
_LIMITS = {
    "name": 128,
    "currentLocation": 128,
    "nativePlace": 128,
    "ethnicity": 64,
    "expectedCity": 128,
    "expectedIndustry": 128,
    "proficiencyText": 64,
    "abilityName": 64,
    "languageName": 96,
    "workContent": 16000,
    "projectContent": 16000,
    "summary": 16000,
}
_MAX_ROWS = {"intents": 30, "skills": 150}
_LEVELS = {
    "高中",
    "中专",
    "技校",
    "大专",
    "专科",
    "本科",
    "硕士",
    "博士",
    "高中及以下",
    "本科在读",
    "大专在读",
    "其他",
}
_CURRENT_HOME = re.compile(
    r"(现居住地|现居城市|现居|目前所在地|籍贯|民族)\s*[:：]?\s*(.+)$"
)
_PERIOD_DURATION = re.compile(
    r"\s*\((?:\d+\s*年\s*(?:\d+\s*个?月)?|\d+\s*个?月|\d+\s*天)\)\s*$"
)
_HOME_FIELDS = {
    "现居住地": "currentLocation",
    "现居城市": "currentLocation",
    "现居": "currentLocation",
    "目前所在地": "currentLocation",
    "籍贯": "nativePlace",
    "民族": "ethnicity",
}


def _nodes(element: HtmlElement, name: str) -> list[HtmlElement]:
    return element.find_class(name)


def _only(element: HtmlElement, name: str) -> HtmlElement | None:
    matches = _nodes(element, name)
    return matches[0] if len(matches) == 1 else None


def _text(element: HtmlElement | None, render: Callable[[HtmlElement], str]) -> str:
    return (
        render(element).strip()
        if element is not None and isinstance(element.tag, str)
        else ""
    )


def _education_parts(
    element: HtmlElement, render: Callable[[HtmlElement], str]
) -> list[tuple[str, str]]:
    parts = []
    for child in element.iterchildren("span"):
        if "print-line-dot" not in (child.get("class") or "").split() and (
            value := _text(child, render)
        ):
            parts.append(value)
    result = []
    if parts:
        level_index = 1 if len(parts) > 1 else 0
        level = _education_level_cell(parts[level_index])
        if level:
            if level_index:
                result.append(("majorName", parts[0]))
            result.append(("_education", level))
    return result + _education_mode_parts(parts)


def _education_level_cell(value: str) -> str | None:
    base, _ = split_education_mode_suffix(resume_lookup_key(value))
    return base if base in _LEVELS else None


def _education_mode_parts(cells: list[str]) -> list[tuple[str, str]]:
    return [
        ("_" + field, quote)
        for field, (_, quote) in education_mode_proofs(cells).items()
    ]


def _language_abilities(
    content: HtmlElement | None, render: Callable[[HtmlElement], str]
) -> list[tuple[str, str, str]]:
    if content is None:
        return []
    classes = (
        ("new-language-skills__item-label", "new-language-skills__item-tag"),
        (
            "new-language-skills-print__itemprintlang-label",
            "new-language-skills-print__itemprintlang-tag",
        ),
    )
    for label_class, grade_class in classes:
        printed = "-print__" in label_class
        abilities = []
        for label in _nodes(content, label_class):
            quote = _text(label, render)
            if not quote:
                continue
            grade = _text(_only(label, grade_class), render)
            if (
                printed
                and not grade
                and len(label) == 2
                and all(child.tag == "span" for child in label)
            ):
                prefix = _text(label[0], render)
                if prefix.endswith((":", "：")) and not label[1].get("class"):
                    grade = _text(label[1], render)
            prefix = quote.removesuffix(grade) if grade else quote
            ability = prefix.strip().rstrip(":：").strip() if prefix != quote else ""
            value = grade if ability else quote.rstrip("|") if printed else quote
            abilities.append((ability, " ".join(value.split()), quote))
        body = resume_compact_key(_text(content, render))
        recorded = resume_compact_key("".join(quote for _, _, quote in abilities))
        if printed:
            body, recorded = body.replace("|", ""), recorded.replace("|", "")
        if any(ability for ability, _, _ in abilities) and body == recorded:
            return abilities
    return []


def _intent_row_quote(record, values, render):
    rendered = _text(record, render)
    spans = [(rendered.find(value), len(value)) for _, value in values]
    if any(start < 0 for start, _ in spans):
        return None
    first = min(start for start, _ in spans)
    end = max(start + length for start, length in spans)
    return _clean_quote(rendered[first:end])


def _clean_quote(value: str) -> str:
    return constants.NO_MARKUP.sub(
        " ", value.replace("\r\n", "\n").replace("\r", "\n")
    ).strip()


def _work_field_text(field, element, render):
    if field == "companyName" and _nodes(element, "zhi-ma-strength-label"):
        # The company label and its accreditation badge are siblings.
        names = element.findall("span")
        if len(names) == 1:
            return _text(names[0], render)
    if field == "positionTitle":
        parent = element.getparent()
        if parent is not None and "new-work-experiences__work-job" in parent.classes:
            title = _text(element, render)
            subtitle = _text(
                _only(parent, "new-work-experiences__work-job-subtitle"), render
            )
            combined = _text(parent, render)
            if subtitle and resume_compact_key(combined) == resume_compact_key(
                title + subtitle
            ):
                return combined
    return _text(element, render)


def _collect_rows(
    root: HtmlElement, section: str, render: Callable[[HtmlElement], str]
) -> list[HtmlObservation]:
    for container, fields in _RECIPES[section]:
        result = []
        limit = _MAX_ROWS.get(section, 100)
        index = 0
        for record in _nodes(root, container)[:limit]:
            values = []
            field_quotes = {}
            for field, css in fields.items():
                element = _only(record, css)
                if element is None:
                    continue
                if field == "_education_details":
                    values.extend(_education_parts(element, render))
                    field_quotes["_education"] = _text(element, render)
                else:
                    value = (
                        _work_field_text(field, element, render)
                        if section == "work"
                        else _text(element, render)
                    )
                    if value:
                        values.append((field, value))
                        if field == "companyName":
                            field_quotes[field] = _text(element, render)
            if not any(field == _ANCHORS[section] for field, _ in values):
                continue
            if section == "languages" and (
                abilities := _language_abilities(
                    _only(record, fields["proficiencyText"]), render
                )
            ):
                name = dict(values)["languageName"]
                for ability, detail, quote in abilities[: limit - index]:
                    result.extend(
                        (
                            HtmlObservation(section, index, "languageName", name, name),
                            HtmlObservation(
                                section, index, "proficiencyText", detail, quote
                            ),
                        )
                    )
                    if ability:
                        result.extend(
                            (
                                HtmlObservation(
                                    section, index, "abilityName", ability, quote
                                ),
                                HtmlObservation(
                                    section, index, "_proficiency", detail, quote
                                ),
                            )
                        )
                    index += 1
            else:
                row_quote = None
                if section == "intents":
                    row_quote = _intent_row_quote(record, values, render)
                elif section in {"work", "education"}:
                    row_quote = _clean_quote(_text(record, render))
                result.extend(
                    HtmlObservation(
                        section,
                        index,
                        field,
                        value,
                        field_quotes.get(field, value),
                        row_quote=row_quote,
                    )
                    for field, value in values
                )
                index += 1
            if index == limit:
                break
        if result:
            return result
    return []


def _gender_icon(src: str) -> tuple[int, str] | None:
    try:
        url = urlsplit(src)
        if (
            url.scheme not in ("", "https")
            or url.username
            or url.password
            or url.port is not None
        ):
            return None
    except ValueError:
        return None
    if not re.fullmatch(r"fecdn[1-5]\.zhaopin\.cn", url.hostname or ""):
        return None
    directory, _, filename = url.path.rpartition("/")
    if directory != "/rd6_zhaopin_com/assets" or url.query or url.fragment:
        return None
    if match := re.fullmatch(
        r"gender-(male|female)(?:@2x)?(?:\.[0-9a-f]{32})?\.png", filename
    ):
        return (1 if match[1] == "male" else 2), filename
    return None


def _demographics(
    root: HtmlElement, candidate: str, render: Callable[[HtmlElement], str]
):
    for name in _nodes(root, "print-basic-info__name"):
        if resume_lookup_key(_text(name, render)) != candidate:
            continue
        parent = name.getparent()
        if parent is None:
            continue
        for meta in _nodes(parent, "print-basic-info__metaprint"):
            for child in meta.iter():
                quote = _text(child, render)
                if (gender := gender_from_text(quote)) is not None:
                    yield HtmlObservation("basic", 0, "genderCode", gender, quote)
    for header in _nodes(root, "resume-basic-new"):
        name = _only(header, "resume-basic-new__name")
        if resume_lookup_key(_text(name, render)) != candidate:
            continue
        for node in _nodes(header, "resume-basic-new__meta-item"):
            quote = _text(node, render)
            for field, value in html_age_values(quote).items():
                yield HtmlObservation("basic", 0, field, value, quote)
            if (gender := gender_from_text(quote)) is not None:
                yield HtmlObservation("basic", 0, "genderCode", gender, quote)
        for container in _nodes(header, "resume-basic-new__gender"):
            for image in container.iterdescendants("img"):
                if (proof := _gender_icon(image.get("src", ""))) is not None:
                    gender, quote = proof
                    yield HtmlObservation(
                        "basic",
                        0,
                        "genderCode",
                        gender,
                        quote,
                        HTML_GENDER_ICON_LOCATION,
                    )


def _alternate_html_observations(root, render) -> tuple[HtmlObservation, ...]:
    for header_class, name_class in (
        ("resume-basic__name-wrap", "resume-basic__name"),
        ("base-info-single-detial", "name-box"),
    ):
        header = _only(root, header_class)
        if header is None:
            continue
        name = _text(_only(header, name_class), render)
        if not name or len(name) > 128 or "\n" in name:
            continue
        observations = [HtmlObservation("basic", 0, "name", name, name)]
        if header_class == "base-info-single-detial":
            for child in header.iter():
                quote = _text(child, render)
                for field, value in html_age_values(quote).items():
                    observations.append(
                        HtmlObservation("basic", 0, field, value, quote)
                    )
            if (timeline := _only(root, "work-content")) is not None:
                observations.extend(_boss_summary_rows(timeline, render))
        else:
            observations.extend(_legacy_timeline_rows(root, render))
        return tuple(observations)
    return ()


def _boss_summary_rows(container, render):
    rows = defaultdict(int)
    for row in list(container.iterchildren("li"))[:100]:
        quote = _text(_only(row, "value"), render)
        cells = [cell.strip() for cell in quote.split(" · ")]
        if len(cells) >= 3 and (level := _education_level_cell(cells[2])):
            section = "education"
            fields = [
                ("schoolName", cells[0]),
                ("majorName", cells[1]),
                ("_education", level),
                *_education_mode_parts(cells[2:]),
            ]
        elif len(cells) == 2:
            section = "work"
            fields = list(zip(("companyName", "positionTitle"), cells, strict=True))
        else:
            continue
        index = rows[section]
        rows[section] += 1
        for field, value in fields:
            if value:
                yield HtmlObservation(
                    section,
                    index,
                    field,
                    value,
                    value if field[1:] in EDUCATION_MODES else quote,
                )
        if period := _text(_only(row, "time"), render):
            yield HtmlObservation(section, index, "_period", period, period)


def _legacy_timeline_rows(root, render):
    rows = defaultdict(int)
    for container in _nodes(root, "resume-content__section"):
        title = _text(_only(container, "resume-content__title"), render)
        if title not in {"工作经历", "教育经历"}:
            continue
        section = "education" if title == "教育经历" else "work"
        for row in _nodes(container, "km-timeline__item")[: 100 - rows[section]]:
            main = _only(row, "resume-content__main")
            if main is None:
                continue
            cells = [_text(child, render) for child in main.iterchildren("span")]
            if not cells or not cells[0]:
                continue
            index = rows[section]
            rows[section] += 1
            field = "schoolName" if section == "education" else "companyName"
            yield HtmlObservation(section, index, field, cells[0], cells[0])
            if len(cells) > 1:
                value = (
                    cells[1] if section == "education" else cells[-1].strip("()（） ")
                )
                if value:
                    field = "majorName" if section == "education" else "positionTitle"
                    yield HtmlObservation(
                        section,
                        index,
                        field,
                        value,
                        cells[1] if section == "education" else cells[-1],
                    )
            chips = [
                _text(node, render) for node in _nodes(row, "resume-content__chip")
            ]
            if chips:
                yield HtmlObservation(section, index, "_period", chips[0], chips[0])
            if section == "education" and len(chips) > 1:
                if level := _education_level_cell(chips[1]):
                    yield HtmlObservation(section, index, "_education", level, chips[1])
                for field, value in _education_mode_parts(chips[1:]):
                    yield HtmlObservation(section, index, field, value, value)
            if section == "work" and (content := _text(_only(row, "is-pre"), render)):
                yield HtmlObservation(section, index, "workContent", content, content)


def collect_html_observations(
    root: HtmlElement, render: Callable[[HtmlElement], str]
) -> tuple[HtmlObservation, ...]:
    candidate_names = {
        resume_lookup_key(value): value
        for element in _nodes(root, "resume-basic-new__name")
        if (value := _text(element, render)) and len(value) <= 128 and "\n" not in value
    }
    if not candidate_names:
        return _alternate_html_observations(root, render)
    if len(candidate_names) != 1:
        return ()
    candidate_name = next(iter(candidate_names.values()))
    observations = [HtmlObservation("basic", 0, "name", candidate_name, candidate_name)]
    observations.extend(_demographics(root, next(iter(candidate_names)), render))
    for meta in _nodes(root, "resume-basic-new__meta-item"):
        quote = _text(meta, render)
        if match := _CURRENT_HOME.fullmatch(resume_text(quote)):
            marker, value = match.groups()
            if value.strip():
                observations.append(
                    HtmlObservation(
                        "basic", 0, _HOME_FIELDS[marker], value.strip(), quote
                    )
                )
    for section in _RECIPES:
        observations.extend(_collect_rows(root, section, render))
    for css in (
        "resume-section-self-evaluation",
        "resume-section-self-evaluationprint",
    ):
        if value := _text(_only(root, css), render):
            observations.append(
                HtmlObservation("evaluation", 0, "summary", value, value)
            )
            break
    return tuple(observations)


def _observation_fields(
    observation: HtmlObservation,
    parsers: dict[str, Callable[[str], dict]],
) -> dict:
    field, value = observation.field, observation.value
    if field == "_period":
        value = _PERIOD_DURATION.sub("", resume_text(value))
    if field in parsers:
        return parsers[field](value)
    if field[1:] in EDUCATION_MODES:
        key = field[1:]
        return {key: education_modes(value)[key]}
    if field == "_proficiency":
        code = next(
            (
                k
                for k, labels in PROFICIENCY_PROOF.items()
                if resume_lookup_key(value) in labels
            ),
            None,
        )
        return {"proficiencyCode": code} if code else {}
    if field == "_duration":
        # HTML template displays skill duration as a number of years.
        if match := re.fullmatch(r"(\d{1,3}(?:\.\d)?)\s*年", resume_lookup_key(value)):
            return {"yearsOfExperience": match[1]}
        return {}
    if field == "skillName":
        return {field: value[:192], "skillType": 1}
    return {field: value[: _LIMITS.get(field, 192)]}


def _observed_fields(source, observations, parsers):
    observed = defaultdict(dict)
    row_bounds = {}
    next_offset = defaultdict(int)
    for item in observations:
        if item.section == "basic" and item.field in DEMOGRAPHIC_FIELDS:
            continue
        quote = _clean_quote(item.quote[:1000]) if item.row_quote else item.quote[:1000]
        if not quote:
            continue
        if item.row_quote:
            row_key = (item.section, item.row)
            if row_key not in row_bounds:
                start = source.value.find(item.row_quote, next_offset[item.section])
                if start >= 0:
                    next_offset[item.section] = start + len(item.row_quote)
                row_bounds[row_key] = (start, next_offset[item.section])
            start, end = row_bounds[row_key]
            if start >= 0:
                position = source.value.find(quote, start, end)
            elif item.section in {"work", "education"}:
                continue
            else:
                position = source.value.find(quote)
                if (
                    position >= 0
                    and source.value.find(quote, position + len(quote)) >= 0
                ):
                    position = None
        else:
            position = source.value.find(quote)
        if position == -1:
            continue
        row = observed[item.section].setdefault(item.row, {})
        for key, value in _observation_fields(item, parsers).items():
            row.setdefault(key, (value, quote, position))
    return observed


def apply_html_mapping(
    data: dict,
    source: SourceText,
    evidence: list[EvidenceItem],
    *,
    parse_range: Callable[[str], dict],
    parse_salary: Callable[[str], dict],
    parse_education: Callable[[str], dict],
    parse_job_type: Callable[[str], dict],
    cloud_result: bool = False,
) -> None:
    observations = source.html_observations
    if cloud_result:
        has_abilities = any(item.field == "abilityName" for item in observations)
        observations = [
            item
            for item in observations
            if (item.section in {"work", "education"} and item.row_quote)
            or (item.section == "languages" and has_abilities)
        ]
    if not observations:
        return
    parsers = {
        "_period": parse_range,
        "_salary": parse_salary,
        "_education": parse_education,
        "_job_type": parse_job_type,
    }
    observed = _observed_fields(source, observations, parsers)
    old_work = data.get("work")
    work_indexes = None
    for section, rows in observed.items():
        if section in _ANCHORS:
            contexts = (
                {
                    item.row: item.row_quote
                    for item in observations
                    if item.section == section
                }
                if cloud_result and section in {"education", "work"}
                else None
            )
            indexes = _apply_collection(data, source, evidence, section, rows, contexts)
            if section == "work":
                work_indexes = indexes
        else:
            record = data.setdefault(section, {})
            _apply_observed(record, source, evidence, section, rows[0])
    if work_indexes is not None and old_work != data.get("work"):
        for index, project in enumerate(data.get("projects", [])):
            link = project.pop("workIndex", None)
            if link is None:
                continue
            if link in work_indexes:
                project["workIndex"] = work_indexes[link]
            else:
                field = f"projects.{index}.workIndex"
                evidence[:] = [item for item in evidence if item.field != field]


def _apply_observed(record, source, evidence, path, fields):
    for field, (value, quote, offset) in fields.items():
        field_path = f"{path}.{field}"
        if field in record and record[field] != value:
            evidence[:] = [item for item in evidence if item.field != field_path]
        if offset is not None and not any(
            item.field == field_path for item in evidence
        ):
            evidence.append(source.evidence(field_path, quote, offset))
        record[field] = value


def _matches(old: dict, new: dict, section: str) -> bool:
    anchor = _ANCHORS[section]
    if not old.get(anchor) or resume_lookup_key(old[anchor]) != resume_lookup_key(
        new.get(anchor, "")
    ):
        return False
    return all(
        key not in old
        or key not in new
        or resume_lookup_key(str(old[key])) == resume_lookup_key(str(new[key]))
        for key in _QUALIFIERS.get(section, ())
    )


def _cloud_overlay(old, fields, section, row_quote, evidence):
    """Select DOM fields compatible with this independently verified cloud row."""
    anchor = _ANCHORS[section]
    if anchor in old:
        value, quote, _ = fields[anchor]
        if resume_lookup_key(old[anchor]) not in {
            resume_lookup_key(value),
            resume_lookup_key(quote),
        }:
            return None
    elif not any(item.quote in row_quote for item in evidence.values()):
        return None

    overlay = fields.copy()
    for key in ("majorName", "isOngoing", "educationLevel", *EDUCATION_MODES):
        if key in fields and key in old and old[key] != fields[key][0]:
            return None
    if "positionTitle" in fields and "positionTitle" in old:
        cloud = resume_lookup_key(old["positionTitle"])
        template = resume_lookup_key(fields["positionTitle"][0])
        # One view can show just the main title, the other adds a subtitle.
        if cloud != template:
            if re.fullmatch(re.escape(template) + r"\s*\([^()]+\)", cloud):
                overlay.pop("positionTitle")
            elif not re.fullmatch(re.escape(cloud) + r"\s*\([^()]+\)", template):
                return None
    if "workContent" in old and "workContent" in fields:
        cloud_content = resume_lookup_key(old["workContent"])
        template_content = resume_lookup_key(fields["workContent"][0])
        if template_content != cloud_content and template_content in cloud_content:
            overlay.pop("workContent")
    for endpoint in ("start", "end"):
        day, precision = endpoint + "Date", endpoint + "Precision"
        if day not in old or day not in fields:
            continue
        common = min(old[precision], fields[precision][0])
        length = (4, 7, 10)[common - 1]
        if old[day][:length] != fields[day][0][:length]:
            return None
        if old[precision] > fields[precision][0]:
            overlay.pop(day)
            overlay.pop(precision)
    combined = old | {key: item[0] for key, item in overlay.items()}
    model = Work if section == "work" else Education
    try:
        model.model_validate(combined)
    except ValidationError:
        # Two valid partial dates can describe incompatible employment periods.
        return None
    return overlay


def _apply_collection(data, source, evidence, section, rows, contexts=None):
    anchor = _ANCHORS[section]
    prior = data.get(section, [])
    old_evidence = defaultdict(dict)
    for item in evidence:
        parts = item.field.split(".", maxsplit=2)
        if len(parts) == 3 and parts[0] == section and parts[1].isdigit():
            old_evidence[int(parts[1])][parts[2]] = item
    parsed = []
    current_evidence = []
    row_ids = [row for row, fields in rows.items() if anchor in fields]
    observations = [rows[row] for row in row_ids]
    identities = [
        {key: info[0] for key, info in fields.items()} for fields in observations
    ]
    options = []
    for index, old in enumerate(prior):
        matches = {}
        for new, fields in enumerate(observations):
            if contexts is None:
                if _matches(old, identities[new], section):
                    matches[new] = fields
            else:
                overlay = _cloud_overlay(
                    old, fields, section, contexts[row_ids[new]], old_evidence[index]
                )
                if overlay is not None:
                    matches[new] = overlay
        options.append(matches)
    indexes = {}
    for new, fields in enumerate(observations):
        current = {}
        matching = [old for old, choices in enumerate(options) if new in choices]
        path = f"{section}.{len(parsed)}"
        if len(matching) == 1 and len(options[matching[0]]) == 1:
            index = matching[0]
            indexes[index] = new
            current.update(prior[index])
            fields = options[index][new]
            current_evidence.extend(
                item.model_copy(update={"field": f"{path}.{key}"})
                for key, item in old_evidence[index].items()
                if key not in fields
            )
        _apply_observed(current, source, current_evidence, path, fields)
        parsed.append(current)
    if parsed:
        for index, old in enumerate(prior):
            if index in indexes:
                continue
            if contexts is None:
                explicit = old_evidence[index].get(anchor)
                if not explicit or not _ANCHOR_PATTERNS[section].match(
                    resume_text(explicit.quote)
                ):
                    continue
                if options[index] or any(
                    _matches(old, current, section) for current in parsed
                ):
                    continue
            elif any(old.items() <= identities[new].items() for new in options[index]):
                # A repeated fragment adds no facts. An ambiguous, independently
                # evidenced department or other detail stays on its own row.
                continue
            if len(parsed) >= _MAX_ROWS.get(section, 100):
                if contexts is not None:
                    return None  # Keep the validated cloud records and their evidence.
                break
            indexes[index] = len(parsed)
            path = f"{section}.{len(parsed)}"
            parsed.append(old)
            current_evidence.extend(
                item.model_copy(update={"field": f"{path}.{key}"})
                for key, item in old_evidence[index].items()
            )
        evidence[:] = [
            item for item in evidence if not item.field.startswith(f"{section}.")
        ]
        evidence.extend(current_evidence)
        data[section] = parsed
        return indexes
    return None
