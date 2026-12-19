"""Compare live ES gates and final recommendations with the complete MySQL evidence.

Run locally from backend/ with python -m tools.audit_recommendation_es --workers 3
or --job-id 245. This tool never opens a window or writes an index. It turns off
bounded supplementation to expose unsafe early exclusions. With --routes it
additionally verifies the complete online union and counts independent matches.
Use --windows to compare current rule windows with every active, non-excluded
profile in a bounded local ES snapshot. This mode also requires local Redis.
"""

import argparse
import json
import multiprocessing
import sys
from collections import Counter
from concurrent.futures import ProcessPoolExecutor
from contextlib import contextmanager
from hashlib import sha256
from types import SimpleNamespace
from unittest.mock import patch
from urllib.parse import urlsplit

from app.common.util.region_util import regions_agree
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.core.search.connection import create_elasticsearch
from app.dao.job.published import read_job_requirements
from app.dao.knowledge.catalog import current_lexicon_version
from app.services.job.portrait.rules import (
    is_recommendation_condition,
    published_hard_requirement,
)
from app.services.job.search.documents import decode_job
from app.services.knowledge.concepts import requirement_expansions
from app.services.recommendation.es_jobs import require_job
from app.services.recommendation.es_store import RecommendationStore
from app.services.recommendation.es_windows import excluded_ids
from app.services.recommendation.funnel import FunnelCounts, _conflict
from app.services.recommendation.kb_projection import normalize_job, normalize_people
from app.services.recommendation.occupational_index import posting_tokens, query_tokens
from app.services.recommendation.opportunity import assess_opportunities
from app.services.recommendation.portrait_recall import _education_level
from app.services.recommendation.rule_policy import city_choice
from app.services.recommendation.rules import (
    expected_hard_ids,
    match_order,
    recommendation_criteria,
)
from app.services.recommendation.windows import (
    LIVE_WINDOW_SIZE,
    _assessment,
    _has_match_inputs,
)
from tools.audit_recommendation_coverage import _exact, _jobs, _Plan, _source_snapshot

_CHANNELS = ("position", "industry", "work_content", "fallback")
_STAGES = ("base", "hard", "occupation", *_CHANNELS, "combined", "qualified")


def _snapshot(engine, job_id):
    """Freeze inputs without using recommendation caches or the former SQL postings."""
    with engine.connect().execution_options(
        isolation_level="REPEATABLE READ"
    ) as connection:
        connection.exec_driver_sql(
            "START TRANSACTION WITH CONSISTENT SNAPSHOT, READ ONLY"
        )
        today, active, people = _source_snapshot(connection)
        people = normalize_people(connection, people)
        versions = {row["id"]: row["profile_version"] for row in active}
        version = current_lexicon_version(connection)
        jobs = {}
        for job in _jobs(connection, job_id):
            header, requirements = read_job_requirements(connection, job)
            header = normalize_job(connection, header)
            header["comparison_lexicon_version"] = version
            expansions = requirement_expansions(connection, version, requirements)
            jobs[job] = (header, requirements, dict(expansions))
    return today, people, versions, jobs


def _signature(row):
    # Compare even the evidence used in sorting. Keep raw profile data out of logs.
    return row["profile_version"], sha256(
        json.dumps(row["score_detail"], sort_keys=True, ensure_ascii=False).encode()
    ).digest()


def _city_conflict(rule, residence, intents, today):
    """Independently reproduce the early veto only for fully comparable cities."""
    from app.services.recommendation.es_gates import _city_precision

    targets = {term.ref for term in rule.options}
    if not all(_city_precision(code) and code.endswith("00") for code in targets):
        return False
    if (
        not residence
        or not any(map(_city_precision, residence))
        or targets.intersection(residence)
    ):
        return False
    options = [i for i in intents if i.location and i.preference != "excluded"]
    return bool(options) and all(
        (not i.reported_on or i.reported_on <= today)
        and _city_precision(i.location.code)
        and not any(regions_agree(target, i.location.code) for target in targets)
        for i in options
    )


def _reference(today, people, versions, projects):
    from app.services.recommendation.es_gates import _location, residence_groups

    # Read only the primary's actual residence. None denotes a literal location
    # requiring full comparison, [] denotes an explicitly missing residence.
    residences = {
        owner: _location(facts, basics) for owner, (facts, basics) in people.items()
    }
    fields = {
        owner: {
            "education_level": _education_level(facts),
            "work_months": facts.total_work_months,
        }
        for owner, (facts, _) in people.items()
    }
    postings = {owner: posting_tokens(facts) for owner, (facts, _) in people.items()}
    results = {}
    for job, (header, requirements, expansions) in projects.items():
        criteria = recommendation_criteria(
            requirements, expansions=expansions, header=header
        )
        if not _has_match_inputs(header, criteria):
            continue
        plan = _Plan(
            header, criteria, expected_hard_ids(requirements), set(people), set(), set()
        )
        duration = any(rule.needs_duration for rule in criteria)
        basic = any(rule.needs_basic_facts for rule in criteria)
        gates = [rule for rule in criteria if rule.required]
        areas = tuple(residence_groups(gates))
        cities = [rule for rule in gates if city_choice(rule)]
        opportunities = [
            row
            for row in requirements
            if is_recommendation_condition(row) and not published_hard_requirement(row)
        ]
        tokens = query_tokens(header, criteria)
        channels = {key: set() for key in _CHANNELS}
        hard_exact, occupational_exact, qualified = set(), set(), {}
        for owner, (facts, basics) in people.items():
            residence = residences[owner]
            denied = bool(residence) and any(
                area.isdisjoint(residence) for area in areas
            )
            denied = denied or any(
                _city_conflict(
                    rule, residence, facts.occupational_facts.job_intent_options, today
                )
                for rule in cities
            )
            if not denied and not any(
                _conflict(rule, fields[owner], basics, today) for rule in gates
            ):
                plan.hard_pass.add(owner)
            if tokens is None:
                channels["fallback"].add(owner)
            else:
                for key, words in tokens.items():
                    if words & postings[owner][key]:
                        channels[key].add(owner)
            # Do not continue on a coarse rejection. Deliberately run every exact pair.
            passed, hits, evidence = _exact(
                today, facts, basics, plan, duration=duration, basic=basic
            )
            if passed:
                hard_exact.add(owner)
            if hits:
                occupational_exact.add(owner)
            if passed and hits:
                intent = assess_opportunities(facts, header, opportunities, today)
                evidence.extend(intent.results)
                qualified[owner] = _signature(
                    _assessment(
                        {"id": owner, "profile_version": versions[owner]},
                        evidence,
                        hits,
                        intent,
                    )
                )
        plan.occupational = set().union(*channels.values())
        results[job] = {
            **channels,
            "base": plan.active,
            "hard": plan.hard_pass,
            "occupation": plan.occupational,
            "combined": plan.hard_pass & plan.occupational,
            "qualified": qualified,
            "hard_exact": hard_exact,
            "occupation_exact": occupational_exact,
        }
    return results


def _ids(store, query, channels=None):
    """Read only the unique sort key and, for occupation, ES's actual named matches."""
    ids = set()
    cursor = None
    while True:
        page = store.client.search(
            index=store.talents,
            query=query,
            size=1000,
            source=False,
            search_after=cursor,
            sort=[{"talent_id": "asc"}],
            track_total_hits=True,
            allow_partial_search_results=False,
        )
        if page.get("timed_out"):
            raise TimeoutError("Incomplete ES result")
        hits = page["hits"]["hits"]
        for hit in hits:
            owner = hit["sort"][0]
            ids.add(owner)
            if channels is not None:
                for name in hit.get("matched_queries", ()):
                    channels[name].add(owner)
        if len(hits) < 1000:
            break
        cursor = hits[-1]["sort"]
    if len(ids) != page["hits"]["total"]["value"]:
        raise ValueError("Input changed or duplicate talent editions during audit")
    return ids


@contextmanager
def _same_neighbors(store, doc, counts):
    """Replay one real read for unpruned, first-page and full-window comparisons.

    This is an offline oracle, never used to serve requests or measure latency.
    Different network timeouts must not masquerade as ranking disagreements.
    """
    from app.services.recommendation import milvus_live

    config = store.settings
    if not (
        config.recommendation_vector_enabled
        and doc.get("vector_count")
        and config.recommendation_vector_backend == "milvus"
    ):
        yield
        return
    batch = milvus_live.begin(config, doc)
    observed = FunnelCounts()
    retrieved = batch.collect(observed, doc)
    counts["routes_vector_expansions"] += observed.vector_expansions
    counts["routes_vector_queries"] += observed.vector_queries
    counts["routes_vector_succeeded"] += observed.vector_succeeded
    counts["routes_vector_degraded"] += int(
        observed.vector_status in ("partial", "unavailable")
    )

    def collect(stats, _doc):
        if stats is not None:
            stats.vector_queries = observed.vector_queries
            stats.vector_succeeded = observed.vector_succeeded
            stats.vector_status = observed.vector_status
            stats.vector_expansions = observed.vector_expansions
            stats.vector_stop = observed.vector_stop
        return retrieved

    with patch.object(
        milvus_live,
        "begin",
        return_value=SimpleNamespace(start=batch.start, collect=collect),
    ):
        yield


def _es(store, job, inputs, counts, routes=False):
    from app.services.recommendation.es_live import evaluate, filters

    doc = require_job(store, job)
    if decode_job(doc) != inputs:
        counts["job_input_mismatches"] += 1
    excluded = excluded_ids(store, job)
    queries = filters(doc, store.today, excluded)
    actual = {k: _ids(store, queries[k]) for k in ("base", "hard", "combined")}
    channels = {key: set() for key in _CHANNELS}
    actual["occupation"] = _ids(store, queries["occupation"], channels)
    actual.update(channels)
    stats = FunnelCounts()
    qualified = {}
    for match in evaluate(store, doc, stats, extra_recall=False):
        owner = match["talent_id"]
        if owner in qualified:
            counts["duplicate_results"] += 1
        qualified[owner] = _signature(match)
    actual["qualified"] = qualified
    counts["fallback_pairs"] += stats.fallback
    if (
        stats.base != len(actual["base"])
        or stats.hard_pass != len(actual["hard"])
        or stats.candidates != len(actual["combined"])
        or stats.qualified != len(qualified)
        or stats.fallback != len(channels["fallback"] & actual["hard"])
        or any(
            stats.channels.get(name, 0) != len(channels[name] & actual["hard"])
            for name in _CHANNELS
            if name != "fallback"
        )
    ):
        counts["funnel_mismatches"] += 1
    if routes:
        with _same_neighbors(store, doc, counts):
            _compare_routes(store, doc, qualified, counts)
    return actual, excluded


def _compare_routes(store, doc, qualified, counts):
    from app.services.recommendation.es_live import (
        _complete_page,
        _leaders,
        _Matcher,
        evaluate,
    )

    full = FunnelCounts()
    accepted = {}
    ranking = []
    for row in evaluate(store, doc, full):
        ranking.append(match_order(row))
        if row["talent_id"] in accepted:
            counts["duplicate_results"] += 1
        accepted[row["talent_id"]] = _signature(row)
        if row["talent_id"] not in qualified:
            evidence = row["score_detail"]["occupational_hits"].values()
            if "vector" not in row["recall_channels"] or not any(
                m.get("semanticOrigin") and m.get("evidence", {}).get("snippet")
                for m in evidence
            ):
                counts["routes_scope_mismatches"] += 1
    added = len(accepted.keys() - qualified.keys())
    counts["routes_semantic_added"] += added
    if added != full.semantic_verified or any(
        accepted.get(owner) != sig for owner, sig in qualified.items()
    ):
        counts["routes_qualified_mismatches"] += 1
    # Compare actual cold/hot cutoffs and exact tie-breaks to a full sort.
    # Never persist receipts or include any owner identifiers in the report.
    ranking.sort()
    for size in (20, LIVE_WINDOW_SIZE):
        page = SimpleNamespace(page_no=1, page_size=size)
        measured = FunnelCounts()
        matcher = _Matcher(store, doc)
        selected = _leaders(store, doc, measured, page, matcher=matcher)
        _, _, seats = selected.selected(measured.qualified)
        _complete_page(matcher, seats, measured)
        counts[f"routes_top{size}_proof_mismatches"] += sum(
            _signature(seat.proof.unpack(-seat.order[-2]))
            != accepted.get(seat.pointer["talent_id"])
            for seat in seats
        )
        for key in (
            "rank_input_count",
            "fact_hit_count",
            "early_score_count",
            "bitmap_count",
            "plan_hit_count",
            "scored_count",
            "proof_count",
            "early_hard_count",
            "early_occupation_count",
        ):
            counts[f"routes_top{size}_{key}"] += getattr(measured, key)
        # Versioned negative predicates and a proven empty pool can reduce
        # the union. Every qualified route and its evidence must still agree.
        if (
            any(
                getattr(full, k) != getattr(measured, k)
                for k in (
                    "eligible_channels",
                    "exclusive",
                    "supplemental_qualified",
                    "practice_qualified",
                    "skill_hint_qualified",
                )
            )
            or any(n > full.channels.get(k, 0) for k, n in measured.channels.items())
            or measured.candidates > full.candidates
            or measured.checked
            + measured.reused
            + measured.early_hard_count
            + measured.early_occupation_count
            != measured.candidates
            or measured.hard_rejected
            + measured.occupation_rejected
            + measured.qualified
            != measured.candidates
        ):
            counts[f"routes_top{size}_accounting_mismatches"] += 1
        for name, n in measured.channels.items():
            if n != sum(
                by.get(name, 0)
                for by in (
                    measured.hard_channels,
                    measured.occupation_channels,
                    measured.eligible_channels,
                )
            ):
                counts[f"routes_top{size}_channel_mismatches"] += 1
        if (
            measured.qualified != full.qualified
            or sorted(seat.order for seat in selected.heap) != ranking[:size]
        ):
            counts[f"routes_top{size}_mismatches"] += 1
        counts[f"routes_top{size}_checked"] += measured.checked
        counts[f"routes_top{size}_reused"] += measured.reused
    if (
        full.qualified + full.hard_rejected + full.occupation_rejected
        != full.candidates
    ):
        counts["routes_funnel_mismatches"] += 1
    for field in (
        "candidates",
        "qualified",
        "supplemental",
        "supplemental_qualified",
        "hard_rejected",
        "occupation_rejected",
        "skill_hint",
        "business",
        "direct_industry",
        "skill_ready",
        "practice_count",
        "practice_qualified",
        "skill_hint_qualified",
        "skill_ref_count",
        "practice_ref_count",
    ):
        counts[f"routes_{field}"] += getattr(full, field)
    for route in (
        "position",
        "industry",
        "work_content",
        "lexical",
        "skill",
        "vector",
    ):
        for field in (
            "channels",
            "hard_channels",
            "occupation_channels",
            "eligible_channels",
            "exclusive",
        ):
            counts[f"routes_{route}_{field}"] += getattr(full, field).get(route, 0)


def _compare(expected, actual, excluded, counts, covered=None):
    counts["jobs_with_results"] += int(bool(actual["qualified"]))
    if covered is not None:
        covered.update(actual["qualified"])
    counts["audited_jobs"] += 1
    counts["matched_exclusions"] += len(expected["base"] & excluded)
    for stage in _STAGES:
        reference = set(expected[stage]) - excluded
        observed = set(actual[stage])
        counts[f"reference_{stage}"] += len(reference)
        counts[f"es_{stage}"] += len(observed)
        counts[f"{stage}_missing"] += len(reference - observed)
        counts[f"{stage}_extra"] += len(observed - reference)
    for gate in ("hard", "occupation"):
        exact = expected[f"{gate}_exact"] - excluded
        counts[f"{gate}_exact"] += len(exact)
        counts[f"{gate}_misses"] += len(exact - actual[gate])
    counts["combined_misses"] += len(
        set(expected["qualified"]) - excluded - actual["combined"]
    )
    counts["evidence_mismatches"] += sum(
        expected["qualified"][owner] != signature
        for owner, signature in actual["qualified"].items()
        if owner in expected["qualified"]
    )


def audit(engine, store, *, job_id=None, workers=1, routes=False):
    today, people, versions, jobs = _snapshot(engine, job_id)
    if store.today != today:
        raise ValueError("Different reference dates")
    counts = Counter(
        active_profiles=len(versions),
        missing_facts=len(versions) - len(people),
        ready_jobs=len(jobs),
        job_input_mismatches=0,
        funnel_mismatches=0,
    )
    covered = set()
    workers = min(workers, len(jobs))
    if workers <= 1:
        references = _reference(today, people, versions, jobs)
        for job, reference in references.items():
            actual, excluded = _es(store, job, jobs[job], counts, routes)
            _compare(reference, actual, excluded, counts, covered)
    else:
        # MySQL is already closed. Only the parent reads ES. No database clients
        # or secrets are sent to the workers performing the all-pairs evaluation.
        with ProcessPoolExecutor(
            max_workers=workers, mp_context=multiprocessing.get_context("spawn")
        ) as pool:
            tasks = [
                pool.submit(
                    _reference,
                    today,
                    people,
                    versions,
                    dict(list(jobs.items())[i::workers]),
                )
                for i in range(workers)
            ]
            actual = {
                job: _es(store, job, inputs, counts, routes)
                for job, inputs in jobs.items()
                if _has_match_inputs(
                    inputs[0],
                    recommendation_criteria(
                        inputs[1], expansions=inputs[2], header=inputs[0]
                    ),
                )
            }
            for task in tasks:
                for job, reference in task.result().items():
                    _compare(reference, *actual[job], counts, covered)
    counts["distinct_qualified_people"] = len(covered)
    return counts


def _failed(counts):
    return counts["reference_base"] <= counts["reference_fallback"] or any(
        value
        for key, value in counts.items()
        if key in {"missing_facts", "duplicate_results"}
        or key.endswith(("_missing", "_extra", "_misses", "_mismatches"))
    )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--job-id", type=int)
    parser.add_argument("--workers", type=int, default=1)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument(
        "--routes", action="store_true", help="Also evaluate all six live channels"
    )
    mode.add_argument(
        "--windows",
        action="store_true",
        help="Check current windows against up to 50,000 job/profile pairs",
    )
    args = parser.parse_args()
    if args.workers < 1:
        parser.error("--workers must be positive")
    try:
        settings = Settings()
        local = {"localhost", "127.0.0.1", "::1"}
        if (
            settings.require_database_url().host not in local
            or urlsplit(settings.elasticsearch_url or "").hostname not in local
        ):
            parser.error("Local MySQL and Elasticsearch are required")
        if args.windows and (
            not settings.redis_url
            or urlsplit(settings.redis_url.get_secret_value()).hostname not in local
        ):
            parser.error("Window comparison requires local Redis")
        engine = database_engine(settings)
        try:
            with create_elasticsearch(settings) as client:
                if args.windows:
                    from tools.rule_window_audit import compare

                    report, valid = compare(
                        engine, RecommendationStore(client, settings), args.job_id
                    )
                    print(json.dumps(report, sort_keys=True))
                    return int(not valid)
                counts = audit(
                    engine,
                    RecommendationStore(client, settings),
                    job_id=args.job_id,
                    workers=args.workers,
                    routes=args.routes,
                )
        finally:
            engine.dispose()
    except Exception as exc:  # noqa: BLE001
        print(json.dumps({"error": type(exc).__name__}), file=sys.stderr)
        return 2
    print(json.dumps(dict(counts), sort_keys=True))
    return int(_failed(counts))


if __name__ == "__main__":
    raise SystemExit(main())
