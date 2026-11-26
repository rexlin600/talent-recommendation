from typing import Annotated
from uuid import uuid4

from fastapi import Depends, Request


def request_id(request: Request) -> str:
    if not hasattr(request.state, "request_id"):
        request.state.request_id = uuid4().hex
    return request.state.request_id


RequestId = Annotated[str, Depends(request_id)]
