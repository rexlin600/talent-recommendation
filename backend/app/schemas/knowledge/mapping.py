"""API contracts for reviewing individual occurrences of knowledge-base terms."""

from datetime import datetime
from typing import Annotated, Literal, get_args
from uuid import UUID

from pydantic import Field, StringConstraints, model_validator

from app.common.util.knowledge_code import code_pattern
from app.schemas.common.identifiers import RecordId
from app.schemas.common.model import ApiModel, Reason, RequiredName
from app.schemas.common.request import PageRequest
from app.schemas.common.response import Page
from app.schemas.knowledge.skill_candidates import SkillKind

CatalogName = Literal[
    "region",
    "school",
    "major",
    "company",
    "position",
    "industry",
    "function",
    "skill",
    "language",
    "certificate",
]
ReviewStatus = Literal["pending", "manual", "deferred", "ignored", "mapped"]
MappingSubject = Literal["resume", "talent", "job"]
ShortText = Annotated[
    str, StringConstraints(strip_whitespace=True, min_length=1, max_length=256)
]


class OperationsCatalogFilter(ApiModel):
    """筛选一个或多个运营词库；不指定时查看全部词库。"""

    catalog: CatalogName | None = Field(
        default=None, description="业务所属的标准词库类别"
    )
    catalogs: str | None = Field(
        default=None,
        min_length=1,
        max_length=128,
        description="英文逗号分隔的多个词库类别，不能与 catalog 同时使用",
    )

    @property
    def selected_catalogs(self) -> tuple[str, ...]:
        if self.catalog:
            return (self.catalog,)
        if not self.catalogs:
            return ()
        return tuple(dict.fromkeys(value.strip() for value in self.catalogs.split(",")))

    @model_validator(mode="after")
    def validate_catalog_filter(self):
        if self.catalog and self.catalogs is not None:
            raise ValueError("catalog 与 catalogs 不能同时使用")
        allowed = get_args(CatalogName)
        if any(value not in allowed for value in self.selected_catalogs):
            raise ValueError("catalogs 包含无效的词库类别")
        return self


class MappingQuery(PageRequest, OperationsCatalogFilter):
    """原词映射审核的筛选、分组与分页条件。"""

    view: Literal["resume", "term"] = Field(
        default="term", description="结果分组方式，按简历或原词展示"
    )
    status: ReviewStatus | Literal["all"] = Field(
        default="pending",
        description="原词审核状态，区分待处理、人工核对、暂缓、忽略和已映射",
    )
    q: ShortText | None = Field(
        default=None, description="按当前目录支持的字段执行关键词检索"
    )
    resume_id: RecordId | None = Field(default=None, description="简历 ID")
    job_id: RecordId | None = Field(default=None, description="岗位 ID")
    subject_type: MappingSubject | None = Field(
        default=None, description="来源所属业务域，包括简历、人才和岗位"
    )
    parse_task_id: RecordId | None = Field(default=None, description="单次解析任务 ID")
    term_key: Annotated[str, StringConstraints(min_length=1, max_length=512)] | None = (
        Field(default=None, description="原词规范化键，用于分组和检索")
    )
    issue: ShortText | None = Field(default=None, description="待审原因编码")
    path: ShortText | None = Field(
        default=None, description="对应字段在业务档案中的路径"
    )


class TermSearch(PageRequest, ApiModel):
    """按词库和关键词查询有效标准词。"""

    catalog: CatalogName = Field(description="业务所属的标准词库类别")
    q: ShortText | None = Field(
        default=None, description="按当前目录支持的字段执行关键词检索"
    )
    education_level: int | None = Field(
        default=None,
        ge=1,
        le=6,
        description="学历层次 1 高中及以下、2 大专、3 本科、4 硕士、5 博士、6 其他、空值表示未记录或不能确认",
    )

    skill_kind: SkillKind | None = Field(
        default=None, description="仅在技能库中按技能类型筛选"
    )

    @model_validator(mode="after")
    def validate_skill_kind(self):
        if self.skill_kind is not None and self.catalog != "skill":
            raise ValueError("仅技能库支持按技能类型筛选")
        return self


class StandardTerm(ApiModel):
    """可引用的标准词及其限定信息。"""

    reference: str = Field(description="标准词标识，根据词库使用编码或记录 ID")
    label: str = Field(description="面向用户展示的名称")
    qualifier: str | None = Field(default=None, description="区分同名标准词的限定值")
    description: str | None = Field(default=None, description="词库中的词条描述，未维护时为空")


class MappingSuggestion(ApiModel):
    """单条原词的映射建议与依据。"""

    action: Literal["bind", "create", "defer"] = Field(description="本次操作的动作类型")
    reason: str = Field(description="审核决定或处理结果的依据")
    target: StandardTerm | None = Field(default=None, description="本次操作的目标对象")


class NewTerm(ApiModel):
    """待创建的标准词及目录专属属性。"""

    label: RequiredName = Field(description="面向用户展示的名称")
    aliases: list[RequiredName] | None = Field(
        default=None, max_length=20, description="新增词条最多携带 20 个别名"
    )
    code: (
        Annotated[
            str, StringConstraints(strip_whitespace=True, min_length=1, max_length=64)
        ]
        | None
    ) = Field(default=None, description="标准词或业务类别编码")
    qualifier: RequiredName | None = Field(
        default=None, description="区分同名标准词的限定值"
    )
    industry_code: str | None = Field(
        default=None, pattern=code_pattern("industry"), description="标准行业编码"
    )
    industry_codes: (
        list[Annotated[str, StringConstraints(pattern=code_pattern("industry"))]]
        | None
    ) = Field(
        default=None, min_length=1, max_length=50, description="所属行业编码，首项为首选"
    )
    language_tag: Literal["大语种", "小语种", "方言", "标准语"] | None = Field(
        default=None, description="单选语种标签"
    )
    language_tags: list[str] | None = Field(default=None, min_length=1, max_length=1, description="每条词只保存一个语种标签")
    language_kind: str | None = Field(default=None, min_length=1, max_length=32, description="语言词条的语种类别")
    certificate_type: int | None = Field(
        default=None,
        ge=1,
        le=255,
        description="证书类型 1 职业资格、2 专业认证、3 其他证书",
    )

    validity_months: int | None = Field(
        default=None, strict=True, ge=0, le=65535,
        description="证书有效期（月），0 表示长期有效，不填表示待核实",
    )
    validity_days: int | None = Field(
        default=None, strict=True, ge=1, le=65535,
        description="按天计的证书有效期，与按月有效期互斥",
    )

    @model_validator(mode="after")
    def validate_certificate_validity(self):
        if self.validity_months is not None and self.validity_days is not None:
            raise ValueError("证书有效期只能按月或按天填写一种")
        return self

    @model_validator(mode="after")
    def validate_industry_selection(self):
        if (
            self.industry_code
            and self.industry_codes
            and self.industry_code != self.industry_codes[0]
        ):
            raise ValueError("首选行业与所属行业不一致")
        return self

    @property
    def selected_industry_codes(self) -> list[str]:
        selected = self.industry_codes or ([self.industry_code] if self.industry_code else [])
        return list(dict.fromkeys(selected))


class MappingGroup(ApiModel):
    """一组待审核的原词或业务来源。"""

    label: str = Field(description="面向用户展示的名称")
    resume_id: RecordId | None = Field(default=None, description="简历 ID")
    job_id: RecordId | None = Field(default=None, description="岗位 ID")
    catalog: CatalogName | None = Field(
        default=None, description="业务所属的标准词库类别"
    )
    term_key: str | None = Field(
        default=None, description="原词规范化键，用于分组和检索"
    )
    occurrence_count: int = Field(description="原词在当前范围中的出现次数")
    resume_count: int = Field(description="相关简历数量")
    job_count: int = Field(default=0, description="受影响的岗位数量")


class MappingGroups(Page[MappingGroup]):
    """映射分组查询结果。"""

    occurrence_count: int = Field(
        alias="occurrenceCount", description="原词在当前范围中的出现次数"
    )
    resume_count: int = Field(alias="resumeCount", description="相关简历数量")
    job_count: int = Field(default=0, alias="jobCount", description="受影响的岗位数量")


class MappingOccurrence(ApiModel):
    """原词在业务档案中的一次出现。"""

    talent_id: RecordId | None = Field(default=None, description="人才 ID")
    id: RecordId = Field(description="原词在业务档案中的一次出现的记录 ID")
    resume_id: RecordId | None = Field(default=None, description="简历 ID")
    subject_type: MappingSubject = Field(
        default="resume", description="来源所属业务域，包括简历、人才和岗位"
    )
    job_id: RecordId | None = Field(default=None, description="岗位 ID")
    requirement_id: RecordId | None = Field(
        default=None, description="关联的岗位条件 ID"
    )
    revision: int = Field(description="当前记录修订号，更新时需校验")
    current: bool = Field(description="当前档案记录值")
    editable: bool = Field(description="当前用户是否可编辑此项")
    confirmed: bool = Field(description="来源档案是否已经确认")
    candidate_name: str = Field(description="候选人显示名称，经脱敏处理")
    catalog: CatalogName = Field(description="业务所属的标准词库类别")
    path: str = Field(description="对应字段在业务档案中的路径")
    source_field: str = Field(description="提供依据的原始字段")
    original: str = Field(description="脱敏原词")
    term_key: str = Field(description="原词规范化键，用于分组和检索")
    context: str | None = Field(default=None, description="来源字段的脱敏上下文")
    qualifiers: list[str] = Field(
        description="词条适用限定，如学历层次、技能类型或发证机构"
    )
    status: ReviewStatus = Field(
        description="原词审核状态，区分待处理、人工核对、暂缓、忽略和已映射"
    )
    reference: str | None = Field(
        default=None, description="标准词标识，根据词库使用编码或记录 ID"
    )
    auto_revision: RecordId | None = Field(
        default=None, description="自动处理版本，人工处理后清空"
    )
    sense: ShortText | None = Field(
        default=None, description="原词在当前语境中的词义标识"
    )
    suggestion: MappingSuggestion | None = Field(
        default=None, description="供人工审核参考的建议"
    )
    parse_task_id: RecordId | None = Field(default=None, description="单次解析任务 ID")
    decision_reason: str | None = Field(default=None, description="作出本次决定的依据")
    reviewed_by: str | None = Field(default=None, description="复核人")
    reviewed_at: datetime | None = Field(default=None, description="审核时间")


class MappingSelection(ApiModel):
    """本次审核选中的来源记录及修订号。"""

    id: RecordId = Field(description="本次审核选中的来源记录及修订号的记录 ID")
    auto_revision: RecordId | None = Field(
        default=None, description="自动处理版本，人工处理后清空"
    )
    sense: ShortText | None = Field(
        default=None, description="原词在当前语境中的词义标识"
    )
    revision: int = Field(ge=0, description="当前记录修订号，更新时需校验")
    source_version: str | None = Field(
        default=None, min_length=1, max_length=64, description="画像技能来源的当前发布版本"
    )


class MappingGroupScope(ApiModel):
    """本次明确授权处理的整组词义和来源排除项。"""

    sense: ShortText = Field(description="目录内的精确词义分组标识")
    token: str = Field(
        pattern=r"^[0-9a-f]{64}$", description="整组来源与修订的版本令牌"
    )
    exclude_ids: list[RecordId] = Field(
        default_factory=list, max_length=2000, description="本次不处理的来源记录"
    )


class MappingDecision(ApiModel):
    """原词绑定、创建或跳过的审核决定。"""

    request_key: UUID = Field(description="本次操作的幂等键，重试同一请求时保持不变")
    action: Literal["bind", "create", "ignore", "defer"] = Field(
        description="本次操作的动作类型"
    )
    catalog: CatalogName = Field(description="业务所属的标准词库类别")
    items: list[MappingSelection] = Field(
        max_length=200, description="逐项选择的映射来源；整组决定使用 group"
    )
    group: MappingGroupScope | None = Field(
        default=None, description="整组审核范围，可排除具体来源"
    )
    target_reference: ShortText | None = Field(default=None, description="生效目标")
    new_term: NewTerm | None = Field(default=None, description="待创建的标准词信息")
    attributes: dict[str, str | int] = Field(
        default_factory=dict, description="新增并绑定时填写的词库业务属性"
    )
    relations: dict[str, list[ShortText]] = Field(
        default_factory=dict, description="新增并绑定时填写的关联标准词引用"
    )
    publish_alias: bool = Field(
        default=False, description="是否将原词作为标准词别名发布"
    )
    selected_only: bool = Field(default=False, description="是否仅返回已选用的来源")
    reason: Reason = Field(description="审核决定或处理结果的依据")

    @model_validator(mode="after")
    def valid_decision(self):
        if bool(self.items) == bool(self.group):
            raise ValueError("请选择逐项来源或整组词义，不能同时提交")
        if self.group and len(set(self.group.exclude_ids)) != len(
            self.group.exclude_ids
        ):
            raise ValueError("排除的来源记录不能重复")
        if len({item.id for item in self.items}) != len(self.items):
            raise ValueError("每个字段仅可提交一次")
        if (self.action == "bind") != bool(self.target_reference):
            raise ValueError("绑定已有词条时须选择目标词条")
        if (self.action == "create") != bool(self.new_term):
            raise ValueError("新增并绑定时须填写新词条")
        if self.action != "create" and (self.attributes or self.relations):
            raise ValueError("仅新增并绑定时可填写业务属性和词条关系")
        if self.catalog == "region" and self.action == "create":
            raise ValueError("行政区划须绑定已登记的标准代码")
        if self.publish_alias and self.action != "bind":
            raise ValueError("只有绑定现有词条时可登记别名")
        return self


class MappingConflict(ApiModel):
    """提交审核时检测到的来源冲突。"""

    id: RecordId = Field(description="提交审核时检测到的来源冲突的记录 ID")
    reason: str = Field(description="审核决定或处理结果的依据")


class MappingResume(ApiModel):
    """词条审核涉及的简历版本。"""

    resume_id: RecordId = Field(description="简历 ID")
    revision: int | None = Field(description="当前记录修订号，更新时需校验")


class MappingJob(ApiModel):
    """词条审核涉及的岗位版本。"""

    job_id: RecordId = Field(description="岗位 ID")
    portrait_token: str | None = Field(
        default=None, description="条件发布时的岗位画像版本令牌"
    )


class MappingReceipt(ApiModel):
    """审核处理结果和受影响的业务版本。"""

    request_key: UUID = Field(description="本次操作的幂等键，重试同一请求时保持不变")
    applied: int = Field(description="是否已将此次结果应用到当前档案")
    conflicts: list[MappingConflict] = Field(description="需处理的冲突明细")
    reference: str | None = Field(
        default=None, description="标准词标识，根据词库使用编码或记录 ID"
    )
    resume_count: int = Field(description="相关简历数量")
    resumes: list[MappingResume] = Field(
        default_factory=list, description="关联的简历列表"
    )
    job_count: int = Field(default=0, description="受影响的岗位数量")
    jobs: list[MappingJob] = Field(default_factory=list, description="涉及的岗位列表")
