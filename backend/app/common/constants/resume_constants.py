"""Limits shared by resume management entry points."""

import re

UPLOAD_MAX_FILES = 100
UPLOAD_MAX_BYTES = 50 * 1024 * 1024
EXPORT_MAX_RESUMES = 200
MAX_PARSE_WORKERS = 10
RESUME_DOMAIN = "resume"
RESUME_INTAKE_LOCK = "resume-intake"
DEFAULT_RESUME_ACTOR = "9527"
SEMANTIC_OCCURRENCE_PREFIX = "semantic."

CONTACT_FIELD_NAMES = {1: "phone", 2: "email", 3: "wechat"}
TRANSIENT_PARSE_REASON = "可暂时恢复的解析异常"
PARSE_FAILURE_CODE_RE = re.compile(r"^[A-Z0-9_]{1,64}$")
MAX_PREVIEW_LENGTH = 8000
MAX_PROFILE_BYTES = 12_000_000
