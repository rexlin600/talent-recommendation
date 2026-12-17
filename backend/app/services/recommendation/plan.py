"""Compile immutable per-job templates for the bounded parallel retrieval engine.

The plan stores neither talent ids nor raw ES/Milvus expressions. Template
selection and field paths are controlled by the server.
"""

from __future__ import annotations

import re

from sqlalchemy import or_, select

from app.common.fact_definitions import DEFINITIONS_DIGEST, definition
from app.common.util.work_pattern_util import (
    is_simple_travel_condition,
    work_acceptance_options,
)
from app.dao.job.scoring import latest
from app.dao.knowledge.fact_references import unavailable_requirements
from app.models.knowledge.kb_school import kb_school
from app.services.job.portrait.condition_rules import (
    EXPERIENCE_KINDS,
    SKILL_KINDS,
    sections,
)
from app.services.job.portrait.declarations import is_private_condition_text
from app.services.job.portrait.rules import school_tiers
from app.services.job.portrait.scoring import digest, identity, score_policy

VERSION = "parallel-4.1"
ROUTES = ("A1", "A2", "B1", "B2", "C1", "C2", "D1", "D2")
ROUTE_NAMES = (
    "同行业同岗位",
    "同行业近似岗位",
    "同岗或同职能",
    "工作内容匹配",
    "业务场景匹配",
    "标准技能匹配",
    "原文补漏",
    "经历语义补漏",
)
GROUPS = {"A": "行业与岗位", "B": "职能与职责", "C": "场景与技能", "D": "补充召回"}
# Route quotas never borrow from a baseline or expand into unbounded pagination.
BUDGET = {
    "base": 100,
    "extra": 30,
    "extra_per_route": 100,
    "max_extra_requests": 32,
    "max_semantic_queries": 6,
    "max_depth": 400,
    "timeout_ms": 2000,
}
ACTION = re.compile(
    r"搭建|建设|开发|开拓|设计|维护|负责|管理|实施|销售|运营|研发|生产|诊断|操作|驾驶|交付|指导|执行|拓展|服务|采购|培训|分析|编写|审核|优化|策划|接待|推广|落地|实施|运维|测试|挖掘|开发|招聘|投放|组织|施工|验收|推进|完成|参与|跟进|主导|拓客"
)
_NO_QUERY = re.compile(
    r"^(?:不限|其他|熟练|优秀|良好|相关经验|有经验|优先|工作经验|任意|无|具备|工作|经验|要求|符合|岗位|加分项)$|^(?:排除|不招|不接受|禁止|无需|无须|不要|不得|谢绝|拒绝)"
)
_NEGATIVE = re.compile(r"不接受|不考虑|不可|无需|无须|排除|不得|拒绝|禁止|不招|不具备")
_FACT_ONLY = re.compile(
    r"驾驶证|驾照|持证|证书|愿意|意愿|接受出差|学历|毕业院校|985|211|在校|应届"
)


def phrases(values, limit=12):
    words = []
    for value in values:
        if not isinstance(value, str):
            continue
        text = re.sub(
            r"^(?:优先考虑|要求|必须|需具备|具有)|(?:者?优先|加分)$",
            "",
            value.strip("，。 、\n"),
        )
        if (
            1 < len(text) <= 192
            and text not in words
            and not _NO_QUERY.search(text)
            and not is_private_condition_text(text)
        ):
            words.append(text)
        if len(words) == limit:
            break
    return words


def _school_sets(connection, rows):
    tiers = {
        tier
        for row in rows
        if row.get("enabled") and (row.get("use_recall") or row.get("use_rank"))
        for term in (row.get("rule") or {}).get("terms") or [row]
        if term["kind"] == "school_tier"
        for tier in school_tiers(term["label"])
        if tier in ("985", "211")
    }
    if not tiers:
        return {}
    s = kb_school.c
    result = {tier: [] for tier in tiers}
    for row in connection.execute(
        select(s.id, s.is_985, s.is_211)
        .where(
            s.state == 1,
            s.is_deleted == 0,
            or_(*(s["is_" + tier] == 1 for tier in tiers)),
        )
        .order_by(s.id)
    ).mappings():
        for tier in tiers:
            if row["is_" + tier] == 1:
                result[tier].append(row["id"])
    return result


def snapshot(connection, header, rows):
    """Read the policy and directory members in the same snapshot as the job."""
    previous = latest(connection, header["job_id"])
    unavailable = unavailable_requirements(connection, rows)
    policy = score_policy(rows, previous)
    pending = any(r.get("migration_pending") for r in rows)
    if previous and (
        previous["portrait_token"] != header["portrait_token"]
        or previous["facts_token"] != header["facts_token"]
    ):
        policy["state"] = "pending"
    return {
        "score_policy": policy,
        "policy_version": policy["version"],
        "policy_digest": policy["policy_digest"],
        "condition_version": policy["condition_digest"],
        "policy_state": "migration" if pending else policy["state"],
        "rules_version": policy["rules_version"],
        "recall_version": VERSION,
        "condition_context": {
            "school_groups": _school_sets(connection, rows),
            **({"unavailable": unavailable} if unavailable else {}),
            "definitions": DEFINITIONS_DIGEST,
        },
    }


def _predicate(term, groups):
    """A strict allowlist for values that can participate in B1/B2."""
    kind = term["kind"]
    code = term.get("concept_code") or term.get("concept_ref")
    if kind == "school_tier":
        codes = school_tiers(term["label"])
        ids = sorted({i for c in codes for i in groups.get(c, ())})
        if ids and all(tier in groups for tier in codes):
            return {
                "path": "educations",
                "key": "school_id",
                "values": ids,
                "tiers": list(codes),
            }
    if kind == "major" and code:
        return {
            "path": "educations",
            "key": "major_concept_code",
            "values": [str(code)],
        }
    if kind == "certificate" and term.get("certificate_id"):
        return {
            "path": "credentials",
            "key": "certificate_id",
            "values": [int(term["certificate_id"])],
        }
    if kind == "work_schedule" and is_simple_travel_condition(term["label"]):
        options = work_acceptance_options(term["label"])
        if options and len(options[1]) == 1 and (options[1][0] or {}).get("travel"):
            return {
                "path": "job_intents",
                "key": "travel_acceptance",
                "values": [True],
                "days": options[1][0].get("travel_days"),
            }
    return None


def _existing(spec):
    key = spec.get("part")
    path = {
        "school_id": ("educations", "school_id"),
        "major_code": ("educations", "major_concept_code"),
        "certificate_id": ("credentials", "certificate_id"),
        "valid_until": ("credentials", "valid_until"),
        "accepted": ("job_intents", "travel_acceptance"),
        "max_days": ("job_intents", "max_travel_days_per_month"),
    }.get(key)
    if not path:
        return None
    values = spec.get("values") or []
    if key in {"school_id", "certificate_id"}:
        values = [int(v) for v in values if str(v).isdigit() and 0 < int(v) < 2**63]
    if key == "accepted":
        values = [s == "true" for s in values if s in {"true", "false"}]
    return {
        "path": path[0],
        "key": path[1],
        "values": values,
        **{
            k: spec[k]
            for k in ("minimum", "maximum", "on_or_after")
            if spec.get(k) is not None
        },
    }


def _spec_predicate(spec):
    rule = definition(spec.get("fact_code"), spec.get("part"))
    if not rule:
        return None
    if rule.operator == "evidence" and rule.part == "activity":
        # Free descriptions are not interchangeable as exact facts.
        return None
    return {
        "path": "match_scopes",
        "existing": _existing(spec),
        "code": rule.code,
        "part": rule.part,
        "version": rule.version,
        "operator": rule.operator,
        "unit": rule.unit,
        "values": spec.get("values") or [],
        "minimum": spec.get("minimum"),
        "maximum": spec.get("maximum"),
        "on_or_after": spec.get("on_or_after"),
    }


def compile_condition(row, groups, approved, unavailable=()):
    spec = row.get("rule_spec") or {}
    rule = row.get("rule") or {}
    terms = rule.get("terms") or [row]
    kind = row["kind"]
    enabled = bool(row.get("enabled", True))
    predicates = (
        [_spec_predicate(spec)]
        if spec.get("fact_code")
        else [_predicate(term, groups) for term in terms]
    )
    filters = [v for v in predicates if v]
    sources = sections(row)
    label = row["label"]
    words = phrases(spec.get("phrases") or [term["label"] for term in terms])
    words = phrases([*words, *[w for f in filters for w in f.get("tiers", [])]])
    sentence = spec.get("experience_query") or (
        label if kind in EXPERIENCE_KINDS else ""
    )
    semantic = (
        sentence
        if 4 <= len(sentence) <= 192
        and ACTION.search(sentence)
        and set(sources) & {"work", "project"}
        and not (
            _NEGATIVE.search(sentence)
            or _FACT_ONLY.search(sentence)
            or is_private_condition_text(sentence)
        )
        else None
    )
    skills = sorted(
        {
            str(t.get("concept_ref") or t.get("concept_code"))
            for t in terms
            if t["kind"] in SKILL_KINDS
        }
        & approved
    )
    routes = []
    reason = None
    inactive = str(row["id"]) in unavailable
    if not enabled:
        reason = "条件已停用"
    elif inactive:
        reason = "目录词条已停用，请重新绑定，当前不单独检索或给分"
    elif row.get("use_gate"):
        reason = "随各路执行资格过滤"
    elif (
        not row.get("use_recall")
        or row.get("use") in {"review", "opportunity"}
        or _NEGATIVE.search(label)
    ):
        reason = "仅核实或提示，不单独查人"
    else:
        if filters:
            routes.extend(["B1", "B2"])
        if kind == "industry" and row.get("concept_code"):
            routes.extend(["A1", "A2"])
        if kind in {"role", "function"} and words:
            routes.append("B1")
        if kind in {"business_domain", "client_sector"} and words:
            routes.append("C1")
        if skills:
            routes.append("C2")
        if words:
            routes.append("D1")
        if semantic:
            routes.append("D2")
        if not routes:
            reason = "无可用正向依据，仅候选内核实"
    return {
        "requirement_id": str(row["id"]),
        "semantic_digest": identity(row)[0],
        "tier": row["tier"],
        "kind": kind,
        "label": label,
        "use_rank": enabled and bool(row.get("use_rank")) and not row.get("use_gate"),
        "use_gate": enabled and bool(row.get("use_gate")),
        "enabled": enabled,
        "operator": rule.get("operator") or "all",
        "same_record": bool(
            rule.get("same_experience")
            or spec.get("same_record")
            or rule.get("operator") == "all"
            and {t["kind"] for t in terms} == {"major", "school_tier"}
        ),
        "predicates": filters,
        **({"reference_inactive": True} if inactive else {}),
        "fully_structured": len(terms) == len(filters) and bool(filters),
        "fact_code": spec.get("fact_code") or row.get("facet_code"),
        "basis": row.get("basis"),
        "experience_group": row.get("experience_group"),
        "scoped_years": bool(
            kind in EXPERIENCE_KINDS
            and (row.get("unit") in ("month", "year") or row.get("recency_months"))
        ),
        "terms": [
            {
                "label": t["label"],
                "kind": t["kind"],
                "code": t.get("concept_code") or t.get("concept_ref"),
            }
            for t in terms
        ],
        "recall_allowed": enabled and bool(routes),
        "sections": sources,
        "phrases": words,
        "semantic_query": semantic,
        "skills": skills,
        "evidence_requirement": spec.get("evidence_requirement"),
        "routes": list(dict.fromkeys(routes)),
        "concept_code": row.get("concept_code"),
        "reason": reason,
    }


def extend_schedule(doc, rows, schedule):
    if doc.get("recall_version") != VERSION:
        return schedule
    ctx = doc["condition_context"]
    groups = ctx.get("school_groups") or {}
    approved = set(doc.get("skill_refs", ()))
    payload = {
        **schedule,
        "version": VERSION,
        "budget": BUDGET.copy(),
        "definitions": ctx["definitions"],
        "school_digest": digest(groups),
        "condition_routes": [
            compile_condition(row, groups, approved, ctx.get("unavailable", ()))
            for row in rows
        ],
        "baseline": _baseline(doc, rows),
    }
    payload["plan_digest"] = binding(doc, payload)
    return payload


def binding(doc, plan):
    # A change of points invalidates ranking, never the recall/decision baseline.
    keys = (
        "job_id",
        "portrait_token",
        "facts_token",
        "condition_version",
        "recall_version",
        "header",
        "requirements",
        "expansions",
        "duties",
        "title",
        "basic",
        "portrait",
        "query_tokens",
        "input_hash",
        "skill_refs",
        "business_refs",
        "practice_refs",
        "skill_hint_refs",
        "condition_context",
    )
    return digest(
        [
            {k: doc.get(k) for k in keys},
            {k: v for k, v in plan.items() if k != "plan_digest"},
        ]
    )


def valid_plan(doc):
    plan = doc.get("execution_plan") or {}
    policy = doc.get("score_policy") or {}
    return bool(
        doc.get("ready")
        and doc.get("recall_version") == VERSION
        and plan.get("version") == VERSION
        and plan.get("definitions") == DEFINITIONS_DIGEST
        and plan.get("budget") == BUDGET
        and doc.get("policy_state") == "active"
        and policy.get("version") == doc.get("policy_version")
        and policy.get("condition_digest") == doc.get("condition_version")
        and policy.get("policy_digest")
        == doc.get("policy_digest")
        == digest(
            [
                policy.get(k)
                for k in (
                    "rules_version",
                    "condition_digest",
                    "mode",
                    "state",
                    "match_points",
                    "items",
                )
            ]
        )
        and plan.get("plan_digest") == binding(doc, plan)
    )


def criteria(doc):
    """Only target work addresses imply an either-source workplace match.

    An explicitly named current/desired location, or a grouped any/all predicate,
    must preserve its original source, unlike legacy windows.
    """
    from app.services.job.portrait.rules import (
        hard_dimension,
        published_hard_requirement,
    )
    from app.services.job.portrait.workplace import workplace_choice
    from app.services.job.search.documents import decode_job
    from app.services.recommendation.job_fit import portrait_criteria

    header, rows, expansions = decode_job(doc)
    required, addresses = [], []
    for row in rows:
        if not row.get("enabled", True) or not row.get("use_gate"):
            continue
        if not hard_dimension(row) or not published_hard_requirement(row):
            raise ValueError("岗位准入要求尚未完成用途确认。")
        if (
            hard_dimension(row) == "city"
            and not row.get("rule")
            and any(
                e.get("source_table") == "job_work_address"
                and e.get("field") == "work_city"
                for e in row.get("evidence", ())
            )
            and not row.get("adjustment")
        ):
            addresses.append(row)
        else:
            required.append(row)
    if addresses:
        required.append(workplace_choice(addresses))
    compiled = list(
        portrait_criteria(
            required, expansions, enforce_published_hard=True, keep_city_sources=True
        )
    )
    if not all(rule.required for rule in compiled) or {
        x.requirement_id for x in compiled
    } != {str(row["id"]) for row in required}:
        raise ValueError("无法完整校验本岗位硬性条件。")
    return header, compiled


def _baseline(doc, rows):
    """Freeze approved affirmative sources. Do not use the portrait's mixed codes blindly."""
    from app.common.util.search_document import Redactor
    from app.services.recommendation.occupational_index import query_tokens
    from app.services.recommendation.relevance import job_title_terms

    header = doc.get("header") or {}
    basic = doc.get("basic") or {}
    target = header.get("occupational_target") or {}
    scrub = Redactor([doc.get("company"), header.get("company_name")]).scrub
    muted = set()
    retired = set((doc.get("condition_context") or {}).get("unavailable", ()))
    for row in rows:
        if (
            str(row.get("id")) in retired
            or not row.get("enabled", True)
            or not row.get("use_recall")
            and row.get("basis") != "inferred"
        ):
            for item in (row.get("rule") or {}).get("terms") or [row]:
                muted.add(item["label"])

    def allowed(value):
        return isinstance(value, str) and not any(w in value for w in muted if w)

    def usable(group):
        return [
            i
            for i in target.get(group, [])
            if i.get("label")
            and allowed(i["label"])
            and (i.get("evidence") or {}).get("source_table")
            not in {"job_qualification", "job_portrait_requirement"}
        ]

    def values(data):
        return sorted({str(item) for item in data if item})

    title = (doc.get("title") or header.get("title") or "").strip()
    positions = usable("positions")
    names = phrases(
        [
            title,
            *[
                i["label"]
                for i in positions
                if (i.get("evidence") or {}).get("field") == "title"
            ],
        ]
    )
    codes = values(
        [
            basic.get("title_concept_code"),
            header.get("title_concept_code"),
            *[i.get("concept_code") for i in positions],
            *header.get("position_equivalent_codes", []),
        ]
    )
    industry = values(
        [
            basic.get("industry_concept_code"),
            header.get("industry_concept_code"),
            *[
                i.get("concept_code")
                for i in usable("industries")
                if (i.get("evidence") or {}).get("source_table") in {"job_basic", "job"}
                and (i.get("evidence") or {}).get("field")
                in {"industry_name", "industry_concept_code", "industry"}
            ],
        ]
    )
    duties = [i.get("text") for i in doc.get("duties", ())]
    duties.extend(i.get("label") for i in usable("work_content"))
    duties = phrases([scrub(w) for w in duties if allowed(w)], 24)
    actions = phrases([*duties, *job_title_terms(title)], 24)
    functions = usable("functions")
    business = usable("business")
    hints = [
        h
        for h in doc.get("kb_evidence", ())
        if str(h.get("source_field", "")).startswith(("job_duty", "job_basic"))
        and allowed(h.get("label"))
    ]
    hints_by_kind = {h["ref"]: h for h in hints}
    # Recompute base tokens without supplemental criteria. A title-only job
    # still has a bounded title/role path if the occupational index is empty.
    safe_target = {
        k: usable(k)
        for k in ("positions", "industries", "work_content", "functions", "business")
    }
    tokens = query_tokens({**header, "occupational_target": safe_target}, []) or {}
    return {
        "titles": names,
        "roles": codes,
        "nearby": values([*codes, *header.get("position_family_codes", [])]),
        "aliases": phrases(
            [
                i["label"]
                for i in positions
                if i.get("concept_code") in codes and i["label"] not in names
            ]
        ),
        "industries": industry,
        "function_codes": values(i.get("concept_code") for i in functions),
        "functions": phrases([i["label"] for i in functions]),
        "work_tokens": values(tokens.get("work_content", ())),
        "duties": duties,
        "actions": actions,
        "business_codes": values(i.get("concept_code") for i in business),
        "business": phrases(
            [
                *[i["label"] for i in business],
                *[
                    h["label"]
                    for h in hints
                    if h["kind"] in {"product", "channel", "client_sector", "business"}
                ],
            ]
        ),
        "skills": values(k for k in doc.get("skill_refs", ()) if k in hints_by_kind),
        "business_refs": values(
            k for k in doc.get("business_refs", ()) if k in hints_by_kind
        ),
        "practice_refs": values(
            k for k in doc.get("practice_refs", ()) if k in hints_by_kind
        ),
        "terms": phrases([*names, *actions, *[h["label"] for h in hints]], 32),
    }
