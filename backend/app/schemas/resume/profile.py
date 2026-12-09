from calendar import monthrange
from datetime import date
from decimal import Decimal
from typing import Annotated, Literal

from pydantic import (
    AfterValidator,
    BaseModel,
    ConfigDict,
    Field,
    StringConstraints,
    model_validator,
)
from pydantic.alias_generators import to_camel


def _signed_bigint(value: str) -> str:
    if int(value) >= 2**63:
        raise ValueError("ID 超出范围")
    return value


RecordId = Annotated[
    str,
    StringConstraints(pattern=r"^[1-9][0-9]{0,18}$"),
    AfterValidator(_signed_bigint),
]
Reason = Annotated[
    str, StringConstraints(strip_whitespace=True, min_length=1, max_length=1000)
]
Name = Annotated[str, StringConstraints(strip_whitespace=True, max_length=192)]
RequiredName = Annotated[Name, StringConstraints(min_length=1)]
LongText = Annotated[str, StringConstraints(max_length=16000)]
Salary = Annotated[Decimal, Field(ge=0, max_digits=12, decimal_places=2)]
Precision = Literal[1, 2, 3]


class ResumeData(BaseModel):
    model_config = ConfigDict(
        alias_generator=to_camel, populate_by_name=True, extra="forbid"
    )


class Basic(ResumeData):
    name: str | None = Field(default=None, max_length=128)
    gender_code: Literal[1, 2, 3] | None = Field(
        default=None, description="1 男、2 女、3 未知。解析缺值时以 3 保存"
    )
    reported_age: int | None = Field(
        default=None,
        strict=True,
        ge=0,
        le=120,
        description="简历原文明确披露的年龄，保留原值",
    )
    ethnicity: str | None = Field(default=None, max_length=64)
    ethnicity_raw: str | None = Field(default=None, max_length=64)
    ethnicity_code: str | None = Field(default=None, pattern=r"^[A-Z]{2}$")
    birth_year: int | None = Field(default=None, ge=1900, le=2100)
    birth_month: int | None = Field(default=None, ge=1, le=12)
    current_location: str | None = Field(default=None, max_length=128)
    current_location_raw: str | None = Field(default=None, max_length=128)
    current_city_code: str | None = Field(default=None, pattern=r"^[0-9]{1,12}$")
    work_duration_years: Decimal | None = Field(
        default=None, ge=0, le=100, max_digits=4, decimal_places=1,
        description="人工维护的档案工作年限；不替代画像从任职证据计算的整月数",
    )
    work_start_year: int | None = Field(default=None, ge=1900, le=2100)
    work_start_month: int | None = Field(default=None, ge=1, le=12)
    work_start_year_inferred: bool | None = Field(
        default=None, description="首次工作年份由工作经历推算"
    )
    total_work_months: int | None = Field(
        default=None,
        ge=0,
        le=65535,
        description="保存档案时由有效任职区间合并计算的累计整月数",
    )
    birth_day: int | None = Field(default=None, ge=1, le=31)
    native_place: str | None = Field(default=None, max_length=128)
    political_status: str | None = Field(default=None, max_length=64)
    source_location_note: str | None = Field(default=None, max_length=128)

    @model_validator(mode="after")
    def valid_birth_day(self):
        if self.birth_day is not None and (
            self.birth_year is None
            or self.birth_month is None
            or self.birth_day > monthrange(self.birth_year, self.birth_month)[1]
        ):
            raise ValueError("出生日期需包含有效的年、月、日")
        return self

    @model_validator(mode="after")
    def valid_work_start_month(self):
        if self.work_start_month is not None and self.work_start_year is None:
            raise ValueError("填写首次工作月份时须同时填写年份")
        return self


class Contact(ResumeData):
    contact_type: Literal[1, 2, 3]
    value: Annotated[
        str, StringConstraints(strip_whitespace=True, min_length=1, max_length=320)
    ]


class Dated(ResumeData):
    is_ongoing: bool | None = None
    start_date: date | None = None
    start_precision: Precision | None = None
    end_date: date | None = None
    end_precision: Precision | None = None

    @model_validator(mode="after")
    def valid_dates(self):
        for value, precision in (
            (self.start_date, self.start_precision),
            (self.end_date, self.end_precision),
        ):
            if (value is None) != (precision is None):
                raise ValueError("日期与精度必须成对填写")
            if value and (
                (precision == 1 and (value.month, value.day) != (1, 1))
                or (precision == 2 and value.day != 1)
            ):
                raise ValueError("日期必须使用所选期间的首日")
        if self.is_ongoing and self.end_date is not None:
            raise ValueError("至今的经历不应填写结束日期")
        if self.start_date and self.end_date:
            end = self.end_date
            if self.end_precision == 1:
                end = end.replace(month=12, day=31)
            if self.end_precision == 2:
                end = end.replace(day=monthrange(end.year, end.month)[1])
            if self.start_date > end:
                raise ValueError("起始日期不能晚于结束日期")
        return self


class Education(Dated):
    school_id: RecordId | None = None
    school_name: Name | None = None
    major_name: Name | None = None
    major_concept_code: str | None = Field(default=None, max_length=8)
    degree_name: str | None = Field(default=None, max_length=80)
    education_level: Literal[1, 2, 3, 4, 5, 6] | None = None
    is_full_time: bool | None = None
    is_unified_admission: bool | None = Field(
        default=None, description="统招为 true，非统招为 false，未披露为 null"
    )
    coursework: LongText | None = None
    activity_description: LongText | None = None


IntentPreference = Literal["preferred", "acceptable", "excluded", "unspecified"]


class Intent(ResumeData):
    is_primary: bool = False
    expected_title: Name | None = None
    expected_position_concept_code: str | None = Field(
        default=None, pattern=r"^ZW[0-9]{6}$"
    )
    expected_city: str | None = Field(default=None, max_length=128)
    expected_city_raw: str | None = Field(default=None, max_length=128)
    expected_city_code: str | None = Field(
        default=None, pattern=r"^[0-9]{6}$", description="地区知识库的标准行政区划代码"
    )
    expected_industry: str | None = Field(default=None, max_length=128)
    expected_industry_concept_code: str | None = Field(
        default=None, pattern=r"^HY[0-9]{6}$"
    )
    expected_function: str | None = Field(default=None, max_length=128)
    expected_function_concept_code: str | None = Field(
        default=None, pattern=r"^[0-9A-Z]{8}$"
    )
    expected_job_type: Literal[1, 2, 3, 4] | None = None
    salary_text: str | None = Field(default=None, max_length=128)
    salary_min: Salary | None = None
    salary_max: Salary | None = None
    salary_currency: str | None = Field(default=None, pattern=r"^[A-Z]{3}$")
    salary_period: Literal[1, 2, 3, 4] | None = None
    salary_months: int | None = Field(default=None, ge=1, le=255)
    notice_period_days: int | None = Field(default=None, ge=0, le=65535)
    work_arrangement: str | None = Field(default=None, max_length=128)
    preference_note: str | None = Field(default=None, max_length=500)
    available_on: date | None = None
    reported_on: date | None = None
    preference: IntentPreference | None = None
    night_shift_acceptance: bool | None = None
    rotating_shift_acceptance: bool | None = None
    travel_acceptance: bool | None = None
    on_site_assignment_acceptance: bool | None = None
    max_travel_days_per_month: int | None = Field(default=None, ge=0, le=31)

    @model_validator(mode="after")
    def valid_salary(self):
        if (
            self.salary_min is not None
            and self.salary_max is not None
            and self.salary_min > self.salary_max
        ):
            raise ValueError("薪资下限不能大于上限")
        if self.travel_acceptance is False and self.max_travel_days_per_month:
            raise ValueError("不接受出差时，每月可出差天数须为空或 0")
        return self


class Work(Dated):
    company_id: RecordId | None = None
    company_name: Name | None = None
    position_title: Name | None = None
    position_concept_code: str | None = Field(default=None, pattern=r"^ZW[0-9]{6}$")
    role_name: Name | None = None
    industry_name: str | None = Field(default=None, max_length=128)
    industry_concept_code: str | None = Field(default=None, pattern=r"^HY[0-9]{6}$")
    function_name: str | None = Field(default=None, max_length=128)
    function_concept_code: str | None = Field(default=None, pattern=r"^[0-9A-Z]{8}$")
    employment_type: Literal[1, 2, 3, 4, 5] | None = None
    department_name: str | None = Field(default=None, max_length=128)
    work_city: str | None = Field(default=None, max_length=128)
    team_size: int | None = Field(default=None, ge=0, le=4294967295)
    responsibilities: LongText | None = None
    work_content: LongText | None = None
    work_achievements: LongText | None = None


class Project(Dated):
    work_index: int | None = Field(default=None, ge=0)
    project_name: Name | None = None
    company_id: RecordId | None = None
    company_name: Name | None = None
    position_title: Name | None = None
    position_concept_code: str | None = Field(default=None, pattern=r"^ZW[0-9]{6}$")
    role_name: Name | None = None
    industry_name: str | None = Field(default=None, max_length=128)
    industry_concept_code: str | None = Field(default=None, pattern=r"^HY[0-9]{6}$")
    function_name: str | None = Field(default=None, max_length=128)
    function_concept_code: str | None = Field(default=None, pattern=r"^[0-9A-Z]{8}$")
    responsibilities: LongText | None = None
    project_content: LongText | None = None
    project_achievements: LongText | None = None
    tech_stack: LongText | None = None


class Certificate(ResumeData):
    certificate_id: RecordId | None = None
    certificate_name: RequiredName
    issuer_name: Name | None = None
    issued_on: date | None = None
    valid_from: date | None = None
    valid_until: date | None = None
    perpetual: Literal[0, 1] | None = None
    credential_scope: str | None = Field(default=None, max_length=128)
    validity_note: str | None = Field(default=None, max_length=128)

    @model_validator(mode="after")
    def valid_period(self):
        if self.perpetual and self.valid_until:
            raise ValueError("长期有效的证书不应填写到期日期")
        if self.valid_from and self.valid_until and self.valid_from > self.valid_until:
            raise ValueError("证书有效期起始日期不能晚于到期日期")
        return self


class Award(ResumeData):
    award_name: RequiredName
    issuer_name: Name | None = None
    awarded_on: date | None = None
    valid_from: date | None = None
    valid_until: date | None = None
    perpetual: Literal[0, 1] | None = None
    description: str | None = Field(default=None, max_length=1000)

    @model_validator(mode="after")
    def valid_period(self):
        if self.perpetual and self.valid_until:
            raise ValueError("长期有效的奖项不应填写到期日期")
        if self.valid_from and self.valid_until and self.valid_from > self.valid_until:
            raise ValueError("有效期起始日期不能晚于到期日期")
        return self


class Language(ResumeData):
    language_name: str = Field(min_length=1, max_length=96)
    ability_name: str | None = Field(default=None, max_length=64)
    concept_code: str | None = Field(default=None, max_length=64)
    proficiency_code: int = Field(default=0, ge=0, le=5)
    proficiency_text: str | None = Field(default=None, max_length=64)
    valid_until: date | None = None


class Skill(ResumeData):
    skill_type: Literal[1, 2]
    skill_name: RequiredName
    concept_code: str | None = Field(default=None, max_length=64)
    proficiency_code: int = Field(default=0, ge=0, le=5)
    archive_proficiency_code: Literal[0, 1, 2, 3] | None = None
    years_of_experience: Decimal | None = Field(
        default=None, ge=0, max_digits=4, decimal_places=1
    )
    last_used_date: date | None = None


class Evaluation(ResumeData):
    strengths: LongText | None = None
    weaknesses: LongText | None = None
    specialties: LongText | None = None
    hobbies: LongText | None = None
    summary: LongText | None = None


class Link(ResumeData):
    link_type: Literal[1, 2, 3, 4, 5]
    title: Name | None = None
    file_id: str | None = Field(default=None, min_length=1, max_length=128)
    file_name: str | None = Field(default=None, max_length=256)
    url: str | None = Field(default=None, min_length=8, max_length=1024, pattern=r"(?i)^https?://[^\s]+$")

    @model_validator(mode="after")
    def require_file_or_url(self):
        if not self.file_id and not self.url:
            raise ValueError("个人作品应填写文件 ID 或链接地址")
        return self


class ResumeProfile(ResumeData):
    basic: Basic = Field(default_factory=Basic)
    contacts: list[Contact] = Field(default_factory=list, max_length=30)
    education: list[Education] = Field(default_factory=list, max_length=100)
    intents: list[Intent] = Field(default_factory=list, max_length=30)
    work: list[Work] = Field(default_factory=list, max_length=100)
    projects: list[Project] = Field(default_factory=list, max_length=100)
    certificates: list[Certificate] = Field(default_factory=list, max_length=100)
    awards: list[Award] = Field(default_factory=list, max_length=100)
    languages: list[Language] = Field(default_factory=list, max_length=100)
    skills: list[Skill] = Field(default_factory=list, max_length=150)
    evaluation: Evaluation = Field(default_factory=Evaluation)
    links: list[Link] = Field(default_factory=list, max_length=100)

    @model_validator(mode="after")
    def valid_relationships(self):
        if any(
            item.work_index is not None and item.work_index >= len(self.work)
            for item in self.projects
        ):
            raise ValueError("项目必须关联同一份档案的工作经历")
        if sum(item.is_primary for item in self.intents) > 1:
            raise ValueError("最多允许一个主要求职意向")
        return self
