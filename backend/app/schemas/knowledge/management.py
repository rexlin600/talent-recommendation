"""Management requests only accept directory keys from the public catalog."""

from typing import Annotated, Literal
from uuid import UUID

from pydantic import Field, StringConstraints

from app.schemas.common.model import ApiModel, Reason, RequiredName
from app.schemas.common.request import PageRequest
from app.schemas.knowledge.mapping import (
    CatalogName,
    MappingSubject,
    NewTerm,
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


class SourcesQuery(PageRequest, ApiModel):
    """标准词引用来源的筛选和分组条件。"""

    catalog: CatalogName | None = Field(
        default=None, description="业务所属的标准词库类别"
    )
    reference: ShortText | None = Field(
        default=None, description="标准词标识，根据词库使用编码或记录 ID"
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
    ) = Field(default=None, description="岗位职责和典型工作；空串清空，不传则保留")
    language_tag: Literal["大语种", "小语种", "方言", "标准语"] | None = Field(
        default=None, description="单选语种标签"
    )
    language_tags: list[str] | None = Field(default=None, min_length=1, max_length=1, description="每条词只保存一个语种标签")
    aliases: list[RequiredName] | None = Field(
        default=None, max_length=256, description="别名"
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
