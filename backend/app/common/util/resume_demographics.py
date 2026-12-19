"""Accept explicitly disclosed demographic values from the candidate header."""

import re
from collections import defaultdict
from typing import TYPE_CHECKING

from app.common.constants.resume_parser_constants import DEMOGRAPHIC_CONFLICT
from app.common.util.resume_text_util import resume_lookup_key, resume_text
from app.schemas.resume.response import EvidenceItem

if TYPE_CHECKING:
    from app.common.util.resume_file_util import SourceText

AGE_LIMIT = 120
DEMOGRAPHIC_FIELDS = {"reportedAge", "genderCode", "birthYear", "birthMonth"}
HTML_GENDER_ICON_LOCATION = "HTML 基本信息 · 性别图标属性"
MAX_HEADER_LINES = 32

_AGE_NUMBER = r"(?P<age>\d{1,3})(?!\d)"
_AGE_LABEL = r"(?:年[ \t]*龄|age)"
_LABEL_ONLY = re.compile(r"^\s*" + _AGE_LABEL + r"\s*:?\s*$", re.IGNORECASE)
_LABEL_AGE = re.compile(
    r"^\s*" + _AGE_LABEL + r"\s*:?\s*" + _AGE_NUMBER + r"\s*(?:周?岁|years? old)?\s*$",
    re.IGNORECASE,
)
_AGE_VALUE = re.compile(
    r"^\s*" + _AGE_NUMBER + r"\s*(?:周?岁|years? old)\s*$", re.IGNORECASE
)
_INLINE_LABEL_AGE = re.compile(
    r"(?:^|[|｜\t ,，;；])(?P<quote>"
    + _AGE_LABEL
    + r"[ \t]*[:：][ \t]*"
    + _AGE_NUMBER
    + r"[ \t]*(?:周?岁|years? old)?)[ ]*(?=$|[|｜\t,，;；])",
    re.IGNORECASE,
)
_HTML_AGE = re.compile(
    r"^\s*"
    + _AGE_NUMBER
    + r"\s*周?岁\s*(?:\(\s*(?P<year>19\d{2}|20\d{2}|2100)\s*年\s*(?P<month>\d{1,2})\s*月\s*\))?\s*$"
)
_TEXT_GENDERS = {
    "男": 1,
    "男性": 1,
    "male": 1,
    "女": 2,
    "女性": 2,
    "female": 2,
    "其他": 3,
    "未知": 3,
    "unknown": 3,
}
_GENDER_LABEL_ONLY = re.compile(r"\s*(?:性[ \t]*别|gender)\s*:?\s*", re.IGNORECASE)
_GENDER_LABEL = re.compile(
    r"\s*(?:性[ \t]*别|gender)\s*:?\s*([^\n]+?)\s*", re.IGNORECASE
)
_INLINE_GENDER = re.compile(
    r"(?:^|[|｜\t ,，;；])(?P<quote>(?:性[ \t]*别|gender)\s*[:：]\s*"
    r"(?:男(?:性)?|女(?:性)?|其他|male|female|m|f))[ ]*(?=$|[|｜\t,，;；])",
    re.IGNORECASE,
)
_UNRELATED_HEADERS = {
    "教育经历",
    "教育背景",
    "学习经历",
    "求职意向",
    "工作经历",
    "工作经验",
    "项目经历",
    "项目经验",
    "自我评价",
    "个人评价",
    "个人优势",
    "证书与技能",
    "证书",
    "兴趣爱好",
    "家庭情况",
    "家庭成员",
    "紧急联系人",
    "education",
    "work experience",
    "employment history",
}


def age_value(match: re.Match) -> int | None:
    age = int(match["age"])
    return age if 0 <= age <= AGE_LIMIT else None


def reported_age_from_quote(quote: str) -> int | None:
    normalized = resume_text(quote)
    match = (
        _LABEL_AGE.fullmatch(normalized)
        or _HTML_AGE.fullmatch(normalized)
        or _AGE_VALUE.fullmatch(normalized)
    )
    return age_value(match) if match else None


def html_age_values(quote: str) -> dict[str, int]:
    match = _HTML_AGE.fullmatch(resume_text(quote))
    if not match or (age := age_value(match)) is None:
        return {}
    result = {"reportedAge": age}
    if match["year"] and 1 <= (month := int(match["month"])) <= 12:
        result.update(birthYear=int(match["year"]), birthMonth=month)
    return result


def gender_from_text(value: str) -> int | None:
    normalized = resume_text(value).casefold().strip()
    labelled = _GENDER_LABEL.fullmatch(normalized)
    if labelled:
        return {"m": 1, "f": 2}.get(labelled[1], _TEXT_GENDERS.get(labelled[1]))
    return _TEXT_GENDERS.get(normalized)


def _line_observations(source: "SourceText", name: str | None):
    found_name = False
    previous = ""
    offset = 0
    for line in source.value.splitlines(keepends=True)[:MAX_HEADER_LINES]:
        raw = line.rstrip("\r\n")
        normalized = resume_text(raw)
        if resume_lookup_key(normalized).strip(" :") in _UNRELATED_HEADERS:
            break
        has_name = bool(name and name in raw)
        found_name |= has_name
        if (age := reported_age_from_quote(raw)) is not None and (
            found_name or _LABEL_AGE.fullmatch(normalized)
        ):
            yield "reportedAge", age, source.evidence("basic.reportedAge", raw, offset)
        elif _LABEL_ONLY.fullmatch(resume_text(previous)):
            combined = previous + line.rstrip("\r\n")
            if (age := reported_age_from_quote(combined)) is not None:
                yield (
                    "reportedAge",
                    age,
                    source.evidence(
                        "basic.reportedAge", combined, offset - len(previous)
                    ),
                )
        elif has_name:
            for match in _INLINE_LABEL_AGE.finditer(raw):
                quote = match["quote"]
                if (age := age_value(match)) is not None:
                    yield (
                        "reportedAge",
                        age,
                        source.evidence(
                            "basic.reportedAge", quote, offset + match.start("quote")
                        ),
                    )
            for token in re.finditer(r"(?:^|(?<=[|｜\t]))[^|｜\t]+", raw):
                if (match := _AGE_VALUE.fullmatch(resume_text(token[0]))) and (
                    age := age_value(match)
                ) is not None:
                    quote = token[0].strip()
                    yield (
                        "reportedAge",
                        age,
                        source.evidence(
                            "basic.reportedAge", quote, offset + token.start()
                        ),
                    )
        if (
            _GENDER_LABEL_ONLY.fullmatch(resume_text(previous))
            and (gender := gender_from_text(combined := previous + raw)) is not None
        ):
            yield (
                "genderCode",
                gender,
                source.evidence("basic.genderCode", combined, offset - len(previous)),
            )
        elif (gender := gender_from_text(raw)) is not None and (
            found_name or _GENDER_LABEL.fullmatch(normalized)
        ):
            yield "genderCode", gender, source.evidence("basic.genderCode", raw, offset)
        elif has_name:
            for match in _INLINE_GENDER.finditer(raw):
                if (gender := gender_from_text(quote := match["quote"])) is not None:
                    yield (
                        "genderCode",
                        gender,
                        source.evidence(
                            "basic.genderCode", quote, offset + match.start("quote")
                        ),
                    )
        previous = line
        offset += len(line)


def reconcile_demographics(
    data: dict,
    source: "SourceText",
    evidence: list[EvidenceItem],
    warnings: list[str],
    *,
    joined_gender: list[tuple[int, EvidenceItem]] | None = None,
) -> None:
    basic = data.setdefault("basic", {})
    values = defaultdict(dict)
    for item in source.html_observations:
        if item.section != "basic" or item.field not in DEMOGRAPHIC_FIELDS:
            continue
        path = f"basic.{item.field}"
        if item.location:
            proof = EvidenceItem(field=path, quote=item.quote, location=item.location)
        elif item.quote in source.value:
            proof = source.evidence(path, item.quote)
        else:
            continue
        values[item.field].setdefault(int(item.value), proof)
    for field, value, proof in _line_observations(source, basic.get("name")):
        values[field].setdefault(value, proof)
    for value, proof in joined_gender or ():
        values["genderCode"].setdefault(value, proof)
    for field, entries in values.items():
        path = f"basic.{field}"
        if (existing := basic.get(field)) is not None and (
            proof := next((item for item in evidence if item.field == path), None)
        ):
            entries.setdefault(existing, proof)
    conflicts = {field for field, entries in values.items() if len(entries) > 1}
    if conflicts & {"birthYear", "birthMonth"}:
        conflicts |= {"birthYear", "birthMonth", "birthDay"}
    if conflicts:
        warnings.append(DEMOGRAPHIC_CONFLICT)
    for field in conflicts:
        basic.pop(field, None)
        evidence[:] = [item for item in evidence if item.field != f"basic.{field}"]
    for field, entries in values.items():
        if field in conflicts:
            continue
        value, proof = next(iter(entries.items()))
        basic[field] = value
        evidence[:] = [item for item in evidence if item.field != proof.field]
        evidence.append(proof)
