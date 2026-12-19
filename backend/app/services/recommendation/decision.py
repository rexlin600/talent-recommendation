"""Summarise duty evidence for scoring. Admission is a separate qualification check."""

DECISION_VERSION = "verified-items-6"


def _shared_actions(checks, findings):
    """Detect the same action on a nested object, independent of job weights."""
    seen = {}
    pairs = []
    for item in checks:
        key = item["requirement_id"]
        result = findings[key]
        span = result.get("_action_span")
        if not span:
            continue
        (ref,) = result["evidence_refs"]
        spec = item["check"]
        verb_start, verb_end, start, end = span
        signature = (
            ref["scope_key"],
            ref["source_ref"],
            ref["revision"],
            ref["passage_id"],
            ref["clause_start"],
            ref["clause_end"],
            verb_start,
            verb_end,
            spec.get("responsibility"),
            spec.get("min_months"),
            spec.get("recency_months"),
            spec["actions"][0].get("result"),
            tuple(spec.get("exclusions", ())),
        )
        previous = seen.setdefault(signature, [])
        for other, left, right in previous:
            if left <= start and end <= right or start <= left and right <= end:
                pairs.append([other, key])
        previous.append((key, start, end))
    return pairs


def decide(plan, findings):
    keys = plan["key_groups"]
    expected = {check["requirement_id"] for check in plan["checks"]}
    if set(findings) != expected or not expected:
        raise ValueError("计分项缺失")
    if not keys:
        # Jobs may opt out of highlighted groups. Use the ungrouped duties
        # only for the evidence summary and the drill-down.
        items = [
            rule["requirement_id"]
            for rule in plan["checks"]
            if rule.get("tier") == "core"
        ]
        if not items:
            raise ValueError("核心职责计分项缺失")
        keys = {"0": items}
    passed, gaps, review, technical = [], [], [], []
    proofs = []
    for group, members in keys.items():
        items = [findings[k] for k in members]
        supported = next(
            (
                f
                for f in items
                if f["state"] == "supported"
                and f["material"] == "complete"
                and f["evidence_refs"]
            ),
            None,
        )
        if supported:
            passed.append(group)
            proofs.extend(supported["evidence_refs"])
        elif all(f["state"] == "gap" and f["material"] == "complete" for f in items):
            gaps.append(group)
        elif any(f["material"] != "complete" for f in items):
            technical.append(group)
        else:
            review.append(group)
    if gaps:
        status, reason = "mismatch", "职责存在明确反证，请先核对对应经历"
    elif technical:
        status, reason = "incomplete", "职责材料缺件，仅计已有完整依据的条目"
    elif review:
        status, reason = "review", "部分职责待核实，尚无充分依据的条目不计分"
    else:
        status, reason = (
            "eligible",
            (
                f"{len(passed)} 组重点职责有依据"
                if plan["key_groups"]
                else "有已核实的核心职责"
            ),
        )
    shared = _shared_actions(plan["checks"], findings)
    return {
        "status": status,
        "reason": reason,
        "items": {
            key: {k: value for k, value in result.items() if k != "_action_span"}
            if "_action_span" in result
            else result
            for key, result in findings.items()
        },
        "shared_actions": shared,
        "evidence_refs": proofs[:8],
        "open_groups": [*gaps, *technical, *review],
    }
