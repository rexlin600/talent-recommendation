"""Recommendation receipts and decisions in Elasticsearch.

Live queries write only the page the operator actually saw. Evidence is a
non-searchable snapshot, while the pair document atomically holds both its
latest fit verdict and the idempotency receipts that produced that verdict.
"""

from hashlib import sha256
from itertools import batched
from time import time_ns
from typing import Protocol

from elasticsearch import ConflictError, NotFoundError
from pydantic import TypeAdapter
from pydantic_core import to_json

from app.common.enums.recommendation_enums import MATCH_MODEL_VERSION
from app.common.util.resume_profile_util import redact_resume_text
from app.core.search.indices import document_id
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.schemas.recommendation.workspace import (
    LiveRecommendationPage,
    RecommendationCandidate,
    RecommendationFeedback,
    RecommendationWindow,
)
from app.services.recommendation.es_timing import phase
from app.services.recommendation.rules import cached_qualification_is_supported

_LONG = {"type": "long"}
_KEYWORD = {"type": "keyword"}
_PAYLOAD = {"type": "object", "enabled": False}

WINDOW_MAPPING = {
    "dynamic": "strict",
    "properties": {
        "record_kind": _KEYWORD,
        "scope_hash": _KEYWORD,
        "actor_key": _KEYWORD,
        "read_rev": _LONG,
        "id": _LONG,
        "job_id": _LONG,
        "title": {"type": "wildcard"},
        "facts_token": _LONG,
        "portrait_token": _KEYWORD,
        "model_version": _KEYWORD,
        "facet_version": _LONG,
        "lexicon_version": _LONG,
        "assessed_on": {"type": "date", "format": "strict_date"},
        "created_at": {"type": "date"},
        "created_by": _KEYWORD,
        "replacement_window_id": _LONG,
        "live": {"type": "boolean"},
        "size": {"type": "integer"},
        "snapshot": _PAYLOAD,
    },
}

FEEDBACK_MAPPING = {
    "dynamic": "strict",
    "properties": {
        "job_id": _LONG,
        "talent_id": _LONG,
        "verdict": {"type": "byte"},
        "reviewed_at": {"type": "date"},
        "receipts": _PAYLOAD,
    },
}

_ATTEMPTS = 6


def _unavailable():
    return BusinessError(
        ErrorCode.DEPENDENCY_UNAVAILABLE, "推荐索引暂时无法完整读取，请重试"
    )


def _conflict():
    return BusinessError(ErrorCode.VERSION_CONFLICT, "推荐依据已更新，请刷新后重试")


def _versioned(store, index, identifier):
    """Real-time GET with the primary term and sequence number for CAS."""
    try:
        result = store.client.get(index=index, id=str(identifier))
    except NotFoundError as exc:
        if isinstance(exc.body, dict) and exc.body.get("found") is False:
            return None, {}
        raise
    return result["_source"], {
        "if_seq_no": result["_seq_no"],
        "if_primary_term": result["_primary_term"],
    }


def _mget(store, index, ids, *, fields=None):
    docs = {}
    for batch in batched(dict.fromkeys(map(str, ids)), 250):
        response = store.client.mget(
            index=index,
            ids=list(batch),
            source_includes=fields,
            source_excludes=["source_content", "experiences.source_content"]
            if not fields
            else None,
        )
        if len(response["docs"]) != len(batch):
            raise _unavailable()
        for item in response["docs"]:
            if "error" in item:
                raise _unavailable()
            if item["found"]:
                docs[item["_id"]] = item["_source"]
    return docs


def _pages(store, index, query, *, key, fields, direction="asc", size=1000):
    # The exclusion query needs just the numeric sort key. Avoid decoding
    # potentially long feedback histories or counting every hit a second time.
    keys_only = fields == [key]
    cursor = None
    while True:
        page = store.client.search(
            index=index,
            query=query,
            size=size,
            sort=[{key: direction}],
            **({"source": False} if keys_only else {"source_includes": fields}),
            search_after=cursor,
            track_total_hits=not keys_only,
            allow_partial_search_results=False,
        )
        if page.get("timed_out") or page.get("_shards", {}).get("failed"):
            raise _unavailable()
        hits = page["hits"]["hits"]
        if keys_only:
            yield [{key: h["sort"][0]} for h in hits], None
        else:
            yield [h["_source"] for h in hits], page["hits"]["total"]["value"]
        if len(hits) < size:
            break
        cursor = hits[-1]["sort"]


def excluded_ids(store, job_id):
    """Only the latest overall verdict for this job can remove a person."""
    query = {
        "bool": {
            "filter": [
                {"term": {"job_id": int(job_id)}},
                {"term": {"verdict": 1}},
            ]
        }
    }
    return {
        int(row["talent_id"])
        for rows, _ in _pages(
            store, store.feedback, query, key="talent_id", fields=["talent_id"]
        )
        for row in rows
    }


def _visible_job(doc):
    return doc and not doc.get("is_deleted")


def _latest_key(job):
    return {
        "bool": {
            "filter": [
                {"term": {"job_id": job["job_id"]}},
                {"term": {"facts_token": job["facts_token"]}},
            ]
        }
    }


def _refresh_windows(store):
    # Acknowledged creates are immediately readable by ID (including feedback),
    # but search needs a refresh barrier even when another worker saved the page.
    status = store.client.indices.refresh(index=store.windows)
    if status["_shards"]["failed"]:
        raise _unavailable()


def latest_windows(store, job_ids):
    """One current, unreplaced window per project on the requested page."""
    jobs = _mget(
        store,
        store.jobs,
        job_ids,
        fields=[
            "job_id",
            "ready",
            "facts_token",
            "is_deleted",
        ],
    )
    conditions = [
        _latest_key(job) for job in jobs.values() if _visible_job(job) and job["ready"]
    ]
    if not conditions:
        return {}
    _refresh_windows(store)
    result = store.client.search(
        index=store.windows,
        size=len(conditions),
        query={
            "bool": {
                "must_not": [
                    {"exists": {"field": "replacement_window_id"}},
                    {"terms": {"record_kind": ["read", "progress"]}},
                ],
                "should": conditions,
                "minimum_should_match": 1,
            }
        },
        sort=[{"id": "desc"}],
        collapse={"field": "job_id"},
        source_includes=["id", "job_id"],
        allow_partial_search_results=False,
    )
    if result.get("timed_out") or result.get("_shards", {}).get("failed"):
        raise _unavailable()
    return {
        int(hit["_source"]["job_id"]): int(hit["_source"]["id"])
        for hit in result["hits"]["hits"]
    }


def _history_owners(store, job_id):
    """Walk only distinct owners with receipts. Never scan the job catalog."""
    if job_id:
        yield int(job_id)
        return
    composite = {
        "size": 1000,
        "sources": [{"owner": {"terms": {"field": "job_id"}}}],
    }
    while True:
        page = store.client.search(
            index=store.windows,
            size=0,
            track_total_hits=False,
            query={
                "bool": {"must_not": [{"terms": {"record_kind": ["read", "progress"]}}]}
            },
            aggregations={"jobs": {"composite": composite}},
            allow_partial_search_results=False,
        )
        if page.get("timed_out") or page.get("_shards", {}).get("failed"):
            raise _unavailable()
        owners = page["aggregations"]["jobs"]
        for bucket in owners["buckets"]:
            yield bucket["key"]["owner"]
        if len(owners["buckets"]) < composite["size"] or not owners.get("after_key"):
            break
        composite["after"] = owners["after_key"]


def _history_jobs(store, ids, *, fields):
    # A closed job remains a history owner. Deleted jobs do not.
    docs = _mget(store, store.jobs, ids, fields=["job_id", "is_deleted", *fields])
    return {
        job["job_id"]: job
        for key, job in docs.items()
        if _visible_job(job) and str(job["job_id"]) == key
    }


def _any_job(ids):
    # A terms filter has a maximum number of terms. Never truncate the owner set.
    return [{"terms": {"job_id": list(group)}} for group in batched(ids, 32768)]


def list_history(store, params):
    from app.services.job.search.documents import active_job

    _refresh_windows(store)
    term = params.search.strip().casefold()
    owners, matches = [], []
    for ids in batched(_history_owners(store, params.job_id), 250):
        batch = _history_jobs(store, ids, fields=["title", "company"] if term else [])
        owners.extend(batch)
        if term:
            matches.extend(
                key
                for key, doc in batch.items()
                if any(
                    term in (doc.get(k) or "").casefold() for k in ("title", "company")
                )
            )
    if not owners:
        return [], 0
    filters = [
        {"bool": {"should": _any_job(owners), "minimum_should_match": 1}},
    ]
    if term:
        literal = term.replace("\\", "\\\\").replace("*", "\\*").replace("?", "\\?")
        choices = _any_job(matches) + [
            {"wildcard": {"title": {"value": f"*{literal}*", "case_insensitive": True}}}
        ]
        filters.append({"bool": {"should": choices, "minimum_should_match": 1}})
    # Permit pages beyond ES's max_result_window, without reading any snapshots.
    offset = params.offset
    for docs, total in _pages(
        store,
        store.windows,
        {
            "bool": {
                "filter": filters,
                "must_not": [{"terms": {"record_kind": ["read", "progress"]}}],
            }
        },
        key="id",
        direction="desc",
        size=min(
            1000 // params.page_size * params.page_size, offset + params.page_size
        ),
        fields=["id", "job_id", "title", "created_at", "replacement_window_id"],
    ):
        if params.offset >= total:
            return [], total
        if offset >= len(docs):
            offset -= len(docs)
            continue
        selected = docs[offset : offset + params.page_size]
        jobs = _history_jobs(
            store,
            (doc["job_id"] for doc in selected),
            fields=["title", "status", "valid_until"],
        )
        rows = []
        for doc in selected:
            if not (job := jobs.get(doc["job_id"])):
                raise _conflict()
            replacement = doc.get("replacement_window_id")
            rows.append(
                {
                    "id": str(doc["id"]),
                    "job_id": str(doc["job_id"]),
                    "created_at": doc["created_at"],
                    "recruiting": active_job(job, store.now),
                    "title": doc["title"] or job["title"],
                    "replacement_window_id": str(replacement) if replacement else None,
                }
            )
        return rows, total
    return [], 0


def _pair(job_id, talent_id):
    return f"{job_id}:{talent_id}"


_VISIBILITY_FIELDS = [
    "proof_key",
    "talent_id",
    "profile_version",
    "active",
    "retention_until",
    "next_recheck_on",
]


def _validated_excerpts(candidate, person, evidence_version):
    if person.get("source_key") != evidence_version:
        raise _conflict()
    refs = {p["passage_id"]: p for p in person.get("evidence_passages", ())}
    verdict = candidate.score_breakdown
    for item in (verdict, *verdict.items):
        for ref in item.evidence_refs:
            if ref.passage_id:
                passage = refs.get(ref.passage_id)
                if (
                    not passage
                    or passage["scope_key"] != ref.scope_key
                    or passage["revision"] != ref.revision
                    or passage.get("source_ref") != ref.source_ref
                    or passage.get("section") != ref.section
                ):
                    raise _conflict()
                start, stop = ref.clause_start, ref.clause_end
                if start is None and stop is None:
                    ref.excerpt = passage["text"]
                elif (
                    start is not None
                    and stop is not None
                    and 0 <= start < stop <= len(passage["text"])
                ):
                    ref.excerpt = passage["text"][start:stop]
                else:
                    raise _conflict()


def _validate_page(
    store,
    job,
    window,
    proof_keys=None,
    *,
    cards=None,
    witness=None,
    evidence_versions=None,
):
    """One real-time mget closes the search-snapshot visibility gap before display."""
    job_id = window["job_id"]
    candidates = window["snapshot"]["items"]
    docs = [
        {
            "_index": store.jobs,
            "_id": document_id(job_id),
            "_source": [
                "job_id",
                "is_deleted",
                "status",
                "ready",
                "valid_until",
                "source_key",
                "generation",
                "proof_key",
                "facts_token",
                "portrait_token",
                "lexicon_version",
                "facet_version",
            ],
        }
    ]
    fields = _VISIBILITY_FIELDS + (["card", "basics"] if cards is not None else [])
    if evidence_versions:
        fields += [
            "source_key",
            "evidence_passages",
            "evidence_coverage",
            "resume_sources",
            "profile_id",
            "resume_id",
            "resume_revision",
        ]
    # Only the matching receipt and latest verdict are needed to display
    # a card. Full actor and idempotency data stay in the feedback index.
    feedback_fields = [
        "verdict",
        "receipts.feedback",
        "receipts.match_id" if window.get("live") else "receipts.window_id",
    ]
    marker_index = None
    for candidate in candidates:
        owner = candidate["talent_id"]
        if witness is not None and document_id(owner) == witness[1]:
            marker_index = len(docs)
        docs.extend(
            [
                {"_index": store.talents, "_id": document_id(owner), "_source": fields},
                {
                    "_index": store.feedback,
                    "_id": _pair(job_id, owner),
                    "_source": feedback_fields,
                },
            ]
        )
    # mget preserves request order even when aliases point to physical generations.
    if witness is not None and marker_index is None:
        docs.append({"_index": store.talents, "_id": witness[1], "_source": False})
    if len(docs) == 1:
        # Empty live page without a publication witness. A realtime job GET
        # is sufficient. Never skip the final status/version check or receipt.
        try:
            records = [
                store.client.get(
                    index=store.jobs,
                    id=document_id(job_id),
                    source_includes=docs[0]["_source"],
                )
            ]
        except NotFoundError as exc:
            if isinstance(exc.body, dict) and exc.body.get("found") is False:
                raise _conflict() from exc
            raise
    else:
        with phase("window_mget"):
            # Keep per-item errors, source and publication identity. The default
            # response also sends version metadata for every proof and verdict.
            fields = [
                "docs._source",
                "docs._id",
                "docs.found",
                "docs.error",
                "error",
                "status",
            ]
            if witness is not None:
                fields.extend(["docs._index", "docs._seq_no", "docs._primary_term"])
            records = store.client.mget(docs=docs, filter_path=fields)["docs"]
    if len(records) != len(docs) or any("error" in r for r in records):
        raise _unavailable()
    if witness is not None:
        marker = records[marker_index if marker_index is not None else -1]
        if (
            not marker.get("found")
            or tuple(
                marker.get(k) for k in ("_index", "_id", "_seq_no", "_primary_term")
            )
            != witness
        ):
            raise _conflict()
        if marker_index is None:
            records = records[:-1]
    current = records[0].get("_source")
    if not _visible_job(current) or current["job_id"] != job_id:
        raise _conflict()
    _check_job_version(store, current, window)
    if not _same_rules(store, current, window) or any(
        current.get(k) != job.get(k) for k in ("source_key", "generation", "proof_key")
    ):
        raise _conflict()
    decisions = {}
    for item, talent, feedback in zip(
        candidates, records[1::2], records[2::2], strict=True
    ):
        pair = feedback.get("_source", {})
        if (
            not _is_current(talent.get("_source"), item, store.today)
            or (
                proof_keys is not None
                and talent["_source"].get("proof_key")
                != proof_keys[int(item["talent_id"])]
            )
            or pair.get("verdict") == 1
        ):
            raise _conflict()
        decisions[feedback["_id"]] = pair
    if cards is not None:
        from app.services.talent.search.documents import decode_card

        if evidence_versions:
            from app.services.talent.search.reread import complete

            def missing_reference(card, person):
                ids = {p["passage_id"] for p in person.get("evidence_passages", ())}
                verdict = card.score_breakdown
                return any(
                    ref.passage_id and ref.passage_id not in ids
                    for item in (verdict, *verdict.items)
                    for ref in item.evidence_refs
                )

            recover = [
                hit["_source"]
                for card, hit in zip(cards, records[1::2], strict=True)
                if missing_reference(card, hit["_source"])
            ]
            complete(getattr(store, "fact_engine", None), recover)
            if any(not p["active"] for p in recover):
                raise _conflict()
        # Return the exact edition just revalidated. A separate read could
        # mix editions and would parse the talent source twice on every page.
        for card, talent in zip(cards, records[1::2], strict=True):
            person = talent["_source"]
            card.display_name, card.profile_summary = decode_card(person, store.today)
            if evidence_versions is not None:
                _validated_excerpts(
                    card, person, evidence_versions[int(card.talent_id)]
                )
    return decisions


def validate_review(store, job, candidates, people):
    """Recheck authorization, exclusions and excerpts without issuing a live receipt."""
    window = {
        "job_id": job["job_id"],
        "facts_token": job["facts_token"],
        "model_version": MATCH_MODEL_VERSION,
        "assessed_on": store.today.isoformat(),
        "live": True,
        **{
            key: job.get(key)
            for key in ("portrait_token", "lexicon_version", "facet_version")
        },
        "snapshot": {
            "job_source_key": job.get("source_key"),
            "items": [
                {"talent_id": c.talent_id, "profile_version": c.profile_version}
                for c in candidates
            ],
        },
    }
    _validate_page(
        store,
        job,
        window,
        proof_keys={k: p["proof_key"] for k, p in people.items()},
        cards=candidates,
        evidence_versions={k: p["evidence_version"] for k, p in people.items()},
    )


def _attach(items, decisions, window, *, live):
    """Only live pages share feedback across windows for an identical match."""
    for item in items:
        key = _pair(window["job_id"], item.talent_id)
        entries = decisions.get(key, {}).get("receipts", ())
        item.feedback = [
            RecommendationFeedback.model_validate(row["feedback"])
            for row in entries
            if (
                row["match_id"] == item.match_id
                if live
                else row["window_id"] == window["id"]
            )
        ]


def _match_id(window, candidate):
    # Stable in the same daily edition across live page reloads. The exclusion
    # key never contains these versions, so republishing does not revive a match.
    basis = (
        window["job_id"],
        candidate.talent_id,
        candidate.profile_version,
        window["facts_token"],
        window["portrait_token"],
        window["model_version"],
        window["facet_version"],
        window["lexicon_version"],
        window["assessed_on"],
    )
    digest = sha256(repr(basis).encode()).digest()
    return str((int.from_bytes(digest[:8], "big") >> 1) or 1)


_PRIVATE_CARD_FIELDS = {"display_name", "profile_summary", "feedback"}
_PAGE_ITEMS = TypeAdapter(list[RecommendationCandidate])


def _snapshot_item(candidate, *, compact=False):
    # Historical receipts retain exact match evidence, not identity summaries.
    return candidate.model_dump(
        mode="json",
        exclude=_PRIVATE_CARD_FIELDS,
        exclude_defaults=compact,
    )


class ReceiptWriter(Protocol):
    """Commit before returning. By-ID historical and feedback reads must see it.

    A future journal must provide atomic create, idempotent replay and read
    visibility to all workers, including the first feedback after display.
    """

    def commit(
        self, store, identifier: str, payload: bytes, *, refresh: bool
    ) -> None: ...


class ElasticsearchReceipts:
    def commit(self, store, identifier, payload, *, refresh):
        store.client.create(
            index=store.windows,
            id=identifier,
            document=payload,
            refresh=refresh,
            filter_path=["result", "_shards.failed", "error", "status"],
        )


ES_RECEIPTS = ElasticsearchReceipts()


def save_window(
    store,
    job_doc,
    response,
    *,
    reserve=(),
    proof_keys=None,
    writer: ReceiptWriter = ES_RECEIPTS,
    witness=None,
    evidence_versions=None,
):
    """The visible page and its versioned evidence form one ES document."""
    live = isinstance(response, LiveRecommendationPage)
    window = {
        "job_id": int(response.job_id),
        "title": response.title,
        "record_kind": "window",
        "facts_token": job_doc["facts_token"],
        "portrait_token": job_doc["portrait_token"],
        "model_version": MATCH_MODEL_VERSION,
        "facet_version": job_doc.get("facet_version"),
        "lexicon_version": job_doc["lexicon_version"],
        "assessed_on": store.today.isoformat(),
        "created_at": store.now.isoformat(),
        "created_by": store.settings.resume_actor,
        "live": live,
        "size": response.size,
    }
    with phase("window_prepare"):
        # Keep the same self-contained, typed JSON shape. Only schema defaults
        # are elided; old readers restore them through RecommendationCandidate.
        compact = live and getattr(
            store.settings, "recommendation_compact_receipt", False
        )
        reserve = [] if live else list(reserve)
        for item in (*response.items, *reserve):
            item.match_id = _match_id(window, item)
        window["snapshot"] = {
            # Manual review updates the job projection without rewriting the JD.
            "job_source_key": job_doc.get("source_key"),
            "items": _PAGE_ITEMS.dump_python(
                response.items,
                mode="json",
                exclude={"__all__": _PRIVATE_CARD_FIELDS},
                exclude_defaults=compact,
            )
            if response.items
            else [],
            "reserve": [_snapshot_item(item) for item in reserve],
            "scan_complete": response.scan_complete,
        }
        if live and response.run_id:
            from app.services.recommendation.decision import DECISION_VERSION

            window["snapshot"].update(
                format_version=response.funnel.funnel_version,
                run_id=response.run_id,
                policy_version=response.policy_version,
                generated_at=response.generated_at,
                complete=response.complete,
                policy_digest=job_doc.get("policy_digest"),
                decision_version=DECISION_VERSION,
                plan_digest=job_doc["execution_plan"]["plan_digest"],
                funnel=response.funnel.model_dump(mode="json", exclude_defaults=True)
                if response.funnel
                else None,
            )
    deferred_cards = live and proof_keys is not None
    with phase("window_validate"):
        decisions = _validate_page(
            store,
            job_doc,
            window,
            proof_keys,
            cards=response.items if deferred_cards else None,
            witness=witness,
            evidence_versions=evidence_versions,
        )
    with phase("window_write"):
        for _ in range(_ATTEMPTS):
            window["id"] = time_ns()
            try:
                with phase("receipt_encode"):
                    payload = to_json(window)
                with phase("receipt_commit"):
                    writer.commit(
                        store, str(window["id"]), payload, refresh=not deferred_cards
                    )
                break
            except ConflictError:
                continue
        else:
            raise _conflict()
    with phase("window_attach"):
        _attach(response.items, decisions, window, live=live)
        response.id = str(window["id"])
    return response


def _checked_job(store, window):
    if not window:
        raise BusinessError(ErrorCode.NOT_FOUND, "推荐窗口不存在")
    owner = str(window["job_id"])
    job = _mget(
        store,
        store.jobs,
        [owner],
        fields=[
            "job_id",
            "status",
            "ready",
            "valid_until",
            "facts_token",
            "portrait_token",
            "source_key",
            "proof_key",
            "generation",
            "lexicon_version",
            "facet_version",
            "title",
            "criteria",
        ],
    ).get(owner)
    if not _visible_job(job) or job["job_id"] != window["job_id"]:
        raise BusinessError(ErrorCode.NOT_FOUND, "推荐窗口不存在")
    return job


def _same_rules(store, job, window):
    return (
        not window.get("replacement_window_id")
        and window["model_version"] == MATCH_MODEL_VERSION
        and window.get("snapshot", {}).get("job_source_key") == job.get("source_key")
        and window["assessed_on"] == store.today.isoformat()
        and all(
            window.get(key) == job.get(key)
            for key in ("portrait_token", "lexicon_version", "facet_version")
        )
    )


def _check_job_version(store, job, window):
    from app.services.job.search.documents import active_job

    if not (
        active_job(job, store.now)
        and job["ready"]
        and job["facts_token"] == window["facts_token"]
    ):
        raise _conflict()


def _is_current(doc, item, today):
    day = today.isoformat()
    return bool(
        doc
        and doc.get("active")
        and doc["talent_id"] == int(item["talent_id"])
        and doc["profile_version"] == item["profile_version"]
        and (not doc.get("retention_until") or doc["retention_until"] >= day)
        and (not doc.get("next_recheck_on") or doc["next_recheck_on"] > day)
    )


def _talents(store, items, *, include_cards):
    fields = _VISIBILITY_FIELDS + (["card", "basics"] if include_cards else [])
    return _mget(
        store, store.talents, [item["talent_id"] for item in items], fields=fields
    )


def _visible_items(store, window, job, *, historical, refill):
    from app.services.talent.search.documents import decode_card

    snapshot = window["snapshot"]
    admitted = snapshot["items"]
    reserve = [] if historical else snapshot["reserve"]
    retired = set(snapshot.get("retired", ()))
    candidates = admitted + reserve
    documents = _talents(store, candidates, include_cards=not historical)
    decisions = _mget(
        store,
        store.feedback,
        (_pair(window["job_id"], item["talent_id"]) for item in candidates),
    )
    criteria = job.get("criteria") or {}
    hard_ids = {
        str(rule.get("requirement_id") or rule.get("requirementId"))
        for rule in criteria.get("rules", [])
        if rule["tier"] == "hard"
        and (rule.get("requirement_id") or rule.get("requirementId"))
    }

    allowed_unknown = {
        str(rule.get("requirement_id") or rule.get("requirementId"))
        for rule in criteria.get("rules", [])
        if rule["tier"] == "hard"
        and (policy := rule.get("policy"))
        and policy.get("executable") is True
        and policy.get("unknown_policy", policy.get("unknownPolicy"))
        in {"allow", "verify_ongoing"}
    }

    def valid(item):
        owner = item["talent_id"]
        if not _is_current(documents.get(owner), item, store.today):
            return False
        if historical:
            return True
        decision = decisions.get(_pair(window["job_id"], owner))
        return (
            owner not in retired
            and (not decision or decision.get("verdict") != 1)
            and cached_qualification_is_supported(
                item, hard_ids, allowed_unknown=allowed_unknown
            )
        )

    visible = [item for item in admitted if valid(item)]
    waiting = [item for item in reserve if valid(item)]
    changed = False
    if refill and waiting and len(visible) < window["size"]:
        # The compatibility endpoint preserves admission positions. A live
        # query never uses this queue and always ranks the whole current pool.
        position = max((item["position"] for item in admitted), default=0)
        count = window["size"] - len(visible)
        snapshot["retired"] = sorted(
            {i["talent_id"] for i in admitted} - {i["talent_id"] for i in visible}
        )
        for item in waiting[:count]:
            position += 1
            item["position"] = position
            admitted.append(item)
            visible.append(item)
        waiting = waiting[count:]
        snapshot["reserve"] = waiting
        changed = True
    items = [RecommendationCandidate.model_validate(item) for item in visible]
    if not historical:
        for item in items:
            item.display_name, item.profile_summary = decode_card(
                documents[item.talent_id], store.today
            )
    _attach(items, decisions, window, live=False)
    return items, bool(waiting), changed


def _restore(store, window, job, *, historical, refill):
    items, more, changed = _visible_items(
        store,
        window,
        job,
        historical=historical,
        refill=refill,
    )
    criteria = None if historical else job.get("criteria")
    return RecommendationWindow(
        id=str(window["id"]),
        job_id=str(window["job_id"]),
        title=window["title"] if historical else job["title"],
        size=window["size"],
        items=items,
        has_more=more,
        scan_complete=window["snapshot"]["scan_complete"],
        can_refill=more and len(items) < window["size"],
        has_qualification_rules=bool(criteria.get("hard")) if criteria else None,
        has_effective_criteria=(
            bool(
                criteria.get("rules")
                or any(
                    (
                        criteria.get("occupational_target")
                        or criteria.get("occupationalTarget")
                        or {}
                    ).values()
                )
            )
            if criteria
            else None
        ),
        criteria=criteria,
        facet_version=window.get("facet_version"),
        lexicon_version=window.get("lexicon_version"),
        archived=historical,
    ), changed


def read_window(store, window_id, *, historical=False, refill=False):
    # Valid replacement chains can be longer than the concurrent write retry
    # budget. Follow them without ever crossing a job boundary or a cycle.
    owner_id = None
    visited = set()
    conflicts = 0
    while conflicts < _ATTEMPTS:
        window, version = _versioned(store, store.windows, window_id)
        job = _checked_job(store, window)
        if owner_id is None:
            owner_id = job["job_id"]
        if owner_id != job["job_id"] or window["id"] in visited:
            raise _conflict()
        if not historical and window.get("replacement_window_id"):
            visited.add(window["id"])
            window_id = window["replacement_window_id"]
            continue
        if not historical:
            _check_job_version(store, job, window)
        if not historical and not _same_rules(store, job, window):
            from app.services.recommendation.es_live import open_window

            result = open_window(store, window["job_id"], window["size"])
            window["replacement_window_id"] = int(result.id)
        else:
            result, changed = _restore(
                store,
                window,
                job,
                historical=historical,
                refill=refill and not historical,
            )
            if not changed:
                return result
        try:
            store.client.index(
                index=store.windows,
                id=str(window_id),
                document=window,
                refresh=True,
                **version,
            )
            return result
        except ConflictError:
            conflicts += 1
    raise _conflict()


def record_feedback(store, window_id, talent_id, body, actor):
    """Compare-and-swap one pair, including both the receipt and its current verdict."""
    window_id, talent_id = int(window_id), int(talent_id)
    key = str(body.request_key)
    values = {
        "kind": body.kind,
        "requirement_id": body.requirement_id,
        "verdict": body.verdict,
        "reason": redact_resume_text(body.reason),
    }
    for _ in range(_ATTEMPTS):
        window = store.get(store.windows, str(window_id))
        job = _checked_job(store, window)
        item = next(
            (
                row
                for row in window["snapshot"]["items"]
                if row["talent_id"] == str(talent_id) and row["position"] > 0
            ),
            None,
        )
        if not item:
            raise BusinessError(ErrorCode.NOT_FOUND, "未找到该次推荐记录")
        if not _is_current(
            _talents(store, [item], include_cards=False).get(str(talent_id)),
            item,
            store.today,
        ):
            raise BusinessError(
                ErrorCode.VERSION_CONFLICT, "人才画像或推荐授权已变更，请刷新"
            )
        pair_id = _pair(job["job_id"], talent_id)
        pair, version = _versioned(store, store.feedback, pair_id)
        if pair is None:
            pair = {
                "job_id": job["job_id"],
                "talent_id": talent_id,
                "receipts": [],
            }
        for entry in pair["receipts"]:
            if entry["window_id"] == window_id and entry["request_key"] == key:
                previous = entry["feedback"]
                if entry["actor"] != actor or any(
                    previous[k] != v for k, v in values.items()
                ):
                    raise BusinessError(
                        ErrorCode.VERSION_CONFLICT, "该编号已用于不同的反馈"
                    )
                return RecommendationFeedback.model_validate(previous)

        _check_job_version(store, job, window)
        if not _same_rules(store, job, window):
            raise _conflict()
        if window["snapshot"].get("run_id"):
            from app.services.recommendation.parallel_pages import validate_feedback

            validate_feedback(store, window, actor)
        if body.requirement_id and not any(
            result.get("requirement_id") == body.requirement_id
            for result in item["requirements"]
        ):
            raise BusinessError(ErrorCode.INVALID_REQUEST, "此条件不在该次推荐中")
        receipt = RecommendationFeedback(
            id=str(time_ns()), created_at=store.now, **values
        )
        pair["receipts"].append(
            {
                "window_id": window_id,
                "match_id": item["match_id"],
                "actor": actor,
                "request_key": key,
                "feedback": receipt.model_dump(mode="json"),
            }
        )
        if body.kind == "fit":
            pair["verdict"] = body.verdict
            pair["reviewed_at"] = store.now.isoformat()
        try:
            if version:
                store.client.index(
                    index=store.feedback,
                    id=pair_id,
                    document=pair,
                    refresh=True,
                    **version,
                )
            else:
                store.client.create(
                    index=store.feedback, id=pair_id, document=pair, refresh=True
                )
            return receipt
        except ConflictError:
            continue
    raise _conflict()


def import_history(engine, store):
    """The MySQL migration has no imports on online result / feedback paths."""
    from app.services.recommendation.es_history import migrate_history

    return migrate_history(engine, store)
