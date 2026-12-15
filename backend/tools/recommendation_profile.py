"""Optional process-wide counters for the isolated benchmark (never in live requests)."""

import gc
import sys
import tracemalloc
from contextlib import contextmanager
from threading import Lock
from time import perf_counter, process_time
from unittest.mock import patch

from elastic_transport import Urllib3HttpNode


@contextmanager
def profile_load(*, allocations=False):
    result = {
        "es_calls": 0,
        "request_body_bytes": 0,
        "response_body_bytes": 0,
        "es_call_ms_sum": 0.0,
        "gc_events": 0,
        "gc_pause_ms": 0.0,
    }
    lock = Lock()
    started = None

    def observe(phase, info):
        nonlocal started
        if phase == "start":
            started = perf_counter()
        elif started is not None:
            result["gc_events"] += 1
            result["gc_pause_ms"] += (perf_counter() - started) * 1000
            started = None

    original = Urllib3HttpNode.perform_request

    def instrumented(self, *args, **options):
        start = perf_counter()
        response = original(self, *args, **options)
        with lock:
            result["es_calls"] += 1
            result["es_call_ms_sum"] += (perf_counter() - start) * 1000
            result["response_body_bytes"] += len(response.body or b"")
            result["request_body_bytes"] += len(options.get("body") or b"")
        return response

    own_trace = allocations and not tracemalloc.is_tracing()
    if own_trace:
        tracemalloc.start()
    gc.callbacks.append(observe)
    try:
        with patch.object(Urllib3HttpNode, "perform_request", instrumented):
            cpu = process_time()
            yield result
            result["cpu_ms"] = (process_time() - cpu) * 1000
            if own_trace:
                result["python_live_bytes"], result["python_peak_bytes"] = (
                    tracemalloc.get_traced_memory()
                )
            if sys.platform in {"linux", "darwin"}:
                import resource

                rss = resource.getrusage(resource.RUSAGE_SELF).ru_maxrss
                result["process_peak_rss_bytes"] = (
                    rss if sys.platform == "darwin" else rss * 1024
                )
    finally:
        gc.callbacks.remove(observe)
        if own_trace:
            tracemalloc.stop()
