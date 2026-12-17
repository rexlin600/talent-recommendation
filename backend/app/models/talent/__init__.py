"""SQLAlchemy Core table mappings."""

from ._metadata import metadata as metadata
from .talent import talent as talent
from .talent_contact_preference import (
    talent_contact_preference as talent_contact_preference,
)
from .talent_fact_review import talent_fact_review as talent_fact_review
from .talent_identity import talent_identity as talent_identity
from .talent_match_candidate import talent_match_candidate as talent_match_candidate
from .talent_portrait import talent_portrait as talent_portrait
from .talent_portrait_evidence import (
    talent_portrait_evidence as talent_portrait_evidence,
)
from .talent_portrait_finding import talent_portrait_finding as talent_portrait_finding
from .talent_portrait_signal import talent_portrait_signal as talent_portrait_signal
from .talent_portrait_supplement import (
    talent_portrait_supplement as talent_portrait_supplement,
)
from .talent_resume import talent_resume as talent_resume
