"""Read-only reconciliation of publication receipts, ES inputs and Milvus provenance."""

import argparse
import json
from collections import Counter
from itertools import batched

from sqlalchemy import select

from app.core.config import Settings
from app.core.database.engine import database_engine
from app.core.search.connection import create_elasticsearch
from app.core.search.indices import SearchStore
from app.core.vector import VectorStore, prepare_row
from app.models.system import sys_search_publication as publication
from app.services.recommendation.es_evidence import fingerprint
from app.services.search.vector_sync import source_inputs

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
                    vectors.manifest(d, 0),
                ]
            )
            for d in DOMAINS
        }


def _compare(settings, domain, items, groups, rows):
    """Counts only. Never include source text, identifiers or embeddings in diagnostics."""
    totals = Counter(owners=len(items), scopes=len(rows))
    expected = {}
    for item in items:
        owner = item["entity_id"]
        generation = item["generation"]
        if (
            item["es_generation"] != generation
            or item["es_status"] != ("withdrawn" if item["withdrawn"] else "ready")
            or item["vector_generation"] != generation
            or item["vector_status"]
            != (
                "withdrawn"
                if item["withdrawn"]
                else "ready"
                if item["vector_count"]
                else "empty"
            )
        ):
            totals["unacknowledged"] += 1
        scopes = groups.get(owner, [])
        if len(scopes) != item["vector_count"] or (item["withdrawn"] and scopes):
            totals["source_mismatch"] += 1
        for segment in scopes:
            row = prepare_row(settings, domain, segment)
            if row["id"] in expected:
                totals["duplicate_input"] += 1
            expected[row["id"]] = row
    for row in rows:
        wanted = expected.pop(row["id"], None)
        if wanted is None:
            totals["unexpected"] += 1
        elif any(row.get(key) != value for key, value in wanted.items()):
            totals["provenance_mismatch"] += 1
        else:
            totals["verified"] += 1
    totals["missing"] += len(expected)
    return totals


def audit(connection, store, vectors, domain, tenant=0):
    fields = publication.c
    records = connection.execute(
        select(publication)
        .where(fields.tenant_id == tenant, fields.domain == domain)
        .order_by(fields.entity_id)
    ).mappings()
    manifest = vectors.manifest(domain, tenant)
    owners = set()
    totals = Counter()
    for items in batched(records, 32):
        ids = [item["entity_id"] for item in items]
        owners.update(ids)
        groups = source_inputs(store, domain, tenant, items)
        rows = vectors.query(domain, tenant, ids)
        totals.update(_compare(store.settings, domain, items, groups, rows))
    totals["orphan_scopes"] = sum(v[0] not in owners for v in manifest.values())
    if manifest != vectors.manifest(domain, tenant):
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
    parser.add_argument("--tenant", type=int, default=0)
    args = parser.parse_args()
    settings = Settings()
    engine = database_engine(settings)
    try:
        with (
            engine.connect() as connection,
            create_elasticsearch(settings) as client,
            VectorStore(settings) as vectors,
        ):
            vectors.check()
            store = SearchStore(client.options(request_timeout=60), settings)
            reports = {
                d: audit(connection, store, vectors, d, args.tenant)
                for d in ((args.domain,) if args.domain else DOMAINS)
            }
        print(json.dumps(reports, sort_keys=True))
        return int(any(map(failed, reports.values())))
    finally:
        engine.dispose()


if __name__ == "__main__":
    raise SystemExit(main())
