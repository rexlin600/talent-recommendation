"""Build and reconcile the ES read side. Only ingestion jobs may open source SQL."""

import logging
from calendar import monthrange
from contextlib import ExitStack
from datetime import date
from itertools import batched
from time import time_ns

from elasticsearch import ApiError, TransportError
from sqlalchemy import select

from app.common.util.database_util import database_lock, database_now
from app.common.util.search_document import SOURCE_CONTENT, recall_tie
from app.core.search.connection import create_elasticsearch
from app.core.search.indices import (
    _new_index,
    _publish_aliases,
    _refresh,
    _write,
    document_id,
    owner_id,
    rebuild_names,
)
from app.models.job import job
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
from app.services.recommendation.plan import VERSION as RULE_CONTRACT
from app.services.search import es_delta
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


def _versions(client, index, ids):
    cols = [
        "source_key",
        "sync_meta",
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
    docs = {}
    for batch in batched(ids, 500):
        items = client.mget(
            index=index, ids=list(map(document_id, batch)), source_includes=cols
        )["docs"]
        if len(items) != len(batch) or any("error" in d for d in items):
            raise RuntimeError("Incomplete read of published versions")
        docs.update({owner_id(d["_id"]): d["_source"] for d in items if d.get("found")})
    return docs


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
        "sync_meta": {"type": "object", "enabled": False},
    }
    return (
        _mapping(JOB_MAPPING, **job_search.MAIN_PROPERTIES, **common),
        _mapping(
            TALENT_MAPPING,
            recall_tie={"type": "long"},
            coverage_keys={"type": "keyword"},
            verification_bytes={"type": "integer", "index": False},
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


def _receipt_mapping(client, index):
    for info in client.indices.get_mapping(index=index).values():
        props = info["mappings"].get("properties", {})
        missing = {
            k: v for k, v in WINDOW_MAPPING["properties"].items() if k not in props
        }
        if missing:
            client.indices.put_mapping(index=index, properties=missing)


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
        # Upgrade existing strict mappings in place. Missing metadata triggers
        # one document refresh, with no need to drop aliases or history.
        for index, info in client.indices.get_mapping(index=list(targets)).items():
            props = info["mappings"]["properties"]
            stored = {"type": "object", "enabled": False}
            additions = {}
            is_person = "experiences" in props
            schema = business_mappings()[int(is_person)]["properties"]
            additions.update({k: v for k, v in schema.items() if k not in props})
            if (
                not is_person
                and "requirements" in props
                and "rule_spec" not in props["requirements"]["properties"]
            ):
                additions["requirements"] = {
                    "type": "nested",
                    "properties": {"rule_spec": stored},
                }
            target = (
                props["experiences"]["properties"] if "experiences" in props else props
            )
            missing = {
                k: stored
                for k in ("semantic_sources", "semantic_expansions")
                if k not in target
            }
            if is_person:
                missing.update(
                    {
                        k: v
                        for k, v in schema["experiences"]["properties"].items()
                        if k not in target
                    }
                )
                if "evidence_passages" in props:
                    fields = {
                        k: v
                        for k, v in schema["evidence_passages"]["properties"].items()
                        if k not in props["evidence_passages"]["properties"]
                    }
                    if fields:
                        additions["evidence_passages"] = {
                            "type": "nested",
                            "properties": fields,
                        }
            if "source_content" not in target:
                missing["source_content"] = SOURCE_CONTENT
            if missing and "experiences" in props:
                additions["experiences"] = {"type": "nested", "properties": missing}
            else:
                additions.update(missing)
            if additions:
                client.indices.put_mapping(index=index, properties=additions)
        _receipt_mapping(client, store.windows)
        return targets, targets
    for name, mapping in (
        (store.windows, WINDOW_MAPPING),
        (store.feedback, FEEDBACK_MAPPING),
    ):
        if not client.indices.exists(index=name):
            _new_index(client, name, mapping, settings.recommendation_es_shards)
    _receipt_mapping(client, store.windows)
    mappings = business_mappings()
    physical = rebuild_names(client, *targets)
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
            query={"bool": {"filter": [{"term": {"ready": True}}]}},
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
    return sorted(ids)[:size]


def _pages(conn, domain, size, store, owners):
    if owners is not None:
        yield from batched(sorted(set(owners)), size)
        return
    after = 0
    while ids := source_page(conn, domain, after, size, store=store):
        yield ids
        if len(ids) < size:
            return
        after = ids[-1]


def _keys(conn, domain, ids, store, *, live=None, observations=None):
    jobs = domain == "job"
    result = es_delta.source_keys(
        conn,
        store.today,
        store.settings,
        job_ids=ids if jobs else [],
        talent_ids=[] if jobs else ids,
        live=live,
        observations=observations,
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
            doc = docs.setdefault(owner, {"talent_id": owner, "active": False})
            doc["source_generation"] = doc.get("generation", 0)
            doc.update(
                generation=generation, source_key=key, recall_tie=recall_tie(owner)
            )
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
        projected = talent_search.project_many(
            conn, docs, publish_facts=store.settings.talent_fact_publication_enabled
        )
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
        if domain == "talent":
            talent_search.material_summary(doc)
        if doc["vector_count"] and not doc.get("active", doc.get("ready", False)):
            raise ValueError("Ineligible semantic source")
    return docs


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
            "sync_meta",
            "verification_bytes",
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
    observations = {}
    keys = _keys(conn, domain, ids, store, observations=observations)
    previous = {} if rebuild else _versions(client, main, ids)
    removed = previous.keys() - keys.keys()
    changed = {
        i: key
        for i, key in keys.items()
        if i not in previous
        or not previous[i].get("source_key")
        or previous[i].get("sync_meta", {}).get("contract") != RULE_CONTRACT
        or not previous[i].get("generation")
        or previous[i].get("sync_meta", {}).get("recommendation_key") != key
    }
    if not changed and not removed:
        return
    generation = max(
        time_ns() // 1000,
        1 + max((v.get("generation", 0) for v in previous.values()), default=0),
    )
    if domain == "talent" and not rebuild and changed:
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
    fmt = es_delta.projection_format(store.settings)
    same = {}
    for i, doc in docs.items():
        digest = _material_hash(domain, doc, fmt)
        doc["sync_meta"] = {
            "contract": RULE_CONTRACT,
            "writer": "es_sync/6",
            "observed_key": observations.get((domain, i), keys[i]),
            "recommendation_key": keys[i],
            "material_hash": digest,
        }
        if (
            previous.get(i, {}).get("source_key")
            and previous[i].get("sync_meta", {}).get("contract") == RULE_CONTRACT
            and previous[i].get("generation")
            and previous[i].get("sync_meta", {}).get("material_hash") == digest
        ):
            same[i] = doc["sync_meta"]
    for i in same:
        del docs[i]
    owners = set(docs) | removed
    if not owners and not same:
        return
    if pos:
        publication.touch(owners)
        if same:
            publication.touch(same.keys(), metadata=True)
        if not rebuild:
            # New owners have no old window membership. Only changed existing
            # owners require reverse invalidation, including reserve and review.
            publication.invalidations.update(owners.intersection(previous))
    if same:
        # Keep the published source/proof pair and the vector generation stable.
        for i, meta in same.items():
            client.update(
                index=main,
                id=document_id(i),
                doc={"sync_meta": meta},
                require_alias=True,
            )
        _refresh(client, main)
        counters["es_reused"] = counters.get("es_reused", 0) + len(same)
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


def _sync(engine, store, *, rebuild, limit=None, domain=None, owners=None):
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
            for ids in _pages(
                conn,
                kind,
                size,
                None if rebuild else store,
                None if rebuild else owners,
            ):
                _project(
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
                if not rebuild:
                    conn.rollback()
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
        logger.info(
            "ES publication switched jobs=%d talents=%d experiences=%d withdrawals=%d",
            counters["es_jobs"],
            counters["es_talents"],
            counters["es_experiences"],
            counters["es_withdrawn"],
        )
    elif domain != "job":
        if limit and owners is None:
            try:
                counters.update(
                    refresh_due(store, store.today, limit, publication=publication)
                )
            except Exception as exc:  # noqa: BLE001 - complete successful owner publications
                logger.warning("Daily gate refresh deferred (%s)", type(exc).__name__)
                counters["es_gate_failed"] = 1
        if not publication.started and owners is None:
            publication.recover()
        publication.finish(jobs=store.jobs)
    if rebuild or domain != "job":
        from app.dao.recommendation.windows import dirty_all, dirty_members
        from app.services.recommendation.run_cache import scope_of

        scope_hash = bytes.fromhex(scope_of(store.settings))
        if rebuild:
            dirty_all(engine, scope_hash)
        elif publication.invalidations:
            for chunk in batched(publication.invalidations, 500):
                dirty_members(engine, scope_hash, chunk)
        from app.core.search import withdrawals
        from app.dao.talent.reviewed_facts import acknowledge

        scope = owners if not rebuild else None
        if store.settings.talent_fact_publication_enabled:
            acknowledge(engine, store, owners=scope)
        withdrawals.release(engine, store, scope, _versions)
    return counters


def sync(
    engine,
    settings,
    *,
    rebuild=False,
    limit=None,
    domain=None,
    allow_bootstrap=True,
    owners=None,
):
    if owners is not None and not domain:
        raise ValueError("Targeted ES delivery requires a domain")
    if domain not in ("talent", "job", None):
        raise ValueError("Unknown domain")
    with ExitStack() as locks, create_elasticsearch(settings) as client:
        store = RecommendationStore(client.options(request_timeout=60), settings)
        cold = not client.indices.exists_alias(name=store.jobs)
        if cold and not allow_bootstrap:
            raise RuntimeError("Job index is not initialized")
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
        return _sync(
            engine, store, rebuild=rebuild, limit=limit, domain=domain, owners=owners
        )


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
