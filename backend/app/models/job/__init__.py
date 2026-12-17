"""SQLAlchemy Core mappings for jobs, job archives and job portraits."""

from ._metadata import baseline_metadata as baseline_metadata
from .archive_fields import JOB_ARCHIVE_FIELD_TABLES as JOB_ARCHIVE_FIELD_TABLES
from .job import job as job
from .job_basic import JOB_BASIC_FACT_DEFAULTS as JOB_BASIC_FACT_DEFAULTS
from .job_basic import job_basic as job_basic
from .job_compensation import job_compensation as job_compensation
from .job_contact import job_contact as job_contact
from .job_duty import job_duty as job_duty
from .job_interview import job_interview as job_interview
from .job_onboarding import job_onboarding as job_onboarding
from .job_plan import job_plan as job_plan
from .job_portrait import job_portrait as job_portrait
from .job_portrait_requirement import (
    job_portrait_requirement as job_portrait_requirement,
)
from .job_portrait_requirement_evidence import (
    job_portrait_requirement_evidence as job_portrait_requirement_evidence,
)
from .job_portrait_requirement_term import (
    job_portrait_requirement_term as job_portrait_requirement_term,
)
from .job_qualification import job_qualification as job_qualification
from .job_recommend_policy import job_recommend_policy as job_recommend_policy
from .job_work_address import job_primary_address as job_primary_address
from .job_work_address import job_work_address as job_work_address
from .job_work_address import primary_job_address_id as primary_job_address_id
from .job_work_content import job_work_content as job_work_content
from .job_work_time import job_work_time as job_work_time
from .parsing import job_parse_snapshot as job_parse_snapshot
from .parsing import job_parse_task as job_parse_task
