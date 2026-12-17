from typing import Annotated, Literal

from pydantic import Field, model_validator

from app.schemas.common.model import ApiModel
from app.schemas.common.request import PageRequest

SkillKind = Literal["SKILL", "TOOL", "METHOD", "EXPERIENCE", "CONDITION"]


class SkillCandidateQuery(PageRequest, ApiModel):
    """技能候选的状态和关键词筛选条件。"""

    manual_only: bool = Field(default=False, description="是否仅查看待人工处理的条目")
    include_unlinked: bool = Field(
        default=False,
        description="待确认状态下同时列出没有当前画像来源的候选；仅待人工筛选优先",
    )
    code: str | None = Field(
        default=None, max_length=64, description="标准词或业务类别编码"
    )
    q: str | None = Field(
        default=None, max_length=100, description="按当前目录支持的字段执行关键词检索"
    )
    kind: SkillKind | None = Field(
        default=None, description="业务类别，具体取值由该项约束限定"
    )
    state: int = Field(
        default=3, ge=1, le=3, description="技能词状态，1 启用、2 停用、3 待确认"
    )


class SkillSource(ApiModel):
    """技能候选的画像来源与脱敏证据。"""

    subject_type: Literal["job", "talent"] = Field(
        description="来源所属业务域，包括简历、人才和岗位"
    )
    subject_id: str = Field(description="对应业务主体的 ID")
    source_field: str = Field(description="提供依据的原始字段")
    portrait_version: str = Field(description="岗位画像版本")
    excerpt: str = Field(description="可供复核的原文节选")


class SkillCandidate(ApiModel):
    """待审核的技能词条及引用情况。"""

    code: str = Field(description="标准词或业务类别编码")
    label: str = Field(description="面向用户展示的名称")
    kind: SkillKind = Field(description="业务类别，具体取值由该项约束限定")
    state: int = Field(description="技能词当前启停或待确认状态")
    job_count: int = Field(description="受影响的岗位数量")
    talent_count: int = Field(description="涉及的人才数")
    sources: list[SkillSource] = Field(description="关联的业务来源列表")


class SkillDecision(ApiModel):
    """技能候选的审核动作、目标与理由。"""

    action: Literal["approve", "merge", "reject"] = Field(
        description="本次操作的动作类型"
    )
    kind: SkillKind | None = Field(
        default=None, description="业务类别，具体取值由该项约束限定"
    )
    target_code: str | None = Field(
        default=None, max_length=64, description="目标标准词的编码"
    )

    @model_validator(mode="after")
    def validate_target(self):
        if (self.action == "merge") != bool(self.target_code):
            raise ValueError("合并技能时须选择已审核的标准词条")
        return self


class SkillDecisionReceipt(ApiModel):
    """技能审核后的标准词和处理状态。"""

    code: str = Field(description="标准词或业务类别编码")
    state: int = Field(description="审核后技能词的状态")
    target_code: str | None = Field(description="目标标准词的编码")
    jobs_updated: int = Field(description="已更新的岗位数量")
    talents_queued: int = Field(description="已进入画像刷新队列的人才数")


class BatchSkillDecision(ApiModel):
    """批量审核操作人明确选中的技能候选。"""

    codes: list[Annotated[str, Field(pattern=r"^SK[A-Z0-9]{10}$")]] = Field(
        min_length=1, max_length=100, description="本批选择的候选编码，最多 100 条"
    )
    action: Literal["approve", "reject"] = Field(description="采纳或停用")


class SkillBatchConflict(ApiModel):
    """单个技能候选的审核冲突。"""

    code: str = Field(description="发生冲突的技能候选编码")
    reason: str = Field(description="无法应用本次审核决定的原因")


class BatchSkillDecisionReceipt(ApiModel):
    """技能候选批量审核结果。"""

    applied: int = Field(description="已成功处理的候选数量")
    skipped: int = Field(default=0, description="跳过项的总数，冲突示例可能截断")
    conflicts: list[SkillBatchConflict] = Field(description="未能处理的候选及冲突原因")
