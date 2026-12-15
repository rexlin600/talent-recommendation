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


class CancelJobParse(ApiModel):
    """取消指定岗位的一次解析，不影响同岗的其他来源。"""

    task_id: RecordId = Field(description="仅可取消待执行或执行中的解析尝试")


class ResolveJobParseReview(ApiModel):
    """决策前核对岗位版本和待复核的解析尝试。"""

    task_id: RecordId = Field(description="待复核的解析尝试 ID")
    expected_edit_token: Annotated[int, Field(ge=1)] = Field(
        description="查看冲突时的岗位编辑版本"
    )
    decision: Literal["apply", "retain"] = Field(
        description="采纳整次解析结果或保留当前档案"
    )
