from typing import Self

from pydantic import BaseModel, ConfigDict, Field

from app.common.enums.http_enums import ResponseStatus
from app.exception.error_codes import ErrorCode
from app.schemas.common.request import PageRequest


class ApiResponse[T](BaseModel):
    """统一响应，成功时返回业务数据，失败时附带错误码和可公开的说明。"""

    model_config = ConfigDict(populate_by_name=True)

    status: ResponseStatus = Field(description="请求结果，ok 表示成功，error 表示失败")
    msg: str = Field(description="面向调用方的结果提示")
    data: T | None = Field(
        description="成功时为业务结果，失败时可包含参数错误和重试提示"
    )
    error_code: ErrorCode | None = Field(
        alias="errorCode", description="八位业务错误码，成功时为空"
    )
    error_msg: str | None = Field(
        alias="errorMsg", description="失败时与提示信息一致，成功时为空"
    )
    request_id: str = Field(
        alias="requestId",
        description="服务端生成的请求追踪标识，与响应头 X-Request-ID 一致",
    )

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
    def error(
        cls, code: ErrorCode, message: str, request_id: str, data: T | None = None
    ) -> Self:
        return cls(
            status=ResponseStatus.ERROR,
            msg=message,
            data=data,
            error_code=code,
            error_msg=message,
            request_id=request_id,
        )


class ErrorDetails(BaseModel):
    """请求失败的重试提示和参数错误位置。"""

    retryable: bool | None = Field(default=None, description="当前操作是否可重试")
    fields: list[list[str | int]] | None = Field(
        default=None,
        description="参数错误的定位路径列表，每条路径依次包含参数来源、字段名或数组下标",
    )


class Page[T](BaseModel):
    """分页结果，包含当前页数据和符合条件的总条数。"""

    model_config = ConfigDict(populate_by_name=True)

    items: list[T] = Field(
        alias="list", description="当前页的业务记录，顺序与查询结果一致"
    )
    total: int = Field(ge=0, description="符合查询条件的总条数")
    page_no: int = Field(alias="pageNo", description="页码，从 1 开始")
    page_size: int = Field(alias="pageSize", description="每页记录数，最多 100 条")

    @classmethod
    def from_request(cls, page: PageRequest, items: list[T], total: int) -> Self:
        return cls(
            items=items, total=total, page_no=page.page_no, page_size=page.page_size
        )
