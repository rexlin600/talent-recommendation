"""Recover column-ordered PDF text using only verified native page cells."""

import re
from collections import Counter, defaultdict, deque

from pypdf.errors import PyPdfError

from app.common.constants.resume_parser_constants import MAX_TEXT, PDF_WATERMARK
from app.common.util.resume_disclosures import join_cjk
from app.common.util.resume_layout_mapping import _DATE_SPAN
from app.common.util.resume_study import study_header
from app.common.util.resume_text_util import resume_compact_key, resume_text

_PERIOD = re.compile(_DATE_SPAN, re.IGNORECASE)
_HEADING = re.compile(
    r"(?:教育经历|教育背景|工作经历|工作经验|相关技能|专业技能|自我评价)[:：]?"
)
_STUDY = re.compile(
    r"(?m)^(?P<school>[^\n]{1,96}?(?:大学|学院|学校|中学|高中))"
    r"(?:\s*\n|[ \t]*[|·])[ \t]*(?P<detail>[^\n]{2,96})$"
)
_WORK = re.compile(r"(?m)^\s*工作(?:经历|经验)\s*[:：]?\s*$")
_EDUCATION = re.compile(r"(?m)^\s*教育(?:经历|背景)\s*[:：]?\s*$")


def order_conflict(text: str) -> bool:
    """A study row escaped its section. Teaching jobs alone are not conflicts."""
    for section in _WORK.split(join_cjk(resume_text(text)))[1:]:
        for pair in _STUDY.finditer(_EDUCATION.split(section, 1)[0]):
            if study_header(pair["school"], pair["detail"]):
                return True
    return False


def _cells(text):
    lines = [line.strip() for line in text.splitlines() if line.strip()]
    marks = {
        line
        for line, count in Counter(lines).items()
        if count > 1 and PDF_WATERMARK.fullmatch(line)
    }
    return [line for line in lines if line not in marks], marks


def _reorder(lines, marks, visual):
    # Only accept a permutation of the WHOLE page. Keep the native spelling,
    # including repeated lines. Never import a word from layout or cloud output.
    if len(visual) > MAX_TEXT or len(lines) > 1500 or len(marks) > 32:
        return None
    by_key = defaultdict(deque)
    for line in lines:
        by_key[resume_compact_key(line)].append(line)
    ordered = []
    for line in visual.splitlines():
        for mark in marks:
            line = line.replace(mark, "")
        key = resume_compact_key(line)
        if not key:
            continue
        if by_key.get(key):
            ordered.append(by_key[key].popleft())
            continue
        # A standalone date in the text layer and the name to its right
        # form one row on screen. Do not join arbitrary adjacent columns.
        period = _PERIOD.match(key)
        if not period or not by_key.get(period[0]):
            return None
        date = by_key[period[0]].popleft()
        rest = key[period.end() :]
        if not by_key.get(rest) or _PERIOD.fullmatch(rest) or _HEADING.fullmatch(rest):
            return None
        ordered.append(date + "  " + by_key[rest].popleft())
    if not ordered or any(by_key.values()):
        return None
    return "\n".join(ordered)


class PageCoordinates:
    """Collect horizontal runs while pypdf is already decoding the text layer."""

    def __init__(self):
        self.rows = defaultdict(list)
        self.length = 0

    def observe(self, text, cm, tm, _font, _size):
        value = text.strip()
        if not value or self.length > MAX_TEXT:
            return
        # Only use unrotated text. Missing runs (except repeated watermarks)
        # will fail the whole-page alignment check and use the layout fallback.
        if cm[1] or cm[2] or tm[1] or tm[2] or "\n" in value or "\r" in value:
            return
        x = tm[4] * cm[0] + cm[4]
        y = tm[5] * cm[3] + cm[5]
        self.length += len(value)
        self.rows[round(y, 2)].append((x, value))

    def display(self):
        if self.length > MAX_TEXT or len(self.rows) > 1500:
            return ""
        return "\n".join(
            "".join(value for _, value in sorted(self.rows[y], key=lambda run: run[0]))
            for y in sorted(self.rows, reverse=True)
        )


def visual_page(page, text: str, coordinates: PageCoordinates) -> str:
    """Ignore damaged, partial, rotated or unalignable layout information."""
    if len(text) > MAX_TEXT or page.rotation:
        return text
    lines, marks = _cells(text)
    conflict = order_conflict(text)
    if not (
        conflict
        or any(_PERIOD.fullmatch(line) for line in lines)
        or (len(lines) > 2 and _HEADING.fullmatch(lines[-1]))
    ):
        return text
    native = "\n".join(lines)
    direct = _reorder(lines, marks, coordinates.display())
    if (
        direct
        and not order_conflict(direct)
        and not any(_PERIOD.fullmatch(line) for line in direct.splitlines())
    ):
        return text if direct == native else direct
    try:
        visual = page.extract_text(
            extraction_mode="layout", layout_mode_space_vertically=False
        )
    except (
        PyPdfError,
        ArithmeticError,
        OSError,
        ValueError,
        TypeError,
        LookupError,
        RecursionError,
    ):
        return text
    ordered = _reorder(lines, marks, visual or "")
    if not ordered or ordered == native:
        return text
    if not conflict and order_conflict(ordered):
        return text
    return ordered


def _anchors(lines):
    order = []
    for line in lines:
        key = resume_compact_key(line)
        if _HEADING.fullmatch(key):
            order.append(key)
        elif period := _PERIOD.match(key):
            order.append(period[0])
    return order


def verified_document_pages(native, transcript):
    """Validate document-assisted ordering page by page, retaining page evidence."""
    if not native.pages or len(transcript) > MAX_TEXT:
        return None
    output = []
    rows = iter(transcript.splitlines())
    for start, end, _ in native.pages:
        lines, marks = _cells(native.value[start:end])
        size = sum(len(resume_compact_key(line)) for line in lines)
        block = []
        while size > 0:
            line = next(rows, None)
            if line is None:
                return None
            for mark in marks:
                line = line.replace(mark, "")
            size -= len(resume_compact_key(line))
            block.append(line)
        page = _reorder(lines, marks, "\n".join(block))
        if not page:
            return None
        # The cloud must not swap dates or move dates between sections even
        # if the resulting output still contains every word on this page.
        if _anchors(lines) != _anchors(page.splitlines()):
            return None
        output.append(page)
    if any(line.strip() for line in rows) or order_conflict("\n".join(output)):
        return None
    return output
