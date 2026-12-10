"""Public entry points for extracting and parsing job documents."""

from app.services.job.document import JobDocument, JobParseError, extract_job_documents

from .evidence import ParsedJob
from .profile import parse_job_document
from .schedule import work_schedule_times

__all__ = [
    "PARSER_VERSION",
    "JobDocument",
    "JobParseError",
    "ParsedJob",
    "extract_job_documents",
    "parse_job_document",
    "work_schedule_times",
]

PARSER_VERSION = "job-local-v5"
