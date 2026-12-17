"""Materialize a job's complete recommendation inputs before serving it from ES."""

from datetime import date, datetime
from decimal import Decimal

from sqlalchemy import and_, func, select

from app.common.constants.database_constants import DATABASE_TIME_ZONE
from app.common.enums.job_enums import JobStatus
from app.common.util.datetime_util import api_time
from app.dao.job.published import _published_portrait_join, read_job_requirements
from app.dao.knowledge.catalog import current_lexicon_version
from app.models.job import job, job_basic, job_duty, job_portrait, job_work_content
from app.services.knowledge.concepts import requirement_expansions
from app.services.recommendation.kb_hints import job_hints
from app.services.recommendation.kb_projection import normalize_job
from app.services.recommendation.occupational_index import (
    OCCUPATIONAL_INDEX_VERSION,
    query_tokens,
)
from app.services.recommendation.rules import (
    recommendation_criteria,
    summarize_criteria,
)
from app.services.recommendation.search_projection import approved_skill_refs

# Index only fields used for filtering, version checks and sorting. Rule payloads,
# quoted evidence and arbitrary label keys must never create dynamic mappings.
_SOURCE_OBJECT = {"type": "object", "enabled": False}
JOB_MAPPING = {
    "dynamic": "strict",
    "properties": {
        "job_id": {"type": "long"},
        "status": {"type": "integer"},
        "ready": {"type": "boolean"},
        "title": {"type": "wildcard"},
        "company": {"type": "wildcard"},
        "confirmed_at": {"type": "date"},
        "updated_at": {"type": "date"},
        "valid_until": {"type": "date"},
        "facts_token": {"type": "long"},
        "portrait_token": {"type": "keyword", "ignore_above": 1024},
        "lexicon_version": {"type": "long"},
        "facet_version": {"type": "long"},
        "index_version": {"type": "integer"},
        "lexical_terms": {"type": "keyword", "index": False, "doc_values": False},
        "concepts": {"type": "keyword"},
        "skill_refs": {"type": "keyword"},
        "practice_refs": {"type": "keyword"},
        "skill_hint_refs": {"type": "keyword"},
        "business_refs": {"type": "keyword"},
        "kb_evidence": _SOURCE_OBJECT,
        "boosts": _SOURCE_OBJECT,
        "query_tokens": _SOURCE_OBJECT,
        "execution_plan": _SOURCE_OBJECT,
        "policy_version": {"type": "long"},
        "policy_state": {"type": "keyword"},
        "policy_digest": {"type": "keyword"},
        "rules_version": {"type": "keyword"},
        "condition_version": {"type": "keyword"},
        "recall_version": {"type": "keyword"},
        "score_policy": _SOURCE_OBJECT,
        "condition_context": _SOURCE_OBJECT,
        "project": _SOURCE_OBJECT,
        "header": _SOURCE_OBJECT,
        "requirements": _SOURCE_OBJECT,
        "expansions": _SOURCE_OBJECT,
        "criteria": _SOURCE_OBJECT,
    },
}


def active_job(doc, now=None):
    if not doc or doc.get("status") != JobStatus.RECRUITING:
        return False
    if not doc.get("valid_until"):
        return True
    deadline = api_time(datetime.fromisoformat(doc["valid_until"]))
    return deadline > (api_time(now) if now else datetime.now(DATABASE_TIME_ZONE))


def _summary(connection, job_id):
    j, b, p = job.c, job_basic.c, job_portrait.c
    d, w = job_duty.c, job_work_content.c
    return connection.execute(
        select(
            j.id,
            j.facts_token,
            j.parse_snapshot_id,
            j.confirmed_at,
            j.updated_at,
            j.valid_until,
            j.status,
            b.title,
            b.company_name,
            b.planned_headcount,
            b.open_headcount,
            d.id.label("duty_id"),
            d.responsibilities,
            w.id.label("content_id"),
            w.content_items,
            p.change_token,
            p.facet_version,
            func.now(3).label("now"),
        )
        .select_from(
            job.outerjoin(job_basic, and_(b.job_id == j.id, b.is_deleted == 0))
            .outerjoin(job_portrait, _published_portrait_join())
            .outerjoin(job_duty, and_(d.job_id == j.id, d.is_deleted == 0))
            .outerjoin(job_work_content, and_(w.job_id == j.id, w.is_deleted == 0))
        )
        .where(j.id == job_id, j.is_deleted == 0)
    ).one_or_none()


def _encode(value):
    """Preserve exact decimal thresholds. Never turn evidence into floats."""
    if isinstance(value, dict):
        return {k: _encode(v) for k, v in value.items()}
    if isinstance(value, (set, frozenset)):
        return sorted(value)
    if isinstance(value, (tuple, list)):
        return [_encode(v) for v in value]
    if isinstance(value, Decimal):
        return str(value)
    if isinstance(value, date):
        return value.isoformat()
    return value


def _decode_term(term):
    result = dict(term)
    for field in ("min_value", "max_value"):
        if term.get(field) is not None:
            result[field] = Decimal(term[field])
    if rule := term.get("rule"):
        result["rule"] = dict(rule, terms=[_decode_term(t) for t in rule["terms"]])
    return result


def decode_job(doc):
    """Restore the types used by the exact matcher, without any catalog lookup."""
    header = dict(doc["header"])
    for key, decode in (
        ("salary_min", Decimal),
        ("salary_max", Decimal),
        ("expected_start_date", date.fromisoformat),
        ("confirmed_at", datetime.fromisoformat),
        ("valid_until", datetime.fromisoformat),
        ("position_family_codes", frozenset),
        ("position_equivalent_codes", frozenset),
    ):
        if header.get(key) is not None:
            header[key] = decode(header[key])
    if "industry_neighbors" in header:
        header["industry_neighbors"] = {
            k: frozenset(v) for k, v in header["industry_neighbors"].items()
        }
    from app.services.job.search import restore_requirement

    duties = {d["duty_id"]: d["text"] for d in doc.get("duties", ())}
    requirements = [
        _decode_term(
            restore_requirement(row, doc.get("title"), duties)
            if "requirement_id" in row
            else row
        )
        for row in doc["requirements"]
    ]
    expansions = {
        tuple(row["reference"]): [tuple(option) for option in row["options"]]
        for row in doc["expansions"]
    }
    return header, requirements, expansions


def _inputs(connection, row, header, requirements):
    from app.services.recommendation.plan import snapshot
    from app.services.recommendation.windows import _job_skill_inputs, _recall_input

    version = current_lexicon_version(connection)
    header = normalize_job(connection, dict(header, comparison_lexicon_version=version))
    expansions = requirement_expansions(connection, version, requirements)
    terms, concepts, boosts = _recall_input(
        requirements, expansions, job_context=header
    )
    codes, muted = _job_skill_inputs(requirements)
    hints = job_hints(connection, row.id, row, requirements, muted)
    # A historical source association alone cannot attest a current duty.
    skills = set(approved_skill_refs(connection, codes, muted=muted))
    skills.update(
        item["ref"] for item in hints.get("kb_evidence", ()) if item["kind"] == "skill"
    )
    criteria = recommendation_criteria(
        requirements, expansions=expansions, header=header
    )
    tokens = query_tokens(header, criteria)
    summary = summarize_criteria(
        criteria, header.get("occupational_target"), requirements=requirements
    )
    return {
        **snapshot(connection, header, requirements),
        "lexicon_version": version,
        "index_version": OCCUPATIONAL_INDEX_VERSION,
        "header": _encode(header),
        "requirements": _encode(requirements),
        "criteria": summary.model_dump(mode="json"),
        "expansions": [
            {"reference": list(ref), "options": _encode(options)}
            for ref, options in sorted(expansions.items())
        ],
        "query_tokens": _encode(tokens),
        "lexical_terms": terms,
        "concepts": sorted(concepts),
        "skill_refs": sorted(skills),
        **hints,
        "boosts": boosts,
    }


def job_document(connection, job_id, today, *, compile_plan=True):
    """Build in one source snapshot. Closed jobs retain only history metadata."""
    row = _summary(connection, job_id)
    if row is None:
        return None
    doc = {
        "job_id": row.id,
        "facts_token": row.facts_token,
        "updated_at": _encode(api_time(getattr(row, "updated_at", None))),
        "confirmed_at": _encode(api_time(row.confirmed_at)),
        "valid_until": _encode(api_time(row.valid_until)),
        "status": row.status,
        "title": row.title or f"岗位 #{row.id}",
        "company": row.company_name,
        "ready": False,
        "portrait_token": None,
        "facet_version": None,
        "lexicon_version": None,
    }
    if not active_job(doc, row.now):
        return doc
    ready = (
        row.confirmed_at is not None
        and row.parse_snapshot_id is not None
        and row.change_token is not None
    )
    doc["project"] = {
        "id": str(row.id),
        "title": doc["title"],
        "company": row.company_name,
        "planned_headcount": row.planned_headcount,
        "open_headcount": row.open_headcount,
        "status": row.status,
        "ready": ready,
        "latest_window_id": None,
    }
    if ready:
        header, requirements = read_job_requirements(
            connection,
            job_id,
            expected_token=row.facts_token,
            expected_portrait_token=row.change_token,
        )
        doc.update(_inputs(connection, row, header, requirements))
        doc.update(
            ready=True, portrait_token=row.change_token, facet_version=row.facet_version
        )
        if compile_plan:
            from app.services.recommendation.compiled_match import publication_schedule

            doc["execution_plan"] = publication_schedule(doc)
    return doc
