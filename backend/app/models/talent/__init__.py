"""SQLAlchemy Core table mappings."""

from .construction import (
    talent_identity as talent_identity,
)
from .construction import (
    talent_match_candidate as talent_match_candidate,
)
from .construction import (
    talent_profile as talent_profile,
)
from .profile_details import (
    talent_profile_capability as talent_profile_capability,
)
from .profile_details import (
    talent_profile_evidence as talent_profile_evidence,
)
from .profile_details import (
    talent_profile_finding as talent_profile_finding,
)
from .profile_details import (
    talent_profile_qualification as talent_profile_qualification,
)
from .profile_details import (
    talent_profile_supplement as talent_profile_supplement,
)
from .profile_details import (
    talent_profile_tag as talent_profile_tag,
)
from .talent import talent as talent
from .talent_resume import talent_resume as talent_resume
from . import profile_versioning as profile_versioning
