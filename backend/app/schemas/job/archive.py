"""Typed workbench input and output for jobs and their current archive."""

from datetime import date, datetime, time
from decimal import Decimal
from re import fullmatch
from typing import Annotated, Literal

from pydantic import (
    AfterValidator,
    AliasChoices,
    AwareDatetime,
    Field,
    JsonValue,
    SecretStr,
    StringConstraints,
    field_validator,
    model_validator,
)

from app.common.constants.job_constants import MAX_JOB_TEXT
from app.common.enums.job_enums import (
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
from app.common.util.knowledge_code import code_pattern
from app.schemas.common.identifiers import RecordId
from app.schemas.common.model import ApiModel
from app.schemas.common.request import PageRequest
from app.schemas.common.response import Page


def _job_display_notice(value: str) -> str:
    # Only system notices need wording updates when loading older records.
    return value.replace("职位", "岗位")


JobNotice = Annotated[str, AfterValidator(_job_display_notice)]
UInt = Annotated[int, Field(strict=True, ge=0, le=2**32 - 1)]
UShort = Annotated[int, Field(strict=True, ge=0, le=65535)]
PositiveShort = Annotated[int, Field(strict=True, ge=1, le=65535)]
Salary = Annotated[Decimal, Field(ge=0, max_digits=12, decimal_places=2)]
Duration = Annotated[Decimal, Field(gt=0, max_digits=6, decimal_places=2)]
Coefficient = Annotated[Decimal, Field(ge=0, max_digits=8, decimal_places=4)]
ListItem = Annotated[
    str, StringConstraints(strip_whitespace=True, min_length=1, max_length=16000)
]
Benefit = Annotated[
    str,
    StringConstraints(
        strip_whitespace=True, min_length=1, max_length=500, pattern=r"^[^\n\r]+$"
    ),
]
Code = Annotated[str, StringConstraints(pattern=r"^[a-zA-Z0-9._-]{1,12}$")]
Text = Annotated[str, StringConstraints(max_length=16000)]
Title = Annotated[
    str, StringConstraints(strip_whitespace=True, min_length=1, max_length=192)
]


class JobSearch(PageRequest, ApiModel):
    """岗位列表筛选和分页参数。"""

    q: str = Field(default="", max_length=128, description="岗位列表查询关键词")
    status: JobStatus | Literal["ended"] | None = Field(
        default=None,
        description="按 job.status 筛选，ended 合并查询暂停、已关闭和已满员",
    )
    parse_status: JobParseStatus | None = Field(
        default=None,
        description="兼容旧筛选，1 对应 status=6，2 对应 status=7，与 status 互斥",
    )
    city: str | None = Field(
        default=None, max_length=128, description="所在城市名称或检索条件"
    )
    employment_type: EmploymentType | None = Field(
        default=None,
        description="雇佣类型 1 全职、2 兼职、3 实习、4 外包或派遣、5 自由职业、空值表示未记录或不能确认",
    )
    work_mode: WorkMode | None = Field(
        default=None, description="办公方式 1 现场、2 混合、3 远程"
    )
    updated_from: AwareDatetime | None = Field(
        default=None, description="最后修改时间范围起点"
    )
    updated_to: AwareDatetime | None = Field(
        default=None, description="最后修改时间范围终点"
    )

    @property
    def filtered_statuses(self) -> tuple[JobStatus, ...]:
        if self.parse_status == JobParseStatus.PENDING:
            return (JobStatus.PENDING,)
        if self.parse_status == JobParseStatus.RUNNING:
            return (JobStatus.PARSING,)
        if self.status == "ended":
            return (JobStatus.PAUSED, JobStatus.CLOSED, JobStatus.FILLED)
        return (self.status,) if self.status is not None else ()

    @model_validator(mode="after")
    def valid_filters(self):
        if self.parse_status is not None:
            if self.status is not None:
                raise ValueError("请分别按解析进度或招聘状态筛选")
            if self.parse_status not in (
                JobParseStatus.PENDING,
                JobParseStatus.RUNNING,
            ):
                raise ValueError("解析进度仅支持待解析或解析中")
        if (
            self.updated_from
            and self.updated_to
            and self.updated_from >= self.updated_to
        ):
            raise ValueError("开始时间必须早于结束时间")
        return self


class JobProfileFields(ApiModel):
    """岗位基本信息、招聘计划与缺口。"""

    title: Title | None = Field(default=None, description="展示标题")
    title_concept_code: str | None = Field(
        pattern=code_pattern("position"),
        default=None,
        description="岗位名称归一后的标准职位编码",
    )
    source_job_no: str | None = Field(
        default=None, max_length=128, description="来源岗位编号"
    )
    company_name: str | None = Field(
        default=None, max_length=192, description="企业名称"
    )
    work_city: str | None = Field(default=None, max_length=386, description="工作城市")
    work_city_code: Code | None = Field(
        default=None, description="工作城市的行政区划编码"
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
    industry_concept_code: str | None = Field(
        pattern=code_pattern("industry"), default=None, description="归一后的行业编码"
    )
    industry_name: str | None = Field(
        default=None, max_length=192, description="行业名称"
    )
    standard_title: str | None = Field(
        default=None, max_length=192, description="归一后的职位名称"
    )
    standard_industry: str | None = Field(
        default=None, max_length=192, description="归一后的行业"
    )
    summary_text: str | None = Field(
        default=None, max_length=100, description="当前对象的摘要"
    )
    responsibilities: list[ListItem] | None = Field(
        default=None, max_length=100, description="职责"
    )
    work_context: list[ListItem] | None = Field(
        default=None, max_length=100, description="其他作业场景说明，字符串数组"
    )
    qualification_text: Text | None = Field(
        default=None, description="任职资格原文"
    )  # Legacy parser/snapshot input.
    qualification_summary: str | None = Field(
        default=None, max_length=100, description="任职资格摘要"
    )
    qualifications: list[ListItem] | None = Field(
        default=None, max_length=100, description="有序任职资格，字符串数组"
    )
    qualification_notes: Text | None = Field(
        default=None, description="任职资格其他说明"
    )
    content_summary: str | None = Field(
        default=None, max_length=100, description="工作内容摘要"
    )
    content_items: list[ListItem] | None = Field(
        default=None, max_length=100, description="有序工作内容，字符串数组"
    )
    content_notes: Text | None = Field(default=None, description="其他工作内容说明")
    planned_headcount: UInt | None = Field(default=None, description="计划招聘人数")
    urgency: JobUrgency | None = Field(
        default=None, description="紧急程度 1 普通、2 紧急、3 特急"
    )
    recruitment_purpose: RecruitmentPurpose | None = Field(
        default=None, description="招聘性质 1 实际需求、2 人才储备"
    )
    employment_type: EmploymentType | None = Field(
        default=None,
        description="雇佣类型 1 全职、2 兼职、3 实习、4 外包或派遣、5 自由职业、空值表示未记录或不能确认",
    )
    work_mode: WorkMode | None = Field(
        default=None, description="办公方式 1 现场、2 混合、3 远程"
    )
    expected_start_date: date | None = Field(default=None, description="预计到岗日期")
    schedule_text: Text | None = Field(default=None, description="时间安排原文")
    position_coefficient: Coefficient | None = Field(
        default=None, description="岗位系数"
    )
    performance_coefficient: Coefficient | None = Field(
        default=None, description="绩效系数"
    )
    job_notes: Text | None = Field(default=None, description="其他岗位职责补充说明")
    salary_notes: Text | None = Field(default=None, description="薪资补充说明")
    benefit_notes: Text | None = Field(default=None, description="福利补充说明")
    benefits: list[Benefit] | None = Field(
        default=None, max_length=100, description="福利标签字符串数组，每项为项目/说明"
    )
    valid_until: datetime | None = Field(default=None, description="有效期截止日期")


class JobWorkAddressFields(ApiModel):
    """一处工作地点及行政区划。"""

    sort_order: UShort = Field(description="同一父记录下的稳定排序序号")
    work_city: str | None = Field(default=None, max_length=386, description="工作城市")
    province_code: Code | None = Field(default=None, description="省级行政区划代码")
    city_code: Code | None = Field(default=None, description="市级行政区划代码")
    district_code: Code | None = Field(default=None, description="区县级行政区划代码")
    province_name: str | None = Field(
        default=None, max_length=128, description="工作省份"
    )
    city_name: str | None = Field(default=None, max_length=128, description="工作城市")
    district_name: str | None = Field(
        default=None, max_length=128, description="工作区县"
    )
    location_text: str | None = Field(
        default=None, max_length=300, description="工作地点原文"
    )
    address_detail: str | None = Field(
        default=None, max_length=300, description="详细工作地址"
    )


class JobEmploymentPlanFields(ApiModel):
    """试用、试岗或培训安排。"""

    stage_type: Literal[0, 1, 2, 3] = Field(
        description="阶段 0 通用说明、1 试用、2 试岗、3 培训"
    )
    summary_text: Text | None = Field(default=None, description="当前对象的摘要")
    duration_value: Duration | None = Field(default=None, description="时长数值")
    duration_unit: DurationUnit | None = Field(
        default=None,
        description="时长单位 1 小时、2 天、3 周、4 月、空值表示未记录或不能确认",
    )
    pay_policy: PayPolicy | None = Field(
        default=None,
        description="薪酬方式 1 无薪、2 有薪、3 按正式薪资、空值表示未记录或不能确认",
    )
    off_job_training: bool | None = Field(
        default=None, description="是否脱产培训，未记录或无法确认时为空"
    )
    pay_description: str | None = Field(
        default=None, max_length=500, description="该阶段薪酬说明"
    )
    assessment_items: list[ListItem] | None = Field(
        default=None, max_length=100, description="有序考核标准，字符串数组"
    )
    assessment_text: Text | None = Field(default=None, description="考核说明")
    notes: Text | None = Field(default=None, description="补充备注")

    @model_validator(mode="after")
    def check_stage(self):
        stage_fields = (
            self.duration_value,
            self.duration_unit,
            self.pay_policy,
            self.off_job_training,
            self.pay_description,
            self.assessment_items,
            self.assessment_text,
            self.notes,
        )
        if self.stage_type == 0 and (
            not self.summary_text or any(value is not None for value in stage_fields)
        ):
            raise ValueError("用工说明行只填写统一用工说明")
        if self.stage_type != 0 and self.summary_text is not None:
            raise ValueError("统一用工说明须填写在说明行")
        if (self.duration_value is None) != (self.duration_unit is None):
            raise ValueError("时长和单位必须一起填写")
        if (
            self.off_job_training is not None
            and self.stage_type != EmploymentStage.TRAINING
        ):
            raise ValueError("仅培训阶段可以设置是否脱产")
        return self


class JobOnboardingFields(ApiModel):
    """入职手续与材料要求。"""

    need_offer: bool | None = Field(
        default=None, description="是否需要发放录用通知，未记录或无法确认时为空"
    )
    items: list[ListItem] | None = Field(
        default=None, max_length=100, description="按办理顺序排列的入职事项"
    )
    notes: Text | None = Field(default=None, description="补充备注")


class JobInterviewFields(ApiModel):
    """单轮面试的时间、方式与要求。"""

    round_no: UShort = Field(description="面试轮次从 1 起算，0 表示通用说明")
    process_summary: Text | None = Field(
        default=None, description="跨轮次的统一面试说明"
    )
    mode: InterviewMode | None = Field(default=None, description="面试方式")
    contact_id: RecordId | None = Field(default=None, description="招聘联系人 ID")
    interviewer_role: str | None = Field(
        default=None, max_length=128, description="面试官的职责或岗位"
    )  # Legacy snapshots
    location_text: str | None = Field(
        default=None, max_length=300, description="工作地点原文"
    )
    schedule_text: str | None = Field(
        default=None, max_length=300, description="时间安排原文"
    )
    feedback_time: str | None = Field(
        default=None, max_length=300, description="面试反馈时间或相对时限"
    )
    feedback_days: UShort | None = Field(
        default=None, description="反馈期限，单位为天"
    )  # Legacy snapshots
    materials: Text | None = Field(default=None, description="面试材料")
    notes: Text | None = Field(default=None, description="补充备注")

    @model_validator(mode="after")
    def check_round(self):
        round_fields = (
            self.mode,
            self.contact_id,
            self.interviewer_role,
            self.location_text,
            self.schedule_text,
            self.feedback_time,
            self.feedback_days,
            self.materials,
            self.notes,
        )
        if self.round_no == 0 and (
            not self.process_summary or any(value is not None for value in round_fields)
        ):
            raise ValueError("面试说明行只填写统一面试说明")
        if self.round_no != 0 and self.process_summary is not None:
            raise ValueError("统一面试说明须填写在说明行")
        return self


class JobWorkTimeFields(ApiModel):
    """工作时段、休息与排班。"""

    schedule_text: Text | None = Field(default=None, description="时间安排原文")
    start_time: time | None = Field(default=None, description="本地上班时刻")
    end_time: time | None = Field(
        default=None, description="本地下班时刻，早于上班时刻表示跨午夜"
    )
    break_text: Text | None = Field(default=None, description="午休或工间休息时段说明")
    rest_text: Text | None = Field(default=None, description="休息安排说明")

    @field_validator("start_time", "end_time")
    @classmethod
    def local_clock_time(cls, clock):
        if clock is not None and (clock.tzinfo is not None or clock.microsecond):
            raise ValueError("工作时间须为无时区的本地时分秒")
        return clock


class JobContactFields(ApiModel):
    """招聘联系人公共字段。"""

    sort_order: UShort = Field(description="同一父记录下的稳定排序序号")
    interview_round_no: PositiveShort | None = Field(
        default=None, description="面试专属联系人对应本岗位轮次，空值为岗位共用"
    )
    contact_type: JobContactType | None = Field(
        default=None, description="岗位联系人在招聘流程中的角色"
    )
    name: str = Field(min_length=1, max_length=128, description="招聘联系人姓名")
    department: str | None = Field(default=None, max_length=128, description="部门")
    role_name: str | None = Field(default=None, max_length=128, description="角色名称")
    notes: str | None = Field(default=None, max_length=500, description="补充备注")


class JobContactInput(JobContactFields):
    """新增或修改岗位联系人。"""

    contact_id: RecordId | None = Field(default=None, description="招聘联系人 ID")
    phone: SecretStr | None = Field(default=None, description="联系电话")
    wechat: SecretStr | None = Field(default=None, description="微信联系方式")
    email: SecretStr | None = Field(default=None, description="电子邮箱")

    @field_validator("phone", "wechat", "email")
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
        if info.field_name == "email" and not fullmatch(
            r"[^\s@]+@[^\s@]+\.[^\s@]+", value
        ):
            raise ValueError("邮箱格式无效")
        if not value.isprintable():
            raise ValueError("联系方式包含不可用字符")
        return SecretStr(value)


class JobContact(JobContactFields):
    """岗位联系人展示信息。"""

    contact_id: RecordId | None = Field(default=None, description="招聘联系人 ID")
    has_phone: bool = Field(default=False, description="是否留有电话号码")
    has_wechat: bool = Field(default=False, description="是否留有微信联系方式")
    has_email: bool = Field(default=False, description="是否留有电子邮箱")


JOB_DETAIL_TABLES = {
    "work_time": "job_work_time",
    "work_addresses": "job_work_address",
    "work_plan": "job_plan",
    "onboarding": "job_onboarding",
    "interview": "job_interview",
    "contacts": "job_contact",
}


class JobProfileSections(ApiModel):
    """岗位档案的有序明细章节。"""

    work_time: list[JobWorkTimeFields] = Field(
        default_factory=list,
        max_length=1,
        validation_alias=AliasChoices(
            "workTime", "work_time", "workSchedule", "work_schedule"
        ),
        description="工作时间和休息安排",
    )
    work_addresses: list[JobWorkAddressFields] = Field(
        default_factory=list, max_length=100, description="有顺序的工作地点列表"
    )
    work_plan: list[JobEmploymentPlanFields] = Field(
        default_factory=list,
        max_length=4,
        validation_alias=AliasChoices(
            "workPlan", "work_plan", "employmentPlan", "employment_plan"
        ),
        description="用工与培训安排",
    )
    onboarding: list[JobOnboardingFields] = Field(
        default_factory=list, max_length=1, description="报到时间、地点与入职要求"
    )
    interview: list[JobInterviewFields] = Field(
        default_factory=list, max_length=101, description="面试安排"
    )
    contacts: list[JobContact] = Field(
        default_factory=list, max_length=100, description="档案中的联系方式"
    )

    @model_validator(mode="after")
    def check_duplicates(self):
        for rows, key in (
            (self.work_addresses, "sort_order"),
            (self.work_plan, "stage_type"),
            (self.interview, "round_no"),
            (self.contacts, "sort_order"),
        ):
            if len({getattr(row, key) for row in rows}) != len(rows):
                raise ValueError("同一模块中的序号或类型不能重复")
        return self


class JobProfileInputSections(JobProfileSections):
    """可编辑的岗位明细章节。"""

    contacts: list[JobContactInput] = Field(
        default_factory=list, max_length=100, description="档案中的联系方式"
    )


class JobProfileInput(ApiModel):
    """完整岗位档案录入内容。"""

    profile: JobProfileFields = Field(
        default_factory=JobProfileFields, description="结构化档案内容"
    )
    details: JobProfileInputSections = Field(
        default_factory=JobProfileInputSections, description="结构化明细"
    )


class PasteJob(ApiModel):
    """粘贴岗位原文并发起解析。"""

    text: str = Field(min_length=1, max_length=MAX_JOB_TEXT, description="业务原文")
    request_key: str = Field(
        pattern=r"^[A-Za-z0-9._-]{1,128}$",
        description="本次操作的幂等键，重试同一请求时保持不变",
    )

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


class JobPasteReceipt(ApiModel):
    """粘贴接入结果及解析任务定位。"""

    job_id: RecordId = Field(description="岗位 ID")
    source_id: RecordId = Field(description="来源记录标识")
    task_id: RecordId = Field(description="解析任务标识")
    batch_id: RecordId | None = Field(default=None, description="接入批次标识")


class JobEditRequest(ApiModel):
    """带编辑版本的岗位变更请求。"""

    edit_token: UInt = Field(
        description="读取档案时取得的并发编辑版本，提交变更时原样传回"
    )


class JobRecruitingChanges(ApiModel):
    """调整招聘状态和名额。"""

    status: JobStatus = Field(
        description="保留当前招聘状态或选择 allowedTransitions 中的目标状态，解析阶段由系统维护"
    )
    open_headcount: UInt | None = Field(default=None, description="当前待招人数")
    headcount_change_note: str | None = Field(
        default=None, max_length=2000, description="最近一次待招人数调整说明"
    )
    recruiting_started_on: date | None = Field(
        default=None, description="本轮招聘开始日期"
    )
    recruiting_ends_on: date | None = Field(
        default=None, description="本轮招聘截止日期"
    )


class UpdateRecruiting(JobRecruitingChanges, JobEditRequest):
    """带当前档案版本的招聘状态命令，供发布与档案保存共用。"""


class EditJob(JobProfileInput, JobEditRequest):
    """在同一事务中更新当前档案及招聘状态。"""

    recruiting: JobRecruitingChanges | None = Field(
        default=None, description="可选的招聘状态、缺口和日期修改；不传则不修改"
    )


class JobPublishTarget(JobEditRequest):
    """批量发布中的单个岗位及其版本。"""

    job_id: RecordId = Field(description="岗位 ID")


class PublishJobs(ApiModel):
    """一次提交的发布目标集合。"""

    jobs: list[JobPublishTarget] = Field(
        min_length=1, max_length=100, description="涉及的岗位列表"
    )

    @model_validator(mode="after")
    def check_duplicates(self):
        if len({int(item.job_id) for item in self.jobs}) != len(self.jobs):
            raise ValueError("同一岗位只能选择一次。")
        return self


class JobPublishResult(ApiModel):
    """岗位发布处理结果。"""

    job_id: RecordId = Field(description="岗位 ID")
    published: bool = Field(description="本次岗位是否发布成功")
    message: JobNotice | None = Field(
        default=None, description="可向用户展示的提示信息"
    )


class JobSummary(ApiModel):
    """岗位列表摘要和最新解析状态。"""

    id: RecordId = Field(description="岗位 ID")
    edit_token: int = Field(
        description="读取档案时取得的并发编辑版本，提交变更时原样传回"
    )
    status: JobStatus = Field(description="岗位当前状态，与 job.status 一致")
    allowed_transitions: list[JobStatus] = Field(
        description="详情可手动切换的目标状态，不含当前状态"
    )
    publish_blocker: str | None = Field(
        description="当前不能发布的原因，空值表示可发布"
    )
    open_headcount: int | None = Field(description="当前待招人数")
    headcount_change_note: str | None = Field(description="最近一次待招人数调整说明")
    recruiting_started_on: date | None = Field(description="本轮招聘开始日期")
    recruiting_ends_on: date | None = Field(
        default=None, description="本轮招聘截止日期"
    )
    has_archive: bool = Field(description="是否已经形成结构化档案")
    archive_confirmed: bool = Field(description="档案是否已确认入库")
    title: str | None = Field(description="展示标题")
    company_name: str | None = Field(description="企业名称")
    source_job_no: str | None = Field(description="来源岗位编号")
    work_city: str | None = Field(description="工作城市")
    salary_min: Decimal | None = Field(description="薪资范围下限，币种和周期见同组字段")
    salary_max: Decimal | None = Field(description="薪资范围上限，币种和周期见同组字段")
    salary_currency: str | None = Field(description="币种代码")
    salary_period: int | None = Field(
        description="计薪周期 1 按月、2 按年、3 按日、4 按小时、NULL 未知"
    )
    planned_headcount: int | None = Field(description="计划招聘人数")
    employment_type: EmploymentType | None = Field(
        description="雇佣类型 1 全职、2 兼职、3 实习、4 外包或派遣、5 自由职业、空值表示未记录或不能确认"
    )
    work_mode: WorkMode | None = Field(description="办公方式 1 现场、2 混合、3 远程")
    urgency: JobUrgency | None = Field(description="紧急程度 1 普通、2 紧急、3 特急")
    expected_start_date: date | None = Field(description="预计到岗日期")
    summary_text: str | None = Field(description="当前对象的摘要")
    schedule_text: str | None = Field(description="时间安排原文")
    start_time: time | None = Field(description="本地上班时刻")
    end_time: time | None = Field(description="本地下班时刻，早于上班时刻表示跨午夜")
    benefits: list[Benefit] = Field(
        default_factory=list, description="福利标签字符串数组，每项为项目/说明"
    )
    source_file_name: str | None = Field(description="接入时的原始文件名")
    latest_parse_status: JobParseStatus | None = Field(
        description="最近一次解析任务的执行状态"
    )
    latest_parse_quality_status: JobQualityStatus | None = Field(
        description="最近一次解析结果的质量状态"
    )
    created_at: datetime = Field(description="记录创建时间")
    updated_at: datetime = Field(description="最近修改时间")


class JobPage(Page[JobSummary]):
    """岗位列表及状态计数。"""

    status_counts: dict[int, int] = Field(
        alias="statusCounts",
        description="按 job.status 统计各状态的岗位数，合计为全部岗位数",
    )
    parse_status_counts: dict[int, int] = Field(
        alias="parseStatusCounts",
        description="兼容旧版，分别对应 statusCounts 中的 6 和 7，已包含在岗位总数中",
    )


class JobProfile(JobProfileFields):
    """岗位的完整结构化档案。"""

    title: str | None = Field(default=None, description="展示标题")
    qualification_text: str | None = Field(default=None, description="任职资格原文")
    parse_snapshot_id: RecordId = Field(description="解析结果快照 ID")
    confirmed_by: str | None = Field(default=None, description="确认人")
    confirmed_at: datetime | None = Field(description="当前档案的确认时间")
    review_note: str | None = Field(description="最近一次审核的补充说明")


class JobDetail(ApiModel):
    """岗位详情、当前来源与档案版本。"""

    job: JobSummary = Field(description="岗位档案")
    profile: JobProfile | None = Field(description="结构化档案内容")
    details: JobProfileSections = Field(description="结构化明细")
    selected_source_id: RecordId | None = Field(description="当前选用的岗位来源 ID")


class JobSnapshot(ApiModel):
    """岗位解析结果快照。"""

    id: RecordId = Field(description="岗位解析结果快照的记录 ID")
    raw_text: str | None = Field(description="本次解析结果留存的正文，保留历史输出原貌")
    parsed_json: JsonValue = Field(description="该次解析结果，未完成时可为空")
    field_confidence: JsonValue = Field(description="字段置信度")
    quality_status: JobQualityStatus | None = Field(
        description="解析结果的质量检查状态"
    )
    quality_findings: JsonValue = Field(description="质量问题")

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


class JobAttempt(ApiModel):
    """单次岗位解析尝试和质量判定。"""

    id: RecordId = Field(description="单次岗位解析尝试和质量判定的记录 ID")
    attempt_no: int = Field(description="本次执行在重试序列中的序号")
    status: JobParseStatus = Field(description="本次解析任务状态")
    quality_status: JobQualityStatus | None = Field(
        default=None, description="解析结果的质量检查状态"
    )
    parser_version: str = Field(description="原文抽取或映射规则版本，未选定可为空")
    started_at: datetime | None = Field(description="本次处理开始时间")
    finished_at: datetime | None = Field(description="本次处理完成时间")
    failure_code: str | None = Field(description="执行失败的原因编码")
    failure_reason: JobNotice | None = Field(description="失败原因的公开说明")
    review_pending: bool = Field(
        default=False, description="本次重新解析结果是否等待人工复核"
    )
    snapshot: JobSnapshot | None = Field(description="本次解析保存的快照")


class JobSource(ApiModel):
    """岗位来源原文及历次解析记录。"""

    id: RecordId = Field(description="岗位来源原文及历次解析记录的记录 ID")
    source_system: str = Field(description="来源连接标识")
    source_job_key: str = Field(description="来源岗位键")
    source_version: str = Field(description="原始材料的版本标识")
    source_sequence: str | None = Field(description="来源序号")
    source_url: str | None = Field(description="来源链接")
    source_locator: JsonValue = Field(description="证据在原始材料中的位置")
    source_updated_at: datetime | None = Field(description="来源更新时间")
    received_at: datetime = Field(description="接收时间")
    ingest_method: JobIngestMethod = Field(description="获取原始材料的接入方式")
    jd_text: str | None = Field(description="当前 JD 原文或完整提取检查点")
    extraction_method: Literal["native", "vision", "cloud-document"] | None = Field(
        default=None, description="从来源材料提取正文的方式"
    )
    extraction_complete: bool | None = Field(
        default=None, description="原文提取是否完整"
    )
    extraction_warnings: list[str] = Field(
        default_factory=list, description="提取过程中发现的风险或异常"
    )
    file_name: str | None = Field(description="原始文件名称")
    mime_type: str | None = Field(description="原件 MIME 类型")
    file_extension: str | None = Field(description="文件后缀")
    size_bytes: str | None = Field(description="原件字节数")
    selected: bool = Field(description="当前是否已选用")
    original_url: str | None = Field(description="查看或下载原件的相对地址")
    attempts: list[JobAttempt] = Field(description="按来源归集的解析尝试")


class JobBatchCounts(ApiModel):
    """岗位批次内各执行状态计数。"""

    pending: int = Field(default=0, description="尚未处理的数量")
    running: int = Field(default=0, description="正在执行的数量")
    succeeded: int = Field(default=0, description="处理成功数量")
    failed: int = Field(default=0, description="处理失败数量")
    cancelled: int = Field(default=0, description="已取消的数量")


class JobBatchItem(ApiModel):
    """批次中的单个文件及解析结果。"""

    id: RecordId = Field(description="批次中的单个文件及解析结果的记录 ID")
    job_id: RecordId = Field(description="岗位 ID")
    source_id: RecordId = Field(description="来源记录标识")
    file_name: str | None = Field(description="原始文件名称")
    attempt_no: int = Field(description="本次执行在重试序列中的序号")
    status: JobParseStatus = Field(description="文件解析状态")
    failure_code: str | None = Field(description="执行失败的原因编码")
    failure_reason: JobNotice | None = Field(description="失败原因的公开说明")
    snapshot_id: RecordId | None = Field(description="解析快照标识")
    quality_status: JobQualityStatus | None = Field(
        default=None, description="解析结果的质量检查状态"
    )


class JobBatchSummary(ApiModel):
    """岗位接入批次概要。"""

    id: RecordId = Field(description="岗位接入批次概要的记录 ID")
    batch_key: str | None = Field(description="上传幂等键，单份录入可为空")
    label: str | None = Field(description="面向用户展示的名称")
    created_at: datetime = Field(description="记录创建时间")
    counts: JobBatchCounts = Field(description="各处理状态对应的记录数")


class JobBatch(JobBatchSummary):
    """岗位接入批次及其文件明细。"""

    items: list[JobBatchItem] = Field(description="批次中的文件及逐项处理结果")


class JobRetry(ApiModel):
    """按版本重新提交岗位解析。"""

    task_id: RecordId = Field(description="解析任务标识")
    source_id: RecordId = Field(description="来源记录标识")
    job_id: RecordId = Field(description="岗位 ID")
    batch_id: RecordId | None = Field(description="接入批次标识")


class JobActivity(ApiModel):
    """岗位档案操作记录。"""

    id: RecordId = Field(description="岗位档案操作记录的记录 ID")
    action: str = Field(description="本次操作的动作类型")
    reason: str | None = Field(description="审核决定或处理结果的依据")
    created_by: str = Field(description="创建人标识")
    created_at: datetime = Field(description="记录创建时间")
