"""Evidence-bound model suggestions kept alongside the deterministic portrait."""

from typing import Literal

from pydantic import Field

from app.schemas.common.model import ApiModel
from app.schemas.talent.occupational_facts import (
    IndustryRelationship,
    OccupationalSource,
)

AssistanceTask = Literal[
    "experience", "conflicts", "facts", "classification", "strengths"
]


class AssistanceEvidence(OccupationalSource):
    """辅助分析结论对应的经历证据。"""

    field: str = Field(min_length=1, max_length=64, description="来源字段名或字段路径")
    snippet: str = Field(
        min_length=1, max_length=500, description="用于核对的脱敏原文片段"
    )
    location: str | None = Field(
        default=None, max_length=256, description="原文位置或证据路径"
    )
    relationship: IndustryRelationship | Literal["possible_context"] | None = Field(
        default=None, description="该项事实与本人经历之间的归属关系"
    )
    via_concept_code: str | None = Field(
        default=None, max_length=64, description="建立匹配关系所经过的标准概念编码"
    )


class AssistanceItem(ApiModel):
    """辅助分析生成的单项建议。"""

    task: AssistanceTask = Field(description="任务类别")
    category: str = Field(min_length=1, max_length=40, description="所属业务类别")
    title: str = Field(min_length=1, max_length=96, description="展示标题")
    detail: str = Field(min_length=1, max_length=300, description="补充说明")
    evidence: list[AssistanceEvidence] = Field(
        min_length=1, max_length=4, description="原文依据及其来源定位"
    )
    concept_code: str | None = Field(
        default=None,
        pattern=r"^(HY|ZW)[A-Z0-9]{10}$",
        description="引用的标准知识词条编码",
    )


class AssistanceRun(ApiModel):
    """一次辅助分析的执行与用量记录。"""

    task: AssistanceTask = Field(description="任务类别")
    status: Literal["completed", "partial", "insufficient", "unavailable"] = Field(
        description="本次画像辅助分析的执行状态"
    )
    prompt_version: str = Field(
        pattern=r"^[a-f0-9]{16}$", description="本次模型调用的提示词版本"
    )


class ProfileAssistance(ApiModel):
    """人才画像的辅助分析结果及依据。"""

    model: str = Field(min_length=1, max_length=64, description="本次使用的模型标识")
    runs: list[AssistanceRun] = Field(
        min_length=1, max_length=4, description="辅助分析任务的执行记录"
    )
    items: list[AssistanceItem] = Field(
        default_factory=list, max_length=20, description="当前结果包含的明细"
    )
