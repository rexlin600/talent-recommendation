from datetime import date, datetime
from decimal import Decimal
from typing import Literal
from uuid import UUID

from pydantic import Field

from app.common.enums.resume_enums import (
    IngestMethod,
    ParseStatus,
    ResumeChannel,
    ResumeStatus,
)
from app.schemas.common.identifiers import RecordId
from app.schemas.common.model import ApiModel, Precision
from app.schemas.resume.profile import ResumeProfile

TalentOutcome = Literal["new", "existing"]
TalentConstructionPath = Literal["auto_new", "secondary_confirmation", "manual_review"]


class ResumeDatePreview(ApiModel):
    """列表中的经历日期及原始精度。"""

    start_date: date | None = Field(default=None, description="开始日期")
    start_precision: Precision | None = Field(
        default=None,
        description="开始日期精度 1 年、2 月、3 日、空值表示未记录或不能确认",
    )
    end_date: date | None = Field(default=None, description="结束日期")
    end_precision: Precision | None = Field(
        default=None,
        description="结束日期精度 1 年、2 月、3 日、空值表示未记录或不能确认",
    )
    is_ongoing: bool | None = Field(
        default=None, description="是否持续至今，为真时不填结束时间"
    )


class ResumeEducationPreview(ResumeDatePreview):
    """简历列表中的教育经历摘要。"""

    school_name: str | None = Field(default=None, description="院校名称")
    major_name: str | None = Field(default=None, description="专业名称")
    degree_name: str | None = Field(default=None, description="学位名称")
    education_level: Literal[1, 2, 3, 4, 5, 6] | None = Field(
        default=None,
        description="学历层次 1 高中及以下、2 大专、3 本科、4 硕士、5 博士、6 其他、空值表示未记录或不能确认",
    )


class ResumeWorkPreview(ResumeDatePreview):
    """简历列表中的任职经历摘要。"""

    company_name: str | None = Field(default=None, description="企业名称")
    position_title: str | None = Field(default=None, description="职位名称")


class ResumeStageConsumption(ApiModel):
    """单阶段解析的模型用量和耗时。"""

    started_at: datetime = Field(description="本次处理开始时间")
    finished_at: datetime | None = Field(default=None, description="本次处理完成时间")
    input_tokens: int | None = Field(
        default=None, ge=0, description="模型调用输入的 token 数"
    )
    output_tokens: int | None = Field(
        default=None, ge=0, description="模型生成的 token 数"
    )
    total_tokens: int | None = Field(
        default=None, ge=0, description="输入和输出合计的 token 数"
    )


class ResumeIdentityConflict(ApiModel):
    """原件内的身份线索冲突，与命中多个候选人才分别处理。"""

    label: str = Field(description="列表和详情中显示的身份冲突类别")
    parse_task_id: RecordId | None = Field(
        default=None, description="详情中冲突证据所在的解析任务 ID"
    )
    detail: str | None = Field(
        default=None, description="仅详情提供的冲突来源与核对提示"
    )


class ResumeItem(ApiModel):
    """简历列表行及解析和归属状态。"""

    id: RecordId = Field(description="简历 ID")
    status: ResumeStatus = Field(
        description="简历解析状态，3 表示解析成功，归属需结合 identityReviewPending 判断"
    )
    channel_code: ResumeChannel = Field(description="简历接入渠道编码")
    platform_code: int = Field(description="简历来源平台编码")
    ingest_method: IngestMethod = Field(description="获取原始材料的接入方式")
    name: str | None = Field(default=None, description="简历中披露的姓名")
    identity_conflict: ResumeIdentityConflict | None = Field(
        default=None, description="解析成功的简历原件中需要核对的身份冲突"
    )
    identity_review_pending: bool = Field(
        default=False, description="解析成功且没有当前人才归属，待核实身份"
    )
    identity_review_hint: str | None = Field(
        default=None, description="待核实身份时的核对提示"
    )
    current_location: str | None = Field(default=None, description="地区知识库标准名称")
    gender_code: Literal[1, 2, 3] | None = Field(
        default=None, description="性别 1 男、2 女、3 未知"
    )
    age: int | None = Field(
        default=None,
        ge=0,
        description="根据出生日期计算的当前周岁，未注明日时按月份计算",
    )
    birth_year: int | None = Field(default=None, description="出生年份")
    work_duration_years: Decimal | None = Field(
        default=None, description="档案人工维护的工作年限，单位年，保留一位小数"
    )
    work_duration_months: int | None = Field(
        default=None,
        ge=0,
        description="用于简历列表显示的工作月数；优先档案录入，其次按任职区间或首次工作月份估算",
    )
    education_level: Literal[1, 2, 3, 4, 5, 6] | None = Field(
        default=None,
        description="学历层次 1 高中及以下、2 大专、3 本科、4 硕士、5 博士、6 其他、空值表示未记录或不能确认",
    )
    education_count: int = Field(default=0, ge=0, description="有效教育经历数量")
    work_count: int = Field(default=0, ge=0, description="工作内容通道召回人数")
    education_preview: list[ResumeEducationPreview] = Field(
        default_factory=list, max_length=2, description="列表展示的教育经历摘要"
    )
    work_preview: list[ResumeWorkPreview] = Field(
        default_factory=list, max_length=2, description="列表中的任职经历摘要"
    )
    school: str | None = Field(default=None, description="毕业或就读院校")
    degree: str | None = Field(default=None, description="学位或学历")
    company: str | None = Field(default=None, description="任职企业名称")
    position: str | None = Field(default=None, description="岗位名称")
    file_name: str | None = Field(default=None, description="原始文件名称")
    file_extension: str | None = Field(default=None, description="原始文件后缀，不含点")
    file_available: bool = Field(description="是否有可读取的原始文件")
    confirmed_at: datetime | None = Field(
        default=None, description="简历入库时间，与是否已关联人才无关"
    )
    created_at: datetime = Field(description="记录创建时间")
    updated_at: datetime = Field(description="最近修改时间")
    parsed_at: datetime | None = Field(default=None, description="完成解析的时间")
    parse_completed_at: datetime | None = Field(
        default=None, description="当前解析任务成功时的结束时间"
    )
    parse_consumption: ResumeStageConsumption | None = Field(
        default=None, description="解析阶段的用量和耗时"
    )
    mapping_consumption: ResumeStageConsumption | None = Field(
        default=None, description="标准词映射阶段的用量和耗时"
    )
    issue: str | None = Field(default=None, description="解析失败原因或排队提示")
    talent_outcome: TalentOutcome | None = Field(
        default=None, description="已确认的归属结果，尚未归属时为空"
    )
    talent_construction_path: TalentConstructionPath | None = Field(
        default=None, description="创建或关联人才采用的处理路径"
    )


class ResumeList(ApiModel):
    """简历分页结果与各状态数量。"""

    items: list[ResumeItem] = Field(alias="list", description="当前页的简历摘要")
    total: int = Field(ge=0, description="符合查询条件的总条数")
    page_no: int = Field(description="页码，从 1 开始")
    page_size: int = Field(description="每页记录数，最多 100 条")
    status_counts: dict[Literal["1", "2", "3", "4"], int] = Field(
        description="按解析状态统计，状态 3 包含已关联人才和待核实身份"
    )
    identity_review_pending_count: int = Field(
        default=0,
        ge=0,
        description="解析成功的简历中待核实身份的数量，遵循非状态筛选，不另计入总数",
    )


class ParseAttempt(ApiModel):
    """单次简历解析的执行状态与质量信息。"""

    id: RecordId = Field(description="单次简历解析的执行状态与质量信息的记录 ID")
    attempt_no: int = Field(description="本次执行在重试序列中的序号")
    status: ParseStatus = Field(description="本次解析的执行状态")
    has_snapshot: bool | None = Field(default=None, description="是否有可用的解析快照")
    parser_version: str | None = Field(
        default=None, description="原文抽取或映射规则版本，未选定可为空"
    )
    created_at: datetime = Field(description="记录创建时间")
    started_at: datetime | None = Field(default=None, description="本次处理开始时间")
    finished_at: datetime | None = Field(default=None, description="本次处理完成时间")
    failure_code: str | None = Field(default=None, description="执行失败的原因编码")
    failure_reason: str | None = Field(default=None, description="失败原因的公开说明")


class EvidenceItem(ApiModel):
    """单个字段的原文出处。"""

    field: str = Field(description="来源字段名或字段路径")
    quote: str = Field(description="原始资料的证据引文")
    location: str | None = Field(default=None, description="原文位置或证据路径")


class ParseEvidence(ApiModel):
    """指定解析任务的字段证据集合。"""

    attempt_id: RecordId = Field(description="单次解析尝试的标识")
    evidence: list[EvidenceItem] = Field(description="原文依据及其来源定位")
    warnings: list[str] = Field(description="处理过程中需要注意的事项")
    redacted_text: str | None = Field(default=None, description="隐去敏感信息的原文")
    text_truncated: bool = Field(
        default=False, description="当前返回的原文是否因长度限制被截断"
    )


class SourceEvidence(ApiModel):
    """解析原文片段与字段的对应关系。"""

    field: str = Field(description="来源字段名或字段路径")
    quote: str | None = Field(description="原始引文。历史快照无法唯一恢复时为空。")
    location: str | None = Field(default=None, description="原文位置或证据路径")


class ParseBackfill(ApiModel):
    """从原始输入回补的字段。"""

    previous_profile_task_id: RecordId | None = Field(
        default=None, description="先前档案对应的解析任务 ID"
    )
    filled: list[str] = Field(description="已填充的内容")
    conflicts: list[str] = Field(description="需处理的冲突明细")
    paths: dict[str, str] = Field(description="相关字段在档案中的路径")


class ParseComparisonValue(ApiModel):
    """档案或解析侧的单个比较值。"""

    field: str = Field(description="来源字段名或字段路径")
    value: str | int | bool | None = Field(default=None, description="该字段的业务取值")


class ParseFieldComparison(ApiModel):
    """同一字段的档案值与解析值。"""

    field: str = Field(description="来源字段名或字段路径")
    kind: Literal["conflict", "filled"] = Field(
        description="业务类别，具体取值由该项约束限定"
    )
    previous: ParseComparisonValue | None = Field(
        default=None, description="上一版本的值"
    )
    parsed: ParseComparisonValue = Field(description="解析得到的候选值")
    archive: ParseComparisonValue | None = Field(
        default=None, description="当前保存的档案值"
    )
    changed: bool | None = Field(default=None, description="是否有实际变更")


class ParseComparison(ApiModel):
    """本次解析相对已保存档案的差异。"""

    attempt_no: int = Field(description="本次执行在重试序列中的序号")
    previous_attempt_no: int | None = Field(
        default=None, description="上一次执行的尝试序号"
    )
    fields: list[ParseFieldComparison] = Field(
        description="档案与本次解析之间的字段差异"
    )
    contacts_masked: bool = Field(default=False, description="联系方式是否已脱敏")


class ReparseReviewStep(ApiModel):
    """一组需要复核的解析差异。"""

    id: str = Field(description="一组需要复核的解析差异的记录 ID")
    attempt_no: int = Field(description="本次执行在重试序列中的序号")
    previous_attempt_no: int | None = Field(
        default=None, description="上一次执行的尝试序号"
    )
    record_path: str = Field(description="原值在业务档案中的定位路径")
    record_label: str | None = Field(default=None, description="来源记录的展示标题")
    record_context: str | None = Field(default=None, description="来源记录的上下文")
    fields: list[ParseFieldComparison] = Field(description="本步骤需要核对的字段路径")
    evidence: list[SourceEvidence] = Field(description="原文依据及其来源定位")
    adoption_note: str | None = Field(
        default=None, description="采纳或撤销补充资料时的说明"
    )
    unavailable_reason: str | None = Field(
        default=None, description="当前数据或能力不可用的原因"
    )


class ReparseReview(ApiModel):
    """待复核的解析版本及冲突列表。"""

    task_id: RecordId = Field(description="解析任务标识")
    revision: int = Field(description="当前记录修订号，更新时需校验")
    steps: list[ReparseReviewStep] = Field(description="需要审核的处理步骤")
    contacts_masked: bool = Field(default=False, description="联系方式是否已脱敏")


class ParseSource(ApiModel):
    """一次解析保留的原文和结构化资料。"""

    backfill: ParseBackfill | None = Field(
        default=None, description="解析后由原文回补的字段"
    )
    comparison: ParseComparison | None = Field(
        default=None, description="档案值与解析结果的对照"
    )
    attempt_id: RecordId = Field(description="单次解析尝试的标识")
    evidence: list[SourceEvidence] = Field(description="原文依据及其来源定位")
    warnings: list[str] = Field(description="处理过程中需要注意的事项")
    raw_text: str | None = Field(
        default=None, description="本次解析结果留存的正文，保留历史输出原貌"
    )
    contacts_masked_in_text: bool = Field(
        default=False, description="正文中的联系方式是否已脱敏"
    )
    contacts_masked_in_evidence: bool = Field(
        default=False, description="原文证据中的联系方式是否已脱敏"
    )
    text_truncated: bool = Field(
        default=False, description="解析阶段是否截断了留存的原文"
    )


ContactEvidence = Literal["PHONE", "EMAIL", "WECHAT"]
CorroboratingEvidence = Literal["NAME", "EDUCATION", "WORK", "PROJECT"]
IdentityConflict = Literal["NAME_CONFLICT", "BIRTH_DATE_CONFLICT", "UNAVAILABLE"]
TalentReviewReason = Literal[
    "permission_required",
    "missing_contact",
    "profile_review",
    "insufficient_corroboration",
    "multiple_candidates",
    "restricted_candidate",
    "identity_conflict",
    "candidate_rejected",
]


class MatchCandidate(ApiModel):
    """简历身份匹配候选。"""

    talent_id: RecordId = Field(description="人才 ID")
    name: str | None = Field(default=None, description="候选人才姓名")
    contact_types: list[ContactEvidence] = Field(description="联系方式类型列表")
    corroborating_types: list[CorroboratingEvidence] = Field(
        description="共同支持本次判断的证据类型"
    )
    conflicts: list[IdentityConflict] = Field(description="需处理的冲突明细")
    can_confirm: bool = Field(description="候选当前可以作为人工确认的归属目标")


class ResumeSkillEvidence(ApiModel):
    """只读技能、工具与方法。原件补证时区间相对于脱敏引文，其余相对于档案字段。"""

    kind: Literal["skill", "tool", "method"] = Field(
        default="skill", description="技能、工具或方法"
    )
    source_excerpt: str | None = Field(
        default=None,
        max_length=420,
        description="档案正文缺失时，已采用原件里可核验的同段短引文",
    )
    source_snapshot_id: RecordId | None = Field(
        default=None, description="原件补证对应的已采用解析快照 ID"
    )
    label: str = Field(description="面向用户展示的名称")
    concept_code: str | None = Field(description="引用的标准知识词条编码")
    source_table: str = Field(description="证据所在的来源表名")
    source_record_id: RecordId = Field(description="原始记录在来源表中的 ID")
    source_field: str = Field(description="提供依据的原始字段")
    start: int = Field(description="区间起始位置")
    end: int = Field(description="区间结束位置")
    relation: Literal["practiced_skill", "self_reported_skill"] = Field(
        description="标准概念或职业事实之间的关系"
    )
    proficiency_code: int | None = Field(
        ge=1, le=5, description="熟练度 1 了解、2 掌握、3 熟练、4 精通、5 专家"
    )
    months: int | None = Field(description="有效经历月数")


class ResumeOriginalDisclosure(ApiModel):
    """仅在阅读模式展示的已采用 PDF 原文补证，不参与编辑保存。"""

    kind: Literal["language", "skill", "tool"] = Field(description="原件明确披露的类别")
    name: str = Field(description="原文名称")
    ability: str | None = Field(default=None, description="语言能力范围")
    level: str | None = Field(default=None, description="原文等级")
    snapshot_id: RecordId = Field(description="已采用的解析快照 ID")
    quote: str = Field(max_length=420, description="对应的脱敏原文短句")


class ResumeDetail(ResumeItem):
    """简历详情、解析历史和关联人才。"""

    skill_evidence: list[ResumeSkillEvidence] = Field(
        default_factory=list, description="技能对应的经历或自述证据"
    )
    original_disclosures: list[ResumeOriginalDisclosure] = Field(
        default_factory=list, description="本版档案缺失的原件明示语言、技能和工具"
    )
    education_work_indexes: list[int] = Field(
        default_factory=list,
        description="误作任职的教育行，在阅读模式排除，保留原编辑下标",
    )
    revision: int = Field(description="当前记录修订号，更新时需校验")
    profile: ResumeProfile | None = Field(default=None, description="结构化档案内容")
    profile_record_ids: dict[str, list[RecordId]] = Field(
        default_factory=dict,
        description="当前档案各集合记录的 ID，顺序与 profile 中对应集合一致，仅供读取展示",
    )
    application_header_intent_indexes: list[int] = Field(
        default_factory=list,
        description="可核实来自平台投递页首的历史意向下标，从 0 开始，仅供读取展示",
    )
    profile_parse_task_id: RecordId | None = Field(
        default=None, description="当前简历档案采用的解析详情 ID"
    )
    backfill_review_task_id: RecordId | None = Field(
        default=None, description="待复核的回补解析详情"
    )
    talent_id: RecordId | None = Field(default=None, description="人才 ID")
    talent_name: str | None = Field(default=None, description="当前归属人才档案的姓名")
    identity_match_allowed: bool = Field(
        default=False, description="当前简历是否已获身份比对授权"
    )
    talent_review_reason: TalentReviewReason | None = Field(
        default=None, description="解析成功但未关联人才时的主要原因"
    )
    match_candidates: list[MatchCandidate] = Field(
        default_factory=list, description="可能关联的人才及脱敏证据类型"
    )
    latest_task: ParseAttempt | None = Field(
        default=None, description="最近一次解析任务"
    )
    invalid_reason: str | None = Field(default=None, description="无效原因")
    dictionary_labels: dict[str, dict[str, str]] = Field(
        default_factory=dict, description="按词库与引用标识索引的标准词名称"
    )


class TalentOption(ApiModel):
    """可选的人才归属目标。"""

    id: RecordId = Field(description="可选的人才归属目标的记录 ID")
    name: str | None = Field(default=None, description="可关联的人才姓名")
    current_location: str | None = Field(default=None, description="地区知识库标准名称")


class BatchItem(ApiModel):
    """接入批次中的单份简历处理结果。"""

    ordinal: int = Field(description="在同一组内的顺序")
    file_name: str = Field(description="原始文件名称")
    resume_id: RecordId | None = Field(default=None, description="简历 ID")
    status: ResumeStatus | None = Field(
        default=None, description="当前文件对应的简历状态"
    )
    talent_id: RecordId | None = Field(default=None, description="人才 ID")
    talent_outcome: TalentOutcome | None = Field(
        default=None, description="尚未关联人才时为空"
    )
    talent_construction_path: TalentConstructionPath | None = Field(
        default=None, description="创建或关联人才采用的处理路径"
    )
    replayed: bool = Field(
        default=False, description="是否命中幂等请求并返回原处理结果"
    )
    error_code: str | None = Field(default=None, description="当前文件的接入错误码")
    error_message: str | None = Field(default=None, description="可公开的失败说明")


class BatchSummary(ApiModel):
    """简历接入批次进度摘要。"""

    id: RecordId = Field(description="简历接入批次进度摘要的记录 ID")
    batch_key: UUID = Field(description="上传幂等键，单份录入可为空")
    channel_code: ResumeChannel = Field(description="简历接入渠道编码")
    source_label: str | None = Field(default=None, description="来源的展示名称")
    state: Literal["uploading", "complete", "interrupted"] = Field(
        description="简历接入批次的汇总状态"
    )
    file_count: int = Field(description="批次包含的文件数")
    accepted_count: int = Field(description="接受的记录数量")
    rejected_count: int = Field(description="拒绝处理或未通过校验的数量")
    created_at: datetime = Field(description="记录创建时间")


class BatchDetail(BatchSummary):
    """批次汇总和逐文件处理明细。"""

    id: RecordId | None = Field(description="批次汇总和逐文件处理明细的记录 ID")
    items: list[BatchItem] = Field(description="批次内各份简历的处理结果")


class IntakeReceipt(ApiModel):
    """单份简历接入回执与重复处理结果。"""

    resume_id: RecordId = Field(description="简历 ID")
    task_id: RecordId | None = Field(default=None, description="解析任务标识")
    status: ResumeStatus = Field(description="接入后简历的处理状态")
    replayed: bool = Field(description="是否命中幂等请求并返回原处理结果")
