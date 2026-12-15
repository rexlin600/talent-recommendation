"""Bounded, optional warmup. No recommendation, score, receipt or feedback is created."""

import logging
from time import perf_counter

from starlette.routing import Match

from app.services.recommendation import milvus_live
from app.services.recommendation.es_bitmaps import registry
from app.services.recommendation.es_live import _Matcher
from app.services.recommendation.es_store import online_store

log = logging.getLogger(__name__)


def _routes(app):
    # Match only: materialize lazy route contexts without invoking an endpoint.
    path = "/v1/recommendations/jobs/1/select"
    scope = {"type": "http", "method": "POST", "path": path, "root_path": ""}
    for route in app.router.routes:
        if route.matches(scope)[0] == Match.FULL:
            break


def _plans(store):
    page = store.client.search(
        index=store.jobs,
        query={
            "bool": {"filter": [{"term": {"ready": True}}, {"term": {"tenant_id": 0}}]}
        },
        size=512,
        sort=[{"job_id": "desc"}],
        source_includes=[
            "job_id",
            "header",
            "requirements",
            "expansions",
            "execution_plan",
        ],
        track_total_hits=False,
        allow_partial_search_results=False,
    )
    if page.get("timed_out"):
        return 0
    for item in page["hits"]["hits"]:
        # Keys bind the rules and knowledge digest. The click still reads
        # the current job, confirms its status and checks the digest.
        _Matcher(store, item["_source"])
    return len(page["hits"]["hits"])


def prepare(app):
    settings = app.state.recommendation_settings
    stats = {}
    start = perf_counter()
    try:
        milvus_live.preconnect(settings)
        _routes(app)
        stats["routes_ms"] = (perf_counter() - start) * 1000
        if (
            settings.recommendation_bitmap_limit
            and settings.recommendation_funnel_enabled
        ):
            with online_store(settings) as store:
                start_read = perf_counter()
                snap = registry.preload(store)
                stats["roster_ms"] = (perf_counter() - start_read) * 1000
                if snap is not None:
                    stats["people"] = len(snap.owners)
                    stats["published"] = snap.publication is not None
                    start_plans = perf_counter()
                    stats["plans"] = _plans(store)
                    stats["plans_ms"] = (perf_counter() - start_plans) * 1000
    except Exception as exc:  # noqa: BLE001 - accelerators never gate service availability
        log.warning("Recommendation warmup skipped (%s)", type(exc).__name__)
    stats["elapsed_ms"] = (perf_counter() - start) * 1000
    app.state.recommendation_warmup = stats
