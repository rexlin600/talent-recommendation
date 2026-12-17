"""Project ES evidence and independent hard requirements into Milvus."""

import re
from hashlib import sha256

from app.common.util.region_util import city_scope_code
from app.core.vector import VectorError
from app.core.vector.schema import MAX_REGIONS, MAX_SOURCE_BYTES
from app.services.job.search.content import passage as job_passage
from app.services.job.search.documents import decode_job
from app.services.recommendation.es_gates import (
    GATE_VERSION,
    basic_bounds,
    city_groups,
    demographic_bound,
)
from app.services.recommendation.rules import recommendation_criteria
from app.services.talent.search.content import passage as talent_passage


def _codes(codes):
    # ES may include province ancestors, districts, or both city and district.
    # Deduplicate at city precision before applying the array capacity limit.
    cities = {int(city) for code in codes if (city := city_scope_code(code))}
    return sorted(cities) if len(cities) <= MAX_REGIONS else []


def job_conditions(doc):
    header, rules, expansions = decode_job(
        {"header": {}, "requirements": [], "expansions": [], **doc}
    )
    from app.services.recommendation.plan import VERSION
    from app.services.recommendation.plan import criteria as plan_criteria

    if doc.get("recall_version") == VERSION:
        _, criteria = plan_criteria(doc)
    else:
        criteria = recommendation_criteria(rules, expansions=expansions, header=header)
    groups = [
        a for a, b in city_groups(criteria) if a == b and all(map(city_scope_code, a))
    ]
    genders = set()
    fields = {
        "min_age": None,
        "max_age": None,
        "gender_code": None,
        "min_education_level": None,
        "min_work_months": None,
        "max_work_months": None,
        "city_codes": _codes(groups[0]) if len(groups) == 1 else [],
    }
    for rule in criteria:
        if not rule.required:
            continue
        if req := demographic_bound(rule):
            if req.gender in ("男", "女"):
                genders.add(1 if req.gender == "男" else 2)
            for key, bound in (("min_age", max), ("max_age", min)):
                if (age := getattr(req, key)) is not None:
                    fields[key] = (
                        age if fields[key] is None else bound(fields[key], age)
                    )
        for field, op, value in basic_bounds(rule):
            key = ("min_" if op == "lt" else "max_") + field
            if fields[key] is None:
                fields[key] = value
            else:
                fields[key] = (max if op == "lt" else min)(fields[key], value)
    if len(genders) == 1:
        fields["gender_code"] = genders.pop()
    return fields


def talent_conditions(doc):
    current, expected = [], []
    if doc.get("gate_version") == GATE_VERSION:
        current = _codes(doc.get("gate_regions") or ())
        expected = _codes(doc.get("gate_intent_regions") or ())
    # ES only publishes these bounds for valid, non-future dates.
    birth = doc.get("born_from") and doc.get("born_to")
    return {
        "gender_code": doc.get("gender_code"),
        "birth_year": doc.get("birth_year") if birth else None,
        "birth_month": doc.get("birth_month") if birth else None,
        "education_level": doc.get("education_level"),
        "work_months": doc.get("work_months"),
        "ongoing_confirmed_ym": doc.get("ongoing_confirmed_ym"),
        "current_city_codes": current,
        "expected_city_codes": expected,
        "city_complete": bool(
            current and expected and doc.get("gate_city_complete") is True
        ),
    }


def experience_source(unit):
    kind = unit["kind"]
    match = re.fullmatch(
        r"([0-9]+)/resume_(work|project)_experience/([0-9]+)", unit["scope_id"]
    )
    if not match or match[2] != kind:
        raise VectorError("Invalid experience source")
    return {
        "scope_type": kind,
        "resume_id": int(match[1]),
        "experience_id": int(match[3]),
    }


def vector_inputs(domain, doc):
    """Reproduce text and verify its source against the same published ES edition."""
    for unit in [doc] if domain == "job" else doc.get("experiences", ()):
        if unit["input_state"] != "eligible":
            continue
        if not isinstance(unit.get("source_content"), str):
            raise VectorError("Invalid published source text")
        if domain == "job":
            if unit["scope_id"] != f"job/{doc['job_id']}":
                raise VectorError("Invalid job source")
            fields = {"job_id": doc["job_id"], **job_conditions(doc)}
            passage = job_passage(unit)
        else:
            fields = experience_source(unit) | talent_conditions(doc)
            passage = talent_passage(unit)
        text = passage.text()
        if (
            unit.get("semantic_sources") != passage.sources(unit)
            or unit.get("semantic_expansions", {}) != passage.expansions
        ):
            raise VectorError(
                "Vector source or expansion differs from the published edition"
            )
        if sha256(text.encode()).hexdigest() != unit["input_hash"]:
            raise VectorError("Embedding input differs from the published digest")
        # Never pass off a prefix as an entire original. Long sources are
        # retained in ES, independently of the much shorter encoder budget.
        yield {
            **fields,
            "source_content": unit["source_content"]
            if unit["semantic_sources"]["source_bytes"] <= MAX_SOURCE_BYTES
            else "",
            "content": text,
            "expanded_content": passage.expanded_text(),
        }
