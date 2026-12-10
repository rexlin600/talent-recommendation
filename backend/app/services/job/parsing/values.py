"""Normalize scalar and list values shared by archive fields."""

import re
from datetime import date, time
from decimal import Decimal
from unicodedata import normalize

from app.services.job.document import normalized_label

UNRESTRICTED = {"不限", "无要求", "不限制", "未要求", "无", "none", "any", "n/a"}


_CONTACT_TEXT = re.compile(
    r"联系方式|联系(?:人|电话|手机|邮箱)|(?:手机|微信)号|"
    r"(?<!\d)(?:\+86[ -]?)?1[3-9]\d{9}(?!\d)|"
    r"(?i:\b(?:phone|wechat|e-mail|email)\s*[:：])"
)


_LIST_LINES = re.compile(
    r"[；;\n]+|(?:^|\s+)(?:[0-9]{1,2}[.、)）]|[一二三四五六七八九十][、.])\s*"
)


ITEM_SEPARATOR = re.compile(r"[、，,；;\n]+")


_CHINESE_NUMBERS = dict(
    zip("一二三四五六七八九十两", (1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 2), strict=True)
)
_SCRIPT_NUMBER = re.compile(r"[一二三四五六七八九十两]+")


def archive_text(value: str, limit: int | None = None) -> str:
    # Exclude contact channels from archive text and preserve unrelated clauses.
    if _CONTACT_TEXT.search(value):
        values = re.split(r"[\n；;。]+", value)
        value = "；".join(
            part.strip() for part in values if not _CONTACT_TEXT.search(part)
        )
    value = value.strip()
    if limit is not None:
        return value[:limit]
    return (
        value[:16000]
        .encode("utf-8", errors="replace")[:65_000]
        .decode("utf-8", errors="ignore")
    )


def compact_text(text: str) -> str:
    return re.sub(r"\s+", "", normalize("NFKC", text).lower())


def enum_value(value: str, values: dict) -> int | None:
    text = normalized_label(value)
    return next(
        (int(code) for code, labels in values.items() if text in labels),
        None,
    )


def normalize_numerals(value: str) -> str:
    def convert(match: re.Match[str]) -> str:
        label = match[0]
        if label in _CHINESE_NUMBERS:
            return str(_CHINESE_NUMBERS[label])
        tens, separator, units = label.partition("十")
        if separator and len(tens) <= 1 and len(units) <= 1 and units != "十":
            return str(
                10 * _CHINESE_NUMBERS.get(tens, 1) + _CHINESE_NUMBERS.get(units, 0)
            )
        return label

    return _SCRIPT_NUMBER.sub(convert, value)


def parse_headcount(value: str) -> int | None:
    if match := re.fullmatch(
        r"([0-9]{1,10})(?:名|人|位|个)?", normalize_numerals(compact_text(value))
    ):
        count = int(match[1])
        return count if count <= 2**32 - 1 else None
    return None


def parse_date(value: str) -> date | None:
    match = re.fullmatch(
        r"(\d{4})[-./年](\d{1,2})[-./月](\d{1,2})日?", compact_text(value)
    )
    if match and int(match[1]) >= 1000:
        try:
            return date(*(int(part) for part in match.groups()))
        except ValueError:
            return None
    return None


def split_terms(
    value: str, separators: re.Pattern, max_items: int, item_width: int, *, unique=False
) -> list[str]:
    items = [
        item
        for part in separators.split(value)
        if (item := archive_text(part, item_width))
        and item not in {"—", "-", "--", "待生成", "未生成", "暂无"}
        and normalized_label(item) not in UNRESTRICTED
    ]
    return (list(dict.fromkeys(items)) if unique else items)[:max_items]


def scaled_number(value: str, maximum: str, scale: str) -> Decimal | None:
    amount = Decimal(value)
    return (
        amount
        if amount <= Decimal(maximum) and amount == amount.quantize(Decimal(scale))
        else None
    )


def ordered_items(value: str) -> list[str]:
    items = []
    for part in _LIST_LINES.split(archive_text(value)):
        text = re.sub(
            r"^\s*(?:[0-9]{1,2}[.、)）]|[一二三四五六七八九十][、.])\s*", "", part
        )
        if text := text.strip(" 。、-•"):
            items.append(text)
    return list(dict.fromkeys(items))[:100]


def snapshot_value(value):
    """Preserve decimal precision and ISO dates in JSON evidence snapshots."""
    if isinstance(value, dict):
        return {key: snapshot_value(item) for key, item in value.items()}
    if isinstance(value, list):
        return [snapshot_value(item) for item in value]
    if isinstance(value, Decimal):
        return str(value)
    if isinstance(value, (date, time)):
        return value.isoformat()
    return value
