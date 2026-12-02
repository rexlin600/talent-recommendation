"""Normalize typographical variants for lookup without changing the evidence."""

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
