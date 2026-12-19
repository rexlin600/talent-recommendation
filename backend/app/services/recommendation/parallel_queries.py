"""Server-side ES templates. A lane is a union of independent bounded requests."""

from collections import defaultdict
from dataclasses import dataclass, field

from app.services.job.portrait.duties import prefill
from app.services.recommendation.plan import BUDGET, ROUTES, digest

E = "experiences."
P = "evidence_passages."
V = "match_scopes.values."
_BASE_SKIP = {
    "A1": "缺少有出处的雇主行业或同名岗位",
    "A2": "缺少有出处的雇主行业或已归一的近似岗位",
    "B2": "无职责词或工作内容依据",
    "C2": "无已启用的标准技能",
    "D1": "无授权扩召的独立附加条件或岗位依据",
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
    elapsed_ms: int | None = None
    unbound: int | None = None
    boundary: dict | None = None
    total: int | None = None
    relation: str | None = None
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
            "elapsed_ms": self.elapsed_ms,
            "unbound": self.unbound,
            "distinct_people": len(self.hits) if self.status == "completed" else None,
            "boundary": self.boundary,
            "total": self.total,
            "relation": self.relation,
            "material_count": self.material_count,
            "truncated": self.truncated,
            "reason": self.reason,
            "hit_count": min(len(self.hits), self.limit)
            if self.status == "completed"
            else None,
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


def _best(*items):
    choices = [item for item in items if item]
    if len(choices) < 2:
        return choices[0] if choices else None
    return {"dis_max": {"queries": choices, "tie_breaker": 0}}


def _band(query, points):
    if query:
        return {"constant_score": {"filter": query, "boost": points}}


def _match(field, words, *, phrase=False, boost=1):
    method = "match_phrase" if phrase else "match"
    return _best(
        *[
            {
                method: {
                    field: {
                        "query": word,
                        "boost": boost,
                        **({} if phrase else {"operator": "and"}),
                    }
                }
            }
            for word in dict.fromkeys(words)
            if word and len(word) > 1
        ]
    )


def _text(words, *, phrase=False):
    return _best(
        *[_match(E + f, words, phrase=phrase) for f in ("activities", "outcomes")]
    )


def _verbs(a):
    return [a["action"], *a.get("aliases", ())]


def _pair(action):
    return _all(
        _text(_verbs(action), phrase=True),
        _text(action.get("objects", ()), phrase=True),
    )


def _key(b):
    return _any(*(_pair(a) for a in b.get("key_actions", ())))


def _scene(b):
    return _any(
        _terms(E + "business_codes", b["business_codes"]),
        _match(E + "business", b["business"]),
        _match(E + "context", b["business"]),
    )


def _job(b, near):
    exact = _any(
        _terms(E + "position.keyword", b["titles"]),
        _terms(E + "position_keys", b["titles"]),
    )
    choice = exact
    if near:
        similar = _any(
            _terms(E + "position_code", b["nearby"]),
            _terms(E + "position_hint_code", b["nearby"]),
            _terms(E + "position.keyword", b["aliases"]),
            _terms(
                E + "position_topic_codes", [*b["nearby"], *b.get("role_topics", ())]
            ),
            _terms(E + "position_keywords", b.get("role_keywords", ())),
        )
        choice = (
            {"bool": {"filter": [similar], "must_not": [exact] if exact else []}}
            if similar
            else None
        )
    sectors = [*b["industries"], *b.get("sector_topics", ())]
    clues = _any(
        _terms(E + "employer_industry_hint_code", sectors),
        _terms(E + "industry_topic_codes", sectors),
        _terms(E + "industry_keywords", b.get("sector_keywords", ())),
    )
    declared_name = _terms(
        E + "employer_industries.keyword", b.get("sector_keywords", ())
    )
    # A product or title clue cannot override an explicitly different employer.
    if clues:
        clues = {
            "bool": {
                "filter": [clues],
                "must_not": [
                    {"exists": {"field": E + "employer_industry_codes"}},
                    {"exists": {"field": E + "employer_industries"}},
                ],
            }
        }
    if declared_name:
        declared_name = {
            "bool": {
                "filter": [declared_name],
                "must_not": [{"exists": {"field": E + "employer_industry_codes"}}],
            }
        }
    return _all(
        _terms(E + "kind", ["work"]),
        _any(_terms(E + "employer_industry_codes", sectors), declared_name, clues),
        choice,
    )


def _industry(b, near):
    eligible = _job(b, near)
    if not eligible:
        return None
    key_words = [w for a in b.get("key_actions", ()) for w in _verbs(a)]
    # A sourced employer outranks all weaker bonuses combined.
    sectors = [*b["industries"], *b.get("sector_topics", ())]
    bonuses = [
        _best(
            _band(_terms(E + "employer_industry_codes", sectors), 64),
            _band(_terms(E + "employer_industry_hint_code", sectors), 12),
            _band(_terms(E + "industry_topic_codes", sectors), 6),
            _band(_terms(E + "position_industry_codes", sectors), 1),
        ),
        _best(_band(_key(b), 32), _band(_text(key_words, phrase=True), 16)),
        _band(_terms(E + "position.keyword", b["aliases"]), 8) if near else None,
        *[
            _band(_any(*(_text(_verbs(a), phrase=True) for a in group)), 2)
            for group in b.get("other_duties", ())[:3]
        ],
        _band(_scene(b), 1),
    ]
    return _episode(
        {"bool": {"filter": [eligible], "should": [x for x in bonuses if x]}}
    )


def _activity(b):
    # Keep the phrase budget and the original order of actions. Mandarin
    # duties use both verb–object and object–verb wording.
    phrases = {}
    for group in ("key_actions", "other_actions"):
        pairs = [
            (v, o)
            for a in b.get(group, ())
            for v in _verbs(a)
            for o in a.get("objects", ())
        ][:32]
        phrases.update(dict.fromkeys(v + o for v, o in pairs))
        phrases.update(dict.fromkeys(o + v for v, o in pairs))
    words = b["actions"]
    text = _best(
        _match(E + "activities", list(phrases)[:32] or words, phrase=True, boost=2),
        _match(E + "activities", words),
        _match(E + "outcomes", words, boost=0.7),
        _band(_terms(E + "position_action_keywords", b.get("duty_topics", ())), 2),
    )
    if not text:
        return None
    extras = [
        _band(_key(b), 1.5),
        _band(_scene(b), 0.75),
        _band(
            _terms(E + "position_action_keywords", [*words, *b.get("duty_topics", ())]),
            0.5,
        )
        if "role_topics" in b
        else None,
        _band(_terms(E + "position_topic_codes", b.get("role_topics", ())), 0.4),
        _band(_terms(E + "industry_topic_codes", b.get("sector_topics", ())), 0.25),
    ]
    return _episode({"bool": {"must": [text], "should": [x for x in extras if x]}})


def _practice(codes):
    return _any(
        _terms("practiced_skills", codes),
        _nested(
            "experiences",
            _nested(
                "experiences.practiced_skills",
                _terms("experiences.practiced_skills.concept_code", codes),
            ),
        ),
    )


def _skills(groups, *, include_topics=False):
    groups = list(dict.fromkeys(tuple(sorted(set(g))) for g in groups if g))
    return _any(
        *[
            _best(
                _band(_practice(g), len(groups) + 1),
                _band(
                    _any(
                        _terms("skills", g),
                        _nested(
                            "self_reported_skills",
                            _terms("self_reported_skills.concept_code", g),
                        ),
                    ),
                    1,
                ),
                _band(
                    _nested("experiences", _terms(E + "skill_topic_codes", g)),
                    0.5 / len(groups),
                )
                if include_topics
                else None,
            )
            for g in groups
        ]
    )


def _verbatim(words, sections, phrase):
    raw = _match(P + "text", words, phrase=phrase)
    if not raw or not sections:
        return None
    excerpt = _nested(
        "evidence_passages",
        {"bool": {"filter": [_terms(P + "section", sections)], "must": [raw]}},
        witness=P + "passage_id",
    )
    kinds = sorted(set(sections) & {"work", "project"})
    if not kinds:
        return excerpt
    return _best(
        excerpt,
        _episode(
            {
                "bool": {
                    "filter": [_terms(E + "kind", kinds)],
                    "must": [_text(words, phrase=phrase)],
                }
            }
        ),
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


def _supplement(item, b, day):
    # The optional BM25 fraction is evaluated only for a bounded *predicate*:
    # a job basis AND one of the allowed facts/texts, under the same gates.
    candidate = prefill(item["semantic_query"]) if item.get("semantic_query") else None
    standalone = _any(*(_pair(a) for a in candidate["actions"])) if candidate else None
    job = _best(
        _band(_nested("experiences", _key(b)), 8),
        _band(
            _any(
                _nested(
                    "experiences", _any(_text(b["actions"], phrase=True), standalone)
                ),
                _practice(b["skills"]),
            ),
            4,
        ),
        _band(_nested("experiences", _any(_job(b, False), _job(b, True))), 0),
    )
    raw = _verbatim(item["phrases"], item["sections"], False)
    phrase = _verbatim(item["phrases"], item["sections"], True)
    evidence = _best(
        _band(_facts(item, day), 3),
        _band(_without_proof(phrase), 2),
        _band(_without_proof(raw), 1),
    )
    if not (job and evidence):
        return None
    query = {"must": [job, evidence]}
    if raw:
        query["should"] = [
            {
                "script_score": {
                    "query": raw,
                    "script": {"source": "0.5 * _score / (1.0 + _score)"},
                }
            }
        ]
    return {"bool": query}


def requests(doc, today, *, conditions=True, temporary_vectors=True):
    """Four fixed ES lanes, round-robin D1 lists and at most three D2 queries."""
    plan = doc["execution_plan"]
    b = plan["baseline"]
    bases = {
        "A1": _industry(b, False),
        "A2": _industry(b, True),
        "B2": _activity(b),
        "C2": _skills(
            b.get("skill_groups", [[code] for code in b["skills"]]),
            include_topics="topic_skills" in b,
        ),
    }
    result = []
    for route in ROUTES:
        if route == "D1":
            continue
        req = Query(route, route + "-base", BUDGET["base"], body=bases.get(route))
        if not (
            doc.get("input_state") == "eligible" and doc.get("vector_count") == 1
            if route == "D2"
            else req.body
        ):
            req.skip(_BASE_SKIP[route])
        result.append(req)
    counts = {"D1": 0, "D2": 0}
    limits = {"D1": BUDGET["max_extra_requests"], "D2": BUDGET["max_semantic_queries"]}
    grouped = {}
    for item in plan["condition_routes"]:
        for route in item["routes"]:
            if route not in counts:
                continue
            body = _supplement(item, b, today.isoformat()) if route == "D1" else None
            semantic = item["semantic_query"] if route == "D2" else None
            key = route + "-" + digest([body, semantic])[:18]
            if key not in grouped:
                req = Query(route, key, BUDGET["base"], body=body, semantic=semantic)
                if not conditions:
                    req.skip("补充检索已暂停，仅在候选内核实")
                elif semantic and not temporary_vectors:
                    req.skip("临时向量检索已暂停")
                elif not body and not semantic:
                    req.skip("缺少可用岗位或结构化依据，仅在候选内核实")
                elif counts[route] >= limits[route]:
                    req.skip("超过本岗补充查询预算，仅在候选内核实")
                else:
                    counts[route] += 1
                    if route == "D1" and item["predicates"]:
                        req.availability = _facts(
                            item, today.isoformat(), coverage=True
                        )
                grouped[key] = req
            grouped[key].requirements.append(item["requirement_id"])
    if not any(req.route == "D1" for req in grouped.values()):
        empty = Query("D1", "D1-base", BUDGET["base"])
        empty.skip(_BASE_SKIP["D1"])
        result.append(empty)
    return sorted([*result, *grouped.values()], key=lambda q: ROUTES.index(q.route))
