"""Typed outputs for an independently generated, source-pinned job portrait."""

from datetime import datetime
from decimal import Decimal
from typing import Literal

from pydantic import Field, field_validator, model_validator

from app.common.constants.talent_constants import DIMENSION_LABELS, RISK_DIMENSION_LABEL
from app.common.enums.job_enums import JobPortraitState
from app.common.facets import FACETS, facet_for_job_kind
from app.schemas.common.identifiers import RecordId
from app.schemas.common.model import ApiModel
from app.schemas.job.archive import JobNotice
from app.schemas.job.scoring import ConditionRuleSpec, MigrationReview, ScorePolicy
from app.schemas.talent.fact_review import FactDefinitionView

PortraitTier = Literal["hard", "preferred", "tag"]
LegacyPortraitTier = Literal["required", "bonus", "requirement"]
JobPortraitDimensionKey = Literal[
    "basic",
    "intent",
    "industry_role",
    "skill_method",
    "certificate",
    "language",
    "risk",
]

_LEGACY_TIERS: dict[str, PortraitTier] = {
    "required": "hard",
    "bonus": "preferred",
    "requirement": "tag",
}


def canonical_portrait_tier(value: PortraitTier | LegacyPortraitTier) -> PortraitTier:
    if value in ("hard", "preferred", "tag"):
        return value
    return _LEGACY_TIERS[value]


PortraitBasis = Literal["explicit", "inferred"]
PortraitKind = Literal[
    "education",
    "education_mode",
    "school_tier",
    "current_location",
    "candidate_stage",
    "age_declaration",
    "gender_declaration",
    "region_declaration",
    "work_years",
    "major",
    "skill",
    "tool",
    "method",
    "language",
    "certificate",
    "industry",
    "company",
    "business_domain",
    "client_sector",
    "role",
    "function",
    "responsibility_scope",
    "experience",
    "project",
    "achievement",
    "work_city",
    "expected_city",
    "work_mode",
    "work_schedule",
    "availability",
    "employment_type",
    "salary",
    "risk",
    "other",
]


class JobPortraitEvidence(ApiModel):
    """岗位条件对应的原文及来源定位。"""

    source_table: str = Field(description="证据所在的来源表名")
    source_id: RecordId = Field(description="来源记录标识")
    field: str = Field(description="来源字段名或字段路径")
    quote: str = Field(description="岗位原始资料的证据引文")
    line_no: int | None = Field(
        default=None, ge=1, description="引文所在的原文行号，不能定位时为空"
    )

    @field_validator("source_id", mode="before")
    @classmethod
    def serialize_source_id(cls, value):
        return str(value) if isinstance(value, int) else value


class JobOccupationalSignal(ApiModel):
    """职业目标中的标准词与原文证据。"""

    label: str = Field(description="面向用户展示的名称")
    concept_code: str | None = Field(default=None, description="引用的标准知识词条编码")
    evidence: JobPortraitEvidence = Field(description="原文依据及其来源定位")


class JobOccupationalTarget(ApiModel):
    """岗位画像中的职位、职能、行业与业务方向。"""

    positions: list[JobOccupationalSignal] = Field(
        default_factory=list, description="相关任职岗位"
    )
    industries: list[JobOccupationalSignal] = Field(
        default_factory=list, description="关联的行业及其归属"
    )
    work_content: list[JobOccupationalSignal] = Field(
        default_factory=list, description="工作内容"
    )


class JobBasicRequirementEntry(ApiModel):
    """一项基础任职条件。"""

    label: str = Field(description="面向用户展示的名称")
    tier: PortraitTier = Field(description="条件层级，区分硬性条件、优先条件和加分项")
    use: Literal["qualification", "ranking", "review"] = Field(
        description="本项条件的用途"
    )
    requirement_id: RecordId | None = Field(
        default=None, description="关联的岗位条件 ID"
    )
    adjusted: bool = Field(default=False, description="是否经过人工校准")
    evidence: list[JobPortraitEvidence] = Field(
        default_factory=list, description="原文依据及其来源定位"
    )


class JobBasicRequirement(ApiModel):
    """岗位基础条件及判断依据。"""

    kind: Literal[
        "gender",
        "age",
        "education",
        "work_years",
        "expected_city",
        "current_location",
        "travel",
    ] = Field(description="业务类别，具体取值由该项约束限定")
    entries: list[JobBasicRequirementEntry] = Field(
        default_factory=list, description="分项记录"
    )


class JobPortraitType(ApiModel):
    """岗位画像类别说明。"""

    kind: PortraitKind = Field(description="业务类别，具体取值由该项约束限定")
    label: str = Field(description="面向用户展示的名称")
    facet_code: str = Field(description="对应的画像字段编码")
    facet_name: str = Field(description="条件维度的展示名称")


JobPortraitDisplayDimensionKey = Literal[
    "education",
    "intent",
    "industry_company",
    "position_function",
    "experience",
    "credential_language",
    "skill_method",
    "risk",
]


class JobPortraitDimension(ApiModel):
    """画像条件所属的业务维度。"""

    key: JobPortraitDisplayDimensionKey = Field(description="在当前对象内唯一的业务键")
    label: str = Field(description="面向用户展示的名称")
    types: list[JobPortraitType] = Field(description="条件类型列表")


_JOB_TYPES_BY_DIMENSION: dict[JobPortraitDimensionKey, dict[PortraitKind, str]] = {
    "basic": {
        "education": "最低学历",
        "major": "专业",
        "education_mode": "学历形式",
        "school_tier": "院校目录属性",
        "current_location": "所在地",
        "work_years": "工作年限",
        "candidate_stage": "候选人阶段",
        "age_declaration": "年龄条款",
        "gender_declaration": "性别条款",
        "region_declaration": "地域表述（人工复核）",
    },
    "intent": {
        "work_city": "工作地点",
        "expected_city": "期望城市",
        "work_mode": "办公方式",
        "employment_type": "用工类型",
        "work_schedule": "工作时间",
        "availability": "到岗时间",
        "salary": "薪资",
    },
    "industry_role": {
        "industry": "从事行业",
        "role": "从事岗位",
        "company": "从事企业",
        "business_domain": "业务与产品",
        "client_sector": "客户与服务场景",
        "function": "职责与职能",
        "responsibility_scope": "责任与管理范围",
        "experience": "相关经历",
        "project": "项目经历",
        "achievement": "个人成果",
        "other": "其他岗位要求",
    },
    "skill_method": {
        "skill": "专业技能",
        "tool": "工具",
        "method": "方法",
    },
    "certificate": {"certificate": "证书与执业资格"},
    "language": {"language": "语种与等级"},
    "risk": {"risk": "风险核验"},
}
# Storage/audit snapshots keep legacy grouping keys. The display catalogue is shared
# with talent portraits and does not change which predicates a condition evaluates.
PORTRAIT_KIND_DIMENSIONS = {
    kind: dimension
    for dimension, types in _JOB_TYPES_BY_DIMENSION.items()
    for kind in types
}
_JOB_DISPLAY_DIMENSIONS = {
    "education": (
        "education",
        "major",
        "education_mode",
        "school_tier",
        "candidate_stage",
    ),
    "intent": (*_JOB_TYPES_BY_DIMENSION["intent"], "current_location"),
    "industry_company": ("industry", "company", "business_domain", "client_sector"),
    "position_function": ("role", "function", "responsibility_scope"),
    "experience": ("work_years", "experience", "project", "achievement"),
    "credential_language": ("certificate", "language"),
    "skill_method": tuple(_JOB_TYPES_BY_DIMENSION["skill_method"]),
    "risk": (
        "risk",
        "other",
        "age_declaration",
        "gender_declaration",
        "region_declaration",
    ),
}
PORTRAIT_DIMENSIONS = tuple(
    JobPortraitDimension(
        key=dimension,
        label=label,
        types=[
            JobPortraitType(
                kind=kind,
                label=_JOB_TYPES_BY_DIMENSION[PORTRAIT_KIND_DIMENSIONS[kind]][kind],
                facet_code=code,
                facet_name=FACETS[code].name,
            )
            for kind in _JOB_DISPLAY_DIMENSIONS[dimension]
            for code in (facet_for_job_kind(kind),)
        ],
    )
    for dimension, label in {**DIMENSION_LABELS, "risk": RISK_DIMENSION_LABEL}.items()
)
RECENCY_KINDS = {
    "industry",
    "role",
    "function",
    "project",
    "experience",
    "skill",
    "tool",
    "method",
}


PortraitPriority = Literal[1, 2, 3]
PortraitUse = Literal["qualification", "recall", "ranking", "opportunity", "review"]


class _FacetFields(ApiModel):
    """条件取值、单位、时效和知识库引用。"""

    facet_code: str | None = Field(
        default=None, max_length=48, description="对应的画像字段编码"
    )
    facet_name: str | None = Field(default=None, description="条件维度的展示名称")
    catalog: str | None = Field(default=None, description="业务所属的标准词库类别")
    concept_ref: str | None = Field(
        default=None, description="被引用的标准词条编码或主键"
    )
    term_id: RecordId | None = Field(default=None, description="条件子项标识")


class JobPortraitTerm(_FacetFields):
    """复合画像规则中单独判断的子项。"""

    kind: PortraitKind = Field(description="子条件业务类型")
    label: str = Field(min_length=1, max_length=192, description="面向用户展示的名称")
    concept_code: str | None = Field(
        default=None, max_length=64, description="引用的标准知识词条编码"
    )
    certificate_id: RecordId | None = Field(default=None, description="标准证书 ID")
    min_value: Decimal | None = Field(
        default=None,
        ge=0,
        max_digits=10,
        decimal_places=2,
        description="该条件要求的下限，与单位一同解释",
    )
    max_value: Decimal | None = Field(
        default=None,
        ge=0,
        max_digits=10,
        decimal_places=2,
        description="该条件允许的上限，与单位一同解释",
    )
    max_soft: bool = Field(
        default=False, description="是否放宽工作年限上限，启用后上限仅作提示"
    )
    recency_months: int | None = Field(
        default=None, ge=1, le=1200, description="近期实践须覆盖的回看月数"
    )
    unit: str | None = Field(
        default=None,
        max_length=16,
        pattern=r"^[A-Za-z0-9_/]+$",
        description="条件阈值使用的计量单位",
    )
    min_proficiency_code: int | None = Field(
        default=None,
        ge=0,
        le=5,
        description="最低熟练度：0 无门槛、1 了解、2 掌握、3 熟练、4 精通、5 专家、NULL 未设门槛",
    )

    @field_validator("certificate_id", mode="before")
    @classmethod
    def serialize_certificate_id(cls, value):
        return str(value) if isinstance(value, int) else value

    @model_validator(mode="after")
    def valid_range(self):
        if not self.label.strip():
            raise ValueError("请填写条件名称")
        if (
            self.min_value is not None
            and self.max_value is not None
            and self.min_value > self.max_value
        ):
            raise ValueError("条件下限不能高于上限")
        if self.max_soft and (
            self.kind != "work_years"
            or self.max_value is None
            or self.unit not in {"year", "month"}
        ):
            raise ValueError("只有填写了上限的工作年限可以设置软上限")
        if self.recency_months and self.kind not in RECENCY_KINDS:
            raise ValueError("只有带经历时间的岗位条件可以设置近期要求")
        return self


class JobPortraitRule(ApiModel):
    """多个子条件的组合逻辑和同段经历约束。"""

    operator: Literal["all", "any"] = Field(
        default="all", description="组合条件的运算方式"
    )
    same_experience: bool = Field(
        default=False, description="子项是否必须由同一段经历同时满足"
    )
    terms: list[JobPortraitTerm] = Field(
        min_length=2, max_length=8, description="组合规则内的子条件"
    )


class JobPortraitAdjustment(ApiModel):
    """画像条件的校准前后值及理由。"""

    operation: Literal["calibrated", "relaxed", "added", "disabled"] = Field(
        description="执行的业务操作"
    )
    editor: str = Field(description="最近一次编辑人标识")
    edited_at: datetime = Field(description="最近一次编辑时间")
    baseline: JobPortraitTerm | None = Field(default=None, description="校准前的基准值")
    baseline_rule: JobPortraitRule | None = Field(
        default=None, description="校准前的组合规则"
    )
    baseline_tier: PortraitTier | None = Field(
        default=None, description="校准前的条件层级"
    )
    baseline_priority: PortraitPriority | None = Field(
        default=None, description="校准前的条件优先级"
    )
    original_differs: bool = Field(
        default=False, description="原始值与当前展示值是否不同"
    )

    @field_validator("baseline_tier", mode="before")
    @classmethod
    def normalize_legacy_tier(cls, value):
        return _LEGACY_TIERS.get(value, value) if isinstance(value, str) else value


class JobPortraitEdit(JobPortraitTerm):
    """单项画像条件编辑。"""

    rule_spec: ConditionRuleSpec | None = Field(
        default=None, description="该要求允许的查询方式和核实依据"
    )
    condition_id: RecordId | None = Field(default=None, description="岗位画像条件标识")
    tier: PortraitTier = Field(description="条件层级，区分硬性条件、优先条件和加分项")
    priority: PortraitPriority = Field(
        default=2, description="条件在同级别内的优先顺序"
    )
    enabled: bool = Field(default=True, description="是否启用此岗位画像条件")
    rule: JobPortraitRule | None = Field(default=None, description="条件组合与取值规则")

    @field_validator("tier", mode="before")
    @classmethod
    def normalize_legacy_tier(cls, value):
        return _LEGACY_TIERS.get(value, value) if isinstance(value, str) else value


class UpdateJobPortrait(ApiModel):
    """带版本校验的岗位画像更新。"""

    expected_change_token: str = Field(
        pattern=r"^[0-9a-f]{32}$",
        description="上次读取的岗位画像变更令牌，防止覆盖其他人的校准",
    )
    condition: JobPortraitEdit = Field(description="待处理的画像条件")
    target_use: Literal["qualification", "ranking"] | None = Field(
        default=None, description="目标的使用场景"
    )


class QualificationPolicy(ApiModel):
    """资格核验时缺失或未知事实的处理策略。"""

    verification: Literal[
        "automatic", "manual", "hybrid", "conflict", "unsupported"
    ] = Field(default="automatic", description="该项事实的核验结论")
    guidance: str | None = Field(default=None, description="下一步处理建议")
    operator: Literal["require", "exclude", "range", "minimum_level"] = Field(
        description="组合条件的运算方式"
    )
    unknown_policy: Literal["allow", "require_proof", "verify_ongoing"] = Field(
        description="缺少判断依据时采用的处理策略，verify_ongoing 仅保留有在职证据且工龄可能达标的待核实人选"
    )
    evidence_scope: Literal["current", "history", "recent"] = Field(
        description="允许使用的证据范围"
    )
    match_mode: Literal["exact", "knowledge", "same_experience"] = Field(
        description="本项使用的匹配方式"
    )
    executable: bool = Field(description="该条件能否按当前规则自动核验")


class JobPortraitCondition(_FacetFields):
    """一项生效或已移除的岗位要求。"""

    rule_spec: ConditionRuleSpec | None = Field(
        default=None, description="已校验的查询范围、条件属性和证据要求"
    )
    recall_methods: list[str] = Field(
        default_factory=list, description="可用于本项条件的召回或核实方式"
    )
    coverage_status: str | None = Field(
        None, description="当前可检索或待补采状态，实际覆盖以本批发布记录为准"
    )
    project_requirement: bool = Field(default=False, description="项目经历要求")
    policy: QualificationPolicy | None = Field(default=None, description="当前核验策略")
    id: RecordId = Field(description="当前画像条件 ID")
    sort_order: int = Field(description="同一父记录下的稳定排序序号")
    tier: PortraitTier = Field(description="条件层级，区分硬性条件、优先条件和加分项")
    dimension: JobPortraitDimensionKey = Field(description="判断所属的业务维度")
    kind: PortraitKind = Field(description="岗位要求所属的条件类型")
    label: str = Field(description="用于展示和核验的条件内容")
    basis: PortraitBasis = Field(description="本项判断使用的事实依据")
    concept_code: str | None = Field(default=None, description="引用的标准知识词条编码")
    certificate_id: RecordId | None = Field(default=None, description="标准证书 ID")
    min_value: Decimal | None = Field(
        default=None, description="该条件要求的下限，与单位一同解释"
    )
    max_value: Decimal | None = Field(
        default=None, description="该条件允许的上限，与单位一同解释"
    )
    max_soft: bool = Field(
        default=False, description="是否放宽工作年限上限，启用后上限仅作提示"
    )
    recency_months: int | None = Field(
        default=None, description="近期实践须覆盖的回看月数"
    )
    unit: str | None = Field(default=None, description="条件阈值使用的计量单位")
    min_proficiency_code: int | None = Field(
        default=None,
        description="最低熟练度：0 无门槛、1 了解、2 掌握、3 熟练、4 精通、5 专家、NULL 未设门槛",
    )
    experience_group: str | None = Field(
        default=None, description="要求在同一段经历中匹配的条件组标识"
    )
    evidence: list[JobPortraitEvidence] = Field(description="原文依据及其来源定位")
    priority: PortraitPriority = Field(
        default=2, description="条件在同级别内的优先顺序"
    )
    enabled: bool = Field(default=True, description="是否启用此岗位画像条件")
    strength: Literal["MUST", "SHOULD", "NICE"] | None = Field(
        default=None, description="该条件在匹配中的约束强度"
    )
    use_gate: bool = Field(default=False, description="此项是否用于资格核验")
    required_for_recommendation: bool = Field(
        default=False, description="该项是否是推荐准入的必要条件"
    )
    use_rank: bool = Field(default=False, description="此项是否参与排序")
    use_recall: bool = Field(default=False, description="此项是否参与候选召回")
    rule: JobPortraitRule | None = Field(default=None, description="条件组合与取值规则")
    adjustment: JobPortraitAdjustment | None = Field(
        default=None, description="人工校准的变更前内容及操作审计"
    )
    use: PortraitUse = Field(default="review", description="本项条件的用途")
    talent_target: str | None = Field(
        default=None, description="核验条件时使用的人才事实类型"
    )
    review_reason: str | None = Field(default=None, description="要求人工复核的原因")
    can_convert: bool = Field(default=False, description="当前条件是否允许转换")
    education_allowance: bool = Field(default=False, description="学历条件的放宽范围")

    @field_validator("id", "certificate_id", mode="before")
    @classmethod
    def serialize_identifiers(cls, value):
        return str(value) if isinstance(value, int) else value


class JobCalibrationNotice(ApiModel):
    """岗位画像校准后的提示。"""

    kind: Literal["conflict", "blocked", "scope", "duties"] = Field(
        description="业务类别，具体取值由该项约束限定"
    )
    message: str = Field(description="可向用户展示的提示信息")
    lines: list[int] = Field(description="原文行信息")
    requirement_id: RecordId | None = Field(
        default=None, description="关联的岗位条件 ID"
    )


class JobPortraitView(ApiModel):
    """岗位画像、职业目标和可核验条件。"""

    fact_definitions: list[FactDefinitionView] = Field(
        default_factory=list,
        description="本版可选的已发布通用事实属性，不包含人才审核数据",
    )
    score_policy: ScorePolicy | None = Field(
        None, description="当前画像版本绑定的岗位评分策略"
    )
    migration_review: MigrationReview | None = Field(
        None, description="切换新版之前需要确认的旧门槛用途变更"
    )
    calibration_notices: list[JobCalibrationNotice] = Field(
        default_factory=list, description="校准过程中需要提示的事项"
    )
    occupational_target: JobOccupationalTarget = Field(
        default_factory=JobOccupationalTarget,
        description="岗位目标职位、行业及工作场景",
    )
    basic_requirements: list[JobBasicRequirement] = Field(
        default_factory=list, description="可独立判断的基础任职要求"
    )
    id: RecordId = Field(description="岗位画像、职业目标和可核验条件的记录 ID")
    job_id: RecordId = Field(description="岗位 ID")
    job_profile_id: RecordId = Field(description="所属岗位画像 ID")
    change_token: str | None = Field(
        description="当前岗位版本令牌，提交变更时用于并发校验"
    )
    facet_version: int | None = Field(
        default=None, description="本次判定采用的特征维度版本"
    )
    lexicon_version: int | None = Field(
        default=None, description="生成或核验本次结果时使用的知识库版本"
    )
    state: JobPortraitState = Field(description="岗位画像的构建及生效状态")
    model_version: str = Field(description="生成结果使用的模型版本")
    producer_version: str = Field(description="本次推理的提示词及校验版本")
    attempt_no: int = Field(description="本次执行在重试序列中的序号")
    finished_at: datetime | None = Field(default=None, description="本次处理完成时间")
    failure_code: str | None = Field(default=None, description="执行失败的原因编码")
    failure_reason: JobNotice | None = Field(
        default=None, description="失败原因的公开说明"
    )
    dimensions: list[JobPortraitDimension] = Field(description="画像维度及其明细")
    coverage_complete: bool = Field(description="当前版本的证据覆盖是否完整")
    refresh_available: bool = Field(description="是否允许重新生成画像")
    refreshing: bool = Field(description="是否正在刷新画像")
    conditions: list[JobPortraitCondition] = Field(
        default_factory=list, description="岗位画像的条件明细"
    )

    @field_validator("id", "job_id", "job_profile_id", mode="before")
    @classmethod
    def serialize_identifiers(cls, value):
        return str(value) if isinstance(value, int) else value
