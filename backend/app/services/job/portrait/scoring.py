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

RULES_VERSION = "evidence-4"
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


def _definition(row, n):
    semantic, key = identity(row)
    return {
        "requirement_id": str(row["id"]),
        "label": row["label"],
        "tier": row["tier"],
        "semantic_digest": semantic,
        "logical_key": key,
        "sort_order": row.get("sort_order", n),
        **(
            {"source": row["source"], "check": row.get("check")}
            if row["tier"] == "core"
            else {}
        ),
    }


def _bind(items, prior):
    # First prefer exact bindings, then permit a bijective re-key on equivalent sources.
    def pairs(entries):
        return Counter((i["logical_key"], i["requirement_id"]) for i in entries)

    if pairs(items) == pairs(prior):
        old = {(i["logical_key"], i["requirement_id"]): i for i in prior}
        return {
            i["requirement_id"]: old[i["logical_key"], i["requirement_id"]]
            for i in items
        }
    keys = Counter(i["logical_key"] for i in items)
    if len(keys) == len(items) and keys == Counter(i["logical_key"] for i in prior):
        old = {i["logical_key"]: i for i in prior}
        return {i["requirement_id"]: old[i["logical_key"]] for i in items}
    return None


def _distinct(rows, duties):
    """Imported duty echoes are evidence for that duty, never a second bonus."""
    from app.services.job.portrait.duties import normalized

    texts = {normalized(r["label"]) for r in duties}
    for row in scoring_rows(rows):
        if normalized(row["label"]) in texts:
            continue
        if (
            row["kind"] == "responsibility_scope"
            and any(
                p.get("source_table") in {"job_duty", "job_work_content"}
                for p in row.get("evidence", ())
            )
            and duties
        ):
            continue
        yield row


def score_policy(
    rows,
    previous=None,
    *,
    duties=(),
    assignments=None,
    checks=None,
    match_points=None,
    version=None,
):
    from app.services.job.portrait.duties import core_rows, normalized
    from app.services.job.portrait.work_actions import primary_checks

    duties = list(duties)
    core = list(core_rows(duties))
    soft = list(_distinct(rows, core))
    eligible = [*core, *soft]
    items = [_definition(row, n) for n, row in enumerate(eligible, 1)]
    by_tier = [[i for i in items if i["tier"] == t] for t in ("core", *TIERS)]
    title = (duties[0].get("job_title") if duties else None) or ""
    for key in primary_checks(by_tier[0], title):
        key["check"] = {**key["check"], "key_group": 1}
    split = _divide(100, [70, 20 if by_tier[1] else 0, 10 if by_tier[2] else 0])
    points = {}
    for group, total in zip(by_tier, split, strict=True):
        active = [i for i in group if i["tier"] != "core" or i.get("check")]
        points.update(
            {
                i["requirement_id"]: p
                for i, p in zip(active, _divide(total, [1] * len(active)), strict=True)
            }
        )
    if version is None:
        version = previous["policy_version"] if previous else 0
    mode = "default"
    pending = None
    if previous and previous["policy_mode"] == "custom":
        mode = "custom"
        prior = _bind(items, previous["items"])
        if (
            prior is None
            or previous["state"] != "active"
            or previous.get("rules_version") != RULES_VERSION
        ):
            pending = "职责、条件或判定规则已变化，请重新确认逐项分值和关键组。"
        # A rules upgrade requires confirmation. Preserve a still-bound
        # custom draft, including intentionally removed default alternatives.
        if prior is not None and previous["state"] == "active":
            for item in items:
                key = item["requirement_id"]
                points[key] = prior[key]["points"]
                if item["tier"] == "core":
                    item["check"] = prior[key].get("check")
    if assignments is not None:
        mode, pending, points = "custom", None, assignments
        expected = {i["requirement_id"] for i in items}
        if (
            set(points) != expected
            or sum(points.values()) != 100
            or any(type(v) is not int or v < 0 for v in points.values())
        ):
            raise ValueError("分值条目必须一一对应当前画像，非负整数合计 100 分。")
        if not set(checks or {}) <= {i["requirement_id"] for i in by_tier[0]}:
            raise ValueError("只能修改本岗核心职责的判据。")
        for item in by_tier[0]:
            item["check"] = (checks or {}).get(item["requirement_id"], item["check"])
    for item in items:
        item["points"] = points.get(item["requirement_id"], 0)
    totals = [sum(i["points"] for i in group) for group in by_tier]
    keys = [i for i in by_tier[0] if (i["check"] or {}).get("key_group")]
    if not totals[0] or not all(i["points"] for i in keys):
        pending = "请为可举证的核心职责分配分值，选为重点的职责须有正分。"
    elif any(i["points"] and not i["check"] for i in by_tier[0]):
        pending = "请为有分值的核心职责设置可核实的动作和对象。"
    elif assignments is not None and totals[0] != match_points:
        pending = "岗位匹配度必须与核心职责小计一致。"
    labels = [normalized(i["label"]) for i in items if i["points"]]
    if len(labels) != len(set(labels)):
        pending = "同一工作要求只能计分一次，请合并重复条件。"
    if pending and assignments is not None:
        raise ValueError(pending)
    state = "pending" if pending else "active"
    conditions = digest(
        [
            sorted(identity(row) for row in rows if row.get("enabled", True)),
            sorted((i["logical_key"], digest(i["check"])) for i in by_tier[0]),
        ]
    )
    return {
        "version": version,
        "mode": mode,
        "state": state,
        "pending_reason": pending,
        "match_points": totals[0],
        "preferred_points": totals[1],
        "bonus_points": totals[2],
        "items": items,
        "rules_version": RULES_VERSION,
        "condition_digest": conditions,
        "policy_digest": digest(
            [RULES_VERSION, conditions, mode, state, totals[0], items]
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
