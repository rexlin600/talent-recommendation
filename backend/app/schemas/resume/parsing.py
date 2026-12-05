"""Internal input and result records used by resume parsing."""

from dataclasses import dataclass, field
from typing import Literal

from pydantic import Field, model_validator

from app.common.constants.resume_parser_constants import LOCAL_VERSION
from app.schemas.resume.profile import ResumeData, ResumeProfile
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


class SemanticCandidate(ResumeData):
    """One model proposal with independently scored relevance and evidence."""

    experience_ref: str = Field(pattern=r"^(?:work|projects)\.(?:0|[1-9][0-9]*)$")
    catalog: Literal["industry", "position", "function", "skill"]
    raw_term: str | None = Field(default=None, max_length=192)
    lookup_term: str = Field(min_length=1, max_length=192)
    relation: str
    evidence: list[EvidenceItem] = Field(min_length=1, max_length=4)
    basis: str = Field(min_length=1, max_length=300)
    relevance: float = Field(strict=True, ge=0, le=1, allow_inf_nan=False)
    confidence: float = Field(strict=True, ge=0, le=1, allow_inf_nan=False)
    qualifiers: list[str] = Field(default_factory=list)
    skill_kind: Literal["SKILL", "TOOL", "METHOD", "EXPERIENCE", "CONDITION"] | None = (
        None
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
    ) = None
    polarity: Literal["positive", "negative", "unclear"] | None = None
    logic_quote: str | None = Field(default=None, max_length=1000)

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
class ParseOutcome:
    profile: ResumeProfile | None = None
    raw_text: str | None = None
    evidence: list[EvidenceItem] = field(default_factory=list)
    warnings: list[str] = field(default_factory=list)
    failure_code: str | None = None
    failure_reason: str | None = None
    parser_version: str = LOCAL_VERSION
    transient: bool = False
    extraction_complete: bool = True


@dataclass(frozen=True)
class ResumeFormat:
    kind: str
    suffix: str
