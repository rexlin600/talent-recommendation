"""One talent PIT for six independent, budgeted retrieval lanes and verification."""

from contextlib import contextmanager, suppress
from itertools import batched

from elasticsearch import ApiError, TransportError

from app.common.util.search_document import recall_tie
from app.core.search.indices import document_id
from app.services.recommendation import es_publication, parallel_vector
from app.services.recommendation.es_gates import (
    GATE_VERSION,
    city_code,
    degree_conflicts,
)
from app.services.recommendation.es_live import _prefilter
from app.services.recommendation.parallel_queries import requests
from app.services.recommendation.plan import (
    BUDGET,
    ROUTES,
    criteria,
    digest,
    valid_plan,
)

_D2_FIELDS = [
    "talent_id",
    "recall_tie",
    "verification_bytes",
    "active",
    "source_resume_ids",
    "generation",
    "proof_key",
    "gender_code",
    "birth_year",
    "birth_month",
    "born_from",
    "born_to",
    "education_level",
    "work_months",
    "ongoing_confirmed_ym",
    "gate_version",
    "gate_regions",
    "gate_intent_regions",
    "gate_city_complete",
    "experiences.scope_id",
    "experiences.kind",
    "experiences.input_state",
    "experiences.input_hash",
]
SECTIONS = ("work", "project", "credential", "skill", "intent", "education", "summary")


class IncompleteSearch(RuntimeError):
    """A shared invariant or all executable requests failed. Do not publish."""


def checked(page):
    shards = page.get("_shards") or {}
    if (
        page.get("error")
        or page.get("timed_out")
        or page.get("terminated_early")
        or shards.get("failed")
        or shards.get("successful") != shards.get("total")
        or not shards.get("total")
        or "hits" not in page
    ):
        raise IncompleteSearch("检索超时、分片不完整或结果不可核对")
    return page


@contextmanager
def snapshot(store):
    client = store.client
    pit = client.open_point_in_time(
        index=store.talents, keep_alive="90s", allow_partial_search_results=False
    )
    token = {"id": pit["id"], "keep_alive": "90s"}
    try:
        page = checked(
            client.search(
                body=es_publication.probe(token), allow_partial_search_results=False
            )
        )
        token["id"] = page.get("pit_id", token["id"])
        if page["_shards"]["total"] > 1 and page["hits"]["hits"]:
            page = checked(
                client.search(
                    body=es_publication.probe(token, multi=True),
                    allow_partial_search_results=False,
                )
            )
            token["id"] = page.get("pit_id", token["id"])
        fence = es_publication.read(page, client=client)
        if not fence and page["hits"]["total"]["value"]:
            raise IncompleteSearch("人才快照发布中，请稍后重试")
        store.fence = fence
        yield token, fence.token if fence else "empty:" + store.talents
    finally:
        with suppress(Exception):
            client.close_point_in_time(id=token["id"])


def filters(doc, today, excluded, gates):
    _, query = _prefilter(doc, today, excluded, gates)
    query["bool"]["must_not"].extend(degree_conflicts(gates))
    # The shared legacy prefilter knows symmetric work areas and residences.
    # Also reject a definite mismatch on a single declared expected location.
    for gate in gates:
        options = gate.options or (gate,)
        if not all(
            o.kind == "expected_city" and city_code(o.ref or "") for o in options
        ):
            continue
        groups = [options] if gate.operator == "any" else [[opt] for opt in options]
        for group in groups:
            query["bool"]["must_not"].append(
                {
                    "bool": {
                        "filter": [
                            {"term": {"gate_version": GATE_VERSION}},
                            {"term": {"gate_city_complete": True}},
                        ],
                        "must_not": [
                            {
                                "terms": {
                                    "gate_intent_regions": sorted(
                                        {o.ref for o in group}
                                    )
                                }
                            }
                        ],
                    }
                }
            )
    return query


def _body(pit, hard, q):
    return {
        "pit": pit,
        "timeout": str(BUDGET["timeout_ms"]) + "ms",
        "_source": False,
        "docvalue_fields": [
            "talent_id",
            "proof_key",
            "recall_tie",
            "verification_bytes",
        ],
        "size": q.limit + 1,
        "track_total_hits": q.limit + 1,
        "sort": [{"_score": "desc"}, {"recall_tie": "asc"}, {"talent_id": "asc"}],
        "query": {"bool": {"filter": [hard], "must": [q.body]}},
    }


def _coverage(pit, hard, filters):
    # Background counts only. Never materialise the eligible ID list.
    return {
        "pit": pit,
        "timeout": str(BUDGET["timeout_ms"]) + "ms",
        "size": 0,
        "track_total_hits": True,
        "query": hard,
        "aggs": {
            **({"attributes": {"filters": {"filters": filters}}} if filters else {}),
            "materials": {
                "filters": {
                    "filters": {
                        key: {"term": {"coverage_keys": key}}
                        for key in (
                            "material-1",
                            "industry",
                            "industry_hint",
                            "facts",
                            "vectors",
                            *("section:" + s for s in SECTIONS),
                        )
                    }
                }
            },
        },
    }


def _read_coverage(page, selected):
    data = checked(page)["aggregations"]
    scope = page["hits"]["total"]["value"]
    buckets = data["materials"]["buckets"]
    if buckets["material-1"]["doc_count"] != scope:
        # Never present unrefreshed projections as "0 people have this field".
        return None
    for q in selected:
        if q.availability:
            key = digest(q.availability)
            q.material_count = data["attributes"]["buckets"][key]["doc_count"]
    return {
        "scope": scope,
        "sections": {s: buckets["section:" + s]["doc_count"] for s in SECTIONS},
        "confirmed_facts": buckets["facts"]["doc_count"],
        "employer_industry": buckets["industry"]["doc_count"],
        "employer_industry_hint": buckets["industry_hint"]["doc_count"],
        "vector_inputs": buckets["vectors"]["doc_count"],
    }


def _inner(hit, path, key):
    return [
        val
        for row in hit.get("inner_hits", {})
        .get(path + "_proof", {})
        .get("hits", {})
        .get("hits", ())
        for val in row.get("fields", {}).get(path + "." + key, ())
    ]


def boundary(scores, limit, *, exhausted=False, limited=False):
    last = scores[limit - 1] if len(scores) >= limit else None
    following = scores[limit] if len(scores) > limit else None
    return {
        "last": last,
        "following": following,
        "tied": last == following if following is not None else None,
        "status": "depth_limit"
        if limited
        else "observed"
        if following is not None
        else "exhausted"
        if exhausted
        else "unknown",
    }


def _read_es(q, page):
    result = checked(page)["hits"]
    q.elapsed_ms = page.get("took")
    q.depth = len(result["hits"])
    q.total = result["total"]["value"]
    q.relation = result["total"]["relation"]
    q.boundary = boundary(
        [hit.get("_score") for hit in result["hits"]],
        q.limit,
        exhausted=q.relation == "eq" and q.depth == q.total,
    )

    q.truncated = (
        result["total"]["relation"] != "eq" or result["total"]["value"] > q.limit
    )
    for rank, hit in enumerate(result["hits"], 1):
        owner = hit["fields"]["talent_id"][0]
        if hit["fields"]["recall_tie"][0] != recall_tie(owner):
            raise IncompleteSearch("人才排序键与当前发布版本不符")
        if str(owner) != hit["_id"]:
            raise IncompleteSearch("人才与检索记录不一致")
        q.hits.setdefault(
            owner,
            {
                "rank": rank,
                "verification_bytes": hit["fields"].get("verification_bytes", [None])[
                    0
                ],
                "score": hit.get("_score"),
                "proof_key": hit["fields"]["proof_key"][0],
                "passage_ids": _inner(hit, "evidence_passages", "passage_id"),
                "scope_keys": _inner(hit, "experiences", "scope_id"),
            },
        )
    q.status = "completed"


def _search(store, pit, hard, queries):
    items = []
    selected = [q for q in queries if q.route != "D2" and q.status == "ready"]
    for q in selected:
        items.extend([{}, _body(pit, hard, q)])
    filters = {
        digest(q.availability): q.availability for q in selected if q.availability
    }
    items.extend([{}, _coverage(pit, hard, filters)])
    try:
        pages = store.client.options(
            request_timeout=store.settings.recommendation_query_timeout_ms / 1000
        ).msearch(searches=items, max_concurrent_searches=3)["responses"]
        if len(pages) != len(selected) + 1:
            raise IncompleteSearch("多路返回数量不完整")
    except (ApiError, TransportError, OSError, IncompleteSearch, KeyError, TypeError):
        for q in selected:
            q.fail("ES 未能返回完整的检索响应")
        return None
    for q, page in zip(selected, pages[:-1], strict=True):
        try:
            _read_es(q, page)
            pit["id"] = page.get("pit_id", pit["id"])
        except (IncompleteSearch, KeyError, IndexError, TypeError):
            q.fail("该路 ES 查询超时或分片失败")
    try:
        return _read_coverage(pages[-1], selected)
    except (IncompleteSearch, KeyError, TypeError):
        return None


def _verification_batches(ids, sizes):
    """At most 50 people and an estimated 2 MiB. Isolate oversize/unknown rows."""
    budget = 2 * 1024**2
    batch = []
    total = 0
    for owner in ids:
        n = sizes.get(owner)
        size = n if isinstance(n, int) and n > 0 else budget
        if batch and (len(batch) >= 50 or size + total > budget):
            yield batch
            batch, total = [], 0
        total += size
        batch.append(owner)
    if batch:
        yield batch


def lookup(store, pit, hard, ids, *, vector=False, sizes=None):
    """Bounded post-recall reads, never a top-level candidate preselection."""
    groups = (
        batched(ids, 50)
        if vector or sizes is None
        else _verification_batches(ids, sizes)
    )
    for chunk in groups:
        predicate = (
            {"terms": {"source_resume_ids": list(chunk)}}
            if vector
            else {"ids": {"values": [document_id(i) for i in chunk]}}
        )
        page = checked(
            store.client.search(
                pit=pit,
                query={"bool": {"filter": [hard, predicate]}},
                source_includes=_D2_FIELDS if vector else None,
                source_excludes=None
                if vector
                else [
                    "experiences.source_content",
                    "roster_publication",
                    "sync_meta",
                    "card",
                    "basic.display_name",
                    "portrait.summary_text",
                ],
                size=len(chunk),
                track_total_hits=True,
                allow_partial_search_results=False,
            )
        )
        pit["id"] = page.get("pit_id", pit["id"])
        if page["hits"]["total"]["value"] > len(chunk):
            raise IncompleteSearch("同一资料存在多个有效归属")
        for hit in page["hits"]["hits"]:
            if document_id(hit["_source"]["talent_id"]) != hit["_id"]:
                raise IncompleteSearch("返回的资料归属不符")
            yield hit["_source"]


def _round_robin(tasks, limit):
    streams = [iter(q.hits) for q in tasks]
    ordered = {}
    while streams and len(ordered) <= limit:
        remaining = []
        for stream in streams:
            for owner in stream:
                if owner in ordered:
                    continue
                ordered[owner] = None
                remaining.append(stream)
                break
            if len(ordered) > limit:
                break
        streams = remaining
    return list(ordered)


def _vector_order(tasks):
    best = {}
    for q in tasks:
        for owner, hit in q.hits.items():
            best[owner] = max(best.get(owner, -float("inf")), hit["score"])
    return sorted(best, key=lambda i: (-best[i], recall_tie(i), i))


def combine(queries):
    """Select people, then collect ALL their proofs. The extra probe is never a seat."""
    owners = {}
    for route in ROUTES:
        tasks = [q for q in queries if q.route == route and q.status == "completed"]
        if not tasks:
            continue
        limit = BUDGET["base"]
        ordered = _vector_order(tasks) if route == "D2" else _round_robin(tasks, limit)
        if len(ordered) > limit:
            for q in tasks:
                if any(i not in ordered[:limit] for i in q.hits):
                    q.truncated = True
        for rank, owner in enumerate(ordered[:limit], 1):
            for q in tasks:
                if not (hit := q.hits.get(owner)):
                    continue
                person = owners.setdefault(
                    owner,
                    {
                        "proof_key": hit["proof_key"],
                        "ranks": {},
                        "hits": [],
                        "recall_tie": recall_tie(owner),
                    },
                )
                if person["proof_key"] != hit["proof_key"]:
                    raise IncompleteSearch("多路检索引用了不同版本的人才")
                person["ranks"][route] = rank
                person["hits"].append(
                    {
                        "route_id": route,
                        "query_id": q.query_id,
                        "requirement_ids": q.requirements,
                        **{
                            k: v
                            for k, v in hit.items()
                            if k not in {"proof_key", "verification_bytes"}
                        },
                    }
                )
    return owners


def recall(store, doc, pit, excluded, scope, *, encode=None):
    if not valid_plan(doc):
        raise IncompleteSearch("检索计划或评分配置尚未发布")
    header, gates = criteria(doc)
    hard = filters(doc, store.today, excluded, gates)
    queries = requests(
        doc,
        store.today,
        conditions=store.settings.recommendation_condition_queries_enabled,
        temporary_vectors=store.settings.recommendation_temporary_vectors_enabled,
    )
    batch = parallel_vector.Batch(store, doc, queries, scope, encode=encode)
    coverage = _search(store, pit, hard, queries)
    batch.collect(lambda ids: lookup(store, pit, hard, ids, vector=True))
    if coverage:
        for q in queries:
            if q.status != "completed" or q.hits or not coverage["scope"]:
                continue
            if q.material_count == 0:
                q.skip("当前可见范围缺少该属性的可比资料，待补采或核实")
            if q.route in ("A1", "A2") and not (
                coverage["employer_industry"] or coverage.get("employer_industry_hint")
            ):
                q.skip("未覆盖雇主行业或可检索的行业线索")
            if q.route == "D1":
                sections = q.body and {
                    s
                    for item in doc["execution_plan"]["condition_routes"]
                    if item["requirement_id"] in q.requirements
                    for s in item["sections"]
                }
                if not any(coverage["sections"].get(k) for k in sections or SECTIONS):
                    q.skip("未覆盖对应章节的已采纳正文")
            if q.route == "D2" and not coverage["vector_inputs"]:
                q.skip("暂无可编码的人才经历")
    if not any(q.status == "completed" for q in queries):
        raise IncompleteSearch(
            "全部有效检索请求失败"
            if any(q.status == "failed" for q in queries)
            else "缺少可执行的检索依据，请补充岗位职责或已确认条件"
        )
    people = combine(queries)
    sizes = {
        i: h["verification_bytes"]
        for q in queries
        for i, h in q.hits.items()
        if h.get("verification_bytes")
    }
    for person in lookup(store, pit, hard, sorted(people), sizes=sizes):
        entry = people[person["talent_id"]]
        if person["proof_key"] != entry["proof_key"]:
            raise IncompleteSearch("人才版本与检索结果不符")
        entry["document"] = person
        entry["recall_tie"] = person["recall_tie"]
    return header, gates, people, queries, coverage
