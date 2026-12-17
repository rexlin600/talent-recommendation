"""Conservative checks shared by personal fact review and the decision validator.

The input is a cited, adopted passage. Never search across record boundaries
or infer affirmative intent from a prior assignment. Unsupported forms stay
unknown unless independently resolved from structured source records.
"""

import re
from unicodedata import normalize


def _text(value):
    return re.sub(r"[^\S\n]+", "", normalize("NFKC", value))


def has_class(text, code):
    return bool(
        re.search(
            r"(?<![A-Z0-9])" + re.escape(code.upper()) + r"(?![A-Z0-9])",
            _text(text).upper(),
        )
    )


_SPLIT = re.compile(r"[。！？!?;；\n]")
_DRIVE = re.compile(
    r"开车|驾驶(?:车辆|汽车|货车|轿车|卡车|客车|商务车|面包车)|(?:亲自|独立|实际|熟练|日常)驾驶"
    r"|(?:实际|本人|多年|\d+年)驾驶经验|(?:实际|本人|有|\d+年)驾龄|驾龄\d+年|自驾|驾车"
)
_NO_DRIVE = re.compile(
    r"(?:无|没有|没|未曾|未|不|从未|不能|不会|尚不能|不敢|无法)(?:实际|独立|熟练|日常|亲自|任何)?(?:驾龄|驾驶|开车|自驾|驾车)"
)
_UNCLEAR = re.compile(
    r"计划|将要|打算|希望|要求|优先|招聘|目标|有待|不确定|练习|培训|管理司机|安排司机|负责监督"
)


def driving(text):
    claims = set()
    for sentence in _SPLIT.split(_text(text)):
        if _UNCLEAR.search(sentence):
            continue
        if _NO_DRIVE.search(sentence):
            claims.add(False)
        elif _DRIVE.search(sentence):
            claims.add(True)
    return claims


_ACCEPT = re.compile(
    r"(?:能|可以|可|愿意|接受|适应|同意|支持)(?:接受|适应)?(?:每月|每周|每年|每季度)?"
    r"(?:最多|不超过)?(?:\d+天)?(?:的)?(?:长期|短期|频繁|偶尔|适量|异地|全国|海外|国内|跨省|短途|不定期)?出差"
    r"|出差(?:意愿)?[:：]?(?:接受|可以|愿意|同意)"
)
_DECLINE = re.compile(
    r"(?:不能|不愿意?|不|无法|拒绝|不可|不便|不可以)(?:接受|适应|安排)?(?:任何|长期|短期|频繁|异地|全国|海外|临时)?出差"
    r"|出差(?:意愿)?[:：]?(?:不接受|不可以|不愿意|拒绝|否)"
)


def travel_intent(text):
    claims = set()
    for sentence in _SPLIT.split(_text(text)):
        if re.search(
            r"以前|曾经|过去|上份|当时|之前|要求|可能|考虑|面议|待定|视情况|再议",
            sentence,
        ):
            continue
        for clause in re.split(r"[,，]", sentence):
            if _DECLINE.search(clause):
                claims.add(False)
            elif _ACCEPT.search(clause):
                claims.add(True)
    return claims


_STORE_COUNT = re.compile(
    r"(?:同时|同期|同一时期|同一时间|同一时段)(?:负责|本人|个人|独立|最多|共|负责对)?"
    r"(?:直接管理|直接负责|直管)(?:了|的|门店数[为达:]?|共|最多)?(\d{1,8})家(?:门店|店铺|分店|直营店|零售店|店)"
    r"|(?:直接管理|直管)的门店(?:同期|同时)(?:达到|达|共|为)?(\d{1,8})家"
)
_MONTHLY_DAYS = re.compile(
    r"(?:每月|每个月|每自然月|月度)(?:最多|可接受|能够|能接受|愿意|接受|可以|可|能|允许|最高|有)?"
    r"(?:最多|不超过|上限为?)?出差(?:最多|不超过|上限为?|天数为?|可达)?(\d{1,2})天"
    r"|出差(?:天数)?(?:上限)?(?:每月|每个月|月度)(?:最多|不超过|最高|上限为?|为)?(\d{1,2})天"
)


def _count_digits(match):
    """Read unambiguous Chinese tens next to 天 or 家. Never combine a range."""
    value = match[0].replace("两", "二")
    digits = "零一二三四五六七八九"
    if len(value) == 1 and value in digits:
        return str(digits.index(value))
    if value.count("十") == 1:
        tens, ones = value.split("十")
        if len(tens) < 2 and len(ones) < 2:
            return str(
                (digits.index(tens) if tens else 1) * 10
                + (digits.index(ones) if ones else 0)
            )
    return value


def disclosed_values(part, text):
    """Only unequivocal counts in the agreed unit. No totals or range endpoints."""
    result = set()
    for sentence in _SPLIT.split(_text(text)):
        if re.search(
            r"团队|协助|累计|先后|参与|间接|约|估计|至少|以上|不到|少于|或|至|[-~]|超过了|要求|未曾|未直接|计划",
            sentence,
        ):
            continue
        sentence = re.sub(
            r"[零一二两三四五六七八九十]+(?=家|天)", _count_digits, sentence
        )
        if part == "direct_stores":
            if re.search(
                r"没有|不足|没能|最多不超过|并未|不曾|非本人|未能|仅仅负责", sentence
            ):
                continue
            pattern = _STORE_COUNT
        elif part == "max_days":
            if travel_intent(sentence) != {True}:
                continue
            pattern = _MONTHLY_DAYS
        else:
            continue
        for match in pattern.finditer(sentence):
            result.add(int(match[1] or match[2]))
    return result
