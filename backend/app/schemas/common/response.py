from typing import Generic, Self, TypeVar

from pydantic import BaseModel, ConfigDict, Field

from app.common.enums.http_enums import ResponseStatus
from app.exception.error_codes import ErrorCode
from app.schemas.common.request import PageRequest

T = TypeVar("T")


class ApiResponse(BaseModel, Generic[T]):
    """Envelope shared by JSON API responses."""

    model_config = ConfigDict(populate_by_name=True)

    status: ResponseStatus
    msg: str
    data: T | None
    error_code: ErrorCode | None = Field(alias="errorCode")
    error_msg: str | None = Field(alias="errorMsg")
    request_id: str = Field(alias="requestId")

    @classmethod
    def ok(cls, data: T | None, request_id: str) -> Self:
        return cls(
            status=ResponseStatus.OK,
            msg="成功",
            data=data,
            error_code=None,
            error_msg=None,
            request_id=request_id,
        )

    @classmethod
    def error(cls, code: ErrorCode, message: str, request_id: str, data: T | None = None) -> Self:
        return cls(
            status=ResponseStatus.ERROR,
            msg=message,
            data=data,
            error_code=code,
            error_msg=message,
            request_id=request_id,
        )


class ErrorDetails(BaseModel):
    retryable: bool | None = None
    fields: list[list[str | int]] | None = None


class Page(BaseModel, Generic[T]):
    """A page of response data, inside the standard API envelope."""

    model_config = ConfigDict(populate_by_name=True)

    items: list[T] = Field(alias="list")
    total: int = Field(ge=0)
    page_no: int = Field(alias="pageNo")
    page_size: int = Field(alias="pageSize")

    @classmethod
    def from_request(cls, page: PageRequest, items: list[T], total: int) -> Self:
        return cls(items=items, total=total, page_no=page.page_no, page_size=page.page_size)
