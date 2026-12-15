"""Measure the real POST /live API in-process against a local Elasticsearch.

Use identical arguments and RECOMMENDATION_BENCH_KEY across runs to compare
page order without exporting any IDs. Output is JSON on stdout. Windows and
feedback start empty. The first request is reported separately from later runs.
By default only the application's in-process match memo is bypassed. The
Elasticsearch and filesystem caches are unchanged.
"""

import argparse
import hashlib
import hmac
import json
import math
import os
from concurrent.futures import ThreadPoolExecutor
from contextlib import ExitStack, contextmanager, nullcontext
from secrets import token_bytes
from statistics import median
from time import perf_counter
from unittest.mock import patch
from urllib.parse import urlsplit
from uuid import uuid4

from fastapi.testclient import TestClient
from pydantic.alias_generators import to_snake
from sqlalchemy.engine import Engine

from app.apps.web.api.recommendation import dependencies
from app.apps.web.main import create_app
from app.core.config import Settings
from app.schemas.common.request import PageRequest
from app.services.recommendation import es_live, es_windows
from app.services.recommendation.es_store import online_store
from tools.recommendation_profile import profile_load
from tools.recommendation_request_trace import (
    breakdown,
    trace_boundaries,
    trace_request,
)


def _positive(value):
    number = int(value)
    if number <= 0:
        raise argparse.ArgumentTypeError("Expected a positive integer")
    return number


def _numbers(value):
    return [_positive(n) for n in value.split(",")]


def _read_targets(store):
    # Resolve every read alias in one cluster state. Alias swaps mid-run must
    # not silently change which corpus is used for a timing sample.
    fields = ("jobs", "talents", "segments", "experiences")
    aliases = {name: getattr(store, name) for name in fields}
    state = store.client.indices.get_alias(name=list(aliases.values()))
    targets = {}
    for field, alias in aliases.items():
        matches = [name for name, info in state.items() if alias in info["aliases"]]
        if len(matches) != 1:
            raise RuntimeError(f"Expected one physical index for {field}")
        targets[field] = matches[0]
    return targets


@contextmanager
def _isolated_api(settings):
    if urlsplit(settings.elasticsearch_url or "").hostname not in {
        "localhost",
        "127.0.0.1",
        "::1",
    }:
        raise ValueError("ELASTICSEARCH_URL must be local")
    # Keep setup connections out of the worker. The application lifespan and
    # the measured requests share one separate pool, just like a Web worker.
    with online_store(settings.model_copy()) as store, ExitStack() as stack:
        targets = _read_targets(store)
        prefix = "bench_live_" + uuid4().hex
        for name, mapping in (
            ("windows", es_windows.WINDOW_MAPPING),
            ("feedback", es_windows.FEEDBACK_MAPPING),
        ):
            index = f"{prefix}_{name}"
            # Only a successful creation registers cleanup. Never derive a
            # deletion target from application settings or a user-supplied alias.
            store.client.indices.create(
                index=index,
                mappings=mapping,
                settings={"number_of_shards": 1, "auto_expand_replicas": "0-1"},
            )
            stack.callback(store.client.indices.delete, index=index)
            targets[name] = index

        @contextmanager
        def isolated_store(_settings):
            # Keep request validation, transport, serialization and the
            # actual page receipt write inside the measured request.
            with online_store(_settings) as isolated:
                for field, value in targets.items():
                    setattr(isolated, field, value)
                yield isolated

        application = create_app()
        application.state.recommendation_settings = settings
        if getattr(settings, "recommendation_preload", False):
            from app.services.recommendation import es_startup

            stack.enter_context(
                patch.object(es_startup, "online_store", isolated_store)
            )
        started = perf_counter()
        with (
            patch.object(dependencies, "online_store", isolated_store),
            patch.object(
                Engine, "connect", side_effect=AssertionError("SQL access")
            ) as sql,
            TestClient(application) as api,
        ):
            application.state.start_bench_ms = (perf_counter() - started) * 1000
            yield api
            sql.assert_not_called()


def _timings(funnel, elapsed, memo):
    """Separate end-to-end wall time from the in-service timer on each request."""
    fields = {to_snake(k): v for k, v in funnel.items()}
    if memo == "off" and fields.get("reused_count") != 0:
        raise RuntimeError("Expected reused_count=0 with --memo off")
    # Keep the signed difference: the service timer can be rounded to whole ms.
    return {
        "end_to_end_ms": elapsed,
        "funnel_ms": fields["elapsed_ms"],
        "outside_funnel_ms": elapsed - fields["elapsed_ms"],
        "phase_ms": fields.get("phase_ms", {}),
        "search_ms": fields.get("search_ms", {}),
        **{
            name: value
            for name, value in fields.items()
            if name.endswith(("_count", "_rejected"))
            or name == "supplemental_qualified"
        },
    }


def _summary(rows):
    """Percentiles of observed samples only. An absent stage is not a 0 ms run."""
    result = {}
    for key in sorted({name for row in rows for name in row}):
        values = [row[key] for row in rows if key in row]
        if isinstance(values[0], dict):
            result[key] = _summary(values)
        else:
            values.sort()
            result[key] = {
                "n": len(values),
                "p50": median(values),
                "p95": values[math.ceil(0.95 * len(values)) - 1],
            }
    return result


def _measure(api, args):
    with ExitStack() as stack:
        if args.memo == "off":
            stack.enter_context(
                patch.object(es_live.memo, "get", new=lambda key: es_live.MISS)
            )
            stack.enter_context(
                patch.object(es_live.memo, "put", new=lambda key, check: None)
            )
        if getattr(args, "trace", False):
            stack.enter_context(trace_boundaries())
        return _run(api, args)


def _run(api, args):
    supplied = os.getenv("RECOMMENDATION_BENCH_KEY")
    secret = supplied.encode() if supplied else token_bytes(32)
    jobs = args.jobs or [args.job_id]
    slots = list(dict.fromkeys([args.job_id, *jobs]))

    def signature(value):
        return hmac.new(secret, json.dumps(value).encode(), hashlib.sha256).hexdigest()

    def request(item):
        job, page = item
        with (
            trace_request() if getattr(args, "trace", False) else nullcontext()
        ) as trace:
            start = perf_counter()
            response = api.post(
                f"/v1/recommendations/jobs/{job}/live",
                json={"pageNo": page, "pageSize": args.page_size},
            )
            elapsed = (perf_counter() - start) * 1000
        if response.status_code != 200:
            raise RuntimeError(
                f"Recommendation API returned HTTP {response.status_code}"
            )
        data = response.json()["data"]
        ids = [row["talentId"] for row in data["items"]]
        return {
            **({"trace": breakdown(trace, elapsed)} if trace is not None else {}),
            "jobSlot": slots.index(job),
            "page": page,
            "actualPage": data["pageNo"],
            "ms": elapsed,
            "total": data["total"],
            "funnel": data["funnel"],
            "timings": _timings(data["funnel"], elapsed, args.memo),
            "orderHmac": signature(ids),
        }

    focus = [(args.job_id, page) for page in args.pages]
    mixed = [(job, 1) for job in jobs]
    state = getattr(getattr(api, "app", None), "state", None)
    report = {
        "startupMs": getattr(state, "start_bench_ms", None),
        "warmup": getattr(state, "recommendation_warmup", {}),
        "startupCollectionMs": getattr(
            getattr(getattr(api, "app", None), "state", None),
            "startup_collection_ms",
            0,
        ),
        "first": request(focus[0]),
        "memo": args.memo,
        "sharedKey": bool(supplied),
        "pageSize": args.page_size,
        "sets": {},
    }
    for group, sequence, workers in (
        ("focus", focus * 3, 1),
        ("mix", mixed, 1),
        ("concurrent", focus * 2 + mixed, args.clients),
    ):
        if group not in args.sets:
            continue
        diagnostics = getattr(args, "diagnostics", None)
        profiler = (
            profile_load(allocations=diagnostics == "allocations")
            if diagnostics
            else nullcontext()
        )
        with profiler as counters, ThreadPoolExecutor(max_workers=workers) as pool:
            start = perf_counter()
            samples = list(pool.map(request, sequence * args.rounds))
            seconds = perf_counter() - start
        timings = _summary([s["timings"] for s in samples])
        wall = timings["end_to_end_ms"]
        report["sets"][group] = {
            "requestHmac": signature([sequence, args.rounds, args.page_size, workers]),
            "clients": workers,
            "n": len(samples),
            "qps": len(samples) / seconds,
            "ms50": wall["p50"],
            "ms95": wall["p95"],
            "max": max(s["ms"] for s in samples),
            "ms99": sorted(s["ms"] for s in samples)[
                math.ceil(len(samples) * 0.99) - 1
            ],
            **({"process": counters} if counters is not None else {}),
            "timings": timings,
            "results": samples,
        }
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--job-id", type=_positive, required=True, help="Focus job")
    parser.add_argument(
        "--jobs", type=_numbers, help="Comma-separated jobs in mixed workload order"
    )
    parser.add_argument("--pages", type=_numbers, default="1,2,3")
    parser.add_argument("--page-size", type=_positive, default=20)
    parser.add_argument("--rounds", type=_positive, default=2)
    parser.add_argument("--clients", type=_positive, default=4)
    parser.add_argument(
        "--memo",
        choices=("off", "on"),
        default="off",
        help="Enable the in-process matching memo (default: off)",
    )
    parser.add_argument(
        "--sets", type=lambda s: s.split(","), default="focus,mix,concurrent"
    )
    parser.add_argument(
        "--diagnostics",
        choices=("process", "allocations"),
        help="Separate diagnostic run. Allocation tracing substantially changes latency.",
    )
    parser.add_argument(
        "--trace",
        action="store_true",
        help="Instrument Web and ES boundaries for a separate diagnostic run",
    )
    args = parser.parse_args()
    if set(args.sets) - {"focus", "mix", "concurrent"}:
        parser.error("Expected a comma-separated subset of focus,mix,concurrent")
    PageRequest(pageSize=args.page_size)
    with _isolated_api(Settings()) as api:
        report = _measure(api, args)
    print(json.dumps(report))


if __name__ == "__main__":
    main()
