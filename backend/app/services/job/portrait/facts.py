"""Prepare scoped job evidence and validate proposed portrait conditions."""

import json
import re
import unicodedata
from collections import defaultdict
from collections.abc import Mapping
from dataclasses import dataclass, replace
from decimal import Decimal
from difflib import SequenceMatcher
from hashlib import sha256
from io import StringIO
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field, ValidationError

from app.common.facets import FACETS, facet_for_job_kind
from app.common.util.residence_util import (
    LOCAL,
    stated_expected_cities,
    stated_residences,
)
from app.common.util.term_text import term_text
from app.common.util.work_pattern_util import (
    stated_work_pattern,
    work_acceptance_options,
)
from app.models.job import JOB_ARCHIVE_FIELD_TABLES
from app.schemas.job.portrait import (
    PORTRAIT_KIND_DIMENSIONS,
    JobPortraitRule,
    LegacyPortraitTier,
    PortraitKind,
    PortraitTier,
)
from app.services.job.knowledge import JobRegions, work_area_city_code
from app.services.job.portrait.declarations import (
    DECLARATION_KINDS,
    local_declarations,
)
from app.services.job.portrait.occupational_target import build_occupational_target
from app.services.job.portrait.occupational_terms import (
    career_qualification,
    conjoined_duration_clauses,
    occupational_misreading,
    open_skill_groups,
    skill_thresholds,
    typed_qualification,
)
from app.services.job.portrait.project_scope import (
    project_admissions,
    role_rows,
    scope_requirements,
)
from app.services.job.portrait.rules import (
    DUTY_PATTERNS,
    FACT_KINDS,
    OPPORTUNITY_FIELDS,
    SCOPED_KINDS,
    bind_work_cities,
    candidate_stage_declaration,
    comparable_problem,
    education_allowance,
    interview_relaxation,
    is_private_condition_text,
    original_threshold,
    placeholder_requirement,
    risk_review_key,
    school_tiers,
    soft_work_threshold,
    strip_leading_recency,
    term_label,
    unrestricted_requirement,
    work_cities,
)
from app.services.knowledge.mentions import extract_mentions

PRODUCER_VERSION = "job-portrait-v37"

_FIELDS = (
    "title",
    "title_concept_code",
    "company_name",
    "industry_concept_code",
    "responsibilities",
    "summary_text",
    "work_context",
    "job_notes",
    "work_mode",
    "employment_type",
    "expected_start_date",
    "salary_min",
    "salary_max",
    "salary_currency",
    "salary_period",
)
_WORK_TIME_FIELDS = (
    "schedule_text",
    "start_time",
    "end_time",
    "break_text",
    "rest_text",
)
_TIER_ORDER = {"hard": 0, "preferred": 1, "tag": 2}
MINIMUM_EDUCATION = {1: "高中", 2: "大专", 3: "本科", 4: "硕士", 5: "博士"}
_WORK_MODES = {1: "现场", 2: "混合", 3: "远程"}
_EMPLOYMENT_TYPES = {1: "全职", 2: "兼职", 3: "实习", 4: "合同用工"}
_PAY_PERIODS = {
    1: ("月", "month"),
    2: ("年", "year"),
    3: ("日", "day"),
    4: ("小时", "hour"),
}
_REQUIRED = re.compile(
    r"必须|必需|必备|硬性|不可缺|只接受|仅接受|一定(?:要|得|须|需|具备|持有)|"
    r"(?:须|需(?:要)?)\s*(?:具有|具备|持有|拥有|有|会|掌握|熟悉|熟练|精通|取得)|"
    r"^(?:(?:应聘者|候选人|求职者|申请人)\s*)?要求(?:\s*[：:]\s*)?|\brequired\b|\bmust\b",
    re.IGNORECASE,
)
_PREFERRED = re.compile(
    r"优先|优选|最好|希望|期望(?!(?:工作)?城市)|为佳|更佳|更好|优待|鼓励|建议|可(?:以|适当|酌情)?放宽|可(?:以)?(?:考虑|尝试)(?:约面|面试)|"
    r"\bpreferred\b|\bdesirable\b|\bnice to have\b",
    re.IGNORECASE,
)
_BONUS = re.compile(r"加分|额外优势|\bbonus\b|\bplus\b", re.IGNORECASE)
_NEGATED = re.compile(
    r"无需|无须|不用|不(?:一定|必)(?:要|须)?|(?:并?非|不是|并非是)(?:必须|必需|必备|硬性)|不需要|不要求|"
    r"无(?:硬性|强制|明确)?要求|不作(?:硬性)?要求|不优先|不加分|不限制|不限(?!于)|可无|不强制|经验可免|"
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
_CLAUSE_OR_BRACKET = re.compile(
    r"[（(）)]|但(?!不限于)|不过(?=有|希望|最好)|" + _CLAUSE.pattern
)
_PARENTHETICAL = re.compile(r"（[^（）]*）|\([^()]*\)")
_RELAXATION_EXAMPLES = re.compile(r"[（(](?:如(?!果|有|需)|例如|比如)[^（）()]*[）)]")
_LABEL_LIST = re.compile(r"[、，,]")
_SOFT_SUFFIX = re.compile(r"(?:者)?(?:优先(?:考虑)?|优选|加分)$")
_INTENT = {*OPPORTUNITY_FIELDS, "work_schedule"}
_CONTAINED_TYPES = _INTENT | {
    "certificate",
    "education",
    "work_years",
    "responsibility_scope",
    "experience",
    "project",
}
_RAW_CONTACT = re.compile(
    r"联系人|联系方式|联系电话|联系邮箱|联络方式|负责招聘|招聘对接|客户负责人|客户接口人|"
    r"报名方式|请联系|面试通知|手机号?|微信|钉钉|通讯地址|姓名[\s：:]|"
    r"\b(?:recruiter|contact|phone|mobile|tel|wechat|whatsapp|e-?mail|full name)\b|"
    r"\b(?:mr|mrs|ms)\.\s+[A-Za-z]+|"
    r"(?<![0-9])\+\d{1,3}[ .-][\d ().-]{6,20}\d",
    re.IGNORECASE,
)
_RAW_SCOPES = {
    "duties": r"(?:岗位|职位|工作|主要)(?:职责(?:与(?:工作)?内容)?|内容|任务)|工作场景|项目职责|responsibilities|what you(?: will|['’]ll) do",
    "qualification": r"任职(?:要求|资格|条件|门槛|资质)|(?:应聘|任用|招聘|岗位|职位)(?:要求|资格|条件)|(?:基本|专业|技能|经验|学历|技术|能力|证书|语言|工具|行业|项目|补充|其他|相关岗位/行业经验|工作年限)要求|qualifications|requirements",
    "required": r"(?:必要|必备|硬性?)(?:条件|要求|技能|资格|规则)|必须(?:满足(?:的)?(?:条件|要求))?|must-have(?: qualifications)?",
    "preferred": r"软条件|优先(?:条件|要求|考虑(?:条件)?|项|录用(?:条件)?)?|preferred qualifications|nice to have",
    "bonus": r"加分(?:条件|项|要求)?|附加优势|bonus qualifications",
    "industry": r"(?:公司|企业|雇主|客户|项目)(?:介绍|背景|场景|行业)|所属行业|业务领域|业务方向",
    "notes": r"(?:(?:招聘|岗位|补充|其他)(?:备注|说明)|备注)",
    "archive": r"薪(?:资|酬)(?:构成|组成)|(?:其他)?福利(?:待遇|说明|信息|项目)?|面试(?:流程|安排)|入职(?:材料|资料|说明|流程)",
    "intent": r"薪(?:酬|资)(?:待遇|范围)?|工资|待遇|工作(?:年限|经验|城市|地点|地址|区域|时间|安排|模式)|用工(?:方式|类型)|雇佣类型|班次|排班|到岗(?:时间|日期)",
}
_RAW_SCOPE = re.compile(
    "^(?:"
    + "|".join(f"(?P<{name}>{pattern})" for name, pattern in _RAW_SCOPES.items())
    + r")(?=$|[\s：:（(])",
    re.IGNORECASE,
)
_RAW_ITEM = re.compile(
    r"^(?:[（(]?[一二三四五六七八九十]{1,3}[、.．)）]|[（(]?\d{1,3}[、.．)）]|[#•●▪*\-]+)\s*"
)
_RAW_HEADER = re.compile(r"^[^：:\t]{1,28}[：:\t]")
_QUALIFICATION_SCOPES = {"qualification", "required"}
_SOFT_SCOPES = {"preferred", "bonus"}
_QUALIFICATION_FIELD = re.compile(
    r"^(?:最低学历|学历|学历形式|专业|工作年限|工作经验|相关经验|工作经历|从业经历|"
    r"行业经验|岗位经验|项目经验|技能|专业技能|实操技能|工具|工具使用|语言|"
    r"证书|证件|资格证书|证照|资质|方法|从业行业|行业|从事岗位|现居(?:城市|地区|地)?|"
    r"当前居住地|(?:当前)?所在地|期望(?:工作)?城市|工具|必备技能|常驻城市|出差要求)(?:要求)?[：:\t]"
)
_LOCATION_PARSERS = {
    "expected_city": stated_expected_cities,
    "current_location": stated_residences,
}
_RESIDENCE_WAIVER = re.compile(
    r"(?:所在地|现居(?:地|城市)?|居住地|常驻城市)(?:要求)?[：:\s]*(?:不限|不限制|无要求|全国)"
    r"|(?:不限|不限制)(?:所在地|现居地|居住地)"
)
_FACT_FIELD = re.compile(
    r"^\s*(?:(?P<major>专业)|(?P<language>语言)|(?P<certificate>证书|资格证书|证照|资质))"
    r"(?:要求)?[：:\t]"
)
_BUSINESS_EXPERIENCE_FIELD = re.compile(r"^相关(?:岗位\s*[/／]\s*)?行业经验[：:\t]")
_BUSINESS_AREA_NOISE = re.compile(
    r"要求|职责|专业技能|需要人|到岗后|入职后|主要负责|具体去|"
    r"^(?:基层|基础|普通|该|此|本)岗位$|[至以][上下]$|^(?:\d+|无|有|是|否|不限|没有)$"
)


def _stated_business_area(label):
    return bool(
        re.fullmatch(r"[\w+#.\- ]{2,24}", label)
        and not _BUSINESS_AREA_NOISE.search(label)
        and not unrestricted_requirement(label)
    )


_RAW_SIGNAL = re.compile(
    r"负责|独立(?:开展|完成|执行|搭建|使用)|具备|掌握|熟悉|擅长|精通|有.{1,45}经验|"
    r"学历|证书|驾驶证|普通话|英语|语言|统招|全日制|应届|实习|上岗|到岗|相关专业|"
    r"优先|加分|复核|核查|核验|核对|查验|夜班|轮班|倒班|出差|驻场|"
    r"\b(?:experienced|experience|proficient|required|preferred|must)\b",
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
    supplemental: bool = False
    kind_hint: str | None = None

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
    excluded_roles: tuple = ()
    selected_roles: tuple = ()

    def _covered_skills(self, part):
        """Omit only a fully grounded list. Preserve all contextual and mixed clauses."""
        if (
            not part.complete
            or part.supplemental
            or part.section not in _QUALIFICATION_SCOPES | _SOFT_SCOPES
        ):
            return False
        mentions = extract_mentions(part.text, declared=True)
        if len(mentions) < 2 or any(not m.proficiency_code for m in mentions):
            return False
        covered = {
            (term["label"], term.get("min_proficiency_code"))
            for row in self.anchors
            if any(
                p.get("source_table") == part.source_table
                and p.get("source_id") == part.source_id
                and p.get("field") == part.field
                and p.get("line_no") == part.line_no
                and p["quote"] in part.text
                for p in row.get("evidence", ())
            )
            for term in (row["rule"]["terms"] if row.get("rule") else (row,))
            if term["kind"] in _PRACTICE_SKILLS
        }
        cursor = 0
        for m in mentions:
            if (m.label, m.proficiency_code) not in covered or not re.fullmatch(
                r"(?:\s|[、，,及和与]|熟练|了解|掌握|精通|使用|运用|操作|要求|必须|需要|须|需|以及)*",
                part.text[cursor : m.start],
            ):
                return False
            cursor = m.end
        return not part.text[cursor:].strip("。；; ")

    def model_text(self, *, unresolved_only=False) -> str:
        segments = self.segments
        if unresolved_only:
            segments = tuple(p for p in segments if not self._covered_skills(p))
        return json.dumps(
            {
                "facts": [
                    {"ref": part.ref, "field": part.field, "text": part.text}
                    | ({"section": part.section} if part.section else {})
                    | ({"kind_hint": part.kind_hint} if part.kind_hint else {})
                    for part in segments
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
                    | ({"supplemental": True} if part.supplemental else {})
                    for part in segments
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
                part.evidence()
                | {
                    "complete": part.complete,
                    "section": part.section,
                    "supplemental": part.supplemental,
                    "kind_hint": part.kind_hint,
                }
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
    """岗位画像条件引用的原文证据。"""

    model_config = ConfigDict(extra="forbid", strict=True, hide_input_in_errors=True)
    ref: str = Field(description="原文事实编号", pattern=r"^f[1-9][0-9]{0,2}$")
    quote: str = Field(description="对应原文的直接引文", min_length=1, max_length=400)


class _Proposal(BaseModel):
    """待校验的岗位画像条件。"""

    model_config = ConfigDict(extra="forbid", strict=True, hide_input_in_errors=True)
    tier: PortraitTier | LegacyPortraitTier = Field(description="岗位要求的优先级")
    kind: PortraitKind = Field(description="岗位条件类别")
    facet_code: str | None = Field(
        description="关联的画像维度编码", default=None, max_length=48
    )
    label: str = Field(description="条件展示名称", min_length=1, max_length=192)
    evidence: list[_Evidence] = Field(
        description="支持本条件的原文证据", min_length=1, max_length=3
    )
    rule: JobPortraitRule | None = Field(
        default=None, description="用于核验条件的结构化规则"
    )


class _Response(BaseModel):
    """岗位画像候选条件集合，逐条校验后采用。"""

    model_config = ConfigDict(extra="forbid", strict=True, hide_input_in_errors=True)
    conditions: list[dict] = Field(
        description="模型提出的原始条件列表", max_length=_MAX_CONDITIONS
    )


def facet_prompt_catalog() -> str:
    return "\n".join(
        f"- {kind}: {code}（{FACETS[code].name}）"
        for kind in PORTRAIT_KIND_DIMENSIONS
        if kind not in DECLARATION_KINDS
        for code in (facet_for_job_kind(kind),)
    )


def _validate_proposal_facets(proposal):
    terms = [proposal, *(proposal.rule.terms if proposal.rule else ())]
    for term in terms:
        if term.facet_code is None:
            continue
        expected = facet_for_job_kind(
            term.kind,
            term.label,
            risk_key=risk_review_key(term.label) if term.kind == "risk" else None,
        )
        default = facet_for_job_kind(term.kind)
        if term.facet_code not in {expected, default}:
            raise InvalidPortraitOutput("岗位画像比较面与条件类型不一致")


def _norm(value: str) -> str:
    return re.sub(r"\s+", "", unicodedata.normalize("NFKC", value).casefold())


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
    if not is_private_condition_text(source):
        yield source, True
    elif not _ALTERNATIVE.search(source):
        for part in _CLAUSE.split(source):
            part = part.strip()
            if part and not is_private_condition_text(part):
                # Redacting a neighboring age/gender declaration must not erase
                # a complete, independent residence or travel requirement.
                work_requirement = not _CONDITIONAL.search(source) and (
                    any(parse(part, part) for parse in _LOCATION_PARSERS.values())
                    or work_acceptance_options(part)
                )
                yield (
                    part,
                    bool(
                        _RAW_SCOPE.match(source)
                        or _QUALIFICATION_FIELD.match(source)
                        or work_requirement
                    ),
                )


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
        field_label = _QUALIFICATION_FIELD.match(
            heading
        ) or _BUSINESS_EXPERIENCE_FIELD.match(heading)
        if match:
            if not (
                field_label
                and section in {"required", *_SOFT_SCOPES}
                and match.lastgroup == "qualification"
            ):
                section = match.lastgroup
            in_contact_section = False
            if not heading[match.end() :].strip(" \t：:"):
                continue
        elif field_label:
            if section not in {"required", *_SOFT_SCOPES}:
                section = "qualification"
            in_contact_section = False
        elif in_contact_section:
            continue
        elif _RAW_HEADER.match(heading):
            # Tabular JD rows carry a name and a value on the same line.
            section = None
        if section == "archive" or not (
            section
            or _RAW_SIGNAL.search(heading)
            or _CANDIDATE_GATE.search(heading)
            or risk_review_key(heading)
        ):
            continue
        weight = (
            0
            if section in _QUALIFICATION_SCOPES | _SOFT_SCOPES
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
                if piece.strip()
                and not (_RAW_CONTACT.search(piece) or is_private_condition_text(piece))
            )
            if contact and not _ALTERNATIVE.search(value)
            else ()
            if contact
            else _without_private_clauses(value)
        )
        for piece, untouched in pieces:
            for start, text, complete in _evidence_chunks(
                piece, qualification=section in _QUALIFICATION_SCOPES | _SOFT_SCOPES
            ):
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


def _evidence_chunks(value: str, *, qualification=False):
    if len(value) <= 400:
        yield 0, value, True
        return
    separators = (
        r"。；;，" if qualification and not _ALTERNATIVE.search(value) else r"。；;"
    )
    for sentence in re.finditer(rf"[^{separators}]+[{separators}]*", value):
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


def _priority(phrase: str) -> PortraitTier:
    if _NEGATED.search(phrase):
        return "tag"
    if _BONUS.search(phrase):
        return "tag"
    if _PREFERRED.search(phrase):
        return "preferred"
    if _REQUIRED.search(phrase):
        return "hard"
    return "tag"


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
        "tag",
        "salary",
        f"{_range_label(lower, upper)}{currency_label}{period_text}",
        _present_evidence(
            minimum, maximum, typed["salary_period"], typed["salary_currency"]
        ),
        min_value=lower,
        max_value=upper,
        unit=unit or None,
    )


def _stated_condition(anchors, kind, label, sources, *, tier="tag", **typed):
    if not label or is_private_condition_text(label) or _NEGATED.search(label):
        return
    for text in _safe(label):
        evidence = _present_evidence(sources)
        if len(text) <= 192 and evidence:
            anchors.append(_condition(tier, kind, text, evidence, **typed))


def _anchors_from_fields(fact, typed, industry_name):
    anchors = []
    for field, kind, label in (
        ("title", "role", fact.get("title")),
        ("industry_concept_code", "industry", industry_name),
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
            }.get(kind)
        )
        _stated_condition(anchors, kind, label, typed[field], concept_code=code)

    if salary := _salary_condition(fact, typed):
        anchors.append(salary)
    return anchors


_STATED_TYPES = {
    "education_mode": re.compile(r"全日制|非全日制|统招|自考|函授"),
    "school_tier": re.compile(r"985|211|双一流"),
    "current_location": re.compile(r"现居|现住|居住地|常驻"),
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
    "experience": re.compile(
        r"经验|经历|任职|工作背景|曾任|曾(?:经)?(?:担任|负责)|(?:做|干|从事|负责|参与|主导|担任)过"
    ),
    "other": re.compile(
        r"(?:沟通|协作|表达|抗压|学习|协调|组织|应变|服务)(?:与|和|及)?(?:沟通|协作)?能力"
    ),
}


def _stated_kind(text):
    if stated_work_pattern(text):
        return "work_schedule"
    return next(
        (kind for kind, pattern in _STATED_TYPES.items() if pattern.search(text)), None
    )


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
    if (
        "\t" in text
        or _RAW_SCOPE.match(text)
        or _QUALIFICATION_FIELD.match(text)
        or _BUSINESS_EXPERIENCE_FIELD.match(text)
    ):
        text = _SOURCE_LABEL.sub("", text, count=1).strip()
    return text


_CONTINUED_CLAUSE = re.compile(
    r"\s*(?:或(?:者)?|否则|则|以便|其中|二选一|均可|\bor\b)", re.IGNORECASE
)


def _requirement_clauses(text):
    """Separate independent clauses and keep alternatives or exceptions together."""
    start = 0
    depth = 0
    for boundary in _CLAUSE_OR_BRACKET.finditer(text):
        if boundary[0] in {"（", "("}:
            depth += 1
            continue
        if boundary[0] in {"）", ")"}:
            depth = max(depth - 1, 0)
            continue
        if depth:
            continue
        if (
            re.match(r"\s*(?:例如|比如|包括但不限于|如[：:])", text[boundary.end() :])
            or (
                boundary[0] in {"，", ","}
                and work_acceptance_options(
                    _statement_text(text[start : boundary.start()])
                )
                is not None
                and re.match(
                    r"\s*(?:每[月周年次]|至少|不少于|不超过|频率|地点|时段|时间|周期|连续|\d{1,2}[:：])",
                    text[boundary.end() :],
                )
            )
            or re.search(
                r"(?:后端|前端)(?:基础扎实|能力)$",
                text[start : boundary.start()].strip(),
            )
            and "等" in text[boundary.end() :]
            or _CONTINUED_CLAUSE.match(text, boundary.end())
        ) or (
            boundary[0] in {"，", ","}
            and _CONDITIONAL.search(
                _PARENTHETICAL.sub("", text[start : boundary.start()])
            )
        ):
            continue
        yield text[start : boundary.start()]
        start = boundary.end()
    yield text[start:]


def _location_targets(text, source):
    for kind, parse in _LOCATION_PARSERS.items():
        if places := parse(text, source):
            return kind, places
    return None


def _statements(source, *, whole=False):
    text = _statement_text(source.text)
    # Keep international place names such as "Paris, France" intact.
    if "," in text and _location_targets(text, source.text):
        whole = True
    statements = (text,) if whole else _requirement_clauses(text)
    for clause in statements:
        # Keep the second field's heading in a line like “期望城市：上海，所在地：苏州”.
        clause = clause.strip()
        text = (
            clause
            if _QUALIFICATION_FIELD.match(clause) and _location_targets(clause, clause)
            else _statement_text(clause)
        )
        if (
            text
            and len(text) <= 192
            and (
                not _NEGATED.search(text)
                or education_allowance({"kind": "education_mode", "label": text})
            )
        ):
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


def _fact_threshold(text):
    for kind in ("education", "work_years"):
        if (threshold := original_threshold(kind, text)) and (
            threshold["min_value"] is not None or threshold["max_value"] is not None
        ):
            return kind, threshold
    return None


def _source_threshold(source, text):
    if threshold := _fact_threshold(text):
        return threshold
    # The field name can be the only indication that "1年以上" means total tenure.
    for clause in _requirement_clauses(source.text):
        if _statement_text(clause) == text and (threshold := _fact_threshold(clause)):
            return threshold
    return None


_RELAXED_TAIL = re.compile(
    r"\s*[,，]\s*(?:(?:并非|非|不是|不作|不做|不作为|不)(?:硬性|强制)(?:的)?(?:条件|门槛|要求)?"
    r"|可(?:以)?(?:柔性处理|灵活处理|适当放宽|酌情放宽|放宽))\s*(?=[，,。；;]|$)"
)


def _relaxed_quote(source, text):
    # A comma in a form value often separates the threshold from the author's
    # qualification, e.g. "5年以上，不硬性要求，核心至少2年销售经验".
    for tail in _RELAXED_TAIL.finditer(source.text):
        if source.text[: tail.start()].endswith(text):
            return source.text[tail.start() - len(text) : tail.end()].strip()
    return None


_EXPERIENCE_MINIMUM = re.compile(
    r"(?:\d{1,2}(?:\.\d+)?|半|[一二两三四五六七八九十]+)\s*(?:年|个月)"
    r"(?:及?以上|\+)?(?:的)?[^，。；]{0,24}(?:经验|经历|任职)"
)
_EXAMPLE_START = re.compile(r"^(?:例如|举例|比如|如[：:])")
_ILLUSTRATION = re.compile(
    r"[（(，,]?\s*(?:例如|举例|比如|包括但不限于|[（(]如(?!有|需|果))"
)
_DUTY_OBLIGATION = re.compile(
    r"^(?:(?:入职|上岗|到岗)后|(?:必须|要求|一定要|需要|须)(?:按时|按期|按要求|确保|"
    r"在规定时间|完成(?!过)|负责(?!过)|遵守|执行(?!过)|提交|定期|每日|每周|每月))"
)
_CANDIDATE_GATE = re.compile(
    r"^(?:应聘者|候选人|求职者|申请人|应聘人员)\s*(?:须|需|应具备|必须|仅限)"
)
_PRACTICE_TERM = re.compile(r"熟悉|熟练|精通|掌握|经验|经历|曾在|任职")
_PRACTICE_SKILLS = {"skill", "tool", "method"}
_PROFICIENCY = {"了解": 1, "掌握": 2, "熟练": 3, "精通": 4}
_SPECIALIZED_YEARS = re.compile(
    r"(?:至少|不少于|不低于)?\s*(\d{1,2}(?:\.\d{1,2})?)\s*年(?:及以上|以上|\+)?"
)
_REQUIRED_LOCATION = re.compile(
    r"(?:现居|现住|(?:目前|当前)?居住地(?:在)?|(?:目前|当前)居住在?|常驻)"
    r"[：:\s]*(?P<name>.+)"
)
_SCHOOL_SUFFIX = re.compile(r"(?:毕业者|者|均可)?(?:优先(?:考虑)?|加分)$")


def _qualification_clause(source, text):
    if _EXAMPLE_START.match(text) or _DUTY_OBLIGATION.match(text):
        return False
    # Some imported job-duty summaries contain the original "要求: 2年前端经验"
    # line. A stated length of past practice is still a candidate qualification.
    if re.match(r"^要求\s*[:：]", text) and _EXPERIENCE_MINIMUM.search(text):
        return True
    return source.section in _QUALIFICATION_SCOPES or (
        source.section not in _SOFT_SCOPES
        and (
            _CANDIDATE_GATE.search(text)
            or source.section is None
            and source.line_no is not None
            and _REQUIRED.match(text)
        )
    )


def _soft_label(text):
    return _SOFT_SUFFIX.sub("", text.rstrip("。")).strip()


def _preferred_major_labels(original):
    if original is None:
        return set()
    return {
        _norm(label)
        for raw in original.text.splitlines()
        if (match := _FACT_FIELD.match(raw.strip())) and match.lastgroup == "major"
        for token in _LABEL_LIST.split(raw.strip()[match.end() :])
        if (label := _soft_label(token))
    }


def _relaxed_experience_label(text):
    subject = re.split(r"可(?:以|酌情)?(?:适当|适度)?放宽面试", text, maxsplit=1)[0]
    subject = _RELAXATION_EXAMPLES.sub("", subject)
    subject = re.sub(r"^(?:有|具有|具备|拥有)\s*", "", subject).strip("，,。 ")
    return f"{subject}（可放宽面试要求）" if subject else text


def _source_priority(source, text, kind, *, qualification):
    if source.section == "bonus" or _BONUS.search(text):
        return "preferred" if career_qualification(kind, text) else "tag"
    if (
        source.section == "preferred"
        or _PREFERRED.search(text)
        or interview_relaxation(text)
    ):
        return "preferred"
    if not qualification or _NEGATED.search(text):
        return "tag"
    if (
        source.section == "required"
        or _REQUIRED.search(text)
        or _CANDIDATE_GATE.search(text)
        or _QUALIFICATION_FIELD.match(_RAW_ITEM.sub("", source.text))
        or candidate_stage_declaration(text)
        or _EXPERIENCE_MINIMUM.search(text)
        or _source_threshold(source, text)
    ):
        return "hard"
    # The generic 任职要求 heading also contains preferences. An occupational
    # fact can rank a candidate without making that fact an eligibility gate.
    return "preferred"


def _superseded_gate(source, text, kind):
    if not source.supplemental or not _qualification_clause(source, text):
        return False
    tier = _source_priority(source, text, kind, qualification=True)
    return tier == "hard" or (
        tier == "tag" and (_REQUIRED.search(text) or _fact_threshold(text))
    )


def _risk_review_source(source, text):
    if not source.complete or source.section in {"duties", "industry", "intent"}:
        return None
    return risk_review_key(text)


def _work_acceptance(source, text):
    if (
        not source.complete
        or source.supplemental
        or source.section not in _QUALIFICATION_SCOPES | _SOFT_SCOPES
        or _NEGATED.search(text)
        or _CONDITIONAL.search(text)
        or work_acceptance_options(text) is None
    ):
        return None
    tier = _source_priority(source, text, "work_schedule", qualification=True)
    if (
        tier == "preferred"
        and source.section in _QUALIFICATION_SCOPES
        and not _PREFERRED.search(text)
        and re.match(r"^(?:(?:候选人|应聘者|本人)\s*)?(?:需(?:要)?|须|应当)", text)
    ):
        tier = "hard"
    return _condition(
        tier, "work_schedule", text, [source.evidence(text)], use_rank=tier == "tag"
    )


def _residence_and_travel(source):
    """Preserve a shared must-have in “必须是本地人且能出差” and its reverse."""
    if (
        not source.complete
        or source.supplemental
        or source.section not in _QUALIFICATION_SCOPES | _SOFT_SCOPES
    ):
        return None
    text = _statement_text(source.text)
    if not re.search(r"出差|\btravel\b", text, re.IGNORECASE) or _NEGATED.search(text):
        return None
    clauses = re.split(
        r"[,，]?\s*(?:并且|并|且|、|\band\b)\s*", text, maxsplit=1, flags=re.IGNORECASE
    )
    if len(clauses) != 2:
        return None
    left, right = clauses
    if not (
        stated_residences(left, left)
        and work_acceptance_options(right)
        or stated_residences(right, right)
        and work_acceptance_options(left)
    ):
        return None
    return clauses


def _statement_conditions(source, *, kind=None, whole=False):
    if not kind and (parts := _residence_and_travel(source)):
        scope = source.section
        for part in parts:
            for row in _statement_conditions(replace(source, text=part, section=scope)):
                if row["tier"] == "hard":
                    scope = "required"
                yield row | {"evidence": [source.evidence()]}
        return
    field = _FACT_FIELD.match(source.text)
    field_kind = field.lastgroup if field else source.kind_hint
    soft_years = (
        soft_work_threshold(source.text)
        if source.complete and not source.supplemental and kind in {None, "work_years"}
        else None
    )
    if soft_years and _qualification_clause(source, _statement_text(source.text)):
        tier = (
            "preferred"
            if _PREFERRED.search(source.text) or "为佳" in source.text
            else "hard"
        )
        row = _condition(
            tier, "work_years", source.text, [source.evidence()], **soft_years
        )
        yield row | {"label": term_label(row)}
        return
    if _BUSINESS_EXPERIENCE_FIELD.match(source.text):
        text = _statement_text(source.text)
        if (
            not text
            or unrestricted_requirement(text)
            or text in {"有", "是", "无", "没有", "否"}
        ):
            # The affirmative answer is bound to actual role/industry facts once
            # all the current job fields are available.
            return
        if (
            not (typed_qualification(text, source.text) or _PRACTICE_TERM.search(text))
            and _priority(text) == "tag"
            and not (_ALTERNATIVE.search(text) or interview_relaxation(text))
        ):
            for token in _LABEL_LIST.split(text):
                label = token.strip()
                if not source.supplemental and _stated_business_area(label):
                    yield _condition(
                        "hard" if source.section == "required" else "preferred",
                        "business_domain",
                        label,
                        [source.evidence()],
                    )
            return
    for text in _statements(source, whole=whole):
        if placeholder_requirement(text):
            continue
        if acceptance := _work_acceptance(source, text):
            yield acceptance
            continue
        if (
            source.complete
            and not source.supplemental
            and not kind
            and source.section in _QUALIFICATION_SCOPES | _SOFT_SCOPES
            and (target := _location_targets(text, source.text))
        ):
            location_kind, locations = target
            tier = _source_priority(source, text, location_kind, qualification=True)
            if (
                tier == "preferred"
                and source.section in _QUALIFICATION_SCOPES
                and not _PREFERRED.search(text)
                and (
                    location_kind == "expected_city"
                    or re.search(
                        r"仅限|只限|只招|限招|只接受|仅接受|须|需|\bonly\b",
                        text,
                        re.IGNORECASE,
                    )
                )
            ):
                tier = "hard"
            if len(locations) == 1:
                yield _condition(
                    tier, location_kind, locations[0], [source.evidence(text)]
                )
            else:
                yield _condition(
                    tier,
                    location_kind,
                    text,
                    [source.evidence(text)],
                    rule={
                        "operator": "any",
                        "same_experience": False,
                        "terms": [
                            {"kind": location_kind, "label": loc} for loc in locations
                        ],
                    },
                )
            continue
        if (
            (example := _ILLUSTRATION.search(text))
            and not interview_relaxation(text)
            and not open_skill_groups(text)
        ):
            text = text[: example.start()].rstrip("（(，, ")
            if not text:
                continue
        if source.complete and education_allowance(
            {"kind": "education_mode", "label": text}
        ):
            yield _condition("tag", "education_mode", text, [source.evidence(text)])
            continue
        if _risk_review_source(source, text):
            yield _condition("tag", "risk", text, [source.evidence(text)])
            continue
        qualification = _qualification_clause(source, text)
        complete = source.complete and not _CONDITIONAL.search(text)
        text_kind = kind or field_kind or _stated_kind(text)
        if _superseded_gate(source, text, text_kind):
            continue
        tier = _source_priority(
            source, text, text_kind, qualification=qualification and complete
        )
        relaxed = _relaxed_quote(source, text) if qualification and complete else None
        if relaxed and tier == "hard":
            tier = "preferred"
        proof = source.evidence(relaxed or text)
        if (
            tier == "preferred"
            and complete
            and (qualification or source.section in _SOFT_SCOPES)
            and not _ALTERNATIVE.search(text)
        ):
            soft_subject = re.sub(
                r"^(?:希望|期望|建议|最好|优先考虑)\s*|(?:者)?(?:优先(?:考虑)?|更佳|为佳|更好)$",
                "",
                text,
            )
            if threshold := _source_threshold(source, soft_subject):
                fact_kind, values = threshold
                yield _condition(tier, fact_kind, text, [proof], **values)
                continue
        if (
            complete
            and not source.supplemental
            and not kind
            and source.section in _QUALIFICATION_SCOPES | _SOFT_SCOPES
        ):
            groups = open_skill_groups(text)
            if groups:
                for label, members in groups:
                    yield _condition(
                        tier,
                        members[0]["kind"],
                        label,
                        [proof],
                        rule={
                            "operator": "any",
                            "same_experience": False,
                            "terms": members,
                        },
                        open_examples=True,
                    )
                continue
        if occupational_misreading(text_kind, text, text):
            continue
        if (
            complete
            and not source.supplemental
            and not kind
            and (qualification or source.section in _SOFT_SCOPES)
            and (typed := typed_qualification(text, source.text))
        ):
            terms, operator = typed
            if operator == "any" and len(terms) > 8:
                # A closed choice cannot silently drop alternatives from its predicate.
                yield _condition(tier, terms[0]["kind"], text, [proof])
                continue
            compound_durations = (
                len(terms) > 1
                and operator == "all"
                and all(
                    term.get("min_value") and term.get("unit") in {"year", "month"}
                    for term in terms
                )
            )
            if len(terms) > 1 and (operator == "any" or compound_durations):
                yield _condition(
                    tier,
                    terms[0]["kind"],
                    text,
                    [proof],
                    rule={
                        "operator": operator,
                        "same_experience": False,
                        "terms": terms,
                    },
                )
            else:
                for term in terms:
                    yield _condition(
                        tier,
                        term["kind"],
                        term["label"],
                        [proof],
                        **{k: v for k, v in term.items() if k not in {"kind", "label"}},
                    )
            continue
        if text_kind == "other" and tier != "preferred":
            continue
        if (
            qualification
            and complete
            and not _ALTERNATIVE.search(text)
            and tier in {"hard", "tag"}
            and not _BONUS.search(text)
            and (parsed := _source_threshold(source, text))
        ):
            fact_kind, values = parsed
            row = _condition("hard", fact_kind, text, [proof], **values)
            yield row | {"label": term_label(row)}
            continue
        if text_kind is None or not complete and text_kind in FACT_KINDS:
            continue
        if text_kind in _INTENT:
            tier = "tag"
        if tier == "hard":
            whole_choice = _complete_choice(text, text)
            if (
                not qualification
                or not complete
                or source.supplemental
                or (
                    _ALTERNATIVE.search(text)
                    and not whole_choice
                    and not (text_kind == "school_tier" and school_tiers(text))
                )
                or text_kind in _INTENT | {"education", "work_years"}
                or text_kind == "candidate_stage"
                and not candidate_stage_declaration(text)
            ):
                tier = "tag"
        label = _soft_label(text).removeprefix("对") if _BONUS.search(text) else text
        if text_kind == "candidate_stage" and tier == "hard":
            label = candidate_stage_declaration(text)
        elif tier == "preferred" and interview_relaxation(text):
            text_kind = "experience"
            label = _relaxed_experience_label(text)
        elif tier == "preferred" and text_kind == "major":
            majors = (
                _LABEL_LIST.split(text) if not _ALTERNATIVE.search(text) else [text]
            )
            for item in majors:
                if label := _soft_label(item):
                    yield _condition(tier, text_kind, label, [proof])
            continue
        elif text_kind in {"experience", "project"} and tier == "hard":
            label = re.sub(r"^要求\s*(?:具有|拥有|具备|有)\s*", "", text)
        if text_kind == "current_location" and (
            match := _REQUIRED_LOCATION.search(text)
        ):
            label = _SCHOOL_SUFFIX.sub("", match["name"]).rstrip("。")
        elif text_kind == "work_schedule":
            for opening, closing in (("（", "）"), ("(", ")")):
                if label.count(opening) - label.count(closing) == 1:
                    label += closing
        yield _condition(tier, text_kind, label, [proof])


def _duty_conditions(source):
    for text in _statements(source, whole=True):
        scoped = _SCOPE_OF_RESPONSIBILITY.search(text)
        if (
            scoped
            or _DUTY_ACTION.search(text)
            or any(pattern.search(text) for pattern in DUTY_PATTERNS.values())
            or (source.complete and _RAW_ITEM.match(source.text))
        ):
            yield _condition(
                "tag",
                "responsibility_scope",
                text,
                [source.evidence(text)],
            )


def _explicitly_ruled_out(parts):
    return {
        _norm(_NEGATED.sub("", _statement_text(clause))).strip("：:。")
        for part in parts
        if part.line_no is None and part.field == "qualification_text"
        for clause in _CLAUSE.split(part.text)
        if _NEGATED.search(clause)
    } - {""}


def _soft_conflicts(label, ruled_out):
    return any(len(term) > 1 and term in _norm(label) for term in ruled_out)


def _raw_baseline(segments, anchors, ruled_out):
    anchored_kinds = {row["kind"] for row in anchors}
    authoritative = anchored_kinds & (
        _INTENT | {"education", "work_years", "candidate_stage", "education_mode"}
    )
    for part in segments:
        if part.section == "duties" and "responsibility_scope" not in anchored_kinds:
            yield from _duty_conditions(part)
        elif part.section in _QUALIFICATION_SCOPES | _SOFT_SCOPES | {"intent"} or (
            _REQUIRED.search(part.text)
            or _CANDIDATE_GATE.search(_statement_text(part.text))
            or _PREFERRED.search(part.text)
            or _BONUS.search(part.text)
            or interview_relaxation(part.text)
            or _risk_review_source(part, part.text)
        ):
            for row in _statement_conditions(part):
                if (
                    row["kind"] in authoritative
                    and row["tier"] != "preferred"
                    and not (row["kind"] == "work_schedule" and row["tier"] == "hard")
                ):
                    continue
                if part.supplemental and _soft_conflicts(row["label"], ruled_out):
                    continue
                yield row


_RELATIVE_CAREER = re.compile(
    r"^(?:(?:要求|希望|必须|最好|须|需|有|具备|具有|曾有|拥有)\s*)*"
    r"(?:相同|相关|同类|同)(?P<axis>岗位|行业)(?:的|工作|从业|任职)?"
    r"(?:经验|经历)(?:者)?(?:优先(?:考虑)?|为佳|加分)?$"
)


def _bind_career_fields(
    anchors, parts, fact, field_source_ids, original, industry_name
):
    basic_id = field_source_ids.get("job_basic")
    if not basic_id:
        return anchors
    declarations = []
    for part in parts:
        if (
            not part.complete
            or part.supplemental
            or part.section not in _QUALIFICATION_SCOPES | _SOFT_SCOPES
        ):
            continue
        field = _BUSINESS_EXPERIENCE_FIELD.match(part.text)
        for clause in _statements(part):
            if field and clause in {"有", "是", "必须有", "须有", "一定要有"}:
                axes = {"industry", "role"} if "岗位" in field[0] else {"industry"}
            elif relative := _RELATIVE_CAREER.fullmatch(clause):
                axes = {"role"} if relative["axis"] == "岗位" else {"industry"}
            else:
                continue
            tier = _source_priority(part, clause, "experience", qualification=True)
            declarations.append(
                (clause, part.evidence(), axes, "preferred" if tier == "tag" else tier)
            )
    if not declarations:
        return anchors
    archive = {
        k: fact.get(k)
        for k in (
            "title",
            "title_concept_code",
            "industry_name",
            "industry_concept_code",
        )
    }
    if original:
        archive.update(
            snapshot_id=original.snapshot_id, **{original.field: original.text}
        )
    target = build_occupational_target(
        archive | {"basic_id": basic_id}, [], industry_name
    )
    bound, consumed = [], set()
    for clause, proof, axes, tier in declarations:
        terms, evidence = [], [proof]
        for axis, kind in (("positions", "role"), ("industries", "industry")):
            if kind not in axes:
                continue
            for item in target[axis]:
                terms.append(
                    {
                        "kind": kind,
                        "label": item["label"],
                        "concept_code": item["concept_code"],
                    }
                )
                if item["evidence"] not in evidence:
                    evidence.append(item["evidence"])
        if not terms or len(terms) > 8:
            continue
        consumed.add(clause)
        if len(terms) == 1:
            term = terms[0]
            label = term["label"] + (
                "任职经验" if term["kind"] == "role" else "行业经验"
            )
            bound.append(
                _condition(
                    tier,
                    term["kind"],
                    label,
                    evidence,
                    concept_code=term["concept_code"],
                    relative_clause=clause,
                )
            )
        else:
            labels = [
                t["label"] + ("任职" if t["kind"] == "role" else "行业") for t in terms
            ]
            bound.append(
                _condition(
                    tier,
                    "experience",
                    " 或 ".join(labels) + "经历",
                    evidence,
                    relative_clause=clause,
                    rule={"operator": "any", "same_experience": False, "terms": terms},
                )
            )
    return [r for r in anchors if r["label"] not in consumed] + bound


def prepare_portrait_inputs(
    fact,
    details,
    *,
    field_source_ids: Mapping[str, int],
    original: PortraitOriginal | None = None,
    industry_name: str | None = None,
    qualification_edited: bool | None = None,
    regions: JobRegions | None = None,
) -> PortraitInputs:
    parts = []
    characters = 0

    def append(table, source_id, field, value, *, section=None, kind_hint=None):
        nonlocal characters
        added = []
        for source, untouched in _safe_pieces(value):
            for _, text, complete in _evidence_chunks(
                source, qualification=section in _QUALIFICATION_SCOPES | _SOFT_SCOPES
            ):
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
                    kind_hint=kind_hint,
                )
                parts.append(part)
                added.append(part)
                characters += len(text)
        return added

    def append_fact(field):
        table = JOB_ARCHIVE_FIELD_TABLES[field].name
        identity = field_source_ids.get(table)
        section = "duties" if field in {"responsibilities", "summary_text"} else None
        return (
            []
            if identity is None
            else append(table, identity, field, fact.get(field), section=section)
        )

    original_parts = _original_segments(original, 0) if original else []
    original_scopes = defaultdict(set)
    if not qualification_edited:
        for part in original_parts:
            if part.section in _QUALIFICATION_SCOPES | _SOFT_SCOPES:
                original_scopes[_norm(_statement_text(part.text))].add(part.section)
    qualification = fact.get("qualification_text")
    qualification_source = field_source_ids.get("job_qualification")
    qualification_anchors = []
    if qualification and qualification_source is not None:
        known_majors = _preferred_major_labels(original)
        section = "qualification"
        for line in qualification.splitlines():
            heading = _RAW_ITEM.sub("", line.strip(), count=1)
            # Older archives flatten multi-line bonus/priority blocks. Restore an
            # unambiguous scope from the corresponding, unchanged snapshot line.
            scopes = original_scopes.get(_norm(_statement_text(heading)), set())
            scope = next(iter(scopes)) if len(scopes) == 1 else section
            if (
                match := _RAW_SCOPE.match(heading)
            ) and match.lastgroup in _QUALIFICATION_SCOPES | _SOFT_SCOPES | {"duties"}:
                if not (
                    _QUALIFICATION_FIELD.match(heading)
                    and section in {"required", *_SOFT_SCOPES}
                    and match.lastgroup == "qualification"
                ):
                    scope = match.lastgroup
                if not heading[match.end() :].strip(" \t：:"):
                    section = scope
                    continue
            for source in append(
                "job_qualification",
                qualification_source,
                "qualification_text",
                line,
                section=scope,
                kind_hint=(
                    "major"
                    if scope in _SOFT_SCOPES
                    and _norm(_soft_label(_statement_text(line))) in known_majors
                    else None
                ),
            ):
                qualification_anchors.extend(_statement_conditions(source))

    def declared_rows(text, table, identity, field, section, line_no=None):
        for kind, label, tier, quote in local_declarations(text, section=section):
            proof = {
                "source_table": table,
                "source_id": str(identity),
                "field": field,
                "quote": quote,
            }
            if line_no is not None:
                proof["line_no"] = line_no
            yield _condition(tier, kind, label, [proof])

    # These declarations are read locally and remain outside model input and
    # the skills dictionary.
    if qualification and qualification_source is not None:
        for line in qualification.splitlines():
            qualification_anchors.extend(
                declared_rows(
                    line,
                    "job_qualification",
                    qualification_source,
                    "qualification_text",
                    "qualification",
                )
            )
    if original is not None and not qualification_edited:
        for number, line in enumerate(original.text.splitlines(), 1):
            heading = _RAW_ITEM.sub("", line.strip(), count=1)
            if not re.match(
                r"(?:年龄|性别|任职要求|任职资格|硬性要求|优先条件|加分项|必要条件)[^，。；]{0,5}[：:\t]",
                heading,
            ):
                continue
            scope = _RAW_SCOPE.match(heading)
            qualification_anchors.extend(
                declared_rows(
                    heading,
                    "job_parse_snapshot",
                    original.snapshot_id,
                    original.field,
                    scope.lastgroup if scope else "qualification",
                    number,
                )
            )
    typed = {field: append_fact(field) for field in _FIELDS}
    anchors = [
        *_anchors_from_fields(fact, typed, industry_name),
        *qualification_anchors,
    ]

    for row in details.get("job_work_address") or ():
        field = "work_city"
        if not row.get(field) and regions and row.get("location_text"):
            # Recover older addresses without changing the confirmed archive.
            row = dict(row)
            regions.resolve(row)
            field = "location_text"
        if row.get("work_city"):
            sources = append("job_work_address", row["id"], field, row[field])
            _stated_condition(
                anchors,
                "work_city",
                row["work_city"],
                sources,
                concept_code=work_area_city_code(row),
            )

    # Frozen inputs created before the archive split still use the historical key.
    timesheets = details.get("job_work_time")
    if timesheets is None:
        timesheets = details.get("job_work_schedule")
    for row in timesheets or ():
        stored = {
            field: append("job_work_time", row["id"], field, row.get(field))
            for field in _WORK_TIME_FIELDS
        }
        for field in ("schedule_text", "break_text", "rest_text"):
            for source in stored[field]:
                anchors.extend(
                    _statement_conditions(source, kind="work_schedule", whole=True)
                )
        times = _present_evidence(stored["start_time"], stored["end_time"])
        if not stored["schedule_text"] and len(times) == 2:
            label = f"{times[0]['quote']}–{times[1]['quote']}"
            anchors.append(_condition("tag", "work_schedule", label, times))

    for source in typed["responsibilities"]:
        anchors.extend(_duty_conditions(source))
        if _CANDIDATE_GATE.search(_statement_text(source.text)):
            anchors.extend(_statement_conditions(source))
    for source in (*typed["summary_text"], *typed["job_notes"], *typed["work_context"]):
        anchors.extend(_statement_conditions(source))

    original_digest = None
    if original is not None:
        original_parts = [
            replace(part, ref=f"f{len(parts) + i}")
            for i, part in enumerate(original_parts, 1)
        ]
        for row in anchors:
            if row["tier"] == "hard" and row["kind"] in {"education", "work_years"}:
                proofs = [
                    part.evidence()
                    for part in original_parts
                    if original_threshold(row["kind"], part.text)
                ]
                row["evidence"].extend(proofs[:2])
        if qualification_edited or (
            qualification_edited is None
            and qualification
            and qualification_source is not None
        ):
            original_parts = [
                replace(part, supplemental=True) for part in original_parts
            ]
        anchors.extend(
            _raw_baseline(original_parts, anchors, _explicitly_ruled_out(parts))
        )
        parts.extend(original_parts)
        content_digest = sha256(original.text.encode("utf-8")).hexdigest()
        original_digest = f"{original.snapshot_id}:{original.field}:{content_digest}"
    anchors = _bind_career_fields(
        anchors, parts, fact, field_source_ids, original, industry_name
    )
    excluded, selected = role_rows(
        fact.get("title"), original if not qualification_edited else None
    )
    selected += project_admissions(original if not qualification_edited else None)
    if selected:
        parts = [
            part
            for part in parts
            if part.source_table != "job_parse_snapshot" or part.line_no not in excluded
        ]
        anchors = scope_requirements(anchors, excluded, selected)
        selected_line = selected[0]["evidence"][0]["line_no"]
        if not any(
            part.source_table == "job_parse_snapshot" and part.line_no == selected_line
            for part in parts
        ):
            parts.append(
                Segment(
                    f"f{max((int(p.ref[1:]) for p in parts), default=0) + 1}",
                    "job_parse_snapshot",
                    str(original.snapshot_id),
                    original.field,
                    original.text.splitlines()[selected_line - 1].strip(),
                    complete=True,
                    section="required",
                    line_no=selected_line,
                )
            )
    return PortraitInputs(
        tuple(parts), tuple(anchors), original_digest, tuple(excluded.items()), selected
    )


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
    if _CONDITIONAL.search(quote) or len(tuple(_requirement_clauses(quote))) != 1:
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
        is_private_condition_text(term["label"])
        or _NEGATED.search(term["label"])
        or term["kind"] in _INTENT | {"work_years", "education", "risk"}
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


def _ground(proposal: _Proposal, by_ref: dict[str, Segment], ruled_out) -> dict | None:
    label = proposal.label.strip()
    if proposal.kind in {"role", "skill", "tool", "method", "industry"}:
        label = term_text(label)
    if placeholder_requirement(label):
        return None
    if (
        not label
        or is_private_condition_text(label)
        or proposal.kind in DECLARATION_KINDS
    ):
        return None
    evidence = []
    clauses = []
    qualified_text = []
    kind_hints = set()
    relaxed_labels = set()
    explicit_bonus = False
    stage_proofs = {}
    risk_proofs = {}
    supplemental_only = True
    for proof in proposal.evidence:
        part = by_ref.get(proof.ref)
        quote = proof.quote.strip()
        if (
            part is None
            or not quote
            or quote not in part.text
            or is_private_condition_text(quote)
        ):
            return None
        if (
            proposal.kind == "business_domain"
            and _BUSINESS_EXPERIENCE_FIELD.match(part.text)
            and not _PRACTICE_TERM.search(part.text.partition("经验")[2])
            and not _stated_business_area(label)
        ):
            continue
        scopes = [
            clause
            for clause in _requirement_clauses(part.text)
            if (quote in clause or clause in quote) and _aligned(label, clause)
        ]
        for clause in scopes:
            if (
                proposal.kind == "work_schedule"
                or re.search(r"夜班|轮班|倒班|出差|驻场", label)
            ) and (acceptance := _work_acceptance(part, _statement_text(clause))):
                # Keep the whole source predicate if a model proposes only its
                # most familiar term (for example 夜班 from 夜班或轮班).
                return acceptance
        if scopes and all(_NEGATED.search(clause) for clause in scopes):
            return None
        if any(
            _superseded_gate(part, _statement_text(clause), proposal.kind)
            for clause in scopes or [quote]
        ):
            continue
        # A proposed single city must not narrow a multi-city predicate or change its source.
        if proposal.kind in _LOCATION_PARSERS and not any(
            _LOCATION_PARSERS[proposal.kind](_statement_text(clause), part.text)
            == [label]
            for clause in scopes
        ):
            continue
        if occupational_misreading(proposal.kind, label, quote):
            continue
        evidence.append(part.evidence(quote))
        if proposal.kind == "risk" and (risk := _risk_review_source(part, quote)):
            risk_proofs.setdefault(risk, evidence[-1])
        supplemental_only = supplemental_only and part.supplemental
        field = _FACT_FIELD.match(part.text)
        for clause in scopes:
            if (
                _norm(label) not in _norm(clause)
                and _requirement_key(label) not in _norm(clause)
                or _NEGATED.search(clause)
            ):
                continue
            statement = _statement_text(clause)
            if (example := _ILLUSTRATION.search(statement)) and _norm(
                label
            ) not in _norm(statement[: example.start()]):
                continue
            explicit_bonus |= part.section == "bonus" or bool(_BONUS.search(statement))
            qualification = _qualification_clause(part, statement)
            if kind_hint := field.lastgroup if field else part.kind_hint:
                kind_hints.add(kind_hint)
            if (
                part.complete
                and qualification
                and not part.supplemental
                and (declaration := candidate_stage_declaration(statement))
            ):
                stage_proofs.setdefault(declaration, part.evidence(statement))
            if interview_relaxation(statement):
                relaxed_labels.add(_relaxed_experience_label(statement))
            if part.complete:
                qualified_text.append(unicodedata.normalize("NFKC", clause))
            priority = _source_priority(
                part,
                statement,
                proposal.kind,
                qualification=qualification and part.complete,
            )
            if priority != "hard" or (
                part.complete
                and qualification
                and not part.supplemental
                and (
                    not _ALTERNATIVE.search(statement)
                    or proposal.rule is not None
                    and _complete_choice(statement, label)
                    and _norm(label) in _norm(quote)
                )
            ):
                clauses.append(priority)
    if not any(_aligned(label, item["quote"]) for item in evidence):
        return None
    if len(stage_proofs) == 1:
        declaration, proof = stage_proofs.popitem()
        return _condition("hard", "candidate_stage", declaration, [proof])
    if _ALTERNATIVE.search(label) and not any(
        _norm(label) in _norm(item["quote"]) for item in evidence
    ):
        return None
    kind = (
        next(iter(kind_hints))
        if len(kind_hints) == 1 and not proposal.rule
        else proposal.kind
    )
    if kind == "risk":
        risk = risk_review_key(label)
        if proposal.rule or not risk:
            return None
        proof = risk_proofs.get(risk)
        return _condition("tag", kind, label, [proof]) if proof else None

    # Source strength takes priority over the model's suggested tier. A duty
    # remains a tag even when its wording makes the action mandatory after hire.
    if "preferred" in clauses:
        tier = "preferred"
    elif "hard" in clauses:
        tier = "hard"
    else:
        tier = "tag"
    if kind in _INTENT | {"candidate_stage", "education", "work_years"} and (
        tier == "hard" or kind in _INTENT
    ):
        tier = "tag"
    if (
        tier == "tag"
        and not clauses
        and _PREFERRED.search(label)
        and not _BONUS.search(label)
    ):
        return None
    if supplemental_only and _soft_conflicts(label, ruled_out):
        return None
    if tier == "preferred" and len(relaxed_labels) == 1 and not proposal.rule:
        kind = "experience"
        label = relaxed_labels.pop()
    elif tier == "preferred" and kind == "major":
        label = _soft_label(label) or label
    basis = (
        "explicit" if tier in {"hard", "preferred"} or explicit_bonus else "inferred"
    )
    rule = _ground_rule(proposal.rule, evidence) if proposal.rule else None
    if proposal.rule and rule is None:
        return None
    typed = {}
    if rule:
        typed["rule"] = rule
    elif kind in _PRACTICE_SKILLS | {"language", "industry", "role"}:
        normalized_label = unicodedata.normalize("NFKC", label)
        scopes = [text for text in qualified_text if normalized_label in text]
        if kind in _PRACTICE_SKILLS:
            typed.update(skill_thresholds(label, scopes))
        elif kind == "language":
            levels = {
                level
                for text in scopes
                for qualifier, level in _PROFICIENCY.items()
                if qualifier in text
                and not (qualifier == "掌握" and "熟练掌握" in text)
            }
            if len(levels) == 1:
                typed["min_proficiency_code"] = levels.pop()
        if kind in {"industry", "role"}:
            durations = {
                Decimal(match[1])
                for text in scopes
                if not re.search(r"不超过|至多|以下|以内|截止", text)
                for match in _SPECIALIZED_YEARS.finditer(strip_leading_recency(text))
            }
            if len(durations) == 1:
                typed.update(min_value=durations.pop(), unit="year")
    return _condition(tier, kind, label, evidence, basis=basis, **typed)


def rule_conditions(inputs: PortraitInputs) -> list[dict]:
    """Publish only the deterministic, source-bound conditions from the adopted JD."""
    return _combine_conditions(inputs, [])


def validated_conditions(inputs: PortraitInputs, content: str | None) -> list[dict]:
    if not isinstance(content, str) or len(content) > 200000:
        raise InvalidPortraitOutput("岗位画像模型响应不可用")
    try:
        payload = _Response.model_validate_json(content)
    except ValidationError:
        raise InvalidPortraitOutput("岗位画像模型响应格式不符") from None

    by_ref = {part.ref: part for part in inputs.segments}
    ruled_out = _explicitly_ruled_out(inputs.segments)
    proposed = []
    for item in payload.conditions:
        try:
            parsed = _Proposal.model_validate(item)
        except ValidationError:
            continue
        _validate_proposal_facets(parsed)
        if row := _ground(parsed, by_ref, ruled_out):
            proposed.append(row)
    if payload.conditions and not proposed:
        raise InvalidPortraitOutput("模型候选条件均缺少可核对的岗位依据")

    return _combine_conditions(inputs, proposed)


def _same_duration_conjunction(rule, clauses):
    return bool(
        clauses
        and rule
        and rule["operator"] == "all"
        and not rule.get("same_experience")
        and {_norm(term["label"]) for term in rule["terms"]} == clauses
    )


def _combine_conditions(inputs, proposed, *, default_residence=True):
    duration_groups = {}
    for anchor in inputs.anchors:
        rule = anchor.get("rule") or {}
        if rule.get("operator") == "all" and (
            parts := conjoined_duration_clauses(anchor["label"])
        ):
            duration_groups[_norm(anchor["label"])] = (
                {_norm(part) for part in parts},
                {_norm(term["label"]) for term in rule["terms"]},
            )

    def repeats_duration_group(row):
        if not duration_groups or row["kind"] not in {
            "experience",
            "business_domain",
            "role",
            "industry",
        }:
            return False
        labels = {_norm(_statement_text(proof["quote"])) for proof in row["evidence"]}
        label = _norm(row["label"])
        rule = row.get("rule")
        if rule:
            for key in labels & duration_groups.keys():
                raw, normalized = duration_groups[key]
                # Legacy terms carry their duration in the label. Newly published
                # terms carry it in typed fields that model revalidation omits.
                if _same_duration_conjunction(rule, raw) or (
                    key == label and _same_duration_conjunction(rule, normalized)
                ):
                    return True
            return False
        return label in duration_groups and label in labels

    exact_anchors = [
        row
        for row in inputs.anchors
        if row.get("open_examples")
        or (
            row["tier"] in {"hard", "preferred"}
            and row["kind"] in _PRACTICE_SKILLS | {"industry", "role"}
            or row["kind"] == "experience"
            and row.get("unit") in {"year", "month"}
        )
    ]

    def repeats_grounded_condition(proposal):
        kinds = _PRACTICE_SKILLS | {"experience", "role", "industry", "business_domain"}
        for anchor in exact_anchors:
            if anchor["kind"] not in kinds or proposal["kind"] not in kinds:
                continue
            members = (anchor.get("rule") or {}).get("terms") or [anchor]
            if not any(
                _norm(term["label"]) in _norm(proposal["label"]) for term in members
            ):
                continue
            if all(
                any(
                    _norm(proof["quote"]) in _norm(ref["quote"])
                    or _norm(ref["quote"]) in _norm(proof["quote"])
                    for ref in anchor["evidence"]
                )
                for proof in proposal["evidence"]
            ):
                return True
        return False

    resolved_relative_clauses = {
        r["relative_clause"] for r in inputs.anchors if r.get("relative_clause")
    }
    proposed = [
        row
        for row in proposed
        if row["label"] not in resolved_relative_clauses
        and not repeats_grounded_condition(row)
        and not repeats_duration_group(row)
    ]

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
        if row.get("unit") in {"degree", "month", "year"}
        or (
            (row["kind"], row["tier"], _requirement_key(row["label"])) not in structured
            and not any(
                (
                    row["kind"] == item["kind"]
                    or row["kind"] == "experience"
                    and item["kind"] in SCOPED_KINDS
                )
                and row["tier"] == item["tier"]
                and row["tier"] in {"hard", "preferred"}
                and row["kind"] not in {"education", "work_years", "school_tier"}
                and len(item["label"]) < len(row["label"])
                and _norm(item["label"]) in _norm(row["label"])
                and any(
                    proof["source_table"] == source["source_table"]
                    and proof["source_id"] == source["source_id"]
                    and proof["field"] == source["field"]
                    and proof.get("line_no") == source.get("line_no")
                    and _norm(item["label"]) in _norm(source["quote"])
                    for source in row["evidence"]
                    for proof in item["evidence"]
                )
                for item in proposed
            )
        )
    ]

    # A hard duration on exactly the same occupation already establishes that
    # experience exists. Keep the stronger requirement and both citations.
    def occupation_signature(row):
        rule = row.get("rule") or {}
        terms = rule.get("terms") or [row]
        if row["tier"] != "hard" or any(
            term["kind"] not in {"industry", "role", "experience"} for term in terms
        ):
            return None
        names = tuple(sorted((term["kind"], _norm(term["label"])) for term in terms))
        return (rule.get("operator"), bool(rule.get("same_experience")), names)

    with_duration = {}
    for row in anchors:
        terms = (row.get("rule") or {}).get("terms") or [row]
        if (signature := occupation_signature(row)) and all(
            term.get("min_value") and term.get("unit") in {"year", "month"}
            for term in terms
        ):
            with_duration[signature] = row
    kept = []
    for row in anchors:
        stronger = with_duration.get(occupation_signature(row))
        terms = (row.get("rule") or {}).get("terms") or [row]
        if (
            stronger is not None
            and stronger is not row
            and all(
                not any(
                    term.get(k)
                    for k in (
                        "min_value",
                        "max_value",
                        "min_proficiency_code",
                        "recency_months",
                    )
                )
                for term in terms
            )
        ):
            stronger["evidence"] = list(
                {
                    json.dumps(proof, sort_keys=True): proof
                    for proof in [*stronger["evidence"], *row["evidence"]]
                }.values()
            )[:8]
        else:
            kept.append(row)
    anchors = kept
    anchored = {identity(row) for row in anchors}
    typed_thresholds = {row["kind"] for row in inputs.anchors if row["tier"] == "hard"}
    distinct_model = [
        row
        for row in proposed
        if row.get("rule")
        or (
            identity(row) not in anchored
            and not _inferred_condition_echo(row, anchors)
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
        if not row.get("rule") and (
            placeholder_requirement(row["label"]) or repeats_duration_group(row)
        ):
            continue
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
    # Only confirmed work areas supply the default. A specific residence clause
    # (including a weaker preference or a waiver) takes precedence.
    cities = work_cities(inputs.anchors) if default_residence else {}
    if (
        1 <= len(cities) <= 8
        and not any(row["kind"] == "current_location" for row in conditions)
        and not any(
            not part.supplemental and _RESIDENCE_WAIVER.search(part.text)
            for part in inputs.segments
        )
    ):
        residence = _condition("hard", "current_location", LOCAL, [])
        bind_work_cities(residence, cities)
        conditions.append(residence)
    if len(conditions) > _MAX_CONDITIONS:
        conditions = sorted(
            conditions,
            key=lambda row: (
                row["tier"] == "tag",
                row["basis"] != "explicit",
                _TIER_ORDER[row["tier"]],
            ),
        )[:_MAX_CONDITIONS]
    return sorted(conditions, key=lambda row: _TIER_ORDER[row["tier"]])


def revalidate_publication(inputs, previous):
    """Reground a previous publication on unchanged facts after an extractor upgrade."""
    by_ref = {part.ref: part for part in inputs.segments}
    segments = defaultdict(list)
    for part in inputs.segments:
        segments[(part.source_table, part.source_id, part.field, part.line_no)].append(
            part
        )
    ruled_out = _explicitly_ruled_out(inputs.segments)
    proposals, edits = [], []
    for row in previous:
        if row.get("adjustment") or not row.get("enabled", True):
            edits.append(row)
            continue
        evidence = []
        for proof in row.get("evidence") or ():
            location = (
                proof["source_table"],
                str(proof["source_id"]),
                proof["field"],
                proof.get("line_no"),
            )
            source = next(
                (part for part in segments[location] if proof["quote"] in part.text),
                None,
            )
            if source:
                evidence.append({"ref": source.ref, "quote": proof["quote"]})
        if not evidence:
            continue
        data = {k: row[k] for k in ("kind", "tier", "label")}
        if rule := row.get("rule"):
            data["rule"] = {
                "operator": rule["operator"],
                "same_experience": rule.get("same_experience", False),
                "terms": [
                    {"kind": term["kind"], "label": term["label"]}
                    for term in rule["terms"]
                ],
            }
        proposal = _Proposal.model_validate(data | {"evidence": evidence[:3]})
        if grounded := _ground(proposal, by_ref, ruled_out):
            proposals.append(grounded)
    # Both the edited term and its pre-edit value belong to the same human decision.
    protected = {(item["kind"], _norm(item["label"])) for item in edits}
    # A manual change or deletion supersedes the automatic same-city rule.
    residence_edited = any(
        item["kind"] == "current_location"
        or ((item.get("adjustment") or {}).get("baseline") or {}).get("kind")
        == "current_location"
        for item in edits
    )
    generated = _combine_conditions(
        inputs, proposals, default_residence=not residence_edited
    )
    for item in edits:
        baseline = (item.get("adjustment") or {}).get("baseline")
        if baseline:
            protected.add((baseline["kind"], _norm(baseline["label"])))
        origin = baseline or item
        if origin["kind"] in {
            "experience",
            "role",
            "industry",
            "business_domain",
            "project",
        }:
            for row in generated:
                # A newly structured condition from the very same qualification
                # is covered by the previous human decision on that clause.
                if row["kind"] not in {
                    "experience",
                    "role",
                    "industry",
                    "business_domain",
                    "project",
                }:
                    continue
                cited = any(
                    all(
                        left.get(key) == right.get(key)
                        for key in ("source_table", "source_id", "field", "line_no")
                    )
                    and _statement_text(left["quote"])
                    == _statement_text(right["quote"])
                    for left in item.get("evidence") or ()
                    for right in row["evidence"]
                )
                if not cited:
                    continue
                same_answer = origin["label"] in {"有", "是"} and any(
                    _BUSINESS_EXPERIENCE_FIELD.match(p["quote"])
                    and _statement_text(p["quote"]) == origin["label"]
                    for p in row["evidence"]
                )
                specializes = (
                    row.get("unit") in {"year", "month"}
                    and _norm(row["label"]) in _norm(origin["label"])
                    or row.get("rule")
                    and _norm(row["label"]) == _norm(origin["label"])
                )
                prior_rule = (item.get("adjustment") or {}).get(
                    "baseline_rule"
                ) or item.get("rule")
                same_durations = _same_duration_conjunction(
                    prior_rule,
                    {_norm(part) for part in conjoined_duration_clauses(row["label"])},
                )
                if same_answer or specializes or same_durations:
                    protected.add((row["kind"], _norm(row["label"])))
        if origin["kind"] == "work_schedule":
            # Older versions often shortened the qualified source to just 夜班.
            # Restoring its full wording must not reactivate a manual decision.
            for row in generated:
                if (
                    row["kind"] == "work_schedule"
                    and work_acceptance_options(row["label"])
                    and _norm(origin["label"]) in _norm(row["label"])
                    and any(
                        all(
                            left.get(k) == right.get(k)
                            for k in ("source_table", "source_id", "field", "line_no")
                        )
                        and (
                            _norm(left["quote"]) in _norm(right["quote"])
                            or _norm(right["quote"]) in _norm(left["quote"])
                        )
                        for left in item.get("evidence") or ()
                        for right in row["evidence"]
                    )
                ):
                    protected.add((row["kind"], _norm(row["label"])))
    return [
        row for row in generated if (row["kind"], _norm(row["label"])) not in protected
    ] + edits


def _inferred_condition_echo(row, anchors):
    if row["tier"] != "tag" or row["basis"] != "inferred":
        return False
    kind = row["kind"]
    if kind == "major":
        label = _norm(row["label"])
        subject = label.removesuffix("专业")
        return label != subject and any(
            anchor["kind"] == kind
            and anchor["tier"] == "preferred"
            and _norm(anchor["label"]) == subject
            for anchor in anchors
        )
    if kind not in {"education", "work_years"}:
        return False
    threshold = original_threshold(kind, row["label"])
    return bool(threshold) and any(
        anchor["tier"] == "hard"
        and anchor["kind"] == kind
        and all(anchor.get(key) == value for key, value in threshold.items())
        for anchor in anchors
    )
