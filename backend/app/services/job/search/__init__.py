"""A vacancy, its duties and typed requirements share one atomic ES edition."""

from decimal import Decimal
from itertools import batched

from app.common.util.search_document import (
    BOOL,
    DATE,
    KEY,
    LABEL,
    LONG,
    MONEY,
    NUMBER,
    STORED,
    TEXT,
    Redactor,
    nested,
    obj,
    semantic_state,
    text_key,
)
from app.services.job.portrait.declarations import is_private_condition_text
from app.services.job.portrait.occupational_target import _duties
from app.services.job.search.archive import load

_TERMS = nested(
    term_id=LONG,
    kind=KEY,
    facet_code=KEY,
    label=LABEL,
    concept_code=KEY,
    catalog=KEY,
    concept_ref=KEY,
    role_specializations=KEY,
    facet_name=KEY,
    min_months=NUMBER,
    max_months=NUMBER,
    certificate_id=LONG,
    min_value={"type": "double"},
    max_value={"type": "double"},
    min_proficiency_code=NUMBER,
    unit=KEY,
    recency_months=NUMBER,
    max_soft=BOOL,
)
_REQUIREMENT_FIELDS = {
    "requirement_id": LONG,
    "kind": KEY,
    "facet_code": KEY,
    "tier": KEY,
    "priority": NUMBER,
    "experience_group": KEY,
    "group_operator": KEY,
    "same_experience": BOOL,
    "label": LABEL,
    "enabled": BOOL,
    "use_recall": BOOL,
    "use_gate": BOOL,
    "use_rank": BOOL,
}
MAIN_PROPERTIES = {
    "basic": obj(
        employment_type=NUMBER,
        work_mode=NUMBER,
        expected_start_date=DATE,
        planned_headcount=LONG,
        open_headcount=LONG,
        urgency=NUMBER,
        recruitment_purpose=NUMBER,
        recruiting_started_on=DATE,
        recruiting_ends_on=DATE,
        industry_name=LABEL,
        industry_concept_code=KEY,
        title_concept_code=KEY,
        source_job_no=KEY,
    ),
    "addresses": nested(
        id=LONG,
        sort_order=NUMBER,
        work_city=LABEL,
        province_name=LABEL,
        city_name=LABEL,
        district_name=LABEL,
        province_code=KEY,
        city_code=KEY,
        district_code=KEY,
        location_text=TEXT,
        address_detail=TEXT,
    ),
    "compensation": obj(
        id=LONG,
        salary_min=MONEY,
        salary_max=MONEY,
        salary_currency=KEY,
        salary_period=NUMBER,
        salary_notes=TEXT,
        benefits=TEXT,
        benefit_notes=TEXT,
    ),
    "schedule": obj(
        id=LONG,
        schedule_text=TEXT,
        start_time=KEY,
        end_time=KEY,
        break_text=TEXT,
        rest_text=TEXT,
    ),
    "title": LABEL,
    "company": LABEL,
    "job_profile_id": LONG,
    "updated_at": DATE,
    "portrait": obj(
        target_positions=LABEL,
        target_position_codes=KEY,
        functions=LABEL,
        function_codes=KEY,
        industries=LABEL,
        industry_codes=KEY,
        business=LABEL,
        business_codes=KEY,
        summary=TEXT,
        strengths=STORED,
        risks=STORED,
        review_refs=STORED,
    ),
    "duties": nested(duty_id=KEY, text=TEXT, source_refs=STORED),
    "requirements": nested(
        **(_TERMS["properties"] | _REQUIREMENT_FIELDS),
        sort_order=NUMBER,
        dimension=KEY,
        use=KEY,
        talent_target=KEY,
        review_reason=TEXT,
        strength=KEY,
        value_ref=KEY,
        basis=KEY,
        terms=_TERMS,
        source_refs=STORED,
        adjustment=STORED,
    ),
    "archive_extras": STORED,
    "scope_id": KEY,
    "input_hash": KEY,
    "input_state": KEY,
}


def _term(row):
    result = {k: row[k] for k in _TERMS["properties"] if k in row}
    if result.get("term_id") is not None:
        result["term_id"] = int(result["term_id"])
    if "max_soft" in result:
        result["max_soft"] = bool(result["max_soft"])
    scale = {"year": 12, "month": 1}.get(row.get("unit"))
    if scale:
        for key in ("min", "max"):
            if (v := row.get(key + "_value")) is not None:
                months = Decimal(str(v)) * scale
                if months == months.to_integral_value() and 0 <= months < 2**31:
                    result[key + "_months"] = int(months)
    return result


def _reference(proof, title, duties):
    quote = proof.get("quote")
    if not quote:
        return proof
    ref = {k: v for k, v in proof.items() if k != "quote"}
    if quote == title:
        return ref | {"path": "title"}
    for duty in duties:
        if (start := duty["text"].find(quote)) >= 0:
            return ref | {
                "duty_id": duty["duty_id"],
                "start": start,
                "length": len(quote),
            }
    return proof


def _requirement(row, title, duties):
    rule = row.get("rule") or {}
    result = _term(row)
    for k in (
        "tier",
        "sort_order",
        "priority",
        "basis",
        "strength",
        "experience_group",
        "adjustment",
        "dimension",
        "use",
        "talent_target",
        "review_reason",
    ):
        if k in row:
            result[k] = row[k]
    for field in ("enabled", "use_recall", "use_gate", "use_rank"):
        result[field] = bool(row.get(field))
    result.update(
        requirement_id=int(row["id"]),
        group_operator=rule.get("operator"),
        same_experience=bool(rule.get("same_experience")),
        source_refs=[
            _reference(proof, title, duties) for proof in row.get("evidence") or ()
        ],
        terms=[_term(term) for term in rule.get("terms", ())],
    )
    if result.get("label") == title:
        result.pop("label", None)
        result["value_ref"] = "title"
    return result


def restore_requirement(row, title, duties):
    """Resolve the typed ES rule, restoring the exact quote and comparison units."""

    def restore(item):
        value = {k: v for k, v in item.items() if k not in ("min_months", "max_months")}
        if value.get("term_id") is not None:
            value["term_id"] = str(value["term_id"])
        return value

    result = restore(row)
    result["id"] = result.pop("requirement_id")
    if result.pop("value_ref", None) == "title":
        result["label"] = title
    operator = result.pop("group_operator")
    same = result.pop("same_experience")
    terms = result.pop("terms")
    result["rule"] = (
        {
            "operator": operator,
            "same_experience": same,
            "terms": [restore(t) for t in terms],
        }
        if operator
        else None
    )
    result["evidence"] = []
    for ref in result.pop("source_refs"):
        proof = dict(ref)
        if proof.get("path") == "title":
            proof.pop("path")
            proof["quote"] = title
        elif "duty_id" in proof:
            text = duties[proof.pop("duty_id")]
            start = proof.pop("start")
            proof["quote"] = text[start : start + proof.pop("length")]
        result["evidence"].append(proof)
    return result


def _duties_by_source(archive, title, roles, scrub):
    entries = {}
    for chapter, table, field, summary in (
        ("duty", "job_duty", "responsibilities", "summary_text"),
        ("content", "job_work_content", "content_items", "content_summary"),
    ):
        row = archive.get(chapter) or {}
        lines = row.get(field)
        if not lines and row.get(summary):
            field, lines = summary, [row[summary]]
        for n, (line, raw) in enumerate(_duties(lines, title, roles)):
            text = scrub(raw)
            if not text or text == title or is_private_condition_text(text):
                continue
            key = text_key(text)
            duty_id = f"{chapter}/{table}/{row['id']}/{field}/{n}"
            entry = entries.setdefault(
                key, {"duty_id": duty_id, "text": text, "source_refs": []}
            )
            entry["source_refs"].append(
                {
                    "table": table,
                    "source_id": row["id"],
                    "fields": [field],
                    "line_no": line,
                    "ordinal": n,
                }
            )
    return list(entries.values())


def render(doc):
    scrub = Redactor([doc.get("company")]).scrub
    title = scrub(doc.get("title"))
    if is_private_condition_text(title):
        title = ""
    duties = [r["text"].rstrip("；。") for r in doc["duties"]]
    topics = {"行业": [], "业务": [], "相关经历": []}
    body = text_key(" ".join([title, *duties]))
    mapping = {
        "industry": "行业",
        "business_domain": "业务",
        "project": "相关经历",
        "experience": "相关经历",
        "responsibility_scope": "相关经历",
    }
    for row in doc["requirements"]:
        if not row["enabled"] or not row["use_recall"]:
            continue
        for term in row["terms"] or [row]:
            key = mapping.get(term["kind"])
            value = scrub(term.get("label"))
            if (
                not key
                or not value
                or is_private_condition_text(value)
                or text_key(value) in body
            ):
                continue
            if value not in topics[key]:
                topics[key].append(value)
    # A curated industry rule takes precedence over the base job label,
    # including a rule deliberately disabled for semantic retrieval.
    industry = scrub((doc.get("basic") or {}).get("industry_name"))
    if (
        industry
        and not is_private_condition_text(industry)
        and text_key(industry) not in body
        and not any(
            term.get("kind") == "industry"
            for requirement in doc["requirements"]
            for term in requirement["terms"] or [requirement]
        )
    ):
        topics["行业"].append(industry)
    if not duties and not topics["相关经历"]:
        return ""
    lines = [f"职位：{title}"] if title else []
    for label in ("行业", "业务", "职责", "相关经历"):
        items = duties if label == "职责" else topics[label]
        if items:
            lines.append(
                label + "：" + ("；" if label == "职责" else "、").join(items) + "。"
            )
    return "\n".join(lines)


def build(doc, archive):
    header = doc.get("header") or {}
    pub = archive.get("publication") or {}
    basic = archive.get("basic") or {}
    company = doc.get("company") or basic.get("company_name")
    employer = archive.get("employer") or {}
    aliases = [v for v in employer.get("aliases") or () if isinstance(v, str)]
    scrub = Redactor([company, *aliases]).scrub
    title = doc.get("title") or basic.get("title")
    conditions = doc.get("requirements") or archive.get("conditions") or []
    roles = {r["label"] for r in conditions if r["kind"] == "role"} | {title}
    duties = _duties_by_source(archive, title, roles, scrub)
    portrait = {}
    for dimension, codes, kind in (
        ("target_positions", "target_position_codes", "role"),
        ("functions", "function_codes", "function"),
        ("industries", "industry_codes", "industry"),
        ("business", "business_codes", "business_domain"),
    ):
        values = {}
        if kind == "industry" and basic.get("industry_name"):
            values[basic["industry_name"]] = basic.get("industry_concept_code")
        for item in (header.get("occupational_target") or {}).get(
            {"role": "positions"}.get(kind, dimension), ()
        ):
            if item.get("label") and item["label"] != title:
                values[item["label"]] = item.get("concept_code")
        for row in conditions:
            if row.get("enabled"):
                for term in (row.get("rule") or {}).get("terms") or [row]:
                    if term.get("kind") == kind and term.get("label") != title:
                        values[term["label"]] = term.get("concept_code")
        portrait[dimension] = list(values)
        portrait[codes] = list(dict.fromkeys(code for code in values.values() if code))
    extras = {
        k: archive[k] for k in ("interviews", "onboarding", "plans") if archive.get(k)
    }
    for chapter, names in (
        (
            "basic",
            (
                "position_coefficient",
                "performance_coefficient",
                "headcount_change_note",
            ),
        ),
        ("duty", ("work_context", "job_notes")),
        ("content", ("content_notes",)),
        ("qualification", ("qualification_notes",)),
    ):
        row = archive.get(chapter) or {}
        if metadata := {key: row[key] for key in names if row.get(key) is not None}:
            extras[chapter] = metadata
    if employer:
        extras["employer"] = {
            k: employer[k]
            for k in ("id", "industries", "main_business")
            if employer.get(k)
        }
    result = {
        "scope_id": f"job/{doc['job_id']}",
        "title": title,
        "company": company,
        "job_profile_id": header.get("job_profile_id") or pub.get("id"),
        "basic": {
            k: basic[k] for k in MAIN_PROPERTIES["basic"]["properties"] if k in basic
        },
        "portrait": portrait,
        "addresses": archive.get("addresses", []),
        "schedule": archive.get("schedule"),
        "compensation": archive.get("compensation"),
        "duties": duties,
        "requirements": [_requirement(row, title, duties) for row in conditions],
        "archive_extras": extras,
    }
    semantic_state(result, render(result), doc.get("ready", False))
    return result


def project_many(conn, docs):
    result = {}
    for batch in batched(docs, 100):
        materials = load(conn, {key: docs[key] for key in batch})
        result.update((key, build(docs[key], materials[key])) for key in batch)
    return result


def project(conn, doc):
    key = doc["job_id"]
    return project_many(conn, {key: doc})[key]
