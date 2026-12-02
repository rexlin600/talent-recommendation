from typing import Any

from app.common.constants.resume_cloud_constants import FILE_ID
from app.exception.resume_errors import CloudError


def validate_cloud_file_id(value: Any) -> str:
    if not isinstance(value, str) or not FILE_ID.fullmatch(value):
        raise CloudError("CLOUD_BAD_RESPONSE")
    return value
