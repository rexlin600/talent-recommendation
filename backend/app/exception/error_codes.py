from enum import IntEnum, unique
from http import HTTPStatus


@unique
class ErrorDomain(IntEnum):
    """Two-digit prefixes reserved for the API's error domains."""

    COMMON = 10
    RESUME = 20
    TALENT = 21
    JOB = 22
    KNOWLEDGE = 23
    RECOMMENDATION = 24
    EVALUATION = 25

    def code(self, sequence: int) -> int:
        if not 1 <= sequence <= 999_999:
            raise ValueError("Error sequence must be between 1 and 999999")
        return self.value * 1_000_000 + sequence


@unique
class ErrorCode(IntEnum):
    """业务错误码，前两位标识业务域，后六位标识具体错误。"""

    description: str
    http_status: HTTPStatus

    def __new__(cls, code: int, description: str, http_status: HTTPStatus):
        member = int.__new__(cls, code)
        member._value_ = code
        member.description = description
        member.http_status = http_status
        return member

    INVALID_REQUEST = (
        ErrorDomain.COMMON.code(1),
        "请求字段缺失或格式有误",
        HTTPStatus.UNPROCESSABLE_ENTITY,
    )
    INVALID_FILTER = (
        ErrorDomain.COMMON.code(2),
        "筛选条件有误",
        HTTPStatus.UNPROCESSABLE_ENTITY,
    )
    NOT_FOUND = ErrorDomain.COMMON.code(3), "资源不存在", HTTPStatus.NOT_FOUND
    METHOD_NOT_ALLOWED = (
        ErrorDomain.COMMON.code(4),
        "请求方法不受支持",
        HTTPStatus.METHOD_NOT_ALLOWED,
    )
    HTTP_ERROR = ErrorDomain.COMMON.code(5), "请求失败", HTTPStatus.BAD_REQUEST
    INTERNAL_ERROR = (
        ErrorDomain.COMMON.code(6),
        "服务内部错误，请稍后重试",
        HTTPStatus.INTERNAL_SERVER_ERROR,
    )
    DEPENDENCY_UNAVAILABLE = (
        ErrorDomain.COMMON.code(7),
        "业务服务暂不可用",
        HTTPStatus.SERVICE_UNAVAILABLE,
    )
    DEPENDENCY_RETRY = (
        ErrorDomain.COMMON.code(8),
        "依赖暂不可用，请稍后重试",
        HTTPStatus.SERVICE_UNAVAILABLE,
    )
    UPSTREAM_UNAVAILABLE = (
        ErrorDomain.COMMON.code(9),
        "上游服务暂不可用",
        HTTPStatus.SERVICE_UNAVAILABLE,
    )
    RESOURCE_LIMIT = (
        ErrorDomain.COMMON.code(10),
        "请求超过资源限制",
        HTTPStatus.REQUEST_ENTITY_TOO_LARGE,
    )
    VERSION_CONFLICT = ErrorDomain.COMMON.code(11), "记录已更新", HTTPStatus.CONFLICT
    FORBIDDEN = ErrorDomain.COMMON.code(12), "无权执行此操作", HTTPStatus.FORBIDDEN
    RESUME_UPLOAD_BUSY = (
        ErrorDomain.RESUME.code(1),
        "已有批次正在上传，请稍后重试",
        HTTPStatus.CONFLICT,
    )
    RESUME_BATCH_CONFLICT = (
        ErrorDomain.RESUME.code(2),
        "批次键已绑定其他文件或接入参数",
        HTTPStatus.CONFLICT,
    )
    RESUME_STATE_CONFLICT = (
        ErrorDomain.RESUME.code(3),
        "当前状态无法完成此操作",
        HTTPStatus.CONFLICT,
    )
    TALENT_PROFILE_INELIGIBLE = (
        ErrorDomain.TALENT.code(1),
        "仅正常且有已确认主简历的人才档案可重建画像",
        HTTPStatus.CONFLICT,
    )
