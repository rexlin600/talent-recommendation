from __future__ import annotations

from typing import TYPE_CHECKING

from app.common.constants.resume_cloud_constants import ERROR_MESSAGES
from app.common.constants.resume_parser_constants import FAILURES
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError

if TYPE_CHECKING:
    from app.common.util.resume_file_util import SourceText


class ParseFailure(Exception):
    def __init__(self, code: str, source: SourceText | None = None):
        super().__init__(FAILURES[code])
        self.code = code
        self.source = source


class CloudError(Exception):
    def __init__(
        self, code: str, *, transient: bool = False, status: int | None = None
    ):
        super().__init__(ERROR_MESSAGES[code])
        self.code = code
        self.transient = transient
        self.status = status


def resume_not_found(message: str) -> BusinessError:
    return BusinessError(ErrorCode.NOT_FOUND, message)


def resume_conflict(message: str) -> BusinessError:
    return BusinessError(ErrorCode.RESUME_STATE_CONFLICT, message)
