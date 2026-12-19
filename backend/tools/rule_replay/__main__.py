"""Offline data replay. Print aggregate counts only. Vector runs require local weights."""

from __future__ import annotations

import json
import re
from argparse import ArgumentParser
from collections import Counter
from datetime import datetime
from hashlib import sha256
from pathlib import Path
from time import perf_counter

from app.services.recommendation import decision, parallel_funnel, parallel_search
from app.services.recommendation.parallel_verification import Verifier
from app.services.recommendation.plan import ROUTES, WINDOW_SIZE, criteria, valid_plan
from tools.rule_replay.catalog import employer_codes
from tools.rule_replay.embedding import Encoder
from tools.rule_replay.projection import talent, vacancy, vocabulary
from tools.rule_replay.sandbox import sandbox
from tools.rule_replay.source import (
    RESUMES,
    SEED,
    jobs,
    local_only,
    profiles,
    sample,
    vision,
)


def verify(verifier, plan, document):
    entry = {"document": document}
    items = verifier.verify(entry)
    state = entry["qualification"]
    verdict = decision.decide(plan, items) if state in parallel_funnel.PASSED else None
    return state, verdict


def census(doc, people, as_of):
    """Exhaustive rule comparison is a diagnostic. This is NOT recruiter ground truth."""
    h, g = criteria(doc)
    checker = Verifier(doc, h, g, as_of)
    reference = {}
    for key, person in people.items():
        reference[key] = verify(checker, doc["execution_plan"], person)
    return reference


def measure(store, idx, doc, reference, encoder):
    stored = store.get(store.jobs, idx)
    if not valid_plan(stored) or stored["proof_key"] != doc["proof_key"]:
        raise RuntimeError("岗位查询与发布版本不符")
    tick = perf_counter()
    with parallel_search.snapshot(store) as (pit, _):
        h, g, people, queries, coverage = parallel_search.recall(
            store, stored, pit, set(), "offline", encode=encoder
        )
    read_ms = round((perf_counter() - tick) * 1000)
    verifier = Verifier(stored, h, g, store.today)
    plan = stored["execution_plan"]
    for key, entry in people.items():
        state, verdict = verify(verifier, plan, entry.pop("document"))
        if (state, verdict) != reference[key]:
            raise RuntimeError("召回回读判定与内存原始投影不一致")
        entry["qualification"] = state
        if verdict:
            entry["decision"] = verdict
    batch = {
        "people": people,
        "requests": [q.report() for q in queries],
        "coverage": coverage,
        "warnings": [],
    }
    if missing := sum(
        any(
            item["material"] != "complete"
            for item in entry.get("decision", {}).get("items", {}).values()
        )
        for entry in people.values()
    ):
        batch["warnings"].append(
            f"{missing} 人部分来源缺失或截断，仅计已核实的完整条目"
        )
    order, funnel = parallel_funnel.aggregate(batch, stored)
    elapsed = round((perf_counter() - tick) * 1000)
    seats = order[:WINDOW_SIZE]
    scores = []
    for key in seats:
        result = people[key]["decision"]
        detail = parallel_funnel.score_detail(
            stored["score_policy"], result, people[key]["qualification"]
        )
        if detail["total"] != sum(i["earned"] for i in detail["items"]) or any(
            i["earned"] and not i["evidence_refs"] for i in detail["items"]
        ):
            raise RuntimeError("分值或证据不一致")
        scores.append(detail["total"])
    if (
        len(seats) != funnel.overall.recommended
        or len(set(seats)) != len(seats)
        or len(people) != funnel.overall.distinct
        or scores != sorted(scores, reverse=True)
        or any(s > 100 or s < 0 for s in scores)
    ):
        raise RuntimeError("去重人数、分值或正式窗口异常")
    if any(q.status == "failed" for q in queries):
        raise RuntimeError("存在召回失败，不能作为完整验证")
    selected = {lane.id: lane.distinct for lane in funnel.routes}
    if set(selected) != set(ROUTES) or any(n > 200 for n in selected.values()):
        raise RuntimeError("召回路或路内限额不符")
    all_eligible = {
        i for i, (_, v) in reference.items() if v and v["status"] == "eligible"
    }
    qualified = {
        i for i, (gate, _) in reference.items() if gate in parallel_funnel.PASSED
    }
    if set(order) != qualified.intersection(people):
        raise RuntimeError("资格通过与计分名单不一致")
    all_counts = Counter(v["status"] if v else k for k, v in reference.values())
    statuses = Counter(k for k, _ in reference.values())
    overall = funnel.overall
    semantic = {i for i, p in people.items() if "D2" in p["ranks"]}
    keys = {key for v in plan["key_groups"].values() for key in v}
    checked = [v for _, v in reference.values() if v]
    item_summary = {
        bucket: dict(
            Counter(
                item["state"]
                for result in checked
                for key, item in result["items"].items()
                if key in group
            )
        )
        for bucket, group in [
            ("key", keys),
            ("other", {row["requirement_id"] for row in plan["checks"]} - keys),
        ]
    }
    report = {
        "item_results": item_summary,
        "route_counts": selected,
        "route_status": {r.id: r.status for r in funnel.routes},
        "requests": len(queries),
        "partial": bool(funnel.partial_reasons),
        "truncated": sum(bool(q.truncated) for q in queries),
        "candidates": len(people),
        "qualified": overall.qualified,
        "scored": overall.verified,
        "single_core": overall.single_core,
        "zero_score": overall.zero_score,
        "qualified_outside_recall": len(qualified - set(order)),
        "positive_outside_recall": sum(
            parallel_funnel.points(stored["score_policy"], reference[i][1])[0] > 0
            for i in qualified - set(order)
        ),
        "unknown_gate": overall.allowed_unknown,
        "review": overall.missing_core,
        "incomplete": overall.incomplete,
        "mismatch": overall.mismatch,
        "excluded": overall.conflict,
        "gate_missing": overall.insufficient,
        "seats": len(seats),
        "reserve": overall.reserve,
        "score_range": [min(scores), max(scores)] if scores else None,
        "all_profiles_by_result": dict(all_counts),
        "all_profiles_by_gate": dict(statuses),
        "eligible_outside_recall": len(all_eligible - set(order)),
        "recall_ms": read_ms,
        "with_verification_ms": elapsed,
    }
    return report, semantic, seats


def material_paths(source, fill_valid):
    # Preserve the entire original draw and append the next files in the same
    # hash order. HTML is the largest stratum. Never select on matching results.
    jd_paths, jd_population = sample(
        source / "职位JD", {"xlsx": 40 if fill_valid else 10}
    )
    limits = RESUMES | {"html": RESUMES["html"] + 100} if fill_valid else RESUMES
    paths, population = sample(source / "简历", limits)
    initial, extra = [], []
    html = 0
    for path in paths:
        is_html = path.suffix.lower() == ".html"
        html += is_html
        (extra if is_html and html > RESUMES["html"] else initial).append(path)
    return jd_paths, initial + extra, jd_population | population


def _assessment(state, verdict):
    return (
        state,
        verdict["status"] if verdict else None,
        {
            key: (item["state"], item["material"])
            for key, item in verdict["items"].items()
        }
        if verdict
        else {},
    )


def _key_evidence(plan, events, counters):
    """Diagnose missing coverage before admission. A clue never earns points."""
    from app.services.recommendation.evidence_rules import _contains_action, _term

    clues = set()
    for item in plan["checks"]:
        rule = item.get("check") or {}
        if not rule.get("key_group"):
            continue
        for clause in rule["actions"]:
            verbs = [_term(v) for v in [clause["action"], *clause["aliases"]]]
            for _, event, p, text in events:
                if p["section"] not in item["sections"] or not any(
                    v in _term(text) for v in verbs
                ):
                    continue
                clues.add("action_mentioned")
                if not _contains_action(text, clause):
                    continue
                clues.add("action_with_target")
                if event["actor"] == "self" and event["polarity"] == "positive":
                    clues.add("positive_self")
    counters.update(clues)


def _original(
    profile, owner, complete, catalog, checkers, approved, as_of, diagnostics
):
    # Raw occupational text is checked only in memory. Only counts and labels
    # survive this call, never the original documents or their excerpts.
    from app.services.recommendation.evidence_rules import EventChecks

    source = talent(owner, profile, complete, (lambda value: value, catalog), as_of)
    events = EventChecks(source, as_of.date()).events
    for i, doc in approved.items():
        _key_evidence(doc["execution_plan"], events, diagnostics[i])
    return {
        i: _assessment(*verify(checker, approved[i]["execution_plan"], source))
        for i, checker in checkers.items()
    }


def _comparison(expected, observed):
    differences = Counter()
    outcomes = Counter()
    for key, (state, decision_status, items) in expected.items():
        after, verdict, checks = _assessment(*observed[key])
        outcomes[decision_status or state] += 1
        differences["pairs"] += 1
        differences["changed_gate"] += state != after
        differences["changed_outcome"] += (decision_status or state) != (
            verdict or after
        )
        if items and checks:
            differences["compared_items"] += len(items)
            differences["changed_item"] += sum(
                test != checks[k] for k, test in items.items()
            )
            differences["supported_original_only"] += sum(
                test[0] == "supported" and checks[k][0] != "supported"
                for k, test in items.items()
            )
            differences["supported_masked_only"] += sum(
                test[0] != "supported" and checks[k][0] == "supported"
                for k, test in items.items()
            )
    return dict(outcomes=dict(outcomes), **differences)


def _duty_coverage(doc, evaluations):
    """Measure non-key support without changing the selected key group or awarding points."""
    items = {
        item["requirement_id"]
        for item in doc["score_policy"]["items"]
        if item["tier"] == "core" and item["points"] > 0
    }
    keys = {
        key for group in doc["execution_plan"]["key_groups"].values() for key in group
    }
    states, key_states = Counter(), Counter()
    reviewed = any_core = any_key = only_other = 0
    for _, outcome, findings in evaluations.values():
        if outcome is None:
            continue
        reviewed += 1
        supported = set()
        for key in items:
            state, material = findings[key]
            category = state if material == "complete" else "incomplete"
            states[category] += 1
            if key in keys:
                key_states[category] += 1
            if category == "supported":
                supported.add(key)
        any_core += bool(supported)
        any_key += bool(supported & keys)
        only_other += bool(supported and not supported & keys)
    return {
        "positive_point_core_items": len(items),
        "critical_items": len(keys),
        "admitted_pairs": reviewed,
        "pairs_with_core_support": any_core,
        "pairs_with_key_support": any_key,
        "pairs_with_nonkey_support_only": only_other,
        "core_states": dict(states),
        "key_states": dict(key_states),
    }


def evaluate(source, encoder, as_of, reader, indexes, fill_valid=False):
    jd_paths, resume_paths, population = material_paths(source, fill_valid)
    manifest = sha256()
    approved = {}
    suspended = []
    inputs = Counter()
    for idx, p, t in jobs(jd_paths):
        manifest.update(sha256(jd_paths[idx - 1].read_bytes()).digest())
        doc = vacancy(idx, p, t)
        declared = p.snapshot["parsed_json"]["evidence"].get("industry_name", ())
        inputs["industry_declared"] += bool(declared)
        inputs["industry_contains_separator"] += any(
            re.search(r"[,，/、—＞>-]", r.get("value") or r["quote"])
            for r in declared or ()
        )
        inputs["industry_coded"] += bool(
            doc["execution_plan"].get("baseline", {}).get("industries")
        )
        inputs["published_core_items"] += sum(
            i["tier"] == "core" and i["points"] > 0
            for i in doc["score_policy"]["items"]
        )
        if valid_plan(doc):
            approved[idx] = doc
        else:
            suspended.append(idx)
        if len(approved) == 10:
            break
    vocab = vocabulary(approved.values())
    stats = Counter()
    pool = {}
    checks = {
        i: Verifier(doc, *criteria(doc), as_of.date()) for i, doc in approved.items()
    }
    expected = {i: {} for i in approved}
    diagnostics = {i: Counter() for i in approved}
    for owner, profile, ok in profiles(resume_paths, reader, stats):
        originals = _original(
            profile, owner, ok, vocab[1], checks, approved, as_of, diagnostics
        )
        for i, snapshot in originals.items():
            expected[i][owner] = snapshot
        d = talent(owner, profile, ok, vocab, as_of)
        pool[owner] = d
        for name in (
            "education_level",
            "work_months",
            "gender_code",
            "birth_year",
            "current_city_code",
        ):
            stats[name] += d.get(name) is not None
        stats["expected_city_known"] += any(
            row.get("city_code") for row in d.get("job_intents", ())
        )
        employers = [
            employer_codes(row.company_name) for row in profile.work if row.company_name
        ]
        stats["with_employer_name"] += bool(employers)
        stats["with_unique_directory_employer"] += any(v is not None for v in employers)
        stats["with_directory_industry"] += any(employers)
        stats["with_work_industry_declaration"] += any(
            row.industry_name for row in profile.work
        )
        stats["employer_industry_known"] += "industry" in d["coverage_keys"]
        stats["passages"] += len(d["evidence_passages"])
        stats["events"] += sum(len(e.get("events", ())) for e in d["experiences"])
        stats["vectors"] += d["vector_count"]
        stats["with_vector"] += bool(d["vector_count"])
        if len(pool) == sum(RESUMES.values()):
            break
    if fill_valid and (len(approved) != 10 or len(pool) != 1000):
        raise ValueError("补抽后仍未达到 10 个可执行岗位和 1000 份有效档案")
    refs = {i: census(doc, pool, as_of.date()) for i, doc in approved.items()}
    contrasts = {i: _comparison(expected[i], ref) for i, ref in refs.items()}
    for p in resume_paths[
        : sum(v for k, v in stats.items() if k.endswith(".attempted"))
    ]:
        manifest.update(sha256(p.read_bytes()).digest())
    results = {}
    baseline = {}
    for kind in indexes:
        observed = {}
        with sandbox(kind, approved, pool, encoder, as_of.date()) as (store, counts):
            for i, doc in approved.items():
                report, semantic, seats = measure(store, i, doc, refs[i], encoder)
                if kind == "FLAT":
                    baseline[i] = semantic, seats
                elif i in baseline:
                    previous, original = baseline[i]
                    report.update(
                        flat_overlap=len(previous & semantic),
                        flat_count=len(previous),
                        same_seats=seats == original,
                    )
                observed[i] = report
        results[kind] = {
            "vectors": counts,
            "indexes": store.replay_indexes,
            "jobs": observed,
        }
    return {
        "manifest_sha256": manifest.hexdigest(),
        "as_of": as_of.date().isoformat(),
        "seed": SEED.decode(),
        "population": population,
        "fill_valid": fill_valid,
        "chosen": {
            "xlsx": len(approved) + len(suspended),
            **{ext: stats[ext + ".attempted"] for ext in RESUMES},
        },
        "profiles": dict(stats),
        "key_clues_before_admission": diagnostics,
        "duties_after_admission": {
            i: _duty_coverage(doc, expected[i]) for i, doc in approved.items()
        },
        "job_inputs": dict(inputs),
        "pending_jobs": suspended,
        "scored_jobs": len(approved),
        "in_memory_comparison": contrasts,
        "exhaustive_pairs": sum(map(len, refs.values())),
        "model_sha256": encoder.model if encoder else None,
        "encoder": dict(encoder.stats) if encoder else {},
        "embeddings_sha256": encoder.fingerprint() if encoder else None,
        "runs": results,
    }


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--materials", type=Path, required=True)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--weights", type=Path)
    mode.add_argument(
        "--evidence-only",
        action="store_true",
        help="只在本机内存核实完整材料及脱敏投影，不连接检索服务或加载向量模型",
    )
    parser.add_argument("--as-of", type=datetime.fromisoformat, required=True)
    parser.add_argument("--local-ocr", action="store_true")
    parser.add_argument("--compare-indexes", action="store_true")
    parser.add_argument(
        "--fill-valid",
        action="store_true",
        help="固定样本后按原顺序补齐可执行的 10 岗、1000 份已解析档案",
    )
    args = parser.parse_args()
    kinds = ["FLAT", "HNSW", "IVF_FLAT"] if args.compare_indexes else ["FLAT"]
    if args.evidence_only:
        if args.compare_indexes:
            parser.error("--evidence-only 不能与 --compare-indexes 同用")
        kinds = []
    with local_only(), vision(args.local_ocr) as reader:
        report = evaluate(
            args.materials,
            Encoder(args.weights) if args.weights else None,
            args.as_of,
            reader,
            kinds,
            args.fill_valid,
        )
    print(json.dumps(report, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
