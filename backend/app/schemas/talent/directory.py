from datetime import date, datetime
from typing import Literal

from pydantic import Field, model_validator

from app.common.enums.resume_enums import IngestMethod, ResumeChannel, ResumeStatus
from app.common.enums.talent_enums import ProfileState, TalentState
from app.schemas.common.identifiers import RecordId
from app.schemas.common.model import ApiModel, Precision, Reason
from app.schemas.common.response import Page
from app.schemas.resume.request import FilterText, SaveResume, TalentSearch
from app.schemas.talent.profile import DimensionKey


class TalentDirectorySearch(TalentSearch):
    """人才目录的档案、经历与意向筛选条件。"""

    state: TalentState | None = Field(default=None, description="按人才档案状态筛选")
    city: FilterText | None = Field(default=None, description="所在城市名称或检索条件")
    school: FilterText | None = Field(default=None, description="毕业或就读院校")
    company: FilterText | None = Field(default=None, description="任职企业名称")
    position: FilterText | None = Field(default=None, description="岗位名称")
    expected_city: FilterText | None = Field(
        default=None, description="期望城市对应的地区知识库标准名称"
    )
    education_level: int | None = Field(
        default=None,
        ge=1,
        le=6,
        description="学历层次 1 高中及以下、2 大专、3 本科、4 硕士、5 博士、6 其他、空值表示未记录或不能确认",
    )
    job_search_status: int | None = Field(
        default=None,
        ge=0,
        le=3,
        description="求职状态 0 未知、1 求职中、2 在看机会、3 暂不考虑",
    )
    updated_from: datetime | None = Field(
        default=None, description="最后修改时间范围起点"
    )
    updated_to: datetime | None = Field(
        default=None, description="最后修改时间范围终点"
    )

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


class TalentPageRequest(TalentDirectorySearch):
    """人才分页查询，可选择完整目录或基础投影。"""

    view: Literal["directory", "simple"] = Field(
        default="directory", description="返回完整目录摘要或仅编号、姓名和所在地"
    )
    linkable_only: bool = Field(
        default=False, description="只返回仍可用于简历归属的活跃人才"
    )

    @model_validator(mode="after")
    def validate_simple_filters(self):
        if self.view == "simple" and any(
            getattr(self, name) is not None
            for name in (
                "city",
                "school",
                "company",
                "position",
                "expected_city",
                "education_level",
                "job_search_status",
                "updated_from",
                "updated_to",
            )
        ):
            raise ValueError("简要查询仅支持关键词和人才状态筛选")
        return self


class ProfileFacet(ApiModel):
    """人才画像的单个筛选维度。"""

    key: DimensionKey = Field(description="在当前对象内唯一的业务键")
    label: str = Field(description="面向用户展示的名称")
    values: list[str] = Field(description="该项可用的取值集合")
    count: int = Field(description="符合该项条件的数量")
    score: int | None = Field(
        default=None,
        ge=1,
        le=5,
        description="证据覆盖等级；按本页预览读取到的来源明细数折算，仅供列表快速比较资料多少。",
    )


class ProfileRiskSummary(ApiModel):
    """人才列表中的风险摘要。"""

    assessed_on: date = Field(description="本次核验日期，作为时效类条件的判断基准")
    triggered_count: int = Field(description="已触发的检查项数量")
    insufficient_count: int = Field(description="缺少核验依据的数量")
    labels: list[str] = Field(description="供界面展示的名称列表")
    insufficient_labels: list[str] = Field(
        default_factory=list,
        description="因资料不足而无法判定的规则名称；列表用它把「资料不足」提示落到具体规则。",
    )


class TalentSummary(ApiModel):
    """人才目录的一条档案概要。"""

    id: RecordId = Field(description="人才 ID")
    name: str | None = Field(description="人才档案中的姓名")
    gender_code: int | None = Field(default=None, description="性别 1 男、2 女、3 未知")
    primary_resume_id: RecordId | None = Field(description="人才当前主简历 ID")
    current_location: str | None = Field(description="地区知识库标准名称")
    company: str | None = Field(description="任职企业名称")
    position: str | None = Field(description="岗位名称")
    school: str | None = Field(description="毕业或就读院校")
    degree: str | None = Field(description="学位或学历")
    expected_title: str | None = Field(description="期望职位")
    version: int = Field(description="人才档案版本，区别于画像版本")
    state: TalentState = Field(description="人才档案当前状态")
    profile_state: ProfileState | None = Field(description="人才画像构建状态")
    profile_version: int | None = Field(description="当前生效的人才画像版本")
    industries: list[str] = Field(
        default_factory=list, max_length=2, description="关联的行业及其归属"
    )
    positions: list[str] = Field(
        default_factory=list, max_length=2, description="相关任职岗位"
    )
    profile_role_tags: list[str] = Field(
        default_factory=list, max_length=4, description="画像中的岗位方向标签"
    )
    profile_highlights: list[str] = Field(
        default_factory=list, max_length=2, description="画像中值得关注的主要结论"
    )
    profile_skills: list[str] = Field(
        default_factory=list, max_length=3, description="画像采纳的技能"
    )
    profile_facets: list[ProfileFacet] = Field(
        default_factory=list, description="画像摘要中的可筛选维度"
    )
    profile_risk_summary: ProfileRiskSummary | None = Field(
        default=None, description="画像风险核验摘要"
    )
    total_work_years: float | None = Field(default=None, description="累计工作年数")
    education_level: Literal[1, 2, 3, 4, 5, 6] | None = Field(
        default=None,
        description="学历层次 1 高中及以下、2 大专、3 本科、4 硕士、5 博士、6 其他、空值表示未记录或不能确认",
    )
    work_start_year: int | None = Field(default=None, description="首次工作年份")
    latest_job_start_date: date | None = Field(
        default=None, description="最近任职的开始日期"
    )
    latest_job_start_precision: Precision | None = Field(
        default=None, description="最近任职开始日期的精度"
    )
    latest_job_end_date: date | None = Field(
        default=None, description="最近任职的结束日期"
    )
    latest_job_end_precision: Precision | None = Field(
        default=None, description="最近任职结束日期的精度"
    )
    latest_job_is_ongoing: bool | None = Field(
        default=None, description="最近任职是否仍在持续"
    )
    expected_city: str | None = Field(
        default=None, description="期望城市对应的地区知识库标准名称"
    )
    salary_text: str | None = Field(default=None, description="期望薪资原文")
    salary_min: float | None = Field(
        default=None, description="薪资范围下限，币种和周期见同组字段"
    )
    salary_max: float | None = Field(
        default=None, description="薪资范围上限，币种和周期见同组字段"
    )
    salary_currency: str | None = Field(default=None, description="币种代码")
    salary_period: int | None = Field(
        default=None, description="计薪周期 1 按月、2 按年、3 按日、4 按小时、NULL 未知"
    )
    notice_period_days: int | None = Field(
        default=None, description="到岗所需天数 0 随时"
    )
    job_search_status: Literal[0, 1, 2, 3] | None = Field(
        default=None, description="求职状态 0 未知、1 求职中、2 在看机会、3 暂不考虑"
    )
    updated_at: datetime | None = Field(default=None, description="最近修改时间")
    created_at: datetime | None = Field(default=None, description="记录创建时间")
    last_active_at: datetime | None = Field(default=None, description="最近活跃时间")


class TalentList(Page[TalentSummary]):
    """人才目录分页结果。"""

    state_counts: dict[Literal["1", "2", "3", "4"], int] = Field(
        alias="stateCounts", description="按业务状态分组的数量"
    )


class TalentSource(ApiModel):
    """人才关联简历的来源和采纳状态。"""

    resume_id: RecordId = Field(description="简历 ID")
    file_name: str | None = Field(description="原始文件名称")
    file_extension: str | None = Field(default=None, description="原始文件后缀，不含点")
    size_bytes: int | None = Field(
        default=None, ge=0, description="原始文件大小（字节）"
    )
    sha256: str = Field(description="接入时保存的 SHA-256 摘要")
    is_primary: bool = Field(description="是否为主要记录")
    status: ResumeStatus = Field(description="来源简历当前状态")
    revision: int = Field(description="当前记录修订号，更新时需校验")
    channel_code: ResumeChannel = Field(description="简历接入渠道编码")
    ingest_method: IngestMethod = Field(description="获取原始材料的接入方式")
    updated_by: str = Field(description="更新人")
    updated_at: datetime = Field(description="最近修改时间")
    file_available: bool = Field(description="是否有可读取的原始文件")


class TalentDetail(TalentSummary):
    """人才档案详情，不含其他标签的关联简历和来源证据。"""

    gender_code: int | None = Field(default=None, description="性别 1 男、2 女、3 未知")
    birth_year: int | None = Field(default=None, description="出生年份")
    birth_month: int | None = Field(default=None, description="出生月份")
    job_search_status_source: Literal[1, 2, 3] | None = Field(
        default=None,
        description="求职状态来源 1 候选人表达、2 人工确认、3 系统推断、空值表示未记录或不能确认",
    )
    job_search_status_at: datetime | None = Field(
        default=None, description="求职状态确认或推断时间"
    )
    contact_consent_status: Literal[0, 1, 2] = Field(
        default=0, description="联系许可状态"
    )
    contact_consent_at: datetime | None = Field(
        default=None, description="最近一次更新联系授权的时间"
    )
    do_not_contact: bool = Field(default=False, description="是否禁止联系该人才")
    retention_until: date | None = Field(default=None, description="数据保留截止日期")


class UpdateTalentDirectory(ApiModel):
    """更新人才管理字段和联系许可。"""

    expected_version: int = Field(
        strict=True,
        ge=0,
        le=4294967295,
        description="当前主体的预期版本，用于防止并发覆盖",
    )
    reason: Reason = Field(description="审核决定或处理结果的依据")
    state: Literal[1, 2] | None = Field(
        default=None, description="更新后的人才档案状态"
    )
    job_search_status: Literal[0, 1, 2, 3] | None = Field(
        default=None, description="求职状态 0 未知、1 求职中、2 在看机会、3 暂不考虑"
    )
    do_not_contact: bool | None = Field(
        default=None, strict=True, description="是否禁止联系该人才"
    )

    @model_validator(mode="after")
    def require_changed_field(self):
        names = self.model_fields_set - {"expected_version", "reason"}
        if not names or any(getattr(self, name) is None for name in names):
            raise ValueError("请选择一个有效的人才管理字段")
        return self


class UpdateTalentPrimaryResume(SaveResume):
    """从人才详情修改主简历的版本化请求。"""

    resume_id: RecordId = Field(description="需要修改的当前主简历 ID")
    expected_talent_version: int = Field(
        strict=True, ge=0, le=4294967295, description="修改前的人才档案版本"
    )
