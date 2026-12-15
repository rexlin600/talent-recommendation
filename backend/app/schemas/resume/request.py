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

from app.common.constants.resume_parser_constants import MAX_TEXT
from app.common.enums.resume_enums import IngestMethod, ResumeChannel, ResumeStatus
from app.schemas.common.identifiers import RecordId
from app.schemas.common.model import ApiModel, Reason
from app.schemas.common.request import PageRequest
from app.schemas.resume.profile import ResumeProfile

FilterText = Annotated[
    str, StringConstraints(strip_whitespace=True, min_length=1, max_length=192)
]


def _must_be_authorized(value):
    if value is not True:
        raise ValueError("须确认已取得简历处理授权")
    return value


Authorized = Annotated[Literal[True], BeforeValidator(_must_be_authorized)]


class ResumeSearch(PageRequest, ApiModel):
    """简历列表的筛选、排序与分页条件。"""

    q: FilterText | None = Field(
        default=None,
        description="按姓名、任职公司、任职岗位查找，完整手机号按规范化后的精确值查询",
    )
    status: ResumeStatus | None = Field(
        default=None, description="仅返回该处理状态的简历"
    )
    channel_code: ResumeChannel | None = Field(
        default=None, description="简历接入渠道编码"
    )
    job_search_status: int | None = Field(
        default=None, ge=0, le=3, description="仅筛选已归属人才的求职状态"
    )
    city: FilterText | None = Field(default=None, description="所在城市名称或检索条件")
    education_level: int | None = Field(
        default=None,
        ge=1,
        le=6,
        description="学历层次 1 高中及以下、2 大专、3 本科、4 硕士、5 博士、6 其他、空值表示未记录或不能确认",
    )
    min_work_years: int | None = Field(
        default=None, ge=0, le=100, description="最低工作年限，单位为年"
    )
    school: FilterText | None = Field(default=None, description="毕业或就读院校")
    major: FilterText | None = Field(default=None, description="所学专业名称")
    company: FilterText | None = Field(
        default=None, description="按工作经历中的公司名称筛选"
    )
    position: FilterText | None = Field(default=None, description="岗位名称")
    expected_title: FilterText | None = Field(default=None, description="期望职位")
    expected_city: FilterText | None = Field(
        default=None, description="期望城市对应的地区知识库标准名称"
    )
    salary: FilterText | None = Field(default=None, description="期望薪资和计薪方式")
    skill: FilterText | None = Field(default=None, description="技能名称")
    project: FilterText | None = Field(default=None, description="项目名称")
    certificate: FilterText | None = Field(default=None, description="证书或资质名称")
    parsed_from: datetime | None = Field(
        default=None, description="解析完成时间范围起点"
    )
    parsed_to: datetime | None = Field(default=None, description="解析完成时间范围终点")

    @model_validator(mode="after")
    def valid_range(self):
        for value in (self.parsed_from, self.parsed_to):
            if value is not None and value.utcoffset() is None:
                raise ValueError("时间须包含时区")
        if self.parsed_from and self.parsed_to and self.parsed_from >= self.parsed_to:
            raise ValueError("开始时间必须早于结束时间")
        return self


class IntakeMetadata(ApiModel):
    """简历的接入渠道、平台及授权范围。"""

    batch_key: UUID = Field(description="上传幂等键，单份录入可为空")
    channel_code: ResumeChannel = Field(
        default=ResumeChannel.MANUAL, description="简历接入渠道编码"
    )
    ingest_method: IngestMethod = Field(
        default=IngestMethod.UPLOAD, description="获取原始材料的接入方式"
    )
    source_label: FilterText | None = Field(default=None, description="来源的展示名称")
    authorized: Authorized | None = Field(
        default=None, deprecated=True, description="是否已获得相应操作许可"
    )
    identity_match_allowed: bool = Field(
        default=True, strict=True, description="本批简历是否参与自动人才身份比对"
    )


class PastedResume(ApiModel):
    """直接粘贴的简历原文和来源。"""

    text: str = Field(min_length=1, max_length=MAX_TEXT, description="业务原文")
    request_key: str = Field(
        pattern=r"^[A-Za-z0-9._-]{1,128}$",
        description="本次操作的幂等键，重试同一请求时保持不变",
    )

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


class StructuredIntake(ApiModel):
    """结构化简历及其接入信息。"""

    channel_code: ResumeChannel = Field(description="简历接入渠道编码")
    ingest_method: IngestMethod = Field(description="获取原始材料的接入方式")
    source_key: Annotated[
        str, StringConstraints(strip_whitespace=True, min_length=1, max_length=256)
    ] = Field(description="来源系统内识别记录的稳定键")
    source_url: str | None = Field(
        default=None,
        max_length=1024,
        pattern=r"(?i)^https?://[^\s]+$",
        description="来源链接",
    )
    fetched_at: datetime | None = Field(
        default=None, description="从渠道取得内容的时间 手动导入取登记时间 UTC+08:00"
    )
    profile: ResumeProfile = Field(description="结构化档案内容")
    authorized: Authorized = Field(description="是否已获得相应操作许可")
    identity_match_allowed: bool = Field(
        default=True, strict=True, description="该简历是否参与自动人才身份比对"
    )

    @model_validator(mode="after")
    def valid_time(self):
        if self.fetched_at is not None and self.fetched_at.utcoffset() is None:
            raise ValueError("时间须包含时区")
        return self


class SaveResume(ApiModel):
    """按修订号保存简历档案。"""

    expected_revision: int = Field(
        strict=True,
        ge=0,
        le=4294967295,
        description="上次读取的档案修订号，保存时用于冲突检测",
    )
    profile: ResumeProfile = Field(description="结构化档案内容")
    reason: Reason = Field(description="审核决定或处理结果的依据")
    reviewed_parse_task_id: RecordId | None = Field(
        default=None, description="本次复核所依据的解析任务 ID"
    )


class ResumeAction(ApiModel):
    """携带简历修订号的操作请求。"""

    expected_revision: int = Field(
        strict=True,
        ge=0,
        le=4294967295,
        description="上次读取的档案修订号，保存时用于冲突检测",
    )
    reason: Reason = Field(description="审核决定或处理结果的依据")


class ResolveReparseReview(ApiModel):
    """对重新解析冲突逐项选择采用的值。"""

    expected_revision: int = Field(
        strict=True,
        ge=0,
        le=4294967295,
        description="上次读取的档案修订号，保存时用于冲突检测",
    )
    task_id: RecordId = Field(description="解析任务标识")
    decisions: dict[str, Literal["archive", "parsed"]] = Field(
        min_length=1, description="按字段路径提交的复核选择"
    )


class RetryResumeParse(ResumeAction):
    """再次提交简历解析的版本与原因。"""

    reason: Reason = Field(default="重新解析", description="审核决定或处理结果的依据")


class ExistingTalent(ApiModel):
    """将简历归入已有的人才档案。"""

    mode: Literal["existing"] = Field(description="确认简历时的人才归属方式")
    talent_id: RecordId = Field(description="人才 ID")
    from_candidate: bool = Field(
        default=False, strict=True, description="选择待审候选时复查候选及其证据"
    )


class IdentityMatchPermission(ResumeAction):
    """简历身份比对的授权变更。"""

    allowed: bool = Field(strict=True, description="是否获准将简历用于人才身份比对")


class NewTalent(ApiModel):
    """从当前简历创建新人才。"""

    mode: Literal["new"] = Field(description="确认简历时的人才归属方式")


class KeepArchive(ApiModel):
    """保留简历档案及其归属决定。"""

    mode: Literal["keep"] = Field(description="确认简历时的人才归属方式")


class ConfirmResume(ResumeAction):
    """确认当前简历并选择人才归属处理方式。"""

    talent: Annotated[
        ExistingTalent | NewTalent | KeepArchive, Field(discriminator="mode")
    ] = Field(description="人才档案")


class ConfirmResumeReview(ConfirmResume):
    """确认入库并保留归属选择。"""

    decision: Literal["confirm"] = Field(description="确认入库并保留归属选择")


class RetainResumeReview(ResumeAction):
    """保留当前简历待复核。"""

    decision: Literal["retain"] = Field(description="保留当前简历待复核")


class InvalidateResumeReview(ResumeAction):
    """标记当前简历无效。"""

    decision: Literal["invalidate"] = Field(description="标记当前简历无效")


ResumeReviewDecision = Annotated[
    ConfirmResumeReview | RetainResumeReview | InvalidateResumeReview,
    Field(discriminator="decision"),
]


class TalentSearch(PageRequest, ApiModel):
    """按关键词查询人才选项。"""

    q: FilterText | None = Field(
        default=None, description="按当前目录支持的字段执行关键词检索"
    )


class LinkTalent(ResumeAction):
    """手工关联简历和目标人才。"""

    talent_id: RecordId = Field(description="目标人才 ID")
