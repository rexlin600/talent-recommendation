"""Map explicitly disclosed resume collection fields to their owning entries."""

from __future__ import annotations

import re
from collections import defaultdict
from dataclasses import dataclass, field
from datetime import date
from decimal import Decimal
from typing import TYPE_CHECKING, Protocol
from urllib.parse import urlsplit

from app.common.util.credential_privacy import mask_credential_identifiers
from app.common.util.resume_disclosures import language_values, unsafe_statement
from app.common.util.resume_text_util import resume_lookup_key, resume_text

if TYPE_CHECKING:
    from app.common.util.resume_file_util import SourceText
    from app.schemas.resume.response import EvidenceItem

DETAIL_ALIASES = {
    "certificate_issuer": (
        "证书颁发机构",
        "发证机构",
        "发证单位",
        "颁发机构",
        "颁发单位",
    ),
    "certificate_issued": ("证书取得日期", "颁发日期", "取得日期", "发证日期"),
    "certificate_valid_from": ("证书有效期起始", "有效期起始", "生效日期"),
    "certificate_validity": ("证书有效期", "有效期"),
    "detail_expiry": ("证书有效期截止", "有效期截止", "有效期至", "到期日期", "有效至"),
    "certificate_scope": (
        "证书许可范围",
        "证照范围",
        "许可范围",
        "执业范围",
        "执业地区",
        "执业地域",
        "适用范围",
        "适用地区",
        "发证辖区",
        "准驾车型",
        "准驾类别",
        "驾驶证类别",
    ),
    "certificate_validity_note": (
        "证书有效期说明",
        "证照有效期说明",
        "有效期说明",
        "证书状态",
        "证照状态",
        "驾驶证状态",
        "驾照状态",
    ),
    "award_issuer": ("奖项授予单位", "授予单位", "颁奖单位", "颁奖机构"),
    "award_date": ("获得奖项日期", "获奖日期", "获奖时间", "颁奖日期"),
    "award_expiry": ("奖项有效期", "奖项有效期截止", "奖项有效至"),
    "award_description": ("奖项说明", "获奖说明", "奖项描述", "说明"),
    "detail_proficiency": (
        "语言熟练度",
        "技能熟练度",
        "工具熟练度",
        "熟练程度",
        "掌握程度",
        "熟练度",
    ),
    "language_grade": (
        "语言成绩",
        "语言等级",
        "语言水平",
        "等级或成绩",
        "等级",
        "成绩",
    ),
    "skill_years": ("技能使用年限", "使用年限", "使用时间"),
    "skill_last_used": ("最近使用日期", "最后使用日期", "最近使用时间"),
    "link_address": ("链接地址", "外部链接", "网址", "URL", "链接"),
    "publication_link": ("论文链接", "专利链接", "论文或专利"),
    "link_title": ("链接标题", "页面标题", "标题"),
    "link_type": ("链接类型",),
    "work_role": ("工作角色", "团队角色", "角色"),
    "work_team_size": ("团队人数", "团队规模", "团队大小"),
    "intent_notice": (
        "到岗所需天数",
        "到岗所需时间",
        "到岗时间",
        "到岗天数",
        "到岗周期",
    ),
}

DETAIL_SECTIONS = {
    "外部链接": "link",
    "链接": "link",
    "个人链接": "link",
}

DETAIL_ANCHORS = frozenset(
    {
        "certificate",
        "award",
        "language",
        "skill",
        "tool",
        "link",
        "link_address",
        "publication_link",
    }
)

DETAIL_FAMILIES = (
    frozenset(
        {
            "certificate",
            "certificate_issuer",
            "certificate_issued",
            "certificate_valid_from",
            "certificate_validity",
            "certificate_scope",
            "certificate_validity_note",
            "detail_expiry",
        }
    ),
    frozenset(
        {
            "award",
            "award_issuer",
            "award_date",
            "award_expiry",
            "award_description",
            "detail_expiry",
        }
    ),
    frozenset(
        {
            "language",
            "detail_proficiency",
            "language_grade",
            "detail_expiry",
            "certificate_validity",
        }
    ),
    frozenset(
        {"skill", "tool", "detail_proficiency", "skill_years", "skill_last_used"}
    ),
    frozenset({"link", "link_address", "publication_link", "link_title", "link_type"}),
)

PROFICIENCY_PROOF = {
    1: ("了解", "初级", "入门"),
    2: ("掌握", "熟悉"),
    3: ("熟练",),
    4: ("精通", "专业级"),
    5: ("专家",),
}

_PROFICIENCY_CODE = {
    label: code for code, labels in PROFICIENCY_PROOF.items() for label in labels
}
_COLLECTIONS = {
    "skill": ("skills", "skillName", 192, 150),
    "tool": ("skills", "skillName", 192, 150),
    "language": ("languages", "languageName", 96, 100),
    "award": ("awards", "awardName", 192, 100),
    "certificate": ("certificates", "certificateName", 192, 100),
    "link": ("links", "url", 1024, 100),
    "link_address": ("links", "url", 1024, 100),
    "publication_link": ("links", "url", 1024, 100),
}
_DESCRIPTION_FIELDS = {
    "certificate_issuer": ("certificates", "issuerName", 192),
    "award_issuer": ("awards", "issuerName", 192),
    "award_description": ("awards", "description", 1000),
    "link_title": ("links", "title", 192),
}
_CERTIFICATE_TEXT_FIELDS = {
    "certificate_scope": "credentialScope",
    "certificate_validity_note": "validityNote",
}
_DATE_FIELDS = {
    "certificate_issued": ("certificates", "issuedOn"),
    "certificate_valid_from": ("certificates", "validFrom"),
    "award_date": ("awards", "awardedOn"),
    "skill_last_used": ("skills", "lastUsedDate"),
}
_LINK_TYPES = {
    "主页": 1,
    "个人主页": 1,
    "个人网站": 1,
    "github": 2,
    "作品集": 3,
    "论文": 4,
    "专利": 4,
    "论文或专利": 4,
    "其他": 5,
}
_DATE_TEXT = r"\d{4}(?:[年./-]\d{1,2}月?[./-]|年\d{1,2}月)\d{1,2}日?"
_DATE_RANGE = re.compile(rf"\s*({_DATE_TEXT})\s*(?:至|到|~|—|–|-)\s*({_DATE_TEXT})\s*")
_PAREN_ANNOTATION = re.compile(r"\s*([^()（）]+?)\s*[（(]([^()（）]+)[）)]\s*")
_LANGUAGE_QUALIFIER = re.compile(
    r"(?:母语|(?:大学)?英语[四六]级|CET\s*[- ]?[46](?:\s+\d{3}分?)?|"
    r"雅思(?:\s*\d(?:\.\d)?分?)?|IELTS(?:\s*\d(?:\.\d)?分?)?|"
    r"托福(?:\s*\d{2,3}分?)?|TOEFL(?:\s*\d{2,3}分?)?|(?:JLPT\s*)?N[1-5]|"
    r"[一二三]级[甲乙]等|[ABC][12])",
    re.IGNORECASE,
)
_QUALIFIER_GAP = re.compile(r"\s+")


class MappingTag(Protocol):
    key: str
    value: str
    quote: str
    offset: int
    scope: str | None


@dataclass
class _Entry:
    fields: dict[str, object] = field(default_factory=dict)
    proofs: dict[str, MappingTag] = field(default_factory=dict)

    def apply(self, values: dict[str, object], tag: MappingTag) -> None:
        for key, value in values.items():
            if key not in self.fields:
                self.fields[key] = value
                self.proofs[key] = tag


def parse_team_size(value: str) -> dict[str, int]:
    return _parse_count(value, "人|位|名", "teamSize", 4294967295)


_NOTICE_PRESETS = {
    **dict.fromkeys(
        ("一周", "一个星期", "一星期", "一周内", "一个星期内", "一星期内"), 7
    ),
    **dict.fromkeys(
        (
            "两周",
            "二周",
            "两个星期",
            "两星期",
            "两周内",
            "二周内",
            "两个星期内",
            "两星期内",
        ),
        14,
    ),
    **dict.fromkeys(("一月内", "一个月", "一个月内", "1个月", "1个月内"), 30),
    **dict.fromkeys(
        (
            "两月内",
            "二月内",
            "两个月",
            "两个月内",
            "二个月",
            "二个月内",
            "2个月",
            "2个月内",
        ),
        60,
    ),
    **dict.fromkeys(("三月内", "三个月", "三个月内", "3个月", "3个月内"), 90),
    **dict.fromkeys(("半年", "半年内", "六个月", "六个月内", "6个月", "6个月内"), 180),
}


def parse_notice_days(value: str) -> dict[str, int]:
    normalized = resume_lookup_key(value).rstrip("。")
    if normalized in {"立即", "立即到岗", "随时", "随时到岗"}:
        return {"noticePeriodDays": 0}
    token = re.sub(r"\s+", "", normalized).removesuffix("到岗")
    if token in _NOTICE_PRESETS:
        return {"noticePeriodDays": _NOTICE_PRESETS[token]}
    if match := re.fullmatch(r"(\d{1,5})(?:周|星期)(?:内)?", token):
        count = int(match[1]) * 7
        return {"noticePeriodDays": count} if count <= 65535 else {}
    return _parse_count(normalized, "天|日", "noticePeriodDays", 65535)


def parse_perpetual(value: str) -> int | None:
    """Only normalize an explicit validity type, never the absence of an end date."""
    normalized = resume_lookup_key(value).rstrip("。")
    if normalized in {"长期", "长期有效", "终身", "终身有效", "永久", "永久有效"}:
        return 1
    if normalized in {"非长期", "非长期有效"}:
        return 0
    return None


def _parse_count(value: str, units: str, field_name: str, limit: int) -> dict[str, int]:
    match = re.fullmatch(rf"(\d{{1,10}})\s*(?:{units})?", resume_lookup_key(value))
    if match and 0 <= (count := int(match[1])) <= limit:
        return {field_name: count}
    return {}


def _day(value: str) -> date | None:
    match = re.fullmatch(
        r"(\d{4})(?:年|[./-])(\d{1,2})(?:月|[./-])(\d{1,2})日?",
        re.sub(r"\s+", "", resume_text(value)),
    )
    if match and 1900 <= int(match[1]) <= 2100:
        try:
            return date(*(int(part) for part in match.groups()))
        except ValueError:
            pass
    return None


def _date_window(value: str, group: str, range_allowed: bool) -> dict[str, object]:
    if group not in {"certificates", "languages", "awards"}:
        return {}
    if (
        group in {"certificates", "awards"}
        and (perpetual := parse_perpetual(value)) is not None
    ):
        return {"perpetual": perpetual}
    if expiry := _day(value):
        return {"validUntil": expiry}
    if (
        range_allowed
        and group in {"certificates", "awards"}
        and (match := _DATE_RANGE.fullmatch(resume_text(value)))
    ):
        start, end = map(_day, match.groups())
        if start and end and start <= end:
            return {"validFrom": start, "validUntil": end}
    return {}


def _proficiency(value: str, group: str, grade: bool) -> dict[str, object]:
    if group not in {"languages", "skills"} or (grade and group != "languages"):
        return {}
    key = resume_lookup_key(value)
    code = _PROFICIENCY_CODE.get(key)
    result: dict[str, object] = (
        {"proficiencyText": value[:64]}
        if group == "languages" and (grade or not code)
        else {}
    )
    if code:
        result["proficiencyCode"] = code
    return result


def _supplement(tag: MappingTag, group: str) -> dict[str, object]:
    key, value = tag.key, tag.value
    if field := _CERTIFICATE_TEXT_FIELDS.get(key):
        return (
            {field: mask_credential_identifiers(value)[:128]}
            if group == "certificates"
            else {}
        )
    if key in _DESCRIPTION_FIELDS:
        owner, name, limit = _DESCRIPTION_FIELDS[key]
        if group == "certificates":
            value = mask_credential_identifiers(value)
        return {name: value[:limit]} if owner == group else {}
    if key == "award_expiry":
        return (
            _date_window(value, group, range_allowed=True) if group == "awards" else {}
        )
    if key in _DATE_FIELDS:
        owner, name = _DATE_FIELDS[key]
        if owner == group and (parsed := _day(value)):
            return {name: parsed}
        if group == "certificates" and key == "certificate_valid_from":
            note = f"有效期起始：{mask_credential_identifiers(value)}"
            return {"validityNote": note[:128]}
        return {}
    if key in {"detail_expiry", "certificate_validity"}:
        parsed = _date_window(value, group, range_allowed=key == "certificate_validity")
        if group == "certificates" and (not parsed or "perpetual" in parsed):
            parsed["validityNote"] = mask_credential_identifiers(value)[:128]
        return parsed
    if key in {"detail_proficiency", "language_grade"}:
        return _proficiency(value, group, grade=key == "language_grade")
    if (
        key == "skill_years"
        and group == "skills"
        and (
            match := re.fullmatch(
                r"(\d{1,3}(?:\.\d)?)\s*(?:年)?", resume_lookup_key(value)
            )
        )
    ):
        return {"yearsOfExperience": Decimal(match[1])}
    if (
        key == "link_type"
        and group == "links"
        and (code := _LINK_TYPES.get(resume_lookup_key(value)))
    ):
        return {"linkType": code}
    return {}


def _valid_url(value: str) -> str | None:
    if len(value) > 1024 or not re.fullmatch(r"(?i)https?://[^\s]+", value):
        return None
    try:
        return urlsplit(value).hostname
    except ValueError:
        return None


def _link_entry(tag: MappingTag) -> dict[str, object]:
    label = re.split(r"[:\t]| {2,}", resume_text(tag.quote), maxsplit=1)[0]
    kind = (
        4
        if tag.key == "publication_link"
        else _LINK_TYPES.get(resume_lookup_key(label))
    )
    result: dict[str, object] = {"url": tag.value}
    if kind is not None:
        result["linkType"] = kind
    return result


def _new_entries(tag: MappingTag) -> list[_Entry]:
    group, name, limit, _ = _COLLECTIONS[tag.key]
    if group == "links":
        if not _valid_url(tag.value):
            return []
        entry = _Entry()
        entry.apply(_link_entry(tag), tag)
        return [entry]
    entries = []
    for part in re.split(r"[,，、;；]", tag.value):
        value = part.strip()
        if not value:
            continue
        if group == "languages" and unsafe_statement(value):
            continue
        value, details = _qualifying_name(value, group)
        if group == "languages":
            if language := language_values(value):
                value = language.pop("languageName")
                details.update(language)
                if level := details.get("proficiencyText"):
                    details.update(_proficiency(level, group, grade=True))
            elif not re.fullmatch(
                r"[A-Za-z][A-Za-z -]{1,40}|[\u3400-\u9fff]{1,6}[话文]", value
            ):
                continue
        if group == "certificates":
            value = mask_credential_identifiers(value)
        entry = _Entry()
        if group == "skills":
            details["skillType"] = 2 if tag.key == "tool" else 1
        entry.apply({name: value[:limit], **details}, tag)
        entries.append(entry)
    return entries


def _qualifying_name(value: str, group: str) -> tuple[str, dict[str, object]]:
    if group not in {"skills", "languages"}:
        return value, {}
    if match := _PAREN_ANNOTATION.fullmatch(value):
        alternatives = [(match[1].strip(), match[2].strip())]
    elif group == "languages":
        alternatives = [
            (value[: gap.start()], value[gap.end() :])
            for gap in _QUALIFIER_GAP.finditer(value)
        ]
    else:
        alternatives = []
    for name, remark in alternatives:
        if resume_lookup_key(remark) in _PROFICIENCY_CODE or (
            group == "languages" and _LANGUAGE_QUALIFIER.fullmatch(resume_text(remark))
        ):
            return name, _proficiency(remark, group, grade=group == "languages")
    return value, {}


def _apply_detail(entry: _Entry, values: dict[str, object], tag: MappingTag) -> None:
    start = entry.fields.get("validFrom") or values.get("validFrom")
    end = entry.fields.get("validUntil") or values.get("validUntil")
    if isinstance(start, date) and isinstance(end, date) and start > end:
        return
    if end is not None and entry.fields.get("perpetual") == 1:
        entry.fields.pop("perpetual", None)
        entry.proofs.pop("perpetual", None)
    if end is not None and values.get("perpetual") == 1:
        values = {key: value for key, value in values.items() if key != "perpetual"}
    previous_note = entry.proofs.get("validityNote")
    if (
        tag.key == "certificate_validity_note"
        and "validityNote" in values
        and previous_note is not None
        and previous_note.key != tag.key
    ):
        del entry.fields["validityNote"]
        del entry.proofs["validityNote"]
    entry.apply(values, tag)


def _same_scope(anchor: MappingTag, detail: MappingTag) -> bool:
    return anchor.scope == detail.scope


def apply_resume_details(
    data: dict, tags: list[MappingTag], source: SourceText, evidence: list[EvidenceItem]
) -> None:
    """Build ordered entries and attach metadata only to a uniquely identified owner."""
    entries: dict[str, list[_Entry]] = defaultdict(list)
    anchor: MappingTag | None = None
    active: _Entry | None = None
    pending_link: list[MappingTag] = []
    for tag in tags:
        if tag.key in DETAIL_ANCHORS:
            group = _COLLECTIONS[tag.key][0]
            candidates = _new_entries(tag)
            anchor, active = tag, candidates[0] if len(candidates) == 1 else None
            entries[group].extend(candidates)
            if active is not None and group == "links":
                for prior in pending_link:
                    if _same_scope(tag, prior):
                        _apply_detail(active, _supplement(prior, group), prior)
            pending_link = []
        elif tag.key in DETAIL_ALIASES:
            is_link_detail = tag.key in {"link_title", "link_type"}
            if active is not None and anchor is not None and _same_scope(anchor, tag):
                group = _COLLECTIONS[anchor.key][0]
                values = _supplement(tag, group)
                if (
                    group == "links"
                    and values
                    and all(name in active.fields for name in values)
                ):
                    active = None
                else:
                    _apply_detail(active, values, tag)
                    if not is_link_detail or group == "links":
                        continue
            if is_link_detail:
                pending_link.append(tag)
        else:
            anchor, active = None, None
            pending_link = []

    limits = {group: limit for group, _, _, limit in _COLLECTIONS.values()}
    for group, candidates in entries.items():
        if not candidates:
            continue
        rows = data.setdefault(group, [])
        for entry in candidates:
            if len(rows) >= limits[group]:
                break
            if group == "links" and "linkType" not in entry.fields:
                if _valid_url(entry.fields["url"]) in {"github.com", "www.github.com"}:
                    entry.apply({"linkType": 2}, entry.proofs["url"])
                else:
                    entry.fields["linkType"] = 5
            if entry.fields not in rows:
                offset = len(rows)
                rows.append(entry.fields)
                evidence.extend(
                    source.evidence(
                        f"{group}.{offset}.{name}",
                        mask_credential_identifiers(tag.quote)
                        if group == "certificates"
                        else tag.quote,
                        tag.offset,
                    )
                    for name, tag in entry.proofs.items()
                )
