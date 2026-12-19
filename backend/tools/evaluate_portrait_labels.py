"""Compare label sets on identical artifacts with independent, episode-level truth."""

import argparse
import json
import re
from collections import Counter
from pathlib import Path

from app.common.util.resume_text_util import resume_compact_key, resume_lookup_key

FAMILIES = ("business", "position", "skill")
RUNS = ("old", "chengling", "candidate")


def index(records):
    result = {}
    for row in records:
        digest = row["sha256"]
        if not re.fullmatch("[0-9a-f]{64}", digest) or digest in result:
            raise ValueError("必须提供不重复的原件 SHA-256")
        if not isinstance(row["labels"], list):
            raise TypeError("标签必须为数组")
        result[digest] = row
    return result


def _key(label):
    term = resume_lookup_key(label["term"])
    if label["family"] not in FAMILIES or not term or not label["episode"]:
        raise ValueError("无效的标签维度、原词或段号")
    return label["family"], label["episode"], term


def _truth(case):
    if case.get("adjudicated") is not True:
        raise ValueError("对标集必须经过独立人工裁决")
    aliases, gold = {}, {}
    for label in case["labels"]:
        key = _key(label)
        if key in gold or key[1] not in case["episodes"]:
            raise ValueError("人工真值重复或缺少经历")
        gold[key] = label
        for value in (label["term"], *label.get("aliases", ())):
            alias = _key(label | {"term": value})
            if aliases.setdefault(alias, key) != key:
                raise ValueError("同段同类的别名存在歧义")
    return gold, aliases


def _ratio(n, d):
    return n / d if d else None


def evaluate(truth, old, chengling, candidate):
    data = {
        key: index(rows)
        for key, rows in zip(RUNS, (old, chengling, candidate), strict=True)
    }
    cases = index(truth)
    if not cases or any(run.keys() != cases.keys() for run in data.values()):
        raise ValueError("四份清单的原件集合必须相同且非空")
    counts = {key: {family: Counter() for family in FAMILIES} for key in RUNS}
    total = Counter()
    for digest, case in cases.items():
        gold, aliases = _truth(case)
        episode_text = case["episodes"]
        run = data["candidate"][digest]
        work = case.get("work", {})
        for episode, body in work.items():
            if episode not in episode_text or not resume_compact_key(body):
                raise ValueError("工作正文必须绑定非空的原文段")
            total["work"] += 1
            observed = run.get("work", {}).get(episode, "")
            total["complete"] += resume_compact_key(body) in resume_compact_key(
                observed
            )
        for name, by_hash in data.items():
            seen = set()
            for item in by_hash[digest]["labels"]:
                literal = _key(item)
                key = aliases.get(literal, literal)
                family, episode, term = literal
                if key in seen:
                    continue
                seen.add(key)
                counts[name][family]["predicted"] += 1
                counts[name][family]["hit"] += key in gold
                if name != "candidate":
                    continue
                total["output"] += 1
                quote = (item.get("quote") or "").strip()
                if (
                    quote
                    and quote in episode_text.get(episode, "")
                    and (
                        term in resume_lookup_key(quote)
                        or quote in gold.get(key, {}).get("approvedQuotes", ())
                    )
                ):
                    total["grounded"] += 1
                if episode not in episode_text or (
                    key not in gold
                    and any(
                        (family, other, term) in aliases
                        for other in episode_text
                        if episode != other
                    )
                ):
                    total["misattributed"] += 1
            for key, label in gold.items():
                counts[name][key[0]]["expected"] += 1
                if name == "candidate" and label.get("critical") and key not in seen:
                    total["criticalMisses"] += 1

    failures = []
    if len(cases) < 100:
        failures.append("sample_size")
    metrics = {}
    for family in FAMILIES:
        rates = {}
        for name in RUNS:
            c = counts[name][family]
            rates[name] = {
                "expected": c["expected"],
                "predicted": c["predicted"],
                "hits": c["hit"],
                "precision": _ratio(c["hit"], c["predicted"]),
                "recall": _ratio(c["hit"], c["expected"]),
            }
        metrics[family] = rates
        for metric, minimum in (("precision", 0.95), ("recall", 0.90)):
            required = max(
                minimum, rates["old"][metric] or 0, rates["chengling"][metric] or 0
            )
            if (
                rates["candidate"][metric] is None
                or rates["candidate"][metric] < required
            ):
                failures.append(f"{family}.{metric}")
    quality = {
        "workCompleteness": _ratio(total["complete"], total["work"]),
        "evidenceRate": _ratio(total["grounded"], total["output"]),
        "wrongEpisodeRate": _ratio(total["misattributed"], total["output"]),
        "criticalMisses": total["criticalMisses"],
    }
    if (quality["workCompleteness"] or 0) < 0.99:
        failures.append("workCompleteness")
    if quality["evidenceRate"] != 1:
        failures.append("evidenceRate")
    if quality["wrongEpisodeRate"] is None or quality["wrongEpisodeRate"] > 0.01:
        failures.append("wrongEpisodeRate")
    if quality["criticalMisses"]:
        failures.append("criticalMisses")
    return {
        "samples": len(cases),
        "families": metrics,
        "quality": quality,
        "failures": failures,
        "passed": not failures,
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("truth", *RUNS):
        parser.add_argument("--" + name, type=Path, required=True)
    args = parser.parse_args()
    try:
        report = evaluate(
            **{
                name: [
                    json.loads(line)
                    for line in path.read_text(encoding="utf-8").splitlines()
                    if line.strip()
                ]
                for name, path in vars(args).items()
            }
        )
    except (KeyError, TypeError, ValueError, AttributeError) as exc:
        parser.error(f"输入格式或对照集合无效 ({type(exc).__name__})")
    print(json.dumps(report, ensure_ascii=False, indent=2))
    return 0 if report["passed"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
