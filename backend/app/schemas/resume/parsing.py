"""Internal input and result records used by resume parsing."""

from dataclasses import dataclass, field
from datetime import datetime
from typing import Literal

from pydantic import Field, model_validator

from app.common.constants.resume_parser_constants import LOCAL_VERSION
from app.schemas.common.model import ApiModel
from app.schemas.resume.profile import ResumeProfile
from app.schemas.resume.response import EvidenceItem

SEMANTIC_RELATIONS = {
    "industry": frozenset(
        {
            "work_industry",
            "direct_business",
            "employer_industry",
            "customer_industry",
            "project_context",
        }
    ),
    "position": frozenset({"stated_role", "owned_role", "assisted_role"}),
    "function": frozenset({"stated_role", "owned_role", "assisted_role"}),
    "skill": frozenset({"practiced_skill", "team_environment", "self_reported_skill"}),
}


class SemanticCandidate(ApiModel):
    """从解析原文提取的候选词及上下文。"""

    experience_ref: str = Field(
        pattern=r"^(?:work|projects)\.(?:0|[1-9][0-9]*)$",
        description="关联经历的证据定位",
    )
    catalog: Literal["industry", "position", "function", "skill"] = Field(
        description="业务所属的标准词库类别"
    )
    raw_term: str | None = Field(
        default=None, max_length=192, description="标准化之前的原词"
    )
    lookup_term: str = Field(
        min_length=1, max_length=192, description="用于匹配标准词的检索文本"
    )
    relation: str = Field(description="标准概念或职业事实之间的关系")
    evidence: list[EvidenceItem] = Field(
        min_length=1, max_length=4, description="原文依据及其来源定位"
    )
    basis: str = Field(
        min_length=1, max_length=300, description="本项判断使用的事实依据"
    )
    relevance: float = Field(
        strict=True, ge=0, le=1, allow_inf_nan=False, description="与目标业务的相关程度"
    )
    confidence: float = Field(
        strict=True,
        ge=0,
        le=1,
        allow_inf_nan=False,
        description="提取或判断结果的可信度",
    )
    qualifiers: list[str] = Field(
        default_factory=list, description="词条适用限定，如学历层次、技能类型或发证机构"
    )
    skill_kind: Literal["SKILL", "TOOL", "METHOD", "EXPERIENCE", "CONDITION"] | None = (
        Field(default=None, description="技能词在词库中的所属类别")
    )
    usage: (
        Literal[
            "resume_performed",
            "resume_assisted",
            "resume_self_reported",
            "resume_team_only",
            "resume_training",
            "resume_intent",
            "resume_unspecified",
        ]
        | None
    ) = Field(default=None, description="本次调用消耗的资源")
    polarity: Literal["positive", "negative", "unclear"] | None = Field(
        default=None, description="原文表达的肯定或否定倾向"
    )
    logic_quote: str | None = Field(
        default=None, max_length=1000, description="支持组合逻辑的原文引文"
    )

    @model_validator(mode="after")
    def validate_relationship(self):
        if self.relation not in SEMANTIC_RELATIONS[self.catalog] or (
            self.experience_ref.startswith("projects.")
            and self.relation == "work_industry"
        ):
            raise ValueError("Semantic relationship does not apply to this experience")
        metadata = (self.skill_kind, self.usage, self.polarity)
        if self.catalog == "skill":
            if any(value is None for value in metadata):
                raise ValueError("Skill proposals require kind, usage and polarity")
        elif any(value is not None for value in (*metadata, self.logic_quote)):
            raise ValueError("Skill metadata requires a skill proposal")
        return self


@dataclass
class ParseStageConsumption:
    """解析单阶段的模型用量。"""

    started_at: datetime | None = None  # 本次处理开始时间
    finished_at: datetime | None = None  # 本次处理完成时间
    input_tokens: int | None = 0  # 模型调用输入的 token 数
    output_tokens: int | None = 0  # 模型生成的 token 数
    total_tokens: int | None = 0  # 输入和输出合计的 token 数

    @property
    def token_usage(self) -> dict[str, int | None] | None:
        if self.started_at is None:
            return None
        return {
            "input_tokens": self.input_tokens,
            "output_tokens": self.output_tokens,
            "total_tokens": self.total_tokens,
        }


@dataclass
class ParseOutcome:
    """简历解析的结构化结果。"""

    profile: ResumeProfile | None = None  # 结构化档案内容
    raw_text: str | None = None  # 本次解析结果留存的正文，保留历史输出原貌
    evidence: list[EvidenceItem] = field(default_factory=list)  # 原文依据及其来源定位
    warnings: list[str] = field(default_factory=list)  # 处理过程中需要注意的事项
    failure_code: str | None = None  # 执行失败的原因编码
    failure_reason: str | None = None  # 失败原因的公开说明
    parser_version: str = LOCAL_VERSION  # 原文抽取或映射规则版本，未选定可为空
    transient: bool = False  # 失败是否由临时故障引起
    extraction_complete: bool = True  # 原文提取是否完整
    parsing: ParseStageConsumption | None = None  # 解析阶段用量与时间记录
    mapping: ParseStageConsumption | None = None  # 标准词映射结果
    validation_issues: tuple[str, ...] = ()  # 未通过结构校验的项目和原因


@dataclass(frozen=True)
class ResumeFormat:
    """简历输入的格式信息。"""

    kind: str  # 业务类别，具体取值由该项约束限定
    suffix: str  # 输入文件扩展名
