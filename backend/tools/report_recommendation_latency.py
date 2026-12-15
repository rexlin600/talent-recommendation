"""Reduce private audit + browser artifacts to anonymous, reproducible CSV and JSON.

Use one copy of this tool for every build. A capture is LABEL:BEFORE:AFTER:ROUNDS,
with '-' for no before. Keep the private inputs separate from the output directory.
"""

import argparse
import csv
import json
from collections import Counter, defaultdict
from math import ceil, isfinite
from pathlib import Path

from tools.compare_recall_depth import compare


def quantiles(values):
    if not values:
        return {}
    data = sorted(values)
    if not all(isfinite(x) and x >= 0 for x in data):
        raise ValueError("Invalid duration")
    return {
        str(q): round(data[ceil(q * len(data) / 100) - 1], 3) for q in (50, 95, 99, 100)
    }


def metrics(rows):
    active = [x for x in rows if x["queries"]]
    return {
        "n": len(rows),
        "over200": sum(x["elapsed_ms"] > 200 for x in rows),
        "elapsedMs": quantiles([x["elapsed_ms"] for x in rows]),
        "apiMs": quantiles([x["api_ms"] for x in rows]),
        "active": len(active),
        "activeMs": quantiles([x["elapsed_ms"] for x in active]),
        "waitMs": quantiles([x["vector_wait_ms"] for x in active]),
        "status": dict(Counter(x["status"] for x in rows)),
        "changed": sum(not x["same"] for x in rows),
        "fewerResults": sum(x["total"] < x["expected"] for x in rows),
        "shortfall": sum(max(0, x["expected"] - x["total"]) for x in rows),
        "reordered": sum(
            not x["same"]
            and x["expected"] == x["total"]
            and not x["missing"]
            and not x["extra"]
            for x in rows
        ),
        "completeActive": sum(x["status"] in ("ok", "empty") for x in active),
        "failedCalls": sum(x["queries"] > x["success"] for x in active),
        "over200WithoutWait": sum(
            x["elapsed_ms"] - (x["vector_wait_ms"] or 0) > 200 for x in rows
        ),
        **{
            k: sum(x[k] for x in rows)
            for k in (
                "success",
                "queries",
                "missing",
                "extra",
                "checked",
                "reused",
                "total",
                "expected",
            )
        },
    }


def read_jsonl(path):
    with path.open() as f:
        for line in f:
            yield json.loads(line)


def report(raw, label, old, new, rounds):
    builds = {"after": new}
    if old != "-":
        builds["before"] = old
    rows, calls, sessions = [], [], {}
    pairs = {}
    traces = defaultdict(list)
    for version in builds.values():
        path = raw / f"{label}-{version}.trace"
        if path.is_file():
            for event in read_jsonl(path):
                traces[event["request"]].append(event)
    for run in read_jsonl(raw / f"{label}.jsonl"):
        side, index = run["version"], run["round"]
        name = builds[side]
        if (name, index) in sessions or index not in range(1, rounds + 1):
            raise ValueError("Duplicate or unexpected trial")
        sessions[name, index] = [(x["type"], x["job"]) for x in run["results"]]
        for i, x in enumerate(run["results"]):
            pairs[name, index, i] = (x["total"], x["orderHmac"])
            kind = x["type"]
            if (kind == "entry") != (i == 0):
                raise ValueError("Missing navigation")
            scene = "cross" if kind in ("switch", "click") else kind
            events = traces.pop(x.get("trace"), [])
            if x.get("trace") and sum(e["event"] == "response" for e in events) != 1:
                raise ValueError("Request trace mismatch")
            phase = x["phases"]
            identity = {
                "series": label,
                "version": name,
                "round": index,
                "step": i,
                "scene": scene,
                "job": x["job"],
            }
            counter = Counter(e["event"] for e in events)
            row = dict(
                identity,
                status=x["vectorStatus"],
                queries=x["vectorQueries"],
                success=x["vectorSucceeded"],
                **{
                    k: x[k]
                    for k in (
                        "expected",
                        "total",
                        "missing",
                        "extra",
                        "same",
                        "reused",
                        "checked",
                    )
                },
                elapsed_ms=x["elapsed"],
                api_ms=x["live"],
                navigation_ms=x.get("navigation"),
                project_list_ms=x.get("list") or None,
                api_start_ms=x["liveStart"],
                headers_ms=x["ttfb"],
                download_ms=x["download"],
                response_end_ms=x["response"],
                dom_ms=x["dom"],
                response_to_dom_ms=x["beforeDom"],
                draw_ms=x["draw"],
                milvus_ms=x.get("vectorMs"),
                job_read_ms=next(
                    (e["duration"] for e in events if e["event"] == "job_read"), None
                ),
                **{
                    f"{k}_ms": phase.get(k)
                    for k in (
                        "vector_wait",
                        "recall",
                        "vector_verify",
                        "window_validate",
                        "window_mget",
                        "window_write",
                        "receipt_commit",
                        "pit_close",
                    )
                },
                **{
                    k: counter[k] if events else None
                    for k in ("read", "shared", "hedge_won", "busy")
                },
            )
            if (
                row["missing"] is None
                or row["same"] is None
                or row["success"] > row["queries"]
            ):
                raise ValueError("Audit reference or vector counts invalid")
            rows.append(
                {k: round(v, 3) if type(v) is float else v for k, v in row.items()}
            )
            for e in events:
                if e["event"] == "read":
                    calls.append(
                        dict(
                            identity,
                            **{
                                k: e.get(k)
                                for k in (
                                    "lane",
                                    "kind",
                                    "depth",
                                    "role",
                                    "protocol",
                                    "outcome",
                                    "status",
                                    "wire",
                                    "decoded",
                                    "queue",
                                    "dispatch",
                                    "tcp",
                                    "tls",
                                    "headers",
                                    "send",
                                    "headers_wait",
                                    "upstream",
                                    "download",
                                    "http",
                                    "total",
                                    "at",
                                )
                            },
                        )
                    )
    if traces or len(sessions) != rounds * len(builds):
        raise ValueError("Incomplete trials or unpaired trace")
    if old != "-" and any(
        sessions[old, i] != sessions[new, i] for i in range(1, rounds + 1)
    ):
        raise ValueError("Different job sequences")
    # Compare the same round and click directly, even if the live collection
    # drifted away from the diagnostic reference. Never export HMAC values.
    for row in rows:
        row["paired_same"] = row["paired_total_delta"] = None
        if old != "-":
            before = pairs[old, row["round"], row["step"]]
            after = pairs[new, row["round"], row["step"]]
            row["paired_same"] = before == after
            row["paired_total_delta"] = after[0] - before[0]
    summary = {}
    for version in builds.values():
        subset = [x for x in rows if x["version"] == version]
        detail = [x for x in calls if x["version"] == version]
        groups = {
            k: metrics([x for x in subset if x["scene"] == k])
            for k in sorted({x["scene"] for x in subset})
        }
        if old != "-" and version == new:
            for scene, metrics_row in groups.items():
                related = [s for s in subset if s["scene"] == scene]
                metrics_row["paired"] = {
                    "identical": sum(x["paired_same"] for x in related),
                    "fewer": sum(x["paired_total_delta"] < 0 for x in related),
                    "more": sum(x["paired_total_delta"] > 0 for x in related),
                    "shortfall": sum(max(0, -x["paired_total_delta"]) for x in related),
                }
        if detail:
            groups["physical"] = {
                "attempts": len(detail),
                "outcome": dict(Counter(x["outcome"] for x in detail)),
                "hedges": sum(x["role"] == "hedge" for x in detail),
                "won": sum(x["hedge_won"] or 0 for x in subset),
                "busy": sum(x["busy"] or 0 for x in subset),
                "byDepth": {
                    str(d): {
                        k: quantiles(
                            [
                                x[k]
                                for x in detail
                                if x["depth"] == d and x[k] is not None
                            ]
                        )
                        for k in (
                            "queue",
                            "tcp",
                            "tls",
                            "headers_wait",
                            "download",
                            "upstream",
                            "total",
                        )
                    }
                    for d in sorted({x["depth"] for x in detail})
                },
            }
        summary[version] = groups
    return rows, calls, summary


def quality(reference, run):
    # Fixed vs live comparisons concern result identity only. The different
    # timeouts and remote inputs must never be used for a timing comparison.
    if (
        any(reference[key] != run[key] for key in ("sources", "stamp"))
        or reference["jobs"].keys() != run["jobs"].keys()
    ):
        raise ValueError("Different snapshots")
    totals = Counter()
    changed = []
    top_changed = []
    missing = []
    top_grades = Counter()
    rank_change_by_status = Counter()
    for job, base in reference["jobs"].items():
        row = run["jobs"][job]
        if set(row["target"]) != set(base["target"]):
            raise ValueError("Incompatible truth")
        original = dict(zip(base["ranking"], base["evidence"], strict=True))
        current = dict(zip(row["ranking"], row["evidence"], strict=True))
        totals["lost"] += len(original.keys() - current.keys())
        totals["added"] += len(current.keys() - original.keys())
        totals["changedEvidence"] += sum(
            original[k] != current[k] for k in original.keys() & current.keys()
        )
        totals["completeJobs"] += row["status"] in ("ok", "empty")
        totals["attemptedJobs"] += row["queries"] > 0
        top_grades.update(row["grades"][:3])
        if base["ranking"][:3] != row["ranking"][:3]:
            top_changed.append(int(job))
        if base["ranking"] != row["ranking"]:
            changed.append(int(job))
            rank_change_by_status[row["status"]] += 1
        if set(row["target"]) - current.keys():
            missing.append(int(job))
    return dict(
        totals,
        changedOrderJobs=sorted(changed),
        missingJobs=sorted(missing),
        changedTopThreeJobs=sorted(top_changed),
        topThreeGrades=dict(top_grades),
        changedOrderByStatus=dict(rank_change_by_status),
    )


def audit_rows(reference, run, version):
    """Keep the job-level quality checks reproducible without exporting any person keys."""
    for job, row in sorted(run["jobs"].items(), key=lambda pair: int(pair[0])):
        base = reference["jobs"][job]
        prior = dict(zip(base["ranking"], base["evidence"], strict=True))
        current = dict(zip(row["ranking"], row["evidence"], strict=True))
        eligible = set(row["target"])
        recalled = set(row["recalled"])
        yield {
            "version": version,
            "mode": run["mode"],
            "job": int(job),
            "reference": len(eligible),
            "candidates": len(recalled),
            "covered": len(recalled & eligible),
            "invalid": len(recalled - eligible),
            "checked": row["checked"],
            "status": row["status"],
            "stop": row["stop"],
            "queries": row["queries"],
            "success": row["success"],
            "shown": len(current),
            "missing": len(eligible - current.keys()),
            "outside": len(current.keys() - eligible),
            "same_order": base["ranking"] == row["ranking"],
            "same_top3": base["ranking"][:3] == row["ranking"][:3],
            "changed_evidence": sum(
                prior[p] != current[p] for p in prior.keys() & current.keys()
            ),
        }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("raw", type=Path)
    parser.add_argument("out", type=Path)
    parser.add_argument("--stages", nargs="+", required=True)
    parser.add_argument("--capture", action="append", required=True)
    args = parser.parse_args()
    result = {"audits": {}, "browser": {}}
    by_job = []
    reference = json.loads((args.raw / f"{args.stages[0]}-fixed.json").read_text())
    result["day"] = reference["stamp"]["day"]
    for mode in ("live", "fixed"):
        audit = {}
        for name in args.stages:
            data = json.loads((args.raw / f"{name}-{mode}.json").read_text())
            if data["mode"] != mode:
                raise ValueError("Mixed fixed and live")
            if not audit:
                previous = data
            diff = compare(previous, data)
            audit[name] = {
                **diff["after"],
                "vsPrevious": diff["changes"],
                "vsFixed": quality(reference, data),
                "timeoutMs": data["timeout_ms"],
            }
            by_job.extend(audit_rows(reference, data, name))
            previous = data
        result["audits"][mode] = audit
    rows, calls = [], []
    for capture in args.capture:
        label, old, new, n = capture.split(":")
        samples, reads, summary = report(args.raw, label, old, new, int(n))
        result["browser"][label] = summary
        rows.extend(samples)
        calls.extend(reads)
    for name, data in (("逐岗审计", by_job), ("浏览器样本", rows), ("物理查询", calls)):
        if data:
            with (args.out / f"链路优化{name}.csv").open("w", newline="") as f:
                writer = csv.DictWriter(
                    f, fieldnames=list(data[0]), lineterminator="\n"
                )
                writer.writeheader()
                writer.writerows(data)
    (args.out / "链路优化对照数据.json").write_text(
        json.dumps(result, ensure_ascii=False, indent=2) + "\n"
    )


if __name__ == "__main__":
    main()
