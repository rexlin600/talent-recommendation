"""Typed workbench input and output for jobs and their current archive."""

from datetime import date, datetime, time
from decimal import Decimal
from re import fullmatch
from typing import Annotated, Literal

from pydantic import (
    AfterValidator,
    AwareDatetime,
    BaseModel,
    ConfigDict,
    Field,
    JsonValue,
    SecretStr,
    StringConstraints,
    field_validator,
    model_validator,
)
from pydantic.alias_generators import to_camel

from app.common.constants.job_constants import MAX_JOB_TEXT
from app.common.enums.job_enums import (
    Acceptance,
    CompensationItem,
    DurationUnit,
    EmploymentStage,
    EmploymentType,
    InterviewMode,
    JobContactType,
    JobIngestMethod,
    JobParseStatus,
    JobQualityStatus,
    JobStatus,
    JobUrgency,
    PayPolicy,
    RecruitmentPurpose,
    WorkMode,
)
from app.schemas.common.request import PageRequest
from app.schemas.common.response import Page
from app.schemas.resume.profile import RecordId


def _job_display_notice(value: str) -> str:
    # Only system notices need wording updates when loading older records.
    return value.replace("职位", "岗位")


JobNotice = Annotated[str, AfterValidator(_job_display_notice)]
UInt = Annotated[int, Field(strict=True, ge=0, le=2**32 - 1)]
UShort = Annotated[int, Field(strict=True, ge=0, le=65535)]
PositiveShort = Annotated[int, Field(strict=True, ge=1, le=65535)]
Salary = Annotated[Decimal, Field(ge=0, max_digits=12, decimal_places=2)]
Years = Annotated[Decimal, Field(ge=0, max_digits=4, decimal_places=1)]
Duration = Annotated[Decimal, Field(gt=0, max_digits=6, decimal_places=2)]
Coefficient = Annotated[Decimal, Field(ge=0, max_digits=8, decimal_places=4)]
CategoryNode = Annotated[
    str, StringConstraints(strip_whitespace=True, min_length=1, max_length=128)
]
Keyword = Annotated[
    str, StringConstraints(strip_whitespace=True, min_length=1, max_length=100)
]
Code = Annotated[str, StringConstraints(pattern=r"^[a-zA-Z0-9._-]{1,12}$")]
Concept = Annotated[str, StringConstraints(max_length=8)]
Text = Annotated[str, StringConstraints(max_length=16000)]
Title = Annotated[
    str, StringConstraints(strip_whitespace=True, min_length=1, max_length=192)
]


class JobData(BaseModel):
    model_config = ConfigDict(
        alias_generator=to_camel, populate_by_name=True, extra="forbid"
    )


class JobSearch(PageRequest, JobData):
    q: str = Field(default="", max_length=128)
    status: JobStatus | None = None
    city: str | None = Field(default=None, max_length=128)
    education_level: int | None = Field(default=None, ge=1, le=5)
    employment_type: EmploymentType | None = None
    work_mode: WorkMode | None = None
    updated_from: AwareDatetime | None = None
    updated_to: AwareDatetime | None = None

    @model_validator(mode="after")
    def valid_update_range(self):
        if (
            self.updated_from
            and self.updated_to
            and self.updated_from >= self.updated_to
        ):
            raise ValueError("开始时间必须早于结束时间")
        return self


class JobProfileFields(JobData):
    title: Title | None = None
    title_concept_code: Concept | None = None
    source_job_no: str | None = Field(default=None, max_length=128)
    job_category_path: list[CategoryNode] | None = Field(default=None, max_length=8)
    company_id: RecordId | None = None
    company_name: str | None = Field(default=None, max_length=192)
    work_city: str | None = Field(default=None, max_length=128)
    work_city_code: Code | None = None
    salary_min: Salary | None = None
    salary_max: Salary | None = None
    salary_currency: str | None = Field(default=None, pattern=r"^[A-Z]{3}$")
    salary_period: Literal[1, 2, 3, 4] | None = None
    education_level_min: Literal[1, 2, 3, 4, 5] | None = None
    work_years_min: Years | None = None
    work_years_max: Years | None = None
    industry_concept_code: Concept | None = None
    summary_text: Text | None = None
    responsibilities: Text | None = None
    work_context: JsonValue = None
    planned_headcount: UInt | None = None
    urgency: JobUrgency | None = None
    recruitment_purpose: RecruitmentPurpose | None = None
    employment_type: EmploymentType | None = None
    work_mode: WorkMode | None = None
    expected_start_date: date | None = None
    schedule_text: Text | None = None
    position_coefficient: Coefficient | None = None
    performance_coefficient: Coefficient | None = None
    job_notes: Text | None = None
    keywords: list[Keyword] | None = Field(default=None, max_length=100)
    salary_notes: Text | None = None
    benefit_notes: Text | None = None
    valid_until: datetime | None = None


class JobRequirementFields(JobData):
    requirement_type: Literal[1, 2, 3, 4, 5, 6, 7, 8, 9]
    concept_code: str | None = Field(default=None, max_length=64)
    certificate_id: RecordId | None = None
    requirement_name: Title
    evidence_origin: Literal[1, 2, 3] = 2
    evidence_text: str | None = Field(default=None, max_length=1000)
    evidence_locator: JsonValue = None
    experience_group: str | None = Field(
        default=None, pattern=r"^[a-zA-Z0-9._-]{1,64}$"
    )
    is_must_have: bool = False
    min_proficiency_code: Literal[0, 1, 2, 3, 4, 5] = 0
    min_years: Years | None = None
    weight: int = Field(default=1, strict=True, ge=0, le=255)


class JobQualificationFields(JobData):
    accepts_self_study: Acceptance | None = None
    accepts_interns: Acceptance | None = None
    accepts_fresh_graduates: Acceptance | None = None
    related_experience: Text | None = None
    other_requirements: Text | None = None
    bonus_notes: Text | None = None


class JobWorkLocationFields(JobData):
    sort_order: UShort
    province_code: Code | None = None
    city_code: Code | None = None
    district_code: Code | None = None
    location_text: str = Field(min_length=1, max_length=300)
    address_detail: str | None = Field(default=None, max_length=300)


class JobCompensationFields(JobData):
    item_code: CompensationItem
    description: str | None = Field(default=None, max_length=500)


class JobEmploymentStageFields(JobData):
    stage_type: EmploymentStage
    duration_value: Duration | None = None
    duration_unit: DurationUnit | None = None
    pay_policy: PayPolicy | None = None
    off_job_training: bool | None = None
    pay_description: str | None = Field(default=None, max_length=500)
    assessment_text: Text | None = None
    notes: Text | None = None

    @model_validator(mode="after")
    def check_stage(self):
        if (self.duration_value is None) != (self.duration_unit is None):
            raise ValueError("时长和单位必须一起填写")
        if (
            self.off_job_training is not None
            and self.stage_type != EmploymentStage.TRAINING
        ):
            raise ValueError("仅培训阶段可以设置是否脱产")
        return self


class JobOnboardingFields(JobData):
    need_offer: bool | None = None
    materials: Text | None = None
    notes: Text | None = None


class JobInterviewFields(JobData):
    process_summary: Text | None = None


class JobInterviewRoundFields(JobData):
    round_no: PositiveShort
    mode: InterviewMode | None = None
    interviewer_role: str | None = Field(default=None, max_length=128)
    location_text: str | None = Field(default=None, max_length=300)
    schedule_text: str | None = Field(default=None, max_length=300)
    feedback_days: UShort | None = None
    materials: Text | None = None
    notes: Text | None = None


class JobEmploymentPlanFields(JobData):
    summary_text: Text | None = None


class JobClientFields(JobData):
    project_name: str | None = Field(default=None, max_length=192)
    customer_name: str | None = Field(default=None, max_length=192)
    group_tag: str | None = Field(default=None, max_length=128)
    store_info: str | None = Field(default=None, max_length=256)
    public_display: bool | None = None
    display_customer_name: bool | None = None
    introduction: Text | None = None


class JobWorkScheduleFields(JobData):
    schedule_text: Text | None = None
    start_time: time | None = None
    end_time: time | None = None
    break_text: Text | None = None
    rest_text: Text | None = None

    @field_validator("start_time", "end_time")
    @classmethod
    def local_clock_time(cls, clock):
        if clock is not None and (clock.tzinfo is not None or clock.microsecond):
            raise ValueError("工作时间须为无时区的本地时分秒")
        return clock


class JobRecruitingContactFields(JobData):
    sort_order: UShort
    interview_round_no: PositiveShort | None = None
    contact_type: JobContactType | None = None
    name: str = Field(min_length=1, max_length=128)
    department: str | None = Field(default=None, max_length=128)
    role_name: str | None = Field(default=None, max_length=128)
    notes: str | None = Field(default=None, max_length=500)


class JobRecruitingContactInput(JobRecruitingContactFields):
    phone: SecretStr | None = None
    wechat: SecretStr | None = None

    @field_validator("phone", "wechat")
    @classmethod
    def validate_channel(cls, channel, info):
        if channel is None:
            return None
        value = channel.get_secret_value().strip()
        if not value or len(value.encode()) > 128:
            raise ValueError("联系方式为空或超过长度限制")
        if info.field_name == "phone" and not fullmatch(
            r"[+0-9().# -]*[0-9][+0-9().# -]*", value
        ):
            raise ValueError("电话号码格式无效")
        if not value.isprintable():
            raise ValueError("联系方式包含不可用字符")
        return SecretStr(value)


class JobRecruitingContact(JobRecruitingContactFields):
    has_phone: bool = False
    has_wechat: bool = False


class JobProfileSections(JobData):
    client: list[JobClientFields] = Field(default_factory=list, max_length=1)
    work_schedule: list[JobWorkScheduleFields] = Field(
        default_factory=list, max_length=1
    )
    requirements: list[JobRequirementFields] = Field(
        default_factory=list, max_length=200
    )
    qualification: list[JobQualificationFields] = Field(
        default_factory=list, max_length=1
    )
    work_locations: list[JobWorkLocationFields] = Field(
        default_factory=list, max_length=100
    )
    compensation_items: list[JobCompensationFields] = Field(
        default_factory=list, max_length=100
    )
    employment_plan: list[JobEmploymentPlanFields] = Field(
        default_factory=list, max_length=1
    )
    employment_stages: list[JobEmploymentStageFields] = Field(
        default_factory=list, max_length=3
    )
    onboarding: list[JobOnboardingFields] = Field(default_factory=list, max_length=1)
    interview: list[JobInterviewFields] = Field(default_factory=list, max_length=1)
    interview_rounds: list[JobInterviewRoundFields] = Field(
        default_factory=list, max_length=100
    )
    recruiting_contacts: list[JobRecruitingContact] = Field(
        default_factory=list, max_length=100
    )

    @model_validator(mode="after")
    def check_duplicates(self):
        for rows, key in (
            (self.work_locations, "sort_order"),
            (self.compensation_items, "item_code"),
            (self.employment_stages, "stage_type"),
            (self.interview_rounds, "round_no"),
            (self.recruiting_contacts, "sort_order"),
        ):
            if len({getattr(row, key) for row in rows}) != len(rows):
                raise ValueError("同一模块中的序号或类型不能重复")
        return self


class JobProfileInputSections(JobProfileSections):
    recruiting_contacts: list[JobRecruitingContactInput] = Field(
        default_factory=list, max_length=100
    )


class JobProfileInput(JobData):
    profile: JobProfileFields = Field(default_factory=JobProfileFields)
    details: JobProfileInputSections = Field(default_factory=JobProfileInputSections)


class CreateJob(JobProfileInput):
    profile: JobProfileFields
    jd_text: str | None = Field(default=None, max_length=100_000)
    request_key: str | None = Field(default=None, pattern=r"^[A-Za-z0-9._-]{1,128}$")

    @model_validator(mode="after")
    def require_title(self):
        if self.profile.title is None:
            raise ValueError("请填写岗位名称")
        return self


class PasteJob(JobData):
    text: str = Field(min_length=1, max_length=MAX_JOB_TEXT)
    request_key: str = Field(pattern=r"^[A-Za-z0-9._-]{1,128}$")

    @field_validator("text")
    @classmethod
    def validate_original_text(cls, value: str) -> str:
        if not value.strip():
            raise ValueError("请输入岗位描述原文")
        try:
            value.encode("utf-8")
        except UnicodeEncodeError:
            raise ValueError("岗位描述包含无效的 Unicode 字符") from None
        return value


class JobPasteReceipt(JobData):
    job_id: RecordId
    source_id: RecordId
    task_id: RecordId
    batch_id: RecordId | None = None


class JobEditRequest(JobData):
    edit_token: UInt


class EditJob(JobProfileInput, JobEditRequest):
    pass


class ReplaceJobSource(CreateJob, JobEditRequest):
    pass


class UpdateRecruiting(JobEditRequest):
    status: JobStatus
    open_headcount: UInt | None = None
    headcount_change_note: str | None = Field(default=None, max_length=2000)


class JobPublishTarget(JobEditRequest):
    job_id: RecordId


class PublishJobs(JobData):
    jobs: list[JobPublishTarget] = Field(min_length=1, max_length=100)

    @model_validator(mode="after")
    def check_duplicates(self):
        if len({int(item.job_id) for item in self.jobs}) != len(self.jobs):
            raise ValueError("同一岗位只能选择一次。")
        return self


class JobPublishResult(JobData):
    job_id: RecordId
    published: bool
    message: JobNotice | None = None


class JobSummary(JobData):
    id: RecordId
    edit_token: int
    status: JobStatus
    open_headcount: int | None
    headcount_change_note: str | None
    recruiting_started_on: date | None
    has_archive: bool
    archive_confirmed: bool
    title: str | None
    company_name: str | None
    customer_name: str | None
    source_job_no: str | None
    work_city: str | None
    salary_min: Decimal | None
    salary_max: Decimal | None
    salary_currency: str | None
    salary_period: int | None
    work_years_min: Decimal | None
    work_years_max: Decimal | None
    education_level_min: int | None
    planned_headcount: int | None
    employment_type: EmploymentType | None
    work_mode: WorkMode | None
    urgency: JobUrgency | None
    expected_start_date: date | None
    summary_text: str | None
    schedule_text: str | None
    source_file_name: str | None
    latest_parse_status: JobParseStatus | None
    latest_parse_quality_status: JobQualityStatus | None
    created_at: datetime
    updated_at: datetime


class JobPage(Page[JobSummary]):
    status_counts: dict[int, int] = Field(alias="statusCounts")


class JobProfile(JobProfileFields):
    title: str | None = None
    parse_snapshot_id: RecordId
    confirmed_at: datetime | None
    review_note: str | None


class JobDetail(JobData):
    job: JobSummary
    profile: JobProfile | None
    details: JobProfileSections
    selected_source_id: RecordId | None


class JobSnapshot(JobData):
    id: RecordId
    raw_text: str | None
    parsed_json: JsonValue
    field_confidence: JsonValue
    quality_status: JobQualityStatus | None
    quality_findings: JsonValue

    @field_validator("quality_findings")
    @classmethod
    def normalize_notice_messages(cls, value: JsonValue) -> JsonValue:
        if not isinstance(value, list):
            return value
        findings: list[JsonValue] = []
        for finding in value:
            if isinstance(finding, str):
                finding = _job_display_notice(finding)
            elif isinstance(finding, dict) and isinstance(
                message := finding.get("message"), str
            ):
                finding = finding | {"message": _job_display_notice(message)}
            findings.append(finding)
        return findings


class JobAttempt(JobData):
    id: RecordId
    attempt_no: int
    status: JobParseStatus
    quality_status: JobQualityStatus | None = None
    parser_version: str
    started_at: datetime | None
    finished_at: datetime | None
    failure_code: str | None
    failure_reason: JobNotice | None
    snapshot: JobSnapshot | None


class JobSource(JobData):
    id: RecordId
    source_version: str
    source_sequence: str | None
    source_url: str | None
    source_locator: JsonValue
    received_at: datetime
    ingest_method: JobIngestMethod
    jd_text: str | None
    extraction_method: Literal["native", "vision", "cloud-document"] | None = None
    extraction_complete: bool | None = None
    extraction_warnings: list[str] = Field(default_factory=list)
    file_name: str | None
    mime_type: str | None
    size_bytes: str | None
    selected: bool
    original_url: str | None
    attempts: list[JobAttempt]


class JobBatchCounts(JobData):
    pending: int = 0
    running: int = 0
    succeeded: int = 0
    failed: int = 0
    cancelled: int = 0


class JobBatchItem(JobData):
    id: RecordId
    job_id: RecordId
    source_id: RecordId
    file_name: str | None
    attempt_no: int
    status: JobParseStatus
    failure_code: str | None
    failure_reason: JobNotice | None
    snapshot_id: RecordId | None
    quality_status: JobQualityStatus | None = None


class JobBatchSummary(JobData):
    id: RecordId
    batch_key: str | None
    label: str | None
    created_at: datetime
    counts: JobBatchCounts


class JobBatch(JobBatchSummary):
    items: list[JobBatchItem]


class JobRetry(JobData):
    task_id: RecordId
    source_id: RecordId
    job_id: RecordId
    batch_id: RecordId | None


class JobActivity(JobData):
    id: RecordId
    action: str
    reason: str | None
    created_by: str
    created_at: datetime
