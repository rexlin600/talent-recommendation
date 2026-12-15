"""Read-only rule attribution for the live first-page plan against local ES.

From backend/ run python -m tools.profile_recommendation_rules --jobs 230,196,14
or --all. No window is opened and no scores or candidate identifiers are emitted.
Elapsed times cover individual rule evaluation and result construction, including
per-episode calls within a group. Shared setup and the observer are excluded.
This is an instrumented diagnostic, not an end-to-end benchmark.
"""

import argparse
import json
from threading import Lock
from types import SimpleNamespace
from urllib.parse import urlsplit

from app.common.enums.recommendation_enums import RecommendationDecision
from app.core.config import Settings
from app.core.search.indices import owner_id
from app.services.recommendation import es_jobs, es_live
from app.services.recommendation.compiled_match import MatchPlan
from app.services.recommendation.es_store import online_store
from app.services.recommendation.funnel import FunnelCounts
from app.services.recommendation.job_fit import has_source_evidence
from app.services.recommendation.rules import qualification_decision
from tools.benchmark_recommendation_es import _numbers, _read_targets


def _ready_jobs(store):
    filters = [*es_jobs._filters(store, ""), {"term": {"ready": True}}]
    after = None
    while True:
        page = es_jobs._search(
            store,
            query={"bool": {"filter": filters}},
            source=False,
            size=500,
            sort=[{"job_id": "asc"}],
            search_after=after,
        )
        for hit in page["hits"]:
            yield owner_id(hit["_id"])
        if len(page["hits"]) < 500:
            return
        after = page["hits"][-1]["sort"]


class _NoVerdicts(es_live._Matcher):
    """No memo hits across jobs. Keep the live fact and plan projections."""

    def cache_key(self, _):
        return None


class RuleStats:
    def __init__(self, criteria):
        self.lock = Lock()
        self.rows = {
            id(rule): {
                "ordinal": i,
                "requirement_id": rule.requirement_id,
                "term_id": rule.term_id,
                "tier": rule.tier,
                "kind": rule.kind,
                "facet_code": rule.facet_code,
                "required": rule.required,
                "calls": 0,
                "supported": 0,
                "partial": 0,
                "gap": 0,
                "unknown": 0,
                "with_source": 0,
                "supported_with_source": 0,
                "allowed_unknown": 0,
                "hard_fail": 0,
                "elapsed_ms": 0.0,
            }
            for i, rule in enumerate(criteria, 1)
        }

    def observe(self, rule, result, elapsed_ms):
        cited = has_source_evidence(result.evidence)
        failed = (
            rule.required
            and qualification_decision([result]) != RecommendationDecision.ELIGIBLE
        )
        with self.lock:
            row = self.rows[id(rule)]
            row["calls"] += 1
            row[result.state] += 1
            row["with_source"] += int(cited)
            row["supported_with_source"] += int(cited and result.state == "supported")
            row["allowed_unknown"] += int(
                result.allow_unknown and result.state == "unknown"
            )
            row["hard_fail"] += int(failed)
            row["elapsed_ms"] += elapsed_ms

    def report(self):
        return [
            row
            | {
                "elapsed_ms": round(row["elapsed_ms"], 6),
                "mean_ms": round(row["elapsed_ms"] / row["calls"], 6)
                if row["calls"]
                else None,
            }
            for row in self.rows.values()
        ]


def profile(store, job_id):
    doc = es_jobs.require_job(store, job_id)
    matcher = _NoVerdicts(store, doc)
    stats = RuleStats(matcher.criteria)
    # Never attach an observer to the shared compiled plan.
    matcher.plan = MatchPlan(
        matcher.header, matcher.criteria, matcher.expected, observe=stats.observe
    )
    counts = FunnelCounts()
    es_live._leaders(
        store, doc, counts, SimpleNamespace(page_no=1, page_size=20), matcher=matcher
    )
    if counts.reused:
        raise RuntimeError("Unexpected memoized verdict")
    return {
        "job_id": job_id,
        "candidates": counts.candidates,
        "early_hard": counts.early_hard_count,
        "early_occupation": counts.early_occupation_count,
        "checked": counts.checked,
        "qualified": counts.qualified,
        "pruned_before_full_score": counts.early_score_count,
        # Old or missing packets run the legacy verifier without this observer.
        "fallback_uninstrumented": counts.proof_count,
        "rules": stats.report(),
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    select = parser.add_mutually_exclusive_group(required=True)
    select.add_argument("--jobs", type=_numbers, help="comma-separated job IDs")
    select.add_argument("--all", action="store_true", help="all ready, active jobs")
    args = parser.parse_args()
    settings = Settings(recommendation_compiled_enabled=True)
    if urlsplit(settings.elasticsearch_url or "").hostname not in {
        "localhost",
        "127.0.0.1",
        "::1",
    }:
        parser.error("ELASTICSEARCH_URL must be local")
    with online_store(settings) as store:
        targets = _read_targets(store)
        for name, physical in targets.items():
            setattr(store, name, physical)
        jobs = _ready_jobs(store) if args.all else dict.fromkeys(args.jobs)
        rows = [profile(store, job) for job in jobs]
        print(
            json.dumps(
                {
                    "day": store.today.isoformat(),
                    "page_size": 20,
                    "job_count": len(rows),
                    "checked": sum(row["checked"] for row in rows),
                    "calls": sum(
                        rule["calls"] for row in rows for rule in row["rules"]
                    ),
                    "jobs": rows,
                },
                ensure_ascii=False,
            )
        )


if __name__ == "__main__":
    main()
