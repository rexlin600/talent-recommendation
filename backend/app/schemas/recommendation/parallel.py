"""The new public workbench contract. Counts are not comparable across versions."""

from typing import Annotated, Literal

from pydantic import Field, StringConstraints

from app.schemas.common.identifiers import RecordId
from app.schemas.common.model import ApiModel

RunId = Annotated[str, StringConstraints(pattern=r"^[a-f0-9]{32}$")]
Route = Literal["A1", "A2", "B1", "B2", "C1", "C2", "D1", "D2"]
QueryStatus = Literal["completed", "skipped", "failed"]
RunStatus = Literal["running", "completed", "partial", "failed", "invalid"]


class DecisionEvidence(ApiModel):
    """已核对的本人资料出处及授权展示的原文。"""

    section: str = Field(description="资料来源章节")
    scope_key: str = Field(description="同一条本人资料的稳定定位")
    source_ref: str = Field(description="简历、记录及字段的受限来源定位")
    revision: int = Field(description="已核对的来源修订")
    passage_id: str | None = Field(None, description="引用的脱敏原文片段编号")
    excerpt: str | None = Field(None, description="仅展示时按当前权限取回的脱敏短句")


class DecisionScoreItem(ApiModel):
    """一条计分条件的判定、依据与得分。"""

    requirement_id: RecordId = Field(description="本版画像计分父条件编号")
    label: str = Field(description="条件原句")
    tier: Literal["preferred", "tag"] = Field(description="优先条件或加分项")
    maximum: int = Field(description="本项满分")
    earned: int = Field(description="本项实际得分")
    state: Literal["supported", "gap", "unknown"] = Field(
        description="满足、不满足或证据不足"
    )
    method: Literal["rule", "model"] = Field(description="由程序核定或模型依据原文判断")
    reason: str = Field(description="本人条件的核实依据")
    evidence_refs: list[DecisionEvidence] = Field(
        description="经授权、来源和同一记录核验的依据"
    )


class DecisionScore(ApiModel):
    """同一批次下按本岗分值折算的完整得分。"""

    grade: Literal["full", "high", "partial", "weak"] = Field(
        description="岗位核心工作匹配等级"
    )
    label: str = Field(description="岗位匹配等级的中文名称")
    percent: int = Field(description="等级换算百分数")
    match_maximum: int = Field(description="本岗位匹配度满分")
    match_earned: float = Field(description="岗位匹配度满分乘以等级比例")
    preferred_earned: int = Field(description="优先条件得分小计")
    bonus_earned: int = Field(description="加分项得分小计")
    total: float = Field(description="三部分之和，满分一百")
    qualification: Literal["confirmed", "allowed_unknown"] = Field(
        description="已确认放行或有待核资格"
    )
    evidence_refs: list[DecisionEvidence] = Field(
        description="核心工作判断所用的本人材料"
    )
    items: list[DecisionScoreItem] = Field(description="逐条核实的优先条件和加分项")


class RouteHit(ApiModel):
    """候选人在同批召回中命中的一条具体检索来源。"""

    route_id: Route = Field(description="命中的业务召回路")
    query_id: str = Field(description="本批基础或补充查询编号")
    requirement_ids: list[RecordId] = Field(description="同次查询所关联的父条件编号")
    rank: int = Field(description="在原始子查询中的名次")
    route_rank: int = Field(
        description="本路内按人合并后的名次，每人每路只参与一次同分判断"
    )
    score: float | None = Field(
        None, description="该检索请求的相关度或余弦相似度，不参与百分制计分"
    )
    scope_keys: list[str] = Field(description="本路命中的经历范围")
    passage_ids: list[str] = Field(description="本路命中的已采纳资料片段")


class FunnelSlice(ApiModel):
    """全批、一个分组或一条召回路的五层计数。"""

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
    decision_pass: int = Field(description="有可推荐等级且逐项判断完整人数")
    mismatch: int = Field(description="岗位不匹配人数")
    missing_core: int = Field(description="缺少核心工作证据人数")
    failed: int = Field(description="模型或核实技术失败人数")
    unfinished: int = Field(description="预算内未完成判断人数")
    recommended: int = Field(description="进入全局最终展示范围的人数")
    base_count: int = Field(description="基础查询命中人数")
    extra_count: int = Field(description="补充查询命中人数，包含重叠")
    added_count: int | None = Field(
        None, description="本范围补充查询扣除同范围基础命中的人数，不可比较时为空"
    )
    global_added: int | None = Field(
        None, description="本范围内扣除八路全部基础命中的人数"
    )
    final_added: int | None = Field(
        None, description="本范围整体新增中进入全局展示范围的人数"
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
    overlap: int | None = Field(None, description="与八路基础查询重叠人数")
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
