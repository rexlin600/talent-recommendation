"""Score allocation and portrait binding, independent of persistence and search."""

import json
from collections import Counter
from decimal import Decimal
from hashlib import sha256
from unicodedata import normalize

from app.services.job.portrait.rules import (
    condition_metadata,
    hard_dimension,
    is_explicit_exclusion,
    selection_row,
)

RULES_VERSION = "points-1"
TIERS = ("preferred", "tag")


def digest(data):
    return sha256(
        json.dumps(
            data, ensure_ascii=False, sort_keys=True, separators=(",", ":"), default=str
        ).encode()
    ).hexdigest()


def _term(term):
    fields = (
        "kind",
        "label",
        "facet_code",
        "catalog",
        "concept_code",
        "certificate_id",
        "unit",
        "min_value",
        "max_value",
        "max_soft",
        "recency_months",
        "min_proficiency_code",
    )
    result = {key: term.get(key) for key in fields}
    result["label"] = normalize("NFKC", result["label"] or "").strip()
    for key in ("min_value", "max_value"):
        if result[key] is not None:
            result[key] = format(Decimal(str(result[key])).normalize(), "f")
    result["max_soft"] = bool(result["max_soft"])
    return result


def identity(row):
    group = row.get("rule") or {}
    meaning = digest(
        {
            **_term(row),
            "tier": row["tier"],
            "basis": row.get("basis"),
            "operator": group.get("operator"),
            "terms": sorted(digest(_term(term)) for term in group.get("terms", ())),
            "same": bool(group.get("same_experience")),
            "experience_group": row.get("experience_group"),
            "uses": [bool(row.get(k)) for k in ("use_gate", "use_rank", "use_recall")],
            "rule_spec": row.get("rule_spec"),
        }
    )
    sources = sorted(
        digest(
            [
                p.get("source_table"),
                str(p.get("source_id")),
                p.get("field"),
                p.get("quote"),
            ]
        )
        for p in row.get("evidence", ())
    )
    return meaning, digest([meaning, sources])


def _divide(total, weights):
    """Largest remainders, preserving the declared order on ties."""
    if not weights:
        return []
    base = sum(weights)
    result = [total * w // base for w in weights]
    order = sorted(range(len(weights)), key=lambda i: -(total * weights[i] % base))
    for i in order[: total - sum(result)]:
        result[i] += 1
    return result


def scoring_rows(rows):
    return [
        row
        for row in rows
        if row.get("enabled", True)
        and row.get("tier") in TIERS
        and row.get("use_rank")
        and row.get("use") not in {"review", "opportunity"}
        and not row.get("use_gate")
    ]


def score_policy(
    rows, previous=None, *, assignments=None, match_points=None, version=None
):
    eligible = scoring_rows(rows)
    by_tier = [[r for r in eligible if r["tier"] == tier] for tier in TIERS]
    split = _divide(100, [70, 20 if by_tier[0] else 0, 10 if by_tier[1] else 0])
    defaults = {
        str(r["id"]): points
        for group, total in zip(by_tier, split[1:], strict=True)
        for r, points in zip(group, _divide(total, [1] * len(group)), strict=True)
    }
    items = []
    for i, row in enumerate(eligible, 1):
        semantic, key = identity(row)
        items.append(
            {
                "requirement_id": str(row["id"]),
                "label": row["label"],
                "tier": row["tier"],
                "semantic_digest": semantic,
                "logical_key": key,
                "sort_order": row.get("sort_order", i),
            }
        )
    if version is None:
        version = previous["policy_version"] if previous else 0
    state = "active"
    if assignments is not None:
        if (
            set(assignments) != set(defaults)
            or match_points is None
            or match_points + sum(assignments.values()) != 100
        ):
            raise ValueError(
                "分值条目必须一一对应当前画像可计分的条件，合计为 100 分。"
            )
        mode, values = "custom", assignments
    elif previous and previous["policy_mode"] == "custom":
        mode = "custom"
        before = previous["items"]
        match_points = previous["match_points"]
        old = {item["requirement_id"]: item["points"] for item in before}
        key_pairs = lambda entries: Counter(
            (i["logical_key"], i["requirement_id"]) for i in entries
        )
        if key_pairs(items) == key_pairs(before):
            state = previous["state"]
            values = old
        elif (
            previous["state"] == "active"
            and len({x["logical_key"] for x in items}) == len(items)
            and Counter(x["logical_key"] for x in items)
            == Counter(x["logical_key"] for x in before)
        ):
            bound = {i["logical_key"]: i["points"] for i in before}
            values = {i["requirement_id"]: bound[i["logical_key"]] for i in items}
        else:
            # Never assign old points to a different statement by display position.
            state, values, match_points = "pending", defaults, split[0]
    else:
        mode, values, match_points = "default", defaults, split[0]
    for item in items:
        item["points"] = values[item["requirement_id"]]
    totals = [sum(i["points"] for i in items if i["tier"] == tier) for tier in TIERS]
    conditions = digest(
        sorted(identity(row) for row in rows if row.get("enabled", True))
    )
    return {
        "version": version,
        "mode": mode,
        "state": state,
        "match_points": match_points,
        "preferred_points": totals[0],
        "bonus_points": totals[1],
        "items": items,
        "rules_version": RULES_VERSION,
        "condition_digest": conditions,
        "policy_digest": digest(
            [RULES_VERSION, conditions, mode, state, match_points, items]
        ),
    }


def migration_review(rows, token):
    changes = []
    for row in rows:
        if (
            not row.get("enabled", True)
            or not (row.get("use_gate") or row["tier"] in {"hard", "required"})
            or hard_dimension(row)
        ):
            continue
        selected = selection_row(row | {"tier": "hard"})
        terms = (row.get("rule") or {}).get("terms", ())
        mixed = any(hard_dimension(term) for term in terms)
        review = (
            mixed
            or is_explicit_exclusion(row)
            or condition_metadata(selected)["use"] == "review"
        )
        changes.append(
            {
                "requirement_id": str(row["id"]),
                "label": row["label"],
                "previous_tier": row["tier"],
                "proposed_use": "review" if review else "preferred",
                "reason": "保留组合和原始证据，需人工核实，不自动拆分或计分。"
                if review
                else "超出五类资格范围，确认后按优先条件逐项核实。",
            }
        )
    if changes:
        return {"digest": digest([token, changes]), "changes": changes}
    return None
