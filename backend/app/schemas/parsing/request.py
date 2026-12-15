"""公共解析管理请求；按用途区分业务所需参数。"""

from typing import Annotated, Literal

from pydantic import Field

from app.schemas.common.identifiers import RecordId
from app.schemas.common.model import ApiModel
from app.schemas.resume.request import RetryResumeParse


class RetryResumeRequest(RetryResumeParse):
    """按当前修订重新解析简历。"""

    purpose: Literal["resume"] = Field(description="重新解析简历")


class RetryJobRequest(ApiModel):
    """按已关联的来源重新解析岗位。"""

    purpose: Literal["job"] = Field(description="重新解析岗位")
    source_id: RecordId = Field(description="属于该岗位的来源 ID")


RetryParseRequest = Annotated[
    RetryResumeRequest | RetryJobRequest, Field(discriminator="purpose")
]
