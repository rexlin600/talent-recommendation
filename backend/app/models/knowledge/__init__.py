"""SQLAlchemy Core mappings and catalog definitions for the knowledge base."""

from ._metadata import metadata as metadata
from .catalog import CATALOGS as CATALOGS
from .catalog import JOB_MAPPING_SUBJECT as JOB_MAPPING_SUBJECT
from .catalog import RESUME_MAPPING_SUBJECT as RESUME_MAPPING_SUBJECT
from .catalog import TALENT_MAPPING_SUBJECT as TALENT_MAPPING_SUBJECT
from .catalog import Catalog as Catalog
from .ops_kb_mapping_occurrence import ops_kb_mapping_occurrence as ops_kb_mapping_occurrence
from .ops_kb_mapping_review_event import ops_kb_mapping_review_event as ops_kb_mapping_review_event

mapping_occurrence = ops_kb_mapping_occurrence
mapping_review_event = ops_kb_mapping_review_event
