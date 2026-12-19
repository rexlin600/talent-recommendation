"""Read the current portrait and request a rebuild under the talent lock."""

from decimal import ROUND_HALF_UP, Decimal

from sqlalchemy import Connection, Engine

from app.common.constants.talent_constants import (
    DIMENSION_LABELS,
    PROFILE_GENERATOR_VERSION,
)
from app.common.enums.talent_enums import ProfileState, TalentState
from app.common.facets import RISK_FACETS
from app.common.util.database_util import one
from app.common.util.datetime_util import api_time
from app.common.util.people_actions import people_actions
from app.common.util.resume_contact_mask import ResumeContactMask
from app.core.search.events import search_transaction
from app.dao.system.operations import write_operation_log
from app.dao.talent.construction import lock_talents, mark_profile_pending
from app.dao.talent.profile import freeze_inputs
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.models.talent import talent
from app.schemas.talent.profile import (
    ProfileAttribute,
    ProfileCoverageScore,
    ProfileDimension,
    ProfileEducationSummary,
    ProfileEvidence,
    ProfileFeature,
    ProfileFeatureGroup,
    ProfileFinding,
    ProfileItem,
    ProfileRiskAssessment,
    RebuildPortrait,
    TalentEvidenceView,
    TalentPortrait,
)
from app.services.talent.directory import (
    _select_summary,
    _visible_talents,
    evidence_sources,
)
from app.services.talent.profile.career import career_metrics
from app.services.talent.profile.coverage import coverage_scores
from app.services.talent.profile.dimensions import generate_dimensions
from app.services.talent.profile.display import (
    item_fields,
    portrait_tags,
    published_findings,
    published_labels,
    restore_published_semantics,
)
from app.services.talent.profile.facet_projection import read_published_match_facts
from app.services.talent.profile.findings import heading_only, summarize
from app.services.talent.profile.labels import KINDS
from app.services.talent.profile.occupational_facts import occupational_facts
from app.services.talent.profile.risk import TIMELINE_RISK_PRODUCERS
from app.services.talent.profile.visibility import (
    current_publications,
    published_risk_verdicts,
)

_MESSAGES = {
    ProfileState.PENDING: "已进入画像生成队列",
    ProfileState.WITHDRAWN: "当前缺少可用于画像的有效主简历",
    ProfileState.UPDATE_PENDING: "画像来源已更新，正在等待重新生成",
    ProfileState.FAILED: "最近一次画像生成失败，可请求重新生成",
}
_MASK = ResumeContactMask([])


def _row(connection, talent_id):
    row = one(
        connection,
        _select_summary().where(*_visible_talents(), talent.c.id == talent_id),
    )
    if row is None:
        raise BusinessError(ErrorCode.NOT_FOUND, "人才档案不存在")
    return row


def _base(row) -> TalentPortrait:
    primary = row["primary_resume_id"]
    state = row["profile_state"] or ProfileState.PENDING
    if not primary or row["state"] != TalentState.ACTIVE:
        state = ProfileState.WITHDRAWN
    return TalentPortrait(
        talent_id=str(row["id"]),
        talent_version=row["version"],
        state=state,
        profile_version=row["profile_version"] or 0,
        primary_resume_id=str(primary) if primary else None,
        message="当前人才档案已停用"
        if row["state"] != TalentState.ACTIVE
        else _MESSAGES.get(state),
    )


def _disclosed_proficiency(dimension, item):
    if item.get("historical") or dimension not in {
        "skill_method",
        "credential_language",
    }:
        return {}
    values = item.get("facts", {})
    return {
        "disclosed_level": values.get("proficiency_code") or None,
        "disclosed_level_text": _MASK.text(values.get("proficiency_text")),
    }


def _merge_practice(items, original, supplement):
    """Upgrade a same-row practice chip without duplicating its grade or losing evidence."""
    ref = supplement.evidence[0]
    for existing in items:
        fields = {field.key: field.value for field in existing.fields}
        if (
            fields.get("kind") != "实践记录"
            or (fields.get("raw") or existing.label).casefold() != original.casefold()
        ):
            continue
        if not any(
            (p.source_type, p.resume_id, p.record_id)
            == (ref.source_type, ref.resume_id, ref.record_id)
            for p in existing.evidence
        ):
            continue
        existing.fields = [
            field
            for field in existing.fields
            if field.key not in {"kind", "origin", "relation"}
        ] + supplement.fields
        if ref not in existing.evidence:
            existing.evidence.append(ref)
        existing.concept_code = existing.concept_code or supplement.concept_code
        return True
    return False


def _portrait_contents(
    publication: dict,
    dimensions: dict,
    summary: dict,
    supplements=None,
    *,
    region_paths=None,
    risk_items=None,
    evidence_only=False,
    labels=(),
    recompute=False,
) -> dict:
    """Shape the recomputed rules for the page; evidence revisions come from the stored manifest."""
    revisions = {
        row["resume_id"]: row["revision"]
        for row in publication["source_manifest"]["sources"]
    }

    def evidence(refs):
        return [
            ProfileEvidence(
                resume_id=str(ref["source_resume_id"]),
                revision=revisions[ref["source_resume_id"]],
                source_type=ref["source_type"],
                record_id=str(ref["source_record_id"]),
                snippet=_MASK.text(ref["snippet"]),
                confidence=ref.get("confidence"),
                supplement_id=(supplements or {}).get(
                    (
                        ref["source_type"],
                        ref["source_resume_id"],
                        ref["source_record_id"],
                    )
                ),
            )
            for ref in refs
        ]

    def findings(values):
        return [
            ProfileFinding(
                code=row["code"],
                title=_MASK.text(row["title"]),
                detail=_MASK.text(row["detail"]),
                evidence=evidence(row["evidence"]),
            )
            for row in values
        ]

    item_attributes = summary.get("item_attributes", {})

    def attributes(item):
        ref = item["evidence"][0]
        return item_attributes.get(
            (ref["source_type"], ref["source_resume_id"], ref["source_record_id"]), []
        )

    groups = []
    for key, label in DIMENSION_LABELS.items():
        items = [
            ProfileItem(
                label=_MASK.text(item["label"]),
                detail=_MASK.text(item["detail"]),
                concept_code=item.get("concept_code"),
                historical=item.get("historical", False),
                fields=item_fields(item, region_paths=region_paths),
                attributes=attributes(item),
                **_disclosed_proficiency(key, item),
                evidence=evidence(item["evidence"]),
            )
            for item in dimensions[key]
        ]
        metric = summary["dimensions"][key]
        score = metric["score"] if items else None
        for label_item in labels:
            dimension, kind, _ = KINDS[label_item.kind]
            if dimension != key:
                continue
            origin = (
                "归纳"
                if label_item.inferred
                else (
                    "个人自述"
                    if label_item.relation == "self_reported_skill"
                    else "专项原词"
                )
            )
            if label_item.clip.restored and not label_item.inferred:
                origin = "原件补证"
            supplement = ProfileItem(
                label=_MASK.text(label_item.name),
                detail=_MASK.text(label_item.clip.text),
                historical=label_item.clip.resume
                != publication["source_manifest"]["primary_resume_id"],
                concept_code=label_item.reference,
                fields=[
                    {"key": "kind", "label": "记录类型", "value": kind},
                    {"key": "origin", "label": "提取依据", "value": origin},
                    {
                        "key": "relation",
                        "label": "关系",
                        "value": label_item.relation,
                    },
                ],
                evidence=evidence([label_item.clip.evidence()]),
            )
            if key != "skill_method" or not _merge_practice(
                items, label_item.name, supplement
            ):
                items.append(supplement)
        groups.append(
            ProfileDimension(
                key=key,
                label=label,
                items=items,
                basis=_MASK.text(metric["basis"]),
                score=score,
            )
        )

    def feature(item):
        fields = item.get("fields", [])
        if item["basis"] == "people_management":
            action = next(
                (field["value"] for field in fields if field["key"] == "action"), ""
            )
            labels = people_actions(action or item["value"])
            # Recompute when reading a portrait to keep stored facts and current JD rules aligned.
            fields = [field for field in fields if field["key"] != "peopleActions"]
            if labels:
                fields.append(
                    {
                        "key": "peopleActions",
                        "label": "人员行动",
                        "value": "、".join(labels),
                    }
                )
        return ProfileFeature.model_validate(
            item | {"fields": fields, "evidence": evidence(item["evidence"])}
        )

    feature_groups = {
        row["key"]: ProfileFeatureGroup(
            key=row["key"],
            label=row["label"],
            items=[feature(item) for item in row["items"]],
        )
        for row in (() if evidence_only else summary.get("feature_groups", []))
    }
    assessment = summary.get("risk_assessment")
    risk_assessment = None
    if assessment is not None and (verdicts := published_risk_verdicts(publication)):
        risk_assessment = ProfileRiskAssessment(
            rule_version=assessment["rule_version"],
            assessed_on=assessment["assessed_on"],
            checks=[
                {
                    "key": check["key"],
                    "facet_code": RISK_FACETS[check["key"]][0],
                    "label": RISK_FACETS[check["key"]][1],
                    "status": verdicts[check["key"]].name.lower()
                    if check["key"] in verdicts and not recompute
                    else check["status"],
                    "basis": _MASK.text(check["basis"]),
                    "items": (risk_items or {}).get(check["key"], [])
                    if check["key"] in verdicts and not recompute
                    else findings(check["items"]),
                    "context_items": findings(check.get("context_items", [])),
                }
                for check in assessment["checks"]
                if check["key"] in verdicts or check["key"] in TIMELINE_RISK_PRODUCERS
            ],
        )
    if evidence_only:
        return {
            "dimensions": groups,
            "risks": findings(summary["risks"]),
            "risk_assessment": risk_assessment,
        }
    return {
        **_career_display(publication),
        "facet_version": publication.get("facet_version"),
        "lexicon_version": publication.get("lexicon_version"),
        "feature_groups": list(feature_groups.values()),
        "featured_features": [
            feature_groups[ref["group"]].items[ref["index"]]
            for ref in summary.get("featured_feature_refs", [])
        ],
        "assessed_at": api_time(publication["assessed_at"]),
        "generated_at": api_time(publication["generated_at"]),
        "summary_text": _MASK.text(
            publication.get("summary_text") or summary["summary_text"]
        ),
        "dimensions": groups,
        "education_summary": ProfileEducationSummary.model_validate(education_summary)
        if (education_summary := summary.get("education_summary"))
        else None,
        "latest_employment_attributes": [
            ProfileAttribute.model_validate(attribute)
            for attribute in summary.get("latest_employment_attributes", [])
        ],
        "strengths": findings(summary["strengths"]),
        "risks": findings(summary["risks"]),
        "risk_assessment": risk_assessment,
    }


def _career_display(publication):
    def years(months):
        return (
            float(
                (Decimal(months) / 12).quantize(Decimal("0.1"), rounding=ROUND_HALF_UP)
            )
            if months is not None
            else None
        )

    return {
        "total_work_years": years(publication.get("total_work_months")),
        "management_years": years(publication.get("management_months")),
        **{
            key: float(publication[key])
            if key == "avg_tenure_months"
            else publication[key]
            for key in ("seniority_level", "avg_tenure_months", "job_change_count")
            if publication.get(key) is not None
        },
    }


def get_profile(engine: Engine, talent_id: int) -> TalentPortrait:
    with engine.connect() as connection:
        return read_current_profile(connection, talent_id, include_assistance=False)


def get_profile_evidence(engine: Engine, talent_id: int) -> TalentEvidenceView:
    with engine.connect() as connection:
        profile = read_current_profile(connection, talent_id, evidence_only=True)
        names = evidence_sources(connection, talent_id)
    return TalentEvidenceView(
        state=profile.state,
        profile_version=profile.profile_version,
        message=profile.message,
        dimensions=profile.dimensions,
        risks=profile.risks,
        risk_assessment=profile.risk_assessment,
        model_assistance=profile.model_assistance,
        tags=profile.tags,
        source_names=names,
    )


def _append_original_disclosures(connection, inputs, dimensions):
    from app.services.resume.skill_evidence import original_disclosures

    owner = inputs["primary_resume_id"]
    revision = next(s["revision"] for s in inputs["sources"] if s["resume_id"] == owner)

    def primary(table):
        return [
            row for row in inputs["facts"].get(table, ()) if row["resume_id"] == owner
        ]

    original = original_disclosures(
        connection, owner, revision, primary("resume_skill"), primary("resume_language")
    )
    groups = {group.key: group.items for group in dimensions}
    for item in original:
        key = "credential_language" if item.kind == "language" else "skill_method"
        items = groups[key]
        if any(
            not row.historical and row.label.casefold() == item.name.casefold()
            for row in items
        ):
            continue
        kind = {"skill": "技能", "tool": "工具", "language": "语言"}[item.kind]
        fields = [
            {"key": "kind", "label": "记录类型", "value": kind},
            {"key": "origin", "label": "提取依据", "value": "原件补证"},
        ]
        if item.ability:
            fields.append(
                {"key": "ability_name", "label": "能力范围", "value": item.ability}
            )
        items.append(
            ProfileItem(
                label=item.name,
                detail=item.quote,
                disclosed_level_text=item.level,
                fields=fields,
                evidence=[
                    ProfileEvidence(
                        resume_id=str(owner),
                        revision=revision,
                        source_type="parse_snapshot",
                        record_id=item.snapshot_id,
                        snippet=item.quote,
                    )
                ],
            )
        )


def read_current_profile(
    connection: Connection,
    talent_id: int,
    *,
    evidence_only=False,
    include_assistance=True,
) -> TalentPortrait:
    """Read the published facts and reconstruct their dimensions with the same catalog snapshot."""
    row = _row(connection, talent_id)
    response = _base(row)
    if response.state != ProfileState.AVAILABLE:
        return response
    publication = current_publications(connection, [row]).get(talent_id)
    inputs = (
        freeze_inputs(
            connection, talent_id, published_manifest=publication["source_manifest"]
        )
        if publication
        else None
    )
    if inputs is None:
        response.state = ProfileState.UPDATE_PENDING
        response.message = _MESSAGES[response.state]
        return response
    inputs = restore_published_semantics(connection, publication, inputs)
    assessed_at = publication["assessed_at"]
    dimensions = generate_dimensions(inputs, assessed_at)
    summary = summarize(inputs, dimensions, assessed_at)
    corrected = bool(inputs.get("excluded_study_work"))
    if corrected:
        publication = dict(publication) | career_metrics(
            inputs, summary, assessed_at.date()
        )
    supplements = {
        (table, row["resume_id"], row["id"]): str(row["supplement_id"])
        for table, rows in inputs.get("facts", {}).items()
        for row in rows
        if row.get("supplement_id")
    }
    region_paths = inputs["knowledge"].get("region_paths", {})
    manifest = publication["source_manifest"]
    strengths, risks, risk_items, assistance = published_findings(
        connection, publication, include_assistance=include_assistance
    )
    labels = published_labels(connection, publication, inputs)
    contents = _portrait_contents(
        publication,
        dimensions,
        summary,
        supplements,
        region_paths=region_paths,
        risk_items=risk_items,
        evidence_only=evidence_only,
        labels=labels,
        recompute=corrected,
    )
    if inputs.get("read_pdf_disclosures"):
        _append_original_disclosures(connection, inputs, contents["dimensions"])
    contents["model_assistance"] = assistance
    contents["tags"] = portrait_tags(
        connection,
        talent_id,
        manifest,
        dimensions,
        summary,
        supplements,
        labels,
    )
    if evidence_only:
        if (
            not corrected
            and publication.get("generator_version") == PROFILE_GENERATOR_VERSION
        ):
            contents["risks"] = risks
        return response.model_copy(update=contents)
    scores = (
        not corrected
        and (publication.get("build_meta") or {}).get("coverage_scores")
        or coverage_scores(inputs, dimensions)
    )
    contents["coverage_scores"] = [
        ProfileCoverageScore.model_validate(score) for score in scores
    ]
    match_facts = (
        read_published_match_facts(
            connection,
            publication["profile_id"],
            publication["profile_version"],
            include_work_evidence=False,
        )
        if not corrected and publication.get("facet_version") is not None
        else None
    )
    contents["occupational_facts"] = (
        match_facts.occupational_facts
        if match_facts is not None
        else occupational_facts(inputs, dimensions, assessed_at)
    )
    if corrected or publication.get("generator_version") != PROFILE_GENERATOR_VERSION:
        # The same frozen source can be rendered with the latest wording until the worker republishes it.
        contents["summary_text"] = _MASK.text(summary["summary_text"])
    else:
        if not any(heading_only(item.title) for item in strengths):
            contents["strengths"] = strengths
        contents["risks"] = risks
    return response.model_copy(update=contents)


def rebuild_profile(
    engine: Engine, talent_id: int, request: RebuildPortrait, actor: str
) -> TalentPortrait:
    with search_transaction(engine) as connection:
        lock_talents(connection, [talent_id])
        row = _row(connection, talent_id)
        response = _base(row)
        if (response.talent_version, response.profile_version) != (
            request.expected_talent_version,
            request.expected_profile_version,
        ):
            raise BusinessError(
                ErrorCode.VERSION_CONFLICT, "人才档案或画像版本已更新，请刷新后再试"
            )
        if not response.primary_resume_id or row["state"] != TalentState.ACTIVE:
            raise BusinessError(ErrorCode.TALENT_PROFILE_INELIGIBLE)
        if row["profile_state"] in (ProfileState.PENDING, ProfileState.UPDATE_PENDING):
            return response
        mark_profile_pending(connection, talent_id, actor)
        write_operation_log(
            connection,
            "talent",
            talent_id,
            action="请求重新生成人才画像",
            reason=_MASK.text(request.reason),
            actor=actor,
        )
        return _base(_row(connection, talent_id))
