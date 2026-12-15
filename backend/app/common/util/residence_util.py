"""Explicit residence and desired-city requirements independent of job addresses."""

import re
import unicodedata

LOCAL = "本地"
_FIELD = re.compile(
    r"^(?:现居(?:城市|地区|地)?|当前居住地|常驻城市|现住地|居住地|(?:当前)?所在地)(?:要求)?[：:\t]"
    r"|^current (?:city|residence|location|residential location):",
    re.IGNORECASE,
)
_EXPECTED_FIELD = re.compile(r"^期望(?:工作)?城市(?:要求)?[:\t]")
_EXPECTED_CITY = re.compile(
    r"^期望(?:工作)?城市(?:要求)?\s*(?:必须|须|需)?(?:为|是|在|[:\t])\s*"
)
_LEAD = re.compile(
    r"^(?:(?:要求)?(?:应聘者|求职者|候选人|本人)\s*)?"
    r"(?:(?:必须|要求|须|需(?:要)?|一定要|仅限|限招|只招|只限|只接受|仅接受|限|优先考虑)\s*)*"
    r"(?:是|为)?\s*"
)
_LOCATION = re.compile(
    r"^(?:现居(?:住)?|现住|(?:目前|当前)?居住(?:地)?|常驻|常住)(?:在|于|为)?[：:\s]*"
    r"|^(?:当前)?所在地(?:必须|须|需)?(?:为|是|在|[:\t])\s*"
    r"|^(?:candidates?\s+)?(?:must\s+)?(?:currently\s+)?(?:live|reside|be living|be residing)\s+in\s+",
    re.IGNORECASE,
)
_LOCAL = re.compile(
    r"(?:本地|当地|本市|工作地|工作城市)(?:人(?:员)?|常住(?:居民)?|居民|居住)?"
    r"|在(?:本地|当地|本市|工作地)(?:长期)?(?:居住|常住)"
    r"|(?:must be )?(?:a )?local residents?(?: only)?"
    r"|(?:must )?(?:live|reside) locally",
    re.IGNORECASE,
)
_SUFFIX = re.compile(
    r"(?:者)?(?:优先(?:考虑)?|优选|更佳|为佳|加分|\s+preferred)$", re.IGNORECASE
)
_MIXED = re.compile(
    r"户口|户籍|籍贯|出生|工作经验|经历|出差|通勤|接受|熟悉|工作地点|搬迁|入职|不限|最好|优先|"
    r"附近|周边|以外|范围|以上|以下|[一二三四五六七八九十\d]年|且|并|或者?|要求|资格|薪资|人员|经验|"
    r"必须|本科|大专|硕士|学历|技能|无所谓|均可|可以|均需|当地人|本地人|任意|任何|"
    r"\sor\s|\b(?:must|within|travel|remote|resident|unknown)\b",
    re.IGNORECASE,
)


def residence_key(label: str | None) -> str:
    """Literal fallback only. Never match prefixes, postal substrings or partial city names."""
    text = unicodedata.normalize("NFKC", label or "").strip(" 。.").casefold()
    return re.sub(r"\s*[,/]\s*", ",", " ".join(text.split()))


def same_residence_name(target: str, actual: str) -> bool:
    """Match a complete place name or a city in an explicit administrative path."""
    if not named_residence(target):
        return False
    if residence_key(target) == residence_key(actual):
        return True
    parts = target.split("/")
    if len(parts) != 2 or not parts[1].endswith(("市", "自治州", "地区", "盟")):
        return False
    province, city = parts
    # Only drop a district when the complete city is explicitly named.
    return bool(
        re.fullmatch(
            rf"(?:{re.escape(province)}[/\s]?)?{re.escape(city)}(?:[/\s]?[\u4e00-\u9fff]{{1,16}}[区县旗市])?",
            unicodedata.normalize("NFKC", actual).strip(),
        )
    )


def named_residence(label: str) -> bool:
    value = residence_key(label)
    return (
        2 <= len(value) <= 128
        and value
        not in {
            "本地",
            "本市",
            "当地",
            "工作地",
            "工作城市",
            "不限",
            "暂无",
            "未知",
            "无要求",
            "未填写",
            "未披露",
            "其他",
            "不详",
            "全国",
            "n,a",
            "n.a",
            "none",
            "local",
        }
        and not _MIXED.search(value)
        and all(ch in " ,-.·'’" or unicodedata.category(ch)[0] in "LMN" for ch in value)
        and any(ch.isalpha() for ch in value)
    )


def _places(value: str) -> list[str]:
    places = [
        part.strip()
        for part in re.split(r"或(?:者)?|、|\s+or\s+", value, flags=re.IGNORECASE)
    ]
    if 1 <= len(places) <= 8 and all(named_residence(place) for place in places):
        return places
    return []


def stated_expected_cities(text: str, source: str) -> list[str]:
    """A work address or a residence declaration cannot supply this condition."""
    text = unicodedata.normalize("NFKC", text).strip(" 。.")
    source = unicodedata.normalize("NFKC", source)
    value = _LEAD.sub("", _SUFFIX.sub("", text))
    if match := _EXPECTED_CITY.match(value):
        return _places(value[match.end() :])
    heading = _EXPECTED_FIELD.match(source)
    if heading and source[heading.end() :].lstrip().startswith(text):
        return _places(value)
    return []


def stated_residences(text: str, source: str) -> list[str]:
    """Extract only literal targets of an explicit residence predicate."""
    text = unicodedata.normalize("NFKC", text).strip(" 。.")
    # The source may contain several independent clauses. A heading can only
    # qualify its own first clause, e.g. “现居地：上海，需本科”.
    source = unicodedata.normalize("NFKC", source)
    heading = _FIELD.match(source)
    field = _FIELD.match(text) or (
        heading and source[heading.end() :].lstrip().startswith(text)
    )
    value = _LEAD.sub("", _SUFFIX.sub("", _FIELD.sub("", text).strip()))
    if _LOCAL.fullmatch(value) and (
        field or value not in {"本地", "当地", "本市", "工作地", "工作城市"}
    ):
        return [LOCAL]
    match = _LOCATION.match(value)
    if match:
        value = value[match.end() :].strip()
        if _LOCAL.fullmatch(value):
            return [LOCAL]
    elif not field:
        return []
    return _places(value)
