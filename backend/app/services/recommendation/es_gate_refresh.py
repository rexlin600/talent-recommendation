"""Re-evaluate day-dependent negative predicates, without republishing portraits."""

from elasticsearch.helpers import streaming_bulk

from app.core.search.indices import owner_id
from app.exception.errors import BusinessError
from app.services.recommendation import es_publication
from app.services.recommendation.early_proof import (
    DATED,
    DAY_MARKER,
    MAX_JOBS,
    GateCatalog,
    day_marker,
)
from app.services.recommendation.es_evidence import RANK_VERSION, decode_rank_input
from app.services.recommendation.es_gates import GATE_VERSION, _probe
from app.services.talent.search.documents import _FACTS


def _action(hit, catalog):
    from app.services.talent.search import restore_facts

    source = hit["_source"]
    if source["talent_id"] != owner_id(hit["_id"]) or not source.get("proof_key"):
        raise ValueError("Unexpected talent edition")
    document = source.copy()
    document.pop(es_publication.FIELD, None)
    if "experiences" in source:
        payload = restore_facts(source)
    else:
        # Legacy indices excluded the binary packet from _source.
        (document["rank_input"],) = hit["fields"]["rank_input"]
        payload = decode_rank_input(document.copy())
        if payload is None:
            raise ValueError("Missing ranking packet")
    facts = _FACTS.validate_python(payload["facts"])
    denials = {
        token
        for token in source["gate_denials"]
        if not token.startswith((DATED, DAY_MARKER))
    }
    templates = [
        (token, rule)
        for token, rule in catalog.templates(source)
        if token.startswith(DATED)
    ]
    if templates:
        denied = _probe(facts, [rule for _, rule in templates], catalog.today)
        denials.update(
            token for token, rule in templates if rule.requirement_id in denied
        )
        denials.update((DAY_MARKER, day_marker(catalog.today)))
    document["gate_denials"] = sorted(denials)
    # Pin the physical index returned by this search, even if an operator
    # switches aliases between the read and write. Never overwrite a newer
    # publication, a pending withdrawal, or a deletion.
    return {
        "_op_type": "index",
        "_index": hit["_index"],
        "_id": hit["_id"],
        "_if_seq_no": hit["_seq_no"],
        "_if_primary_term": hit["_primary_term"],
        "_source": document,
    }


def _due(store, today, limit):
    page = store.client.search(
        index=store.talents,
        query={
            "bool": {
                "filter": [
                    {"term": {"tenant_id": 0}},
                    {"term": {"active": True}},
                    {"term": {"gate_version": GATE_VERSION}},
                    {"term": {"rank_version": RANK_VERSION}},
                    {"term": {"gate_denials": DAY_MARKER}},
                ],
                "must_not": [
                    {"term": {"gate_denials": day_marker(today)}},
                    {"term": {"source_key": "pending"}},
                ],
            }
        },
        size=min(128, limit),
        source=True,
        stored_fields=["rank_input"],
        seq_no_primary_term=True,
        sort=["_doc"],
        track_total_hits=False,
        allow_partial_search_results=False,
    )
    if page.get("timed_out") or page.get("_shards", {}).get("failed"):
        raise RuntimeError("Incomplete daily repair page")
    return page["hits"]["hits"]


def refresh_due(store, today, limit, *, publication=None):
    """Process one bounded page. Old tokens cannot veto today's admission."""
    client = store.client
    if not (hits := _due(store, today, limit)):
        return {}
    if publication is not None:
        anchor = publication.touch(owner_id(hit["_id"]) for hit in hits)
        if anchor is not None and any(owner_id(hit["_id"]) == anchor for hit in hits):
            # The dirty barrier invalidated an optimistic concurrency token.
            # Read the new physical edition instead of ignoring the CAS.
            hits = _due(store, today, limit)
            publication.touch(owner_id(hit["_id"]) for hit in hits)
    jobs = client.search(
        index=store.jobs,
        query={
            "bool": {"filter": [{"term": {"tenant_id": 0}}, {"term": {"ready": True}}]}
        },
        size=MAX_JOBS,
        sort=[{"job_id": "asc"}],
        source_includes=[
            "ready",
            "title",
            "duties",
            "requirements",
            "expansions",
            "query_tokens",
        ],
        track_total_hits=False,
        allow_partial_search_results=False,
    )
    if jobs.get("timed_out") or jobs.get("_shards", {}).get("failed"):
        raise RuntimeError("Incomplete daily rule catalog")
    catalog = GateCatalog(today)
    catalog.observe(dict(job["_source"], header={}) for job in jobs["hits"]["hits"])
    actions = []
    for hit in hits:
        try:
            actions.append(_action(hit, catalog))
        except (BusinessError, ValueError, KeyError, TypeError):
            # Fail open on malformed/old editions. Do not stamp them current.
            continue
    written = 0
    if actions:
        for ok, _ in streaming_bulk(
            client,
            actions,
            chunk_size=80,
            max_chunk_bytes=5 * 1024**2,
            raise_on_error=False,
        ):
            written += int(ok)
        if written:
            refresh = client.indices.refresh(index=store.talents)
            if publication is not None and refresh["_shards"]["failed"]:
                raise RuntimeError("Incomplete daily repair refresh")
    # Conflicts and failures retain an expired marker and can be retried on
    # the next tick independently of source events, vectors and SQL cursors.
    return {"es_gate_refreshed": written, "es_gate_deferred": len(hits) - written}
