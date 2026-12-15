"""Canonical language directory classifications and accepted legacy labels."""

LANGUAGE_KINDS = ('语言', '宏语言', '标准语', '方言区', '方言', '地区称谓')
ALIASES = {
    '语种': '语言',
    '自然语言': '语言',
    '地方方言': '方言',
    '调查点方言': '方言',
    '次方言': '方言',
    '地方': '方言',
    '地区检索称谓': '地区称谓',
    '地区通称': '地区称谓',
    '地方通称': '地区称谓',
    '地方简称': '地区称谓',
    '地区简称': '地区称谓',
    '称谓': '地区称谓',
}

def canonical_language_kind(value: str | None) -> str | None:
    value = (value or "").strip()
    kind = ALIASES.get(value, value)
    return kind if kind in LANGUAGE_KINDS else None
