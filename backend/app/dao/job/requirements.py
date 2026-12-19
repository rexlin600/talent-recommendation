"""Store and read the conditions belonging to a specific published portrait."""

import json
from collections import defaultdict
from hashlib import sha256

from sqlalchemy import select

from app.common.facets import FACETS, facet_for_job_kind
from app.common.util.database_util import actor_fields, inserted
from app.common.util.work_pattern_util import is_simple_travel_condition
from app.models.job import (
    job_portrait_requirement,
    job_portrait_requirement_evidence,
    job_portrait_requirement_term,
)
from app.schemas.job.portrait import PORTRAIT_KIND_DIMENSIONS, JobPortraitEvidence
from app.services.job.portrait.declarations import demographic_requirement
from app.services.job.portrait.rules import (
    comparable_problem,
    condition_metadata,
    hard_dimension,
    is_work_acceptance,
    risk_review_key,
    school_tiers,
    selection_row,
    term_data,
)

_ROOT_FIELDS = (
    "id",
    "sort_order",
    "facet_code",
    "kind",
    "label",
    "tier",
    "strength",
    "basis",
    "priority",
    "enabled",
    "use_gate",
    "use_rank",
    "use_recall",
    "experience_group",
    "adjustment",
    "rule_spec",
)
_VALUE_FIELDS = (
    "concept_code",
    "certificate_id",
    "min_value",
    "max_value",
    "recency_months",
    "unit",
    "min_proficiency_code",
)
_TERM_FIELDS = ("kind", "label", *_VALUE_FIELDS)


def _facet(term):
    kind, label = term["kind"], term["label"]
    code = facet_for_job_kind(
        kind, label, risk_key=risk_review_key(label) if kind == "risk" else None
    )
    return FACETS[code]


def _term_values(term, facet):
    values = {key: term.get(key) for key in _TERM_FIELDS}
    catalogs = facet.catalogs
    catalog = term.get("catalog")
    if catalog not in catalogs:
        catalog = next(iter(catalogs)) if len(catalogs) == 1 else None
    reference = (
        term.get("certificate_id")
        if catalog == "certificate"
        else term.get("concept_code")
    )
    return values | {
        "facet_code": facet.code,
        "catalog": catalog,
        "concept_ref": str(reference) if catalog and reference is not None else None,
        "max_soft": bool(term.get("max_soft")),
    }


def _term_uses(term):
    # Only the published, lookup-backed lists can take part in a scored
    # school preference. The general school-attribute facet stays review-only.
    if term["kind"] == "school_tier":
        tiers = set(school_tiers(term["label"]))
        if tiers and tiers <= {"985", "211"}:
            return ("ranking", "recall")
    return _facet(term).uses


def requirement_uses(row):
    from app.services.job.portrait.verification import preference_check

    row = selection_row(row)
    if not row.get("enabled", True):
        return False, False, False
    if row.get("rule_spec"):
        flags = condition_metadata(row)
        return False, flags["use_rank"], flags["use_recall"]
    if preference_check(row):
        return False, True, False
    metadata = condition_metadata(row, honor_registered_uses=False)
    use = metadata["use"]
    if not row.get("enabled", True) or use in {"review", "opportunity"}:
        return False, False, False
    if demographic_requirement(row):
        return True, False, False
    if is_work_acceptance(row):
        return (
            False,
            use == "ranking",
            use == "ranking" and is_simple_travel_condition(row["label"]),
        )
    tier = row["tier"]
    terms = row["rule"]["terms"] if row.get("rule") else (row,)
    term_uses = [(term, _term_uses(term)) for term in terms]
    return (
        use == "qualification"
        and bool(hard_dimension(row))
        and all("qualification" in uses for _, uses in term_uses),
        metadata.get("use_rank", True)
        and tier in {"preferred", "tag"}
        and all("ranking" in uses for _, uses in term_uses),
        any(
            "recall" in uses and not comparable_problem(term | {"rule": None})
            for term, uses in term_uses
        ),
    )


def _proof_values(proof):
    source_hash = sha256(
        json.dumps(proof, ensure_ascii=False, sort_keys=True).encode()
    ).digest()
    return {
        "source_table": proof["source_table"],
        "source_id": int(proof["source_id"]),
        "source_field": proof["field"],
        "line_no": proof["line_no"],
        "quote": proof["quote"],
        "source_hash": source_hash,
    }


def insert_job_requirements(
    connection,
    profile_id,
    portrait_token,
    rows,
    actor,
    *,
    preserve_uses=False,
    stage_legacy=False,
):
    """Append an immutable version and return its active leaf references."""
    occurrences = []
    audits = actor_fields(actor)
    for position, source in enumerate(rows, 1):
        row = selection_row(source)
        rule = row.get("rule")
        terms = rule["terms"] if rule else (row,)
        term_facets = [(term, _facet(term)) for term in terms]
        # During a scoped upgrade, copied rows retain the exact published flags.
        # Newly extracted rows have no published ID and always compile their uses.
        if (
            preserve_uses
            and row.get("id") is not None
            and row is source
            and not row.get("rule_spec")
            and (not row.get("use_gate") or hard_dimension(row))
            and row.get("enabled", True)
        ):
            gate, rank, recall = row["use_gate"], row["use_rank"], row["use_recall"]
        else:
            gate, rank, recall = requirement_uses(row)
        enabled = row.get("enabled", True)
        tier = "hard" if demographic_requirement(row) else row["tier"]
        if (
            stage_legacy
            and (source.get("use_gate") or source["tier"] in {"hard", "required"})
            and not hard_dimension(source)
        ):
            # The catalog upgrade and the recruiter's confirmation are separate.
            # Preserve the old classification solely for the comparison screen.
            tier = "hard"
            gate, rank, recall = False, False, False
        requirement_id = inserted(
            connection,
            job_portrait_requirement,
            job_profile_id=profile_id,
            portrait_token=portrait_token,
            sort_order=position,
            kind=row["kind"],
            label=row["label"],
            facet_code=_facet(row).code,
            tier=tier,
            strength={"hard": "MUST", "preferred": "SHOULD"}.get(tier),
            basis=row["basis"],
            priority=row.get("priority", 2),
            enabled=enabled,
            use_gate=gate,
            use_rank=rank,
            use_recall=recall,
            experience_group=row.get("experience_group"),
            group_operator=rule["operator"] if rule else None,
            same_experience=bool(rule and rule.get("same_experience")),
            adjustment=row.get("adjustment"),
            rule_spec=row.get("rule_spec"),
            legacy_table=row.get("legacy_table"),
            legacy_id=row.get("legacy_id", row.get("id"))
            if row.get("legacy_table")
            else None,
            **audits,
        )
        evidence = [
            JobPortraitEvidence.model_validate(proof).model_dump()
            for proof in row.get("evidence") or ()
        ]
        for ordinal, (term, facet) in enumerate(term_facets, start=int(bool(rule))):
            values = _term_values(term, facet)
            term_id = inserted(
                connection,
                job_portrait_requirement_term,
                requirement_id=requirement_id,
                sort_order=ordinal,
                **values,
                **audits,
            )
            if enabled and values["catalog"]:
                occurrences.append(
                    values
                    | {
                        "requirement_id": requirement_id,
                        "term_id": term_id,
                        "evidence": evidence,
                    }
                )
        if evidence:
            connection.execute(
                job_portrait_requirement_evidence.insert(),
                [
                    _proof_values(proof)
                    | {"requirement_id": requirement_id, "sort_order": ordinal}
                    | audits
                    for ordinal, proof in enumerate(evidence, 1)
                ],
            )
    return occurrences


def read_job_requirements_version(
    connection, profile_id, portrait_token, *, provenance=False
):
    if not portrait_token:
        return []
    r = job_portrait_requirement.c
    rows = (
        connection.execute(
            select(job_portrait_requirement)
            .where(
                r.job_profile_id == profile_id,
                r.portrait_token == portrait_token,
                r.is_deleted == 0,
            )
            .order_by(r.sort_order)
        )
        .mappings()
        .all()
    )
    if not rows:
        return []
    ids = [row["id"] for row in rows]
    terms, proofs = defaultdict(list), defaultdict(list)
    t, e = job_portrait_requirement_term.c, job_portrait_requirement_evidence.c
    for term in connection.execute(
        select(job_portrait_requirement_term)
        .where(t.requirement_id.in_(ids), t.is_deleted == 0)
        .order_by(t.requirement_id, t.sort_order)
    ).mappings():
        terms[term["requirement_id"]].append(
            term_data(term)
            | {
                "term_id": str(term["id"]),
                "facet_code": term["facet_code"],
                "facet_name": FACETS[term["facet_code"]].name,
                "catalog": term["catalog"],
                "concept_ref": term["concept_ref"],
            }
        )
    for proof in connection.execute(
        select(job_portrait_requirement_evidence)
        .where(e.requirement_id.in_(ids), e.is_deleted == 0)
        .order_by(e.requirement_id, e.sort_order)
    ).mappings():
        proofs[proof["requirement_id"]].append(
            {
                "source_table": proof["source_table"],
                "source_id": str(proof["source_id"]),
                "field": proof["source_field"],
                "quote": proof["quote"],
                "line_no": proof["line_no"],
            }
        )
    result = []
    for row in rows:
        children = terms[row["id"]]
        item = {key: row[key] for key in _ROOT_FIELDS}
        if provenance:
            item.update(legacy_table=row["legacy_table"], legacy_id=row["legacy_id"])
        item.update(
            dimension=PORTRAIT_KIND_DIMENSIONS[row["kind"]],
            facet_name=FACETS[row["facet_code"]].name,
            evidence=proofs[row["id"]],
            rule=None,
        )
        if row["group_operator"]:
            item.update(
                dict.fromkeys((*_VALUE_FIELDS, "concept_ref", "catalog", "term_id"))
            )
            item["rule"] = {
                "operator": row["group_operator"],
                "same_experience": bool(row["same_experience"]),
                "terms": children,
            }
            item["max_soft"] = False
        else:
            item.update(children[0])
        if item.get("kind") == "risk":
            item["concept_code"] = risk_review_key(item["label"])
        result.append(item)
    return result
