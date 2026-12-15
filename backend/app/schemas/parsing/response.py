"""Parsing operations with a shared route and explicitly typed domain payloads."""

from typing import Literal

from pydantic import Field, JsonValue

from app.schemas.common.identifiers import RecordId
from app.schemas.common.model import ApiModel


class JobParseCancelled(ApiModel):
    """岗位解析取消成功的回执。"""

    task_id: RecordId = Field(description="已取消的解析尝试 ID")
    status: Literal[5] = Field(default=5, description="已取消")


class JobParseDifference(ApiModel):
    """复核页展示的一项岗位档案变化。"""

    field: str = Field(description="发生变化的字段或明细章节")
    current: JsonValue = Field(description="当前档案值")
    proposed: JsonValue = Field(description="新解析结果")


class JobParseReview(ApiModel):
    """岗位重解析候选版本与当前档案的对照。"""

    task_id: RecordId = Field(description="待处理的解析尝试 ID")
    edit_token: int = Field(description="当前岗位编辑版本")
    can_apply: bool = Field(description="当前招聘状态是否允许采纳新结果")
    changes: list[JobParseDifference] = Field(description="档案字段和明细差异")


class JobParseReviewResult(ApiModel):
    """本次岗位解析复核结果。"""

    task_id: RecordId = Field(description="已复核的解析尝试 ID")
    decision: Literal["apply", "retain"] = Field(description="本次复核决定")
