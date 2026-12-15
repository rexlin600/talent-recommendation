"""Compare two audit_recall_depth observations without exporting person identifiers."""

import argparse
import json
from collections import Counter
from pathlib import Path


def _pairs(jobs, key):
    return {(job, person) for job, row in jobs.items() for person in row[key]}


def _summary(jobs):
    reference = _pairs(jobs, "target")
    union = _pairs(jobs, "recalled")
    shown = _pairs(jobs, "ranking")
    if not shown <= union:
        raise ValueError("Recommendation outside the recall union")
    losses = {
        stage: len(_pairs(jobs, stage))
        for stage in (
            "missing_visibility",
            "missing_hard",
            "missing_recall",
            "missing_early",
            "missing_final",
        )
    }
    if sum(losses.values()) != len(reference - shown):
        raise ValueError("Incomplete loss breakdown")
    rows = jobs.values()
    measured = {}
    for metric in (
        "checked",
        "reused",
        "repeat_checked",
        "repeat_reused",
        "proof_reads",
        "early_hard",
        "early_occupation",
        "empty_proven",
        "unused_prefetch",
        "hard_invalid",
        "occupation_invalid",
    ):
        if all(metric in row for row in rows):
            measured[metric] = sum(row[metric] for row in rows)
    if "checked" in measured:
        for row in rows:
            if (
                row["candidate_count"] != len(row["recalled"])
                or row["candidate_count"]
                != row["checked"]
                + row["reused"]
                + row["early_hard"]
                + row["early_occupation"]
                or row["candidate_count"]
                != row["classified_hard"]
                + row["classified_occupation"]
                + len(row["ranking"])
                or row["hard_invalid"] + row["occupation_invalid"]
                != len(set(row["recalled"]) - set(row["target"]))
            ):
                raise ValueError("Inconsistent verification totals")
    return {
        "jobs": len(jobs),
        "reference": len(reference),
        "invalid": len(union - reference),
        "jobsWithCandidates": sum(bool(r["recalled"]) for r in rows),
        "verification": measured,
        "strongestGrade": dict(
            Counter(g for row in rows for g in row.get("grades", []))
        ),
        "totals": {
            key: sum(row[key] for row in rows)
            for key in (
                "base",
                "passed",
                "candidate_count",
                "classified_hard",
                "classified_occupation",
                "hard_false",
                "queries",
                "success",
                "expansions",
                "semantic_verified",
            )
        },
        "channelPairs": dict(sum((Counter(r["channels"]) for r in rows), Counter())),
        "unionPeople": len({person for _, person in union}),
        "unionReference": len(reference & union),
        "shownReference": len(reference & shown),
        "shownOutsideReference": len(shown - reference),
        "shownPeople": len({person for _, person in shown}),
        "jobsWithResults": sum(bool(r["ranking"]) for r in rows),
        "missing": losses,
        "status": dict(Counter(r["status"] for r in rows)),
        "stop": dict(Counter(r["stop"] for r in rows if r["stop"])),
    }


def compare(before, after):
    for key in ("stamp", "sources", "timeout_ms"):
        if before[key] != after[key]:
            raise ValueError(f"Incompatible observations: {key}")
    if before.get("mode", "live") != after.get("mode", "live"):
        raise ValueError("Mixed live and diagnostic observations")
    old, new = before["jobs"], after["jobs"]
    if old.keys() != new.keys() or _pairs(old, "target") != _pairs(new, "target"):
        raise ValueError("Incompatible job or reference sets")
    changes = {}
    for key in ("recalled", "ranking"):
        left, right = _pairs(old, key), _pairs(new, key)
        changes[key] = {
            "added": len(right - left),
            "lost": len(left - right),
            "retained": len(left & right),
        }
    changes["jobsWithMoreCandidates"] = sum(
        new[k]["candidate_count"] > old[k]["candidate_count"] for k in old
    )
    if all("prefiltered" in row for row in old.values()):
        original = _pairs(old, "prefiltered")
        added = _pairs(new, "recalled") - _pairs(old, "recalled")
        changes["addedInsideOldPrefilter"] = len(added & original)
        changes["addedOutsideOldPrefilter"] = len(added - original)
    if all("evidence" in row for jobs in (old, new) for row in jobs.values()):

        def proofs(jobs):
            return {
                (j, owner): digest
                for j, r in jobs.items()
                for owner, digest in zip(r["ranking"], r["evidence"], strict=True)
            }

        previous, current = proofs(old), proofs(new)
        changes["retainedWithChangedEvidence"] = sum(
            previous[k] != current[k] for k in previous.keys() & current.keys()
        )
    changes["jobsWithChangedRanking"] = sorted(
        int(k) for k in old if old[k]["ranking"] != new[k]["ranking"]
    )
    return {
        "day": before["stamp"]["day"],
        "timeoutMs": before["timeout_ms"],
        "before": _summary(old),
        "after": _summary(new),
        "changes": changes,
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("before", type=Path)
    parser.add_argument("after", type=Path)
    args = parser.parse_args()
    result = compare(
        json.loads(args.before.read_text()), json.loads(args.after.read_text())
    )
    print(json.dumps(result, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
