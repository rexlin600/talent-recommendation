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
from app.schemas.resume.profile import Precision, ResumeData, ResumeProfile
from app.schemas.resume.request import ExportKind

ExportStatus = Literal["pending", "running", "ready", "failed"]
TalentConstructionPath = Literal["auto_new", "secondary_confirmation", "manual_review"]


class ResumeDatePreview(ResumeData):
    start_date: date | None = None
    start_precision: Precision | None = None
    end_date: date | None = None
    end_precision: Precision | None = None
    is_ongoing: bool | None = None


class ResumeEducationPreview(ResumeDatePreview):
    school_name: str | None = None
    major_name: str | None = None
    degree_name: str | None = None
    education_level: Literal[1, 2, 3, 4, 5, 6] | None = None


class ResumeWorkPreview(ResumeDatePreview):
    company_name: str | None = None
    position_title: str | None = None


class ResumeItem(ResumeData):
    id: RecordId
    status: ResumeStatus
    channel_code: ResumeChannel
    platform_code: int
    ingest_method: IngestMethod
    name: str | None = None
    current_location: str | None = None
    gender_code: Literal[1, 2, 3] | None = None
    age: int | None = Field(
        default=None, ge=0, description="根据出生日期计算的当前周岁，未注明日时按月份计算"
    )
    birth_year: int | None = None
    work_duration_years: Decimal | None = Field(
        default=None, description="档案人工维护的工作年限，单位年，保留一位小数"
    )
    work_duration_months: int | None = Field(
        default=None,
        ge=0,
        description="用于简历列表显示的工作月数；优先档案录入，其次按任职区间或首次工作月份估算",
    )
    education_level: Literal[1, 2, 3, 4, 5, 6] | None = None
    education_count: int = Field(default=0, ge=0)
    work_count: int = Field(default=0, ge=0)
    education_preview: list[ResumeEducationPreview] = Field(
        default_factory=list, max_length=2
    )
    work_preview: list[ResumeWorkPreview] = Field(default_factory=list, max_length=2)
    school: str | None = None
    degree: str | None = None
    company: str | None = None
    position: str | None = None
    file_name: str | None = None
    file_extension: str | None = Field(default=None, description="原始文件后缀，不含点")
    file_available: bool
    confirmed_at: datetime | None = None
    created_at: datetime
    updated_at: datetime
    parsed_at: datetime | None = None
    parse_completed_at: datetime | None = Field(
        default=None, description="当前解析任务成功时的结束时间"
    )
    parse_duration_ms: int | None = None
    issue: str | None = None
    talent_construction_path: TalentConstructionPath | None = None


class ResumeList(ResumeData):
    items: list[ResumeItem] = Field(alias="list")
    total: int = Field(ge=0)
    page_no: int
    page_size: int
    status_counts: dict[Literal["1", "2", "3", "4", "5", "6"], int]


class ParseAttempt(ResumeData):
    id: RecordId
    attempt_no: int
    status: ParseStatus
    has_snapshot: bool | None = None
    parser_version: str | None = None
    created_at: datetime
    started_at: datetime | None = None
    finished_at: datetime | None = None
    failure_code: str | None = None
    failure_reason: str | None = None


class HistoryItem(ResumeData):
    action: str
    reason: str | None = None
    created_at: datetime
    created_by: str


class EvidenceItem(ResumeData):
    field: str
    quote: str
    location: str | None = None


class ParseEvidence(ResumeData):
    attempt_id: RecordId
    evidence: list[EvidenceItem]
    warnings: list[str]
    redacted_text: str | None = None
    text_truncated: bool = False


class SourceEvidence(ResumeData):
    field: str
    quote: str | None = Field(description="原始引文。历史快照无法唯一恢复时为空。")
    location: str | None = None


class ParseBackfill(ResumeData):
    previous_profile_task_id: RecordId | None = None
    filled: list[str]
    conflicts: list[str]
    paths: dict[str, str]


class ParseSource(ResumeData):
    backfill: ParseBackfill | None = None
    attempt_id: RecordId
    evidence: list[SourceEvidence]
    warnings: list[str]
    raw_text: str | None = None
    contacts_masked_in_text: bool = False
    contacts_masked_in_evidence: bool = False
    text_truncated: bool = Field(
        default=False, description="解析阶段是否截断了留存的原文"
    )


TalentOutcome = Literal["new", "existing"]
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


class MatchCandidate(ResumeData):
    talent_id: RecordId
    name: str | None = None
    contact_types: list[ContactEvidence]
    corroborating_types: list[CorroboratingEvidence]
    conflicts: list[IdentityConflict]
    can_confirm: bool = Field(description="候选当前可以作为人工确认的归属目标")


class ResumeDetail(ResumeItem):
    revision: int
    profile: ResumeProfile | None = None
    application_header_intent_indexes: list[int] = Field(
        default_factory=list,
        description="可核实来自平台投递页首的历史意向下标，从 0 开始，仅供读取展示",
    )
    profile_parse_task_id: RecordId | None = None
    backfill_review_task_id: RecordId | None = None
    talent_id: RecordId | None = None
    talent_outcome: TalentOutcome | None = Field(
        default=None, description="已确认的归属结果，尚未归属时为空"
    )
    identity_match_allowed: bool = False
    talent_review_reason: TalentReviewReason | None = Field(
        default=None, description="待复核且未确认归属时的主要原因"
    )
    match_candidates: list[MatchCandidate] = Field(
        default_factory=list, description="当前待审核候选及脱敏证据类型"
    )
    latest_task: ParseAttempt | None = None
    invalid_reason: str | None = None
    history: list[HistoryItem] = Field(default_factory=list)
    dictionary_labels: dict[str, dict[str, str]] = Field(default_factory=dict)


class TalentOption(ResumeData):
    id: RecordId
    name: str | None = None
    current_location: str | None = None


class BatchItem(ResumeData):
    ordinal: int
    file_name: str
    resume_id: RecordId | None = None
    status: ResumeStatus | None = None
    talent_id: RecordId | None = None
    talent_outcome: TalentOutcome | None = Field(
        default=None, description="异步解析或待审核等尚未归属时为空"
    )
    talent_construction_path: TalentConstructionPath | None = None
    replayed: bool = False
    error_code: str | None = None
    error_message: str | None = None


class BatchSummary(ResumeData):
    id: RecordId
    batch_key: UUID
    channel_code: ResumeChannel
    source_label: str | None = None
    state: Literal["uploading", "complete", "interrupted"]
    file_count: int
    accepted_count: int
    rejected_count: int
    created_at: datetime


class BatchDetail(BatchSummary):
    id: RecordId | None
    items: list[BatchItem]


class IntakeReceipt(ResumeData):
    resume_id: RecordId
    task_id: RecordId | None = None
    status: ResumeStatus
    replayed: bool


class ExportReceipt(ResumeData):
    id: RecordId
    retry_of: RecordId | None = None
    kind: ExportKind
    status: ExportStatus
    item_count: int
    created_at: datetime
    finished_at: datetime | None = None
    error_message: str | None = None
    download_issue: str | None = None
