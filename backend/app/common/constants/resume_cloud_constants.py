"""Bailian parsing protocol limits and public messages."""

import re
from datetime import timedelta

from app.common.enums.resume_enums import ParseStatus

FILE_ID = re.compile(r"^[A-Za-z0-9_-]{1,192}$")
MAX_JSON_BYTES = 8 * 1024 * 1024
LEASE_WRITEBACK_RESERVE_SECONDS = 3.0
DOCUMENT_POLL_DELAYS = (1, 2, 4, 8)
DOCUMENT_RETRY_STATUSES = (400, 404, 409, 422)
FILE_LIST_MAX_PAGES = 12
FILE_LIST_PAGE_SIZE = 1000
CLEANUP_BUDGET_SECONDS = 100
INLINE_CLEANUP_BUDGET_SECONDS = 2.0
INLINE_CLEANUP_RETRY_DELAYS = (0, 0.5, 0.5)
RECONCILIATION_GRACE = timedelta(hours=2)
TERMINAL_PARSE_STATUSES = (
    ParseStatus.SUCCEEDED,
    ParseStatus.FAILED,
    ParseStatus.CANCELLED,
)
ERROR_MESSAGES = {
    "CLOUD_CONFIGURATION": "百炼简历解析未配置。",
    "CLOUD_TIMEOUT": "百炼简历解析暂时超时，可稍后重试。",
    "CLOUD_BUSY": "百炼简历解析暂不可用，可稍后重试。",
    "CLOUD_REJECTED": "百炼简历解析拒绝了当前格式或请求。",
    "CLOUD_BAD_RESPONSE": "百炼简历解析返回格式异常。",
    "CLOUD_FILE_NOT_READY": "百炼文档仍在准备中，可稍后重试。",
    "CLOUD_LEASE_ENDED": "解析租约已失效。",
}
