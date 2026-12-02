"""SQLAlchemy Core table mappings."""

from ._metadata import baseline_metadata as baseline_metadata
from .resume import resume as resume
from .resume_award import resume_award as resume_award
from .resume_basic import resume_basic as resume_basic
from .resume_certificate import resume_certificate as resume_certificate
from .resume_contact import resume_contact as resume_contact
from .resume_education import resume_education as resume_education
from .resume_intent import resume_intent as resume_intent
from .resume_language import resume_language as resume_language
from .resume_link import resume_link as resume_link
from .resume_parse_snapshot import resume_parse_snapshot as resume_parse_snapshot
from .resume_parse_task import resume_parse_task as resume_parse_task
from .resume_project_experience import (
    resume_project_experience as resume_project_experience,
)
from .resume_self_evaluation import resume_self_evaluation as resume_self_evaluation
from .resume_skill import resume_skill as resume_skill
from .resume_work_experience import resume_work_experience as resume_work_experience
