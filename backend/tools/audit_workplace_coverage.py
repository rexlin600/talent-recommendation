"""Compare current eligibility with a location-only counterfactual, on one SQL snapshot.

Run python -m tools.audit_workplace_coverage [--job-id ID] from backend.
Enumerate real source episodes without ANN. Counts are evidence ceilings, before
feedback, not measured recall or evidence of a person's willingness to relocate.
No recommendation, external request or write is made.
"""

import argparse
import json
from collections import Counter

from app.core.config import Settings
from app.core.database.engine import database_engine
from app.services.recommendation.compiled_match import MatchPlan, prepare_facts
from app.services.recommendation.opportunity import expected_city_evidence
from app.services.recommendation.rule_policy import city_choice
from app.services.recommendation.rules import (
    _qualifies,
    expected_hard_ids,
    recommendation_criteria,
)
from app.services.recommendation.windows import _has_match_inputs
from tools.audit_recall_depth import _scopes
from tools.audit_recommendation_es import _snapshot


def _workplace(rule):
    # Never remove a declared residence, an independent intent requirement,
    # an unrelated alternative, or a condition linked to another experience.
    return (
        rule.required
        and rule.requirement_id
        and not rule.experience_group
        and not rule.same_experience
        and not rule.recency_months
        and (not rule.options or rule.operator == "any")
        and (
            city_choice(rule)
            or all(t.kind == "current_location" for t in rule.options or (rule,))
        )
        and bool(rule.job_evidence)
        and all(p.source_table == "job_work_address" for p in rule.job_evidence)
    )


def _destination(rule, facts, today):
    intents = getattr(facts.occupational_facts, "job_intent_options", ())
    states = {
        expected_city_evidence(t, intents, today)[0] for t in rule.options or (rule,)
    }
    if "supported" in states:
        return "supported"
    return "gap" if states == {"gap"} else "unknown"


def audit_job(today, people, header, requirements, expansions, *, on_match=None):
    criteria = recommendation_criteria(
        requirements, expansions=expansions, header=header
    )
    if not _has_match_inputs(header, criteria):
        return {"incomplete_job": 1}
    adjusted = {
        str(r["id"])
        for r in requirements
        if r.get("adjustment") and r.get("id") is not None
    }
    address = [
        r for r in criteria if _workplace(r) and str(r.requirement_id) not in adjusted
    ]
    expected = expected_hard_ids(requirements)
    rule = (
        address[0]
        if len(address) == 1 and address[0].requirement_id in expected
        else None
    )
    plan = MatchPlan(header, criteria, expected)
    if rule:
        other = MatchPlan(
            header,
            [r for r in criteria if r is not rule],
            expected - {rule.requirement_id},
        )
    counts, sole, geography = Counter(), Counter(), Counter()
    for person, (packet, basics, scopes) in people.items():
        status, results, hits = plan.evaluate(packet, basics, today, semantic=scopes)
        denied = [
            r
            for r in results
            if r.required and not _qualifies(r.state, r.evidence, r.allow_unknown)
        ]
        if len(denied) == 1:
            sole[denied[0].facet_name or "其他"] += 1
        if status == "hard":
            if (
                not rule
                or len(denied) != 1
                or denied[0].requirement_id != rule.requirement_id
            ):
                continue
            state = "gap" if denied[0].state == "gap" else "unknown"
            status, _, hits = other.evaluate(packet, basics, today, semantic=scopes)
            if status == "hard":
                continue
        else:
            state = "supported"
            counts["strict_hard"] += 1
        counts["without_address_hard"] += 1
        dest = _destination(rule, packet.facts, today) if rule else "na"
        admitted = state == "supported"
        alternative = state != "gap" or dest != "gap"
        counts["alternative_hard"] += int(alternative)
        if status == "occupation" or not hits:
            continue
        counts["without_address"] += 1
        counts["strict"] += int(admitted)
        counts["alternative"] += int(alternative)
        geography[f"{state}/{dest}"] += 1
        if on_match:
            on_match(person, state, dest, hits)
    return dict(
        counts,
        simulated=int(rule is not None),
        sole=dict(sole),
        geography=dict(geography),
    )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--job-id", type=int)
    args = parser.parse_args()
    settings = Settings()
    if settings.require_database_url().host not in ("127.0.0.1", "localhost", "::1"):
        parser.error("Use a local database snapshot.")
    today, people, _, jobs = _snapshot(database_engine(settings), args.job_id)
    packets = {
        i: (prepare_facts(facts), basics, tuple(_scopes(facts)))
        for i, (facts, basics) in people.items()
    }
    print(
        json.dumps(
            {
                "day": today.isoformat(),
                "people": len(people),
                "jobs": {j: audit_job(today, packets, *job) for j, job in jobs.items()},
            },
            ensure_ascii=False,
        )
    )


if __name__ == "__main__":
    main()
