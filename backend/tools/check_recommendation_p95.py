"""Summarize fresh-browser runs, counting slow and degraded samples as observed.

Each input is one anonymous benchmark-recommendation-ui.mjs JSON file. Never
treat a missing first switch as a zero-duration request or pool repeated clicks.
"""

import argparse
import json
from math import ceil, isfinite
from pathlib import Path
from statistics import median

TARGET_MS = 200
LIMIT_MS = 500


def stats(rows, field):
    values = sorted(r[field] for r in rows)
    if not values or not all(isfinite(v) and v > 0 for v in values):
        raise ValueError(f"Missing or invalid measurement: {field}")
    p95 = values[ceil(len(values) * 0.95) - 1]
    return {
        "n": len(rows),
        "p50Ms": round(median(values), 3),
        "p95Ms": round(p95, 3),
        "maxMs": round(values[-1], 3),
        "targetMet": p95 <= TARGET_MS,
        "withinLimit": p95 <= LIMIT_MS,
        "degraded": sum(r["vectorStatus"] in ("partial", "unavailable") for r in rows),
    }


def summarize(runs):
    if not runs:
        raise ValueError("No browser runs")
    entries, first_switches, clicks = [], [], []
    for run in runs:
        events = run["results"]
        kinds = [r["type"] for r in events]
        if (
            kinds[:2] != ["entry", "switch"]
            or kinds.count("entry") != 1
            or kinds.count("switch") != 1
            or set(kinds) - {"entry", "switch", "click", "repeat"}
        ):
            raise ValueError(
                "Each run must include one navigation and one first switch"
            )
        entries.append(events[0])
        first_switches.append(events[1])
        clicks.extend(r for r in events if r["type"] in ("switch", "click"))
    return {
        "firstSelectionRequest": stats(entries, "live"),
        "firstNavigationToScreen": stats(entries, "elapsed"),
        "firstSwitchToScreen": stats(first_switches, "elapsed"),
        "allSwitchesToScreen": stats(clicks, "elapsed"),
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("files", nargs="+", type=Path)
    args = parser.parse_args()
    if len({p.resolve() for p in args.files}) != len(args.files):
        parser.error("Duplicate trace")
    result = summarize([json.loads(p.read_text()) for p in args.files])
    print(json.dumps(result, indent=2))
    if not all(group["withinLimit"] for group in result.values()):
        raise SystemExit(1)


if __name__ == "__main__":
    main()
