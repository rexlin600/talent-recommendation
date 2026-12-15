"""Public shape for a record's operation history."""

from datetime import datetime

from pydantic import Field

from app.schemas.common.identifiers import RecordId
from app.schemas.common.model import ApiModel


class OperationRecord(ApiModel):
    """对业务档案执行的操作及审计信息。"""

    id: RecordId = Field(description="操作记录标识")
    action: str = Field(description="本次操作的动作类型")
    reason: str | None = Field(default=None, description="审核决定或处理结果的依据")
    created_at: datetime = Field(description="记录创建时间")
    created_by: str = Field(description="操作人标识")
