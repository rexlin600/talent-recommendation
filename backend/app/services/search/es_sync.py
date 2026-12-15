"""Build and reconcile the ES read side. Only ingestion jobs may open source SQL."""

import logging
from calendar import monthrange
from contextlib import ExitStack
from datetime import date
from itertools import batched
from uuid import uuid4

from elasticsearch import ApiError, TransportError
from elasticsearch.helpers import scan
from sqlalchemy import select

from app.common.util.database_util import database_lock, database_now
from app.core.search.connection import create_elasticsearch
from app.core.search.indices import (
    _new_index,
    _publish_aliases,
    _refresh,
    _write,
    document_id,
    owner_id,
)
from app.models.job import job
from app.models.system import sys_talent_search_refresh
from app.models.talent import talent
from app.services.job import search as job_search
from app.services.job.search.documents import JOB_MAPPING, job_document
from app.services.recommendation import es_publication
from app.services.recommendation.early_proof import GateCatalog
from app.services.recommendation.es_evidence import (
    LIGHT_FIELDS,
    split_talent,
)
from app.services.recommendation.es_gate_refresh import refresh_due
from app.services.recommendation.es_store import RecommendationStore
from app.services.recommendation.es_windows import FEEDBACK_MAPPING, WINDOW_MAPPING
from app.services.search import es_delta
from app.services.search import publication as outbox
from app.services.talent import search as talent_search
from app.services.talent.search.documents import TALENT_MAPPING, talent_documents

logger = logging.getLogger(__name__)


def _mapping(source, **additions):
    return source | {
        "properties": source["properties"]
        | {"source_key": {"type": "keyword", "ignore_above": 1024}}
        | additions
    }


def _add_birth_bounds(doc, today):
    y, m, d = (doc.get("birth_" + part) for part in ("year", "month", "day"))
    if not y or (d is not None and m is None):
        return
    try:
        low = date(y, m if m is not None else 1, d if d is not None else 1)
        high = date(
            y,
            m if m is not None else 12,
            d if d is not None else monthrange(y, m or 12)[1],
        )
    except ValueError:
        return
    if high <= today:
        doc.update(born_from=low.isoformat(), born_to=high.isoformat())


def _versions(client, index, ids=None):
    cols = [
        "source_key",
        "proof_key",
        "facts_token",
        "portrait_token",
        "status",
        "generation",
        "profile_version",
        "source_generation",
        "active",
        "resume_id",
        "ready",
    ]
    if ids is not None:
        docs = {}
        for batch in batched(ids, 500):
            items = client.mget(
                index=index, ids=list(map(document_id, batch)), source_includes=cols
            )["docs"]
            if len(items) != len(batch) or any("error" in d for d in items):
                raise RuntimeError("Incomplete read of published versions")
            docs.update(
                {owner_id(d["_id"]): d["_source"] for d in items if d.get("found")}
            )
        return docs
    return {
        owner_id(hit["_id"]): hit["_source"]
        for hit in scan(client, index=index, query={"_source": cols}, size=500)
    }


def _check_targets(client, targets):
    # Check both business aliases in one cluster-state snapshot. An alias with multiple
    # targets could scan an older edition while writing the current one.
    indices = client.indices.get_alias(name=list(targets))
    if len(indices) != len(targets):
        raise RuntimeError("Expected distinct ES recommendation indices")
    for alias in targets:
        entries = [
            info["aliases"][alias]
            for info in indices.values()
            if alias in info["aliases"]
        ]
        if len(entries) != 1 or entries[0].get("is_write_index") is False:
            raise RuntimeError(f"Expected a single writable target for {alias}")


def business_mappings():
    """Job and talent mappings used for both index creation and schema export."""
    common = {
        "generation": {"type": "long"},
        "proof_key": {"type": "keyword"},
        "vector_count": {"type": "integer"},
    }
    return (
        _mapping(JOB_MAPPING, **job_search.MAIN_PROPERTIES, **common),
        _mapping(
            TALENT_MAPPING,
            born_from={"type": "date"},
            born_to={"type": "date"},
            practices={"type": "object", "enabled": False},
            source_generation={"type": "long"},
            **(
                {k: v for k, v in LIGHT_FIELDS.items() if k != "rank_input"}
                | es_publication.MAPPING
                | talent_search.MAIN_PROPERTIES
                | common
            ),
        ),
    )


def _legacy_aliases(store):
    return f"{store.jobs}_segment", f"{store.talents}_experience"


def _targets(store, rebuild):
    client, settings = store.client, store.settings
    targets = (store.jobs, store.talents)
    if not rebuild:
        _check_targets(client, targets)
        if any(
            client.indices.exists_alias(name=name) for name in _legacy_aliases(store)
        ):
            raise RuntimeError(
                "Upgrade legacy domain aliases with sync_recommendation_es --rebuild"
            )
        return targets, targets
    for name, mapping in (
        (store.windows, WINDOW_MAPPING),
        (store.feedback, FEEDBACK_MAPPING),
    ):
        if not client.indices.exists(index=name):
            _new_index(client, name, mapping, settings.recommendation_es_shards)
    suffix = uuid4().hex[:12]
    mappings = business_mappings()
    physical = tuple(f"{alias}-{suffix}" for alias in targets)
    # Align segment order with the repair cursor for early termination on each shard.
    for name, mapping, order in zip(
        physical, mappings, ("job_id", "talent_id"), strict=True
    ):
        _new_index(
            client, name, mapping, settings.recommendation_es_shards, order=order
        )
    return targets, physical


def _seed_incremental_catalog(store, catalog):
    """An incremental talent page need not have a matching job update.

    Reuse a bounded sample once per incremental batch. This is only an
    optimization: a missing, obsolete or incomplete sample cannot change
    eligibility. The queried fingerprint still has to match the live rule.
    """
    if not catalog.remaining or catalog.sampled:
        return
    catalog.sampled = True
    try:
        page = store.client.options(request_timeout=3, max_retries=0).search(
            index=store.jobs,
            query={
                "bool": {
                    "filter": [{"term": {"ready": True}}, {"term": {"tenant_id": 0}}]
                }
            },
            size=min(128, catalog.remaining),
            sort=[{"job_id": "desc"}],
            source_includes=[
                "ready",
                "duties",
                "title",
                "requirements",
                "expansions",
                "query_tokens",
            ],
            track_total_hits=False,
            allow_partial_search_results=False,
        )
        catalog.observe(dict(hit["_source"], header={}) for hit in page["hits"]["hits"])
    except (ApiError, TransportError, KeyError, ValueError, TypeError) as exc:
        logger.warning("Optional rule vocabulary unavailable (%s)", type(exc).__name__)


def _search_ids(store, domain, query, size):
    index = store.talents if domain == "talent" else store.jobs
    page = store.client.search(
        index=index,
        query=query,
        size=size,
        source=False,
        sort=[{f"{domain}_id": "asc"}],
        track_total_hits=False,
        allow_partial_search_results=False,
    )
    if page.get("timed_out") or page.get("_shards", {}).get("failed"):
        raise RuntimeError("Incomplete reconciliation page")
    return [owner_id(hit["_id"]) for hit in page["hits"]["hits"]]


def source_page(conn, domain, after, size, *, store=None):
    """Ordered union includes ES-only IDs even if a source row was hard-deleted."""
    key = talent.c.id if domain == "talent" else job.c.id
    ids = set(conn.scalars(select(key).where(key > after).order_by(key).limit(size)))
    if store is not None:
        ids.update(
            _search_ids(store, domain, {"range": {f"{domain}_id": {"gt": after}}}, size)
        )
    q = outbox.c
    ids.update(
        conn.scalars(
            select(q.entity_id)
            .where(
                q.domain == domain,
                q.tenant_id == 0,
                q.entity_id > after,
                q.es_status != "withdrawn",
            )
            .order_by(q.entity_id)
            .limit(size)
        )
    )
    return sorted(ids)[:size]


def _keys(conn, domain, ids, store, *, live=None):
    jobs = domain == "job"
    result = es_delta.source_keys(
        conn,
        store.today,
        store.settings,
        job_ids=ids if jobs else [],
        talent_ids=[] if jobs else ids,
        live=live,
    )
    return result[0 if jobs else 1]


def _compose(conn, store, domain, keys, generation, gate_catalog):
    if domain == "job":
        # Seal the execution plan once, after normalizing the stored requirements.
        docs = {i: job_document(conn, i, store.today, compile_plan=False) for i in keys}
        for i, doc in docs.items():
            if not doc:
                raise ValueError("Missing job in snapshot")
            doc.update(generation=generation, proof_key=keys[i], source_key=keys[i])
        gate_catalog.observe(docs.values())
        projected = job_search.project_many(conn, docs)
    else:
        docs = talent_documents(conn, list(keys), store.today)
        for owner, key in keys.items():
            doc = docs.setdefault(
                owner, {"talent_id": owner, "tenant_id": 0, "active": False}
            )
            doc.update(generation=generation, source_key=key)
            if doc["active"]:
                _add_birth_bounds(doc, store.today)
                fields, proof = split_talent(
                    doc,
                    store.today,
                    templates=gate_catalog.templates(doc),
                    store_packet=False,
                )
                doc.update(fields)
                doc.update(proof)
            else:
                doc["proof_key"] = key
        projected = talent_search.project_many(conn, docs)
    for i, doc in docs.items():
        doc.update(projected[i])
        if domain == "talent":
            talent_search.compact_facts(doc)
            units = doc["experiences"]
        else:
            if doc.get("ready"):
                from app.services.recommendation.compiled_match import (
                    publication_schedule,
                )

                doc["execution_plan"] = publication_schedule(doc)
            units = [doc]
        doc["vector_count"] = sum(unit["input_state"] == "eligible" for unit in units)
        if doc["vector_count"] and not doc.get("active", doc.get("ready", False)):
            raise ValueError("Ineligible semantic source")
    return docs


def _published(row, doc):
    return bool(
        row
        and doc
        and row["es_status"] == "ready"
        and row["source_key"] == doc.get("source_key")
        and row["es_generation"] == doc.get("generation")
    )


def _material_hash(domain, doc, format_key):
    # Compare actual rewritten terms, requirements, bound evidence and vector
    # inputs. An unrelated catalog release alone must not invalidate the entire
    # Milvus collection. Profile, archive and adopted-source revisions stay in.
    def clean(d):
        skip = {
            "generation",
            "proof_key",
            "source_key",
            "rank_input",
        }
        if domain == "job":
            skip.add("lexicon_version")
        return {k: v for k, v in d.items() if k not in skip}

    data = clean(doc)
    if domain == "job" and "header" in data:
        data["header"] = {
            k: v for k, v in data["header"].items() if k != "comparison_lexicon_version"
        }
        data["execution_plan"] = {
            k: v for k, v in data.get("execution_plan", {}).items() if k != "seal"
        }
    return es_delta._digest(format_key, data)


def _same_edition(previous, current):
    return bool(previous and current) and all(
        previous.get(field) == value for field, value in current.items()
    )


def _project(
    conn, store, domain, ids, physical, counters, *, rebuild, catalog, publication
):
    """Project a snapshot page. A changed edition loses its old eligibility before
    replacement. An unchanged edition only advances the observation cursor.
    """
    client = store.client
    pos = 0 if domain == "job" else 1
    main = physical[pos]
    existing = outbox.records(conn, domain, ids)
    keys = _keys(conn, domain, ids, store)
    previous = {} if rebuild else _versions(client, main, ids)
    removed = (
        set(previous) | {i for i, v in existing.items() if v.es_status != "withdrawn"}
    ) - keys.keys()
    changed = {
        i: key
        for i, key in keys.items()
        if rebuild
        or not _published(existing.get(i), previous.get(i))
        or (existing[i].get("observed_key") or existing[i].source_key) != key
    }
    if not changed and not removed:
        return []
    generation = outbox.next_generation(existing)
    generations = {}
    if domain == "talent":
        q = sys_talent_search_refresh.c
        generations = dict(
            conn.execute(
                select(q.talent_id, q.generation).where(q.talent_id.in_(ids))
            ).all()
        )
        if not rebuild and changed:
            _seed_incremental_catalog(store, catalog)
    docs = (
        _compose(conn, store, domain, changed, generation, catalog) if changed else {}
    )
    if not rebuild and docs:
        live = {}
        with conn.engine.connect() as latest:
            fresh = _keys(latest, domain, list(docs), store, live=live)
        # A vocabulary-only update may race this page. Retain a complete
        # edition only when the live business version and eligibility agree.
        stale = {i for i in docs if fresh.get(i) != keys[i]}
        if stale:
            removed.update(
                i
                for i in stale
                if i not in fresh
                or not _same_edition(previous.get(i), live.get((domain, i)))
            )
            for i in stale:
                del docs[i]
            counters["es_deferred"] += len(stale)
    if domain == "talent":
        for owner, doc in docs.items():
            doc["source_generation"] = generations.get(owner, 0)
    fmt = es_delta.projection_format(store.settings)
    hashes = {i: _material_hash(domain, doc, fmt) for i, doc in docs.items()}
    same = {
        i: keys[i]
        for i in docs
        if _published(existing.get(i), previous.get(i))
        and existing[i].get("material_hash") == hashes[i]
    }
    if same:
        outbox.observe(conn.engine, existing, same)
        for i in same:
            del docs[i]
        counters["es_reused"] = counters.get("es_reused", 0) + len(same)
    items = outbox.stage(
        conn.engine, domain, docs, removed, generation, generations, hashes
    )
    owners = set(docs) | removed
    if not owners:
        return []
    if pos:
        publication.touch(owners)
    if not rebuild:
        # Withdraw changed business versions first, but avoid a visibility
        # gap during vocabulary-only updates. Readers check the generation.
        fields = (
            ("active", "profile_version", "source_generation", "resume_id")
            if pos
            else ("status", "ready", "facts_token", "portrait_token")
        )
        retiring = {
            i
            for i in owners.intersection(previous)
            if i in removed
            or not _same_edition(previous[i], {k: docs[i].get(k) for k in fields})
        }
        if retiring:
            _write(client, main, {}, retiring)
            _refresh(client, main)
    if docs:
        _write(client, main, docs, require_alias=not rebuild)
        if not rebuild:
            _refresh(client, main)
    counters["es_" + domain + "s"] += len(docs)
    field = "experiences" if pos else "duties"
    counters["es_" + field] += sum(len(d[field]) for d in docs.values())
    counters["es_withdrawn"] += len(removed)
    return items


def _sync(engine, store, *, rebuild, limit=None, domain=None):
    client = store.client
    aliases, physical = _targets(store, rebuild)
    publication = es_publication.Publisher(client, physical[1], rebuild=rebuild)
    totals = ("es_jobs", "es_talents")
    counters = dict.fromkeys(
        (
            *totals,
            "es_duties",
            "es_experiences",
            "es_withdrawn",
            "es_failed",
            "es_deferred",
        ),
        0,
    )
    enabled = store.settings.vector_index_enabled
    pending = []
    with engine.connect().execution_options(isolation_level="REPEATABLE READ") as conn:
        conn.exec_driver_sql("START TRANSACTION WITH CONSISTENT SNAPSHOT, READ ONLY")
        store.today = database_now(conn).date()
        catalog = GateCatalog(store.today)
        if not rebuild:
            _refresh(client, list(aliases))
        size = min(
            limit or store.settings.recommendation_es_batch_size,
            store.settings.recommendation_es_batch_size,
        )
        for kind in ("job", "talent") if rebuild or not domain else (domain,):
            after = 0
            while ids := source_page(
                conn, kind, after, size, store=None if rebuild else store
            ):
                items = _project(
                    conn,
                    store,
                    kind,
                    ids,
                    physical,
                    counters,
                    rebuild=rebuild,
                    catalog=catalog,
                    publication=publication,
                )
                if rebuild:
                    pending.extend(items)
                else:
                    if items:
                        outbox.acknowledge_es(engine, items, enabled=enabled)
                    conn.rollback()
                after = ids[-1]
                if len(ids) < size:
                    break
    if rebuild:
        _refresh(client, list(physical))
        for index, key in zip(physical, totals, strict=True):
            result = client.count(index=index)
            if result["count"] != counters[key] or result["_shards"]["failed"]:
                raise RuntimeError(
                    "Incomplete domain rebuild, retaining existing aliases"
                )
        publication.finish()
        _publish_aliases(
            client,
            dict(zip(aliases, physical, strict=True)),
            retire=_legacy_aliases(store),
        )
        # Only hand the new generation to Milvus after both aliases are visible.
        outbox.acknowledge_es(engine, pending, enabled=enabled)
        logger.info(
            "ES publication switched jobs=%d talents=%d experiences=%d withdrawals=%d",
            counters["es_jobs"],
            counters["es_talents"],
            counters["es_experiences"],
            counters["es_withdrawn"],
        )
    elif domain != "job":
        if limit:
            try:
                counters.update(
                    refresh_due(store, store.today, limit, publication=publication)
                )
            except Exception as exc:  # noqa: BLE001 - complete successful owner publications
                logger.warning("Daily gate refresh deferred (%s)", type(exc).__name__)
                counters["es_gate_failed"] = 1
        if not publication.started:
            publication.recover()
        publication.finish(jobs=store.jobs)
    return counters


def sync(engine, settings, *, rebuild=False, limit=None, domain=None):
    if domain not in ("talent", "job", None):
        raise ValueError("Unknown domain")
    with ExitStack() as locks, create_elasticsearch(settings) as client:
        store = RecommendationStore(client.options(request_timeout=60), settings)
        cold = not client.indices.exists_alias(name=store.jobs)
        # Always take the same order for startup, rebuild and manual reconciliation.
        # Incremental jobs can now publish independent aliases at the same time.
        scopes = ("job", "talent") if (cold or rebuild or not domain) else (domain,)
        for kind in scopes:
            acquired = locks.enter_context(database_lock(engine, f"es-{kind}"))
            if not acquired:
                raise PublicationBusy(kind)
        if cold and not rebuild:
            rebuild = not any(
                client.indices.exists_alias(name=a) for a in (store.jobs, store.talents)
            )
        return _sync(engine, store, rebuild=rebuild, limit=limit, domain=domain)


class PublicationBusy(RuntimeError):
    """Another publisher owns these aliases."""


def refresh_changed(engine, settings, limit, *, domain=None):
    if not settings.elasticsearch_url or not settings.recommendation_es_prefix:
        return {}
    try:
        return sync(engine, settings, limit=limit, domain=domain)
    except PublicationBusy:
        logger.warning("Domain publication already running (%s)", domain)
        return {"deferred": 1}
    except Exception as exc:  # noqa: BLE001 - sanitize task failures at the scheduler boundary
        frame = exc.__traceback__
        while frame.tb_next:
            frame = frame.tb_next
        logger.warning(
            "Domain refresh failed (%s, %s, %s:%d)",
            domain,
            type(exc).__name__,
            frame.tb_frame.f_code.co_name,
            frame.tb_lineno,
        )
        return {"es_failed": 1, "failed": 1}
