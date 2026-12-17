"""Server-side ES templates. A lane is a union of independent bounded requests."""

from collections import defaultdict
from dataclasses import dataclass, field

from app.services.recommendation.plan import ACTION, BUDGET, ROUTES, digest

E = "experiences."
P = "evidence_passages."
V = "match_scopes.values."
_BASE_SKIP = {
    "A1": "缺少有出处的雇主行业或同名岗位",
    "A2": "缺少有出处的雇主行业或已归一的近似岗位",
    "B1": "无职名或职能依据",
    "B2": "无职责词或工作内容依据",
    "C1": "无已确认的业务场景或本人动作",
    "C2": "无已启用的标准技能",
    "D1": "缺少可检索的岗位原词",
    "D2": "尚无可用的整岗向量",
}


@dataclass
class Query:
    route: str
    query_id: str
    limit: int
    requirements: list[str] = field(default_factory=list)
    body: dict | None = None
    semantic: str | None = None
    reason: str | None = None
    status: str = "ready"
    truncated: bool = False
    depth: int = 0
    availability: dict | None = None
    material_count: int | None = None
    # Ordered by original, unblended request rank. One occurrence per person.
    hits: dict[int, dict] = field(default_factory=dict)

    def skip(self, reason):
        self.reason, self.status = reason, "skipped"

    def fail(self, reason):
        self.reason, self.status = reason, "failed"
        self.hits.clear()

    def report(self):
        return {
            "query_id": self.query_id,
            "route_id": self.route,
            "requirement_ids": self.requirements,
            "kind": "condition" if self.requirements else "base",
            "status": self.status,
            "limit": self.limit,
            "depth": self.depth,
            "material_count": self.material_count,
            "truncated": self.truncated,
            "reason": self.reason,
            "hit_count": len(self.hits) if self.status == "completed" else None,
        }


def _any(*items):
    labels = [item for item in items if item]
    return {"bool": {"should": labels, "minimum_should_match": 1}} if labels else None


def _all(*items):
    return {"bool": {"must": list(items)}} if items and all(items) else None


def _terms(field, values):
    values = sorted({v for v in values if v is not None and v != ""})
    if not values:
        return None
    if len(values) == 1:
        return {"term": {field: values[0]}}
    return {"terms": {field: values}}


def _bm25(field, phrases, *, phrase=False):
    return _any(
        *[
            {"match_phrase": {field: {"query": word, "boost": 2}}}
            if phrase
            else {"match": {field: {"query": word, "operator": "and"}}}
            for word in phrases
            if word and len(word) > 1
        ]
    )


def _nested(path, scope, *, witness=None):
    if not scope:
        return None
    req = {"path": path, "score_mode": "max", "query": scope}
    if witness:
        req["inner_hits"] = {
            "name": path + "_proof",
            "size": 3,
            "_source": False,
            "docvalue_fields": [witness],
        }
    return {"nested": req}


def _episode(scope):
    return _nested("experiences", scope, witness=E + "scope_id")


def _role(b):
    return _any(
        _terms(E + "position.keyword", b["titles"] + b["aliases"]),
        _terms(E + "position_code", b["roles"]),
        _terms(E + "function_code", b["function_codes"]),
        _terms(E + "function_name.keyword", b["functions"]),
    )


def _industry(b, near, *, codes=None):
    industries = b["industries"] if codes is None else codes
    exact = _terms(E + "position.keyword", b["titles"])
    match = exact
    if near:
        similar = _any(
            _terms(E + "position_code", b["nearby"]),
            _terms(E + "position.keyword", b["aliases"]),
        )
        match = (
            {"bool": {"must": [similar], "must_not": [exact] if exact else []}}
            if similar
            else None
        )
    return _episode(
        _all(
            _terms(E + "kind", ["work"]),
            _terms(E + "employer_industry_codes", industries),
            match,
        )
    )


def _activity(b):
    return _any(
        _terms("work_content_tokens", b["work_tokens"]),
        _terms("practice_refs", b["practice_refs"]),
        _episode(_bm25(E + "activities", b["actions"])),
    )


def _scenario(b, words=None, codes=None):
    words = b["business"] if words is None else words
    codes = b["business_codes"] if codes is None else codes
    context = _any(
        _terms(E + "business_codes", codes),
        _bm25(E + "business", words),
        _bm25(E + "context", words),
    )
    participant = _any(_role(b), _bm25(E + "activities", b["actions"]))
    # A root-level business hint is a boost only; it cannot prove participation.
    gate = _episode(_all(context, participant))
    boost = _terms("business_refs", b["business_refs"])
    return {"bool": {"must": [gate], "should": [boost]}} if gate and boost else gate


def _skills(codes):
    if not codes:
        return None
    return _any(
        _terms("skills", codes),
        _terms("practiced_skills", codes),
        _episode(
            _nested(
                "experiences.practiced_skills",
                _terms("experiences.practiced_skills.concept_code", codes),
            )
        ),
    )


def _verbatim(words, sections=None):
    raw = _any(_bm25(P + "text", words), _bm25(P + "text", words, phrase=True))
    if sections:
        raw = _all(_terms(P + "section", sections), raw)
    excerpt = _nested("evidence_passages", raw, witness=P + "passage_id")
    # Keep credential, education, self-report and declared intent source-bound.
    if sections and not set(sections) & {"work", "project"}:
        return excerpt
    activity = _any(_bm25(E + "activities", words), _bm25(E + "outcomes", words))
    if sections:
        activity = _all(
            _terms(E + "kind", sorted(set(sections) & {"work", "project"})), activity
        )
    return _any(
        excerpt,
        _episode(activity),
        None if sections else _nested("signals", _bm25("signals.label", words)),
    )


def _ranges(predicate):
    return {
        name: predicate[k]
        for k, name in (("minimum", "gte"), ("maximum", "lte"))
        if predicate.get(k) is not None
    }


def _generic(predicate, day, coverage=False):
    p = predicate
    attrs = [
        _terms(V + "code", [p["code"]]),
        _terms(V + "part", [p["part"]]),
        _terms(V + "definition_version", [p["version"]]),
    ]
    if coverage:
        field = {
            "range": "value_num",
            "in": "value_code",
            "on_or_after": "value_date",
        }.get(p["operator"], "evidence_ref")
        attrs.append({"exists": {"field": V + field}})
        if p.get("unit"):
            attrs.append(_terms(V + "unit", [p["unit"]]))
    elif p["operator"] == "in":
        attrs.append(_terms(V + "value_code", p["values"]))
    elif p["operator"] == "range":
        attrs.extend(
            [_terms(V + "unit", [p["unit"]]), {"range": {V + "value_num": _ranges(p)}}]
        )
    elif p["operator"] == "on_or_after":
        attrs.append({"range": {V + "value_date": {"gte": p["on_or_after"]}}})
    attrs.append(
        {
            "bool": {
                "must_not": [
                    {"range": {V + "valid_from": {"gt": day}}},
                    {"range": {V + "valid_to": {"lt": day}}},
                ]
            }
        }
    )
    return _nested("match_scopes.values", _all(*attrs))


def _direct(p, coverage=False):
    path = p["path"]
    field = path + "." + p["key"]
    if coverage:
        present = {"exists": {"field": field}}
        if p.get("days") is not None:
            return _all(
                present, {"exists": {"field": path + ".max_travel_days_per_month"}}
            )
        return present
    if p.get("on_or_after"):
        return {"range": {field: {"gte": p["on_or_after"]}}}
    if bounds := _ranges(p):
        return {"range": {field: bounds}}
    query = _terms(field, p["values"])
    if p.get("days") is not None:
        query = _all(
            query, {"range": {path + ".max_travel_days_per_month": {"gte": p["days"]}}}
        )
    return query


def _facts(item, day, *, coverage=False):
    """Measure comparable sources using the same nested scopes but without target values."""
    grouped = defaultdict(list)
    for p in item["predicates"]:
        path = p["path"]
        if direct := p.get("existing"):
            grouped[direct["path"]].append(_direct(direct, coverage))
        grouped[path].append(
            _generic(p, day, coverage)
            if path == "match_scopes"
            else _direct(p, coverage)
        )
    combine = _all if item["operator"] == "all" and item["fully_structured"] else _any
    queries = []
    for path, parts in grouped.items():
        if path == "match_scopes":
            queries.append(
                _nested(
                    path,
                    _all(
                        _terms("match_scopes.scope_type", item["sections"]),
                        combine(*parts),
                    ),
                )
            )
        elif item["same_record"]:
            queries.append(_nested(path, combine(*parts)))
        else:
            queries.extend(_nested(path, part) for part in parts)
    return (
        _any(*queries)
        if any(p.get("existing") for p in item["predicates"])
        else combine(*queries)
    )


def _without_proof(value):
    # Repeated nested paths in one request must not reuse an inner_hits name.
    if isinstance(value, dict):
        return {k: _without_proof(v) for k, v in value.items() if k != "inner_hits"}
    if isinstance(value, list):
        return [_without_proof(v) for v in value]
    return value


def _supplement(route, item, b, bases, day):
    words = item["phrases"]
    codes = [item["concept_code"]] if item["concept_code"] else []
    if route in ("A1", "A2"):
        return (
            _industry(b, route == "A2", codes=codes)
            if item["basis"] == "explicit"
            else None
        )
    if route == "B1" and not item["predicates"]:
        if item["kind"] == "role":
            return _episode(
                _any(
                    _terms(E + "position.keyword", words),
                    _terms(E + "position_code", codes),
                )
            )
        return _episode(
            _any(
                _terms(E + "function_name.keyword", words),
                _terms(E + "function_code", codes),
            )
        )
    if route in ("B1", "B2"):
        return _all(bases[route], _facts(item, day))
    if route == "C1":
        return _scenario(b, words, codes)
    if route == "C2":
        return _skills(item["skills"])
    if route == "D1":
        match = _verbatim(words, item["sections"])
        can_stand = bool(item["semantic_query"]) or (
            bool(set(item["sections"]) & {"work", "project"})
            and any(ACTION.search(w) and len(w) >= 4 for w in words)
            and item["kind"]
            not in {"certificate", "work_schedule", "school_tier", "major"}
        )
        if can_stand or item["kind"] in {"role", "function"}:
            return match
        return _all(_without_proof(_any(bases["B1"], bases["B2"])), match)
    return None


def requests(doc, today, *, conditions=True, temporary_vectors=True):
    """Never schedule a match-all fallback, even when all five gates are open."""
    plan = doc["execution_plan"]
    b = plan["baseline"]
    bases = {
        "A1": _industry(b, False),
        "A2": _industry(b, True),
        "B1": _episode(_role(b)),
        "B2": _activity(b),
        "C1": _scenario(b),
        "C2": _skills(b["skills"]),
        "D1": _verbatim(b["terms"]),
    }
    queries = {}
    for route in ROUTES:
        req = Query(route, route + "-base", BUDGET["base"], body=bases.get(route))
        if not (
            doc.get("input_state") == "eligible" and doc.get("vector_count") == 1
            if route == "D2"
            else req.body
        ):
            req.skip(_BASE_SKIP[route])
        queries[req.query_id] = req
    # Group by executable request rather than display names. A single request
    # can contribute evidence to several parent conditions, independently.
    for item in plan["condition_routes"]:
        for route in item["routes"]:
            body = _supplement(route, item, b, bases, today.isoformat())
            semantic = item["semantic_query"] if route == "D2" else None
            key = route + "-" + digest([body, semantic])[:18]
            if key not in queries:
                req = Query(route, key, BUDGET["extra"], body=body, semantic=semantic)
                if not body and not semantic:
                    req.skip("缺少可用岗位或结构化依据，仅在候选内核实")
                if body and route in {"B1", "B2"} and item["predicates"]:
                    req.availability = _facts(item, today.isoformat(), coverage=True)
                queries[key] = req
            queries[key].requirements.append(item["requirement_id"])
    scheduled, semantic_count = 0, 0
    for req in queries.values():
        if not req.requirements or req.status != "ready":
            continue
        if not conditions:
            req.skip("补充检索已暂停，仅在候选内核实")
            continue
        if req.semantic and not temporary_vectors:
            req.skip("临时向量检索已暂停")
            continue
        if (
            scheduled >= BUDGET["max_extra_requests"]
            or req.semantic
            and semantic_count >= BUDGET["max_semantic_queries"]
        ):
            req.skip("超过本岗补充查询预算，仅在候选内核实")
            continue
        scheduled += 1
        semantic_count += int(bool(req.semantic))
    return list(queries.values())
