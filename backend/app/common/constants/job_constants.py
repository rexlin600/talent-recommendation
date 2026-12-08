"""Shared limits for job source intake and extraction."""

MAX_JOB_TEXT = 120_000
MAX_EXTRACTED_JOB_TEXT_BYTES = 2**24 - 1  # MySQL MEDIUMTEXT
JOB_CLOUD_PARSER_VERSION = "job-llm-v2"
JOB_PARSE_LEASE_SECONDS = 360
