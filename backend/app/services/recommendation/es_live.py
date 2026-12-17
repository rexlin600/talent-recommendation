"""Live ES funnel. The exact rule engine works only on the retrieved evidence."""

import re
from calendar import monthrange
from concurrent.futures import ThreadPoolExecutor
from contextvars import copy_context
from dataclasses import replace
from datetime import date
from heapq import nsmallest
from itertools import batched
from time import perf_counter

from app.common.enums.recommendation_enums import (
    MATCH_MODEL_VERSION,
    RecommendationDecision,
)
from app.core.search.indices import owner_id
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.schemas.recommendation.workspace import (
    LiveRecommendationPage,
    RecommendationWindow,
    SemanticSegmentHit,
)
from app.services.job.portrait.rules import is_recommendation_condition
from app.services.job.search.documents import decode_job
from app.services.recommendation import milvus_live
from app.services.recommendation.candidates import _candidate_card
from app.services.recommendation.compiled_match import MatchPlan
from app.services.recommendation.demographic_qualification import PublishedDemographics
from app.services.recommendation.es_bitmaps import registry
from app.services.recommendation.es_evidence import (
    consistent,
    decode_rank_input,
    fingerprint,
    read_proofs,
)
from app.services.recommendation.es_gates import (
    basic_bounds,
    demographic_bound,
    months_conflict,
    reject_queries,
    residence_denials,
)
from app.services.recommendation.es_jobs import require_job
from app.services.recommendation.es_narrow import (
    count_early,
    missed_signals,
    narrow,
    no_occupation,
)
from app.services.recommendation.es_projections import TypedPacket, plans, typed_packet
from app.services.recommendation.es_rank import (
    MISS,
    Checked,
    Leaders,
    Prepared,
    QualifiedBound,
    Ranked,
    memo,
)
from app.services.recommendation.es_timing import measure, phase, search_time
from app.services.recommendation.es_windows import _mget, excluded_ids, save_window
from app.services.recommendation.funnel import (
    FunnelCounts,
    HardRejection,
    basic_reason,
    reason_order,
)
from app.services.recommendation.job_fit import (
    compare_criteria,
    published_hard_requirement,
)
from app.services.recommendation.occupational_index import (
    OCCUPATIONAL_INDEX_VERSION,
    PRACTICE_PREFIX,
)
from app.services.recommendation.opportunity import assess_opportunities
from app.services.recommendation.relevance import (
    _projection_by_source,
    occupation_relevance,
)
from app.services.recommendation.rules import (
    best_city_rank,
    city_rank,
    expected_hard_ids,
    match_order,
    qualification_decision,
    rank_prefix,
    ranking_hits,
    recommendation_criteria,
)
from app.services.recommendation.semantic_match import (
    RecallScores,
    TextScope,
    matching_text_scope,
    scope_votes,
    targets,
)
from app.services.recommendation.windows import (
    LIVE_WINDOW_SIZE,
    _assessment,
    _has_match_inputs,
)
from app.services.talent.search.documents import _FACTS, decode_card


def _birthday(today, years):
    year = today.year - years
    return date(
        year, today.month, min(today.day, monthrange(year, today.month)[1])
    ).isoformat()


def _contradictions(rule, today):
    """A range query on a missing field cannot prove a conflict."""
    if not rule.demographic:
        for field, op, value in basic_bounds(rule):
            if field == "work_months":
                yield months_conflict(field, op, value, today)
            else:
                yield {"range": {field: {op: value}}}
        return
    req = demographic_bound(rule)
    if not req:
        return
    if req.gender in ("男", "女"):
        yield {"term": {"gender_code": 2 if req.gender == "男" else 1}}
    if req.min_age is not None:
        yield {"range": {"born_from": {"gt": _birthday(today, req.min_age)}}}
    if req.max_age is not None:
        yield {"range": {"born_to": {"lte": _birthday(today, req.max_age + 1)}}}


def _active(today, excluded=()):
    denies = [
        {"range": {"retention_until": {"lt": today.isoformat()}}},
        {"range": {"next_recheck_on": {"lte": today.isoformat()}}},
    ]
    for ids in batched(excluded, 10000):
        denies.append({"terms": {"talent_id": list(ids)}})
    return {
        "bool": {
            "filter": [{"term": {"active": True}}],
            "must_not": denies,
        }
    }


def _lanes(doc, *, supplemental=False):
    tokens = doc.get("query_tokens")
    if tokens is None or doc.get("index_version") != OCCUPATIONAL_INDEX_VERSION:
        return [{"match_all": {"_name": "fallback"}}]
    # Preserve the unbounded union even when a search term ranks outside BM25's top k.
    if supplemental:
        work = tokens.get("work_content", [])
        tokens = {
            **tokens,
            "work_content": [k for k in work if not k.startswith(PRACTICE_PREFIX)],
        }
    lanes = [
        {"terms": {f"{dim}_tokens": terms, "_name": dim}}
        for dim, terms in tokens.items()
        if terms
    ]
    if supplemental:
        proof = [k for k in work if k.startswith(PRACTICE_PREFIX)]
        if proof:
            lanes.append(
                {"terms": {"work_content_tokens": proof, "_name": "lexical_proof"}}
            )
        if refs := doc.get("practice_refs"):
            lanes.append({"terms": {"practice_refs": refs, "_name": "practice"}})
        if keys := doc.get("business_refs"):
            lanes.append({"terms": {"business_refs": keys, "_name": "business"}})
    lanes.append(
        {
            "bool": {
                "_name": "fallback",
                "must_not": [{"term": {"index_version": OCCUPATIONAL_INDEX_VERSION}}],
            }
        }
    )
    return lanes


def _union(base, lanes):
    return {"bool": {"filter": [base], "should": lanes, "minimum_should_match": 1}}


def _prefilter(doc, today, excluded, criteria, *, reasons=None):
    """03: visibility and certain contradictions only. Unknowns remain undecided."""
    if criteria is None:
        header, rules, expansions = decode_job(doc)
        criteria = recommendation_criteria(rules, expansions=expansions, header=header)
    base = _active(today, excluded)
    denies = []
    for rule in criteria:
        if not rule.required:
            continue
        for query in _contradictions(rule, today):
            denies.append(query)
            if reasons is not None:
                reasons.setdefault(basic_reason(rule), []).append(query)
    denies.extend(residence_denials(criteria, reasons=reasons))
    hard = {"bool": {"filter": [base], "must_not": denies}}
    return base, hard


def _feasible(hard, criteria, today, *, reasons=None):
    # Same versioned negative predicates as 05.1. Never infer a denial from
    # missing fields on an old projection, nor split an OR or same-episode group.
    denies = reject_queries(criteria, today, reasons=reasons)
    return {"bool": {"filter": [hard], "must_not": denies}} if denies else hard


def _prefilter_aggs(reasons):
    """Count the union within a dimension, then exclude earlier dimensions once."""
    hits, first = {}, {}
    for label in sorted(reasons, key=reason_order):
        denied = {"bool": {"should": reasons[label], "minimum_should_match": 1}}
        first[label] = {"bool": {"filter": [denied], "must_not": list(hits.values())}}
        hits[label] = denied
    return {
        "prefilter_hits": {"filters": {"filters": hits}},
        "prefilter_first": {"filters": {"filters": first}},
    }


def _empty(snapshot, doc, criteria, base, feasible):
    if snapshot is None:
        return False
    try:
        possible = snapshot.engine.mask(feasible)
        if not possible:
            return True
        # A semantic episode can establish qualification without any posting.
        if targets(doc.get("title") or (doc.get("header") or {}).get("title")):
            return False
        denied = no_occupation(doc, criteria, _union(base, _lanes(doc)))
        return not (possible & ~snapshot.engine.mask(denied))
    except (KeyError, TypeError, ValueError, AttributeError, IndexError):
        return False


def _confirm_empty(store, doc, criteria, base, feasible, pit, local):
    if not local or not _empty(local[0], doc, criteria, base, feasible):
        return False
    snapshot = local[0]
    with phase("snapshot"):
        response = store.client.msearch(searches=[{}, snapshot.probe(pit)])[
            "responses"
        ][0]
        pit["id"] = response.get("pit_id", pit["id"])
        try:
            if snapshot.matches(response):
                return True
        except (KeyError, TypeError, ValueError, AttributeError, IndexError):
            pass
    local.clear()
    registry.get(store, stale=snapshot)
    return False


def filters(doc, today, excluded, *, criteria=None):
    """Audit the prefilter and occupational postings independently."""
    base, hard = _prefilter(doc, today, excluded, criteria)
    lanes = _lanes(doc)
    return {
        "base": base,
        "hard": hard,
        "feasible": _feasible(hard, criteria, today) if criteria is not None else hard,
        "occupation": _union(base, lanes),
        "combined": _union(hard, lanes),
    }


def _phrases(doc):
    terms = []
    seen = set()
    for term in doc["lexical_terms"]:
        priority = doc["boosts"].get(term, 2)
        # "市场开发与客户拓展" must not match "播音与主持艺术" on 与.
        # Require every analyzed term of a meaningful component, not every
        # component of an entire requirement. Keep the full phrase as well.
        for phrase in (term, *re.split(r"[与及、/]|以及", term)):
            phrase = phrase.strip()
            if (
                len(phrase) < 2
                or phrase
                in {
                    "管理",
                    "专业",
                    "服务",
                    "工作",
                    "经验",
                    "相关",
                    "执行",
                    "活动",
                    "客户",
                    "市场",
                    "开发",
                }
                or phrase in seen
            ):
                continue
            seen.add(phrase)
            terms.append(
                {
                    "match": {
                        "signals.label": {
                            "query": phrase,
                            "operator": "and",
                            "boost": priority / 2,
                        }
                    }
                }
            )
    return terms


def _lexical(doc, active):
    terms = _phrases(doc)
    for faceted, name in ((True, "facet_concept"), (False, "concept")):
        codes = [code for code in doc["concepts"] if ("|" in code) == faceted]
        if codes:
            terms.append({"terms": {"signals." + name: codes}})
    if not terms:
        return None
    lanes = [
        {
            "nested": {
                "path": "signals",
                "query": {"bool": {"should": terms, "minimum_should_match": 1}},
            }
        }
    ]
    if detail := _experience_query(doc):
        lanes.append(detail)
    return {
        "query": {
            "bool": {"filter": [active], "should": lanes, "minimum_should_match": 1}
        },
        "sort": ["_score", {"talent_id": "asc"}],
    }


def _skill(doc, active):
    codes = doc["skill_refs"]
    if not codes:
        return None
    # Each distinct skill outweighs any number of practice ties.
    return {
        "query": {
            "script_score": {
                "query": {"bool": {"filter": [active, {"terms": {"skills": codes}}]}},
                "script": {
                    "source": """
            int count = 0;
            int practiced = 0;
            for (def code : doc['skills']) if (params.refs.contains(code)) count++;
            for (def code : doc['practiced_skills']) if (params.refs.contains(code)) practiced++;
            return count * (params.refs.size()+1) + practiced;
        """,
                    "params": {"refs": codes},
                },
            }
        },
        "sort": ["_score", {"talent_id": "asc"}],
    }


def _checked(response):
    if (
        response.get("error")
        or response.get("timed_out")
        or response.get("_shards", {}).get("failed")
    ):
        raise BusinessError(
            ErrorCode.DEPENDENCY_UNAVAILABLE, "推荐检索未完整返回，请重试"
        )
    return response["hits"]["hits"]


_RECALL_PAGE = 512


def _all_ranked_ids(client, pit, name, body, first):
    """Walk the same PIT, retaining score order and the implicit shard tie breaker."""
    page = first
    owners = []
    while True:
        pit["id"] = page.get("pit_id", pit["id"])
        hits = _checked(page)
        owners.extend(owner_id(h["_id"]) for h in hits)
        if len(hits) < body["size"]:
            return owners
        with phase("recall"):
            page = client.search(
                pit=pit,
                query=body["query"],
                sort=body["sort"],
                size=body["size"],
                source=False,
                search_after=hits[-1]["sort"],
                allow_partial_search_results=False,
            )
        search_time(name, page)


def _owner_lane(name, owners):
    # Keep just one route name across chunks, also in early-exit aggregations.
    if len(owners) <= 10000:
        return {"terms": {"talent_id": owners, "_name": name}}
    return {
        "bool": {
            "_name": name,
            "minimum_should_match": 1,
            "should": [
                {"terms": {"talent_id": list(part)}} for part in batched(owners, 10000)
            ],
        }
    }


def _experience_query(doc):
    """Keep each multi-field phrase within a single work or project object."""
    fields = [
        "experiences." + name
        for name in (
            "position",
            "role",
            "function_name",
            "project_name",
            "employer_industries",
            "customer_industries",
            "business",
            "context",
            "activities",
            "outcomes",
            "environment",
        )
    ]
    phrases = [
        {"multi_match": {**term["match"]["signals.label"], "fields": fields}}
        for term in _phrases(doc)
    ]
    if not phrases:
        return None
    return {
        "nested": {
            "path": "experiences",
            "ignore_unmapped": True,
            "score_mode": "max",
            "query": {"bool": {"should": phrases, "minimum_should_match": 1}},
        }
    }


def _editions(client, pit, active, local, ids):
    """Look up the owners of source resumes under this request's visibility mask."""
    if local:
        try:
            snapshot = local[0]
            owners = {
                snapshot.resume_owners[i] for i in ids if i in snapshot.resume_owners
            }
            people = snapshot.editions(active, owners, provenance=True)
            return {
                i: people[owner]
                for i in ids
                if (owner := snapshot.resume_owners.get(i)) in people
            }
        except (KeyError, TypeError, ValueError, AttributeError, IndexError):
            local.clear()
    current = {}
    for chunk in batched(sorted(ids), 2000):
        page = client.search(
            pit=pit,
            size=len(chunk) + 1,
            source_includes=[
                "active",
                "talent_id",
                "generation",
                "source_resume_ids",
                "gender_code",
                "birth_year",
                "birth_month",
                "born_from",
                "born_to",
                "education_level",
                "work_months",
                "ongoing_confirmed_ym",
                "gate_regions",
                "gate_version",
                "gate_city_complete",
                "gate_intent_regions",
                "experiences.scope_id",
                "experiences.kind",
                "experiences.input_hash",
                "experiences.input_state",
            ],
            query={
                "bool": {
                    "filter": [active, {"terms": {"source_resume_ids": list(chunk)}}]
                }
            },
            allow_partial_search_results=False,
        )
        pit["id"] = page.get("pit_id", pit["id"])
        search_time("vector_verify", page)
        hits = _checked(page)
        if len(hits) > len(chunk):
            # More active owners than source resumes: ambiguous ownership.
            continue
        for hit in hits:
            person = hit["_source"]
            if person["talent_id"] != owner_id(hit["_id"]):
                continue
            for resume in ids.intersection(person.get("source_resume_ids", ())):
                if resume in current and current[resume] != person:
                    current[resume] = None
                else:
                    current[resume] = person
    return current


def _extra(store, doc, pit, hard=None, *, local=None, counts=None, batch=None):
    """Run the semantic lane alongside ES. Local postings are never capped."""
    client = store.client
    active = hard or _active(store.today)
    searches = []
    names = []
    snapshot = local.pop() if local else None
    # Compute membership and ranking votes. The exact checks, including skill level,
    # experience linkage and citations, remain in the match plan.
    skill_votes = None
    if snapshot is not None and (doc.get("skill_refs") or doc.get("skill_hint_refs")):
        try:
            with phase("skill_local"):
                skill_votes = snapshot.skills(
                    active, doc.get("skill_refs"), doc.get("skill_hint_refs")
                )
        except (KeyError, TypeError, ValueError, AttributeError, IndexError):
            pass
    for name, query in (
        ("lexical", _lexical(doc, active)),
        ("skill", _skill(doc, active) if skill_votes is None else None),
    ):
        if query:
            names.append(name)
            searches.extend(
                [{}, query | {"pit": pit, "size": _RECALL_PAGE, "_source": False}]
            )
    if skill_votes is None and (hints := doc.get("skill_hint_refs")):
        names.append("skill_hint")
        searches.extend(
            [
                {},
                {
                    "pit": pit,
                    "size": _RECALL_PAGE,
                    "_source": False,
                    "query": {
                        "bool": {"filter": [active, {"terms": {"skill_hints": hints}}]}
                    },
                    "sort": [{"talent_id": "asc"}],
                },
            ]
        )
    enabled = store.settings.recommendation_vector_enabled
    if counts is not None:
        counts.vector_backend = "milvus" if enabled else "off"
        counts.vector_status = "no_query" if enabled else "disabled"
    if enabled and doc.get("vector_count") and batch is None:
        batch = milvus_live.begin(store.settings, doc, as_of=store.today)
    if snapshot is not None:
        names.append(
            "release" if getattr(snapshot, "publication", None) else "snapshot"
        )
        searches.extend([{}, snapshot.probe(pit)])
    responses = []
    if searches:
        with phase("recall"):
            responses = client.msearch(searches=searches)["responses"]
    results = {}
    neighbors = []
    for name, response, body in zip(names, responses, searches[1::2], strict=True):
        search_time(name, response)
        if name in ("snapshot", "release"):
            with phase("snapshot"):
                try:
                    if snapshot.matches(response):
                        local.append(snapshot)
                    else:
                        registry.get(store, stale=snapshot)
                except (KeyError, TypeError, ValueError, AttributeError, IndexError):
                    registry.get(store, stale=snapshot)
            continue
        results[name] = _all_ranked_ids(client, pit, name, body, response)
    if skill_votes is not None:
        if not local:
            # The publication moved, so discard these tentative votes and
            # rebuild ALL lanes against the original PIT without local inputs.
            return _extra(store, doc, pit, hard, local=None, counts=counts, batch=batch)
        results.update(skill_votes)
    if batch is not None:
        with phase("vector_wait"):
            neighbors = batch.collect(counts, doc)
        search_time(
            "milvus",
            {
                "took": getattr(
                    batch, "elapsed_ms", (perf_counter() - batch.start) * 1000
                )
            },
        )
    scoped, traces = {}, {}
    if any(neighbors):
        ordered = sorted(
            (row for group in neighbors for row in group),
            key=lambda row: (-row["score"], row["rank"]),
        )
        ids = {row["resume_id"] for row in ordered}
        with phase("vector_verify"):
            current = _editions(client, pit, active, local, ids)
            verified = []
            evidence = {}
            seen = set()
            for row in ordered:
                person = current.get(row["resume_id"])
                if not person:
                    continue
                owner = person["talent_id"]
                seen.add(owner)
                hit = milvus_live.current_hit(store.settings, row, person)
                if hit:
                    verified.append(hit | {"talent_id": owner})
                    evidence.setdefault(owner, {}).setdefault(
                        hit["scope_id"], milvus_live.receipt(hit)
                    )
            results["vector"] = list(evidence)
            stale = seen - evidence.keys()
            if counts is not None and stale:
                counts.vector_stale_count = len(stale)
                counts.vector_status = "partial"
                if counts.vector_stop != "deadline":
                    counts.vector_stop = "partial"
            scoped = scope_votes(doc, verified, set(evidence))
            traces = {owner: list(rows.values()) for owner, rows in evidence.items()}
    fusion = {}
    for name, owners in results.items():
        if name == "skill_hint":
            continue
        for rank, owner in enumerate(owners, 1):
            fusion[owner] = fusion.get(owner, 0) + 1 / (20 + rank)
    # This cap is only for the last ranking tie break. No admission reads it.
    top = nsmallest(80, fusion, key=lambda owner: (-fusion[owner], owner))
    return results, RecallScores(
        {owner: fusion[owner] for owner in top}, scoped, traces
    )


# Bound extra CPU on an already slow request. Never truncate the roster:
# above this size leave the regular lanes alone and signal partial recall.
_TEXT_RECOVERY_LIMIT = 128


def _recover_text(store, title, snapshot, hard, scores, extra):
    """Recover only small, PIT-confirmed sets on remote failure.

    This uses original clauses in the same typed packets as the verifier.
    No second search, stored recommendation, or vote is involved. A large
    mask or unidentified edition leaves the existing degraded result intact.
    """
    if not targets(title) or not isinstance(scores, RecallScores):
        return
    try:
        mask = snapshot.engine.mask(hard)
    except (KeyError, TypeError, ValueError, AttributeError, IndexError):
        return
    if not mask or mask.bit_count() > _TEXT_RECOVERY_LIMIT:
        return
    recovered = {}
    scratch = FunnelCounts()
    while mask:
        i = (mask & -mask).bit_length() - 1
        mask &= mask - 1
        person = snapshot.owners[i]
        pointer = {k: v[0] for k, v in snapshot.pointers[i].items() if v}
        packet = typed_packet(store.talents, dict(pointer, talent_id=person), scratch)
        if packet is None:
            continue
        votes = scores.scopes.get(person, ())
        hit = matching_text_scope(title, packet.prepared, {v.scope for v in votes})
        if hit is not None:
            recovered[person] = (*votes, hit)
    if recovered:
        scores.scopes.update(recovered)
        extra["lexical"] = sorted(set(extra.get("lexical", ())).union(recovered))


def _plan(
    store,
    doc,
    criteria,
    counts,
    extra_recall,
    pit,
    *,
    optimize=False,
    local=None,
    batch=None,
):
    with phase("exclusions"):
        excluded = excluded_ids(store, doc["job_id"])
    enabled = store.settings.recommendation_funnel_enabled
    reasons = {} if enabled else None
    base, prefiltered = _prefilter(
        doc, store.today, excluded, criteria, reasons=reasons
    )
    active = prefiltered if enabled else base
    precheck = optimize and enabled
    hard = (
        _feasible(active, criteria, store.today, reasons=reasons)
        if precheck
        else active
    )
    # Absolute route ranks and the fusion cutoff must stay identical. Retain
    # the original voting universe, intersect membership before the union.
    empty = (
        extra_recall
        and precheck
        and batch is None
        and _confirm_empty(store, doc, criteria, base, hard, pit, local)
    )
    extra, scores = {}, {}
    if empty:
        counts.empty_proven = True
        counts.vector_status = "skipped"
        if store.settings.recommendation_vector_enabled:
            counts.vector_backend = store.settings.recommendation_vector_backend
    elif extra_recall:
        extra, scores = _extra(
            store, doc, pit, active, local=local, counts=counts, batch=batch
        )
    counts.semantic_scoped = len(getattr(scores, "scopes", {}))
    # _extra only returns local snapshots that matched this request's PIT.
    if (
        precheck
        and local
        and counts.vector_backend == "milvus"
        and counts.vector_status in {"partial", "unavailable"}
    ):
        with phase("text_recovery"):
            _recover_text(store, doc.get("title") or "", local[0], hard, scores, extra)
    counts.skill_ready = bool(doc.get("skill_refs"))
    counts.skill_ref_count = len(set(doc.get("skill_refs", ())))
    counts.practice_ref_count = len(set(doc.get("practice_refs", ())))
    counts.pending_skills = len(set(doc.get("skill_hint_refs", ())))
    lanes = (
        [{"match_none": {"_name": "fallback"}}]
        if empty
        else _lanes(doc, supplemental=extra_recall)
    )
    lanes.extend(_owner_lane(name, ids) for name, ids in extra.items() if ids)
    if not store.settings.recommendation_funnel_enabled:
        lanes = [{"match_all": {"_name": "fallback"}}]
    aggs = {
        "roster": {
            "global": {},
            "aggs": {"base": {"filter": base}, "hard": {"filter": hard}},
        }
    }
    query = _union(hard, lanes)
    if enabled and not empty:
        aggs["roster"]["aggs"]["missed"] = missed_signals(hard, lanes)
    # 05 still verifies every surviving hard clause and occupation.
    if precheck and not empty:
        query = narrow(
            doc,
            criteria,
            store.today,
            query,
            lanes,
            _union(base, _lanes(doc)),
            aggs["roster"]["aggs"],
            scoped=getattr(scores, "scopes", {}),
            prechecked=True,
        )
    if reasons:
        # Same roster/PIT, including bitmap scans, empty recalls and sliced searches.
        base_aggs = aggs["roster"]["aggs"]["base"].setdefault("aggs", {})
        base_aggs.update(_prefilter_aggs(reasons))
    if empty:
        query = {"bool": {"filter": [query]}}
    return query, scores, aggs


def _count_roster(page, counts):
    stats = page["aggregations"]["roster"]
    counts.base = stats["base"]["doc_count"]
    count_early(stats, counts)
    counts.hard_pass = stats["hard"]["doc_count"]


def _values(hit):
    return {k: v[0] for k, v in hit.get("fields", {}).items()}


def _pointer(hit, counts, scores=None):
    names = set(hit.get("matched_queries", ()))
    counts.candidates += 1
    counts.fallback += int("fallback" in names)
    counts.business += int("business" in names)
    counts.direct_industry += int("industry" in names)
    counts.skill_hint += int("skill_hint" in names)
    if "business" in names:
        names.add("industry")
    counts.practice_count += int("practice" in names)
    if names.intersection({"lexical_proof", "skill_hint", "practice"}):
        names.add("lexical")
    channels = names.intersection(
        {"position", "industry", "work_content", "lexical", "skill", "vector"}
    )
    for name in channels:
        counts.channels[name] = counts.channels.get(name, 0) + 1
    supplemental = (
        bool(channels)
        and not channels.intersection({"position", "industry", "work_content"})
        and "fallback" not in names
    )
    counts.supplemental += int(supplemental)
    # Never forward stored ranking inputs to a card or window.
    return {
        **_values(hit),
        "talent_id": owner_id(hit["_id"]),
        "channels": channels,
        "semantic": getattr(scores, "scopes", {}).get(owner_id(hit["_id"]), ()),
        "semantic_hits": getattr(scores, "traces", {}).get(owner_id(hit["_id"]), []),
        "supplemental": supplemental,
        "recall_channels": sorted(hit.get("matched_queries", ())),
        "fallback": "fallback" in names,
    }


def _scan(store, pit, plan, counts, *, partition=None):
    query, scores, aggs = plan
    if partition:
        aggs = None
    after = None
    while True:
        with phase("scan"):
            page = store.client.search(
                pit=pit,
                query=query,
                aggregations=aggs,
                search_after=after,
                size=512,
                sort=["_shard_doc"],
                track_total_hits=False,
                allow_partial_search_results=False,
                source=False,
                docvalue_fields=["profile_version", "proof_key", "rank_version"],
                stored_fields=["rank_input"]
                if "early_occupation" in plan[2]["roster"]["aggs"]
                else None,
                **({"slice": partition} if partition else {}),
            )
        search_time("scan", page)
        pit["id"] = page.get("pit_id", pit["id"])
        hits = _checked(page)
        if aggs:
            _count_roster(page, counts)
            aggs = None
        for hit in hits:
            p = _pointer(hit, counts, scores)
            yield p, scores.get(p["talent_id"], 0)
        if len(hits) < 512:
            break
        after = hits[-1]["sort"]


def _documents(store, doc, criteria, counts, extra_recall):
    ctx = store.client.open_point_in_time(
        index=store.talents, keep_alive="2m", allow_partial_search_results=False
    )
    pit = {"id": ctx["id"], "keep_alive": "2m"}
    try:
        plan = _plan(store, doc, criteria, counts, extra_recall, pit)
        yield from _scan(store, pit, plan, counts)
    finally:
        store.client.close_point_in_time(id=pit["id"])


def _rejected(counts, p, kind):
    if isinstance(kind, HardRejection):
        counts.reject_hard(kind)
        dest = counts.hard_channels
    else:
        counts.reject_occupation(p["channels"])
        dest = counts.occupation_channels
    for name in p["channels"] | set(p.get("recall_channels", ())).intersection(
        {"practice", "skill_hint"}
    ):
        dest[name] = dest.get(name, 0) + 1


def _accepted(counts, p):
    counts.practice_qualified += int("practice" in p.get("recall_channels", ()))
    counts.skill_hint_qualified += int("skill_hint" in p.get("recall_channels", ()))
    counts.qualified += 1
    counts.supplemental_qualified += int(p["supplemental"])
    for name in p["channels"]:
        counts.eligible_channels[name] = counts.eligible_channels.get(name, 0) + 1
        if len(p["channels"]) == 1 and not p["fallback"]:
            counts.exclusive[name] = counts.exclusive.get(name, 0) + 1


class _Matcher:
    def __init__(self, store, doc):
        self.store = store
        self.local_model = getattr(store, "local_experience_model", None)
        self.compiled = getattr(
            getattr(store, "settings", None), "recommendation_compiled_enabled", True
        )
        digest = fingerprint([doc[k] for k in ("header", "requirements", "expansions")])
        self.edition = (
            MATCH_MODEL_VERSION,
            self.compiled,
            store.talents,
            store.today,
            doc["job_id"],
            digest,
        )
        self.plan_hit = False
        self.warm_after_page = False
        self.witness = None
        if self.compiled and (saved := plans.get(self.edition)):
            (
                self.header,
                self.criteria,
                self.expected,
                self.opportunities,
                self.ready,
                self.plan,
            ) = saved
            self.plan_hit = True
        else:
            self.header, requirements, expansions = decode_job(doc)
            self.criteria = recommendation_criteria(
                requirements, expansions=expansions, header=self.header
            )
            self.ready = _has_match_inputs(self.header, self.criteria)
            self.expected = expected_hard_ids(requirements)
            self.opportunities = [
                r
                for r in requirements
                if is_recommendation_condition(r) and not published_hard_requirement(r)
            ]
            if self.compiled:
                self.plan = MatchPlan(
                    self.header,
                    self.criteria,
                    self.expected,
                    schedule=doc.get("execution_plan"),
                    digest=digest,
                )
                plans.put(
                    self.edition,
                    (
                        self.header,
                        self.criteria,
                        self.expected,
                        self.opportunities,
                        self.ready,
                        self.plan,
                    ),
                    1,
                )
        # Only independent hard clauses can run on their own before the other
        # requirements. Never split a cross-tier same-experience group.
        self.gates = [r for r in self.criteria if r.required and not r.experience_group]
        self.rest = [r for r in self.criteria if not r.required or r.experience_group]
        # Stage predicates (e.g. no internships) use only the person's facts
        # and today's date. Share negative verdicts across jobs with the very
        # same predicate. Never share a positive admission or job evidence.
        self.stage_keys = {
            r.requirement_id: replace(
                r, requirement_id=None, term_id=None, job_evidence=()
            )
            for r in self.gates
            if r.kind == "candidate_stage"
            and r.requirement_id
            and not (
                r.options or r.acceptance_options or r.same_experience or r.demographic
            )
            and sum(other.requirement_id == r.requirement_id for other in self.criteria)
            == 1
        }

    def stage_key(self, person, rule):
        return (
            "stage",
            self.compiled,
            MATCH_MODEL_VERSION,
            self.store.talents,
            self.store.today,
            person["talent_id"],
            person["proof_key"],
            rule,
        )

    def cache_key(self, p):
        if p.get("semantic") and not p.get("ordinary"):
            return None
        return self._ordinary_key(p)

    def _ordinary_key(self, p):
        # Conditional recovery must neither consume nor seed a normal verdict.
        if p.get("semantic") and isinstance(p["semantic"][-1], TextScope):
            return None
        if p.get("proof_key"):
            return (*self.edition, p["talent_id"], p["proof_key"])
        return None

    def _scope_rejection(self, key, votes):
        # This key is for rejections only, after validating the new vector
        # response. Scope, query, type, rank and score are all request inputs.
        if not key or not votes or self.local_model is not None:
            return None
        return (
            *key,
            "scope",
            fingerprint([(v.scope, v.query, v.kind, v.rank, v.score) for v in votes]),
        )

    def _hard_rejection(self, results, source):
        # A shared stage key proves only that particular exclusion, even when
        # the same candidate failed other requirements on the original job.
        if source and source.get("proof_key") and self.stage_keys:
            for result in results:
                rule = self.stage_keys.get(result.requirement_id)
                if (
                    rule
                    and qualification_decision([result])
                    != RecommendationDecision.ELIGIBLE
                ):
                    memo.put(
                        self.stage_key(source, rule), HardRejection.from_result(result)
                    )
        return HardRejection.from_results(results)

    def verify(
        self,
        source,
        leaders,
        *,
        compact=False,
        projected=False,
        semantic=(),
        counts=None,
    ):
        with phase("decode"):
            facts = _FACTS.validate_python(source["facts"])
        basics = (
            PublishedDemographics(**source["basics"]) if source.get("basics") else None
        )

        practices = source.get("practices")
        practice_index = (
            _projection_by_source(practices)
            if practices is not None and (projected or compact or leaders is not None)
            else None
        )

        def compare(rules):
            # Retain all requirements for a displayed card. The compact input
            # only strips historical facets already excluded by compare_criteria.
            with phase("conditions"):
                return compare_criteria(
                    facts,
                    rules,
                    facts.total_work_months,
                    self.store.today,
                    strict=True,
                    work_evidence=facts.work_evidence,
                    job_header=self.header,
                    demographics=basics,
                    practice_index=practice_index,
                )

        if self.gates and not any(r.experience_group and r.required for r in self.rest):
            results = compare(self.gates)
            if (
                qualification_decision(results, self.expected)
                != RecommendationDecision.ELIGIBLE
            ):
                return self._hard_rejection(results, source if leaders else None)
            if self.rest:
                results.extend(compare(self.rest))
        else:
            results = compare(self.criteria)
            if (
                qualification_decision(results, self.expected)
                != RecommendationDecision.ELIGIBLE
            ):
                return HardRejection.from_results(results)
        with phase("occupation"):
            occupational = occupation_relevance(
                self.header,
                facts,
                results,
                practices=source.get("practices"),
                semantic=semantic,
                local_model=self.local_model,
            )
        if (
            counts is not None
            and semantic
            and any(h.semantic_origin for h in occupational.values())
        ):
            counts.semantic_verified += 1
        if not occupational:
            return "occupation"
        if leaders and len(leaders.heap) == leaders.capacity:
            # Include occupational strength before comparing preference totals.
            with phase("ranking"):
                _, preferred, bonus = ranking_hits(results)
                # A compatible intent might still give the best possible
                # city tie-break. Do not prune before assessing that intent.
                prefix = rank_prefix(
                    occupational, preferred, bonus, city=best_city_rank(results)
                )
            if leaders.below(prefix):
                return QualifiedBound(prefix)
        return self._finish(
            source["talent_id"],
            source["profile_version"],
            facts,
            results,
            occupational,
            compact,
        )

    def _compiled_verify(self, packet, leaders, counts, semantic=()):
        status, results, occupational = self.plan.evaluate(
            packet.prepared,
            packet.basics,
            self.store.today,
            leaders,
            semantic=semantic,
            local_model=self.local_model,
        )
        if semantic and any(h.semantic_origin for h in occupational.values()):
            counts.semantic_verified += 1
        if status == "hard":
            return self._hard_rejection(
                results, {"talent_id": packet.talent_id, "proof_key": packet.digest}
            )
        if isinstance(status, QualifiedBound):
            if results is None:
                counts.early_score_count += 1
            else:
                counts.scored_count += 1
        if status is not None:
            return status
        counts.scored_count += 1
        return self._finish(
            packet.talent_id,
            packet.profile_version,
            packet.prepared.facts,
            results,
            occupational,
            True,
        )

    def _finish(self, owner, version, facts, results, occupational, compact):
        with phase("intent"):
            opportunity = assess_opportunities(
                facts, self.header, self.opportunities, self.store.today
            )
            results.extend(opportunity.results)
        if compact:
            with phase("ranking"):
                _, preferred, bonus = ranking_hits(results)
                return Prepared(
                    match_order(
                        {
                            "talent_id": owner,
                            "score_detail": {
                                "preferred_hits": preferred,
                                "tag_hits": bonus,
                                "occupational_hits": occupational,
                                "city_rank": city_rank(results, opportunity),
                                "intent_status": opportunity.status,
                            },
                        }
                    )[:-2],
                    results,
                    occupational,
                    opportunity,
                )
        with phase("detail"):
            return _assessment(
                {
                    "id": owner,
                    "profile_version": version,
                },
                results,
                occupational,
                opportunity,
            )

    def process(self, stream, counts, leaders=None):
        for batch in batched(stream, 120):
            missing = []
            for p, score in batch:
                key = self._ordinary_key(p) if leaders else None
                verdict = memo.get(key)
                if key and p.get("semantic"):
                    # Ordinary failure does not disqualify a newly located
                    # episode. A hard failure or ordinary success is independent.
                    if verdict is MISS or verdict == "occupation":
                        scoped_key = self._scope_rejection(key, p["semantic"])
                        verdict = memo.get(scoped_key)
                    elif not isinstance(verdict, HardRejection):
                        p["ordinary"] = True
                if isinstance(verdict, QualifiedBound):
                    # The cutoff changes across pages, feedback and even PIT
                    # traversal orders. A partial result may now be competitive.
                    if leaders.below(verdict.prefix):
                        counts.reused += 1
                        counts.pruned += 1
                        _accepted(counts, p)
                        continue
                    verdict = MISS
                    p.pop("ordinary", None)
                if verdict is MISS and key:
                    for rule in self.stage_keys.values():
                        cached = memo.get(self.stage_key(p, rule))
                        if isinstance(cached, HardRejection):
                            verdict = cached
                            break
                if verdict is MISS:
                    missing.append((p, score, key))
                    continue
                counts.reused += 1
                p.pop("rank_input", None)
                if isinstance(verdict, HardRejection) or verdict == "occupation":
                    _rejected(counts, p, verdict)
                else:
                    _accepted(counts, p)
                    with phase("ranking"):
                        leaders.offer(p, verdict, score)
            with phase("decode"):
                packets = [
                    (
                        typed_packet(
                            self.store.talents,
                            p,
                            counts,
                            enabled=getattr(
                                getattr(self.store, "settings", None),
                                "recommendation_fact_cache_enabled",
                                True,
                            ),
                        )
                        if self.compiled
                        else decode_rank_input(p)
                    )
                    if leaders
                    else None
                    for p, _, _ in missing
                ]
            need = [
                p
                for (p, _, _), packet in zip(missing, packets, strict=True)
                if packet is None
            ]
            counts.proof_count += len(need)
            counts.rank_input_count += len(missing) - len(need)
            with phase("evidence"):
                proofs = iter(read_proofs(self.store, need) if need else ())
            accepted = []
            for (p, score, key), packet in zip(missing, packets, strict=True):
                counts.checked += 1
                previous = counts.semantic_verified
                if isinstance(packet, TypedPacket):
                    result = self._compiled_verify(
                        packet, leaders, counts, p.get("semantic", ())
                    )
                else:
                    result = self.verify(
                        packet if packet is not None else next(proofs),
                        leaders,
                        compact=packet is not None,
                        semantic=p.get("semantic", ()),
                        counts=counts,
                    )
                    if not isinstance(result, HardRejection) and result != "occupation":
                        counts.scored_count += 1
                if key and p.get("semantic"):
                    if result == "occupation":
                        key = self._scope_rejection(key, p["semantic"])
                    elif counts.semantic_verified != previous:
                        key = None
                    elif not isinstance(result, HardRejection):
                        # occupation_relevance always prefers a direct proof.
                        p["ordinary"] = True
                if isinstance(result, HardRejection) or result == "occupation":
                    _rejected(counts, p, result)
                    memo.put(key, result)
                else:
                    _accepted(counts, p)
                    if isinstance(result, QualifiedBound):
                        counts.pruned += 1
                        memo.put(key, result)
                        continue
                    if leaders:
                        check = (
                            result
                            if isinstance(result, Ranked)
                            else Checked.pack(result)
                        )
                        # Bound the memo independently of the request heap.
                        memo.put(
                            key,
                            Ranked(check.order)
                            if isinstance(check, Prepared)
                            else check,
                        )
                        with phase("ranking"):
                            leaders.offer(p, check, score)
                    else:
                        accepted.append((p, result | {"recall_score": score}))
            if accepted:
                yield from _profiles(self.store, accepted)


def _profiles(store, rows):
    cards = _mget(
        store,
        store.talents,
        (p["talent_id"] for p, _ in rows),
        fields=[
            "talent_id",
            "profile_version",
            "proof_key",
            "card",
            "basics",
        ],
    )
    for p, row in rows:
        doc = consistent(cards.get(str(p["talent_id"])), p)
        yield row | {
            "profile": decode_card(doc, store.today),
            "recall_channels": p["recall_channels"],
            "semantic_hits": p.get("semantic_hits", []),
        }


def evaluate(store, job_doc, counts, *, extra_recall=True):
    matcher = _Matcher(store, job_doc)
    if matcher.ready:
        yield from matcher.process(
            _documents(store, job_doc, matcher.criteria, counts, extra_recall), counts
        )


def _merge_counts(total, part):
    for label, reasons in part.hard_reason_details.items():
        merged = total.hard_reason_details.setdefault(label, {})
        for reason, n in reasons.items():
            merged[reason] = merged.get(reason, 0) + n
    for key in (
        "candidates",
        "semantic_verified",
        "fallback",
        "qualified",
        "business",
        "direct_industry",
        "supplemental",
        "supplemental_qualified",
        "skill_hint",
        "hard_rejected",
        "occupation_rejected",
        "checked",
        "reused",
        "pruned",
        "practice_count",
        "practice_qualified",
        "skill_hint_qualified",
        "rank_input_count",
        "proof_count",
        "fact_hit_count",
        "early_score_count",
        "bitmap_count",
        "plan_hit_count",
        "scored_count",
    ):
        setattr(total, key, getattr(total, key) + getattr(part, key))
    for key in (
        "channels",
        "eligible_channels",
        "exclusive",
        "hard_channels",
        "hard_reasons",
        "occupation_sources",
        "occupation_channels",
    ):
        dst = getattr(total, key)
        for name, n in getattr(part, key).items():
            dst[name] = dst.get(name, 0) + n


def _close_snapshot(client, pit_id):
    with phase("pit_close"):
        client.close_point_in_time(id=pit_id)


def _leaders(store, doc, counts, page, *, matcher=None, defer_load=False):
    matcher = matcher or _Matcher(store, doc)
    leaders = Leaders(page.page_no, page.page_size)
    counts.plan_hit_count = int(matcher.plan_hit)
    if not matcher.ready:
        return leaders
    client = store.client
    # Issue the independent remote read before the PIT and feedback round trips.
    # Every response still passes the same publication, exclusion and scope checks.
    settings = store.settings
    batch = None
    if (
        settings.recommendation_vector_enabled
        and settings.recommendation_vector_backend == "milvus"
        and doc.get("vector_count")
    ):
        # A tentative empty mask may defer the RPC, never authorize a skip.
        # _plan verifies it under this request's PIT, including feedback.
        warm = registry.get(store, start=False) if matcher.compiled else None
        defer = False
        if warm is not None:
            base, active = _prefilter(doc, store.today, (), matcher.criteria)
            defer = _empty(
                warm,
                doc,
                matcher.criteria,
                base,
                _feasible(active, matcher.criteria, store.today),
            )
        if not defer:
            batch = milvus_live.begin(settings, doc, as_of=store.today)
    with phase("pit_open"):
        ctx = client.open_point_in_time(
            index=store.talents, keep_alive="2m", allow_partial_search_results=False
        )
    pit = {"id": ctx["id"], "keep_alive": "2m"}
    closing = None
    try:
        local = None
        if matcher.compiled and ctx.get("_shards", {}).get("successful", 1) == 1:
            local = [registry.get(store, start=not defer_load)]
            matcher.warm_after_page = defer_load and local[0] is None
        plan = _plan(
            store,
            doc,
            matcher.criteria,
            counts,
            True,
            pit,
            optimize=matcher.compiled,
            batch=batch,
            local=local,
        )
        if local:
            with phase("bitmap"):
                try:
                    result = local[0].scan(plan)
                except (KeyError, TypeError, ValueError, AttributeError, IndexError):
                    # A new or unsupported query shape is never permission to
                    # drop a person. Fall back before mutating funnel counts.
                    result = None
            if result is not None:
                matcher.witness = getattr(local[0], "witness", None)
                counts.bitmap_count += 1
                _count_roster(result, counts)
                stream = (
                    (
                        _pointer(hit, counts, plan[1]),
                        plan[1].get(owner_id(hit["_id"]), 0),
                    )
                    for hit in result["hits"]["hits"]
                )
                # The bitmap scan materialized every hit. All remaining evidence
                # reads are by ID. Close the PIT concurrently, and join before
                # the final validation or any durable receipt, even on failure.
                if result["hits"]["hits"]:
                    with ThreadPoolExecutor(
                        max_workers=1, thread_name_prefix="pit-close"
                    ) as pool:
                        closing = pool.submit(
                            copy_context().run, _close_snapshot, client, pit["id"]
                        )
                        list(matcher.process(stream, counts, leaders))
                        closing.result()
                return leaders
        # Slices share one PIT and a global supplemental ranking. Distinct
        # talent IDs have a single document, so no inter-slice dedup is needed.
        parts = min(4, ctx.get("_shards", {}).get("successful", 1))
        if parts <= 1:
            list(matcher.process(_scan(store, pit, plan, counts), counts, leaders))
        else:
            with phase("scan"):
                roster = client.search(
                    pit=pit,
                    size=0,
                    query={"match_none": {}},
                    aggregations=plan[2],
                    allow_partial_search_results=False,
                    track_total_hits=False,
                )
            search_time("scan", roster)
            _checked(roster)
            pit["id"] = roster.get("pit_id", pit["id"])
            _count_roster(roster, counts)

            def shard(index):
                local = Leaders(page.page_no, page.page_size)
                partial = FunnelCounts()
                stream = _scan(
                    store,
                    dict(pit),
                    plan,
                    partial,
                    partition={"id": index, "max": parts},
                )
                list(matcher.process(stream, partial, local))
                return local, partial

            with ThreadPoolExecutor(max_workers=parts) as pool:
                futures = [
                    pool.submit(copy_context().run, shard, i) for i in range(parts)
                ]
                for future in futures:
                    result, partial = future.result()
                    leaders.merge(result)
                    _merge_counts(counts, partial)
        return leaders
    finally:
        if closing is None:
            _close_snapshot(client, pit["id"])


def _card(row):
    item = _candidate_card(row | {"match_id": 1}, row["profile"], [], [])
    item.recall_channels = row.get("recall_channels", [])
    item.semantic_hits = [
        SemanticSegmentHit(**hit) for hit in row.get("semantic_hits", [])
    ]
    return item


def _head(doc, matcher=None):
    if matcher is None:
        header, requirements, expansions = decode_job(doc)
        criteria = recommendation_criteria(
            requirements, expansions=expansions, header=header
        )
    else:
        header, criteria = matcher.header, matcher.criteria
    return {
        "id": "1",
        "job_id": str(doc["job_id"]),
        "title": doc["title"],
        "scan_complete": True,
        "has_effective_criteria": _has_match_inputs(header, criteria),
        "has_qualification_rules": any(rule.required for rule in criteria),
        "criteria": doc["criteria"],
        "facet_version": doc["facet_version"],
        "lexicon_version": doc["lexicon_version"],
    }


def _complete_page(matcher, seats, counts):
    pending = []
    for seat in seats:
        verified = seat.proof
        if isinstance(verified, Prepared):
            # The PIT packet was version-bound. save_window checks the digest
            # again against the current publication before returning the card.
            with phase("detail"):
                result = _assessment(
                    {
                        "id": seat.pointer["talent_id"],
                        "profile_version": seat.pointer["profile_version"],
                    },
                    verified.results,
                    verified.occupational,
                    verified.opportunity,
                )
                seat.current = result
                seat.proof = Checked.pack(result)
                if seat.proof.order != verified.order:
                    raise BusinessError(
                        ErrorCode.VERSION_CONFLICT, "排序依据已变化，请刷新推荐。"
                    )
                memo.put(matcher.cache_key(seat.pointer), seat.proof)
        elif isinstance(verified, Ranked):
            pending.append(seat)
    if not pending:
        return
    counts.proof_count += len(pending)
    with phase("evidence"):
        proofs = read_proofs(matcher.store, [s.pointer for s in pending])
    for seat, proof in zip(pending, proofs, strict=True):
        result = matcher.verify(
            proof, None, projected=True, semantic=seat.pointer.get("semantic", ())
        )
        if not isinstance(result, dict) or match_order(result)[:-2] != seat.proof.order:
            raise BusinessError(
                ErrorCode.VERSION_CONFLICT, "排序证据与当前画像不一致，请刷新推荐。"
            )
        with phase("detail"):
            seat.current = result
            seat.proof = Checked.pack(result)
            memo.put(matcher.cache_key(seat.pointer), seat.proof)


def live_page(store, job_id, page, *, job_doc=None):
    started = perf_counter()
    with measure() as times:
        with phase("job"):
            doc = require_job(store, job_id) if job_doc is None else job_doc
            if doc["job_id"] != int(job_id) or not doc.get("ready"):
                raise BusinessError(
                    ErrorCode.VERSION_CONFLICT, "推荐岗位版本已变更，请重新选择。"
                )
            # Historical API clients cannot bypass a migration or a confirmed
            # V4 strategy simply by omitting mode / runId.
            if (
                doc.get("policy_state") in {"migration", "pending"}
                or doc.get("policy_version")
                or any(c.get("rule_spec") for c in doc.get("requirements") or ())
            ):
                raise BusinessError(
                    ErrorCode.VERSION_CONFLICT,
                    "请使用新版选岗流程，核对条件和评分后重新计算。",
                )
            matcher = _Matcher(store, doc)
        counts = FunnelCounts()
        leaders = _leaders(store, doc, counts, page, matcher=matcher, defer_load=True)
        with phase("ranking"):
            total, page_no, seats = leaders.selected(counts.qualified)
        _complete_page(matcher, seats, counts)
        keys = {
            seat.pointer["talent_id"]: seat.pointer.get("proof_key") for seat in seats
        }
        with phase("cards"):
            rows = [
                seat.display()
                | {
                    "position": i,
                    "profile": (None, None),
                    "recall_channels": seat.pointer["recall_channels"],
                    "semantic_hits": seat.pointer.get("semantic_hits", []),
                }
                for i, seat in enumerate(seats, (page_no - 1) * page.page_size + 1)
            ]
            response = LiveRecommendationPage(
                **_head(doc, matcher),
                size=LIVE_WINDOW_SIZE,
                items=[_card(r) for r in rows],
                total=total,
                has_more=page_no * page.page_size < total,
                page_no=page_no,
                page_size=page.page_size,
            )
        response = save_window(
            store, doc, response, proof_keys=keys, witness=matcher.witness
        )
        # A cold request should finish its receipt before starting the
        # optional background read. New traffic always has the exact ES path.
        if matcher.warm_after_page:
            registry.get(store)
        response.funnel = counts.result(started)
        response.funnel.phase_ms = times.result()
        response.funnel.search_ms = dict(times.search)
        return response


def open_window(store, job_id, size):
    doc = require_job(store, job_id)
    ranked = sorted(evaluate(store, doc, FunnelCounts()), key=match_order)
    cards = [_card(row | {"position": i}) for i, row in enumerate(ranked, 1)]
    response = RecommendationWindow(
        **_head(doc),
        size=size,
        items=cards[:size],
        has_more=len(cards) > size,
        can_refill=len(cards) > size,
    )
    return save_window(store, doc, response, reserve=cards[size:])
