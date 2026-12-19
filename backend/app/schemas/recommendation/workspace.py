from datetime import datetime
from typing import Literal
from uuid import UUID

from pydantic import Field, field_validator, model_validator

from app.common.enums.job_enums import JobStatus
from app.schemas.common.identifiers import RecordId
from app.schemas.common.model import ApiModel, Reason
from app.schemas.common.request import PageRequest
from app.schemas.job.portrait import (
    JobBasicRequirement,
    JobOccupationalTarget,
    PortraitTier,
    QualificationPolicy,
)
from app.schemas.job.scoring import ScorePolicy
from app.schemas.recommendation.fit import OccupationalMatch, RequirementResult
from app.schemas.recommendation.parallel import (
    ConditionQuery,
    DecisionScore,
    FunnelSlice,
    MaterialCoverage,
    RecallRequest,
    RouteHit,
    RunId,
)

FeedbackKind = Literal["fit", "follow_up", "mapping", "calibration"]


class RecommendationFeedbackInput(ApiModel):
    """对推荐结果或单项条件的反馈请求。"""

    request_key: UUID = Field(description="本次操作的幂等键，重试同一请求时保持不变")
    kind: FeedbackKind = Field(description="业务类别，具体取值由该项约束限定")
    requirement_id: RecordId | None = Field(
        default=None, description="关联的岗位条件 ID"
    )
    verdict: Literal[1, 2, 3] | None = Field(
        default=None, description="招聘人员对推荐结果的评价"
    )
    reason: Reason = Field(max_length=500, description="审核决定或处理结果的依据")

    @model_validator(mode="after")
    def validate_target(self):
        if self.kind == "fit" and (
            self.verdict is None or self.requirement_id is not None
        ):
            raise ValueError("整体验证须选择评价结论")
        if self.kind != "fit" and (
            self.requirement_id is None or self.verdict is not None
        ):
            raise ValueError("逐条反馈须指定岗位条件")
        return self


class RecommendationFeedback(ApiModel):
    """已记录的评价、理由和复核时间。"""

    id: RecordId = Field(description="已记录的评价、理由和复核时间的记录 ID")
    kind: FeedbackKind = Field(description="业务类别，具体取值由该项约束限定")
    requirement_id: RecordId | None = Field(
        default=None, description="关联的岗位条件 ID"
    )
    verdict: Literal[1, 2, 3] | None = Field(
        default=None, description="对候选人或单项条件的反馈结论"
    )
    reason: str = Field(description="审核决定或处理结果的依据")
    created_at: datetime = Field(description="记录创建时间")


class RecommendationProjectSearch(PageRequest):
    """招聘项目列表的检索和分页条件。"""

    search: str = Field(default="", max_length=128, description="按名称或关键词过滤")


class JobIndexRefreshResult(ApiModel):
    """工作台增量同步岗位索引的结果。"""

    updated: int = Field(ge=0, description="已刷新到搜索索引的岗位数")
    removed: int = Field(ge=0, description="已撤下的过期或不可见岗位数")
    deferred: int = Field(ge=0, description="源数据并发变化、留待后续同步的岗位数")


class RecommendationProject(ApiModel):
    """招聘项目及岗位画像就绪状态。"""

    id: RecordId = Field(description="推荐项目对应的岗位 ID")
    title: str = Field(description="展示标题")
    company: str | None = Field(description="任职企业名称")
    planned_headcount: int | None = Field(ge=0, description="计划招聘人数")
    open_headcount: int | None = Field(ge=0, description="当前待招人数")
    status: JobStatus = Field(description="岗位当前招聘状态")
    ready: bool = Field(description="岗位是否已具备推荐所需的生效画像")
    latest_window_id: RecordId | None = Field(description="最近一次推荐窗口标识")
    content_rev: int | None = Field(None, description="当前可见内容的修订号")
    has_new: bool = Field(False, description="当前访问者有尚未查看的推荐内容")
    recommended_count: int | None = Field(
        default=None, ge=0, description="当前岗位版本最近一次已发布的推荐展示人数"
    )
    recommendation_count_at: str | None = Field(
        default=None, description="最近一次已发布推荐人数的计算时间"
    )
    recommendation_count_partial: bool = Field(
        False, description="人数来自部分结果，未完成的来源不计入"
    )


class RecommendationCriterion(ApiModel):
    """一个可用于推荐判断的条件。"""

    project_requirement: bool = Field(default=False, description="项目经历要求")
    review_reason: str | None = Field(default=None, description="要求人工复核的原因")
    policy: QualificationPolicy | None = Field(default=None, description="当前核验策略")
    requirement_id: RecordId | None = Field(
        default=None, description="关联的岗位条件 ID"
    )
    text: str = Field(description="业务原文")
    tier: PortraitTier = Field(description="条件层级，区分硬性条件、优先条件和加分项")

    @model_validator(mode="before")
    @classmethod
    def read_legacy_scope(cls, value):
        # Stored v26 cards/receipts may outlive their ES publication. The
        # retired display flag must not become a new qualification rule.
        legacy = ("project_scope_pending", "projectScopePending")
        if isinstance(value, dict) and any(key in value for key in legacy):
            return {key: field for key, field in value.items() if key not in legacy}
        return value


class RecommendationCriteria(ApiModel):
    """生效条件集合及其资格策略。"""

    occupational_target: JobOccupationalTarget = Field(
        default_factory=JobOccupationalTarget,
        description="岗位目标职位、行业及工作场景",
    )
    basic_requirements: list[JobBasicRequirement] = Field(
        default_factory=list, description="可独立判断的基础任职要求"
    )
    rules: list[RecommendationCriterion] = Field(
        default_factory=list, description="关系的适用范围和判定规则"
    )
    hard: list[str] = Field(description="硬性条件")
    preferred: list[str] = Field(description="优先条件")
    bonus: list[str] = Field(description="加分条件")

    @field_validator("basic_requirements")
    @classmethod
    def normalize_indexed_fields(cls, fields):
        # Older ES documents have an empty travel slot and no expected city.
        if not fields or any(field.kind == "expected_city" for field in fields):
            return fields
        result = [field for field in fields if field.kind != "travel" or field.entries]
        kinds = [field.kind for field in result]
        if "current_location" in kinds:
            result.insert(
                kinds.index("current_location"),
                JobBasicRequirement(kind="expected_city"),
            )
        return result


class RecommendationProjectDetail(RecommendationProject):
    """招聘项目和生效条件详情。"""

    criteria: RecommendationCriteria | None = Field(
        default=None, description="当前岗位生效的推荐条件"
    )


class RecommendationHistorySearch(RecommendationProjectSearch):
    """历史推荐窗口筛选条件。"""

    job_id: RecordId | None = Field(default=None, alias="jobId", description="岗位 ID")


class RecommendationHistoryEntry(ApiModel):
    """某次推荐窗口的版本与席位摘要。"""

    id: RecordId = Field(description="历史窗口 ID")
    job_id: RecordId = Field(description="岗位 ID")
    title: str = Field(description="展示标题")
    created_at: datetime = Field(description="记录创建时间")
    recruiting: bool = Field(description="当前是否处于招聘状态")
    replacement_window_id: RecordId | None = Field(
        description="重算后的窗口 ID，空值表示尚未被替代"
    )


class OpenRecommendationWindow(ApiModel):
    """按当前岗位版本创建推荐窗口的请求。"""

    size: int = Field(default=20, ge=1, le=50, description="窗口目标席位数")


class RecommendationProfileSummary(ApiModel):
    """候选人的画像摘要和风险提示。"""

    gender_code: Literal[1, 2] | None = Field(
        default=None, description="性别 1 男、2 女、3 未知"
    )
    age: int | None = Field(default=None, description="按可用出生信息推算的年龄（岁）")
    age_reported: bool = Field(default=False, description="年龄是否来自简历自述")
    recent_position: str | None = Field(default=None, description="最近任职的岗位")
    recent_company: str | None = Field(default=None, description="最近任职的公司")
    education_level: Literal[1, 2, 3, 4, 5, 6] | None = Field(
        default=None,
        description="学历层次 1 高中及以下、2 大专、3 本科、4 硕士、5 博士、6 其他、空值表示未记录或不能确认",
    )
    school_name: str | None = Field(default=None, description="院校名称")
    major_name: str | None = Field(default=None, description="专业名称")
    education_status: Literal["ended", "ongoing"] | None = Field(
        default=None, description="当前教育状态"
    )
    total_work_months: int | None = Field(
        default=None, description="有效工作经历合计月数"
    )
    current_location: str | None = Field(default=None, description="地区知识库标准名称")
    expected_title: str | None = Field(default=None, description="期望职位")
    expected_city: str | None = Field(
        default=None, description="期望城市对应的地区知识库标准名称"
    )
    expected_industry: str | None = Field(default=None, description="期望行业")
    job_search_status: Literal[1, 2, 3] | None = Field(
        default=None, description="求职状态 0 未知、1 求职中、2 在看机会、3 暂不考虑"
    )
    industries: list[str] = Field(
        default_factory=list, description="关联的行业及其归属"
    )
    companies: list[str] = Field(
        default_factory=list, description="已采纳经历中的任职公司"
    )
    positions: list[str] = Field(default_factory=list, description="相关任职岗位")


class SemanticSegmentHit(ApiModel):
    # Nullable on historical recommendation windows written before whole_v2.
    """命中经历与整岗查询的版本凭证，兼容旧窗口的片段标识。"""

    job_scope_id: str | None = Field(
        default=None, description="整岗向量对应的范围标识，格式为 job/岗位ID"
    )
    job_input_hash: str | None = Field(
        default=None, description="整岗向量实际输入的 SHA-256 摘要"
    )
    job_generation: int | None = Field(
        default=None, description="整岗查询向量对应的岗位发布代次"
    )
    generation: int | None = Field(
        default=None, description="人才向量对应的 ES 发布代次"
    )
    input_hash: str | None = Field(
        default=None, description="本段经历编码输入的 SHA-256 摘要"
    )
    scope_type: Literal["work", "project"] | None = Field(
        default=None, description="命中证据的经历类型，work 为任职，project 为项目"
    )
    job_segment_id: str = Field(description="岗位向量行主键，旧窗口保留历史片段标识")
    talent_segment_id: str = Field(description="人才向量行主键，旧窗口保留历史片段标识")
    scope_id: str = Field(description="人才经历范围，由简历 ID、来源表和记录 ID 组成")
    vector_type: Literal[
        "position", "industry", "business", "work", "project", "skill"
    ] = Field(description="历史回执的向量类型，新回执记录任职或项目")
    rank: int = Field(ge=1, description="本次检索中的结果名次")
    score: float = Field(
        allow_inf_nan=False, description="当前经历与岗位输入之间的语义相似度"
    )


class RecommendationCandidate(ApiModel):
    """候选人的召回来源、排序与逐项核验证据。"""

    score_breakdown: DecisionScore | None = Field(
        None, description="本版判断依据、逐项满分与得分"
    )
    route_hits: list[RouteHit] = Field(
        default_factory=list, description="同一候选人在各次有效检索中的命中"
    )
    semantic_hits: list[SemanticSegmentHit] = Field(
        default_factory=list, description="本次通过版本核对的语义命中经历"
    )
    talent_id: RecordId = Field(description="人才 ID")
    recall_channels: list[str] = Field(
        default_factory=list, description="本人命中的召回通道"
    )
    display_name: str | None = Field(
        default=None, max_length=128, description="用于列表展示的姓名"
    )
    profile_summary: RecommendationProfileSummary | None = Field(
        default=None, description="推荐页使用的人才画像摘要"
    )
    occupational_matches: list[OccupationalMatch] = Field(
        default_factory=list, description="各职业维度的匹配证据与判定"
    )
    profile_version: int = Field(description="当前生效的人才画像版本")
    position: int = Field(description="此候选人在当前推荐结果中的席位序号")
    match_id: RecordId = Field(description="本次人岗匹配结果的标识")
    score: float = Field(description="按当前规则计算的人岗匹配得分")
    preferred_hits: list[int] = Field(
        default_factory=list, description="命中的优先条件数"
    )
    tag_hits: list[int] = Field(default_factory=list, description="命中的加分项数")
    reason: str = Field(description="推荐该候选人的主要依据")
    requirements: list[RequirementResult] = Field(description="岗位要求及其核验明细")
    intent_status: Literal["aligned", "different", "unknown"] = Field(
        default="unknown", description="求职意向与岗位要求的匹配状态"
    )
    intent_fields: list[str] = Field(
        default_factory=list, description="已用于意向核验的字段"
    )
    feedback: list[RecommendationFeedback] = Field(
        default_factory=list, description="已提交的推荐反馈"
    )


class RecommendationWindow(ApiModel):
    """可回看的推荐窗口及展示席位。"""

    id: RecordId = Field(description="可回看的推荐窗口及展示席位的记录 ID")
    job_id: RecordId = Field(description="岗位 ID")
    title: str = Field(description="展示标题")
    items: list[RecommendationCandidate] = Field(description="当前窗口内的推荐席位")
    size: int = Field(description="窗口目标席位数")
    has_more: bool = Field(description="是否仍有更多结果可读取")
    scan_complete: bool = Field(default=False, description="是否已扫描完基础候选池")
    can_refill: bool = Field(default=False, description="当前推荐窗口能否继续补充席位")
    has_qualification_rules: bool | None = Field(
        default=None, description="是否包含需要核验的资格条件"
    )
    has_effective_criteria: bool | None = Field(
        default=None, description="当前岗位是否有生效的推荐条件"
    )
    criteria: RecommendationCriteria | None = Field(
        default=None, description="当前岗位生效的推荐条件"
    )
    facet_version: int | None = Field(
        default=None, description="本次判定采用的特征维度版本"
    )
    lexicon_version: int | None = Field(
        default=None, description="生成或核验本次结果时使用的知识库版本"
    )
    archived: bool = Field(default=False, description="是否为历史归档结果")


class PrefilterReason(ApiModel):
    """候选人预筛排除原因和数量。"""

    label: str = Field(description="面向用户展示的名称")
    count: int = Field(ge=0, description="该项预筛未通过人数，可与其他项重叠")
    first_count: int = Field(ge=0, description="按返回顺序首次未通过该项的人数")


class RecommendationFunnel(ApiModel):
    """推荐各阶段的去重人数、召回通道和耗时。"""

    funnel_version: Literal["rules-6", "rules-7"] | None = Field(
        None, description="三组六路口径，未声明时沿用旧窗口统计"
    )
    overall: FunnelSlice | None = Field(None, description="所有路合并后的全局漏斗")
    groups: list[FunnelSlice] = Field(
        default_factory=list, description="组内按人才去重的漏斗"
    )
    routes: list[FunnelSlice] = Field(
        default_factory=list, description="各业务路同一全局集合的分层人数"
    )
    condition_queries: list[ConditionQuery] = Field(
        default_factory=list, description="逐项补充检索与核实情况"
    )
    requests: list[RecallRequest] = Field(
        default_factory=list, description="基础与条件请求的实际执行状态"
    )
    coverage: MaterialCoverage | None = Field(
        None, description="已采纳材料、雇主行业和向量输入覆盖情况"
    )
    comparison_reason: str | None = Field(
        None, description="缺少关键基线时不可比较的原因"
    )
    partial_reasons: list[str] = Field(
        default_factory=list, description="部分结果中缺少的查询或判断"
    )
    base_count: int = Field(ge=0, description="本次可供筛选的人才基数")
    hard_pass_count: int = Field(ge=0, description="通过硬性条件筛选的人数")
    prefilter_reasons: list[PrefilterReason] = Field(
        default_factory=list, description="预筛原因和对应人数"
    )
    candidate_count: int = Field(ge=0, description="各召回通道合并去重后的候选人数")
    missed_signals: dict[str, int] = Field(
        default_factory=dict,
        description="未召回者按可检索的岗位、行业和工作内容线索组合去重，none 表示三项均无",
    )
    fallback_count: int = Field(ge=0, description="经兜底路径进入候选集的人数")
    qualified_count: int = Field(ge=0, description="完成资格核验后可推荐的人数")
    position_count: int = Field(ge=0, description="职位通道召回人数")
    industry_count: int = Field(ge=0, description="行业通道召回人数")
    work_count: int = Field(ge=0, description="工作内容通道召回人数")
    lexical_count: int = Field(ge=0, description="全文关键词通道召回人数")
    skill_count: int = Field(ge=0, description="标准技能通道召回人数")
    vector_count: int = Field(ge=0, description="语义向量通道召回的人数")
    vector_backend: Literal["off", "milvus"] = Field(
        default="off", description="本次语义检索使用的后端"
    )
    vector_status: Literal[
        "disabled", "no_query", "skipped", "empty", "ok", "partial", "unavailable"
    ] = Field(
        default="disabled", description="语义召回状态，包括关闭、跳过、完整或部分返回等"
    )
    vector_queries: int = Field(default=0, ge=0, description="预期发起的语义查询数")
    vector_succeeded: int = Field(default=0, ge=0, description="成功返回的语义查询数")
    vector_expansions: int = Field(
        default=0, ge=0, description="为补足近邻结果发起的扩查次数"
    )
    vector_stale_count: int = Field(
        default=0, ge=0, description="因发布版本不符而排除的人数"
    )
    vector_stop: (
        Literal["exhausted", "depth", "deadline", "partial", "stable"] | None
    ) = Field(default=None, description="停止近邻检索的原因")
    semantic_scoped: int = Field(
        default=0, ge=0, description="能定位到具体经历的语义命中人数"
    )
    semantic_verified: int = Field(
        default=0, ge=0, description="语义证据通过职业核验的人数"
    )
    business_count: int = Field(default=0, ge=0, description="业务场景通道召回人数")
    direct_industry_count: int = Field(
        default=0, ge=0, description="直接行业证据通道召回人数"
    )
    supplemental_count: int = Field(default=0, ge=0, description="专项补充召回人数")
    supplemental_qualified: int = Field(
        default=0, ge=0, description="经专项通道召回且通过资格核验的人数"
    )
    pending_skill_count: int = Field(default=0, ge=0, description="待确认的技能数")
    skill_hint_count: int = Field(default=0, ge=0, description="技能提示通道召回人数")
    skill_ready: bool = Field(default=False, description="技能召回所需数据是否就绪")
    practice_count: int = Field(default=0, ge=0, description="实践证据通道召回人数")
    practice_qualified: int = Field(
        default=0, ge=0, description="实践证据通道中符合资格的人数"
    )
    skill_hint_qualified: int = Field(
        default=0, ge=0, description="技能提示通道中通过资格核验的人数"
    )
    practice_ref_count: int = Field(
        default=0, ge=0, description="参与召回的实践证据引用数"
    )
    skill_ref_count: int = Field(
        default=0, ge=0, description="参与检索的标准技能引用数"
    )
    early_hard_count: int = Field(
        default=0, ge=0, description="预筛阶段可直接判断硬性条件的人数"
    )
    early_occupation_count: int = Field(
        default=0, ge=0, description="预筛阶段可直接核验职业相关性的人数"
    )
    rank_input_count: int = Field(default=0, ge=0, description="读取的排序输入数")
    proof_count: int = Field(default=0, ge=0, description="读取核验证据的数量")
    fact_hit_count: int = Field(default=0, ge=0, description="命中可复用事实的人数")
    early_score_count: int = Field(
        default=0, ge=0, description="提前完成排序判断的人数"
    )
    bitmap_count: int = Field(default=0, ge=0, description="通过位图路径处理的人才数")
    plan_hit_count: int = Field(default=0, ge=0, description="命中已编译核验计划的次数")
    scored_count: int = Field(default=0, ge=0, description="实际完成排序打分的人数")
    pre_channels: dict[str, int] = Field(
        default_factory=dict, description="各通道预筛后的人数"
    )
    hard_channels: dict[str, int] = Field(
        default_factory=dict, description="各召回通道通过硬性条件的人数"
    )
    occupation_channels: dict[str, int] = Field(
        default_factory=dict, description="各召回通道通过职业相关性核验的人数"
    )
    phase_ms: dict[str, float] = Field(
        default_factory=dict, description="按处理阶段统计的耗时，单位为毫秒"
    )
    search_ms: dict[str, float] = Field(
        default_factory=dict, description="检索耗时，单位为毫秒"
    )
    eligible_channels: dict[str, int] = Field(
        default_factory=dict, description="各召回通道中通过资格核验的人数"
    )
    exclusive_channels: dict[str, int] = Field(
        default_factory=dict, description="仅由相应通道召回的人数"
    )
    hard_rejected: int = Field(
        default=0, ge=0, description="因硬性条件未通过而排除的人数"
    )
    hard_reasons: dict[str, int] = Field(
        default_factory=dict,
        description="召回后未通过硬条件的去重人数，每人列出一项未通过的条件",
    )
    hard_reason_details: dict[str, dict[str, int]] = Field(
        default_factory=dict,
        description="每项未通过条件下的互斥原因人数，区分明确不符、证据不足及所在地与期望城市各自的核验结果",
    )
    occupation_rejected: int = Field(
        default=0, ge=0, description="未通过职业相关性判断的人数"
    )
    occupation_sources: dict[str, int] = Field(
        default_factory=dict,
        description="经历证据不足者按召回来源组合去重，优先记录职业通道，其次为辅助通道",
    )
    checked_count: int = Field(default=0, ge=0, description="已完成核验的数量")
    reused_count: int = Field(default=0, ge=0, description="复用已有记录的数量")
    pruned_count: int = Field(
        default=0, ge=0, description="因不影响当前排序而提前停止核验的人数"
    )
    elapsed_ms: int = Field(ge=0, description="本次处理耗时，单位为毫秒")


class LiveRecommendationPage(RecommendationWindow):
    """基于当次检索快照返回的实时推荐结果。"""

    run_id: RunId | None = Field(
        None, description="本次完整计算的批次编号，区别于当页回执"
    )
    content_rev: int | None = Field(
        None, description="实际展示完成后可确认的内容修订号"
    )
    generated_at: str | None = Field(None, description="本批生成时间，含时区")
    policy_version: int | None = Field(None, description="本批使用的岗位评分版本")
    score_policy: ScorePolicy | None = Field(
        None, description="本批次计分上限与父条件分值，仅供查看"
    )
    complete: bool | None = Field(None, description="本版所有可执行请求和判断是否成功")
    funnel: RecommendationFunnel | None = Field(
        default=None, description="从预筛、召回到资格核验的统计"
    )
    total: int = Field(ge=0, description="符合查询条件的总条数")
    page_no: int = Field(ge=1, description="页码，从 1 开始")
    page_size: int = Field(ge=1, description="每页记录数，最多 100 条")
