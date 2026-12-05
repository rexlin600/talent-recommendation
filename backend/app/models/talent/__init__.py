"""SQLAlchemy Core table mappings."""

from ._metadata import metadata as metadata
from .talent import talent as talent
from .talent_identity import talent_identity as talent_identity
from .talent_match_candidate import talent_match_candidate as talent_match_candidate
from .talent_profile import talent_profile as talent_profile
from .talent_profile_evidence import talent_profile_evidence as talent_profile_evidence
from .talent_profile_finding import talent_profile_finding as talent_profile_finding
from .talent_profile_signal import talent_profile_signal as talent_profile_signal
from .talent_profile_supplement import (
    talent_profile_supplement as talent_profile_supplement,
)
from .talent_resume import talent_resume as talent_resume
