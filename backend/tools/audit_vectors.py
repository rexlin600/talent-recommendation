"""Read-only reconciliation of ES inputs and Milvus provenance."""

import argparse
import json
from collections import Counter
from itertools import batched

from app.core.config import Settings
from app.core.search.connection import create_elasticsearch
from app.core.search.indices import SearchStore
from app.core.vector import VectorError, VectorStore
from app.services.recommendation.es_evidence import fingerprint
from app.services.search.vector_sync import (
    documents,
    expected_rows,
    indexed_owners,
    matches,
    source_owners,
)

DOMAINS = ("job", "talent")


def stamp(settings):
    """Opaque snapshot marker for local recommendation comparisons."""
    if not settings.recommendation_vector_enabled:
        return {}
    with VectorStore(settings) as vectors:
        return {
            d: fingerprint(
                [
                    vectors.collections[d],
                    settings.dashscope_embedding_model,
                    settings.vector_embedding_version,
                    vectors.manifest(d),
                ]
            )
            for d in DOMAINS
        }


def _compare(settings, domain, docs, rows):
    totals = Counter(owners=len(docs), scopes=len(rows))
    try:
        expected = expected_rows(settings, domain, docs)
    except (KeyError, ValueError, VectorError):
        totals["source_mismatch"] += 1
        return totals
    for row in rows:
        wanted = expected.pop(row["id"], None)
        if wanted is None:
            totals["unexpected"] += 1
        elif not matches(wanted, row):
            totals["provenance_mismatch"] += 1
        else:
            totals["verified"] += 1
    totals["missing"] += len(expected)
    return totals


def audit(store, vectors, domain):
    manifest = vectors.manifest(domain)
    owners = set(indexed_owners(store, domain))
    totals = Counter()
    sources = set()
    for ids in batched(sorted(owners), 32):
        docs = documents(store, domain, ids)
        page = source_owners(domain, docs)
        sources.update(page)
        rows = vectors.query(domain, page)
        totals.update(_compare(store.settings, domain, docs, rows))
    totals["orphan_scopes"] = sum(v[0] not in sources for v in manifest.values())
    if manifest != vectors.manifest(domain):
        raise RuntimeError(
            "Milvus changed during the audit. Retry against a stable publication."
        )
    return totals


def failed(report):
    return any(
        value
        for key, value in report.items()
        if key not in ("owners", "scopes", "verified")
    )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--domain", choices=DOMAINS)
    args = parser.parse_args()
    settings = Settings()
    with create_elasticsearch(settings) as client, VectorStore(settings) as vectors:
        store = SearchStore(client, settings)
        vectors.check()
        reports = {
            domain: audit(store, vectors, domain)
            for domain in ([args.domain] if args.domain else DOMAINS)
        }
        print(json.dumps(reports, sort_keys=True))
        return int(any(map(failed, reports.values())))


if __name__ == "__main__":
    raise SystemExit(main())
