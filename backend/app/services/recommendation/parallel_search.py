"""One talent PIT for eight independent, budgeted retrieval lanes and verification."""

from contextlib import contextmanager, suppress
from itertools import batched

from elasticsearch import ApiError, TransportError

from app.core.search.indices import document_id
from app.services.recommendation import es_publication, parallel_vector
from app.services.recommendation.es_gates import GATE_VERSION, city_code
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
        yield token, fence.token if fence else "empty:" + store.talents
    finally:
        with suppress(Exception):
            client.close_point_in_time(id=token["id"])


def filters(doc, today, excluded, gates):
    _, query = _prefilter(doc, today, excluded, gates)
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
        "docvalue_fields": ["talent_id", "proof_key"],
        "size": q.limit,
        "track_total_hits": q.limit + 1,
        "sort": [{"_score": "desc"}, {"talent_id": "asc"}],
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
            "passages": {
                "nested": {"path": "evidence_passages"},
                "aggs": {
                    "sections": {
                        "terms": {
                            "field": "evidence_passages.section",
                            "size": len(SECTIONS),
                        },
                        "aggs": {"persons": {"reverse_nested": {}}},
                    }
                },
            },
            "facts": {
                "nested": {"path": "match_scopes"},
                "aggs": {"persons": {"reverse_nested": {}}},
            },
            "work": {
                "nested": {"path": "experiences"},
                "aggs": {
                    "employers": {
                        "filter": {
                            "bool": {
                                "filter": [
                                    {"term": {"experiences.kind": "work"}},
                                    {
                                        "exists": {
                                            "field": "experiences.employer_industry_codes"
                                        }
                                    },
                                ]
                            }
                        },
                        "aggs": {"persons": {"reverse_nested": {}}},
                    }
                },
            },
            "vectors": {"filter": {"range": {"vector_count": {"gt": 0}}}},
        },
    }


def _read_coverage(page, selected):
    data = checked(page)["aggregations"]
    # Each bucket counts distinct root documents under the same eligibility
    # filter, even when a person has many nested records or two routes use it.
    for q in selected:
        if q.availability:
            key = digest(q.availability)
            q.material_count = data["attributes"]["buckets"][key]["doc_count"]
    counts = dict.fromkeys(SECTIONS, 0)
    counts.update(
        {
            v["key"]: v["persons"]["doc_count"]
            for v in data["passages"]["sections"]["buckets"]
        }
    )
    return {
        "scope": page["hits"]["total"]["value"],
        "sections": counts,
        "confirmed_facts": data["facts"]["persons"]["doc_count"],
        "employer_industry": data["work"]["employers"]["persons"]["doc_count"],
        "vector_inputs": data["vectors"]["doc_count"],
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


def _read_es(q, page):
    result = checked(page)["hits"]
    q.depth = len(result["hits"])
    q.truncated = (
        result["total"]["relation"] != "eq" or result["total"]["value"] > q.limit
    )
    for rank, hit in enumerate(result["hits"], 1):
        owner = hit["fields"]["talent_id"][0]
        if str(owner) != hit["_id"]:
            raise IncompleteSearch("人才与检索记录不一致")
        q.hits.setdefault(
            owner,
            {
                "rank": rank,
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
        ).msearch(searches=items, max_concurrent_searches=8)["responses"]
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


def lookup(store, pit, hard, ids, *, vector=False):
    """Bounded post-recall reads, never a top-level candidate preselection."""
    for chunk in batched(ids, 100):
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


def combine(queries):
    """Interleave independent quotas. A duplicate never uses an additional vote."""
    owners = {}
    for route in ROUTES:
        tasks = [q for q in queries if q.route == route and q.status == "completed"]
        base = {i for q in tasks if not q.requirements for i in q.hits}
        ordered = {}
        extra = set()
        iterators = [(q, iter(q.hits.items())) for q in tasks]
        while iterators:
            active = []
            for q, iterator in iterators:
                for owner, hit in iterator:
                    if owner not in base and owner not in extra:
                        if len(extra) >= BUDGET["extra_per_route"]:
                            q.truncated = True
                            continue
                        extra.add(owner)
                    person = owners.setdefault(
                        owner, {"proof_key": hit["proof_key"], "ranks": {}, "hits": []}
                    )
                    if person["proof_key"] != hit["proof_key"]:
                        raise IncompleteSearch("多路检索引用了不同版本的人才")
                    person["hits"].append(
                        {
                            "route_id": route,
                            "query_id": q.query_id,
                            "requirement_ids": q.requirements,
                            **{k: v for k, v in hit.items() if k != "proof_key"},
                        }
                    )
                    if owner not in ordered:
                        ordered[owner] = len(ordered) + 1
                        person["ranks"][route] = ordered[owner]
                        active.append((q, iterator))
                        break
            iterators = active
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
            if q.route in ("A1", "A2") and not coverage["employer_industry"]:
                q.skip("未覆盖可核对的雇主行业")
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
    for person in lookup(store, pit, hard, sorted(people)):
        entry = people[person["talent_id"]]
        if person["proof_key"] != entry["proof_key"]:
            raise IncompleteSearch("人才版本与检索结果不符")
        entry["document"] = person
    return header, gates, people, queries, coverage
