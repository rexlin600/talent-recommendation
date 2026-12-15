"""Measure navigation and job switching in fresh processes for a supplied cohort."""

import argparse
import json
import os
import secrets
import subprocess
import sys
import time
from pathlib import Path

from tools.check_recommendation_p95 import summarize


def rotations(jobs):
    for round_no in range(3):
        for offset in range(len(jobs)):
            order = jobs[offset:] + jobs[:offset]
            if round_no == 1:
                order = order[::-1]
            if round_no == 2:
                order = order[2:] + order[:2]
            yield order[:3] if round_no else order


def run(order, log, env):
    started = time.perf_counter()
    with log.open("x") as stream:
        server = subprocess.Popen(
            [sys.executable, "-m", "tools.serve_recommendation_benchmark"],
            stdout=stream,
            stderr=subprocess.STDOUT,
            env=env,
        )
        try:
            # Do not time another user's process if the benchmark port is busy.
            while "Uvicorn running on http://127.0.0.1:18962" not in log.read_text():
                if server.poll() is not None or time.perf_counter() - started > 90:
                    raise RuntimeError(f"Server did not become ready, see {log}")
                time.sleep(0.04)
            ready = (time.perf_counter() - started) * 1000
            raw = subprocess.check_output(
                [
                    "node",
                    "../frontend/scripts/benchmark-recommendation-ui.mjs",
                    "after",
                    *map(str, order),
                ],
                timeout=75,
                env=env,
            )
            result = json.loads(raw)
            if any(x["vectorBackend"] != "milvus" for x in result["results"]):
                raise RuntimeError("This cohort requires Milvus")
            result["readyMs"] = ready
            return result
        finally:
            if server.poll() is None:
                server.terminate()
            if server.wait(timeout=90):
                raise RuntimeError(f"Benchmark did not shut down cleanly, see {log}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path, help="New output directory")
    parser.add_argument("jobs", nargs="+", type=int, help="Distinct published job IDs")
    args = parser.parse_args()
    if (
        len(args.jobs) < 2
        or len(set(args.jobs)) != len(args.jobs)
        or min(args.jobs) < 1
    ):
        parser.error("Supply at least two distinct positive job IDs")
    args.directory.mkdir(mode=0o700, parents=True, exist_ok=False)
    env = os.environ.copy()
    env.setdefault("RECOMMENDATION_BENCH_KEY", secrets.token_hex(32))
    results = []
    for i, order in enumerate(rotations(args.jobs)):
        data = run(order, args.directory / f"ui{i}.log", env)
        (args.directory / f"ui{i}.json").write_text(json.dumps(data))
        results.append(data)
    report = summarize(results)
    print(json.dumps(report, indent=2))
    if not all(group["withinLimit"] for group in report.values()):
        raise SystemExit(1)


if __name__ == "__main__":
    main()
