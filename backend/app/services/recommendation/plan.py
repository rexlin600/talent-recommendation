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
from app.dao.job.scoring import duty_lines, latest
from app.dao.knowledge.fact_references import unavailable_requirements
from app.models.knowledge.kb_school import kb_school
from app.services.job.portrait.condition_rules import (
    EXPERIENCE_KINDS,
    SKILL_KINDS,
    sections,
)
from app.services.job.portrait.declarations import is_private_condition_text
from app.services.job.portrait.duties import ACTION, prefill
from app.services.job.portrait.rules import school_tiers
from app.services.job.portrait.scoring import (
    RULES_VERSION,
    digest,
    identity,
    score_policy,
)

VERSION = "rules-7.0"
ROUTES = ("A1", "A2", "B2", "C2", "D1", "D2")
ROUTE_NAMES = (
    "同行业同岗位",
    "同行业近似岗位",
    "工作内容与场景",
    "标准技能匹配",
    "附加条件补漏",
    "经历语义补漏",
)
GROUPS = {"A": "行业与岗位", "B": "工作与技能", "D": "附加与语义"}
ROUTE_GROUP = {
    r: g
    for g, routes in zip(GROUPS, (ROUTES[:2], ROUTES[2:4], ROUTES[4:]), strict=True)
    for r in routes
}
WINDOW_SIZE = 200
BUDGET = {
    "base": 200,
    "max_extra_requests": 8,
    "max_semantic_queries": 2,
    "max_depth": 400,
    "timeout_ms": 2000,
}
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
    from app.services.recommendation.kb_projection import catalog, title_hint

    previous = latest(connection, header["job_id"])
    unavailable = unavailable_requirements(connection, rows)
    policy = score_policy(
        rows, previous, duties=duty_lines(connection, header["job_id"], rows)
    )
    pending = any(r.get("migration_pending") for r in rows)
    if previous and (
        previous["portrait_token"] != header["portrait_token"]
        or previous["facts_token"] != header["facts_token"]
    ):
        policy["state"] = "pending"
    role_hint = None
    if not header.get("title_concept_code") and header.get("title"):
        role_hint = title_hint(
            lambda kind: catalog(connection, kind),
            header["title"],
            header.get("work_city"),
        )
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
            **({"position_hint": role_hint} if role_hint else {}),
            **({"unavailable": unavailable} if unavailable else {}),
            "definitions": DEFINITIONS_DIGEST,
        },
    }


def _predicate(term, groups):
    """A strict allowlist for values that can participate in D1."""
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


def _literal_experience(row, sources):
    """A single confirmed work requirement can be checked literally in one event."""
    if (
        row["kind"]
        not in {"experience", "responsibility_scope", "business_domain", "project"}
        or row.get("rule")
        or row.get("rule_spec")
        or row.get("recency_months")
        or row.get("min_value") is not None
        or row.get("max_value") is not None
        or not set(sources) & {"work", "project"}
    ):
        return None
    label = re.sub(
        r"^(?:具备|有|具有)|(?:工作)?(?:经[历验])?(?:者?优先|加分)?$",
        "",
        row["label"].strip(),
    )
    if (
        not label
        or re.search(r"\d|及|或|和|与|、|[，,。]|证书|驾照|驾驶|出差", label)
        or _NEGATIVE.search(label)
    ):
        return None
    spec = prefill(label)
    if not spec or len(spec["actions"]) != 1:
        return None
    action = spec["actions"][0]
    if not action["objects"] or action["result"]:
        return None
    verb, subject = action["action"], action["objects"][0]
    if label not in (verb + subject, subject + verb):
        return None
    return {**spec, "sections": sources}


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
        if skills:
            routes.append("C2")
        if (words or filters) and not skills:
            routes.append("D1")
        if semantic and spec.get("experience_query"):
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
        **(
            {"check": check}
            if (check := _literal_experience(row, sources)) and not filters
            else {}
        ),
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


def _checks(doc, plan):
    checks = []
    critical = {}
    conditions = {r["requirement_id"]: r for r in plan["condition_routes"]}
    for item in (doc.get("score_policy") or {}).get("items", ()):
        key = item["requirement_id"]
        if item["tier"] != "core":
            if key in conditions:
                checks.append(conditions[key])
            continue
        spec = item.get("check") or {}
        group = spec.get("key_group")
        if group:
            critical.setdefault(str(group), []).append(key)
        checks.append(
            {
                "requirement_id": key,
                "semantic_digest": item["semantic_digest"],
                "kind": "responsibility_scope",
                "tier": "core",
                "label": item["label"],
                "sections": spec.get("sections", ["work", "project"]),
                "check": spec,
                "source": item["source"],
                "enabled": True,
                "use_rank": True,
                "predicates": [],
                "scoped_years": False,
            }
        )
    for cond in conditions.values():
        if cond["use_rank"] and cond not in checks:
            cond.update(
                use_rank=False,
                recall_allowed=False,
                routes=[],
                reason="该要求已归入核心职责，不重复计分或扩召",
            )
    plan.update(checks=checks, key_groups=critical)


def describe_condition_budget(rows, unavailable, policy):
    """Show the intended per-condition budget before the ES publication.

    Do not promise that a template will run. Final binding also needs usable
    work material and a current catalogue at publication time.
    """
    seen = {"D1": set(), "D2": set()}
    notices = []
    allocated = {i["requirement_id"] for i in (policy or {}).get("items", ())}
    limits = {"D1": BUDGET["max_extra_requests"], "D2": BUDGET["max_semantic_queries"]}
    for row in rows:
        if (
            not row.get("use_recall")
            or row.get("use_gate")
            or not row.get("enabled", True)
            or str(row["id"]) in unavailable
        ):
            continue
        approved = {
            str(t.get("concept_ref") or t.get("concept_code"))
            for t in (row.get("rule") or {}).get("terms") or [row]
            if t["kind"] in SKILL_KINDS
            and (t.get("concept_ref") or t.get("concept_code"))
        }
        item = compile_condition(row, {}, approved, unavailable)
        if policy and item["use_rank"] and item["requirement_id"] not in allocated:
            row.update(
                recall_methods=["仅核实"],
                coverage_status="同义要求已合并，不另查或重复计分",
            )
            continue
        methods = []
        excess = []
        for route in item["routes"]:
            if route == "C2":
                methods.append("C2 标准技能")
                continue
            identity_key = digest(
                item["semantic_query"]
                if route == "D2"
                else [
                    sorted(item["phrases"]),
                    sorted(item["sections"]),
                    item["predicates"],
                    item["semantic_query"],
                ]
            )
            keys = seen[route]
            if len(keys) >= limits[route] and identity_key not in keys:
                excess.append(route)
                continue
            keys.add(identity_key)
            if route == "D2":
                methods.append("D2 经历语义")
            else:
                if item["predicates"]:
                    methods.append("D1 结构化检索")
                if item["phrases"]:
                    methods.append("D1 指定章节原文")
        row["recall_methods"] = methods or ["仅核实"]
        if excess:
            text = "、".join(f"{r} 上限 {limits[r]} 条" for r in excess)
            detail = f"预计超过{text}，" + (
                "保留其他检索方式" if methods else "仅在已召回人员中核实"
            )
            notices.append(
                {
                    "kind": "scope",
                    "lines": [],
                    "message": f"“{row['label']}”{detail}。",
                    "requirement_id": str(row["id"]),
                }
            )
            row["coverage_status"] = detail
        else:
            row["coverage_status"] = item["reason"] or "按岗位依据和已采纳材料执行"
    return notices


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
        "route_groups": ROUTE_GROUP,
    }
    _checks(doc, payload)
    payload["baseline"] = _baseline(doc, rows)
    from app.common.util.search_document import position_key

    payload["baseline"]["aliases"] = [
        position_key(v) for v in payload["baseline"]["aliases"]
    ]
    payload["plan_digest"] = binding(doc, payload)
    return payload


def binding(doc, plan):
    # Changing points alone leaves retrieval and evidence checks intact.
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
        "occupation_basis",
        "position_keys",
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
        and policy.get("state") == "active"
        and policy.get("rules_version") == RULES_VERSION
        and isinstance(plan.get("key_groups"), dict)
        and any(i["tier"] == "core" and i.get("points") for i in policy["items"])
        and sum(i["points"] for i in policy["items"]) == 100
        and {c["requirement_id"] for c in plan["checks"]}
        == {i["requirement_id"] for i in policy["items"]}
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

    Multiple work areas form one automatic alternative. Explicit qualifications
    and user-edited groups must preserve their chosen source.
    """
    from app.services.job.portrait.rules import (
        hard_dimension,
        published_hard_requirement,
    )
    from app.services.job.portrait.workplace import address_only, workplace_choice
    from app.services.job.search.documents import decode_job
    from app.services.recommendation.job_fit import portrait_criteria

    header, rows, expansions = decode_job(doc)
    required, addresses = [], []
    for row in rows:
        if not row.get("enabled", True) or not row.get("use_gate"):
            continue
        if not hard_dimension(row) or not published_hard_requirement(row):
            raise ValueError("岗位准入要求尚未完成用途确认。")
        if address_only(row):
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
    from app.services.job.portrait.rules import compound_duty_source
    from app.services.recommendation.occupational_index import query_tokens

    header = doc.get("header") or {}
    basic = doc.get("basic") or {}
    target = header.get("occupational_target") or {}
    title = (doc.get("title") or header.get("title") or "").strip()
    scrub = Redactor([doc.get("company"), header.get("company_name")]).scrub
    muted = set()
    topics_only = set()
    retired = set((doc.get("condition_context") or {}).get("unavailable", ()))
    for row in rows:
        # A multi-role heading has no single comparable reference. Its
        # explicitly named alternatives are still independent A1/A2 inputs.
        split_heading = (
            row.get("kind") == "role"
            and row.get("label") == title
            and row.get("use") == "recall"
            and not row.get("adjustment")
            and len(doc.get("position_keys", ())) > 1
        )
        if (
            str(row.get("id")) in retired
            or not row.get("enabled", True)
            or not row.get("use_recall")
            and not split_heading
            and row.get("basis") != "inferred"
        ):
            if str(row.get("id")) not in retired and compound_duty_source(row):
                topics_only.add(row["label"])
                continue
            for item in (row.get("rule") or {}).get("terms") or [row]:
                muted.add(item["label"])

    def allowed(value, *, duty_topic=False):
        if not isinstance(value, str) or any(w in value for w in muted if w):
            return False
        return (duty_topic and value in topics_only) or not any(
            w in value for w in topics_only
        )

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

    positions = usable("positions")
    names = phrases(
        [
            title if allowed(title) else None,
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
    sources = {"industry_name": basic.get("industry_name"), "title": title}
    sources.update({f"duties.{n}": text for n, text in enumerate(duties)})
    # The compiler is the single authority for muting a clause. A new alias
    # or an inferred tag must not add a disabled requirement back to a query.
    topics = [
        t
        for t in doc.get("occupation_basis", ())
        if t["basis"] != "position_directory"
        and allowed(
            sources.get(t["field"]), duty_topic=t["field"].startswith("duties.")
        )
        and allowed(t["key"])
    ]
    sector_topics = [t for t in topics if t["kind"] == "industry"]
    declared = [
        t
        for t in sector_topics
        if t["field"] == "industry_name" and t["basis"] == "literal"
    ]
    if declared:
        sector_topics = declared
    role_topics = [t for t in topics if t["kind"] == "position"]
    topic_skills = values(t["code"] for t in topics if t["kind"] == "skill")[:24]
    clean_titles = [
        t for t in doc.get("position_keys", ()) if allowed(title) and allowed(t)
    ]
    duties.extend(i.get("label") for i in usable("work_content"))
    duties = phrases([scrub(w) for w in duties if allowed(w)], 24)
    checks = [
        i["check"]
        for i in (doc.get("score_policy") or {}).get("items", ())
        if i.get("check")
    ]
    key_actions = [
        a for check in checks if check["key_group"] for a in check["actions"]
    ]
    other_actions = [
        a for check in checks if not check["key_group"] for a in check["actions"]
    ]
    if not checks:
        other_actions = [
            a for text in duties if (spec := prefill(text)) for a in spec["actions"]
        ]
    actions = phrases(
        [
            word
            for a in key_actions + other_actions
            for word in [a["action"], *a["aliases"]]
        ],
        32,
    )
    approved_skills = {
        str(t.get("concept_ref") or t.get("concept_code"))
        for row in rows
        if row.get("enabled", True) and row.get("use_recall") and allowed(row["label"])
        for t in (row.get("rule") or {}).get("terms") or [row]
        if t["kind"] in SKILL_KINDS
    } & set(doc.get("skill_refs", ()))
    business = usable("business")
    hints = [
        h
        for h in doc.get("kb_evidence", ())
        if str(h.get("source_field", "")).startswith(("job_duty", "job_basic"))
        and allowed(h.get("label"))
    ]
    hints_by_kind = {h["ref"]: h for h in hints}
    # Only primary job sources supply occupational tokens.
    safe_target = {
        k: usable(k) for k in ("positions", "industries", "work_content", "business")
    }
    tokens = query_tokens({**header, "occupational_target": safe_target}, []) or {}
    # Merge approved alternatives once. A single code can never score twice.
    codes_by_group = []
    for row in rows:
        if not row.get("use_recall") or not row.get("enabled", True):
            continue
        rule = row.get("rule") or {}
        group = approved_skills & {
            str(t.get("concept_ref") or t.get("concept_code"))
            for t in rule.get("terms", ())
        }
        if group and rule.get("operator") == "any":
            for existing in list(codes_by_group):
                if group & existing:
                    group.update(existing)
                    codes_by_group.remove(existing)
            codes_by_group.append(group)
    all_skills = approved_skills | (
        set(doc.get("skill_refs", ())) & hints_by_kind.keys()
    )
    remaining = sorted((all_skills | set(topic_skills)).difference(*codes_by_group))
    from app.common.util.search_document import position_key

    return {
        "skill_groups": [
            *[sorted(g) for g in codes_by_group],
            *[[k] for k in remaining],
        ],
        "other_duties": [s["actions"] for s in checks if not s["key_group"]],
        "titles": list(dict.fromkeys([position_key(v) for v in names] + clean_titles)),
        "role_topics": values(t["code"] for t in role_topics),
        "role_keywords": values(t["key"] for t in role_topics),
        "duty_topics": values(t["key"] for t in topics if t["basis"] == "activity")[
            :24
        ],
        "sector_keywords": values(t["key"] for t in sector_topics),
        "sector_topics": values(t["code"] for t in sector_topics),
        "topic_skills": topic_skills,
        "roles": codes,
        "nearby": values(
            [
                *codes,
                *header.get("position_family_codes", []),
                (doc.get("condition_context") or {}).get("position_hint")
                if allowed(title)
                else None,
            ]
        ),
        "aliases": phrases(
            [
                i["label"]
                for i in positions
                if i.get("concept_code") in codes and i["label"] not in names
            ]
        ),
        "industries": industry,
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
        "skills": values(
            [
                *(k for k in doc.get("skill_refs", ()) if k in hints_by_kind),
                *approved_skills,
                *topic_skills,
            ]
        ),
        "key_actions": key_actions,
        "other_actions": other_actions,
        "business_refs": values(
            k for k in doc.get("business_refs", ()) if k in hints_by_kind
        ),
        "practice_refs": values(
            k for k in doc.get("practice_refs", ()) if k in hints_by_kind
        ),
        "terms": phrases([*names, *actions, *[h["label"] for h in hints]], 32),
    }
