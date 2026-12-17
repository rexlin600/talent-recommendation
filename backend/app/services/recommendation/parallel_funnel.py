"""Pure full-batch ordering and set arithmetic. Never sum group populations."""

from collections import Counter, defaultdict
from fractions import Fraction

from app.schemas.recommendation.workspace import RecommendationFunnel
from app.services.recommendation.decision import GRADE_LABELS, RATES
from app.services.recommendation.plan import GROUPS, ROUTE_NAMES, ROUTES

DISPLAY_LIMIT = 500
PASSED = ("confirmed", "allowed_unknown")


def points(policy, assessment):
    if assessment["grade"] not in RATES:
        raise ValueError("岗位判断未通过")
    items = assessment["items"]
    if len(items) != len(policy["items"]) or items.keys() != {
        p["requirement_id"] for p in policy["items"]
    }:
        raise ValueError("必须核实全部生效计分条件")
    totals = {"preferred": 0, "tag": 0}
    for rule in policy["items"]:
        if items[rule["requirement_id"]]["state"] == "supported":
            totals[rule["tier"]] += rule["points"]
    percentage = RATES[assessment["grade"]]
    hundredths = policy["match_points"] * percentage + 100 * sum(totals.values())
    return hundredths, percentage, totals["preferred"], totals["tag"]


def score_detail(policy, assessment, qualification):
    total, rate, preferred, bonus = points(policy, assessment)
    grade = assessment["grade"]
    items = []
    for rule in policy["items"]:
        verdict = assessment["items"][rule["requirement_id"]]
        items.append(
            {
                **verdict,
                **{k: rule[k] for k in ("requirement_id", "tier", "label")},
                "maximum": rule["points"],
                "earned": rule["points"] if verdict["state"] == "supported" else 0,
            }
        )
    return {
        "grade": grade,
        "label": GRADE_LABELS[grade],
        "percent": rate,
        "match_maximum": policy["match_points"],
        "match_earned": policy["match_points"] * rate / 100,
        "preferred_earned": preferred,
        "bonus_earned": bonus,
        "total": total / 100,
        "qualification": qualification,
        "items": items,
        "evidence_refs": assessment["evidence_refs"],
    }


def order(people, policy):
    def sort_key(owner):
        p = people[owner]
        total, rate, preferred, _ = points(policy, p["decision"])
        rrf = sum(Fraction(1, 20 + rank) for rank in p["ranks"].values())
        return (-total, -rate, -preferred, -rrf, int(owner))

    return sorted(
        (
            i
            for i, p in people.items()
            if p["qualification"] in PASSED
            and (p.get("decision") or {}).get("grade") in RATES
        ),
        key=sort_key,
    )


def _status(requests):
    status = {q["status"] for q in requests}
    if "failed" in status:
        return "partial" if "completed" in status else "failed"
    return "completed" if "completed" in status else "skipped"


def aggregate(batch, doc, *, excluded=()):
    """Re-run after pure weight or feedback changes, including the tail beyond 500."""
    people = {i: p for i, p in batch["people"].items() if i not in excluded}
    ordered = order(people, doc["score_policy"])
    final = set(ordered[:DISPLAY_LIMIT])
    requests = batch["requests"]
    lanes = defaultdict(set)
    by_query = defaultdict(set)
    base, extra = defaultdict(set), defaultdict(set)
    for owner, p in people.items():
        for hit in p["hits"]:
            route = hit["route_id"]
            lanes[route].add(owner)
            by_query[hit["query_id"]].add(owner)
            (extra if hit["requirement_ids"] else base)[route].add(owner)
    global_base = set().union(*base.values())
    comparison = None
    if not any(
        q["kind"] == "base" and q["status"] == "completed" for q in requests
    ) or any(
        q["kind"] == "base"
        and (q["status"] == "failed" or q["reason"] == "未启用 Milvus 语义召回")
        for q in requests
    ):
        comparison = "基础请求未完整执行，不能比较补充查询新增"
    if any(q["kind"] == "condition" and q["status"] == "failed" for q in requests):
        comparison = "补充查询未完整执行，不报告整体新增"
    if not comparison and not any(
        q["kind"] == "condition" and q["status"] == "completed" for q in requests
    ):
        comparison = "本批没有已执行的补充查询"
    diagnoses = defaultdict(set)
    for owner, p in people.items():
        diagnoses[p["qualification"]].add(owner)
        if p["qualification"] in PASSED:
            grade = (p.get("decision") or {}).get("grade")
            diagnoses[
                "decision_pass"
                if grade in RATES
                else "insufficient_core"
                if grade == "insufficient"
                else grade or p.get("error", "unfinished")
            ].add(owner)
    all_people = set(people)
    reasons = list(batch.get("warnings", []))
    for q in requests:
        if q["status"] == "failed":
            reasons.append(f"{q['route_id']} · {q['reason']}")
    if diagnoses["failed"]:
        reasons.append(f"{len(diagnoses['failed'])} 人判断失败，未参与排序")
    if diagnoses["unfinished"]:
        reasons.append(f"{len(diagnoses['unfinished'])} 人本批尚未完成判断")
    reasons = list(dict.fromkeys(reasons))

    def slice_of(key, name, ids):
        selected = set().union(*(lanes[i] for i in ids))
        others = set().union(*(lanes[i] for i in ROUTES if i not in ids))
        bases = set().union(*(base[i] for i in ids))
        extras = set().union(*(extra[i] for i in ids))
        subset = [q for q in requests if q["route_id"] in ids]
        status = _status(subset)
        if status == "completed" and (
            selected & (diagnoses["failed"] | diagnoses["unfinished"])
            or (key == "all" and reasons)
        ):
            status = "partial"
        summary = "、".join(
            dict.fromkeys(
                q["reason"]
                for q in subset
                if q["reason"] and (q["status"] == "failed" or status == "skipped")
            )
        )
        overlap = (
            selected & others
            if key != "all"
            else {i for i in selected if len(people[i]["ranks"]) > 1}
        )
        counts = {
            k: len(selected & diagnoses[k])
            for k in (
                "confirmed",
                "allowed_unknown",
                "insufficient",
                "invalid",
                "conflict",
                "decision_pass",
                "failed",
                "unfinished",
            )
        }
        comparable = not comparison and status not in {"failed", "skipped"}
        return {
            "id": key,
            "name": name,
            "status": status,
            "reason": summary or None,
            "hits": sum(len(lanes[i]) for i in ids),
            "distinct": len(selected),
            "overlaps": len(overlap),
            "exclusive": len(selected - overlap),
            **counts,
            "qualified": counts["confirmed"] + counts["allowed_unknown"],
            "mismatch": len(selected & diagnoses["no_match"]),
            "missing_core": len(selected & diagnoses["insufficient_core"]),
            "recommended": len(selected & final),
            "base_count": len(bases),
            "extra_count": len(extras),
            "added_count": len(extras - bases) if comparable else None,
            "global_added": len(extras - global_base) if comparable else None,
            "final_added": len((extras - global_base) & final) if comparable else None,
        }

    overall = slice_of("all", "合并去重", ROUTES)
    groups = [
        slice_of(key, name, [i for i in ROUTES if i.startswith(key)])
        for key, name in GROUPS.items()
    ]
    slices = [
        slice_of(key, name, [key])
        for key, name in zip(ROUTES, ROUTE_NAMES, strict=True)
    ]
    conditions = []
    for rule in doc["execution_plan"]["condition_routes"]:
        if not rule["enabled"] or rule["use_gate"]:
            continue
        key = rule["requirement_id"]
        queries = [q for q in requests if key in q["requirement_ids"]]
        if not (queries or rule["use_rank"]):
            continue
        for request in queries or [None]:
            row = {
                "requirement_id": key,
                "label": rule["label"],
                "status": "skipped",
                "reason": rule.get("reason"),
            }
            if request:
                row.update(
                    {
                        k: request[k]
                        for k in ("query_id", "route_id", "status", "reason")
                    }
                )
            if request and request["status"] == "completed":
                hit = by_query[request["query_id"]]
                row.update(hits=len(hit), overlap=len(hit & global_base))
                if not comparison:
                    row.update(
                        added_count=len(hit - base[request["route_id"]]),
                        global_added=len(hit - global_base),
                        final_added=len((hit - global_base) & final),
                    )
            else:
                hit = all_people if not request else set()
            if rule["use_rank"] and (not request or request["status"] == "completed"):
                result = Counter(
                    (people[i].get("decision") or {})
                    .get("items", {})
                    .get(key, {})
                    .get("state")
                    for i in hit
                )
                row.update(supported=result["supported"], unknown=result["unknown"])
            conditions.append(row)
    d2 = [q for q in requests if q["route_id"] == "D2" and q["status"] != "skipped"]
    d2ok = sum(q["status"] == "completed" for q in d2)
    vector_status = (
        "skipped"
        if not d2
        else "unavailable"
        if not d2ok
        else "partial"
        if d2ok < len(d2)
        else "ok"
        if lanes["D2"]
        else "empty"
    )
    coverage = batch.get("coverage")
    # The original fields remain decodable for saved windows. The new UI reads
    # the explicitly versioned slices and never infers a new route from a zero.
    funnel = RecommendationFunnel(
        funnel_version="parallel-4",
        overall=overall,
        groups=groups,
        routes=slices,
        condition_queries=conditions,
        requests=requests,
        coverage=coverage,
        comparison_reason=comparison,
        partial_reasons=reasons,
        base_count=(coverage or {}).get("scope", len(people)),
        hard_pass_count=overall["qualified"],
        candidate_count=len(people),
        fallback_count=0,
        qualified_count=len(ordered),
        position_count=len(lanes["B1"]),
        industry_count=len(lanes["A1"] | lanes["A2"]),
        work_count=len(lanes["B2"]),
        lexical_count=len(lanes["D1"]),
        skill_count=len(lanes["C2"]),
        vector_count=len(lanes["D2"]),
        business_count=len(lanes["C1"]),
        vector_backend="milvus" if d2 else "off",
        vector_status=vector_status,
        vector_queries=len(d2),
        vector_succeeded=d2ok,
        scored_count=len(ordered),
        checked_count=len(people),
        hard_rejected=len(people) - overall["qualified"],
        reused_count=batch.get("reused", 0),
        elapsed_ms=batch.get("elapsed_ms", 0),
        pre_channels={i: len(lanes[i]) for i in ROUTES},
        eligible_channels={row["id"]: row["qualified"] for row in slices},
        exclusive_channels={row["id"]: row["exclusive"] for row in slices},
    )
    return ordered, funnel
