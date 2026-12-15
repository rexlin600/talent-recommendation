"""推荐工作台按请求取得检索存储，不依赖 MySQL 会话。"""

from collections.abc import Iterator
from typing import Annotated

from fastapi import Depends, Request

from app.services.recommendation.es_store import online_store
from app.services.recommendation.service import RecommendationWorkspace


def workspace(request: Request) -> Iterator[RecommendationWorkspace]:
    with online_store(request.app.state.recommendation_settings) as store:
        yield RecommendationWorkspace(store)


Service = Annotated[RecommendationWorkspace, Depends(workspace)]
