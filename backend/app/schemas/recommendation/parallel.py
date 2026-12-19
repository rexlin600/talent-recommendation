"""The new public workbench contract. Counts are not comparable across versions."""

from typing import Annotated, Literal

from pydantic import Field, StringConstraints

from app.schemas.common.identifiers import RecordId
from app.schemas.common.model import ApiModel
from app.schemas.job.scoring import ScoreId

RunId = Annotated[str, StringConstraints(pattern=r"^[a-f0-9]{32}$")]
Route = Literal["A1", "A2", "B2", "C2", "D1", "D2"]
QueryStatus = Literal["completed", "skipped", "failed"]
RunStatus = Literal["running", "completed", "partial", "failed", "invalid"]


class DecisionEvidence(ApiModel):
    """已核对的本人资料出处及授权展示的原文。"""

    section: str = Field(description="资料来源章节")
    scope_key: str = Field(description="同一条本人资料的稳定定位")
    source_ref: str = Field(description="简历、记录及字段的受限来源定位")
    revision: int = Field(description="已核对的来源修订")
    passage_id: str | None = Field(None, description="引用的脱敏原文片段编号")
    clause_start: int | None = Field(
        None, ge=0, description="核实原句在脱敏片段中的起始字符位置"
    )
    clause_end: int | None = Field(
        None, ge=1, description="核实原句在脱敏片段中的终止位置，不含该字符"
    )
    excerpt: str | None = Field(None, description="仅展示时按当前权限取回的脱敏短句")


class DecisionScoreItem(ApiModel):
    """一条计分条件的判定、依据与得分。"""

    requirement_id: ScoreId = Field(description="核心职责或计分父条件编号")
    label: str = Field(description="条件原句")
    tier: Literal["core", "preferred", "tag"] = Field(
        description="核心职责、优先条件或加分项"
    )
    maximum: int = Field(description="本项满分")
    earned: int = Field(description="本项实际得分")
    state: Literal["supported", "gap", "unknown", "conflict"] = Field(
        description="支持、明确不符、未知或冲突"
    )
    method: Literal["rule"] = Field(description="由程序按可核实证据判断")
    material: Literal["complete", "incomplete"] = Field(
        description="材料是否齐全，与业务结论分别记录"
    )
    key_group: int = Field(
        0, description="正数为重点组号，0 表示普通计分项。均不控制资格放行"
    )
    reason: str = Field(description="本人条件的核实依据")
    evidence_refs: list[DecisionEvidence] = Field(
        description="经授权、来源和同一记录核验的依据"
    )


class DecisionScore(ApiModel):
    """同一批次下按本岗分值折算的完整得分。"""

    status: Literal["eligible", "review", "mismatch", "incomplete"] = Field(
        description="职责证据摘要。支持、待核实、有反证或材料缺件均参与排序"
    )
    label: str = Field(description="关键工作核实摘要")
    supported_duties: int = Field(0, description="有完整证据且实际计分的核心职责数")
    supporting_records: int = Field(0, description="支持已计分核心职责的不同经历记录数")
    contrary_points: int = Field(0, description="有明确反证的核心职责分值，不重复扣分")
    pending_points: int = Field(description="未知或冲突项的待核分数")
    incomplete_points: int = Field(description="材料缺件而暂不可核的分数")
    match_maximum: int = Field(description="本岗位匹配度满分")
    match_earned: float = Field(description="已核实的核心职责得分小计")
    preferred_earned: int = Field(description="优先条件得分小计")
    bonus_earned: int = Field(description="加分项得分小计")
    total: float = Field(description="三部分之和，满分一百")
    qualification: Literal["confirmed", "allowed_unknown"] = Field(
        description="已确认放行或有待核资格"
    )
    evidence_refs: list[DecisionEvidence] = Field(
        description="核心工作判断所用的本人材料"
    )
    items: list[DecisionScoreItem] = Field(
        description="核心职责、优先条件和加分项的逐条核实结果"
    )


class RouteHit(ApiModel):
    """候选人在同批召回中命中的一条具体检索来源。"""

    route_id: Route = Field(description="命中的业务召回路")
    query_id: str = Field(description="本批基础或补充查询编号")
    requirement_ids: list[RecordId] = Field(description="同次查询所关联的父条件编号")
    rank: int = Field(description="在原始子查询中的名次")
    route_rank: int = Field(
        description="本路内按人合并后的名次，每人每路最多占一个名额"
    )
    score: float | None = Field(
        None, description="该检索请求的相关度或余弦相似度，不参与百分制计分"
    )
    scope_keys: list[str] = Field(description="本路命中的经历范围")
    passage_ids: list[str] = Field(description="本路命中的已采纳资料片段")


class FunnelSlice(ApiModel):
    """全批、一个分组或一条召回路的逐层去重计数。"""

    id: str = Field(description="整体、组或业务路标识")
    name: str = Field(description="分组或业务路名称")
    status: Literal["completed", "partial", "skipped", "failed"] = Field(
        description="实际检索完成度"
    )
    reason: str | None = Field(None, description="未执行或失败的原因")
    hits: int = Field(description="分路有效命中次数，同一路内已按人去重")
    distinct: int = Field(description="合并去重人数")
    overlaps: int = Field(description="同时由其他路或组召回的人数")
    exclusive: int = Field(description="仅由本路或本组找到的人数")
    confirmed: int = Field(description="五类资格有依据或不限，确认通过人数")
    allowed_unknown: int = Field(description="按明确规则允许继续但仍有待核资格的人数")
    qualified: int = Field(description="硬条件复核通过人数，包含允许继续的待核人数")
    conflict: int = Field(description="有证据证明存在资格冲突的人数")
    insufficient: int = Field(description="缺少必要资格依据未放行人数")
    invalid: int = Field(description="检索后失效或资料无法核对人数")
    verified: int = Field(0, description="通过资格且完成计分的人数，含零分")
    reserve: int = Field(0, description="已计分、未进入前 200 名的人数")
    supported_core: int = Field(0, description="至少一项核心职责有据且获得分值")
    single_core: int = Field(0, description="恰有一项核心职责得分，属于有据人数的子集")
    unproven_core: int = Field(0, description="已计分且无核实得分的核心职责")
    zero_score: int = Field(0, description="综合得分为零的人数，仍参与排序")
    exclusive_selected: int | None = Field(
        None, description="独有入选人数，检索不完整时不报告"
    )
    decision_pass: int = Field(
        description="重点组有依据人数，没设组时统计有职责依据人数"
    )
    mismatch: int = Field(description="重点组有明确反证人数")
    missing_core: int = Field(description="重点职责待核实人数")
    incomplete: int = Field(0, description="重点职责材料缺件人数")
    failed: int = Field(description="技术核实失败人数")
    unfinished: int = Field(description="预算内未完成判断人数")
    recommended: int = Field(description="进入全局最终展示范围的人数")
    base_count: int = Field(description="基础查询命中人数")
    extra_count: int = Field(description="补充查询命中人数，包含重叠")
    added_count: int | None = Field(
        None, description="本范围补充查询扣除同范围基础命中的人数，不可比较时为空"
    )
    global_added: int | None = Field(
        None, description="本范围内扣除六路全部基础命中的人数"
    )
    final_added: int | None = Field(
        None, description="本范围整体新增中进入全局展示范围的人数"
    )


class RecallBoundary(ApiModel):
    """各子查询在第 200 名的截断情况。"""

    last: float | None = Field(None, description="第 200 名路内分")
    following: float | None = Field(None, description="第 201 名路内分")
    tied: bool | None = Field(None, description="可观测时两侧是否同分")
    status: Literal["observed", "exhausted", "depth_limit", "unknown"] = Field(
        description="边界可见、已穷尽、受深度限制或未知"
    )


class RecallRequest(ApiModel):
    """一次独立请求的状态、额度、读取进度与结果。"""

    query_id: str = Field(description="独立检索请求编号")
    route_id: Route = Field(description="执行此请求的业务路")
    requirement_ids: list[RecordId] = Field(description="被合并到此请求的条件编号")
    kind: Literal["base", "condition"] = Field(description="基础查询或独立补充查询")
    status: QueryStatus = Field(description="完成、跳过或失败")
    reason: str | None = Field(None, description="未成功完成的原因")
    limit: int = Field(description="本请求最多返回的人数")
    depth: int = Field(description="实际读取的文档或向量行数")
    total: int | None = Field(None, description="ES 报告的命中数或下界")
    relation: Literal["eq", "gte"] | None = Field(None, description="精确值或下界")
    elapsed_ms: int | None = Field(
        None, description="ES 分查询 took 或语义检索及回查的耗时毫秒"
    )
    unbound: int | None = Field(
        None, description="语义检索最深一批中无法核验归属、来源或资格的经历行"
    )
    distinct_people: int | None = Field(
        None, description="截断前本次读取中可核对的不同人才数量"
    )
    boundary: RecallBoundary | None = Field(None, description="路内截断及同分情况")
    material_count: int | None = Field(
        None,
        ge=0,
        description="同一过滤范围内有相应可比属性的人数，未按属性查询或统计不可用时为空",
    )
    truncated: bool = Field(description="是否达到请求或路内上限")
    hit_count: int | None = Field(
        None, description="请求有效命中人数，未执行或失败时没有数值"
    )


class ConditionQuery(ApiModel):
    """单个条件在某条召回路中的覆盖、独立贡献与核实结果。"""

    requirement_id: RecordId = Field(description="岗位条件编号")
    label: str = Field(description="岗位条件名称")
    route_id: Route | None = Field(None, description="参与的补充检索路，仅核实时为空")
    query_id: str | None = Field(None, description="对应的实际请求编号")
    status: QueryStatus = Field(description="执行状态")
    reason: str | None = Field(None, description="未执行、仅核实或失败说明")
    hits: int | None = Field(None, description="本路用该条件实际带回的人数")
    overlap: int | None = Field(None, description="与六路基础查询重叠人数")
    added_count: int | None = Field(None, description="相对本路基础命中的新增人数")
    global_added: int | None = Field(
        None, description="扣除全部基础命中的人数，不能按条件相加"
    )
    supported: int | None = Field(
        None, description="本次查询命中后已核实满足该条件的人数"
    )
    unknown: int | None = Field(None, description="该条件核实证据不足的人数")
    final_added: int | None = Field(
        None, description="实际进入全局展示范围的整体新增人数"
    )


class MaterialCoverage(ApiModel):
    """当前可查范围内资料章节和确定性证据的覆盖情况。"""

    scope: int = Field(description="本次同口径过滤后可查询的资料人数，仅用于掌握覆盖")
    sections: dict[str, int] = Field(description="各章节有可用正文的人数，不能直接相加")
    confirmed_facts: int = Field(description="已发布通用事实覆盖人数")
    employer_industry: int = Field(description="有雇主行业码的任职资料人数")
    employer_industry_hint: int | None = Field(
        None,
        description="有雇主行业检索线索的人数，可能与已归一人数重叠，不用于核实或评分",
    )
    vector_inputs: int = Field(description="具有可编码经历的人数，不等于向量库行数")


class RunProgress(ApiModel):
    """本次计算批次的状态、人数进度与时间。"""

    run_id: RunId = Field(description="当前计算或失败批次的编号")
    status: RunStatus = Field(description="运行中、完成、部分完成、失败或失效")
    stage: str = Field(description="本次计算所处阶段或失败说明")
    completed: int = Field(ge=0, description="已处理的去重人数")
    total: int = Field(ge=0, description="待处理的去重人数")
    started_at: str = Field(description="批次开始时间，包含时区")
    finished_at: str | None = Field(None, description="批次结束时间，包含时区")
    reused: int = Field(0, description="本批复用判断的人数")
