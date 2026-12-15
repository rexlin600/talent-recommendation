from pydantic import BaseModel, ConfigDict, Field

from app.common.constants.pagination_constants import DEFAULT_PAGE_SIZE, MAX_PAGE_SIZE


class BaseRequest(BaseModel):
    """业务请求公共约束，拒绝未声明的参数。"""

    model_config = ConfigDict(extra="forbid")


class PageRequest(BaseRequest):
    """分页请求，页码从 1 开始，每页最多 100 条。"""

    page_no: int = Field(default=1, alias="pageNo", ge=1, description="页码，从 1 开始")
    page_size: int = Field(
        default=DEFAULT_PAGE_SIZE,
        alias="pageSize",
        ge=1,
        le=MAX_PAGE_SIZE,
        description="每页记录数，最多 100 条",
    )

    @property
    def offset(self) -> int:
        return (self.page_no - 1) * self.page_size
