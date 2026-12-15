"""路径 ID 统一沿用 RecordId 的范围校验，保留各业务参数的文档说明。"""

from typing import Annotated, Literal

from fastapi import Path

from app.schemas.common.identifiers import RecordId

JobId = Annotated[RecordId, Path(description="岗位 ID，使用十进制字符串")]
TalentId = Annotated[RecordId, Path(description="人才 ID，使用十进制字符串")]
ResumeId = Annotated[RecordId, Path(description="简历 ID，使用十进制字符串")]
ConditionId = Annotated[RecordId, Path(description="岗位画像条件 ID，使用十进制字符串")]
BatchId = Annotated[RecordId, Path(description="接入批次 ID，使用十进制字符串")]
JobSourceId = Annotated[RecordId, Path(description="岗位来源 ID，使用十进制字符串")]
ParseTaskId = Annotated[RecordId, Path(description="简历解析任务 ID，使用十进制字符串")]
WindowId = Annotated[RecordId, Path(description="推荐窗口 ID，使用十进制字符串")]

DocumentPurpose = Literal["resume", "job"]
