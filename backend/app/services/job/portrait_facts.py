"""Prepare scoped job evidence and validate proposed portrait conditions."""

import json
import re
import unicodedata
from collections import defaultdict
from collections.abc import Mapping
from dataclasses import dataclass
from decimal import Decimal
from difflib import SequenceMatcher
from hashlib import sha256
from io import StringIO
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field, ValidationError

from app.common.enums.job_enums import Acceptance
from app.common.util.resume_contact_mask import ResumeContactMask
from app.models.job import JOB_ARCHIVE_FIELD_TABLES
from app.schemas.job_portrait import (
    PORTRAIT_KIND_DIMENSIONS,
    JobPortraitRule,
    PortraitKind,
    PortraitTier,
)
from app.services.job.portrait_rules import (
    FUNCTION_PATTERNS,
    OPPORTUNITY_FIELDS,
    SCOPED_KINDS,
    comparable_problem,
    original_threshold,
)

PRODUCER_VERSION = "job-portrait-v9"

_FIELDS = (
    "title",
    "title_concept_code",
    "job_category_path",
    "company_name",
    "industry_concept_code",
    "education_level_min",
    "work_years_min",
    "work_years_max",
    "responsibilities",
    "summary_text",
    "work_context",
    "job_notes",
    "keywords",
    "work_city",
    "work_mode",
    "employment_type",
    "expected_start_date",
    "salary_min",
    "salary_max",
    "salary_currency",
    "salary_period",
    "salary_notes",
)
_DETAIL_FIELDS = {
    "job_qualification": (
        "related_experience",
        "other_requirements",
        "bonus_notes",
        "accepts_self_study",
        "accepts_interns",
        "accepts_fresh_graduates",
    ),
    "job_work_location": ("location_text",),
    "job_work_schedule": (
        "schedule_text",
        "start_time",
        "end_time",
        "break_text",
        "rest_text",
    ),
    "job_client": ("project_name", "introduction"),
}
_REQUIREMENT_KINDS = {
    1: "skill",
    2: "tool",
    3: "method",
    4: "language",
    5: "certificate",
    6: "industry",
    7: "role",
    8: "experience",
    9: "major",
}
_TIER_ORDER = {
    tier: index
    for index, tier in enumerate(
        ("hard", "required", "requirement", "preferred", "bonus")
    )
}
MINIMUM_EDUCATION = {1: "高中", 2: "大专", 3: "本科", 4: "硕士", 5: "博士"}
_WORK_MODES = {1: "现场", 2: "混合", 3: "远程"}
_EMPLOYMENT_TYPES = {1: "全职", 2: "兼职", 3: "实习", 4: "合同用工"}
_PAY_PERIODS = {
    1: ("月", "month"),
    2: ("年", "year"),
    3: ("日", "day"),
    4: ("小时", "hour"),
}
_ACCEPTANCE_FIELDS = {
    "accepts_self_study": ("自考学历", "education_mode"),
    "accepts_interns": ("实习生", "candidate_stage"),
    "accepts_fresh_graduates": ("应届生", "candidate_stage"),
}
_PROTECTED = re.compile(
    r"性别|男(?:士|性|生)|女(?:士|性|生)|男女|年龄|岁以[上下]|\d+\s*周?岁|"
    r"未婚|已婚|婚育|婚姻|怀孕|生育|民族|户籍|籍贯|国籍|外籍|出生日期|宗教|残疾|身高|体重|"
    r"政治面貌|身份证|手机号|联系电话|微信号|二维码|"
    r"https?://|www\.|[\w.+-]+@[\w.-]+\.[a-zA-Z]{2,}|(?<!\d)1[3-9]\d{9}(?!\d)|"
    r"(?<![0-9A-Za-z])[1-9]\d{16}[0-9Xx](?![0-9A-Za-z])|"
    r"\b(?:age|gender|sex|male|female|marital status|date of birth|ethnicity|religion|"
    r"nationality|citizenship|disability status|health condition|passport number)\b",
    re.IGNORECASE,
)
_REQUIRED = re.compile(
    r"必须|必需|必备|硬性|不可缺|只接受|需(?:要)?(?:具备|持有)|须(?:具备|持有)|\brequired\b|\bmust\b",
    re.IGNORECASE,
)
_PREFERRED = re.compile(
    r"优先|优选|优先考虑|\bpreferred\b|\bdesirable\b", re.IGNORECASE
)
_BONUS = re.compile(r"加分|额外优势|\bbonus\b|\bplus\b", re.IGNORECASE)
_NEGATED = re.compile(
    r"无需|无须|不用|不要求|不作要求|不限制|不限(?!于)|可无|不强制|经验可免|无明确要求|"
    r"无(?:相关)?(?:工作)?经验(?:也|亦)?可|"
    r"\bnot required\b|\bno (?:requirement|restriction|experience required)\b",
    re.IGNORECASE,
)
_ALTERNATIVE = re.compile(
    r"或|[两二三]选[一1]|[两二三]者之一|满足其[一1]|任选|任一|若|如果|如有|如需|视情况|\b(?:or|if|when)\b",
    re.IGNORECASE,
)
_CHOICE = re.compile(r"或(?:者)?|\bor\b", re.IGNORECASE)
_CONDITIONAL = re.compile(
    r"若|如果|如有|如需|视情况|除非|\b(?:if|when|unless)\b", re.IGNORECASE
)
_SPLIT = re.compile(r"[。；;\n\r]+")
_CLAUSE = re.compile(r"[，；;。\n\r]+|(?<!\d),|,(?!\d)")
_INTENT = {
    kind
    for kind, dimension in PORTRAIT_KIND_DIMENSIONS.items()
    if dimension == "intent"
}
_CONTAINED_TYPES = _INTENT | {
    "certificate",
    "education",
    "work_years",
    "function",
    "responsibility_scope",
    "experience",
    "project",
}
_REQUIRED_FIELDS = {
    "responsibilities",
    "summary_text",
    "job_notes",
    "related_experience",
    "other_requirements",
    "requirement_name",
    "evidence_text",
}
_CONTACT_MASK = ResumeContactMask([])
_RAW_CONTACT = re.compile(
    r"联系人|联系方式|联系电话|联系邮箱|联络方式|负责招聘|招聘对接|客户负责人|客户接口人|"
    r"报名方式|请联系|面试通知|手机号?|微信|钉钉|通讯地址|姓名[\s：:]|"
    r"\b(?:recruiter|contact|phone|mobile|tel|wechat|whatsapp|e-?mail|full name)\b|"
    r"\b(?:mr|mrs|ms)\.\s+[A-Za-z]+|"
    r"(?<![0-9])\+\d{1,3}[ .-][\d ().-]{6,20}\d",
    re.IGNORECASE,
)
_RAW_SCOPES = {
    "duties": r"(?:岗位|职位|工作|主要)(?:职责(?:与(?:工作)?内容)?|内容|任务)|responsibilities|what you(?: will|['’]ll) do",
    "qualification": r"任职(?:要求|资格|条件|门槛)|(?:应聘|任用|招聘|岗位|职位)(?:要求|资格|条件)|(?:基本|专业|技能|经验|学历|技术|能力|证书|语言)要求|qualifications|requirements",
    "required": r"(?:必要|必备|硬性)(?:条件|要求)|must-have(?: qualifications)?",
    "preferred": r"优先(?:条件|要求|项)|preferred qualifications|nice to have",
    "bonus": r"加分(?:条件|项)|bonus qualifications",
    "industry": r"(?:公司|企业|雇主|客户|项目)(?:介绍|背景|场景|行业)|所属行业|业务领域|业务方向",
    "intent": r"薪(?:酬|资)(?:待遇|范围)?|工资|待遇|工作(?:年限|经验|城市|地点|地址|区域|时间|安排|模式)|用工(?:方式|类型)|雇佣类型|班次|排班|到岗(?:时间|日期)",
}
_RAW_SCOPE = re.compile(
    "^(?:"
    + "|".join(f"(?P<{name}>{pattern})" for name, pattern in _RAW_SCOPES.items())
    + r")(?=$|[\s：:])",
    re.IGNORECASE,
)
_RAW_ITEM = re.compile(
    r"^(?:[一二三四五六七八九十]{1,3}[、.．]|[（(]?\d{1,3}[、.．)）]|[#•*\-]+)\s*"
)
_RAW_HEADER = re.compile(r"^[^：:\t]{1,28}[：:\t]")
_RAW_SIGNAL = re.compile(
    r"负责|独立(?:开展|完成|执行|搭建|使用)|具备|掌握|熟悉|擅长|精通|有.{1,45}经验|"
    r"学历|证书|驾驶证|普通话|英语|语言|统招|全日制|应届|实习|上岗|到岗|相关专业|"
    r"优先|加分|\b(?:experienced|experience|proficient|required|preferred|must)\b",
    re.IGNORECASE,
)
_MAX_SEGMENTS = 144
_MAX_TEXT = 28000
_MAX_ORIGINAL_SEGMENTS = 144
_MAX_ORIGINAL_TEXT = 22000
_MAX_CONDITIONS = 160


@dataclass(frozen=True)
class Segment:
    ref: str
    source_table: str
    source_id: str
    field: str
    text: str
    complete: bool
    line_no: int | None = None
    section: str | None = None

    def evidence(self, quote: str | None = None) -> dict:
        return {
            "source_table": self.source_table,
            "source_id": self.source_id,
            "field": self.field,
            "quote": self.text if quote is None else quote,
        } | ({"line_no": self.line_no} if self.line_no is not None else {})


@dataclass(frozen=True)
class PortraitOriginal:
    snapshot_id: int
    field: Literal["input_text", "raw_text"]
    text: str


@dataclass(frozen=True)
class PortraitInputs:
    segments: tuple[Segment, ...]
    anchors: tuple[dict, ...]
    original_digest: str | None = None

    def model_text(self) -> str:
        return json.dumps(
            {
                "facts": [
                    {"ref": part.ref, "field": part.field, "text": part.text}
                    | ({"section": part.section} if part.section else {})
                    for part in self.segments
                    if part.line_no is None
                ],
                "original": [
                    {
                        "ref": part.ref,
                        "field": part.field,
                        "line": part.line_no,
                        "text": part.text,
                    }
                    | ({"section": part.section} if part.section else {})
                    for part in self.segments
                    if part.line_no is not None
                ],
            },
            ensure_ascii=False,
            separators=(",", ":"),
        )

    def digest(self, model_version: str) -> bytes:
        payload = [
            PRODUCER_VERSION,
            model_version,
            self.original_digest,
            [
                part.evidence() | {"complete": part.complete, "section": part.section}
                for part in self.segments
            ],
            self.anchors,
        ]
        return sha256(
            json.dumps(
                payload, ensure_ascii=False, sort_keys=True, default=str
            ).encode()
        ).digest()


class InvalidPortraitOutput(ValueError):
    pass


class _Evidence(BaseModel):
    model_config = ConfigDict(extra="forbid", strict=True, hide_input_in_errors=True)
    ref: str = Field(pattern=r"^f[1-9][0-9]{0,2}$")
    quote: str = Field(min_length=1, max_length=400)


class _Proposal(BaseModel):
    model_config = ConfigDict(extra="forbid", strict=True, hide_input_in_errors=True)
    tier: PortraitTier
    kind: PortraitKind
    label: str = Field(min_length=1, max_length=192)
    evidence: list[_Evidence] = Field(min_length=1, max_length=3)
    rule: JobPortraitRule | None = None


class _Response(BaseModel):
    model_config = ConfigDict(extra="forbid", strict=True, hide_input_in_errors=True)
    conditions: list[dict] = Field(max_length=_MAX_CONDITIONS)


def _norm(value: str) -> str:
    return re.sub(r"\s+", "", unicodedata.normalize("NFKC", value).casefold())


def _private(value: str) -> bool:
    return bool(
        _PROTECTED.search(unicodedata.normalize("NFKC", value))
        or _CONTACT_MASK.text(value) != value
    )


def _safe(value) -> list[str]:
    return [part for part, _ in _safe_pieces(value)]


def _safe_pieces(value):
    if value is None:
        return
    values = value if isinstance(value, (list, tuple)) else [value]
    for source in (
        part.strip()
        for item in values
        if item is not None
        for part in _SPLIT.split(str(item))
    ):
        yield from _without_private_clauses(source)


def _without_private_clauses(source):
    if not source:
        return
    if not _private(source):
        yield source, True
    elif not _ALTERNATIVE.search(source):
        for part in _CLAUSE.split(source):
            part = part.strip()
            if part and not _private(part):
                yield part, False


def _original_segments(original: PortraitOriginal, offset: int) -> list[Segment]:
    candidates = []
    section = None
    in_contact_section = False
    for line_no, value in enumerate(StringIO(original.text, newline=None), 1):
        value = value.strip()
        if not value:
            continue
        comparable = unicodedata.normalize("NFKC", value)
        heading = _RAW_ITEM.sub("", comparable, count=1).strip(" *_#")
        contact = bool(_RAW_CONTACT.search(heading))
        if contact and (
            section is None
            or _RAW_CONTACT.search(_CLAUSE.split(heading, maxsplit=1)[0])
        ):
            section = None
            in_contact_section = True
            continue
        match = _RAW_SCOPE.match(heading)
        if match:
            section = match.lastgroup
            in_contact_section = False
            if not heading[match.end() :].strip(" \t：:"):
                continue
        elif in_contact_section:
            continue
        elif _RAW_HEADER.match(heading):
            # Tabular JD rows carry a name and a value on the same line.
            section = None
        if not (section or _RAW_SIGNAL.search(heading)):
            continue
        weight = (
            0
            if section in {"qualification", "required", "preferred", "bonus"}
            or _REQUIRED.search(heading)
            or _PREFERRED.search(heading)
            or _BONUS.search(heading)
            else 1
            if section in {"intent", "industry"}
            else 2
        )
        pieces = (
            (
                (piece.strip(), False)
                for piece in _CLAUSE.split(value)
                if piece.strip() and not (_RAW_CONTACT.search(piece) or _private(piece))
            )
            if contact and not _ALTERNATIVE.search(value)
            else ()
            if contact
            else _without_private_clauses(value)
        )
        for piece, untouched in pieces:
            for start, text, complete in _evidence_chunks(piece):
                candidates.append(
                    (
                        weight,
                        line_no,
                        value.index(piece) + start,
                        text,
                        untouched and complete,
                        section,
                    )
                )

    # Give specific qualifications room even when they follow a long duties section.
    selected = []
    characters = 0
    for item in sorted(candidates):
        text = item[3]
        if len(selected) >= _MAX_ORIGINAL_SEGMENTS:
            break
        if characters + len(text) > _MAX_ORIGINAL_TEXT:
            continue
        selected.append(item)
        characters += len(text)
    return [
        Segment(
            f"f{offset + index}",
            "job_parse_snapshot",
            str(original.snapshot_id),
            original.field,
            text,
            complete=complete,
            line_no=line_no,
            section=scope,
        )
        for index, (_, line_no, _, text, complete, scope) in enumerate(
            sorted(selected, key=lambda item: item[1:3]), 1
        )
    ]


def _evidence_chunks(value: str):
    if len(value) <= 400:
        yield 0, value, True
        return
    for sentence in re.finditer(r"[^。；;]+[。；;]*", value):
        text = sentence.group()
        for start in range(0, len(text), 400):
            yield sentence.start() + start, text[start : start + 400], len(text) <= 400


def _condition(tier, kind, label, evidence, *, basis="explicit", **typed):
    return {
        "tier": tier,
        "kind": kind,
        "dimension": PORTRAIT_KIND_DIMENSIONS[kind],
        "label": label,
        "basis": basis,
        "evidence": evidence,
        **typed,
    }


def _priority(phrase: str) -> str:
    if _NEGATED.search(phrase):
        return "requirement"
    if _BONUS.search(phrase):
        return "bonus"
    if _PREFERRED.search(phrase):
        return "preferred"
    return (
        "required"
        if _REQUIRED.search(phrase) and not _ALTERNATIVE.search(phrase)
        else "requirement"
    )


def _number(value) -> str:
    return f"{Decimal(str(value)).normalize():f}"


def _range_label(lower, upper) -> str:
    if lower is None:
        return f"至多 {_number(upper)}"
    if upper is None:
        return f"至少 {_number(lower)}"
    if lower == upper:
        return _number(lower)
    return f"{_number(lower)}–{_number(upper)}"


def _present_evidence(*sources):
    return [part.evidence() for parts in sources for part in parts][:3]


def _salary_condition(facts, typed):
    lower, upper = facts.get("salary_min"), facts.get("salary_max")
    minimum, maximum = typed["salary_min"], typed["salary_max"]
    if not minimum and not maximum:
        return None
    currency = facts.get("salary_currency") or ""
    period_label, period = _PAY_PERIODS.get(facts.get("salary_period"), ("", ""))
    unit = "/".join(part for part in (currency, period) if part)
    currency_label = "元" if currency == "CNY" else f" {currency}" if currency else ""
    period_text = f"/{period_label}" if period_label else ""
    return _condition(
        "requirement",
        "salary",
        f"{_range_label(lower, upper)}{currency_label}{period_text}",
        _present_evidence(
            minimum, maximum, typed["salary_period"], typed["salary_currency"]
        ),
        min_value=lower,
        max_value=upper,
        unit=unit or None,
    )


def _stated_condition(anchors, kind, label, sources, *, tier="requirement", **typed):
    if not label or _private(label) or _NEGATED.search(label):
        return
    for text in _safe(label):
        evidence = _present_evidence(sources)
        if len(text) <= 192 and evidence:
            anchors.append(_condition(tier, kind, text, evidence, **typed))


def _anchors_from_fields(fact, typed, industry_name):
    anchors = []
    degree = fact.get("education_level_min")
    if degree in MINIMUM_EDUCATION:
        _stated_condition(
            anchors,
            "education",
            f"{MINIMUM_EDUCATION[degree]}及以上",
            typed["education_level_min"],
            tier="hard",
            min_value=degree,
            unit="degree",
        )

    minimum, maximum = typed["work_years_min"], typed["work_years_max"]
    if minimum or maximum:
        lower, upper = fact.get("work_years_min"), fact.get("work_years_max")
        anchors.append(
            _condition(
                "hard",
                "work_years",
                f"{_range_label(lower, upper)} 年工作经验",
                _present_evidence(minimum, maximum),
                unit="year",
                min_value=lower,
                max_value=upper,
            )
        )

    for field, kind, label in (
        ("title", "role", fact.get("title")),
        ("company_name", "company", fact.get("company_name")),
        ("industry_concept_code", "industry", industry_name),
        ("work_city", "work_city", fact.get("work_city")),
        ("work_mode", "work_mode", _WORK_MODES.get(fact.get("work_mode"))),
        (
            "employment_type",
            "employment_type",
            _EMPLOYMENT_TYPES.get(fact.get("employment_type")),
        ),
        (
            "expected_start_date",
            "availability",
            f"期望 {fact['expected_start_date']} 到岗"
            if fact.get("expected_start_date")
            else None,
        ),
    ):
        code = fact.get(
            {
                "role": "title_concept_code",
                "industry": "industry_concept_code",
                "work_city": "work_city_code",
            }.get(kind)
        )
        _stated_condition(anchors, kind, label, typed[field], concept_code=code)

    if salary := _salary_condition(fact, typed):
        anchors.append(salary)
    return anchors


_STATED_TYPES = {
    "education_mode": re.compile(r"全日制|非全日制|统招|自考|函授"),
    "education": re.compile(r"高中|大专|专科|本科|硕士|博士|研究生|学历(?:要求|门槛)"),
    "candidate_stage": re.compile(r"应届|实习生|在校生|毕业生"),
    "language": re.compile(
        r"普通话|英语|粤语|日语|韩语|法语|德语|西班牙语|雅思|托福|\b(?:CET|IELTS|TOEFL)[ -]*[1-8]?\b",
        re.IGNORECASE,
    ),
    "certificate": re.compile(
        r"驾驶(?:证|执照)|驾照|证书|资[质格]证|操作证|上岗证|焊工证|电工证|叉车证|特种作业证|[一二]级建造师"
    ),
    "major": re.compile(r"相关专业|专业[者优]|专业(?:背景|要求)"),
    "work_schedule": re.compile(r"轮班|排班|早晚班|夜班|倒班|白班|班制|双休|单休"),
    "business_domain": re.compile(r"(?:业务领域|业务方向|业务板块|业务条线)"),
    "client_sector": re.compile(r"(?:服务|对接|面向).{0,20}(?:客户|客户群体)"),
    "project": re.compile(r"项目(?:经验|经历|实施|交付)"),
    "achievement": re.compile(r"成功案例|标杆案例|过往业绩|销售业绩"),
    "experience": re.compile(r"经验|经历|做过|任职|工作背景"),
}


def _stated_kind(text):
    return next(
        (kind for kind, pattern in _STATED_TYPES.items() if pattern.search(text)), None
    )


def _accepted_candidate_anchor(anchors, segments, value, kind, topic):
    if value in {Acceptance.NO, Acceptance.YES} and segments:
        label = f"{'不接受' if value == Acceptance.NO else '接受'}{topic}"
        _stated_condition(anchors, kind, label, segments)


_SCOPE_OF_RESPONSIBILITY = re.compile(
    r"(?:管理|带领|统筹|负责|覆盖).{0,15}(?:[\d一二三四五六七八九十]+\s*人|全国|大区|多个城市|"
    r"预算|跨区域|跨部门|多个门店|多个团队|团队规模|直线团队|区域业务)|"
    r"(?:管理范围|汇报对象|直线汇报|下属规模|覆盖范围|负责区域|直属团队|团队规模)[：:]?"
)
_DUTY_ACTION = re.compile(
    r"^(?:日常|主要|独立|具体|协助|能够|能)?\s*"
    r"(?:负责|承担|管理|带领|统筹|执行|开展|编写|完成|处理|实施|设计|维护|开发|运营|对接|"
    r"实施|分析|组织|监督|支持|配合|接待|沟通|制定|优化|监控|跟进|记录|巡查|上架|分拣|包装)"
)
_SOURCE_LABEL = re.compile(r"^[^：:\t]{1,24}(?:[：:]|\t+)")


def _statement_text(text):
    text = _RAW_ITEM.sub("", text.strip()).strip("、。；;")
    if "\t" in text or _RAW_SCOPE.match(text):
        text = _SOURCE_LABEL.sub("", text, count=1).strip()
    return text


def _statements(source, *, whole=False):
    text = _statement_text(source.text)
    alternatives = _ALTERNATIVE.search(text)
    independent = _CLAUSE.split(text)
    if whole or alternatives:
        first, *remainder = independent
        if (
            not whole
            and remainder
            and _NEGATED.search(first)
            and _REQUIRED.search(remainder[0])
            and _ALTERNATIVE.search(remainder[0])
        ):
            statements = (remainder[0],)
        else:
            statements = (text,)
    else:
        statements = independent
    for clause in statements:
        text = _statement_text(clause)
        if text and len(text) <= 192 and not _NEGATED.search(text):
            yield text


def _complete_choice(source_text, label):
    if _CONDITIONAL.search(source_text):
        return False
    source_parts = _CHOICE.split(_statement_text(source_text))
    if len(source_parts) != 2 or len(_CHOICE.split(label)) != 2:
        return False
    first = _norm(_REQUIRED.sub("", source_parts[0]).strip("，,。；; "))
    second = _norm(source_parts[1].strip("，,。；; "))
    return bool(first and second and first in _norm(label) and second in _norm(label))


def _statement_conditions(
    source, *, kind=None, priority=None, classify=False, whole=False
):
    for text in _statements(source, whole=whole):
        text_kind = (_stated_kind(text) if classify else None) or kind
        if text_kind is None:
            continue
        tier = priority or _priority(text)
        whole_choice = _complete_choice(text, text)
        if tier == "requirement" and whole_choice and _REQUIRED.search(text):
            tier = "required"
        if tier == "requirement" and source.section in {
            "required",
            "preferred",
            "bonus",
        }:
            tier = source.section
        if tier == "required" and (
            not source.complete
            or (_ALTERNATIVE.search(source.text) and not whole_choice)
            or text_kind in _INTENT | {"education", "work_years"}
        ):
            tier = "requirement"
        label = text
        if text_kind == "work_schedule":
            for opening, closing in (("（", "）"), ("(", ")")):
                if label.count(opening) - label.count(closing) == 1:
                    label += closing
        yield _condition(tier, text_kind, label, [source.evidence(text)])


def _duty_conditions(source):
    for text in _statements(source, whole=True):
        scoped = _SCOPE_OF_RESPONSIBILITY.search(text)
        if (
            scoped
            or _DUTY_ACTION.search(text)
            or any(pattern.search(text) for pattern in FUNCTION_PATTERNS.values())
            or (source.complete and _RAW_ITEM.match(source.text))
        ):
            yield _condition(
                "requirement",
                "responsibility_scope" if scoped else "function",
                text,
                [source.evidence(text)],
            )


def _raw_baseline(segments, anchors):
    anchored_kinds = {row["kind"] for row in anchors}
    authoritative = anchored_kinds & (
        _INTENT | {"education", "work_years", "candidate_stage", "education_mode"}
    )
    for part in segments:
        if part.section == "duties" and "function" not in anchored_kinds:
            yield from _duty_conditions(part)
        elif part.section in {
            "qualification",
            "required",
            "preferred",
            "bonus",
            "intent",
        } or (
            _REQUIRED.search(part.text)
            or _PREFERRED.search(part.text)
            or _BONUS.search(part.text)
        ):
            for row in _statement_conditions(part, classify=True):
                if row["kind"] in authoritative and row["tier"] not in {
                    "preferred",
                    "bonus",
                }:
                    continue
                yield row


def prepare_portrait_inputs(
    fact,
    details,
    *,
    field_source_ids: Mapping[str, int],
    original: PortraitOriginal | None = None,
    industry_name: str | None = None,
) -> PortraitInputs:
    parts = []
    characters = 0

    def append(table, source_id, field, value, *, section=None):
        nonlocal characters
        added = []
        for source, untouched in _safe_pieces(value):
            for _, text, complete in _evidence_chunks(source):
                if len(parts) >= _MAX_SEGMENTS or characters + len(text) > _MAX_TEXT:
                    return added
                part = Segment(
                    f"f{len(parts) + 1}",
                    table,
                    str(source_id),
                    field,
                    text,
                    complete=untouched and complete,
                    section=section,
                )
                parts.append(part)
                added.append(part)
                characters += len(text)
        return added

    def append_fact(field):
        table = JOB_ARCHIVE_FIELD_TABLES[field].name
        identity = field_source_ids.get(table)
        return (
            [] if identity is None else append(table, identity, field, fact.get(field))
        )

    typed = {field: append_fact(field) for field in _FIELDS}
    anchors = _anchors_from_fields(fact, typed, industry_name)

    for row in details.get("job_requirement", ()):
        if row.get("evidence_origin") not in {1, 2}:
            continue
        reference = append(
            "job_requirement",
            row["id"],
            "requirement_name",
            row.get("requirement_name"),
            section="qualification",
        )
        evidence = append(
            "job_requirement",
            row["id"],
            "evidence_text",
            row.get("evidence_text"),
            section="qualification",
        )
        name = row.get("requirement_name")
        kind = _REQUIREMENT_KINDS.get(row.get("requirement_type"))
        if not name or not reference or not kind or _private(name):
            continue
        scope = f"{name} {row.get('evidence_text') or ''}"
        if _NEGATED.search(name):
            continue
        if _NEGATED.search(scope) and not _ALTERNATIVE.search(scope):
            scope = next(
                (
                    text
                    for text in _CLAUSE.split(scope)
                    if _norm(name) in _norm(text) and not _NEGATED.search(text)
                ),
                name,
            )
        priority = _priority(scope)
        if (
            priority == "requirement"
            and row.get("is_must_have")
            and not _ALTERNATIVE.search(scope)
        ):
            priority = "required"
        threshold = row.get("min_years")
        values = (
            {"min_value": threshold, "unit": "year"} if threshold is not None else {}
        )
        anchors.append(
            _condition(
                priority,
                kind,
                name,
                [part.evidence() for part in (*reference, *evidence)][:3],
                concept_code=row.get("concept_code"),
                certificate_id=row.get("certificate_id"),
                min_proficiency_code=row.get("min_proficiency_code"),
                experience_group=row.get("experience_group"),
                **values,
            )
        )

    for table, fields in _DETAIL_FIELDS.items():
        for row in details.get(table, ()):
            stored = {}
            for field in fields:
                section = (
                    "bonus"
                    if field == "bonus_notes"
                    else "qualification"
                    if table == "job_qualification"
                    else None
                )
                stored[field] = append(
                    table, row["id"], field, row.get(field), section=section
                )
            if table == "job_qualification":
                for field, (label, kind) in _ACCEPTANCE_FIELDS.items():
                    _accepted_candidate_anchor(
                        anchors, stored[field], row.get(field), kind, label
                    )
                for field, kind, tier in (
                    ("related_experience", "experience", None),
                    ("other_requirements", None, None),
                    ("bonus_notes", "other", "bonus"),
                ):
                    for source in stored[field]:
                        anchors.extend(
                            _statement_conditions(
                                source, kind=kind, priority=tier, classify=True
                            )
                        )
            elif table == "job_work_schedule":
                for field in ("schedule_text", "break_text", "rest_text"):
                    for source in stored[field]:
                        anchors.extend(
                            _statement_conditions(
                                source, kind="work_schedule", whole=True
                            )
                        )
                times = _present_evidence(stored["start_time"], stored["end_time"])
                if not stored["schedule_text"] and len(times) == 2:
                    label = f"{times[0]['quote']}–{times[1]['quote']}"
                    anchors.append(
                        _condition("requirement", "work_schedule", label, times)
                    )

    for source in typed["responsibilities"]:
        anchors.extend(_duty_conditions(source))

    original_digest = None
    if original is not None:
        original_parts = _original_segments(original, len(parts))
        for row in anchors:
            if row["tier"] == "hard" and row["kind"] in {"education", "work_years"}:
                proofs = [
                    part.evidence()
                    for part in original_parts
                    if original_threshold(row["kind"], part.text)
                ]
                row["evidence"].extend(proofs[:2])
        anchors.extend(_raw_baseline(original_parts, anchors))
        parts.extend(original_parts)
        content_digest = sha256(original.text.encode("utf-8")).hexdigest()
        original_digest = f"{original.snapshot_id}:{original.field}:{content_digest}"
    return PortraitInputs(tuple(parts), tuple(anchors), original_digest)


def _aligned(label: str, quote: str) -> bool:
    original, target = _norm(quote), _norm(label)
    if target and target in original:
        return True
    found = SequenceMatcher(None, target, original, autojunk=False).find_longest_match()
    return found.size >= 3 and found.size * 3 >= len(target) * 2


def _condition_label(row):
    label = _norm(row["label"])
    return (
        re.sub(r"[()\[\],。;]", "", label) if row["kind"] == "work_schedule" else label
    )


def _complete_alternatives(quote, labels):
    quote = quote.rstrip("。.;； ")
    if _CONDITIONAL.search(quote) or len(_CLAUSE.split(quote)) != 1:
        return False
    branches = _CHOICE.split(quote)
    return (
        len(branches) == len(labels)
        and {
            re.sub(r"(?:均可|即可|二选一|优先|加分)$", "", _requirement_key(branch))
            for branch in branches
        }
        == labels
    )


def _ground_rule(rule, evidence):
    terms = [term.model_dump() for term in rule.terms]
    if any(
        _private(term["label"])
        or _NEGATED.search(term["label"])
        or term["kind"] in {*OPPORTUNITY_FIELDS, "work_years", "education"}
        or comparable_problem(term)
        or any(
            term[field] is not None
            for field in (
                "concept_code",
                "certificate_id",
                "min_value",
                "max_value",
                "unit",
                "min_proficiency_code",
            )
        )
        for term in terms
    ):
        return None
    quotes = [item["quote"] for item in evidence]
    if not all(
        any(_norm(term["label"]) in _norm(quote) for quote in quotes) for term in terms
    ):
        return None
    common = [
        quote
        for quote in quotes
        if all(_norm(term["label"]) in _norm(quote) for term in terms)
    ]
    labels = {_requirement_key(term["label"]) for term in terms}
    if len(labels) != len(terms):
        return None
    if rule.operator == "any" and not any(
        _complete_alternatives(quote, labels) for quote in common
    ):
        return None
    if rule.operator == "all" and any(_ALTERNATIVE.search(quote) for quote in quotes):
        return None
    if rule.same_experience and (
        any(term["kind"] not in SCOPED_KINDS for term in terms)
        or not any(re.search(r"同(?:一|个|一段)|同段", quote) for quote in common)
    ):
        return None
    return rule.model_dump(mode="json")


def _requirement_key(label):
    return re.sub(
        r"^(?:必须|必备|需具备|须具备|需持有|须持有|持有|具备)+", "", _norm(label)
    ).strip("。；;")


def _ground(proposal: _Proposal, by_ref: dict[str, Segment]) -> dict | None:
    label = proposal.label.strip()
    if not label or _private(label):
        return None
    evidence = []
    clauses = []
    for proof in proposal.evidence:
        part = by_ref.get(proof.ref)
        quote = proof.quote.strip()
        if part is None or not quote or quote not in part.text or _private(quote):
            return None
        scopes = [
            clause
            for clause in _CLAUSE.split(part.text)
            if (quote in clause or clause in quote) and _aligned(label, clause)
        ]
        if scopes and all(_NEGATED.search(clause) for clause in scopes):
            return None
        evidence.append(part.evidence(quote))
        qualification = part.field in _REQUIRED_FIELDS or part.section in {
            "qualification",
            "required",
        }
        if (
            qualification
            and part.complete
            and _complete_choice(part.text, label)
            and (_REQUIRED.search(part.text) or part.section == "required")
            and _norm(label) in _norm(quote)
        ):
            clauses.append("required")
        for clause in scopes:
            if _norm(label) not in _norm(clause) or _NEGATED.search(clause):
                continue
            priority = _priority(clause)
            if priority == "requirement" and part.section in {
                "required",
                "preferred",
                "bonus",
            }:
                priority = part.section
            if priority != "required" or (
                part.complete and qualification and not _ALTERNATIVE.search(part.text)
            ):
                clauses.append(priority)
    if not any(_aligned(label, item["quote"]) for item in evidence):
        return None
    if _ALTERNATIVE.search(label) and not any(
        _norm(label) in _norm(item["quote"]) for item in evidence
    ):
        return None
    # A quoted fact can support an inferred requirement. Promotion requires the
    # label and a recruiting qualifier in the same source clause.
    tier = proposal.tier
    if tier in {"hard", "required"}:
        tier = "required" if "required" in clauses else "requirement"
    if proposal.kind in _INTENT | {"education", "work_years"} and tier == "required":
        tier = "requirement"
    if tier in {"preferred", "bonus"} and tier not in clauses:
        if _PREFERRED.search(label) or _BONUS.search(label):
            return None
        tier = "requirement"
    if tier == "requirement":
        # A model may overlook the source's explicit preference or bonus wording.
        tier = next(
            (value for value in ("bonus", "preferred") if value in clauses), tier
        )
    basis = (
        "explicit"
        if tier in {"required", "preferred", "bonus"} and tier in clauses
        else "inferred"
    )
    rule = _ground_rule(proposal.rule, evidence) if proposal.rule else None
    if proposal.rule and rule is None:
        return None
    return _condition(
        tier,
        proposal.kind,
        label,
        evidence,
        basis=basis,
        **({"rule": rule} if rule else {}),
    )


def validated_conditions(inputs: PortraitInputs, content: str | None) -> list[dict]:
    if not isinstance(content, str) or len(content) > 200000:
        raise InvalidPortraitOutput("岗位画像模型响应不可用")
    try:
        payload = _Response.model_validate_json(content)
    except ValidationError:
        raise InvalidPortraitOutput("岗位画像模型响应格式不符") from None

    by_ref = {part.ref: part for part in inputs.segments}
    proposed = []
    for item in payload.conditions:
        try:
            parsed = _Proposal.model_validate(item)
        except ValidationError:
            continue
        if row := _ground(parsed, by_ref):
            proposed.append(row)
    if payload.conditions and not proposed:
        raise InvalidPortraitOutput("模型候选条件均缺少可核对的岗位依据")

    def identity(row):
        family = (
            "capability" if row["kind"] in {"skill", "tool", "method"} else row["kind"]
        )
        return family, _norm(row["label"])

    structured = {
        (row["kind"], row["tier"], _requirement_key(row["label"]))
        for row in proposed
        if row.get("rule")
    }
    anchors = [
        row
        for row in inputs.anchors
        if row["tier"] == "hard"
        or (row["kind"], row["tier"], _requirement_key(row["label"])) not in structured
    ]
    anchored = {identity(row) for row in anchors}
    typed_thresholds = {row["kind"] for row in inputs.anchors if row["tier"] == "hard"}
    distinct_model = [
        row
        for row in proposed
        if row.get("rule")
        or (
            identity(row) not in anchored
            and not any(
                row["kind"] in _CONTAINED_TYPES
                and row["kind"] == anchor["kind"]
                and row["tier"] == anchor["tier"]
                and _condition_label(row) in _condition_label(anchor)
                for anchor in anchors
            )
            and not any(
                row["kind"] == anchor["kind"]
                and row["tier"] == anchor["tier"]
                and any(
                    _norm(row["label"]) in _norm(proof["quote"])
                    and source["source_table"] == proof["source_table"]
                    and source["source_id"] == proof["source_id"]
                    and source["field"] == proof["field"]
                    and source.get("line_no") == proof.get("line_no")
                    and _aligned(anchor["label"], proof["quote"])
                    for proof in row["evidence"]
                    for source in anchor["evidence"]
                )
                for anchor in anchors
            )
            and not (
                row["kind"] in typed_thresholds
                and row["basis"] == "inferred"
                and all(
                    proof["source_table"] == "job_parse_snapshot"
                    for proof in row["evidence"]
                )
            )
        )
    ]

    merged = defaultdict(list)
    for row in (*anchors, *distinct_model):
        typed = tuple(
            row.get(name) for name in ("min_value", "max_value", "experience_group")
        )
        merged[identity(row), typed].append(row)
    conditions = [
        min(
            duplicates,
            key=lambda row: (
                row["basis"] != "explicit",
                _TIER_ORDER[row["tier"]],
                not bool(row.get("rule")),
            ),
        )
        for duplicates in merged.values()
    ]
    if len(conditions) > _MAX_CONDITIONS:
        conditions = sorted(
            conditions,
            key=lambda row: (
                row["tier"] == "requirement",
                row["basis"] != "explicit",
                _TIER_ORDER[row["tier"]],
            ),
        )[:_MAX_CONDITIONS]
    return sorted(conditions, key=lambda row: _TIER_ORDER[row["tier"]])
