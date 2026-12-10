from datetime import datetime
from typing import Annotated, Literal
from uuid import UUID

from pydantic import (
    BeforeValidator,
    Field,
    StringConstraints,
    field_validator,
    model_validator,
)

from app.common.constants.resume_constants import EXPORT_MAX_RESUMES
from app.common.constants.resume_parser_constants import MAX_TEXT
from app.common.enums.resume_enums import IngestMethod, ResumeChannel, ResumeStatus
from app.schemas.common.identifiers import RecordId
from app.schemas.common.request import PageRequest
from app.schemas.resume.profile import Reason, ResumeData, ResumeProfile

FilterText = Annotated[
    str, StringConstraints(strip_whitespace=True, min_length=1, max_length=192)
]
ExportKind = Literal["xlsx", "zip"]


def _must_be_authorized(value):
    if value is not True:
        raise ValueError("须确认已取得简历处理授权")
    return value


Authorized = Annotated[Literal[True], BeforeValidator(_must_be_authorized)]


class ResumeSearch(PageRequest, ResumeData):
    q: FilterText | None = Field(
        default=None,
        description="按姓名、任职公司、任职岗位查找，完整手机号按规范化后的精确值查询",
    )
    status: ResumeStatus | None = None
    channel_code: ResumeChannel | None = None
    job_search_status: int | None = Field(
        default=None, ge=0, le=3, description="仅筛选已归属人才的求职状态"
    )
    city: FilterText | None = None
    education_level: int | None = Field(default=None, ge=1, le=6)
    min_work_years: int | None = Field(default=None, ge=0, le=100)
    school: FilterText | None = None
    major: FilterText | None = None
    company: FilterText | None = None
    position: FilterText | None = None
    expected_title: FilterText | None = None
    expected_city: FilterText | None = None
    salary: FilterText | None = None
    skill: FilterText | None = None
    project: FilterText | None = None
    certificate: FilterText | None = None
    parsed_from: datetime | None = None
    parsed_to: datetime | None = None

    @model_validator(mode="after")
    def valid_range(self):
        for value in (self.parsed_from, self.parsed_to):
            if value is not None and value.utcoffset() is None:
                raise ValueError("时间须包含时区")
        if self.parsed_from and self.parsed_to and self.parsed_from >= self.parsed_to:
            raise ValueError("开始时间必须早于结束时间")
        return self


class IntakeMetadata(ResumeData):
    batch_key: UUID
    channel_code: ResumeChannel = ResumeChannel.MANUAL
    ingest_method: IngestMethod = IngestMethod.UPLOAD
    source_label: FilterText | None = None
    authorized: Authorized | None = Field(default=None, deprecated=True)
    identity_match_allowed: bool = Field(
        default=False, strict=True, description="本批简历已取得人才身份比对许可"
    )


class PastedResume(ResumeData):
    text: str = Field(min_length=1, max_length=MAX_TEXT)
    request_key: str = Field(pattern=r"^[A-Za-z0-9._-]{1,128}$")

    @field_validator("text")
    @classmethod
    def validate_text(cls, value: str) -> str:
        if not value.strip():
            raise ValueError("请粘贴简历正文")
        try:
            value.encode("utf-8")
        except UnicodeError:
            raise ValueError("简历正文包含无效字符") from None
        return value


class StructuredIntake(ResumeData):
    channel_code: ResumeChannel
    ingest_method: IngestMethod
    source_key: Annotated[
        str, StringConstraints(strip_whitespace=True, min_length=1, max_length=256)
    ]
    source_url: str | None = Field(
        default=None, max_length=1024, pattern=r"(?i)^https?://[^\s]+$"
    )
    fetched_at: datetime | None = None
    profile: ResumeProfile
    authorized: Authorized
    identity_match_allowed: bool = Field(
        default=False, strict=True, description="该简历已取得人才身份比对许可"
    )

    @model_validator(mode="after")
    def valid_time(self):
        if self.fetched_at is not None and self.fetched_at.utcoffset() is None:
            raise ValueError("时间须包含时区")
        return self


class SaveResume(ResumeData):
    expected_revision: int = Field(strict=True, ge=0, le=4294967295)
    profile: ResumeProfile
    reason: Reason
    reviewed_parse_task_id: RecordId | None = None


class ResumeAction(ResumeData):
    expected_revision: int = Field(strict=True, ge=0, le=4294967295)
    reason: Reason


class RetryResumeParse(ResumeAction):
    reason: Reason = "重新解析"


class ExistingTalent(ResumeData):
    mode: Literal["existing"]
    talent_id: RecordId
    from_candidate: bool = Field(
        default=False, strict=True, description="选择待审候选时复查候选及其证据"
    )


class IdentityMatchPermission(ResumeAction):
    allowed: bool = Field(strict=True, description="是否获准将简历用于人才身份比对")


class NewTalent(ResumeData):
    mode: Literal["new"]


class ConfirmResume(ResumeAction):
    talent: Annotated[ExistingTalent | NewTalent, Field(discriminator="mode")]


class TalentSearch(PageRequest, ResumeData):
    q: FilterText | None = None


class LinkTalent(ResumeAction):
    talent_id: RecordId


class CreateExport(ResumeData):
    kind: ExportKind
    resume_ids: list[RecordId] = Field(min_length=1, max_length=EXPORT_MAX_RESUMES)

    @model_validator(mode="after")
    def unique_ids(self):
        if len(self.resume_ids) != len(set(self.resume_ids)):
            raise ValueError("导出清单包含重复简历")
        return self
