from datetime import date, datetime
from typing import Literal

from pydantic import Field, model_validator

from app.common.enums.resume_enums import IngestMethod, ResumeChannel, ResumeStatus
from app.common.enums.talent_enums import ProfileState, TalentState
from app.schemas.common.identifiers import RecordId
from app.schemas.common.response import Page
from app.schemas.resume.profile import Precision, Reason, ResumeData
from app.schemas.resume.request import FilterText, SaveResume, TalentSearch
from app.schemas.talent_profile import DimensionKey


class TalentDirectorySearch(TalentSearch):
    state: TalentState | None = None
    city: FilterText | None = None
    school: FilterText | None = None
    company: FilterText | None = None
    position: FilterText | None = None
    expected_city: FilterText | None = None
    education_level: int | None = Field(default=None, ge=1, le=6)
    job_search_status: int | None = Field(default=None, ge=0, le=3)
    updated_from: datetime | None = None
    updated_to: datetime | None = None

    @model_validator(mode="after")
    def validate_time_range(self):
        for bound in (self.updated_from, self.updated_to):
            if bound is not None and bound.utcoffset() is None:
                raise ValueError("更新时间须包含时区")
        if (
            self.updated_from
            and self.updated_to
            and self.updated_from >= self.updated_to
        ):
            raise ValueError("开始时间必须早于结束时间")
        return self


class ProfileFacet(ResumeData):
    key: DimensionKey
    label: str
    values: list[str]
    count: int
    score: int | None = Field(
        default=None,
        ge=1,
        le=5,
        description="证据覆盖等级；按本页预览读取到的来源明细数折算，仅供列表快速比较资料多少。",
    )


class ProfileRiskSummary(ResumeData):
    assessed_on: date
    triggered_count: int
    insufficient_count: int
    labels: list[str]
    insufficient_labels: list[str] = Field(
        default_factory=list,
        description="因资料不足而无法判定的规则名称；列表用它把「资料不足」提示落到具体规则。",
    )


class TalentSummary(ResumeData):
    id: RecordId
    name: str | None
    gender_code: int | None = None
    primary_resume_id: RecordId | None
    current_location: str | None
    company: str | None
    position: str | None
    school: str | None
    degree: str | None
    expected_title: str | None
    version: int
    state: TalentState
    profile_state: ProfileState | None
    profile_version: int | None
    industries: list[str] = Field(default_factory=list, max_length=2)
    positions: list[str] = Field(default_factory=list, max_length=2)
    profile_role_tags: list[str] = Field(default_factory=list, max_length=4)
    profile_highlights: list[str] = Field(default_factory=list, max_length=2)
    profile_skills: list[str] = Field(default_factory=list, max_length=3)
    profile_facets: list[ProfileFacet] = Field(default_factory=list)
    profile_risk_summary: ProfileRiskSummary | None = None
    total_work_years: float | None = None
    education_level: Literal[1, 2, 3, 4, 5, 6] | None = None
    work_start_year: int | None = None
    latest_job_start_date: date | None = None
    latest_job_start_precision: Precision | None = None
    latest_job_end_date: date | None = None
    latest_job_end_precision: Precision | None = None
    latest_job_is_ongoing: bool | None = None
    expected_city: str | None = None
    salary_text: str | None = None
    salary_min: float | None = None
    salary_max: float | None = None
    salary_currency: str | None = None
    salary_period: int | None = None
    notice_period_days: int | None = None
    job_search_status: Literal[0, 1, 2, 3] | None = None
    updated_at: datetime | None = None
    created_at: datetime | None = None
    last_active_at: datetime | None = None


class TalentList(Page[TalentSummary]):
    state_counts: dict[Literal["1", "2", "3", "4"], int] = Field(alias="stateCounts")


class TalentSource(ResumeData):
    resume_id: RecordId
    file_name: str | None
    is_primary: bool
    status: ResumeStatus
    revision: int
    channel_code: ResumeChannel
    ingest_method: IngestMethod
    updated_by: str
    updated_at: datetime
    file_available: bool


class TalentDetail(TalentSummary):
    gender_code: int | None = None
    birth_year: int | None = None
    birth_month: int | None = None
    sources: list[TalentSource]
    job_search_status_source: Literal[1, 2, 3] | None = None
    job_search_status_at: datetime | None = None
    contact_consent_status: Literal[0, 1, 2] = 0
    contact_consent_at: datetime | None = None
    do_not_contact: bool = False
    retention_until: date | None = None


class UpdateTalentDirectory(ResumeData):
    """Human-owned operational fields, not publication or consent records."""

    expected_version: int = Field(strict=True, ge=0, le=4294967295)
    reason: Reason
    state: Literal[1, 2] | None = None
    job_search_status: Literal[0, 1, 2, 3] | None = None
    do_not_contact: bool | None = Field(default=None, strict=True)

    @model_validator(mode="after")
    def require_changed_field(self):
        names = self.model_fields_set - {"expected_version", "reason"}
        if not names or any(getattr(self, name) is None for name in names):
            raise ValueError("请选择一个有效的人才管理字段")
        return self


class UpdateTalentPrimaryResume(SaveResume):
    expected_talent_version: int = Field(strict=True, ge=0, le=4294967295)
