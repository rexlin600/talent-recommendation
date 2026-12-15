"""Benchmark-only, anonymous request-boundary and ES transport diagnostics."""

from contextlib import contextmanager
from contextvars import ContextVar
from time import perf_counter
from unittest.mock import patch

from elastic_transport import Urllib3HttpNode
from fastapi import FastAPI

from app.services.recommendation import es_live

_active = ContextVar("recommendation_trace", default=None)


@contextmanager
def trace_request():
    values = {"es": []}
    token = _active.set(values)
    try:
        yield values
    finally:
        _active.reset(token)


@contextmanager
def trace_boundaries():
    transport = Urllib3HttpNode.perform_request
    invoke = FastAPI.__call__
    live = es_live.live_page

    def instrumented(node, method, target, *args, **kwargs):
        record = _active.get()
        start = perf_counter()
        response = transport(node, method, target, *args, **kwargs)
        if record is not None:
            # Never persist paths, request bodies, query strings or identifiers.
            path = target.split("?")[0]
            op = next(
                (part for part in path.split("/") if part.startswith("_")), "other"
            )
            record["es"].append(
                {
                    "op": method + " " + op,
                    "ms": (perf_counter() - start) * 1000,
                    "requestBytes": len(kwargs.get("body") or b""),
                    "responseBytes": len(response.body or b""),
                }
            )
        return response

    async def traced_api(app, scope, receive, send):
        record = _active.get()
        if record is None or scope["type"] != "http":
            return await invoke(app, scope, receive, send)
        record["enter"] = perf_counter()
        try:
            return await invoke(app, scope, receive, send)
        finally:
            record["exit"] = perf_counter()

    def traced_live(*args, **kwargs):
        record = _active.get()
        if record is None:
            return live(*args, **kwargs)
        record["begin"] = perf_counter()
        try:
            return live(*args, **kwargs)
        finally:
            record["end"] = perf_counter()

    with (
        patch.object(Urllib3HttpNode, "perform_request", instrumented),
        patch.object(FastAPI, "__call__", traced_api),
        patch.object(es_live, "live_page", traced_live),
    ):
        yield


def breakdown(record, total_ms):
    return {
        "es": record["es"],
        "toServiceMs": (record["begin"] - record["enter"]) * 1000,
        "inServiceMs": (record["end"] - record["begin"]) * 1000,
        "fromServiceMs": (record["exit"] - record["end"]) * 1000,
        "clientMs": total_ms - (record["exit"] - record["enter"]) * 1000,
    }
