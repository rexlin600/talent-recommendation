"""推荐工作台按请求取得检索存储，不依赖 MySQL 会话。"""

from collections.abc import Iterator
from typing import Annotated

from fastapi import Depends, Request

from app.services.recommendation.es_store import online_store
from app.services.recommendation.service import RecommendationWorkspace


def workspace(request: Request) -> Iterator[RecommendationWorkspace]:
    with online_store(request.app.state.recommendation_settings) as store:
        # Only the post-decision fact proposal sink may use the source engine.
        # Reads, adjudication, pagination and feedback remain ES/Redis-only.
        store.fact_engine = getattr(
            getattr(request.app.state, "resume_service", None), "engine", None
        )
        yield RecommendationWorkspace(store)


Service = Annotated[RecommendationWorkspace, Depends(workspace)]
