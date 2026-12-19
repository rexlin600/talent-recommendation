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
    is_employer_placeholder,
    is_empty_work_label,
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
    print_quote: str | None = None
    summary: bool = False
    job_header: str | None = None
    skill_tags: str | None = None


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
    "初中及以下",
    "中专/中技",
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
            if (
                subtitle
                and combined.startswith(title)
                and subtitle in combined[len(title) :]
            ):
                combined = combined[
                    : combined.index(subtitle, len(title)) + len(subtitle)
                ]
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
        records = _nodes(root, container)[:limit]
        copies = (
            _nodes(root, "new-work-experiences-print__item")
            if container == "new-work-experiences__item"
            else []
        )
        for number, record in enumerate(records):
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
                print_quote = None
                job_header = skill_tags = None
                if container == "new-work-experiences__item":
                    job_header = _text(
                        _only(record, "new-work-experiences__work-job"), render
                    )
                    skill_tags = _text(
                        _only(record, "new-resume-detail-skill-tags"), render
                    )
                if copies and len(copies) == len(records) and row_quote:
                    printed = _clean_quote(_text(copies[number], render))
                    if _work_copy_key(printed) == _work_copy_key(row_quote):
                        print_quote = printed
                result.extend(
                    HtmlObservation(
                        section,
                        index,
                        field,
                        value,
                        field_quotes.get(field, value),
                        row_quote=row_quote,
                        print_quote=print_quote if field == "positionTitle" else None,
                        job_header=job_header if field == "positionTitle" else None,
                        skill_tags=skill_tags if field == "positionTitle" else None,
                    )
                    for field, value in values
                )
                index += 1
            if index == limit:
                break
        if result:
            return result
    return []


def _work_copy_key(text: str) -> str:
    # Screen subtitles use parentheses; print subtitles use line breaks and a dot.
    return re.sub(r"[()·]", "", resume_compact_key(text))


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


_ALTERNATE_HEADERS = (
    ("resume-basic__name-wrap", "resume-basic__name"),
    ("base-info-single-detial", "name-box"),
)


def _name_observations(root, render, name):
    # Mixed exports can contain a second candidate in the print or chat view.
    key = resume_lookup_key(name)
    for css in ("print-basic-info__name", *(field for _, field in _ALTERNATE_HEADERS)):
        for node in _nodes(root, css):
            if (value := _text(node, render)) and resume_lookup_key(value) != key:
                return []
    return [HtmlObservation("basic", 0, "name", name, name)]


def _alternate_html_observations(root, render) -> tuple[HtmlObservation, ...]:
    for header_class, name_class in _ALTERNATE_HEADERS:
        header = _only(root, header_class)
        if header is None:
            continue
        name = _text(_only(header, name_class), render)
        if not name or len(name) > 128 or "\n" in name:
            continue
        observations = _name_observations(root, render, name)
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
            observations.extend(_legacy_header(root, header, render))
            observations.extend(_legacy_intents(root, render))
            observations.extend(_legacy_timeline_rows(root, render))
        return tuple(observations)
    return ()


def _legacy_header(root, name_wrap, render):
    """Only the identified applicant's header owns these unlabelled chips."""
    header = _only(root, "resume-basic-tips")
    if header is None or header not in name_wrap.iterancestors():
        return
    homes, levels = {}, set()
    for node in _nodes(header, "resume-basic__chip"):
        quote = _text(node, render)
        for field, value in html_age_values(quote).items():
            yield HtmlObservation("basic", 0, field, value, quote)
        if (gender := gender_from_text(quote)) is not None:
            yield HtmlObservation("basic", 0, "genderCode", gender, quote)
        match = _CURRENT_HOME.fullmatch(resume_text(quote))
        if match and _HOME_FIELDS[match[1]] == "currentLocation":
            place = match[2].strip()
            if re.fullmatch(r"[㐀-鿿A-Za-z][㐀-鿿A-Za-z ·/—-]{1,126}", place):
                homes[place] = quote
        if _education_level_cell(quote):
            levels.add(quote)
    if len(homes) == 1:
        place, quote = next(iter(homes.items()))
        yield HtmlObservation("basic", 0, "currentLocation", place, quote)
    # A self-reported level is a separate statement. Never attach it to an
    # arbitrary school or infer graduation, study mode or a period.
    if len(levels) == 1 and not any(
        _text(_only(block, "resume-content__title"), render) == "教育经历"
        for block in _nodes(root, "resume-content__section")
    ):
        level = next(iter(levels))
        yield HtmlObservation("education", 0, "_education", level, level)


def _legacy_intents(root, render):
    """One card per option. Retain empty chip positions and the card's quote."""
    index = 0
    for block in _nodes(root, "resume-content__section"):
        title = _text(_only(block, "resume-content__title"), render)
        if title not in {"求职期望", "求职意向"}:
            continue
        for main in _nodes(block, "resume-content__main"):
            card = main.getparent()
            if card is None or _only(card, "resume-content__main") is not main:
                continue
            cells = list(main.iterchildren("span"))
            job = _text(cells[0], render) if cells else ""
            chips = [_text(n, render) for n in _nodes(card, "resume-content__chip")]
            if not job or len(job) > 192 or len(chips) != 3:
                continue
            city, industry, kind = chips
            values = [("expectedTitle", job)]
            if city and city not in {"不限", "全国"}:
                values.append(("expectedCity", city))
            if industry and industry not in {"不限", "行业不限"}:
                values.append(("expectedIndustry", industry))
            if kind:
                values.append(("_job_type", kind))
            quote = _intent_row_quote(card, values, render)
            if not quote:
                continue
            for field, value in values:
                yield HtmlObservation(
                    "intents", index, field, value, value, row_quote=quote
                )
            index += 1
            if index == _MAX_ROWS["intents"]:
                return


def _summary_school(row):
    return "summary-school-row" in row.classes or bool(
        _nodes(row, "shool") or _nodes(row, "school")
    )


def _summary_time_column(container, details):
    # This export renders the two columns as separate lists. Empty jobs
    # occupy a slot too. Never zip a shifted or unrelated list of dates.
    parent = container.getparent()
    if "detail-list" not in parent.classes:
        return []
    column = _only(parent.getparent(), "time-list")
    times = _only(column, "time-content") if column is not None else None
    if times is None:
        return []
    dates = list(times.iterchildren("li"))
    if len(dates) != len(details) or any(
        _summary_school(a) != _summary_school(b)
        for a, b in zip(dates, details, strict=True)
    ):
        return []
    return dates


def _boss_summary_rows(container, render):
    rows = defaultdict(int)
    details = list(container.iterchildren("li"))
    dates = _summary_time_column(container, details)
    for number, row in enumerate(details[:100]):
        quote = _text(_only(row, "value"), render)
        if is_empty_work_label(quote):
            yield HtmlObservation("work", 0, "_empty", "", quote, summary=True)
            continue
        cells = [cell.strip() for cell in quote.split(" · ")]
        if (
            _summary_school(row)
            or (len(cells) >= 3 and _education_level_cell(cells[2]))
            or (len(cells) == 2 and _education_level_cell(cells[1]))
        ):
            section = "education"
            if len(cells) < 2:
                continue
            level_index = 2 if len(cells) >= 3 else 1
            fields = [
                (
                    "schoolName",
                    cells[0] if not _education_level_cell(cells[0]) else None,
                ),
                ("majorName", cells[1] if level_index == 2 else None),
                ("_education", _education_level_cell(cells[level_index])),
                *_education_mode_parts(cells[level_index:]),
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
                    summary=True,
                )
        date_row = dates[number] if dates else row
        if period := _text(_only(date_row, "time"), render):
            yield HtmlObservation(
                section, index, "_period", period, period, summary=True
            )


_LEGACY_DATE = (
    r"(?:19\d{2}|20\d{2}|2100)(?:年|[年./-]\d{1,2}(?:月|[月./-]\d{1,2}日?)?)?"
)
_LEGACY_PERIOD = re.compile(
    rf"{_LEGACY_DATE}\s*(?:[-~—–至到]\s*(?:{_LEGACY_DATE}|至今|现在)|至今)"
)
_LEGACY_ROLE_ONLY = "resume-content__main:position-only"


def _legacy_work_fields(main, render):
    spans = list(main.iterchildren("span"))
    if not spans:
        return
    cells = [_text(span, render) for span in spans]
    # The employer slot can be absent. The remaining spans then hold the
    # primary job title and, optionally, its parenthesized specialization.
    company = ""
    if "is-mr-16" in spans[0].classes or (
        len(cells) > 1 and not cells[1].startswith(("（", "("))
    ):
        company = cells.pop(0)
        if company:
            yield "companyName", company
    if not cells or not cells[0]:
        return
    title = cells[0]
    if len(cells) == 2 and re.fullmatch(r"\(.+\)", resume_text(cells[1])):
        combined = _text(main, render).removeprefix(company).strip()
        if resume_compact_key(combined) == resume_compact_key("".join(cells)):
            title = combined
    yield "positionTitle", title


def _legacy_industry(row, render):
    # The plain span before the chips is an industry. The salary chip can
    # have the same margin class, so both the parent and chip class matter.
    labels = [
        n
        for meta in _nodes(row, "is-mt-4")
        if _nodes(meta, "resume-content__chip")
        for n in meta.iterchildren("span")
        if "is-mr-16" in n.classes and "resume-content__chip" not in n.classes
    ]
    return _text(labels[0], render) if len(labels) == 1 else ""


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
            if section == "work":
                fields = dict(_legacy_work_fields(main, render))
            else:
                cells = [_text(child, render) for child in main.iterchildren("span")]
                if not cells or not cells[0]:
                    continue
                fields = {"schoolName": cells[0]}
                if len(cells) > 1:
                    fields["majorName"] = cells[1]
            if not fields:
                continue
            index = rows[section]
            rows[section] += 1
            row_quote = _clean_quote(_text(row, render))
            role_only = section == "work" and "companyName" not in fields
            if section == "work" and (industry := _legacy_industry(row, render)):
                fields["industryName"] = industry
            for field, value in fields.items():
                if value:
                    yield HtmlObservation(
                        section,
                        index,
                        field,
                        value,
                        value,
                        location=_LEGACY_ROLE_ONLY if role_only else None,
                        row_quote=row_quote,
                    )
            chips = [
                _text(node, render) for node in _nodes(row, "resume-content__chip")
            ]
            # Salary and degree chips share the period's class and can precede it.
            periods = {}
            for chip in chips:
                period = _PERIOD_DURATION.sub(
                    "", resume_text(chip).replace("(不到", "(")
                )
                if _LEGACY_PERIOD.fullmatch(period):
                    periods[period] = chip
            if len(periods) == 1:
                period, quote = periods.popitem()
                yield HtmlObservation(
                    section, index, "_period", period, quote, row_quote=row_quote
                )
            if section == "education":
                for chip in chips:
                    if level := _education_level_cell(chip):
                        yield HtmlObservation(
                            section,
                            index,
                            "_education",
                            level,
                            chip,
                            row_quote=row_quote,
                        )
                        break
                for field, value in _education_mode_parts(chips):
                    yield HtmlObservation(
                        section, index, field, value, value, row_quote=row_quote
                    )
            if section == "work" and (content := _text(_only(row, "is-pre"), render)):
                # The model may have divided this text between responsibilities
                # and workContent. Keep the local fallback out of cloud overlays.
                yield HtmlObservation(section, index, "workContent", content, content)


def _legacy_tenure(job):
    if not job.get("startDate") or not (job.get("endDate") or job.get("isOngoing")):
        return None
    return (
        job["startDate"],
        job.get("startPrecision"),
        job.get("endDate"),
        job.get("endPrecision"),
        bool(job.get("isOngoing")),
    )


def _repair_legacy_work_rows(data, source, evidence, rows):
    """Undo a cloud split only when one complete tenure and its quotes agree."""
    titles = {
        item.row: item
        for item in source.html_observations
        if item.location == _LEGACY_ROLE_ONLY and item.field == "positionTitle"
    }
    if not titles or not data.get("work"):
        return
    periods = {
        index: _legacy_tenure({k: value[0] for k, value in fields.items()})
        for index, fields in rows.items()
    }
    by_period = defaultdict(list)
    for index, job in enumerate(data["work"]):
        by_period[_legacy_tenure(job)].append(index)
    proof = {item.field: item.quote for item in evidence}
    for index, title in titles.items():
        period = periods.get(index)
        if not period or list(periods.values()).count(period) != 1:
            continue
        matches = by_period[period]
        if len(matches) != 1 or "positionTitle" not in rows[index]:
            continue
        job = data["work"][matches[0]]
        company = job.get("companyName")
        if not company or job.get("companyId") or source.value.count(company) != 1:
            continue
        path = f"work.{matches[0]}"
        quote = proof.get(f"{path}.companyName")
        if not quote or company not in quote or quote not in title.row_quote:
            continue
        role = job.get("positionTitle") or ""
        if role:
            role_quote = proof.get(f"{path}.positionTitle")
            if (
                not role_quote
                or role not in role_quote
                or role_quote not in title.row_quote
            ):
                continue
        industry = rows[index].get("industryName")
        if not (
            resume_compact_key(company + role) == resume_compact_key(title.value)
            or (industry and company == industry[0] and role == title.value)
        ):
            continue
        removed = {"companyName"}
        if role != title.value:
            removed.add("positionConceptCode")
        for key in removed:
            job.pop(key, None)
        stale = {f"{path}.{key}" for key in removed}
        evidence[:] = [item for item in evidence if item.field not in stale]
        _apply_observed(
            job, source, evidence, path, {"positionTitle": rows[index]["positionTitle"]}
        )


def _chat_observations(root, render):
    # A conversation can include the recruiter's details. Only a system exchange
    # card has separate, independently checkable owner and account fields.
    chats = _nodes(root, "chat-message-list") + _nodes(root, "chat-record-boss")
    for chat in chats:
        if text := _clean_quote(_text(chat, render)):
            yield HtmlObservation("contacts", 0, "chat", "", text)
    if len(chats) != 1:
        return
    card = _only(chats[0], "contact-copy")
    if card is None or not any(
        "item-system" in e.classes for e in card.iterancestors()
    ):
        return
    value = _text(_only(card, "number"), render)
    title = _text(_only(card, "message-card-top-title"), render)
    if value and title:
        yield HtmlObservation("contacts", 0, "exchange", value, title)


def collect_html_observations(
    root: HtmlElement, render: Callable[[HtmlElement], str]
) -> tuple[HtmlObservation, ...]:
    notices = (
        HtmlObservation("contacts", 0, "notice", "", text)
        for node in _nodes(root, "resume-basic-new__contacts-tip")
        if (text := _clean_quote(_text(node, render)))
    )
    return (
        *_resume_observations(root, render),
        *_chat_observations(root, render),
        *notices,
    )


def _resume_observations(root, render) -> tuple[HtmlObservation, ...]:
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
    observations = _name_observations(root, render, candidate_name)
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
        if (
            item.section == "contacts"
            or item.field == "_empty"
            or (item.section == "basic" and item.field in DEMOGRAPHIC_FIELDS)
        ):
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


def _remove_project_copies(data, evidence, observations, parse_range):
    """Remove a project heading repeated in the narrative and project list."""
    projects = data.get("projects", [])
    if len(projects) < 2:
        return
    # Scope to a unique template name and full period. Different duties,
    # employer references or time precision are independently useful facts.
    names = {
        o.row: o.value
        for o in observations
        if o.section == "projects" and o.field == "projectName"
    }
    periods = [
        (names[o.row], parse_range(_PERIOD_DURATION.sub("", resume_text(o.value))))
        for o in observations
        if o.section == "projects" and o.field == "_period" and o.row in names
    ]
    keep = []
    for i, project in enumerate(projects):
        if not project.get("startDate") or not project.get("endDate"):
            keep.append(i)
            continue
        unique = (
            sum(
                name == project.get("projectName")
                and all(
                    period.get(field) == project.get(field)
                    for field in (
                        "startDate",
                        "startPrecision",
                        "endDate",
                        "endPrecision",
                    )
                )
                for name, period in periods
            )
            == 1
        )
        if not unique or not any(
            project.items() < other.items() or (j < i and project == other)
            for j, other in enumerate(projects)
        ):
            keep.append(i)
    if len(keep) == len(projects):
        return
    data["projects"] = [projects[i] for i in keep]
    paths = {
        f"projects.{old}.{k}": f"projects.{new}.{k}"
        for new, old in enumerate(keep)
        for k in projects[old]
    }
    evidence[:] = [
        item.model_copy(update={"field": paths[item.field]})
        if item.field in paths
        else item
        for item in evidence
        if not item.field.startswith("projects.") or item.field in paths
    ]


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
        _remove_project_copies(data, evidence, observations, parse_range)
        has_abilities = any(item.field == "abilityName" for item in observations)
        observations = [
            item
            for item in observations
            if (
                item.section in {"work", "education"}
                and (item.row_quote or item.summary)
            )
            or (item.section == "projects" and not data.get("projects"))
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
    if cloud_result:
        _repair_legacy_work_rows(data, source, evidence, observed.get("work", {}))
    if any(item.summary for item in observations):
        _clean_summary(data, observations, evidence, cloud_result)
    old_work = data.get("work")
    work_indexes = None
    for section, rows in observed.items():
        if section in _ANCHORS:
            contexts = (
                {
                    item.row: item.row_quote or item.quote
                    for item in observations
                    if item.section == section and item.field != "_empty"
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


def _clean_summary(data, observations, evidence, cloud_result):
    # A generic label parser can read the chat following "工作经历" as
    # work content. An explicit empty slot is not a work experience.
    if (
        not cloud_result
        and any(i.field == "_empty" for i in observations)
        and not any(
            i.section == "work" and i.field == "companyName" for i in observations
        )
    ):
        data.pop("work", None)
        evidence[:] = [item for item in evidence if not item.field.startswith("work.")]
        for project in data.get("projects", []):
            project.pop("workIndex", None)
        evidence[:] = [
            item for item in evidence if not item.field.endswith(".workIndex")
        ]
    for index, row in enumerate(data.get("education", [])):
        for key in ("schoolName", "majorName"):
            if key in row and _education_level_cell(row[key]):
                del row[key]
                path = f"education.{index}.{key}"
                evidence[:] = [item for item in evidence if item.field != path]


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
    same_period = (
        "startDate" in old
        and (old.get("endDate") or old.get("isOngoing"))
        and all(
            old.get(k) == fields.get(k, (None,))[0] for k in ("startDate", "endDate")
        )
    )
    if anchor in old:
        if anchor not in fields:
            return None
        value, quote, _ = fields[anchor]
        if resume_lookup_key(old[anchor]) not in {
            resume_lookup_key(value),
            resume_lookup_key(quote),
        }:
            return None
    elif (
        not same_period
        and not any(item.quote in row_quote for item in evidence.values())
        and not (
            old
            and all(
                key in fields and value == fields[key][0]
                for key, value in old.items()
                if not key.endswith("ConceptCode")
            )
        )
    ):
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
            elif (
                same_period
                and anchor in old
                and re.fullmatch(r"[^()]+\(" + re.escape(cloud) + r"\)", template)
            ):
                pass
            elif not re.fullmatch(re.escape(cloud) + r"\s*\(.+\)", template):
                return None
    if "workContent" in old and "workContent" in fields:
        cloud_content = resume_lookup_key(old["workContent"])
        template_content = resume_lookup_key(fields["workContent"][0])
        if template_content != cloud_content and template_content in cloud_content:
            overlay.pop("workContent")
    if "responsibilities" in old and "workContent" in fields:
        # A model quote may run into the next employer's empty slot.
        content = resume_compact_key(fields["workContent"][0])
        duties = resume_compact_key(old["responsibilities"])
        if (
            content
            and duties.startswith(content)
            and is_employer_placeholder(duties[len(content) :])
        ):
            overlay["responsibilities"] = fields["workContent"]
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


def _work_fragment(old, row, header):
    """Recognize model rows made entirely of one job's displayed attributes."""
    if not header or not header.job_header or old.get("companyId"):
        return False
    if any(
        key in old and old[key] != row.get(key)
        for key in (
            "startDate",
            "startPrecision",
            "endDate",
            "endPrecision",
            "isOngoing",
        )
    ):
        return False
    title = resume_compact_key(header.job_header)
    tags = resume_compact_key(header.skill_tags or "")
    employer = resume_compact_key(row.get("companyName", ""))
    content = resume_compact_key(row.get("workContent", ""))
    company = resume_compact_key(old.get("companyName", ""))
    job = resume_compact_key(old.get("positionTitle", ""))
    if not (job or old.get("industryName")):
        return False
    if (
        company
        and company not in employer
        and company not in title
        and company not in tags
        and not (company == content and job and job in title and old.get("startDate"))
    ):
        return False
    if job and job not in title and job not in tags:
        return False
    slots = {
        "industryName": (tags,),
        "roleName": (title,),
        "workContent": (content, title, tags),
        "responsibilities": (content, tags),
        "workAchievements": (content,),
    }
    for key, value in old.items():
        if key in {
            "companyName",
            "positionTitle",
            "isOngoing",
            "startDate",
            "startPrecision",
            "endDate",
            "endPrecision",
        } or key.endswith("ConceptCode"):
            continue
        if not any(resume_compact_key(value) in slot for slot in slots.get(key, ())):
            return False
    return True


def _embedded_work_copy(old, identities, evidence):
    """Reject a second job built from an employer list inside another job's description."""
    company, title = old.get("companyName"), old.get("positionTitle")
    if (
        not company
        or not title
        or old.keys()
        - {
            "companyName",
            "positionTitle",
            "positionConceptCode",
            "startDate",
            "startPrecision",
            "endDate",
            "endPrecision",
            "isOngoing",
        }
    ):
        return False
    owners = [row for row in identities if row.get("companyName") == company]
    if len(owners) != 1 or not {"companyName", "positionTitle"} <= evidence.keys():
        return False
    for row in identities:
        content = row.get("workContent", "")
        if row is owners[0] or not all(
            item.quote in content for item in evidence.values()
        ):
            continue
        # Retain any independently dated job. A period copied from a
        # different named employer in the same text cannot establish it.
        if any(
            other is not owners[0]
            and other.get("companyName")
            and other["companyName"] != company
            and other["companyName"] in content
            and (
                not old.get("startDate")
                and not old.get("endDate")
                and not old.get("isOngoing")
                or _legacy_tenure(old)
                and _legacy_tenure(old) == _legacy_tenure(other)
            )
            for other in identities
        ):
            return True
    return False


def _covering_copy(matches, options, prior, new):
    """Keep one evidenced row only when it covers every unambiguous copy."""
    if not matches or any(len(options[i]) != 1 for i in matches):
        return None
    if len(matches) == 1:
        return matches[0]
    expanded = {}
    for i in matches:
        overlay = {key: item[0] for key, item in options[i][new].items()}
        row = prior[i] | overlay
        if row.get("responsibilities") == row.get("workContent"):
            row.pop("responsibilities", None)
        expanded[i] = row
    return next(
        (
            i
            for i, candidate in expanded.items()
            if all(other.items() <= candidate.items() for other in expanded.values())
        ),
        None,
    )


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
    row_ids = [
        row
        for row, fields in rows.items()
        if anchor in fields
        or (section == "work" and "positionTitle" in fields)
        or (section == "education" and "educationLevel" in fields)
    ]
    observations = [rows[row] for row in row_ids]
    identities = [
        {key: info[0] for key, info in fields.items()} for fields in observations
    ]
    options = []
    headers = (
        {
            item.row: item
            for item in source.html_observations
            if item.section == "work" and item.job_header
        }
        if section == "work" and contexts is not None
        else {}
    )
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
        if contexts and len(matches) > 1:
            scoped = {
                n: overlay
                for n, overlay in matches.items()
                if any(
                    contexts[row_ids[n]] == item.quote
                    or (len(item.quote) > 10 and item.quote in contexts[row_ids[n]])
                    for item in old_evidence[index].values()
                )
            }
            if len(scoped) == 1:
                matches = scoped
        options.append(matches)
    indexes = {}
    for new, fields in enumerate(observations):
        current = {}
        matching = [
            old
            for old, choices in enumerate(options)
            if new in choices and len(choices) == 1
        ]
        path = f"{section}.{len(parsed)}"
        if contexts is None and len(matching) > 1:
            matching = []
        if (index := _covering_copy(matching, options, prior, new)) is not None:
            indexes.update(dict.fromkeys(matching, new))
            current.update(prior[index])
            fields = options[index][new]
            if (
                len(matching) > 1
                and "workContent" in fields
                and current.get("responsibilities") == fields["workContent"][0]
            ):
                current.pop("responsibilities")
                old_evidence[index].pop("responsibilities", None)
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
            if headers:
                if _embedded_work_copy(old, identities, old_evidence[index]):
                    continue
                fragments = [
                    n
                    for n, identity in enumerate(identities)
                    if _work_fragment(old, identity, headers.get(row_ids[n]))
                ]
                if len(fragments) == 1:
                    indexes[index] = fragments[0]
                    continue
            if (
                section == "work"
                and contexts is not None
                and old.keys() == {"positionTitle"}
            ):
                # A cloud result can contain just the line-broken print title
                # of a job already present in the screen copy.
                title = old["positionTitle"]
                aliases = [
                    item.row
                    for item in source.html_observations
                    if item.section == "work"
                    and item.print_quote
                    and item.row in row_ids
                    and title in item.print_quote
                    and anchor in rows[item.row]
                    and is_employer_placeholder(rows[item.row][anchor][0])
                    and _work_copy_key(title) == _work_copy_key(item.value)
                ]
                if len(aliases) == 1:
                    indexes[index] = row_ids.index(aliases[0])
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
