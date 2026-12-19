"""Recover dated work and project headers using contiguous source excerpts."""

import re
from collections import Counter
from dataclasses import dataclass, replace

from app.common.constants.resume_parser_constants import ENUM_PROOF
from app.common.util.resume_file_util import SourceText
from app.common.util.resume_layout_mapping import (
    _PARTIAL_DATE,
    _SECTIONS,
    _raw_lines,
    _section_key,
)
from app.common.util.resume_study import study_header
from app.common.util.resume_text_util import resume_compact_key
from app.schemas.resume.response import EvidenceItem

_PERIOD = re.compile(
    rf"(?:(?:工作|任职|项目)(?:时间|周期|起止日期)\s*:\s*)?"
    rf"(?P<start>{_PARTIAL_DATE})\s*(?:[-~–—至到]+|to|(?=至今))\s*"
    rf"(?P<end>{_PARTIAL_DATE}|至今|现在|present|ongoing)",
    re.IGNORECASE,
)
# A single OCR line may contain all three columns. Only split unambiguous
# cells, never guess which words of a sentence belong to a company name.
_SEP = r"(?:\s*\|\s*|\s+)"
_PAIR = rf"(?P<first>[^\s|]+){_SEP}(?P<second>[^\s|]+)"
_INLINE = (
    re.compile(rf"{_PERIOD.pattern}{_SEP}{_PAIR}", re.IGNORECASE),
    re.compile(rf"{_PAIR}{_SEP}{_PERIOD.pattern}", re.IGNORECASE),
)
_COMPANY_LABEL = re.compile(
    r"^(?:所属公司|任职公司|工作单位|公司(?:名称)?|企业名称)\s*:\s*"
)
_TITLE_LABEL = re.compile(r"^(?:岗位|职位|职务|岗位名称|职位名称)\s*:\s*")
_PROJECT_LABEL = re.compile(r"^项目名称\s*:\s*")
_EMPLOYMENT = {
    label: code
    for code, labels in ENUM_PROOF["employmentType"].items()
    for label in labels
}
_JOB_TYPE = re.compile(r"\s*\((" + "|".join(_EMPLOYMENT) + r")\)$")
_ROLE = re.compile(
    r"(?:工程师|负责人|总监|经理|主管|组长|专员|助理|顾问|架构师|设计师|分析师|研究员|"
    r"开发|运营|销售|会计|教师|老师|店长|主播|导游|干事|实习生|engineer|manager|developer|director|lead)$",
    re.IGNORECASE,
)
_COMPANY = re.compile(
    r"(?:公司|集团|企业|工作室|事务所|研究院|医院|银行|科技|软件|数据|网络|信息技术|大学|"
    r"\b(?:Ltd|Inc|LLC)\.?)$",
    re.IGNORECASE,
)
_BODY = re.compile(
    r"^(?:项目描述|项目介绍|项目内容|项目职责|责任描述|主要成果|工作职责|工作内容|"
    r"主要职责|职责描述|工作描述|团队规模|技术栈|客户|甲方|合作方|服务客户|项目角色|"
    r"负责|参与|协助|主导|任职要求|岗位要求|团队协作|工作业绩)"
)
_OTHER_SECTIONS = {
    "技能特长",
    "个人技能",
    "职业技能",
    "荣誉证书",
    "奖励证书",
    "自我介绍",
    "专业能力",
}
_ANCHORS = {"work": "companyName", "projects": "projectName"}
_DATES = ("startDate", "startPrecision", "endDate", "endPrecision", "isOngoing")


@dataclass(frozen=True)
class _Entry:
    fields: dict
    quote: str
    offset: int
    match_only: bool = False


def _cells(section, first, second, jobs):
    if any(
        _section_key(cell) in _SECTIONS or _section_key(cell) in _OTHER_SECTIONS
        for cell in (first, second)
    ):
        return None
    if _BODY.match(first.text):
        return None
    if section == "work":
        company = _COMPANY_LABEL.sub("", first.text)
        title = _TITLE_LABEL.sub("", second.text)
        if study_header(company, title):
            return None
        fields = {}
        if suffix := _JOB_TYPE.search(title):
            fields["employmentType"] = _EMPLOYMENT[suffix[1]]
            title = title[: suffix.start()]
        if not (
            _ROLE.search(title)
            or _TITLE_LABEL.match(second.text)
            or fields
            or (
                _COMPANY.search(company) and not _BODY.match(title) and len(title) <= 32
            )
        ):
            return None
        fields["positionTitle"] = title
    else:
        title = _PROJECT_LABEL.sub("", first.text)
        company = _COMPANY_LABEL.sub("", second.text)
        if (
            _ROLE.search(company)
            or _BODY.match(company)
            or not (
                _COMPANY_LABEL.match(second.text)
                or _COMPANY.search(company)
                or any(
                    _company_match(job.fields["companyName"], company) for job in jobs
                )
            )
        ):
            return None
        fields = {"projectName": title}
    if any(
        not 2 <= len(text) <= 96
        or not re.search(r"[^\W\d_]", text)
        or re.search(r"[。；;：:\n]|\d{4}[./年-]\d", text)
        for text in (company, title)
    ):
        return None
    return fields | {"companyName": company}


def _header_at(lines, i, section_start, dates_first, match_only):
    line = lines[i]
    # A section badge can be transcribed alongside the first dated row.
    text = line.text
    if match_only and i == section_start:
        text = re.sub(r"^0[1-9]\s+|\s+0[1-9]$", "", text)
    for pattern in _INLINE:
        if match := pattern.fullmatch(text):
            first = replace(line, text=match["first"])
            second = replace(line, text=match["second"])
            return match, first, second, i, i
    # Never join two ranges, cross a heading, or concatenate arbitrary prose.
    for j in range(i, min(i + 3, len(lines))):
        if lines[j].offset - line.offset > 100:
            break
        period = _PERIOD.fullmatch(" ".join(part.text for part in lines[i : j + 1]))
        if not period:
            continue
        if dates_first is None:
            dates_first = i != section_start + 2
        start, stop = (i, j + 2) if dates_first else (i - 2, j)
        if start >= section_start and stop < len(lines):
            first, second = lines[j + 1 : j + 3] if dates_first else lines[i - 2 : i]
            return period, first, second, start, stop
        break
    return None


def _headers(source, parse_range):
    """Read a dated header and its adjacent cells within the same section."""
    lines = _raw_lines(source)
    result = {section: [] for section in _ANCHORS}
    seen = set()
    section = None
    match_only = False
    section_start = 0
    dates_first = None
    for i, line in enumerate(lines):
        # OCR may put the section number after the heading ("实习经历 02").
        key = re.sub(r"^\d{1,2}|\d{1,2}$", "", _section_key(line))
        if key in _SECTIONS or key in _OTHER_SECTIONS:
            section = _SECTIONS.get(key)
            match_only = section in {"internship", "practice"}
            if match_only:
                # Verify an existing work entry, never invent a job from a
                # campus activity or an education record.
                section = "work"
            section_start = i + 1
            dates_first = None
            continue
        if (
            section not in result
            or len(result[section]) >= 100
            or len(line.text) > 240
            or not re.search(r"\d{4}", line.text)
        ):
            continue
        if not (header := _header_at(lines, i, section_start, dates_first, match_only)):
            continue
        period, first, second, start, stop = header
        # The employer column can wrap below the title column. Only join
        # a lone suffix completing a legal company name on the next line.
        if section == "work" and start == stop and stop + 1 < len(lines):
            suffix = lines[stop + 1].text
            if (
                suffix in {"限公司", "公司", "司", "责任公司"}
                and (first.text + suffix).endswith(("有限公司", "有限责任公司"))
                and source.value[first.offset : lines[stop + 1].offset].count("\n") == 1
            ):
                first = replace(first, text=first.text + suffix)
                stop += 1
        fields = parse_range(f"{period['start']} - {period['end']}")
        if "startDate" not in fields or not (
            fields.get("endDate") or fields.get("isOngoing")
        ):
            continue
        cells = _cells(section, first, second, result["work"])
        if not cells:
            continue
        fields.update(cells)
        offset = lines[start].offset
        end = lines[stop].offset + len(lines[stop].raw)
        quote = source.value[offset:end]
        identity = (section, tuple(fields.items()))
        if (
            identity not in seen
            and len(quote) <= 500
            and not any(offset < boundary < end for _, boundary, _ in source.pages)
        ):
            # Keep adjacent tenures from borrowing each other's cells.
            if start != stop:
                dates_first = start == i
            seen.add(identity)
            result[section].append(_Entry(fields, quote, offset, match_only))
    return result


def _company_match(company: str, disclosed: str) -> int:
    """Prefer a full name. A short form must retain a distinctive contiguous suffix."""
    full, short = map(resume_compact_key, (company, disclosed))
    if full == short:
        return 2
    if len(short) < 4 or short in {
        "信息科技",
        "网络科技",
        "信息技术",
        "软件科技",
        "股份公司",
        "有限公司",
    }:
        return 0
    stem = re.sub(r"(?:股份有限公司|有限责任公司|有限公司|公司|集团)$", "", full)
    for candidate in (stem, stem.removesuffix("科技")):
        if candidate.endswith(short) and re.fullmatch(
            r"(?:[\u3400-\u9fff]{2,3}[市省区]?)?", candidate[: -len(short)]
        ):
            return 1
    return 0


def _before(left, right):
    if not left.get("endDate") or not right.get("startDate"):
        return False
    precision = min(left.get("endPrecision") or 1, right.get("startPrecision") or 1)
    size = {1: 4, 2: 7, 3: 10}[precision]
    return left["endDate"][:size] < right["startDate"][:size]


def periods_overlap(left, right):
    """Compare at the coarser supplied precision, including the final month or year."""
    return not (_before(left, right) or _before(right, left))


def _employer(project, employers):
    scores = {
        index: _company_match(work["companyName"], project["companyName"])
        for index, work in employers.items()
    }
    best = max(scores.values(), default=0)
    if not best:
        return None
    candidates = {i: employers[i] for i, score in scores.items() if score == best}
    # Dates can distinguish tenures at one company, never identify an employer alone.
    if (
        len({resume_compact_key(row["companyName"]) for row in candidates.values()})
        != 1
    ):
        return None
    matches = [i for i, work in candidates.items() if periods_overlap(work, project)]
    return matches[0] if len(matches) == 1 else None


def _assign(entries, rows, anchor):
    """Find one-to-one matches before adding missing rows. Preserve all existing indexes."""

    def key(row):
        return resume_compact_key(row.get(anchor) or "")

    names = Counter(key(entry.fields) for entry in entries)
    choices = []
    for entry in entries:
        values = entry.fields
        named = [i for i, row in enumerate(rows) if key(row) == key(values)]
        if len(named) > 1 or names[key(values)] > 1:
            named = [
                i for i in named if rows[i].get("startDate") == values["startDate"]
            ]
        if not named:
            named = [
                i
                for i, row in enumerate(rows)
                if not key(row)
                and any(row.get(k) for k in ("startDate", "endDate", "positionTitle"))
                and all(
                    not row.get(k) or row[k] == values.get(k)
                    for k in ("startDate", "endDate", "positionTitle", "companyName")
                )
            ]
        choices.append(named)
    uses = Counter(i for candidates in choices for i in candidates)
    for entry, candidates in zip(entries, choices, strict=True):
        if not candidates:
            yield entry, None
        elif len(candidates) == 1 and uses[candidates[0]] == 1:
            yield entry, candidates[0]


def timeline_evidence(
    data: dict, source: SourceText, parse_range, *, fill: bool = False
) -> dict[str, EvidenceItem]:
    """Use the same source-derived facts for extraction and confirmed-archive verification."""
    headers = _headers(source, parse_range)
    proof = {}
    employers = {}
    for section, anchor in _ANCHORS.items():
        rows = data.get(section, [])
        for entry, index in _assign(headers[section], rows, anchor):
            fields = entry.fields.copy()
            if index is None:
                if entry.match_only or not fill or len(rows) >= 100:
                    continue
                data[section] = rows
                index = len(rows)
                rows.append({})
            row = rows[index]
            if entry.match_only and any(
                row.get(key) and row[key] != fields.get(key)
                for key in ("startDate", "endDate", "positionTitle")
            ):
                continue
            if section == "projects":
                if (work_index := _employer(fields, employers)) is not None:
                    fields["workIndex"] = work_index
                elif fill and row.get("workIndex") in employers:
                    row.pop("workIndex", None)
            if fill:
                # The entire header is a single assertion, including date precision.
                # This runs only on fresh machine extraction, never on an edited archive.
                for field in _DATES:
                    row.pop(field, None)
                row.update(fields)
            if any(
                row.get(key) != value
                for key, value in fields.items()
                if key != "workIndex"
            ):
                continue
            if section == "work":
                employers[index] = fields
            for key, value in fields.items():
                if row.get(key) == value:
                    path = f"{section}.{index}.{key}"
                    proof[path] = source.evidence(path, entry.quote, entry.offset)
    return proof
