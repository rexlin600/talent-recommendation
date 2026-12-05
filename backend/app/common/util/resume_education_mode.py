"""Read explicit study and admission modes from education fields and cells."""

import re
from collections import defaultdict
from collections.abc import Iterable

from app.common.constants.resume_parser_constants import EDUCATION, LABELS
from app.common.util.resume_text_util import resume_compact_key, resume_text

_LABELS = (
    *LABELS["education_mode"],
    *LABELS["education_admission"],
    *LABELS["education_level"],
)
_MODE_LABEL = re.compile(rf"^(?:{'|'.join(_LABELS)}):")
EDUCATION_MODES = {"isFullTime": "全日制", "isUnifiedAdmission": "统招"}
_MARKERS = {
    marker: (field, value)
    for field, name in EDUCATION_MODES.items()
    for marker, value in (("非" + name, False), (name, True))
}
_TOKEN = r"非?全日制|非?统招"
_MODE_TERM = re.compile(_TOKEN)
_CELL_BREAK = re.compile(r"[/,;|、·()\[\]【】\n]+")
_LEVEL = "|".join(map(re.escape, sorted(EDUCATION, key=len, reverse=True)))
_MODE_CELL = re.compile(
    rf"(?:{_LEVEL})?(?P<modes>(?:{_TOKEN})+)(?:{_LEVEL})?"
)
_SPACED_TOKEN = r"(?:非\s*)?(?:全\s*日\s*制|统\s*招)"
_SPACED_TERM = re.compile(_SPACED_TOKEN)
_NEGATION_PREFIX = re.compile(r"(?:非|不是|不属于|不算)\s*$")
_MODE_SUFFIX = re.compile(
    rf"(?:^|(?<=[\s(/,;|、·\[【]))(?P<modes>{_SPACED_TOKEN}"
    rf"(?:[\s(/,;|、·\[【]*{_SPACED_TOKEN})*)[\s)\]】]*$"
)


def education_mode_proofs(cells: Iterable[str]) -> dict[str, tuple[bool, str]]:
    """Return each unambiguous mode with the source cell that disclosed it."""
    found: dict[str, dict[bool, str]] = defaultdict(dict)
    for cell in cells:
        for part in _CELL_BREAK.split(resume_text(cell)):
            value = _MODE_LABEL.sub("", resume_compact_key(part))
            if match := _MODE_CELL.fullmatch(value):
                for marker in _MODE_TERM.findall(match["modes"]):
                    field, flag = _MARKERS[marker]
                    found[field].setdefault(flag, cell)
    return {
        field: next(iter(options.items()))
        for field, options in found.items()
        if len(options) == 1
    }


def education_modes(value: str) -> dict[str, bool]:
    return {field: pair[0] for field, pair in education_mode_proofs((value,)).items()}


def split_education_mode_suffix(value: str) -> tuple[str, dict[str, bool]]:
    """Separate explicit trailing form labels from a major or a platform column."""
    if match := _MODE_SUFFIX.search(value):
        return (
            value[: match.start()].rstrip(" (/;|,、·[【"),
            education_modes(match["modes"]),
        )
    return value, {}


def education_mode_offset(value: str, field: str, flag: bool) -> tuple[int, int] | None:
    """Find the exact marker without matching a positive term inside a negative one."""
    for match in _SPACED_TERM.finditer(value):
        if _MARKERS[resume_compact_key(match.group())] == (field, flag):
            return match.span()
    return None


def education_mode_is_negated(source: str, position: int) -> bool:
    line_start = source.rfind("\n", 0, position) + 1
    return bool(_NEGATION_PREFIX.search(source, line_start, position))
