from app.exception.error_codes import ErrorCode


class BusinessError(Exception):
    """A business failure with a client-facing message and HTTP status."""

    def __init__(
        self,
        code: ErrorCode,
        message: str | None = None,
        status_code: int | None = None,
        *,
        retryable: bool = False,
    ) -> None:
        super().__init__(code.description if message is None else message)
        self.code = code
        self.status_code = code.http_status if status_code is None else status_code
        self.retryable = retryable


class MissingSetting(RuntimeError):
    def __init__(self, name: str) -> None:
        super().__init__(f"缺少配置 {name}")


class ProbeError(RuntimeError):
    """An integration responded with an unexpected result."""
