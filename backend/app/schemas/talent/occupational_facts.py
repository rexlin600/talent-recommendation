"""Typed publication data with a source locator on every occupational fact."""

from datetime import date
from typing import Literal

from pydantic import Field, field_validator, model_validator

from app.common.constants.talent_constants import (
    EXPERIENCE_CLASSIFICATION_MAX_CANDIDATES,
    EXPERIENCE_CLASSIFICATION_MIN_CONFIDENCE,
)
from app.schemas.common.model import ApiModel, Precision, Salary
from app.schemas.resume.profile import IntentPreference, RecordId

IndustryRelationship = Literal[
    "work_industry",
    "direct_business",
    "employer_industry",
    "customer_industry",
    "project_context",
]
RoleRelationship = Literal["stated_role", "owned_role", "assisted_role"]
SkillRelationship = Literal[
    "practiced_skill", "team_environment", "self_reported_skill"
]
OccupationalRelationship = IndustryRelationship | RoleRelationship | SkillRelationship


class OccupationalSource(ApiModel):
    """职业事实对应的简历、修订、表和来源行。"""

    resume_id: RecordId = Field(description="简历 ID")
    revision: int = Field(ge=0, description="当前记录修订号，更新时需校验")
    source_type: Literal[
        "resume_basic",
        "resume_work_experience",
        "resume_project_experience",
        "resume_certificate",
        "resume_self_evaluation",
        "resume_skill",
        "resume_award",
        "resume_intent",
    ] = Field(description="业务来源类型或记录表名")
    record_id: RecordId = Field(description="来源表中的记录 ID")
    supplement_id: RecordId | None = Field(
        default=None, description="关联的人才画像补充采纳记录 ID"
    )
    snippet: str | None = Field(
        default=None, max_length=500, description="用于核对的脱敏原文片段"
    )


class ExperienceIndustry(ApiModel):
    """一段经历关联的行业及其归属关系。"""

    relationship: IndustryRelationship = Field(
        description="该项事实与本人经历之间的归属关系"
    )
    origin: Literal[
        "resume_field",
        "resume_statement",
        "company_directory",
        "archive_semantic",
        "talent_semantic",
    ] = Field(description="行业依据来源，包括简历字段、原文陈述、企业名录或语义识别")
    name: str = Field(description="相关行业名称")
    raw_name: str | None = Field(default=None, description="未经标准化的名称")
    concept_code: str | None = Field(default=None, description="引用的标准知识词条编码")
    evidence: str = Field(
        min_length=1, max_length=500, description="原文依据及其来源定位"
    )


class ExperienceSkill(ApiModel):
    """经历中有依据的技能或工具。"""

    name: str = Field(description="技能或工具名称")
    concept_code: str | None = Field(default=None, description="引用的标准知识词条编码")
    evidence: str = Field(
        min_length=1, max_length=500, description="原文依据及其来源定位"
    )


class ExperienceClassificationEvidence(ApiModel):
    """经历分类采用的原文依据。"""

    basis: Literal[
        "industry_claim",
        "position_reference",
        "title",
        "role",
        "project_title",
        "responsibility",
        "activity",
        "achievement",
        "position_industry",
        "skill_industry",
        "archive_semantic",
        "talent_semantic",
        "unclassified",
    ] = Field(description="本项判断使用的事实依据")
    snippet: str = Field(
        min_length=1, max_length=500, description="用于核对的脱敏原文片段"
    )
    relationship: OccupationalRelationship | Literal["possible_context"] | None = Field(
        default=None, description="该项事实与本人经历之间的归属关系"
    )
    source_field: str | None = Field(
        default=None, max_length=64, description="提供依据的原始字段"
    )
    location: str | None = Field(
        default=None, max_length=256, description="原文位置或证据路径"
    )
    origin: Literal["resume_field", "resume_statement", "company_directory"] | None = (
        Field(
            default=None,
            description="分类依据来自简历字段、原文陈述或企业名录",
        )
    )
    raw_name: str | None = Field(default=None, description="未经标准化的名称")
    match: Literal["exact", "context"] | None = Field(
        default=None, description="匹配结果"
    )
    via_concept_code: str | None = Field(
        default=None, max_length=64, description="建立匹配关系所经过的标准概念编码"
    )


class _ExperienceCandidate(ApiModel):
    """一项候选职业分类。"""

    concept_code: str = Field(
        min_length=1, max_length=64, description="引用的标准知识词条编码"
    )
    name: str = Field(min_length=1, description="候选职业分类名称")
    relationship: OccupationalRelationship | None = Field(
        default=None, description="该项事实与本人经历之间的归属关系"
    )
    inferred: Literal[True] | None = Field(
        default=None, description="是否根据其他事实推断"
    )
    evidence: list[ExperienceClassificationEvidence] = Field(
        min_length=1, description="原文依据及其来源定位"
    )


class ExperienceConfidenceCandidate(_ExperienceCandidate):
    """带可信度的经历分类候选。"""

    concept_code: str | None = Field(
        default=None, min_length=1, max_length=64, description="引用的标准知识词条编码"
    )
    evidence: list[ExperienceClassificationEvidence] = Field(
        description="原文依据及其来源定位"
    )
    confidence: float = Field(ge=0, le=1, description="证据置信度")

    @model_validator(mode="after")
    def _validate_evidence(self):
        if self.concept_code and not self.evidence:
            raise ValueError("标准分类需要可追溯依据")
        if self.concept_code is None and self.confidence != 0:
            raise ValueError("待确认分类的置信度必须为 0")
        return self


class ExperienceClassificationCandidate(_ExperienceCandidate):
    """带标准概念的经历分类建议。"""

    weight: float = Field(
        ge=0, le=1, description="现行兼容展示权重。语义候选使用已存相关性"
    )
    relevance: float | None = Field(default=None, ge=0, le=1, description="概念相关性")
    confidence: float | None = Field(default=None, ge=0, le=1, description="证据置信度")


class OccupationalExperience(ApiModel):
    """画像采纳的一段任职或项目事实。"""

    kind: Literal["work", "project"] = Field(
        description="业务类别，具体取值由该项约束限定"
    )
    source: OccupationalSource = Field(description="对应的原始业务证据")
    parent_work: OccupationalSource | None = Field(
        default=None, description="项目所属任职的来源引用"
    )
    historical: bool = Field(description="是否使用历史记录")
    company: str | None = Field(default=None, description="任职企业名称")
    company_id: RecordId | None = Field(default=None, description="公司 ID")
    company_code: str | None = Field(default=None, description="企业编码")
    project: str | None = Field(default=None, description="项目名称")
    position: str | None = Field(default=None, description="岗位名称")
    position_code: str | None = Field(default=None, description="标准职位编码")
    function_name: str | None = Field(
        default=None, description="该段经历所述的实际职能名称"
    )
    function_code: str | None = Field(default=None, description="标准职能编码")
    role: str | None = Field(default=None, description="本人在项目中的角色")
    employment_type: Literal[1, 2, 3, 4, 5] | None = Field(
        default=None,
        description="雇佣类型 1 全职、2 兼职、3 实习、4 外包或派遣、5 自由职业、空值表示未记录或不能确认",
    )
    start_date: str | None = Field(
        default=None, pattern=r"^\d{4}(?:-\d{2}(?:-\d{2})?)?$", description="开始日期"
    )
    end_date: str | None = Field(
        default=None, pattern=r"^\d{4}(?:-\d{2}(?:-\d{2})?)?$", description="结束日期"
    )
    start_precision: Precision | None = Field(
        default=None,
        description="开始日期精度 1 年、2 月、3 日、空值表示未记录或不能确认",
    )
    end_precision: Precision | None = Field(
        default=None,
        description="结束日期精度 1 年、2 月、3 日、空值表示未记录或不能确认",
    )
    ongoing: bool | None = Field(default=None, description="结束时间是否延续至今")
    responsibilities: str | None = Field(default=None, description="职责")
    activity: str | None = Field(
        default=None, description="本人实际参与的工作或项目事项"
    )
    achievements: str | None = Field(default=None, description="在此经历中取得的成果")
    tech_stack: str | None = Field(default=None, description="技术栈")
    department: str | None = Field(default=None, description="部门")
    employer_nature: str | None = Field(default=None, description="雇主单位性质")
    employment_side: Literal["principal", "vendor", "conflict"] | None = Field(
        default=None, description="用工关系中的主体角色"
    )
    direct_operations: list[str] = Field(
        default_factory=list, description="本人直接从事的业务活动"
    )
    employer_names: list[str] = Field(
        default_factory=list, description="经历中出现的雇主名称"
    )
    work_city: str | None = Field(default=None, description="工作城市")
    team_size: int | None = Field(default=None, ge=0, description="团队人数")
    industries: list[ExperienceIndustry] = Field(description="关联的行业及其归属")
    skills: list[ExperienceSkill] = Field(description="技能明细")
    industry_candidates: list[ExperienceConfidenceCandidate] = Field(
        default_factory=list, description="行业分类候选及其依据"
    )
    position_candidates: list[ExperienceConfidenceCandidate] = Field(
        default_factory=list, description="可能匹配的标准职位"
    )
    function_candidates: list[ExperienceClassificationCandidate] = Field(
        default_factory=list, description="可供核验的职能候选"
    )
    skill_candidates: list[ExperienceClassificationCandidate] = Field(
        default_factory=list, description="待核验的技能候选"
    )

    @field_validator("industry_candidates", "position_candidates", mode="before")
    @classmethod
    def _restore_legacy_scores(cls, candidates):
        if not isinstance(candidates, (list, tuple)):
            return candidates
        restored = [
            ExperienceClassificationCandidate.model_validate(item)
            if isinstance(item, dict) and "weight" in item
            else item
            for item in candidates
        ]
        # Older rule-only snapshots relied on display filtering at read time.
        if all(
            isinstance(item, ExperienceClassificationCandidate)
            and item.relevance is None
            for item in restored
        ):
            restored = [
                item
                for item in restored
                if item.weight >= EXPERIENCE_CLASSIFICATION_MIN_CONFIDENCE
            ][:EXPERIENCE_CLASSIFICATION_MAX_CANDIDATES]
        return [
            item.model_dump(exclude={"weight", "relevance"})
            | {
                "confidence": item.confidence
                if item.relevance is not None and item.confidence is not None
                else item.weight
            }
            if isinstance(item, ExperienceClassificationCandidate)
            else item
            for item in restored
        ]


class IndustryDuration(ApiModel):
    """行业相关经历的有效时长。"""

    name: str = Field(description="有效任职时长对应的行业名称")
    concept_code: str | None = Field(default=None, description="引用的标准知识词条编码")
    relationship: Literal["work_industry", "employer_industry"] = Field(
        description="该项事实与本人经历之间的归属关系"
    )
    employment_type: Literal[1, 2, 3, 4, 5] | None = Field(
        default=None,
        description="雇佣类型 1 全职、2 兼职、3 实习、4 外包或派遣、5 自由职业、空值表示未记录或不能确认",
    )
    min_months: int | None = Field(
        default=None, ge=0, description="按可核对日期合并的累计任职月数下界"
    )
    partial: bool = Field(description="当前结果是否仅覆盖部分来源")
    sources: list[OccupationalSource] = Field(
        min_length=1, description="关联的业务来源列表"
    )


class OccupationalCredential(ApiModel):
    """与资格核验相关的证照事实。"""

    family: Literal["driver_license", "other"] = Field(description="所属分类族")
    license_classes: list[str] = Field(description="允许驾驶的准驾车型")
    name: str = Field(description="证书或资质名称")
    certificate_id: RecordId | None = Field(default=None, description="标准证书 ID")
    issuer_name: str | None = Field(default=None, description="授予单位")
    issued_on: date | None = Field(default=None, description="证书签发日期")
    valid_from: date | None = Field(default=None, description="有效期起始日期")
    valid_until: date | None = Field(default=None, description="有效期截止日期")
    credential_scope: str | None = Field(
        default=None, description="证照地域或许可范围原文"
    )
    validity_note: str | None = Field(
        default=None, description="历史证照有效期或状态原文"
    )
    possession_status: Literal["reported", "historical"] = Field(
        description="证书或资质的持有状态"
    )
    validity_status: Literal[
        "valid", "expired", "not_yet_valid", "unknown", "revoked", "suspended"
    ] = Field(description="当前证书的有效性状态")
    verification_status: Literal["unverified"] = Field(
        description="资格或凭据的核实状态"
    )
    source: OccupationalSource = Field(description="对应的原始业务证据")


class IntentConcept(ApiModel):
    """求职意向中的标准概念。"""

    name: str | None = Field(default=None, description="求职意向中的概念名称")
    concept_code: str | None = Field(default=None, description="引用的标准知识词条编码")


class IntentLocation(ApiModel):
    """求职意向地点及行政区划。"""

    name: str | None = Field(default=None, description="意向工作地区名称")
    raw: str | None = Field(default=None, description="来源中记录的原始值")
    code: str | None = Field(default=None, description="标准词或业务类别编码")


class IntentSalary(ApiModel):
    """期望薪资范围和计薪规则。"""

    text: str | None = Field(default=None, description="业务原文")
    min: Salary | None = Field(default=None, description="允许的下限")
    max: Salary | None = Field(default=None, description="允许的上限")
    currency: str | None = Field(default=None, description="薪资币种")
    period: Literal[1, 2, 3, 4] | None = Field(default=None, description="计薪周期")
    months: int | None = Field(default=None, ge=1, le=255, description="有效经历月数")
    flexible: Literal[True] | None = Field(default=None, description="是否允许弹性调整")


class OccupationalIntent(ApiModel):
    """不可跨组选取的求职意向组合。"""

    role: IntentConcept | None = Field(default=None, description="本人在项目中的角色")
    function: IntentConcept | None = Field(default=None, description="职能名称")
    location: IntentLocation | None = Field(
        default=None, description="本组求职意向期望的工作地点"
    )
    industry: IntentConcept | None = Field(default=None, description="行业名称")
    salary: IntentSalary | None = Field(default=None, description="期望薪资和计薪方式")
    notice_period_days: int | None = Field(
        default=None, ge=0, le=65535, description="到岗所需天数 0 随时"
    )
    work_type: Literal[1, 2, 3, 4] | None = Field(
        default=None, description="任职或用工类型"
    )
    is_primary: Literal[True] | None = Field(default=None, description="是否为主要记录")
    work_arrangement: str | None = Field(
        default=None, description="候选人明确说明的工作安排"
    )
    preference_note: str | None = Field(
        default=None, description="属于该意向的限制或偏好原文"
    )
    available_on: date | None = Field(
        default=None, description="候选人明确说明的最早到岗日期"
    )
    reported_on: date | None = Field(
        default=None, description="候选人明确注明的该意向日期"
    )
    preference: IntentPreference | None = Field(
        default=None,
        description="求职意向偏好，preferred 首选、acceptable 可接受、excluded 明确排除、unspecified 未表态、空值表示未记录",
    )
    night_shift_acceptance: bool | None = Field(
        default=None, description="是否接受夜班，未说明时为空"
    )
    rotating_shift_acceptance: bool | None = Field(
        default=None, description="是否接受轮班，未说明时为空"
    )
    travel_acceptance: bool | None = Field(
        default=None, description="是否接受出差，未说明时为空"
    )
    on_site_assignment_acceptance: bool | None = Field(
        default=None, description="是否接受驻场，未说明时为空"
    )
    max_travel_days_per_month: int | None = Field(
        default=None, ge=0, le=31, description="每月可接受出差天数上限"
    )
    source: OccupationalSource = Field(description="对应的原始业务证据")


class OccupationalLocation(ApiModel):
    """画像采用的所在地信息。"""

    code: str | None = Field(default=None, description="标准词或业务类别编码")
    label: str = Field(description="面向用户展示的名称")
    source: OccupationalSource = Field(description="对应的原始业务证据")


class AppearanceDeclaration(ApiModel):
    """来源明确的个人披露及证据。"""

    value: Literal["absent", "visible", "unspecified"] = Field(
        description="该字段的业务取值"
    )
    source: OccupationalSource = Field(description="对应的原始业务证据")


class OccupationalFacts(ApiModel):
    """画像用于职业匹配的结构化事实集合。"""

    appearance_declarations: list[AppearanceDeclaration] = Field(
        default_factory=list, description="有来源证据的个人特征披露"
    )
    classification_rule_version: str | None = Field(
        default=None, description="职业分类规则版本"
    )
    experiences: list[OccupationalExperience] = Field(
        description="已采纳的任职与项目经历"
    )
    industry_durations: list[IndustryDuration] = Field(
        description="按行业统计的有效经历时长"
    )
    credentials: list[OccupationalCredential] = Field(description="来源业务引用")
    job_intent_options: list[OccupationalIntent] = Field(
        description="已分组的求职意向选项"
    )
    current_location: OccupationalLocation | None = Field(
        default=None, description="地区知识库标准名称"
    )
