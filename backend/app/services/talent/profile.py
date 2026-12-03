"""Read the current portrait and request a rebuild under the talent lock."""

from sqlalchemy import Connection, Engine

from app.common.constants.talent_constants import PROFILE_GENERATOR_VERSION
from app.common.enums.talent_enums import ProfileState, TalentState
from app.common.util.database_util import one
from app.common.util.datetime_util import api_time
from app.common.util.people_actions import people_actions
from app.common.util.resume_contact_mask import ResumeContactMask
from app.dao.system import write_operation_log
from app.dao.talent_construction import lock_talents, mark_profile_pending
from app.dao.talent_profile import freeze_inputs
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.models.talent import talent
from app.schemas.talent_profile import (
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
    TalentPortrait,
)
from app.services.resume.dictionary import region_dictionary_labels
from app.services.talent.directory import _select_summary, _visible_talents
from app.services.talent.profile_coverage import coverage_scores
from app.services.talent.profile_dimensions import generate_dimensions
from app.services.talent.profile_display import (
    CAREER_FIELDS,
    DIMENSION_LABELS,
    item_fields,
    published_tags_and_strengths,
)
from app.services.talent.profile_findings import summarize
from app.services.talent.profile_visibility import current_publications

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


def _portrait_contents(
    publication: dict,
    dimensions: dict,
    summary: dict,
    supplements=None,
    *,
    region_paths=None,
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
        groups.append(
            ProfileDimension(
                key=key,
                label=label,
                items=items,
                basis=_MASK.text(metric["basis"]),
                score=metric["score"] if items else None,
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
        for row in summary.get("feature_groups", [])
    }
    assessment = summary.get("risk_assessment")
    risk_assessment = None
    if assessment is not None and assessment["rule_version"] == publication.get(
        "risk_rule_version"
    ):
        risk_assessment = ProfileRiskAssessment(
            rule_version=assessment["rule_version"],
            assessed_on=assessment["assessed_on"],
            checks=[
                {
                    "key": check["key"],
                    "label": check["label"],
                    "status": check["status"],
                    "basis": _MASK.text(check["basis"]),
                    "items": findings(check["items"]),
                    "context_items": findings(check.get("context_items", [])),
                }
                for check in assessment["checks"]
            ],
        )
    return {
        **{
            key: float(publication[key])
            if key.endswith(("years", "months"))
            else publication[key]
            for key in CAREER_FIELDS
            if publication.get(key) is not None
        },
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


def get_profile(engine: Engine, talent_id: int) -> TalentPortrait:
    with engine.connect() as connection:
        return read_current_profile(connection, talent_id)


def read_current_profile(connection: Connection, talent_id: int) -> TalentPortrait:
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
    assessed_at = publication["assessed_at"]
    dimensions = generate_dimensions(inputs, assessed_at)
    summary = summarize(inputs, dimensions, assessed_at)
    supplements = {
        (table, row["resume_id"], row["id"]): str(row["supplement_id"])
        for table, rows in inputs.get("facts", {}).items()
        for row in rows
        if row.get("supplement_id")
    }
    expected_regions = {
        code
        for item in dimensions["intent"]
        if (code := item.get("facts", {}).get("expected_city_code"))
    }
    region_paths = region_dictionary_labels(connection, expected_regions).get(
        "regionPath", {}
    )
    contents = _portrait_contents(
        publication, dimensions, summary, supplements, region_paths=region_paths
    )
    scores = publication["source_manifest"].get("coverage_scores") or coverage_scores(
        inputs, dimensions
    )
    contents["coverage_scores"] = [
        ProfileCoverageScore.model_validate(score) for score in scores
    ]
    tags, strengths = published_tags_and_strengths(
        connection, talent_id, publication["source_manifest"]
    )
    contents["tags"] = tags
    if publication.get("generator_version") != PROFILE_GENERATOR_VERSION:
        # The same frozen source can be rendered with the latest wording until the worker republishes it.
        contents["summary_text"] = _MASK.text(summary["summary_text"])
    elif strengths or "knowledge" in publication["source_manifest"]:
        order = {
            (rec["code"], rec["title"]): i for i, rec in enumerate(summary["strengths"])
        }
        contents["strengths"] = sorted(
            strengths, key=lambda rec: order.get((rec.code, rec.title), len(order))
        )
    return response.model_copy(update=contents)


def rebuild_profile(
    engine: Engine, talent_id: int, request: RebuildPortrait, actor: str
) -> TalentPortrait:
    with engine.begin() as connection:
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
