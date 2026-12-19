"""按请求绑定检索、授权范围、已读身份和推荐窗口存储。"""

import re
import secrets
from collections.abc import Iterator
from typing import Annotated

from fastapi import Depends, Request, Response

from app.services.recommendation.es_store import online_store
from app.services.recommendation.service import RecommendationWorkspace


def workspace(
    request: Request, response: Response
) -> Iterator[RecommendationWorkspace]:
    with online_store(request.app.state.recommendation_settings) as store:
        store.fact_engine = getattr(
            getattr(request.app.state, "resume_service", None), "engine", None
        )
        # A server-authenticated principal may share receipts across browsers.
        # The local single-user deployment only has a service actor, never use it
        # as the human reader. Anonymous reads stay scoped to this browser.
        principal = getattr(request.state, "user_id", None)
        if principal is not None:
            store.reader = "user/" + str(principal)
        else:
            reader = request.cookies.get("tr_reader", "")
            if not re.fullmatch(r"[0-9a-f]{64}", reader):
                reader = secrets.token_hex(32)
                response.set_cookie(
                    "tr_reader",
                    reader,
                    httponly=True,
                    samesite="strict",
                    secure=request.url.scheme == "https",
                    max_age=31536000,
                )
            store.reader = "browser/" + reader
        yield RecommendationWorkspace(store)


Service = Annotated[RecommendationWorkspace, Depends(workspace)]
