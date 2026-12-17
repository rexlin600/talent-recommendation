"""Management requests only accept directory keys from the public catalog."""

from typing import Annotated, Literal
from uuid import UUID

from pydantic import Field, StringConstraints, model_validator

from app.schemas.common.identifiers import RecordId
from app.schemas.common.model import ApiModel, Reason, RequiredName
from app.schemas.common.request import PageRequest
from app.schemas.knowledge.mapping import (
    CatalogName,
    MappingSubject,
    NewTerm,
    OperationsCatalogFilter,
    ReviewStatus,
    ShortText,
)
from app.schemas.knowledge.skill_candidates import SkillKind


class DirectoryQuery(PageRequest, ApiModel):
    """标准词目录的查询条件。"""

    catalog: CatalogName | None = Field(
        default=None, description="业务所属的标准词库类别"
    )
    skill_kind: SkillKind | None = Field(
        default=None,
        description="技能类别，仅用于技能库，可选专业技能、工具、方法、经验或条件术语",
    )
    language_kind: str | None = Field(default=None, min_length=1, max_length=32, description="按语种精确筛选，仅用于语言库")
    language_tag: Literal["大语种", "小语种", "方言", "标准语"] | None = Field(
        default=None, description="按任一语种标签筛选，仅适用于语言词库"
    )
    language_usage: Literal["major", "small"] | None = Field(
        default=None, description="招聘分组：大语种或小语种，仅语言库"
    )
    language_scope: Literal["dialect", "regional", "lookup"] | None = Field(
        default=None, description="词条范围：方言、地区语言或检索用称谓，仅语言库"
    )
    reference: ShortText | None = Field(
        default=None, description="精确定位词条，只在指定词库内匹配外部引用"
    )
    evidence: Literal["present", "missing"] | None = Field(
        default=None, description="当前业务来源是否具有非空原文，只用于待确认词条"
    )
    parent_code: ShortText | None = Field(
        default=None, description="仅查询指定词库中直接从属于此编码的词条"
    )
    q: ShortText | None = Field(
        default=None, description="按当前目录支持的字段执行关键词检索"
    )
    state: Literal["1", "2", "3"] | None = Field(
        default=None, description="筛选词条状态，1 启用、2 停用、3 待确认"
    )
    origin: Literal["1", "2", "3", "4"] | None = Field(
        default=None,
        description="筛选词条来源，1 公开标准、2 模型生成、3 业务抽取、4 人工维护",
    )
    source: str | None = Field(
        default=None,
        pattern=r"^(?:[1-3][0-9]|4[0-4]|100)$",
        description="职位或行业来源；10–44 为招聘渠道，100 为其他",
    )
    unused: bool = Field(default=False, description="是否仅查询尚未被业务引用的词条")


CandidateBulkAction = Literal["approve", "reject", "enable", "disable"]
CANDIDATE_ACTION_STATE = {"approve": 3, "reject": 3, "merge": 3, "enable": 2, "disable": 1}


class CandidateBatchFilters(ApiModel):
    """当前目录已应用的筛选条件，不含分页。"""

    parent_code: ShortText | None = Field(None, description="按上级标准词编码过滤")
    skill_kind: SkillKind | None = Field(None, description="技能分类")
    language_kind: str | None = Field(default=None, min_length=1, max_length=32, description="语言所属分类")
    language_tag: Literal["大语种", "小语种", "方言", "标准语"] | None = Field(None, description="语言标签")
    language_usage: Literal["major", "small"] | None = Field(None, description="语言常用范围")
    language_scope: Literal["dialect", "regional", "lookup"] | None = Field(None, description="方言、地区或检索范围")
    q: ShortText | None = Field(None, description="当前词条检索词")
    origin: Literal[1, 2, 3, 4] | None = Field(None, description="词条来源类别")
    reference: ShortText | None = Field(None, description="标准目录词条引用")
    evidence: Literal["present", "missing"] | None = Field(None, description="是否已有来源证据")
    source: Annotated[int, Field(ge=10, le=44)] | Literal[100] | None = Field(None, description="指定来源或来源组合编号")
    unused: bool = Field(False, description="是否仅限未使用的词条")


class CandidateBatchPreview(ApiModel):
    """冻结单一词库、指定状态与当前筛选条件下的词条。"""

    catalog: CatalogName = Field(description="批量操作的词库")
    action: CandidateBulkAction = Field(description="拟执行的批量操作")
    # Omitted only for backward compatibility with the original reject-only API.
    state: Literal[1, 2, 3] | None = Field(None, description="当前词条状态")
    filters: CandidateBatchFilters = Field(default_factory=CandidateBatchFilters, description="生成预览时的目录筛选条件")

    @model_validator(mode="after")
    def _matching_state(self):
        if self.state != CANDIDATE_ACTION_STATE[self.action] and not (
            self.state is None and self.action == "reject"
        ):
            raise ValueError("全量操作与当前视图状态不匹配")
        return self

    def directory_query(self) -> DirectoryQuery:
        filters = self.filters.model_dump(exclude_none=True)
        for key in ("origin", "source"):
            if key in filters:
                filters[key] = str(filters[key])
        return DirectoryQuery(catalog=self.catalog, state=str(self.state or 3), **filters)


class CandidateBatchPreviewResult(ApiModel):
    """全量批次的范围、数量与确认令牌。"""

    total: int = Field(description="已冻结的词条总数")
    token: UUID = Field(description="确认本次预览时使用的令牌")


class CandidateBatchDecision(ApiModel):
    """提交明确选中的词条审核或启停，或确认冻结的单库全量预览。"""

    catalog: CatalogName = Field(description="批量操作的词库")
    action: Literal["approve", "reject", "merge", "enable", "disable"] = Field(description="确认执行的审核或启停操作")
    references: list[ShortText] | None = Field(default=None, min_length=1, max_length=100, description="明确选中的词条引用列表")
    token: UUID | None = Field(None, description="全量操作对应的预览令牌")
    revisions: dict[ShortText, Annotated[int, Field(ge=0)]] = Field(
        default_factory=dict, max_length=100, description="逐条校验所选词条的版本")
    target_reference: ShortText | None = Field(None, description="合并操作的目标词条引用")

    @model_validator(mode="after")
    def _scope(self):
        if bool(self.token) == bool(self.references):
            raise ValueError("请选择明确的词条，或使用全量预览令牌")
        if self.token and (self.action == "merge" or self.revisions):
            raise ValueError("全量操作只需提交预览令牌，不支持合并")
        if self.action == "merge":
            if not self.target_reference or len(self.references or []) != 1:
                raise ValueError("合并须明确选择一个候选和一个目标")
        elif self.target_reference:
            raise ValueError("仅合并可指定目标词条")
        selected = set(self.references or ())
        if set(self.revisions) - selected:
            raise ValueError("词条版本必须对应本次选择")
        if self.action in ("enable", "disable") and set(self.revisions) != selected:
            raise ValueError("启停操作需提供每条选中词条的修订号")
        return self


class SourcesQuery(PageRequest, OperationsCatalogFilter):
    """标准词引用来源的筛选和分组条件。"""

    reference: ShortText | None = Field(
        default=None, description="标准词标识，根据词库使用编码或记录 ID"
    )
    occurrence_id: RecordId | None = Field(default=None, description="精确定位业务来源")
    candidate_reference: str | None = Field(
        default=None, pattern=r"^SK[A-Z0-9]{10}$", description="查看某个技能候选的当前画像来源"
    )
    subject_type: MappingSubject | None = Field(
        default=None, description="来源所属业务域，包括简历、人才和岗位"
    )
    subject_id: str | None = Field(
        default=None, pattern=r"^[1-9][0-9]{0,18}$", description="对应业务主体的 ID"
    )
    q: ShortText | None = Field(
        default=None, description="按当前目录支持的字段执行关键词检索"
    )
    status: ReviewStatus | None = Field(
        default=None,
        description="原词审核状态，区分待处理、人工核对、暂缓、忽略和已映射",
    )
    method: Literal["judge", "direct"] | None = Field(
        default=None,
        description="按归一方式筛选：judge 为模型判定，direct 为名称、别名和规则直接命中",
    )
    issue: ShortText | None = Field(default=None, description="需要审核的问题类别")
    sense: ShortText | None = Field(
        default=None, description="原词在当前语境中的词义标识"
    )
    grouped: bool = Field(default=False, description="是否按同类来源分组返回")
    group_members: bool = Field(
        default=False, description="仅列出可操作的整组来源；必须指定目录与词义"
    )

    term_summary: bool = Field(
        default=False, description="按词库、原词及实际归一目标汇总，不展开业务来源"
    )


class ChangeTerm(ApiModel):
    """带并发校验的词条编辑、启停或合并请求。"""

    request_key: UUID = Field(description="本次操作的幂等键，重试同一请求时保持不变")
    catalog: CatalogName = Field(description="业务所属的标准词库类别")
    reference: ShortText = Field(description="标准词标识，根据词库使用编码或记录 ID")
    revision: int = Field(ge=0, description="当前记录修订号，更新时需校验")
    version: int = Field(ge=1, description="知识库当前全局版本号，区别于单条修订号")
    action: Literal["edit", "enable", "disable", "merge"] = Field(
        description="选择编辑、启用、停用或合并词条"
    )
    label: RequiredName | None = Field(default=None, description="面向用户展示的名称")
    description: (
        Annotated[str, StringConstraints(strip_whitespace=True, max_length=512)] | None
    ) = Field(default=None, description="词条描述，空串清空，不传则保留")
    language_tag: Literal["大语种", "小语种", "方言", "标准语"] | None = Field(
        default=None, description="单选语种标签"
    )
    language_tags: list[str] | None = Field(default=None, min_length=1, max_length=1, description="每条词只保存一个语种标签")
    aliases: list[RequiredName] | None = Field(
        default=None, max_length=256, description="别名"
    )
    attributes: dict[str, str | int | None] = Field(
        default_factory=dict, description="编辑时修改的业务属性，空值清除可选属性，未传的属性保持原值"
    )
    relations: dict[str, list[ShortText]] = Field(
        default_factory=dict, description="关系字段及对应的标准词引用"
    )
    reason: Reason = Field(description="审核决定或处理结果的依据")


class CreateEntry(ApiModel):
    """在选定目录中创建标准词。"""

    request_key: UUID = Field(description="本次操作的幂等键，重试同一请求时保持不变")
    catalog: CatalogName = Field(description="业务所属的标准词库类别")
    term: NewTerm = Field(description="条件子项或标准词明细")
    aliases: list[RequiredName] = Field(
        default_factory=list, max_length=256, description="同时登记的词条别名"
    )
    attributes: dict[str, str | int] = Field(
        default_factory=dict, description="按词库填写的业务属性，键使用数据库字段名"
    )
    relations: dict[str, list[ShortText]] = Field(
        default_factory=dict, description="按词库填写的关联标准词引用"
    )
    reason: Reason = Field(description="审核决定或处理结果的依据")


class PairQuery(PageRequest, ApiModel):
    """待审词对的筛选条件。"""

    catalog: CatalogName | None = Field(
        default=None, description="业务所属的标准词库类别"
    )


class ResolvePair(ApiModel):
    """保留、关联或合并一对标准词的决定。"""

    request_key: UUID = Field(description="本次操作的幂等键，重试同一请求时保持不变")
    id: str = Field(pattern=r"^[1-9][0-9]{0,18}$", description="待审核的词对记录 ID")
    action: Literal["keep", "related", "merge"] = Field(
        description="选择分别保留、建立关联或合并"
    )
    reverse: bool = Field(default=False, description="是否对调关系的源词和目标词")
    reason: Reason = Field(description="审核决定或处理结果的依据")
