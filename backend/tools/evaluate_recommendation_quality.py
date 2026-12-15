"""Compare frozen, independently judged jobs against observed recommendation windows.

Use pseudonymous IDs only. See --help. No resume, database, or network access.
"""

import argparse
import hashlib
import json
from collections import Counter
from pathlib import Path

DECISIONS = {"recommended": "eligible", "pending": "unknown", "excluded": "excluded"}
OBSERVABLE_DECISIONS = {**DECISIONS, "eligible_not_shown": "eligible"}
ELIGIBILITY = set(DECISIONS.values())
TOTAL_KEYS = (
    "labelled",
    "observed",
    "unobserved_labelled",
    "unjudged_observed",
    "hard_eligible_observed",
    "hard_false_excluded",
    "hard_excluded_in_recommended",
    "noneligible_in_recommended",
    "recommended_judged",
    "pending_observed",
    "eligible_not_shown_observed",
    "top_slots",
    "target_top_slots",
    "top_suitable",
    "top_judged",
    "top_unjudged",
)


def ratio(numerator, denominator):
    return round(numerator / denominator, 6) if denominator else None


def validate_document(document, kind):
    if (
        not isinstance(document, dict)
        or not isinstance(document.get("jobs"), dict)
        or not document["jobs"]
    ):
        raise ValueError(f"{kind} must contain a nonempty jobs object")
    if any(not isinstance(job_id, str) or not job_id for job_id in document["jobs"]):
        raise ValueError(f"{kind} contains an empty job ID")
    return document["jobs"]


def validate_labels(labels):
    if not isinstance(labels, dict) or not labels:
        raise ValueError(
            "each job must have at least one independently labelled candidate"
        )
    for candidate_id, label in labels.items():
        if (
            not candidate_id
            or not isinstance(label, dict)
            or label.get("eligibility") not in ELIGIBILITY
            or "suitable" not in label
            or (label["suitable"] is not None and type(label["suitable"]) is not bool)
            or (label["suitable"] is True and label["eligibility"] != "eligible")
        ):
            raise ValueError("invalid or contradictory candidate label")


def score_job(labels, observation, k):
    validate_labels(labels)
    if (
        not isinstance(observation, dict)
        or "recommended" not in observation
        or observation.keys() - OBSERVABLE_DECISIONS.keys()
    ):
        raise ValueError(
            "each observed job requires a recommended list and only known diagnostic fields"
        )
    observed = {}
    for bucket, candidates in observation.items():
        decision = OBSERVABLE_DECISIONS[bucket]
        if not isinstance(candidates, list):
            raise TypeError("candidate buckets must be arrays")
        for candidate_id in candidates:
            if (
                not isinstance(candidate_id, str)
                or not candidate_id
                or candidate_id in observed
            ):
                raise ValueError("invalid or duplicate observed candidate ID")
            observed[candidate_id] = decision
    known = labels.keys() & observed.keys()
    displayed = set(observation["recommended"])
    top = observation["recommended"][:k]
    top_judged = [
        candidate
        for candidate in top
        if candidate in labels and labels[candidate]["suitable"] is not None
    ]
    return {
        "labelled": len(labels),
        "observed": len(observed),
        "unobserved_labelled": len(labels.keys() - observed.keys()),
        "unjudged_observed": len(observed.keys() - labels.keys()),
        "hard_eligible_observed": sum(
            labels[c]["eligibility"] == "eligible" for c in known
        ),
        "hard_false_excluded": sum(
            labels[c]["eligibility"] == "eligible" and observed[c] == "excluded"
            for c in known
        ),
        "hard_excluded_in_recommended": sum(
            labels[c]["eligibility"] == "excluded" and c in displayed for c in known
        ),
        "noneligible_in_recommended": sum(
            labels[c]["eligibility"] != "eligible" and c in displayed for c in known
        ),
        "recommended_judged": len(known & displayed),
        "pending_observed": len(observation.get("pending", ())),
        "eligible_not_shown_observed": len(observation.get("eligible_not_shown", [])),
        "top_slots": len(top),
        "target_top_slots": k,
        "top_suitable": sum(labels[c]["suitable"] is True for c in top_judged),
        "top_judged": len(top_judged),
        "top_unjudged": len(top) - len(top_judged),
    }


def rates(counts):
    return {
        # A hard-eligible candidate wrongly put in the explicit exclusion bucket.
        "hard_false_exclusion_rate": ratio(
            counts["hard_false_excluded"], counts["hard_eligible_observed"]
        ),
        # Includes both explicit blockers and personas without enough evidence to pass.
        "hard_blocker_admission_rate": ratio(
            counts["hard_excluded_in_recommended"], counts["recommended_judged"]
        ),
        "unsafe_admission_rate": ratio(
            counts["noneligible_in_recommended"], counts["recommended_judged"]
        ),
        "pending_rate": ratio(counts["pending_observed"], counts["observed"]),
        "labelled_observation_coverage": ratio(
            counts["labelled"] - counts["unobserved_labelled"], counts["labelled"]
        ),
        "top_k_fill_rate": ratio(counts["top_slots"], counts["target_top_slots"]),
        "top_k_judgment_coverage": ratio(counts["top_judged"], counts["top_slots"]),
        "precision_at_k_judged": ratio(counts["top_suitable"], counts["top_judged"]),
        "precision_at_k_lower_bound": ratio(
            counts["top_suitable"], counts["top_slots"]
        ),
        "precision_at_k_upper_bound": ratio(
            counts["top_suitable"] + counts["top_unjudged"], counts["top_slots"]
        ),
    }


def evaluate(truth, run, k=10):
    if type(k) is not int or k < 1:
        raise ValueError("k must be a positive integer")
    labels, outputs = validate_document(truth, "truth"), validate_document(run, "run")
    if labels.keys() != outputs.keys():
        raise ValueError("truth and run job IDs must match exactly")
    counts = {job: score_job(labels[job], outputs[job], k) for job in sorted(labels)}
    aggregate = Counter({key: 0 for key in TOTAL_KEYS})
    for state in counts.values():
        aggregate.update(state)
    return {
        "k": k,
        "counts": dict(aggregate),
        "rates": rates(aggregate),
        "jobs": {
            job: {"counts": state, "rates": rates(state)}
            for job, state in counts.items()
        },
    }


def load(path):
    content = path.read_bytes()
    return json.loads(content), hashlib.sha256(content).hexdigest()


def main():
    parser = argparse.ArgumentParser(
        description=__doc__,
        epilog=(
            'Truth: {"jobs":{"J1":{"R01":{"eligibility":"eligible","suitable":true}}}}. '
            'Run: {"jobs":{"J1":{"recommended":["R01"]}}}. '
            "Optional diagnostics include excluded, eligible_not_shown and legacy pending. "
            "Unlisted candidates are unobserved. "
            "suitable=null means unjudged. P@k uses up to k returned recommendations; fill rate is shown separately."
        ),
    )
    parser.add_argument("--truth", type=Path, required=True)
    parser.add_argument("--run", type=Path, required=True)
    parser.add_argument("--baseline", type=Path)
    parser.add_argument("--k", type=int, default=10)
    args = parser.parse_args()
    try:
        truth, truth_digest = load(args.truth)
        current, current_digest = load(args.run)
        result = {
            "truth_sha256": truth_digest,
            "run_sha256": current_digest,
            "current": evaluate(truth, current, args.k),
        }
        if args.baseline:
            baseline, baseline_digest = load(args.baseline)
            result.update(
                baseline_sha256=baseline_digest,
                baseline=evaluate(truth, baseline, args.k),
            )
    except (TypeError, ValueError, OSError) as error:
        parser.exit(2, f"Invalid evaluation input: {error}\n")
    print(json.dumps(result, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
