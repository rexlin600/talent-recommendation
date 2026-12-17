"""Reconcile talent and job vectors through the same worker as vectorSearchRefresh."""

import argparse
import json
from collections import Counter

from app.core.config import Settings
from app.core.database.engine import database_engine
from app.services.search.vector_sync import sync


def deliver(engine, settings, *, limit=32, batches=1, reuse_only_from=None):
    if not settings.vector_index_enabled:
        raise ValueError("Enable VECTOR_INDEX_ENABLED to publish Milvus vectors")
    if not settings.elasticsearch_url or not settings.recommendation_es_prefix:
        raise ValueError("Configure the source ES indices before delivery")
    if limit < 1 or batches < 1:
        raise ValueError("Expected positive batch bounds")
    totals = Counter()
    for _ in range(batches):
        result = sync(
            engine,
            settings,
            limit=limit,
            max_changes=limit,
            reuse_only_from=reuse_only_from,
        )
        totals.update(result)
        if (
            result.get("failed")
            or result.get("deferred")
            or result.get("vector_owners", 0) < limit
        ):
            break
    return totals


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--limit", type=int, default=32, help="Owners per scheduler run"
    )
    parser.add_argument("--batches", type=int, default=1, help="Maximum scheduler runs")
    parser.add_argument(
        "--reuse-only-from",
        metavar="DATABASE",
        help="Read verified embeddings from the previous Milvus database. Fail on missing inputs without calling the model.",
    )
    args = parser.parse_args()
    settings = Settings()
    engine = database_engine(settings)
    try:
        report = deliver(engine, settings, **vars(args))
        print(json.dumps(report, sort_keys=True))
        return int(bool(report["failed"] or report["deferred"]))
    finally:
        engine.dispose()


if __name__ == "__main__":
    raise SystemExit(main())
