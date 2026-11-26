from pydantic import BaseModel, ConfigDict, Field

from app.common.constants.pagination_constants import DEFAULT_PAGE_SIZE, MAX_PAGE_SIZE


class BaseRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")


class PageRequest(BaseRequest):
    """Common request fields for a one-based page."""

    page_no: int = Field(default=1, alias="pageNo", ge=1)
    page_size: int = Field(default=DEFAULT_PAGE_SIZE, alias="pageSize", ge=1, le=MAX_PAGE_SIZE)

    @property
    def offset(self) -> int:
        return (self.page_no - 1) * self.page_size
