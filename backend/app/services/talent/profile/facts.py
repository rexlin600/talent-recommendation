"""Persist the results and evidence of one published portrait edition."""

from collections import defaultdict
from itertools import chain

from sqlalchemy import delete, insert, select

from app.common.constants.talent_constants import (
    CONFIDENCE_ONLY_EXPERIENCE_CATALOGS,
    EXPERIENCE_CLASSIFICATION_VERSION,
    RECALL_LABEL_SIGNAL,
)
from app.common.facets import FACET_VERSION, RISK_FACETS
from app.common.util.credential_privacy import mask_credential_identifiers
from app.common.util.database_util import actor_fields, inserted
from app.common.util.resume_contact_mask import ResumeContactMask
from app.dao.talent.profile import input_digest, source_content_hash
from app.models.talent import (
    talent_portrait_evidence,
    talent_portrait_finding,
    talent_portrait_signal,
)
from app.schemas.talent.occupational_facts import OccupationalFacts
from app.services.talent.profile.dimensions import PROJECT, WORK
from app.services.talent.profile.display import recall_tags
from app.services.talent.profile.facet_projection import projected_signals
from app.services.talent.profile.labels import LABEL_VERSION
from app.services.talent.profile.risk import (
    RULE_VERSION,
    TIMELINE_RISK_PRODUCERS,
)

_MASK = ResumeContactMask([])


def _text(value):
    return mask_credential_identifiers(_MASK.text(value), mask_bare=False)


def _model_proof(source, evidence):
    return {
        "source_type": source["sourceType"],
        "source_resume_id": int(source["resumeId"]),
        "source_record_id": int(source["recordId"]),
        "source_revision": source["revision"],
        "source_field": evidence.get("field") or evidence.get("sourceField"),
        "source_locator": evidence.get("location"),
        "parse_snapshot_id": evidence.get("parseSnapshotId"),
        "evidence_role": "original"
        if evidence.get("origin") == "original"
        else "support",
        "snippet": evidence.get("snippet") or source.get("snippet"),
    }


def _scope(source):
    return f"{source['resumeId']}/{source['sourceType']}/{source['recordId']}"


def _signal(
    kind, scope, relation, *, catalog=None, concept=None, identity=None, **fields
):
    return {
        "signal_key": input_digest([kind, scope, relation, catalog, concept, identity]),
        "signal_type": kind,
        "scope_type": "experience" if scope.count("/") == 2 else "talent",
        "scope_key": scope,
        "catalog_type": catalog,
        "concept_code": concept,
        "relation_type": relation,
        "method": "RULE",
        "producer_key": EXPERIENCE_CLASSIFICATION_VERSION,
        "publish_status": "published",
        **fields,
    }


def _label_signals(labels):
    for label in labels:
        yield (
            _signal(
                "profile_label",
                label.clip.scope,
                label.relation,
                catalog=label.catalog,
                concept=label.reference,
                identity=label.key,
                method=label.method,
                producer_key=LABEL_VERSION,
                scope_type="experience"
                if label.clip.table in (WORK, PROJECT)
                else "talent",
                publish_status="context",
                details_json={
                    "kind": label.kind,
                    "name": label.name,
                    "inferred": label.inferred,
                },
            ),
            [label.clip.evidence()],
        )


def _semantic_signals(frozen, semantic_result):
    episodes = (semantic_result or {}).get("experiences", {})
    accepted = frozen.get("knowledge", {}).get("talent_semantics", {})
    for scope, candidates in accepted.items():
        resume_id, table, record_id = scope.split("/")
        source = episodes.get(scope, {}).get("source") or {
            "resumeId": resume_id,
            "sourceType": table,
            "recordId": record_id,
            "revision": next(
                rev["revision"]
                for rev in frozen["sources"]
                if rev["resume_id"] == int(resume_id)
            ),
        }
        for candidate in candidates:
            catalog, relation = candidate["catalog"], candidate["relation"]
            yield (
                _signal(
                    "occupational_relation",
                    scope,
                    relation,
                    catalog=catalog,
                    concept=candidate["conceptCode"],
                    method="LLM",
                    producer_key="experience_semantics",
                    publish_status="context"
                    if candidate.get("inferred")
                    else "published",
                    relevance=None
                    if catalog in CONFIDENCE_ONLY_EXPERIENCE_CATALOGS
                    else candidate["relevance"],
                    confidence=candidate["confidence"],
                    details_json={
                        key: value
                        for key, value in candidate.items()
                        if key
                        not in {
                            "catalog",
                            "relation",
                            "conceptCode",
                            "relevance",
                            "confidence",
                            "evidence",
                        }
                    },
                ),
                [_model_proof(source, item) for item in candidate["evidence"]],
            )
    for scope, episode in episodes.items():
        for record in (*episode.get("unresolved", []), *episode.get("diagnostics", [])):
            if record.get("status") not in {"non_practical", "alternative_group"}:
                continue
            if not record.get("evidence") or record.get("catalog") != "skill":
                continue
            yield (
                _signal(
                    "skill_context",
                    scope,
                    record["relation"],
                    catalog="skill",
                    identity=record.get("lookupTerm"),
                    method="LLM",
                    producer_key="experience_semantics",
                    publish_status="context",
                    value_code=record["status"],
                    details_json={
                        key: record[key]
                        for key in ("name", "rawTerm", "lookupTerm")
                        if record.get(key)
                    },
                ),
                [_model_proof(episode["source"], item) for item in record["evidence"]],
            )


def _experience_signals(occupation):
    for experience in occupation["experiences"]:
        source = experience["source"]
        scope = _scope(source)
        for catalog in ("industry", "position", "skill"):
            for item in experience.get(f"{catalog}Candidates", ()):
                if not item.get("conceptCode"):
                    continue
                # Source fields and already archived semantic claims stay in their source.
                proofs = [
                    ref
                    for ref in item["evidence"]
                    if ref["basis"]
                    not in {"archive_semantic", "talent_semantic", "position_reference"}
                    and ref.get("origin") != "resume_field"
                ]
                by_relation = defaultdict(list)
                for ref in proofs:
                    by_relation[
                        ref.get("relationship")
                        or item.get("relationship")
                        or "possible_context"
                    ].append(ref)
                for relation, evidence in by_relation.items():
                    scores = (
                        {"confidence": item["confidence"]}
                        if catalog in CONFIDENCE_ONLY_EXPERIENCE_CATALOGS
                        else {"relevance": item["weight"]}
                    )
                    yield (
                        _signal(
                            "occupational_relation",
                            scope,
                            relation,
                            catalog=catalog,
                            concept=item["conceptCode"],
                            publish_status="context"
                            if relation == "possible_context"
                            else "published",
                            details_json={
                                "name": item["name"],
                                "basis": sorted({ref["basis"] for ref in evidence}),
                            },
                            **scores,
                        ),
                        [_model_proof(source, ref) for ref in evidence],
                    )
        llm_skills = {
            item["conceptCode"]
            for item in experience.get("skillCandidates", ())
            if item.get("relationship") == "practiced_skill"
            and not item.get("inferred")
        }
        for item in experience.get("skills", ()):
            if item.get("conceptCode") in llm_skills:
                continue
            yield (
                _signal(
                    "occupational_relation",
                    scope,
                    "practiced_skill",
                    catalog="skill",
                    concept=item.get("conceptCode"),
                    identity=None
                    if item.get("conceptCode")
                    else item["name"].casefold(),
                    details_json={"name": item["name"]},
                ),
                [_model_proof(source, {"snippet": item["evidence"]})],
            )


def _aggregate_signals(occupation):
    model_claims = {
        (_scope(item["source"]), claim.get("conceptCode"), claim["relationship"])
        for item in occupation["experiences"]
        for claim in item["industries"]
        if claim["origin"] == "talent_semantic"
    }
    for item in occupation["industryDurations"]:
        inputs = [
            (_scope(source), item.get("conceptCode"), item["relationship"])
            for source in item["sources"]
        ]
        yield (
            _signal(
                "industry_duration",
                "talent",
                item["relationship"],
                catalog="industry",
                concept=item.get("conceptCode"),
                identity=[
                    item.get("employmentType"),
                    None if item.get("conceptCode") else item["name"].casefold(),
                ],
                value_num=item.get("minMonths"),
                unit="month",
                method="RULE_LLM" if model_claims.intersection(inputs) else "RULE",
                producer_key="industry_duration",
                details_json={
                    "name": item["name"],
                    "partial": item["partial"],
                    "employmentType": item.get("employmentType"),
                },
            ),
            [_model_proof(source, source) for source in item["sources"]],
        )
    for item in occupation["credentials"]:
        source = item["source"]
        yield (
            _signal(
                "credential_validity",
                _scope(source),
                "disclosed_credential",
                catalog="certificate",
                concept=item.get("certificateId"),
                identity=item["name"],
                value_code=item["validityStatus"],
                producer_key="credential_validity",
                details_json={
                    "verificationStatus": item["verificationStatus"],
                    "possessionStatus": item["possessionStatus"],
                },
            )
            | {"scope_type": "credential"},
            [_model_proof(source, source)],
        )


def _recall_signals(dimensions, summary):
    """Index portrait labels separately from the proof used to evaluate a requirement."""
    for catalog, values, evidence in recall_tags(dimensions, summary):
        name = _text(values["tag_name"])
        code = values.get("concept_code")
        by_scope = defaultdict(list)
        for (source_type, resume_id, record_id), ref in evidence.items():
            scope = (
                f"{resume_id}/{source_type}/{record_id}"
                if source_type in {WORK, PROJECT}
                else "talent"
            )
            by_scope[scope].append(ref)
        for scope, refs in by_scope.items():
            yield (
                _signal(
                    RECALL_LABEL_SIGNAL,
                    scope,
                    "source_label",
                    catalog=catalog,
                    concept=code,
                    identity=None if code else name.casefold(),
                    producer_key="portrait_recall",
                    details_json={"name": name},
                ),
                refs,
            )


def _findings(summary, model_assistance):
    def add(items, kind, producer, *, verdict=None):
        for index, item in enumerate(items):
            yield (
                {
                    "finding_type": kind,
                    "facet_code": RISK_FACETS[verdict][0]
                    if verdict in RISK_FACETS
                    else None,
                    "finding_code": item["code"],
                    "title": _text(item["title"])[:192],
                    "finding_text": _text(item["detail"]),
                    "method": "RULE",
                    "producer_key": producer,
                    "verdict": verdict,
                    "display_order": index,
                },
                item["evidence"],
            )

    yield from add(summary["strengths"], 1, "strengths")
    yield from add(summary["risks"], 2, "summary_risk")
    for index, check in enumerate(
        (summary.get("risk_assessment") or {}).get("checks", ())
    ):
        producer = TIMELINE_RISK_PRODUCERS.get(check["key"], RULE_VERSION)
        yield from add(check["items"], 2, producer, verdict=check["key"])
        yield (
            {
                "finding_type": 3,
                "facet_code": RISK_FACETS[check["key"]][0],
                "finding_code": check["key"],
                "title": _text(check["label"]),
                "finding_text": _text(check["basis"]),
                "method": "RULE",
                "producer_key": producer,
                "verdict": check["status"],
                "display_order": index,
            },
            [ref for item in check["items"] for ref in item["evidence"]],
        )
    for index, item in enumerate((model_assistance or {}).get("items", ())):
        refs = [
            _model_proof(ref, ref) | {"evidence_role": "comparison"}
            for ref in item["evidence"]
        ]
        yield (
            {
                "finding_type": 4,
                "finding_code": item["category"],
                "title": _text(item["title"])[:192],
                "finding_text": _text(item["detail"]),
                "method": "LLM",
                "producer_key": item["task"],
                "verdict": "needs_review",
                "display_order": index,
            },
            refs,
        )


class _Evidence:
    def __init__(self, frozen):
        self.revisions = {
            row["resume_id"]: row["revision"] for row in frozen["sources"]
        }
        self.rows = {
            (table, row["resume_id"], row["id"]): row
            for table, rows in frozen["facts"].items()
            for row in rows
        }
        self.hashes = {}

    def build(self, refs):
        rows = {}
        for ref in refs:
            source_type = ref["source_type"]
            resume_id, record_id = ref["source_resume_id"], ref["source_record_id"]
            revision = self.revisions.get(resume_id)
            key = source_type, resume_id, record_id
            source = self.rows.get(key)
            if (
                source is None
                or revision is None
                or ref.get("source_revision", revision) != revision
            ):
                raise ValueError("画像结果证据必须定位到本次冻结的简历修订")
            if key not in self.hashes:
                self.hashes[key] = source_content_hash(source_type, source)
            field = ref.get("source_field")
            locator = ref.get("source_locator")
            snapshot = ref.get("parse_snapshot_id")
            if snapshot is None and ref.get("evidence_role") == "original":
                snapshot = next(
                    (
                        clip.get("parse_snapshot_id")
                        for clip in source.get("original_evidence", ())
                        if clip.get("field") == field
                        and clip.get("location") == locator
                        and clip.get("quote") == ref.get("snippet")
                    ),
                    None,
                )
            raw = ref.get("snippet")
            excerpt = _text(raw)[:500] if raw else None
            role = ref.get("evidence_role", "support")
            supplement = source.get("supplement_id")
            evidence_key = input_digest(
                [
                    source_type,
                    resume_id,
                    record_id,
                    revision,
                    supplement,
                    field,
                    locator,
                    snapshot,
                    excerpt,
                    role,
                ]
            )
            rows[evidence_key] = {
                "evidence_key": evidence_key,
                "evidence_origin": 2 if supplement else 1,
                "supplement_id": supplement,
                "source_type": source_type,
                "source_resume_id": resume_id,
                "source_record_id": record_id,
                "source_revision": revision,
                "source_field": field,
                "parse_snapshot_id": snapshot,
                "source_locator": _text(locator)[:256] if locator else None,
                "redacted_snippet": excerpt,
                "source_content_hash": self.hashes[key],
                "evidence_role": role,
            }
        return rows.values()


def _persist_signals(connection, edition, rows, audit, proof, lexicon_version):
    signals = {}
    for values, refs in rows:
        chosen, combined = signals.setdefault(values["signal_key"], (values, []))
        if chosen["method"] == values["method"]:
            combined.extend(refs)
    signal_fields = (
        "facet_code",
        "catalog_type",
        "concept_code",
        "value_num",
        "value_code",
        "unit",
        "details_json",
        "relevance",
        "confidence",
    )
    connection.execute(
        insert(talent_portrait_signal),
        [
            {
                **dict.fromkeys(signal_fields),
                **edition,
                **values,
                **audit,
                "facet_version": FACET_VERSION,
                "lexicon_version": lexicon_version,
            }
            for values, _ in signals.values()
        ],
    )
    s = talent_portrait_signal.c
    result = connection.execute(
        select(s.signal_key, s.id).where(
            s.profile_id == edition["profile_id"],
            s.profile_version == edition["profile_version"],
        )
    )
    return [
        edition
        | {"target_kind": "signal", "target_id": signal_id, "target_key": ""}
        | ref
        | audit
        for key, signal_id in result
        if key in signals
        for ref in proof.build(signals[key][1])
    ]


def write_facts(
    connection,
    frozen,
    summary,
    actor,
    *,
    profile_id,
    profile_version,
    occupational_facts,
    dimensions=None,
    model_assistance=None,
    talent_semantics=None,
    career_metrics=None,
    lexicon_version=0,
    labels=(),
):
    """Replace the current edition; retain historically reviewed findings."""
    f, e, s = (
        talent_portrait_finding.c,
        talent_portrait_evidence.c,
        talent_portrait_signal.c,
    )
    edition = {"profile_id": profile_id, "profile_version": profile_version}
    audit = actor_fields(actor)
    proof = _Evidence(frozen)
    connection.execute(
        delete(talent_portrait_signal).where(
            s.profile_id == profile_id, s.profile_version == profile_version
        )
    )
    reviewed = {
        (row["finding_key"], row["evidence_digest"]): row
        for row in connection.execute(
            select(
                f.finding_key,
                f.evidence_digest,
                f.review_status,
                f.reviewed_by,
                f.reviewed_at,
            )
            .where(f.profile_id == profile_id, f.is_deleted == 0, f.review_status != 0)
            .order_by(f.profile_version, f.id)
        ).mappings()
        if row["evidence_digest"]
    }
    historical_reviewed = select(f.id).where(
        f.profile_id == profile_id, f.review_status != 0
    )
    connection.execute(
        delete(talent_portrait_evidence).where(
            e.profile_id == profile_id,
            e.profile_version == profile_version,
            (e.target_kind != "finding") | e.target_id.not_in(historical_reviewed),
        )
    )
    connection.execute(
        delete(talent_portrait_finding).where(
            f.profile_id == profile_id,
            f.profile_version == profile_version,
            f.review_status == 0,
        )
    )

    evidence_rows = []

    def link(target_kind, target_id, refs, target_key=""):
        evidence_rows.extend(
            edition
            | {
                "target_kind": target_kind,
                "target_id": target_id,
                "target_key": target_key,
            }
            | row
            | audit
            for row in refs
        )

    occupation = OccupationalFacts.model_validate(occupational_facts).model_dump(
        mode="json", by_alias=True, exclude_none=True
    )
    metrics = career_metrics or {}
    evidence_rows.extend(
        _persist_signals(
            connection,
            edition,
            chain(
                _semantic_signals(frozen, talent_semantics),
                _label_signals(labels),
                _experience_signals(occupation),
                _aggregate_signals(occupation),
                _recall_signals(dimensions or {}, summary),
                projected_signals(
                    frozen, summary, occupation, metrics, dimensions=dimensions
                ),
            ),
            audit,
            proof,
            lexicon_version,
        )
    )

    work_proofs = [
        _model_proof(item["source"], item["source"])
        for item in occupation["experiences"]
        if item["kind"] == "work"
    ]
    for key in ("total_work_months", "avg_tenure_months", "job_change_count"):
        if metrics.get(key) is None:
            continue
        refs = work_proofs
        if (
            key == "total_work_months"
            and metrics.get("total_work_basis") == "RESUME_ARCHIVE"
        ):
            refs = [
                {
                    "source_type": "resume_basic",
                    "source_resume_id": row["resume_id"],
                    "source_record_id": row["id"],
                    "source_field": "total_work_months",
                }
                for row in frozen["facts"].get("resume_basic", ())
                if row["resume_id"] == frozen["primary_resume_id"]
            ]
        link("metric", profile_id, proof.build(refs), target_key=key)
    if metrics.get("management_months") is not None:
        refs = [
            ref
            for group in summary.get("feature_groups", ())
            if group["key"] == "management"
            for row in group["items"]
            if row["basis"] == "people_management"
            for ref in row["evidence"]
            if ref["source_type"] == "resume_work_experience"
        ]
        link("metric", profile_id, proof.build(refs), target_key="management_months")

    findings = {}
    for values, refs in _findings(summary, model_assistance):
        identity = [
            values[name]
            for name in (
                "finding_type",
                "finding_code",
                "producer_key",
                "title",
                "verdict",
            )
        ]
        if values["finding_type"] == 4 and values["finding_code"] == "catalog_mapping":
            identity.append(values["finding_text"])
        if values["finding_type"] == 4 or (
            values["finding_type"] == 2 and values["verdict"] in TIMELINE_RISK_PRODUCERS
        ):
            identity.append(
                sorted(
                    {
                        (
                            ref["source_type"],
                            ref["source_resume_id"],
                            ref["source_record_id"],
                        )
                        for ref in refs
                    }
                )
            )
        key = input_digest(identity)
        _, combined = findings.setdefault(key, (values, []))
        combined.extend(refs)
    for key, (values, refs) in findings.items():
        rows = list(proof.build(refs))
        digest = (
            input_digest(
                sorted(
                    row["evidence_key"].hex() + row["source_content_hash"].hex()
                    for row in rows
                )
            )
            if rows
            else None
        )
        previous = reviewed.get((key, digest), {})
        decision = (
            {
                name: previous[name]
                for name in ("review_status", "reviewed_by", "reviewed_at")
            }
            if previous
            else {}
        )
        finding = inserted(
            connection,
            talent_portrait_finding,
            finding_key=key,
            evidence_digest=digest,
            **edition,
            **values,
            **decision,
            **audit,
        )
        link("finding", finding, rows)
    if evidence_rows:
        connection.execute(insert(talent_portrait_evidence), evidence_rows)
