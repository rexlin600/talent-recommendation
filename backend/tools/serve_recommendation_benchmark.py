"""Serve a local production UI build and isolated ES receipts for the browser benchmark."""

import argparse
import json
import os
import signal
from contextlib import ExitStack
from pathlib import Path
from threading import Lock
from time import perf_counter
from unittest.mock import patch
from urllib.parse import urlsplit
from uuid import uuid4

import uvicorn
from starlette.responses import FileResponse, Response
from starlette.staticfiles import StaticFiles

from app.apps.web.api.recommendation import dependencies
from app.apps.web.main import create_app
from app.core.config import Settings
from app.core.search.connection import create_elasticsearch
from app.services.recommendation import es_startup, latency
from app.services.recommendation.es_store import RecommendationStore, online_store
from app.services.recommendation.es_windows import FEEDBACK_MAPPING, WINDOW_MAPPING
from tools.benchmark_recommendation_es import _read_targets


def _terminate(_signum, _frame):
    # Uvicorn replays SIGTERM after gracefully stopping. Unwind ExitStack
    # instead of letting the OS exit before the isolated indices are removed.
    raise SystemExit(0)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--port", type=int, choices=(18961, 18962), default=18962)
    parser.add_argument("--dist", type=Path, default=Path("../frontend/dist"))
    parser.add_argument(
        "--reference", type=Path, help="Frozen audit_recall_depth reference"
    )
    parser.add_argument(
        "--job-mode",
        choices=("published", "copy"),
        default="published",
        help="Use an isolated copy of the published job index",
    )
    parser.add_argument(
        "--trace",
        type=Path,
        help="Private JSONL per physical read, no query or result data",
    )
    args = parser.parse_args()
    if args.job_mode != "published" and not args.reference:
        parser.error("Supply --reference to build an isolated job copy")
    settings = Settings()
    if urlsplit(settings.elasticsearch_url or "").hostname not in {
        "localhost",
        "127.0.0.1",
        "::1",
    }:
        parser.error("ELASTICSEARCH_URL must be local")
    if not (args.dist / "index.html").is_file():
        parser.error("Build the UI first")
    with create_elasticsearch(settings) as client, ExitStack() as stack:
        previous = signal.signal(signal.SIGTERM, _terminate)
        stack.callback(signal.signal, signal.SIGTERM, previous)
        source = RecommendationStore(client, settings)
        if args.reference:
            from tools.audit_recall_depth import _stamp
            from tools.recall_job_fixture import job_fixture

            if len(os.environ.get("RECOMMENDATION_BENCH_KEY", "")) < 24:
                parser.error("Provide the original audit key")
            ref = json.loads(args.reference.read_text())
            targets = {
                k: ref["sources"][k]
                for k in ("jobs", "talents", "segments", "experiences")
            }
            for field, value in targets.items():
                setattr(source, field, value)
            if _stamp(source) != ref["stamp"]:
                parser.error("Snapshot or audit key changed")
            stack.enter_context(job_fixture(source, ref["jobs"], args.job_mode))
            targets["jobs"] = source.jobs
        else:
            targets = _read_targets(source)
        prefix = "screen_live_" + uuid4().hex
        for field, mapping in (
            ("windows", WINDOW_MAPPING),
            ("feedback", FEEDBACK_MAPPING),
        ):
            index = prefix + "_" + field
            client.indices.create(
                index=index,
                mappings=mapping,
                settings={"number_of_shards": 1, "auto_expand_replicas": "0-1"},
            )
            stack.callback(client.indices.delete, index=index)
            targets[field] = index

        from contextlib import contextmanager

        @contextmanager
        def isolated(cfg):
            with online_store(cfg) as store:
                for field, index in targets.items():
                    setattr(store, field, index)
                yield store

        stack.enter_context(patch.object(dependencies, "online_store", isolated))
        stack.enter_context(patch.object(es_startup, "online_store", isolated))
        app = create_app()

        if args.trace:
            output = stack.enter_context(
                os.fdopen(
                    os.open(args.trace, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600),
                    "w",
                    buffering=1,
                )
            )
            lock = Lock()

        @app.middleware("http")
        async def workspace_only(request, call_next):
            path = request.url.path
            if path.startswith("/v1/") and not (
                path.startswith("/v1/recommendations/")
                and (
                    request.method == "GET"
                    or (
                        request.method == "POST" and path.endswith(("/live", "/select"))
                    )
                )
            ):
                return Response(status_code=404)
            if not args.trace or not path.endswith(("/live", "/select")):
                return await call_next(request)
            started = perf_counter()
            trace_id = uuid4().hex

            def record(values):
                with lock:
                    output.write(
                        json.dumps(
                            dict(values, request=trace_id, at=latency.elapsed(started))
                        )
                        + "\n"
                    )

            with latency.observe(record):
                response = await call_next(request)
                record({"event": "response", "status": response.status_code})
                response.headers["X-Recommendation-Trace"] = trace_id
                return response

        app.mount("/assets", StaticFiles(directory=args.dist / "assets"))

        @app.get("/recommendations", include_in_schema=False)
        def desk():
            return FileResponse(args.dist / "index.html")

        uvicorn.run(app, host="127.0.0.1", port=args.port, access_log=False)


if __name__ == "__main__":
    main()
