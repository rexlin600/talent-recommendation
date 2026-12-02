"""Internal input and result records used by resume parsing."""

from dataclasses import dataclass, field

from app.common.constants.resume_parser_constants import LOCAL_VERSION
from app.schemas.resume.profile import ResumeProfile
from app.schemas.resume.response import EvidenceItem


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


@dataclass(frozen=True)
class ResumeFormat:
    kind: str
    suffix: str
