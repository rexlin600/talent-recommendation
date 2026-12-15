from typing import Literal

from pydantic import Field

from app.schemas.common.identifiers import RecordId
from app.schemas.common.model import ApiModel
from app.schemas.job.portrait import (
    JobPortraitEvidence,
    PortraitPriority,
    PortraitTier,
    PortraitUse,
)
from app.schemas.talent.profile import ProfileEvidence


class JobOption(ApiModel):
    """可供推荐检索的招聘岗位。"""

    id: RecordId = Field(description="可供推荐检索的招聘岗位的记录 ID")
    title: str = Field(description="展示标题")
    company: str | None = Field(default=None, description="任职企业名称")
    change_token: str | None = Field(
        default=None, description="当前岗位版本令牌，提交变更时用于并发校验"
    )


FitState = Literal["supported", "partial", "gap", "unknown"]


class RequirementTermResult(ApiModel):
    """岗位条件单个子项的核验结果。"""

    term_id: RecordId | None = Field(default=None, description="条件子项标识")
    facet_code: str | None = Field(default=None, description="对应的画像字段编码")
    facet_name: str | None = Field(default=None, description="条件维度的展示名称")
    requirement: str = Field(description="岗位要求及比较依据")
    state: FitState = Field(description="子条件判断结果")
    observation: str = Field(description="由来源事实得到的观察结论")
    evidence: list[ProfileEvidence] = Field(
        default_factory=list, description="原文依据及其来源定位"
    )
    job_evidence: list[JobPortraitEvidence] = Field(
        default_factory=list, description="岗位一侧的要求及原文证据"
    )
    match_grade: (
        Literal["EXACT", "NARROWER", "IMPLIES", "BROADER", "RELATED"] | None
    ) = Field(default=None, description="条件匹配程度")


class RequirementResult(RequirementTermResult):
    """整项岗位要求的判定及对应证据。"""

    requirement_id: RecordId | None = Field(
        default=None, description="关联的岗位条件 ID"
    )
    requirement: str = Field(description="岗位要求及比较依据")
    required: bool = Field(description="是否必须满足此项要求")
    allow_unknown: bool = Field(
        default=False, description="本项证据未知时是否允许保留候选人"
    )
    tier: PortraitTier | None = Field(
        default=None, description="条件层级，区分硬性条件、优先条件和加分项"
    )
    priority: PortraitPriority = Field(
        default=2, description="条件在同级别内的优先顺序"
    )
    use: PortraitUse | None = Field(default=None, description="本项条件的用途")
    use_rank: bool | None = Field(default=None, description="此项是否参与排序")
    experience_group: str | None = Field(
        default=None, description="要求在同一段经历中匹配的条件组标识"
    )
    operator: Literal["all", "any"] | None = Field(
        default=None, description="组合条件的运算方式"
    )
    same_experience: bool = Field(
        default=False, description="子项是否必须由同一段经历同时满足"
    )
    terms: list[RequirementTermResult] = Field(
        default_factory=list, description="组合规则内的子条件"
    )


class OccupationalMatchEvidence(ApiModel):
    """职业相关性核验命中的履历证据。"""

    target: str = Field(description="本次操作的目标对象")
    matched: str = Field(description="是否符合该项条件")
    evidence: ProfileEvidence = Field(description="原文依据及其来源定位")
    experience_label: str | None = Field(default=None, description="经历的展示标题")


class OccupationalMatch(OccupationalMatchEvidence):
    """职位、行业或工作内容维度的匹配结论。"""

    semantic_origin: (
        Literal["position", "work", "project", "duty", "experience"] | None
    ) = Field(default=None, description="本次职业相关性判断使用的语义依据来源")
    semantic_rank: int | None = Field(default=None, description="语义近邻通道中的名次")
    semantic_score: float | None = Field(
        default=None, description="命中经历与岗位的语义相似度"
    )
    semantic_job_segment_id: str | None = Field(
        default=None, description="作为匹配证据的岗位向量行主键"
    )
    semantic_talent_segment_id: str | None = Field(
        default=None, description="作为证据的人才向量行主键"
    )
    relevance_grade: Literal["S", "A", "B", "C"] | None = Field(
        default=None, description="职业相关程度"
    )
    work_basis: Literal["job_duty", "role_practice"] | None = Field(
        default=None, description="工作内容相关性的判断依据"
    )
    dimension: Literal["position", "industry", "work_content"] = Field(
        description="判断所属的业务维度"
    )
    relation: Literal[
        "same_position", "role_family", "industry", "related_industry", "experience"
    ] = Field(description="标准概念或职业事实之间的关系")
    additional_matches: list[OccupationalMatchEvidence] = Field(
        default_factory=list, description="同一维度下其他可核验的匹配证据"
    )
