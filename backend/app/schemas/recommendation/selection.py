"""A live selection never reads a historical recommendation window."""

from pydantic import Field

from app.schemas.common.model import ApiModel
from app.schemas.common.request import PageRequest
from app.schemas.recommendation.workspace import (
    LiveRecommendationPage,
    RecommendationProject,
)


class RecommendationSelectionRequest(PageRequest):
    """选定岗位并读取实时推荐的分页请求。"""

    expected_portrait_token: str | None = Field(
        default=None,
        alias="expectedPortraitToken",
        pattern=r"^[0-9a-f]{32}$",
        description="刷新时指定已保存的画像版本。推荐索引尚未同步时不生成旧版推荐。",
    )


class RecommendationSelection(ApiModel):
    """同一岗位版本下的项目资料和实时推荐页。"""

    project: RecommendationProject = Field(description="与推荐页基于同一版本的招聘项目")
    page: LiveRecommendationPage | None = Field(
        description="实时推荐页，画像尚未就绪时可为空"
    )
    portrait_token: str | None = Field(
        default=None, description="条件发布时的岗位画像版本令牌"
    )
    sync_pending: bool = Field(
        default=False, description="最新岗位版本是否仍待同步至检索侧"
    )
