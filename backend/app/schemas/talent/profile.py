from datetime import date, datetime
from typing import Literal

from pydantic import Field

from app.common.enums.talent_enums import ProfileState
from app.schemas.common.identifiers import RecordId
from app.schemas.common.model import ApiModel, Reason
from app.schemas.knowledge.mapping import ReviewStatus
from app.schemas.talent.occupational_facts import OccupationalFacts
from app.schemas.talent.profile_assistance import ProfileAssistance

DimensionKey = Literal[
    "position",
    "industry_company",
    "skill_method",
    "experience",
    "education",
    "credential_language",
    "intent",
]
SourceTable = Literal[
    "resume_basic",
    "resume_work_experience",
    "resume_project_experience",
    "resume_skill",
    "resume_language",
    "resume_award",
    "resume_certificate",
    "resume_education",
    "resume_intent",
    "resume_self_evaluation",
]


class ProfileEvidence(ApiModel):
    """画像结论的来源定位和脱敏片段。"""

    resume_id: RecordId = Field(description="简历 ID")
    revision: int = Field(ge=0, description="来源简历的修订号")
    source_type: SourceTable | Literal["parse_snapshot"] = Field(
        description="业务来源类型、记录表名或只读原件补证"
    )
    record_id: RecordId = Field(description="来源表中的记录 ID")
    snippet: str = Field(
        min_length=1, max_length=500, description="用于核对的脱敏原文片段"
    )
    supplement_id: RecordId | None = Field(
        default=None, description="关联的人才画像补充采纳记录 ID"
    )
    confidence: float | None = Field(
        default=None, ge=0, le=1, description="这条证据对来源原文的支持度"
    )


class ProfileTagReview(ApiModel):
    """画像标签的审核状态与说明。"""

    resume_id: RecordId = Field(description="简历 ID")
    path: str = Field(description="对应字段在业务档案中的路径")
    status: ReviewStatus = Field(description="标签审核状态")


class ProfileAttribute(ApiModel):
    """人才画像中的单个属性。"""

    kind: str = Field(description="业务类别，具体取值由该项约束限定")
    label: str = Field(description="面向用户展示的名称")
    detail: str | None = Field(default=None, description="补充说明")
    source_url: str | None = Field(default=None, description="来源链接")


class ProfileEducationSummary(ApiModel):
    """学历与院校信息汇总。"""

    school: str | None = Field(default=None, description="毕业或就读院校")
    major: str | None = Field(default=None, description="所学专业名称")
    attributes: list[ProfileAttribute] = Field(
        default_factory=list, description="该条事实附带的结构化属性"
    )


class ProfileTag(ApiModel):
    """带来源依据的画像标签。"""

    tag_type: int = Field(description="标签分类")
    category: str = Field(description="所属业务类别")
    name: str = Field(description="人才画像标签名称")
    concept_code: str | None = Field(default=None, description="引用的标准知识词条编码")
    evidence: list[ProfileEvidence] = Field(description="原文依据及其来源定位")
    review: ProfileTagReview | None = Field(
        default=None, description="需要人工复核的事项"
    )
    attributes: list[ProfileAttribute] = Field(
        default_factory=list, description="该条事实附带的结构化属性"
    )


FeatureKey = Literal[
    "education", "industry", "role", "skill", "language", "management", "experience"
]
FeatureBasis = Literal[
    "education_record",
    "school_directory",
    "resume_industry",
    "archive_industry",
    "talent_industry",
    "project_context",
    "company_directory",
    "employer_distinction",
    "role_record",
    "skill_declared",
    "skill_practice",
    "language_record",
    "exam_certificate",
    "credential",
    "award",
    "people_management",
    "project_lead",
    "collaboration",
    "team_context",
    "work_record",
    "project_record",
    "outcome",
]


class FeatureField(ApiModel):
    """画像特征的一项展示字段。"""

    key: str = Field(description="在当前对象内唯一的业务键")
    label: str = Field(description="面向用户展示的名称")
    value: str = Field(description="该字段的业务取值")


class FeatureCatalogRef(ApiModel):
    """画像特征关联的标准词引用。"""

    catalog: Literal[
        "school",
        "major",
        "industry",
        "company",
        "position",
        "skill",
        "language",
        "certificate",
    ] = Field(description="业务所属的标准词库类别")
    reference: str = Field(description="标准词标识，根据词库使用编码或记录 ID")
    label: str = Field(description="面向用户展示的名称")


class ProfileFeature(ApiModel):
    """画像中一项可解释的特征。"""

    group_key: FeatureKey = Field(description="分组标识，同一组的记录按组内规则处理")
    label: str = Field(description="面向用户展示的名称")
    value: str = Field(description="该字段的业务取值")
    basis: FeatureBasis = Field(description="本项判断使用的事实依据")
    historical: bool = Field(description="是否使用历史记录")
    fields: list[FeatureField] = Field(description="用于展示的结构化字段")
    catalog_refs: list[FeatureCatalogRef] = Field(
        description="关联的标准词库与词条引用"
    )
    evidence: list[ProfileEvidence] = Field(
        min_length=1, description="原文依据及其来源定位"
    )


class ProfileFeatureGroup(ApiModel):
    """同类画像特征的分组。"""

    key: FeatureKey = Field(description="在当前对象内唯一的业务键")
    label: str = Field(description="面向用户展示的名称")
    items: list[ProfileFeature] = Field(description="当前结果包含的明细")


class ProfileItem(ApiModel):
    """画像维度内的一项展示内容。"""

    label: str = Field(description="面向用户展示的名称")
    detail: str = Field(description="补充说明")
    concept_code: str | None = Field(default=None, description="引用的标准知识词条编码")
    historical: bool = Field(default=False, description="是否使用历史记录")
    disclosed_level: int | None = Field(
        default=None, ge=1, le=5, description="主简历明确披露的技能或语言熟练度"
    )
    disclosed_level_text: str | None = Field(
        default=None, description="等级在原文中的表述"
    )
    fields: list[FeatureField] = Field(
        default_factory=list, description="用于展示的结构化字段"
    )
    attributes: list[ProfileAttribute] = Field(
        default_factory=list, description="该条事实附带的结构化属性"
    )
    evidence: list[ProfileEvidence] = Field(
        min_length=1, description="原文依据及其来源定位"
    )


class ProfileDimension(ApiModel):
    """一个画像维度及其条目。"""

    key: DimensionKey = Field(description="在当前对象内唯一的业务键")
    label: str = Field(description="面向用户展示的名称")
    score: int | None = Field(
        ge=1, le=5, description="本维证据覆盖等级；无可用证据时为空。"
    )
    basis: str = Field(description="本项判断使用的事实依据")
    items: list[ProfileItem] = Field(description="当前结果包含的明细")


class ProfileCoverageScore(ApiModel):
    """画像维度的证据覆盖情况。"""

    key: Literal[
        "basic",
        "intent",
        "industry_company",
        "position",
        "experience",
        "credential_language",
        "skill_method",
    ] = Field(description="在当前对象内唯一的业务键")
    label: str = Field(description="面向用户展示的名称")
    score: float = Field(ge=0, le=1, description="资料覆盖分值，范围 0–1")
    count: int = Field(ge=0, description="本维有值的字段数或不同资料条数")
    total: int | None = Field(default=None, ge=1, description="基本信息的字段总数")


class ProfileFinding(ApiModel):
    """有证据的画像结论或风险提示。"""

    code: str = Field(description="标准词或业务类别编码")
    title: str = Field(description="展示标题")
    detail: str = Field(description="补充说明")
    evidence: list[ProfileEvidence] = Field(
        min_length=1, description="原文依据及其来源定位"
    )


class ProfileRiskCheck(ApiModel):
    """一条风险检查规则及结果。"""

    key: Literal[
        "employment_gap",
        "date_conflict",
        "industry_change",
        "frequent_moves",
        "project_period_conflict",
        "ongoing_date_conflict",
        "employment_type_conflict",
        "certificate_expired",
        "education_period_overlap",
        "career_period_overlap",
    ] = Field(description="在当前对象内唯一的业务键")
    facet_code: str | None = Field(default=None, description="对应的画像字段编码")
    label: str = Field(description="面向用户展示的名称")
    status: Literal["triggered", "not_triggered", "insufficient"] = Field(
        description="当前风险规则的核验结论"
    )
    basis: str = Field(description="本项判断使用的事实依据")
    items: list[ProfileFinding] = Field(description="当前结果包含的明细")
    context_items: list[ProfileFinding] = Field(
        default_factory=list, description="用于解释结论的关联事实"
    )


class ProfileRiskAssessment(ApiModel):
    """整份画像的风险核验汇总。"""

    rule_version: str = Field(description="本次核验所用规则的版本")
    assessed_on: date = Field(description="本次核验日期，作为时效类条件的判断基准")
    checks: list[ProfileRiskCheck] = Field(description="逐项风险检查结果")


class TalentPortrait(ApiModel):
    """人才当前生效画像及构建和核验依据。"""

    talent_id: RecordId = Field(description="人才 ID")
    talent_version: int = Field(description="人才档案版本号")
    state: ProfileState = Field(description="人才画像当前的构建状态")
    profile_version: int = Field(description="当前生效的人才画像版本")
    facet_version: int | None = Field(
        default=None, description="本次判定采用的特征维度版本"
    )
    lexicon_version: int | None = Field(
        default=None, description="生成或核验本次结果时使用的知识库版本"
    )
    primary_resume_id: RecordId | None = Field(description="人才当前主简历 ID")
    generated_at: datetime | None = Field(default=None, description="最近成功生成时间")
    assessed_at: datetime | None = Field(
        default=None, description="画像评估时点，全部维度共用"
    )
    summary_text: str | None = Field(default=None, description="当前对象的摘要")
    seniority_level: Literal[1, 2, 3, 4, 5] | None = Field(
        default=None,
        description="资历层级 1 初级、2 中级、3 高级、4 专家、5 管理、空值表示未记录或不能确认",
    )
    total_work_years: float | None = Field(default=None, description="累计工作年数")
    management_years: float | None = Field(default=None, description="管理经验年数")
    avg_tenure_months: float | None = Field(
        default=None, description="平均单段任职月数"
    )
    job_change_count: int | None = Field(default=None, description="换工作次数")
    education_summary: ProfileEducationSummary | None = Field(
        default=None, description="最高学历及院校信息汇总"
    )
    latest_employment_attributes: list[ProfileAttribute] = Field(
        default_factory=list, description="最近一段任职的关键属性"
    )
    tags: list[ProfileTag] = Field(default_factory=list, description="画像标签列表")
    dimensions: list[ProfileDimension] = Field(
        default_factory=list, description="画像维度及其明细"
    )
    coverage_scores: list[ProfileCoverageScore] = Field(
        default_factory=list, description="各画像维度的证据覆盖度"
    )
    feature_groups: list[ProfileFeatureGroup] = Field(
        default_factory=list, description="按主题分组的画像特征"
    )
    featured_features: list[ProfileFeature] = Field(
        default_factory=list, max_length=3, description="推荐展示的重点画像特征"
    )
    strengths: list[ProfileFinding] = Field(
        default_factory=list, description="已有证据支持的优势"
    )
    risks: list[ProfileFinding] = Field(
        default_factory=list, description="风险提示及待核实事项"
    )
    risk_assessment: ProfileRiskAssessment | None = Field(
        default=None, description="风险检查项与判定依据"
    )
    occupational_facts: OccupationalFacts | None = Field(
        default=None, description="画像中用于岗位匹配的职业事实"
    )
    model_assistance: ProfileAssistance | None = Field(
        default=None, description="辅助模型生成的建议及其证据"
    )
    message: str | None = Field(default=None, description="可向用户展示的提示信息")


class TalentEvidenceView(ApiModel):
    """来源与字段证据标签的当前画像证据，不返回其他标签明细。"""

    state: ProfileState = Field(description="当前人才画像状态")
    profile_version: int = Field(description="当前生效的人才画像版本")
    message: str | None = Field(default=None, description="无法读取已发布画像时的说明")
    dimensions: list[ProfileDimension] = Field(description="各维度的字段证据")
    risk_assessment: ProfileRiskAssessment | None = Field(
        default=None, description="风险检查项与判定依据"
    )
    risks: list[ProfileFinding] = Field(description="已识别的风险依据")
    model_assistance: ProfileAssistance | None = Field(
        default=None, description="辅助模型生成的复核建议及其证据"
    )
    tags: list[ProfileTag] = Field(description="有来源依据的画像标签")
    source_names: dict[RecordId, str | None] = Field(
        description="当前可访问的关联简历名称，以简历 ID 为键"
    )


class RebuildPortrait(ApiModel):
    """按当前来源申请重新生成画像。"""

    expected_talent_version: int = Field(
        strict=True, ge=0, le=4294967295, description="修改前的人才档案版本"
    )
    expected_profile_version: int = Field(
        strict=True,
        ge=0,
        le=4294967295,
        description="预期的人才画像版本，版本变更时需重新读取",
    )
    reason: Reason = Field(default="重新生成", description="审核决定或处理结果的依据")
