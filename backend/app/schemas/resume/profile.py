from calendar import monthrange
from datetime import date
from decimal import Decimal
from typing import Annotated, Literal

from pydantic import (
    Field,
    StringConstraints,
    model_validator,
)

from app.common.util.knowledge_code import code_pattern
from app.schemas.common.identifiers import RecordId
from app.schemas.common.model import (
    ApiModel,
    LongText,
    Name,
    Precision,
    RequiredName,
    Salary,
)


class FieldConflict(ValueError):
    """Fields to withhold together when the parser encounters a strict constraint."""

    def __init__(self, message: str, *fields: str):
        super().__init__(message)
        self.fields = fields


class Basic(ApiModel):
    """简历基本信息与当前求职状态。"""

    name: str | None = Field(default=None, max_length=128, description="简历披露的姓名")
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
    ethnicity: str | None = Field(
        default=None, max_length=64, description="民族知识库标准名称"
    )
    ethnicity_raw: str | None = Field(
        default=None, max_length=64, description="民族原文"
    )
    ethnicity_code: str | None = Field(
        default=None, pattern=r"^[A-Z]{2}$", description="民族知识库标准编码"
    )
    birth_year: int | None = Field(
        default=None, ge=1900, le=2100, description="出生年份"
    )
    birth_month: int | None = Field(default=None, ge=1, le=12, description="出生月份")
    current_location: str | None = Field(
        default=None, max_length=128, description="地区知识库标准名称"
    )
    current_location_raw: str | None = Field(
        default=None, max_length=128, description="当前所在地原文"
    )
    current_city_code: str | None = Field(
        default=None, pattern=r"^[0-9]{1,12}$", description="当前城市行政区划代码"
    )
    work_duration_years: Decimal | None = Field(
        default=None,
        ge=0,
        le=100,
        max_digits=4,
        decimal_places=1,
        description="人工维护的档案工作年限；不替代画像从任职证据计算的整月数",
    )
    work_start_year: int | None = Field(
        default=None, ge=1900, le=2100, description="首次工作年份"
    )
    work_start_month: int | None = Field(
        default=None, ge=1, le=12, description="首次工作月份 缺失时取1月"
    )
    work_start_year_inferred: bool | None = Field(
        default=None, description="首次工作年份由工作经历推算"
    )
    total_work_months: int | None = Field(
        default=None,
        ge=0,
        le=65535,
        description="截至工作经历最近确认日，合并有效任职区间后的累计整月数",
    )
    birth_day: int | None = Field(default=None, ge=1, le=31, description="出生日期的日")
    native_place: str | None = Field(
        default=None, max_length=128, description="籍贯原文"
    )
    political_status: str | None = Field(
        default=None, max_length=64, description="政治面貌原文"
    )
    source_location_note: str | None = Field(
        default=None, max_length=128, description="原始证据位置的补充说明"
    )

    @model_validator(mode="after")
    def valid_birth_day(self):
        if self.birth_day is not None and (
            self.birth_year is None
            or self.birth_month is None
            or self.birth_day > monthrange(self.birth_year, self.birth_month)[1]
        ):
            fields = (
                ("birthMonth", "birthDay") if self.birth_year is None else ("birthDay",)
            )
            raise FieldConflict("出生日期需包含有效的年、月、日", *fields)
        return self

    @model_validator(mode="after")
    def valid_work_start_month(self):
        if self.work_start_month is not None and self.work_start_year is None:
            raise FieldConflict("填写首次工作月份时须同时填写年份", "workStartMonth")
        return self


class Contact(ApiModel):
    """单个联系方式及其类型。"""

    contact_type: Literal[1, 2, 3] = Field(
        description="联系方式类型，1 电话、2 邮箱、3 微信"
    )
    value: Annotated[
        str, StringConstraints(strip_whitespace=True, min_length=1, max_length=320)
    ] = Field(description="原始联系方式，按联系方式类型校验")


class Dated(ApiModel):
    """保留原始精度的起止日期区间。"""

    is_ongoing: bool | None = Field(
        default=None, description="是否持续至今，为真时不填结束时间"
    )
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

    @model_validator(mode="after")
    def valid_dates(self):
        for side, value, precision in (
            ("start", self.start_date, self.start_precision),
            ("end", self.end_date, self.end_precision),
        ):
            fields = (side + "Date", side + "Precision")
            if (value is None) != (precision is None):
                raise FieldConflict("日期与精度必须成对填写", *fields)
            if value and (
                (precision == 1 and (value.month, value.day) != (1, 1))
                or (precision == 2 and value.day != 1)
            ):
                raise FieldConflict("日期必须使用所选期间的首日", *fields)
        if self.is_ongoing and self.end_date is not None:
            raise FieldConflict(
                "至今的经历不应填写结束日期", "isOngoing", "endDate", "endPrecision"
            )
        if self.start_date and self.end_date:
            end = self.end_date
            if self.end_precision == 1:
                end = end.replace(month=12, day=31)
            if self.end_precision == 2:
                end = end.replace(day=monthrange(end.year, end.month)[1])
            if self.start_date > end:
                raise FieldConflict(
                    "起始日期不能晚于结束日期",
                    "startDate",
                    "startPrecision",
                    "endDate",
                    "endPrecision",
                )
        return self


class Education(Dated):
    """一段教育经历及学位信息。"""

    school_id: RecordId | None = Field(default=None, description="院校 ID")
    school_name: Name | None = Field(default=None, description="院校名称")
    major_name: Name | None = Field(default=None, description="专业名称")
    major_concept_code: str | None = Field(
        default=None, pattern=code_pattern("major"), description="标准专业编码"
    )
    degree_name: str | None = Field(default=None, max_length=80, description="学位名称")
    education_level: Literal[1, 2, 3, 4, 5, 6] | None = Field(
        default=None,
        description="学历层次 1 高中及以下、2 大专、3 本科、4 硕士、5 博士、6 其他、空值表示未记录或不能确认",
    )
    is_full_time: bool | None = Field(
        default=None, description="是否全日制学习，未披露时为空"
    )
    is_unified_admission: bool | None = Field(
        default=None, description="统招为 true，非统招为 false，未披露为 null"
    )
    coursework: LongText | None = Field(default=None, description="主修课程原文")
    activity_description: LongText | None = Field(
        default=None, description="学习和校园经历"
    )


IntentPreference = Literal["preferred", "acceptable", "excluded", "unspecified"]


class Intent(ApiModel):
    """一组求职意向、地区和薪资要求。"""

    is_primary: bool = Field(default=False, description="是否为主要记录")
    expected_title: Name | None = Field(default=None, description="期望职位")
    expected_position_concept_code: str | None = Field(
        default=None,
        pattern=code_pattern("position"),
        description="期望岗位对应的标准职位编码",
    )
    expected_city: str | None = Field(
        default=None, max_length=128, description="期望城市对应的地区知识库标准名称"
    )
    expected_city_raw: str | None = Field(
        default=None, max_length=128, description="期望城市原文"
    )
    expected_city_code: str | None = Field(
        default=None, pattern=r"^[0-9]{6}$", description="地区知识库的标准行政区划代码"
    )
    expected_industry: str | None = Field(
        default=None, max_length=128, description="期望行业"
    )
    expected_industry_concept_code: str | None = Field(
        default=None,
        pattern=code_pattern("industry"),
        description="期望行业对应的标准行业编码",
    )
    expected_function: str | None = Field(
        default=None, max_length=128, description="简历所述期望职能名称"
    )
    expected_function_concept_code: str | None = Field(
        default=None,
        pattern=code_pattern("function"),
        description="期望职能对应的标准职能编码",
    )
    expected_job_type: Literal[1, 2, 3, 4] | None = Field(
        default=None,
        description="期望工作性质 1 全职、2 兼职、3 实习、4 不限、空值表示未记录或不能确认",
    )
    salary_text: str | None = Field(
        default=None, max_length=128, description="期望薪资原文"
    )
    salary_min: Salary | None = Field(
        default=None, description="薪资范围下限，币种和周期见同组字段"
    )
    salary_max: Salary | None = Field(
        default=None, description="薪资范围上限，币种和周期见同组字段"
    )
    salary_currency: str | None = Field(
        default=None, pattern=r"^[A-Z]{3}$", description="币种代码"
    )
    salary_period: Literal[1, 2, 3, 4] | None = Field(
        default=None, description="计薪周期 1 按月、2 按年、3 按日、4 按小时、NULL 未知"
    )
    salary_months: int | None = Field(
        default=None, ge=1, le=255, description="年薪月数"
    )
    notice_period_days: int | None = Field(
        default=None, ge=0, le=65535, description="到岗所需天数 0 随时"
    )
    work_arrangement: str | None = Field(
        default=None, max_length=128, description="候选人明确说明的工作安排"
    )
    preference_note: str | None = Field(
        default=None, max_length=500, description="属于该意向的限制或偏好原文"
    )
    available_on: date | None = Field(
        default=None, description="候选人明确说明的最早到岗日期"
    )
    reported_on: date | None = Field(
        default=None, description="候选人明确注明的该意向日期"
    )
    preference: IntentPreference | None = Field(
        default=None,
        description="求职意向偏好，preferred 首选、acceptable 可接受、excluded 明确排除、unspecified 未表态、空值表示未记录",
    )
    night_shift_acceptance: bool | None = Field(
        default=None, description="是否接受夜班，未说明时为空"
    )
    rotating_shift_acceptance: bool | None = Field(
        default=None, description="是否接受轮班，未说明时为空"
    )
    travel_acceptance: bool | None = Field(
        default=None, description="是否接受出差，未说明时为空"
    )
    on_site_assignment_acceptance: bool | None = Field(
        default=None, description="是否接受驻场，未说明时为空"
    )
    max_travel_days_per_month: int | None = Field(
        default=None, ge=0, le=31, description="每月可接受出差天数上限"
    )

    @model_validator(mode="after")
    def valid_salary(self):
        if (
            self.salary_min is not None
            and self.salary_max is not None
            and self.salary_min > self.salary_max
        ):
            raise FieldConflict("薪资下限不能大于上限", "salaryMin", "salaryMax")
        if self.travel_acceptance is False and self.max_travel_days_per_month:
            raise FieldConflict(
                "不接受出差时，每月可出差天数须为空或 0",
                "travelAcceptance",
                "maxTravelDaysPerMonth",
            )
        return self


class Work(Dated):
    """一段任职经历及本人职责和成果。"""

    company_id: RecordId | None = Field(default=None, description="公司 ID")
    company_name: Name | None = Field(default=None, description="企业名称")
    position_title: Name | None = Field(default=None, description="职位名称")
    position_concept_code: str | None = Field(
        default=None,
        pattern=code_pattern("position"),
        description="该段任职对应的标准职位编码",
    )
    role_name: Name | None = Field(default=None, description="角色名称")
    industry_name: str | None = Field(
        default=None, max_length=128, description="行业名称"
    )
    industry_concept_code: str | None = Field(
        default=None, pattern=code_pattern("industry"), description="归一后的行业编码"
    )
    function_name: str | None = Field(
        default=None, max_length=128, description="该段经历所述的实际职能名称"
    )
    function_concept_code: str | None = Field(
        default=None, pattern=code_pattern("function"), description="标准职能编码"
    )
    employment_type: Literal[1, 2, 3, 4, 5] | None = Field(
        default=None,
        description="雇佣类型 1 全职、2 兼职、3 实习、4 外包或派遣、5 自由职业、空值表示未记录或不能确认",
    )
    department_name: str | None = Field(
        default=None, max_length=128, description="部门"
    )
    work_city: str | None = Field(default=None, max_length=128, description="工作城市")
    team_size: int | None = Field(
        default=None, ge=0, le=4294967295, description="团队人数"
    )
    responsibilities: LongText | None = Field(default=None, description="职责")
    work_content: LongText | None = Field(default=None, description="工作内容")
    work_achievements: LongText | None = Field(default=None, description="工作成果")


class Project(Dated):
    """一段项目经历及其所属任职。"""

    work_index: int | None = Field(
        default=None, ge=0, description="所属任职在原简历工作经历中的序号"
    )
    project_name: Name | None = Field(default=None, description="项目名称")
    company_id: RecordId | None = Field(default=None, description="公司 ID")
    company_name: Name | None = Field(default=None, description="企业名称")
    position_title: Name | None = Field(default=None, description="职位名称")
    position_concept_code: str | None = Field(
        default=None,
        pattern=code_pattern("position"),
        description="该段任职对应的标准职位编码",
    )
    role_name: Name | None = Field(default=None, description="角色名称")
    industry_name: str | None = Field(
        default=None, max_length=128, description="行业名称"
    )
    industry_concept_code: str | None = Field(
        default=None, pattern=code_pattern("industry"), description="归一后的行业编码"
    )
    function_name: str | None = Field(
        default=None, max_length=128, description="该段经历所述的实际职能名称"
    )
    function_concept_code: str | None = Field(
        default=None, pattern=code_pattern("function"), description="标准职能编码"
    )
    responsibilities: LongText | None = Field(default=None, description="职责")
    project_content: LongText | None = Field(default=None, description="项目内容")
    project_achievements: LongText | None = Field(default=None, description="项目成果")
    tech_stack: LongText | None = Field(default=None, description="技术栈")


class Certificate(ApiModel):
    """一项证书或资质及有效期。"""

    certificate_id: RecordId | None = Field(default=None, description="标准证书 ID")
    certificate_name: RequiredName = Field(description="证书标准名称")
    issuer_name: Name | None = Field(default=None, description="授予单位")
    issued_on: date | None = Field(default=None, description="证书签发日期")
    valid_from: date | None = Field(default=None, description="有效期起始日期")
    valid_until: date | None = Field(default=None, description="有效期截止日期")
    perpetual: Literal[0, 1] | None = Field(
        default=None, description="有效期 0 非长期、1 长期"
    )
    credential_scope: str | None = Field(
        default=None, max_length=128, description="证照地域或许可范围原文"
    )
    validity_note: str | None = Field(
        default=None, max_length=128, description="历史证照有效期或状态原文"
    )

    @model_validator(mode="after")
    def valid_period(self):
        if self.perpetual and self.valid_until:
            raise FieldConflict(
                "长期有效的证书不应填写到期日期", "perpetual", "validUntil"
            )
        if self.valid_from and self.valid_until and self.valid_from > self.valid_until:
            raise FieldConflict(
                "证书有效期起始日期不能晚于到期日期", "validFrom", "validUntil"
            )
        return self


class Award(ApiModel):
    """奖励、荣誉和取得时间。"""

    award_name: RequiredName = Field(description="奖项或荣誉名称")
    issuer_name: Name | None = Field(default=None, description="授予单位")
    awarded_on: date | None = Field(default=None, description="获奖日期")
    valid_from: date | None = Field(default=None, description="有效期起始日期")
    valid_until: date | None = Field(default=None, description="有效期截止日期")
    perpetual: Literal[0, 1] | None = Field(
        default=None, description="有效期 0 非长期、1 长期"
    )
    description: str | None = Field(
        default=None, max_length=1000, description="业务说明"
    )

    @model_validator(mode="after")
    def valid_period(self):
        if self.perpetual and self.valid_until:
            raise FieldConflict(
                "长期有效的奖项不应填写到期日期", "perpetual", "validUntil"
            )
        if self.valid_from and self.valid_until and self.valid_from > self.valid_until:
            raise FieldConflict(
                "有效期起始日期不能晚于到期日期", "validFrom", "validUntil"
            )
        return self


class Language(ApiModel):
    """语言能力及等级。"""

    language_name: str = Field(min_length=1, max_length=96, description="语言名称")
    ability_name: str | None = Field(
        default=None, max_length=64, description="原文标注的语言能力维度"
    )
    concept_code: str | None = Field(
        default=None,
        pattern=code_pattern("language"),
        description="引用的标准知识词条编码",
    )
    proficiency_code: int = Field(
        default=0,
        ge=0,
        le=5,
        description="熟练度 0 未知、1 了解、2 掌握、3 熟练、4 精通、5 专家",
    )
    proficiency_text: str | None = Field(
        default=None, max_length=64, description="语言等级原文"
    )
    valid_until: date | None = Field(default=None, description="有效期截止日期")


class Skill(ApiModel):
    """简历中本人披露的单项技能。"""

    skill_type: Literal[1, 2] = Field(description="技能类别")
    skill_name: RequiredName = Field(description="技能或工具名称")
    concept_code: str | None = Field(
        default=None,
        pattern=code_pattern("skill"),
        description="引用的标准知识词条编码",
    )
    proficiency_code: int = Field(
        default=0,
        ge=0,
        le=5,
        description="熟练度 0 未知、1 了解、2 掌握、3 熟练、4 精通、5 专家",
    )
    archive_proficiency_code: Literal[0, 1, 2, 3] | None = Field(
        default=None, description="当前档案记录的熟练程度编码"
    )
    years_of_experience: Decimal | None = Field(
        default=None, ge=0, max_digits=4, decimal_places=1, description="使用年限"
    )
    last_used_date: date | None = Field(default=None, description="最近使用日期")


class Evaluation(ApiModel):
    """简历中的自我评价与补充信息。"""

    strengths: LongText | None = Field(default=None, description="已有证据支持的优势")
    weaknesses: LongText | None = Field(
        default=None, description="能力不足或需补充证据的事项"
    )
    specialties: LongText | None = Field(default=None, description="本人披露的专业特长")
    hobbies: LongText | None = Field(default=None, description="个人兴趣爱好")
    summary: LongText | None = Field(default=None, description="业务摘要")


class Link(ApiModel):
    """一项作品或个人主页链接。"""

    link_type: Literal[1, 2, 3, 4, 5] = Field(
        description="链接类型 1 个人主页、2 GitHub、3 作品集、4 论文或专利、5 其他"
    )
    title: Name | None = Field(default=None, description="作品或链接标题")
    file_id: str | None = Field(
        default=None, min_length=1, max_length=128, description="原始文件标识"
    )
    file_name: str | None = Field(
        default=None, max_length=256, description="原始文件名称"
    )
    url: str | None = Field(
        default=None,
        min_length=8,
        max_length=1024,
        pattern=r"(?i)^https?://[^\s]+$",
        description="链接地址",
    )

    @model_validator(mode="after")
    def require_file_or_url(self):
        if not self.file_id and not self.url:
            raise FieldConflict("个人作品应填写文件 ID 或链接地址", "url")
        return self


class ResumeProfile(ApiModel):
    """按章节组织的完整简历档案。"""

    basic: Basic = Field(default_factory=Basic, description="简历基本资料")
    contacts: list[Contact] = Field(
        default_factory=list, max_length=30, description="档案中的联系方式"
    )
    education: list[Education] = Field(
        default_factory=list, max_length=100, description="教育经历"
    )
    intents: list[Intent] = Field(
        default_factory=list, max_length=30, description="按组保存的求职意向"
    )
    work: list[Work] = Field(
        default_factory=list, max_length=100, description="任职经历"
    )
    projects: list[Project] = Field(
        default_factory=list, max_length=100, description="项目经历列表"
    )
    certificates: list[Certificate] = Field(
        default_factory=list, max_length=100, description="证书或资质记录"
    )
    awards: list[Award] = Field(
        default_factory=list, max_length=100, description="奖励、荣誉或证书明细"
    )
    languages: list[Language] = Field(
        default_factory=list, max_length=100, description="语种与语言能力明细"
    )
    skills: list[Skill] = Field(
        default_factory=list, max_length=150, description="技能明细"
    )
    evaluation: Evaluation = Field(
        default_factory=Evaluation, description="自我评价及补充说明"
    )
    links: list[Link] = Field(
        default_factory=list, max_length=100, description="作品或个人主页链接"
    )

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
