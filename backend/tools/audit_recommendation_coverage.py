"""Audit local, published recruitment pairs in one read-only MySQL snapshot.

Run with `python -m tools.audit_recommendation_coverage [--workers 3]` from
backend/. Deliberately omit lexical, skill and vector additions so they cannot
conceal an unsafe pruning decision. No recommendation or posting is written.
"""

import argparse
import json
import multiprocessing
import sys
from collections import Counter
from concurrent.futures import ProcessPoolExecutor
from dataclasses import dataclass

from app.common.enums.recommendation_enums import RecommendationDecision
from app.common.util.database_util import database_now
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.dao.job.published import list_recommendation_projects, read_job_requirements
from app.dao.knowledge.catalog import current_lexicon_version
from app.services.knowledge.concepts import requirement_expansions
from app.services.recommendation.demographic_qualification import (
    read_published_demographics_batch,
)
from app.services.recommendation.funnel import CandidateFunnel, FunnelCounts, _conflict
from app.services.recommendation.job_fit import compare_criteria
from app.services.recommendation.portrait_recall import (
    current_indexes,
    intersect_postings,
)
from app.services.recommendation.relevance import occupation_relevance
from app.services.recommendation.rules import (
    expected_hard_ids,
    qualification_decision,
    recommendation_criteria,
)
from app.services.recommendation.search_projection import candidate_rows
from app.services.recommendation.windows import _has_match_inputs, _matched_for_job
from app.services.talent.profile.facet_projection import read_match_facts_batch
from app.services.talent.profile.visibility import current_publications


@dataclass
class _Plan:
    header: dict
    criteria: list
    required_ids: set
    active: set
    hard_pass: set
    occupational: set


def _jobs(connection, job_id):
    offset = 0
    while True:
        rows, total = list_recommendation_projects(connection, "", offset, 200)
        for row in rows:
            if row["ready"] and (job_id is None or int(row["id"]) == job_id):
                yield int(row["id"])
        offset += len(rows)
        if not rows or offset >= total:
            return


def _source_snapshot(connection):
    """Only the authoritative source records, shared by independent index audits."""
    today = database_now(connection).date()
    rows = candidate_rows(connection, today)
    pubs = current_publications(connection, rows, for_directory=True, sources_only=True)
    active = [r for r in rows if r["id"] in pubs]
    keys = {r["id"]: (r["profile_id"], r["profile_version"]) for r in active}
    snapshots = read_match_facts_batch(
        connection, keys.values(), include_work_evidence=True
    )
    by_resume = read_published_demographics_batch(connection, pubs.values())
    basics = {
        owner: by_resume.get((p["published_resume_id"], p["published_resume_revision"]))
        for owner, p in pubs.items()
    }
    people = {
        owner: (snapshots[key], basics[owner])
        for owner, key in keys.items()
        if key in snapshots
    }
    return today, active, people


def _snapshot(connection, job_id):
    today, active, people = _source_snapshot(connection)
    current = current_indexes(connection, active)
    counts = Counter(
        active_profiles=len(active),
        missing_facts=len(active) - len(people),
        current_indexes=len(current),
        missing_indexes=len(active) - len(current),
    )
    plans = []
    version = current_lexicon_version(connection)
    for job in _jobs(connection, job_id):
        counts["ready_jobs"] += 1
        header, requirements = read_job_requirements(connection, job)
        expansions = requirement_expansions(connection, version, requirements)
        criteria = recommendation_criteria(
            requirements, expansions=expansions, header=header
        )
        if not _has_match_inputs(header, criteria):
            counts["jobs_without_inputs"] += 1
            continue
        funnel = CandidateFunnel(
            header, criteria, {}, {}, enabled=True, counts=FunnelCounts()
        )
        owners = people.keys() - _matched_for_job(connection, job)
        counts["matched_exclusions"] += len(people) - len(owners)
        indexes = current if funnel.tokens is not None else {}
        fallback = owners.difference(indexes)
        counts["fallback_pairs"] += len(fallback)
        # Independently check both gates, even on pairs rejected by the other.
        hard_pass = {
            owner
            for owner in owners
            if not any(
                _conflict(rule, indexes.get(owner), people[owner][1], today)
                for rule in funnel.gates
            )
        }
        routes = intersect_postings(
            indexes, owners.intersection(indexes), funnel.tokens or {}
        )
        occupational = fallback.union(*routes.values())
        plans.append(
            _Plan(
                dict(header),
                criteria,
                expected_hard_ids(requirements),
                owners,
                hard_pass,
                occupational,
            )
        )
    counts["audited_jobs"] = len(plans)
    return counts, today, people, plans


def _exact(today, facts, basics, plan, *, duration, basic):
    """Evaluate both gates independently, including pairs removed by a prefilter."""
    results = compare_criteria(
        facts,
        plan.criteria,
        facts.total_work_months,
        today,
        strict=True,
        work_evidence=facts.work_evidence if duration else [],
        job_header=plan.header,
        demographics=basics if basic else None,
    )
    qualified = (
        qualification_decision(results, plan.required_ids)
        == RecommendationDecision.ELIGIBLE
    )
    return qualified, occupation_relevance(plan.header, facts, results), results


def _evaluate(today, people, plans):
    counts = Counter()
    for plan in plans:
        duration = any(rule.needs_duration for rule in plan.criteria)
        basic = any(rule.needs_basic_facts for rule in plan.criteria)
        admitted = plan.hard_pass & plan.occupational
        counts["pairs"] += len(plan.active)
        counts["hard_pass"] += len(plan.hard_pass)
        counts["occupational_candidates"] += len(plan.occupational)
        counts["combined_candidates"] += len(admitted)
        for owner in plan.active:
            facts, basics = people[owner]
            qualified, hits, _ = _exact(
                today, facts, basics, plan, duration=duration, basic=basic
            )
            relevant = bool(hits)
            counts["hard_exact"] += qualified
            counts["occupational_exact"] += relevant
            counts["recommendable"] += qualified and relevant
            counts["hard_misses"] += qualified and owner not in plan.hard_pass
            counts["occupational_misses"] += relevant and owner not in plan.occupational
            counts["recommendation_misses"] += (
                qualified and relevant and owner not in admitted
            )
    return counts


def audit(engine, *, workers=1, job_id=None):
    with engine.connect().execution_options(
        isolation_level="REPEATABLE READ"
    ) as connection:
        connection.exec_driver_sql(
            "START TRANSACTION WITH CONSISTENT SNAPSHOT, READ ONLY"
        )
        counts, today, people, plans = _snapshot(connection, job_id)
    workers = min(workers, len(plans))
    if workers <= 1:
        counts.update(_evaluate(today, people, plans))
    else:
        with ProcessPoolExecutor(
            max_workers=workers, mp_context=multiprocessing.get_context("spawn")
        ) as pool:
            tasks = [
                pool.submit(_evaluate, today, people, plans[i::workers])
                for i in range(workers)
            ]
            for task in tasks:
                counts.update(task.result())
    return counts


def _failed(counts):
    # No indexed pair means fallback alone might have made the check pass.
    return counts["pairs"] <= counts["fallback_pairs"] or any(
        counts[key]
        for key in (
            "missing_facts",
            "hard_misses",
            "occupational_misses",
            "recommendation_misses",
        )
    )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--workers", type=int, default=1)
    parser.add_argument("--job-id", type=int)
    args = parser.parse_args()
    if args.workers < 1:
        parser.error("--workers must be positive")
    try:
        settings = Settings()
        if settings.require_database_url().host not in {
            "localhost",
            "127.0.0.1",
            "::1",
        }:
            parser.error("local database required")
        engine = database_engine(settings)
        try:
            counts = audit(engine, workers=args.workers, job_id=args.job_id)
        finally:
            engine.dispose()
    except Exception as exc:  # noqa: BLE001
        # SQLAlchemy exceptions can contain the query and raw bind values.
        print(json.dumps({"error": type(exc).__name__}), file=sys.stderr)
        return 2
    print(json.dumps(dict(counts), sort_keys=True))
    return int(_failed(counts))


if __name__ == "__main__":
    raise SystemExit(main())
