"""知识库运营接口的响应模型。目录行只返回摘要，详情另带历史与全库版本。"""

from typing import Literal

from pydantic import ConfigDict, Field, JsonValue

from app.schemas.common.model import ApiModel
from app.schemas.knowledge.mapping import (
    CatalogName,
    MappingSubject,
    ReviewStatus,
    StandardTerm,
)


class GovernanceCount(ApiModel):
    """单个审核状态下的来源统计。"""

    terms: int = Field(description="各词库内去重后的原词数量之和")
    occurrences: int = Field(description="当前有效的来源记录数")
    automatic: int = Field(description="其中已有自动处理版本的来源数")


class GovernanceCatalog(ApiModel):
    """单类词库的处理进度。"""

    catalog: CatalogName = Field(description="业务所属的标准词库类别")
    pending: int = Field(description="待处理的不同原词数")
    manual: int = Field(description="待人工核对的不同原词数")
    mapped: int = Field(description="已自动绑定标准词的来源数")
    ignored: int = Field(description="已自动忽略的来源数")
    source_counts: dict[str, int] = Field(
        description="该词库按处理状态统计的有效来源数，包含 Judge 和直接归一子集"
    )


class GovernanceOverview(ApiModel):
    """知识库运营总览，按当前业务来源统计。"""

    judge_mapped_occurrences: int = Field(description="Judge 已归一的当前有效来源数")
    direct_mapped_occurrences: int = Field(
        description="名称、别名或规则直接归一的当前有效来源数"
    )
    manual_skills: int = Field(description="待人工审核的去重技能数")
    mode: Literal["off", "shadow", "live"] = Field(
        description="运行模式，分别表示关闭、影子运行和正式执行"
    )
    version: int = Field(description="知识库当前全局版本号，区别于单条修订号")
    model: bool = Field(description="模型审核已开启且已配置访问凭据")
    status: dict[str, GovernanceCount] = Field(description="按审核状态分组的来源统计")
    catalogs: list[GovernanceCatalog] = Field(
        description="按人工和待处理数量降序排列的词库进度"
    )


class TermRelation(ApiModel):
    """某个关系字段指向的标准词。"""

    catalog: CatalogName = Field(description="业务所属的标准词库类别")
    refs: list[str | int] = Field(description="按原始顺序返回的目标引用")
    labels: list[str | int] | None = Field(
        None, description="与引用逐项对齐的名称，找不到名称时返回原引用"
    )


class RelationRule(ApiModel):
    """标准词关系的适用范围，保留词库特有的扩展属性。"""

    model_config = ConfigDict(extra="allow")
    relation: str = Field(description="标准概念或职业事实之间的关系")
    catalog: CatalogName = Field(description="业务所属的标准词库类别")
    ref: str | int = Field(description="关系指向的标准词引用")
    label: str | int | None = Field(None, description="关系目标的可读名称")
    origin: str | None = Field(default=None, description="关系规则的来源标记")
    enabled: bool | None = Field(
        default=None, description="是否启用此关系，省略时按启用处理"
    )
    gate: bool | None = Field(None, description="该关系是否可作为资格门槛依据")
    uses: list[str] | None = Field(None, description="使用此关系的业务场景")


class TermHistory(ApiModel):
    """标准词最近一次审核或维护操作。"""

    action: str = Field(description="本次操作的动作类型")
    at: str = Field(description="操作时间，精确到秒")
    by: str = Field(description="操作人标识")
    method: str = Field(description="决策或识别所采用的方式")
    reason: str | None = Field(description="审核决定或处理结果的依据")
    scope: str = Field(description="决定的作用范围")


class DirectoryEntry(ApiModel):
    """标准词目录行，包含常用属性和当前引用情况。"""

    catalog: CatalogName = Field(description="业务所属的标准词库类别")
    reference: str = Field(description="标准词标识，根据词库使用编码或记录 ID")
    label: str = Field(description="面向用户展示的名称")
    aliases: list[str] = Field(description="别名")
    fields: dict[str, str | int | float | list[str | int]] = Field(
        description="当前词库的扩展属性，以业务字段名为键，空值省略"
    )
    relations: dict[str, TermRelation] = Field(description="以关系字段名为键的目标词条")
    child_count: int | None = Field(
        default=None,
        description="列表中有下级时返回未删除的直接下级总数，不受当前筛选影响",
    )
    state: int = Field(description="词条状态，1 启用、2 停用、3 待确认")
    origin: int = Field(
        description="来源，1 公开标准、2 模型生成、3 业务抽取、4 人工维护"
    )
    revision: int = Field(description="单条词的修订号，提交编辑时原样传回")
    updated_at: str = Field(description="最近修改时间")
    counts: dict[str, int] = Field(description="按来源主体类型统计的当前引用次数")
    rules: list[RelationRule] = Field(description="关系的适用范围和判定规则")


class DirectoryDetail(DirectoryEntry):
    """标准词详情与并发校验所需版本，操作记录独立查询。"""

    version: int = Field(description="知识库当前全局版本号，区别于单条修订号")


class DirectoryResult(ApiModel):
    """词条目录分页结果及各词库规模。"""

    total: int = Field(description="符合查询条件的总条数")
    items: list[DirectoryEntry] = Field(alias="list", description="当前结果包含的明细")
    catalogs: dict[str, int] = Field(description="各词库符合当前状态且未删除的条目数量，不受当前词库、搜索或分页影响")
    state_counts: dict[str, int] = Field(
        description="在当前目录和其他筛选条件下，忽略状态筛选和分页的各状态词条数"
    )
    skill_kind_counts: dict[str, int] | None = Field(
        default=None, description="仅技能库返回。按类别统计符合其他筛选条件的词条数"
    )

    language_kinds: list[str] | None = Field(default=None, description="语言库可选语种，不受分页及筛选影响")


class SourceCandidate(StandardTerm):
    """待审核候选及当前词库的展示信息，不代表已绑定。"""

    aliases: list[str] = Field(default_factory=list, description="候选标准词当前的别名")


class SourceSuggestion(ApiModel):
    """业务原词的审核建议，供人工复核。"""

    model_config = ConfigDict(extra="allow")
    candidates: list[SourceCandidate] = Field(description="可选的标准词引用与名称")
    action: str | None = Field(default=None, description="建议的审核处理动作")


class AutomaticReviewSummary(ApiModel):
    """当前分页项关联的同类处理回执。"""

    code: Literal[
        "not_recorded", "protected", "request_http", "request_timeout",
        "request_transport", "processing_error", "no_decision", "deferred", "write_conflict",
    ] = Field(description="自动审核处理状态")
    count: int = Field(description="本组处理记录数")
    http_status: int | None = Field(None, description="下游接口响应状态码")
    attempted_at: str | None = Field(None, description="最近一次尝试时间")
    retry_at: str | None = Field(None, description="下次重试时间")


class DirectorySource(ApiModel):
    """业务中的一处原词或同组来源的代表项。"""

    id: str = Field(description="当前业务对象的记录 ID")
    subject_type: MappingSubject = Field(
        description="来源所属业务域，包括简历、人才和岗位"
    )
    subject_id: str = Field(description="对应业务主体的 ID")
    owner: str | None = Field(description="业务主体的展示名称")
    confirmed: bool = Field(description="来源档案是否已经确认")
    term_key: str = Field(description="原词规范化键，用于分组和检索")
    field: str = Field(description="来源字段名或字段路径")
    path: str = Field(description="对应字段在业务档案中的路径")
    original: str = Field(description="脱敏原词")
    context: str | None = Field(description="来源字段的脱敏上下文")
    catalog: CatalogName = Field(description="业务所属的标准词库类别")
    reference: str | None = Field(description="标准词标识，根据词库使用编码或记录 ID")
    label: str | None = Field(description="面向用户展示的名称")
    target_table: str | None = Field(None, description="正式词条所在的知识库表")
    target_name: str | None = Field(None, description="决策时的标准词条名称快照")
    decision_action: str | None = Field(
        None, description="新增、绑定现有或忽略的最终动作"
    )
    published_alias: bool = Field(False, description="是否在绑定时同时发布正式别名")
    aliases: list[str] = Field(
        default_factory=list, description="已绑定标准词当前的别名"
    )
    term_origin: int | None = Field(
        default=None,
        description="标准词来源：1 公开标准、2 模型生成、3 业务抽取、4 人工维护",
    )
    source_counts: dict[MappingSubject, int] = Field(
        default_factory=dict, description="当前范围内按业务来源类型统计的出现次数"
    )
    method: str | None = Field(
        description="匹配或审核方式，尚未映射且无审核记录时可为空"
    )
    status: ReviewStatus = Field(
        description="原词审核状态，区分待处理、人工核对、暂缓、忽略和已映射"
    )
    issue: str | None = Field(description="需要审核的问题类别")
    sense: str = Field(
        description="原词在当前语境中的分组标识，历史数据缺失时以来源 ID 区分"
    )
    count: int = Field(description="分组查询时的组内来源数，未分组时为 1")
    group_count: int | None = Field(
        default=None, description="当前完整词义组中可操作的来源数"
    )
    group_token: str | None = Field(
        default=None, description="用于并发校验的完整词义组令牌"
    )
    suggestion: SourceSuggestion | None = Field(description="供人工审核参考的建议")
    reason: str | None = Field(description="审核决定或处理结果的依据")
    automatic_review: list[AutomaticReviewSummary] | None = Field(
        default=None, description="待自动处理列表的脱敏审核回执，按结果归类"
    )
    qualifiers: list[str] = Field(
        description="词条适用限定，如学历层次、技能类型或发证机构"
    )
    auto_revision: str | None = Field(
        description="自动审核记录的版本，未自动处理时为空"
    )
    revision: int = Field(description="当前记录修订号，更新时需校验")
    updated_at: str = Field(description="最近修改时间")
    source_version: str | None = Field(
        default=None, description="画像技能来源的当前发布版本；仅显式逐来源操作使用"
    )


class DirectorySources(ApiModel):
    """来源记录分页，计数口径与分组开关一致。"""

    total: int = Field(description="符合查询条件的总条数")
    items: list[DirectorySource] = Field(alias="list", description="当前结果包含的明细")


class CreatedTerm(ApiModel):
    """新建标准词的回执。"""

    reference: str = Field(description="标准词标识，根据词库使用编码或记录 ID")
    version: int = Field(description="知识库当前全局版本号，区别于单条修订号")


class ChangedTerm(ApiModel):
    """标准词变更的前后值和提交后的全库版本。"""

    source: str = Field(description="本次维护的词条引用")
    before: dict[str, JsonValue] = Field(description="变更字段的原值")
    after: dict[str, JsonValue] = Field(description="变更字段的新值")
    version: int = Field(description="知识库当前全局版本号，区别于单条修订号")


class PairSide(ApiModel):
    """待辨析的单个标准词及生成候选时的版本。"""

    reference: str = Field(description="标准词标识，根据词库使用编码或记录 ID")
    label: str = Field(description="面向用户展示的名称")
    revision: int = Field(description="当前记录修订号，更新时需校验")
    qualifier: str | int | None = Field(description="区分同名标准词的限定值")
    parent: str | None = Field(description="上级标准词编码，无层级时为空")


class TermPair(ApiModel):
    """同一目录内需要判别关系的两个标准词。"""

    catalog: CatalogName = Field(description="业务所属的标准词库类别")
    left: PairSide = Field(description="默认的关系发起词")
    right: PairSide = Field(description="默认的关系目标词")


class PendingPair(TermPair):
    """尚未解决且两侧版本仍然有效的待审词对。"""

    id: str = Field(description="当前业务对象的记录 ID")
    reason: str = Field(description="审核决定或处理结果的依据")


class PendingPairs(ApiModel):
    """当前待审词对分页。"""

    total: int = Field(description="符合查询条件的总条数")
    items: list[PendingPair] = Field(alias="list", description="当前结果包含的明细")


class PairReceipt(ApiModel):
    """词对审核结果，仅发生词条变更时返回差异和版本。"""

    pair: TermPair = Field(description="应用本次审核决定的两个标准词及其版本")
    source: str = Field(description="按审核方向确定的源词引用")
    resolved: str = Field(description="本次解决的待审记录 ID")
    before: dict[str, JsonValue] | None = Field(None, description="关系变更前的字段值")
    after: dict[str, JsonValue] | None = Field(None, description="关系变更后的字段值")
    version: int | None = Field(
        default=None, description="知识库当前全局版本号，区别于单条修订号"
    )
