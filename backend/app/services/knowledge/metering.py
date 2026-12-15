"""One privacy-safe record per provider call, including retries and missing usage."""

import json
import logging
from contextlib import contextmanager
from time import perf_counter

logger = logging.getLogger(__name__)


def consumption(usage):
    data = usage if isinstance(usage, dict) else {}

    def count(*names):
        for name in names:
            v = data.get(name)
            if type(v) is int and v >= 0:
                return v
        return None

    inp, out = (
        count("input_tokens", "prompt_tokens"),
        count("output_tokens", "completion_tokens"),
    )
    total = count("total_tokens")
    if total is None and inp is not None and out is not None:
        total = inp + out
    return {"input_tokens": inp, "output_tokens": out, "total_tokens": total}


@contextmanager
def provider_call(domain, operation, model):
    started = perf_counter()
    result = {}
    successful = False
    try:
        yield result
        successful = True
    finally:
        logger.info(
            "knowledge_usage %s",
            json.dumps(
                {
                    "domain": domain,
                    "operation": operation,
                    "model": model,
                    "elapsed_ms": round((perf_counter() - started) * 1000, 3),
                    "received": successful,
                    **consumption(result.get("usage")),
                },
                ensure_ascii=False,
            ),
        )
