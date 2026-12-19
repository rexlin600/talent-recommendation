"""Read a board's PDF with doubled bold labels and unlabelled date columns.

Two adjacent prints of the same line identify a bold cell. Never remove them
from the transcript. Every value and page number must trace back to the PDF.
"""

import re
from itertools import groupby
from typing import NamedTuple

from app.common.constants.resume_parser_constants import EDUCATION
from app.common.constants.validation_constants import EMAIL_RE, MOBILE_RE
from app.common.util.resume_demographics import gender_from_text, html_age_values
from app.common.util.resume_layout_mapping import (
    _add,
    _add_pdf_work_body,
    _append_or_match,
    _Line,
    _raw_lines,
)
from app.common.util.resume_text_util import is_employer_placeholder

_MONTH = r"(?:19|20)\d{2}\.(?:0?[1-9]|1[0-2])"
_PERIOD = re.compile(rf"{_MONTH}\s*-\s*(?:{_MONTH}|至今)")
_DURATION = re.compile(r"\((?:\d{1,2}年(?:\d{1,2}个月)?|\d{1,3}个月|不足1个月)\)")
_SALARY = re.compile(r"(?:面议|[\d.,千万元kK\s-]{1,40}/月)")
_STOP = re.compile(
    r"(?:工作描述|项目描述|(?:简历编号|应聘职位|下载时间|导出时间|联系方式|手机|邮箱)\s*:.*)"
)
_SCHOOL = re.compile(r".{1,180}(?:学校|大学|学院|中学|高中|中专|小学)")
_BAD_CELL = re.compile(
    r"[:|]|^(?:求职意向|工作经历|工作描述|教育经历|项目经历|自我评价|未填写.*|保密)$"
)


class _Cell(NamedTuple):
    line: _Line
    copies: int
    page: int

    @property
    def text(self):
        return self.line.text

    def label(self, limit=192):
        return (
            self.copies == 2
            and 1 <= len(self.text) <= limit
            and not _BAD_CELL.search(self.text)
            and not EMAIL_RE.search(self.text)
            and not MOBILE_RE.search(self.text)
            and not _SALARY.fullmatch(self.text)
            and not self.text.startswith("(")
        )


def _cells(source):
    lines = _raw_lines(source)
    pages = iter(source.pages)
    start, end, page = next(pages)
    for _, occurrences in groupby(lines, key=lambda line: line.raw):
        pair = list(occurrences)
        while pair[0].offset >= end:
            try:
                start, end, page = next(pages)
            except StopIteration:
                return
        if pair[0].offset < start or pair[-1].offset >= end:
            # A duplicate split between pages is not a bold label.
            yield _Cell(pair[0], 0, -1)
        else:
            yield _Cell(pair[0], len(pair), page)


def _period(cells, parse_range):
    value = "".join(c.text for c in cells)
    if _PERIOD.fullmatch(value) and len({c.page for c in cells}) == 1:
        period = parse_range(value.replace(" ", ""))
        if period.get("startDate") and (
            period.get("endDate") or period.get("isOngoing")
        ):
            return period
    return {}


def _work(cells, i, source, parse_range):
    # Read backwards from a unique body heading. The optional job alias and
    # remuneration columns must never shift into the title or employer slot.
    if (
        i < 4
        or cells[i].text != "工作描述"
        or not _DURATION.fullmatch(cells[i - 1].text)
    ):
        return
    date = i - 2 if _PERIOD.fullmatch(cells[i - 2].text) else i - 3
    dates = cells[date : i - 1]
    period = _period(dates, parse_range)
    if not period:
        return
    idx = date - 1
    if _SALARY.fullmatch(cells[idx].text):
        idx -= 1
    if (
        idx >= 0
        and cells[idx].copies == 2
        and re.fullmatch(r"\(.{1,100}\)", cells[idx].text)
    ):
        idx -= 1
    if idx < 1:
        return
    company, role = cells[idx - 1 : idx + 1]
    if (
        not company.label()
        or not role.label()
        or is_employer_placeholder(company.text)
        or any(t.page != company.page for t in cells[idx : i + 1])
    ):
        return
    # Do not incorporate a second role, a project, a footer or another page.
    body = []
    for j in range(i + 1, min(i + 201, len(cells))):
        part = cells[j]
        if (
            part.copies != 1
            or part.page != company.page
            or part.text == "|"
            or _STOP.fullmatch(part.text)
            or MOBILE_RE.search(part.text)
            or EMAIL_RE.search(part.text)
            or _PERIOD.fullmatch(part.text)
            or re.fullmatch(rf"{_MONTH}\s*-", part.text)
        ):
            break
        body.append(part.line)
    start = dates[0].line.offset
    raw = source.value[start : dates[-1].line.offset + len(dates[-1].line.raw)]
    return company, role, period, _Line(raw, raw, start), body


def enrich_paired_pdf(data, source, evidence, parse_range):
    if (
        not source.pages
        or not source.extraction_complete
        or "求职意向" not in source.value
    ):
        return
    cells = list(_cells(source))
    titles = [n for n, c in enumerate(cells) if c.text == "求职意向" and c.copies == 2]
    jobs = [n for n, c in enumerate(cells) if c.text == "工作经历" and c.copies == 2]
    if len(titles) != 1 or len(jobs) != 1 or not 0 < titles[0] < jobs[0]:
        return
    start, work = titles[0], jobs[0]
    dates = [
        i
        for i, c in enumerate(cells[:start])
        if html_age_values(c.text).get("birthYear")
    ]
    if len(dates) != 1 or dates[0] < 2:
        return
    at = dates[0]
    sex, divider, age = cells[at - 2 : at + 1]
    if (
        sex.text not in {"男", "女"}
        or divider.text != "|"
        or sex.page != age.page
        or age.page != cells[start].page
        or age.page != 1
    ):
        return

    def put(row, path, values, cell):
        _add(row, values, path, source, evidence, cell.line)

    basic = data.setdefault("basic", {})
    put(basic, "basic", {"genderCode": gender_from_text(sex.text)}, sex)
    put(basic, "basic", html_age_values(age.text), age)
    if not data.get("intents"):
        for i in range(start + 1, work - 2):
            title, place, salary = cells[i : i + 3]
            if (
                title.label()
                and place.label(128)
                and title.page == place.page == salary.page
                and _SALARY.fullmatch(salary.text)
                and len(data.get("intents", [])) < 20
            ):
                intents = data.setdefault("intents", [])
                path = f"intents.{len(intents)}"
                row = {}
                put(row, path, {"expectedTitle": title.text}, title)
                put(row, path, {"expectedCity": place.text}, place)
                intents.append(row)
    for i in range(work + 1, len(cells)):
        if len(evidence) > 350:
            break
        if entry := _work(cells, i, source, parse_range):
            company, role, period, line, body = entry
            hit = _append_or_match(
                data.setdefault("work", []),
                "companyName",
                company.text,
                period | {"positionTitle": role.text},
            )
            if hit:
                index, row = hit
                path = f"work.{index}"
                put(row, path, {"companyName": company.text}, company)
                put(row, path, {"positionTitle": role.text}, role)
                _add(row, period, path, source, evidence, line)
                _add_pdf_work_body(row, path, source, evidence, body)
        if cells[i].text not in EDUCATION or i < work + 4:
            continue
        school, major, date, level = cells[i - 3 : i + 1]
        period = _period([date], parse_range)
        if (
            not school.label()
            or not major.label()
            or not _SCHOOL.fullmatch(school.text)
            or not period
            or not school.page == major.page == date.page == level.page
        ):
            continue
        hit = _append_or_match(
            data.setdefault("education", []),
            "schoolName",
            school.text,
            period | {"majorName": major.text, "educationLevel": EDUCATION[level.text]},
        )
        if hit:
            index, row = hit
            path = f"education.{index}"
            put(row, path, {"schoolName": school.text}, school)
            put(row, path, {"majorName": major.text}, major)
            put(row, path, period, date)
            put(row, path, {"educationLevel": EDUCATION[level.text]}, level)
    # A single stated level is independent of any school or graduation date.
    if not data.get("education"):
        levels = [
            z
            for z in cells[at + 1 : min(start, at + 6)]
            if z.text in EDUCATION and z.text != "其他"
        ]
        if len(levels) == 1:
            row = {}
            put(
                row,
                "education.0",
                {"educationLevel": EDUCATION[levels[0].text]},
                levels[0],
            )
            data["education"] = [row]
