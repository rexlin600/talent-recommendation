"""Normalize typographical variants for lookup without changing the evidence."""

import re
import unicodedata

# PDF fonts sometimes use CJK radical variants in place of their full characters.
_PDF_RADICALS = str.maketrans(
    {
        "⻔": "门",
        "⻓": "长",
        "⻋": "车",
        "⻅": "见",
        "⻉": "贝",
        "⻢": "马",
        "⻚": "页",
        "⻛": "风",
        "⻜": "飞",
        "⻥": "鱼",
        "⻦": "鸟",
        "⻩": "黄",
        "⻬": "齐",
        "⻮": "齿",
        "⻰": "龙",
        "⻳": "龟",
    }
)


def resume_text(value: str) -> str:
    return unicodedata.normalize("NFKC", value).translate(_PDF_RADICALS)


def resume_lookup_key(value: str) -> str:
    return " ".join(resume_text(value).casefold().split())


def resume_compact_key(value: str) -> str:
    return "".join(resume_text(value).casefold().split())


_WORK_BULLET = re.compile(r"(?m)^[ \t]*[\uf0b7•·●▪◆○■][ \t]*")


def same_work_list(field: str, left: str, right: str) -> bool:
    """Compare an entire work list in order, ignoring only OCR layout differences."""
    if field not in {"responsibilities", "workContent", "workAchievements"}:
        return False
    if not (_WORK_BULLET.search(left) or _WORK_BULLET.search(right)):
        return False
    cleaned = resume_compact_key(_WORK_BULLET.sub("", left))
    return bool(cleaned) and cleaned == resume_compact_key(_WORK_BULLET.sub("", right))
