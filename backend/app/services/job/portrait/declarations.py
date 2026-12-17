"""Recognize employer declarations locally and parse comparable limits."""

import re
import unicodedata
from dataclasses import dataclass

from app.common.util.resume_contact_mask import ResumeContactMask

_PROTECTED = re.compile(
    r"性别|男(?:士|性|生)|女(?:士|性|生)|男女|年龄|岁以[上下]|\d+\s*周?岁|"
    r"(?:仅限|只限|只接受|限招|只招|限)[男女]|[男女](?:者)?(?:优先|优选|加分|为佳)|"
    r"未婚|已婚|婚育|婚姻|怀孕|生育|民族|户籍|籍贯|国籍|外籍|出生日期|宗教|残疾|身高|体重|"
    r"政治面貌|中共党员|共产党员|党员|共青团员|团员|身份证|手机号|联系电话|微信号|二维码|"
    r"https?://|www\.|(?<![\w.+-])[\w.+-]+@[\w.-]+\.[a-zA-Z]{2,}|(?<!\d)1[3-9]\d{9}(?!\d)|"
    r"(?<![0-9A-Za-z])[1-9]\d{16}[0-9Xx](?![0-9A-Za-z])|"
    r"\b(?:age|gender|sex|male|female|marital status|date of birth|ethnicity|religion|"
    r"nationality|citizenship|disability status|health condition|passport number)\b",
    re.IGNORECASE,
)
_CONTACT_MASK = ResumeContactMask([])


def is_private_condition_text(value: str) -> bool:
    return bool(
        _PROTECTED.search(unicodedata.normalize("NFKC", value))
        or _CONTACT_MASK.text(value) != value
    )


DEMOGRAPHIC_KINDS = frozenset({"age_declaration", "gender_declaration"})
DECLARATION_KINDS = DEMOGRAPHIC_KINDS | {"region_declaration"}
_UPPER_INCLUSIVE = {"不超过", "不得超过", "最多", "至多", "<=", "≤"}
_UPPER_EXCLUSIVE = {"不满", "未满", "不足", "低于", "小于", "<"}
_LOWER_INCLUSIVE = {"不低于", "不得低于", "至少", "年满", "满", ">=", "≥"}
_LOWER_EXCLUSIVE = {"高于", "大于", "超过", ">"}
_BOUND_PREFIXES = (
    _UPPER_INCLUSIVE | _UPPER_EXCLUSIVE | _LOWER_INCLUSIVE | _LOWER_EXCLUSIVE
)
_BOUNDS = "|".join(
    map(re.escape, sorted(_BOUND_PREFIXES, key=lambda value: (-len(value), value)))
)
_NUMBER = r"(?:[1-9]\d?)"
_AGE = (
    rf"(?P<prefix>{_BOUNDS})?\s*(?P<first>{_NUMBER})\s*(?:周?岁)?"
    rf"(?:\s*[-~～–—至到]\s*(?P<second>{_NUMBER})\s*(?:周?岁)?)?"
    r"(?:\s*(?P<suffix>及?以上|及?以下|以内|以外))?"
)
_GENDER = r"(?:男(?:性|士|生)?|女(?:性|士|生)?)"
_SOFT = r"(?:者?(?:优先(?:考虑)?|优选|加分|为佳))?"
_LEAD = r"(?:(?:应聘者|候选人|应聘人员)?(?:必须(?:为|是)?|仅限|只限|只接受|限招|只招|限|要求|优先考虑|优先|加分项)?[：:\s]*)"
_PATTERNS = {
    "age_declaration": re.compile(
        rf"{_LEAD}(?:(?:年龄(?:区间|范围|要求|限制)?)[：:\s]*)?"
        rf"(?P<subject>{_AGE})\s*{_SOFT}"
    ),
    "gender_declaration": re.compile(
        rf"{_LEAD}(?:性别(?:要求|限制)?[：:\s]*)?(?:优先(?:考虑)?|限|仅限)?(?P<subject>{_GENDER})\s*{_SOFT}"
    ),
}
_CLAUSE = re.compile(r"[，,。;；\r\n]+")
_EXPLICIT = re.compile(
    r"年龄|性别|周?岁|(?:仅限|只限|只接受|限招|只招|限)[男女]|[男女](?:性|士|生|(?:者)?(?:优先|优选|加分|为佳))"
)
_DECLARATION_CONTEXT = re.compile(
    r"^(?:任职要求|任职资格|硬性要求|优先条件|加分项|必要条件)\s*[：:\t]\s*"
)
_BULLET = re.compile(r"^(?:[0-9]{1,2}[、.．)）]|[-•])\s*")


@dataclass(frozen=True)
class DemographicRequirement:
    kind: str
    min_age: int | None = None
    max_age: int | None = None
    gender: str | None = None


def demographic_requirement(row) -> DemographicRequirement | None:
    """Promote a published standalone declaration with an unambiguous value."""
    kind = row["kind"]
    if (
        kind not in DEMOGRAPHIC_KINDS
        or row.get("basis") != "explicit"
        or not row.get("enabled", True)
        or row.get("rule")
        or row.get("experience_group")
    ):
        return None
    label = unicodedata.normalize("NFKC", row["label"]).strip().rstrip("。.")
    match = _PATTERNS[kind].fullmatch(label)
    if not match:
        return None
    if kind == "gender_declaration":
        return DemographicRequirement(kind, gender=match["subject"][0])
    prefix, suffix = match["prefix"], match["suffix"]
    first = int(match["first"])
    if match["second"]:
        second = int(match["second"])
        if prefix or suffix or first > second:
            return None
        return DemographicRequirement(kind, min_age=first, max_age=second)
    if prefix and suffix or suffix == "以外":
        return None
    if prefix in _UPPER_EXCLUSIVE:
        return DemographicRequirement(kind, max_age=first - 1)
    if prefix in _UPPER_INCLUSIVE or suffix in {"以下", "及以下", "以内"}:
        return DemographicRequirement(kind, max_age=first)
    if prefix in _LOWER_EXCLUSIVE:
        return DemographicRequirement(kind, min_age=first + 1)
    if prefix in _LOWER_INCLUSIVE or suffix in {"以上", "及以上"}:
        return DemographicRequirement(kind, min_age=first)
    return DemographicRequirement(kind, min_age=first, max_age=first)


def local_declarations(text, *, section=None):
    """Yield only bounded, verbatim, employer-declared clauses, with no names or contact data."""
    for raw in _CLAUSE.split(text):
        quote = raw.strip()
        body = unicodedata.normalize("NFKC", quote).strip()
        body = _DECLARATION_CONTEXT.sub("", _BULLET.sub("", body))
        regional = re.fullmatch(
            r"(?:[0-9]{1,2}[、.．]\s*)?((?:[\u3400-\u9fff]{2,8}(?:省|自治区|市)以外(?:地区)?|外地)(?:的)?人(?:员)?(?:不要|不接受|不考虑))",
            body,
        )
        if regional:
            yield "region_declaration", regional[1], "hard", quote
            continue
        if not _EXPLICIT.search(body):
            continue
        for kind, pattern in _PATTERNS.items():
            m = pattern.fullmatch(body)
            if not m:
                continue
            subject = m["subject"].strip()
            tier = (
                "tag"
                if section == "bonus" or "加分" in quote
                else "preferred"
                if section == "preferred" or re.search(r"优先|优选|为佳", quote)
                else "hard"
            )
            label = (
                "年龄要求 "
                + re.sub(r"\s+|周(?=岁)", "", re.sub(r"[~～–—至到]", "–", subject))
                if kind == "age_declaration"
                else "性别要求 " + subject[0]
            )
            if demographic_requirement(
                {"kind": kind, "label": label, "basis": "explicit"}
            ):
                tier = "hard"
            yield kind, label, tier, quote
            break


def is_sourced_declaration(row):
    """A narrow exemption from redaction, restricted to validated recruitment terms."""
    return row["kind"] in DECLARATION_KINDS and any(
        kind == row["kind"] and label == row["label"]
        for proof in row.get("evidence") or ()
        for kind, label, _, _ in local_declarations(proof["quote"])
    )


def contains_review_declaration(row):
    if row["kind"] in DECLARATION_KINDS:
        return demographic_requirement(row) is None
    return any(
        term["kind"] in DECLARATION_KINDS
        for term in (row.get("rule") or {}).get("terms", ())
    )
