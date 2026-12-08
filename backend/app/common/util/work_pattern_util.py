"""Read explicit work-pattern clauses without inferring availability from free text."""

import re
import unicodedata

_UNCERTAIN = re.compile(r"或|任选|可选|视情况|如需|若|如果|按需|优先")
_HEADING = re.compile(
    r"^(?:工作时间|工作安排|班次|工作班次|任职要求|出差安排|驻场安排)[:：]"
)
_START = r"(?:(?:必须|须|需(?:要)?|要求|岗位需要|岗位涉及|能|能够)?(?:适应|配合|接受|承担|上|进行|安排)?(?:固定|经常|长期|定期)?)"
_PATTERNS = {
    "night_shift": re.compile(_START + r"(?:含夜班|夜班)(?:制|工作)?"),
    "rotating_shift": re.compile(
        _START + r"(?:倒班|轮班|两班倒|三班倒|早晚班轮班|早晚轮班)(?:制|工作)?"
    ),
    "travel": re.compile(
        r"(?:必须|须|需(?:要)?|要求|岗位需要|岗位涉及|接受|配合|适应|能接受|定期|经常)+出差"
    ),
    "assignment": re.compile(
        r"(?:必须|须|需(?:要)?|要求|岗位需要|岗位涉及|接受|配合|适应|能接受|长期)+驻场(?:工作)?"
    ),
}
_TRAVEL_DAYS = re.compile(
    r"(?:需(?:要)?|必须|要求)?每月(?:需(?:要)?|须)?出差(?:至少|不少于)?(?P<days>\d{1,2})天"
)
_OVERNIGHT = re.compile(
    r"(?P<start>1[89]|2[0-3]):[0-5]\d(?::[0-5]\d)?(?:至|到|[–—-])"
    r"(?:次日)?(?P<end>0?\d|1[01]):[0-5]\d(?::[0-5]\d)?"
)


def stated_work_pattern(text: str) -> dict[str, int | bool]:
    text = re.sub(r"[\t ]+", "", unicodedata.normalize("NFKC", text))
    if _UNCERTAIN.search(text):
        return {}
    result = {}
    for part in re.split(r"[，,。；;、\n()]", _HEADING.sub("", text)):
        if _OVERNIGHT.fullmatch(part):
            result["night_shift"] = True
        for key, pattern in _PATTERNS.items():
            if pattern.fullmatch(part):
                result[key] = True
        if (match := _TRAVEL_DAYS.fullmatch(part)) and 0 < (
            days := int(match["days"])
        ) <= 31:
            result["travel"] = True
            result["travel_days"] = max(result.get("travel_days", 0), days)
    return result
