"""Public, source-backed fields and compact fact fields of a published portrait."""

from sqlalchemy import and_, or_, select

from app.common.constants.talent_constants import CONFIDENCE_ONLY_EXPERIENCE_CATALOGS
from app.common.util.project_industry_context import employer_nature_label
from app.common.util.resume_contact_mask import ResumeContactMask
from app.common.util.resume_text_util import resume_lookup_key
from app.models.knowledge import (
    RESUME_MAPPING_SUBJECT,
    TALENT_MAPPING_SUBJECT,
    ops_kb_mapping_occurrence,
)
from app.models.talent import (
    talent_portrait_evidence,
    talent_portrait_finding,
    talent_portrait_signal,
)
from app.schemas.talent.profile import (
    ProfileEvidence,
    ProfileFinding,
    ProfileTag,
    ProfileTagReview,
)
from app.schemas.talent.profile_assistance import (
    AssistanceEvidence,
    AssistanceItem,
    ProfileAssistance,
)
from app.services.talent.profile.dimensions import (
    ADMISSION_MODES,
    STUDY_MODES,
    experience_period,
)
from app.services.talent.profile.labels import (
    KINDS,
    Label,
    accepted,
    clips,
    extract_labels,
)

TAG_CATEGORIES = {
    1: ("兴趣爱好", None),
    2: ("岗位", "position"),
    3: ("岗位类型", "position"),
    4: ("经历行业", "industry_company"),
    5: ("企业行业", "industry_company"),
    7: ("经验", "experience"),
    8: ("院校", "education"),
    9: ("专业", "education"),
    10: ("企业", "industry_company"),
    11: ("技能", "skill_method"),
    12: ("语言", "credential_language"),
    13: ("证书", "credential_language"),
    14: ("院校属性", "education"),
    15: ("企业榜单", "industry_company"),
    16: ("民族", None),
    17: ("用工形式", "experience"),
    18: ("协作与交付", "experience"),
    19: ("成果", "experience"),
    20: ("岗位实践", "experience"),
}
CAREER_FIELDS = (
    "seniority_level",
    "total_work_months",
    "total_work_basis",
    "management_months",
    "avg_tenure_months",
    "job_change_count",
)
_TAG_CATALOG = {
    2: "position",
    3: "position",
    4: "industry",
    5: "industry",
    7: "skill",
    8: "school",
    9: "major",
    10: "company",
    11: "skill",
    12: "language",
    13: "certificate",
    16: "ethnicity",
}
_RECALL_TAG_CATALOG = {
    kind: _TAG_CATALOG[kind] for kind in (2, 3, 4, 5, 7, 9, 11, 12, 13)
} | {18: "experience", 20: "experience"}
_MASK = ResumeContactMask([])
_KINDS = {
    "position": "岗位",
    "industry": "行业",
    "company": "企业",
    "work": "任职",
    "project": "项目",
    "education": "教育经历",
    "language": "语言",
    "certificate": "证书",
    "award": "荣誉",
    "intent": "主求职意向",
    "skill": "技能",
    "method": "方法",
    "tool": "工具",
    "skill_use": "实践记录",
    "skill_declared": "技能",
}
# Only these occupational fields can leave a frozen payload through this view.
_FIELDS = {
    "raw": "简历原词",
    "school_name": "就读院校",
    "major_name": "专业",
    "degree_name": "学位或学历原文",
    "education_level": "学历层次",
    "is_full_time": "学习方式",
    "is_unified_admission": "招生方式",
    "coursework": "课程",
    "activity_description": "在校经历",
    "company_name": "企业",
    "parent_company_name": "所属任职公司",
    "department_name": "部门",
    "employment_type": "雇佣类型",
    "position_title": "岗位",
    "role_name": "承担角色",
    "industry_name": "行业",
    "employer_nature": "企业属性",
    "work_city": "工作城市",
    "team_size": "团队人数",
    "project_name": "项目",
    "responsibilities": "职责",
    "work_content": "工作内容",
    "project_content": "项目内容",
    "work_achievements": "工作成果",
    "project_achievements": "项目成果",
    "tech_stack": "技术栈",
    "origin": "行业依据",
    "usage": "实践原文",
    "skill_name": "技能原名",
    "years_of_experience": "披露使用年数",
    "last_used_date": "最近使用日期",
    "language_name": "语言原名",
    "ability_name": "使用能力",
    "proficiency_text": "披露等级",
    "certificate_name": "证书原名",
    "award_name": "荣誉原名",
    "issuer_name": "颁发机构",
    "issued_on": "发证日期",
    "awarded_on": "获奖日期",
    "valid_from": "有效起始日",
    "valid_until": "有效截止日",
    "description": "说明",
    "expected_title": "期望岗位",
    "expected_city": "期望城市",
    "expected_industry": "期望行业",
    "expected_job_type": "工作性质",
    "salary_text": "期望薪资原文",
    "salary_min": "薪资下限",
    "salary_max": "薪资上限",
    "salary_currency": "薪资币种",
    "salary_period": "计薪周期",
    "salary_months": "计薪月数",
    "notice_period_days": "到岗所需天数",
    "available_on": "最早到岗日期",
    "work_arrangement": "工作安排",
    "preference_note": "限制与偏好",
    "preference": "意向偏好",
    "is_primary": "主要意向",
    "reported_on": "意向披露日期",
    "night_shift_acceptance": "夜班",
    "rotating_shift_acceptance": "轮班",
    "travel_acceptance": "出差",
    "on_site_assignment_acceptance": "驻场",
    "max_travel_days_per_month": "每月最多出差天数",
    "expected_position_concept_code": "期望岗位编码",
    "expected_industry_concept_code": "期望行业编码",
    "expected_city_code": "期望城市编码",
}
_CHOICES = {
    "education_level": {
        1: "高中及以下",
        2: "大专",
        3: "本科",
        4: "硕士",
        5: "博士",
        6: "其他学历",
    },
    "is_full_time": STUDY_MODES,
    "is_unified_admission": ADMISSION_MODES,
    "employment_type": {
        1: "全职",
        2: "兼职",
        3: "实习",
        4: "外包或派遣",
        5: "自由职业",
    },
    "expected_job_type": {1: "全职", 2: "兼职", 3: "实习", 4: "不限"},
    "salary_period": {1: "按月", 2: "按年", 3: "按日", 4: "按小时"},
    "preference": {
        "preferred": "首选",
        "acceptable": "可接受",
        "excluded": "明确排除",
        "unspecified": "尚未表态",
    },
    "is_primary": {0: "否", 1: "是"},
    **{
        key: {0: "不接受", 1: "接受"}
        for key in (
            "night_shift_acceptance",
            "rotating_shift_acceptance",
            "travel_acceptance",
            "on_site_assignment_acceptance",
        )
    },
    "origin": {
        "experience": "经历原文",
        "company_directory": "企业目录",
        "project_context": "项目业务场景",
        "archive_semantic": "归档语义候选",
        "talent_semantic": "画像语义候选",
    },
}


def item_fields(item, *, region_paths=None):
    facts = item.get("facts") or {}
    entries = [
        ("kind", "记录类型", _KINDS.get(item.get("kind"))),
        ("period", "经历期间", experience_period(facts)),
    ]
    for key, label in _FIELDS.items():
        value = facts.get(key)
        if key == "expected_city" and region_paths:
            value = region_paths.get(facts.get("expected_city_code")) or value
        if value is not None and value != "":
            if key in _CHOICES:
                value = _CHOICES[key].get(value)
            entries.append((key, label, value))
    return [
        {"key": key, "label": label, "value": _MASK.text(str(value))}
        for key, label, value in entries
        if value is not None and value != ""
    ]


def _tag_groups(dimensions, summary):
    """Group display labels across their source-backed dimension entries."""
    groups = {}
    projections = [
        (projection["values"], item["evidence"], projection.get("snippet"))
        for items in dimensions.values()
        for item in items
        for projection in item.get("projections", ())
        if projection["kind"] == "tag"
    ]
    projections.extend(
        (tag["values"], tag["evidence"], None)
        for tag in summary.get("derived_tags", ())
    )
    for values, refs, snippet in projections:
        if values["tag_type"] in (4, 5) and employer_nature_label(values["tag_name"]):
            continue
        code = values.get("concept_code")
        key = values["tag_type"], code, None if code else values["tag_name"].casefold()
        _, evidence, attributes = groups.setdefault(key, (values, {}, []))
        for ref in refs:
            location = (
                ref["source_type"],
                ref["source_resume_id"],
                ref["source_record_id"],
            )
            if location not in evidence:
                evidence[location] = ref | {"snippet": snippet} if snippet else ref
        attributes.extend(
            attr for attr in values.get("attribute_json", ()) if attr not in attributes
        )
    return groups.values()


def occupation_preview(dimensions, summary):
    """Project the published occupational labels into three compact directory cells."""
    by_type = {}
    for values, evidence, _ in _tag_groups(dimensions, summary):
        if evidence:
            by_type.setdefault(values["tag_type"], []).append(
                _MASK.text(values["tag_name"])
            )

    def labels(types, limit):
        return list(
            dict.fromkeys(label for kind in types for label in by_type.get(kind, ()))
        )[:limit]

    return {
        "industries": labels((4, 5), 2),
        "positions": labels((2,), 2),
        "profile_role_tags": labels((3, 7, 18, 19, 17, 11, 13, 12), 4),
    }


def recall_tags(dimensions, summary):
    """Return source-backed occupational labels for candidate retrieval."""
    for values, evidence, _ in _tag_groups(dimensions, summary):
        if evidence and (catalog := _RECALL_TAG_CATALOG.get(values["tag_type"])):
            yield catalog, values, evidence


def portrait_tags(
    connection, owner, manifest, dimensions, summary, supplements, labels=()
):
    revisions = {row["resume_id"]: row["revision"] for row in manifest["sources"]}
    tags = []
    for values, evidence, attributes in _tag_groups(dimensions, summary):
        proofs = [
            ProfileEvidence(
                resume_id=str(resume_id),
                revision=revisions[resume_id],
                source_type=source_type,
                record_id=str(record_id),
                snippet=_MASK.text(ref["snippet"]),
                supplement_id=supplements.get((source_type, resume_id, record_id)),
                confidence=ref.get("confidence"),
            )
            for (source_type, resume_id, record_id), ref in evidence.items()
            if resume_id in revisions
        ]
        if proofs:
            tags.append(
                ProfileTag(
                    tag_type=values["tag_type"],
                    category=TAG_CATEGORIES.get(values["tag_type"], ("其他", None))[0],
                    name=_MASK.text(values["tag_name"]),
                    concept_code=values.get("concept_code"),
                    evidence=proofs,
                    attributes=attributes,
                )
            )
    for label in labels:
        if not label.catalog:
            continue
        clip = label.clip
        tag_type = 11
        proof = ProfileEvidence(
            resume_id=str(clip.resume),
            revision=revisions[clip.resume],
            record_id=str(clip.record),
            source_type=clip.table,
            snippet=clip.text,
            supplement_id=supplements.get((clip.table, clip.resume, clip.record)),
        )
        if any(
            tag.tag_type == tag_type
            and tag.name == label.name
            and any(
                (ref.resume_id, ref.source_type, ref.record_id)
                == (proof.resume_id, proof.source_type, proof.record_id)
                for ref in tag.evidence
            )
            for tag in tags
        ):
            continue
        tags.append(
            ProfileTag(
                tag_type=tag_type,
                category=TAG_CATEGORIES[tag_type][0],
                name=label.name,
                concept_code=label.reference,
                evidence=[proof],
            )
        )
    _tag_reviews(connection, owner, manifest, revisions, tags)
    return tags


def _tag_reviews(connection, owner, manifest, revisions, tags):
    if "knowledge" in manifest and any(not tag.concept_code for tag in tags):
        c = ops_kb_mapping_occurrence.c
        origins = manifest.get("resume_review_sources", {})
        scopes = [and_(c.subject_type == TALENT_MAPPING_SUBJECT, c.subject_id == owner)]
        if origins:
            scopes.append(
                and_(
                    c.subject_type == RESUME_MAPPING_SUBJECT,
                    c.subject_id.in_(revisions),
                    c.id.in_([int(key) for key in origins]),
                )
            )
        query = (
            select(
                c.id,
                c.subject_id,
                c.subject_type,
                c.source_resume_id,
                c.source_field,
                c.catalog,
                c.term_key,
                c.path,
                c.status,
            )
            .where(or_(*scopes), c.is_active.is_(True))
            .order_by(c.id)
        )
        review_by_source = {}
        for row in connection.execute(query):
            if row.subject_type == RESUME_MAPPING_SUBJECT:
                resume_id = row.subject_id
                source = origins[str(row.id)]
            else:
                resume_id = row.source_resume_id
                source = row.source_field
            if resume_id in revisions:
                key = str(resume_id), source, row.catalog, row.term_key
                review_by_source[key] = ProfileTagReview(
                    resume_id=str(resume_id), path=row.path, status=row.status
                )
        for tag in tags:
            if tag.concept_code:
                continue
            for ref in tag.evidence:
                key = (
                    ref.resume_id,
                    f"{ref.source_type}.{ref.record_id}",
                    _TAG_CATALOG.get(tag.tag_type),
                    resume_lookup_key(tag.name),
                )
                if key in review_by_source:
                    tag.review = review_by_source[key]
                    break


def _published_records(
    connection, model, kind, publication, *filters, include_snapshot=False
):
    proof, c = talent_portrait_evidence.c, model.c
    revisions = {
        row["resume_id"]: row["revision"]
        for row in publication["source_manifest"]["sources"]
    }
    supplements = set(publication["source_manifest"].get("supplement_ids", ()))
    entries = {}
    query = (
        select(
            *c,
            proof.source_type,
            proof.source_record_id,
            proof.source_resume_id,
            proof.source_revision,
            proof.redacted_snippet,
            proof.supplement_id,
            proof.source_field,
            proof.source_locator,
            proof.evidence_role,
            *(
                [proof.parse_snapshot_id.label("proof_snapshot_id")]
                if include_snapshot
                else []
            ),
        )
        .select_from(
            model.outerjoin(
                talent_portrait_evidence,
                and_(
                    proof.profile_id == c.profile_id,
                    proof.profile_version == c.profile_version,
                    proof.target_kind == kind,
                    proof.target_id == c.id,
                    proof.is_deleted == 0,
                ),
            )
        )
        .where(
            c.profile_id == publication["profile_id"],
            c.profile_version == publication["profile_version"],
            c.is_deleted == 0,
            *filters,
        )
        .order_by(c.id, proof.id)
    )
    for row in connection.execute(query).mappings():
        _, evidence = entries.setdefault(row["id"], (row, []))
        resume_id = row["source_resume_id"]
        if (
            resume_id in revisions
            and row["source_revision"] == revisions[resume_id]
            and (row["supplement_id"] is None or row["supplement_id"] in supplements)
            and row["redacted_snippet"]
        ):
            evidence.append(row)
    return entries.values()


def _public_evidence(row):
    return {
        "resume_id": str(row["source_resume_id"]),
        "revision": row["source_revision"],
        "record_id": str(row["source_record_id"]),
        "source_type": row["source_type"],
        "supplement_id": str(row["supplement_id"]) if row["supplement_id"] else None,
        "snippet": _MASK.text(row["redacted_snippet"]),
    }


def published_labels(connection, publication, inputs):
    """Read only this edition and verify its clips against still-adopted source rows."""
    meta = (publication.get("build_meta") or {}).get("labels")
    if not meta:
        return extract_labels(inputs)
    # Editions built before recovery never saw the missing source segment.
    # Restrict the read-time supplement to that segment and keep reviewed bindings.
    recovered = (
        [label for label in extract_labels(inputs) if label.clip.restored]
        if inputs.get("label_work_proofs")
        and meta.get("version") == "experience-labels-1"
        else []
    )
    if not meta.get("count"):
        return recovered
    s = talent_portrait_signal.c
    known = {(clip.scope, clip.field, clip.text): clip for clip in clips(inputs)}
    labels = []
    for row, evidence in _published_records(
        connection,
        talent_portrait_signal,
        "signal",
        publication,
        s.signal_type == "profile_label",
        s.publish_status == "context",
        include_snapshot=True,
    ):
        details = row["details_json"] or {}
        if details.get("kind") not in KINDS or not isinstance(details.get("name"), str):
            continue
        for ref in evidence:
            scope = f"{ref['source_resume_id']}/{ref['source_type']}/{ref['source_record_id']}"
            clip = known.get((scope, ref["source_field"], ref["redacted_snippet"]))
            if not clip or scope != row["scope_key"]:
                continue
            if clip.restored and clip.snapshot_id != ref["proof_snapshot_id"]:
                continue
            label = Label(
                clip,
                details["kind"],
                details["name"],
                bool(details.get("inferred")),
                row["method"],
                row["concept_code"],
            )
            if accepted(label):
                labels.append(label)
                break
    seen = {label.key for label in labels}
    return labels + [label for label in recovered if label.key not in seen]


def restore_published_semantics(connection, publication, inputs, *, contexts=None):
    """Reattach accepted experience evidence and its contextual inferences."""
    s = talent_portrait_signal.c
    candidates, blockers = {}, {}
    for row, evidence in _published_records(
        connection,
        talent_portrait_signal,
        "signal",
        publication,
        s.method == "LLM",
        s.signal_type != "profile_label",
    ):
        if not evidence:
            continue
        key, details = row["scope_key"], row["details_json"] or {}
        relation, catalog, code = (
            row["relation_type"],
            row["catalog_type"],
            row["concept_code"],
        )
        if row["signal_type"] == "skill_context" or relation == "team_environment":
            terms = {
                resume_lookup_key(details[name])
                for name in ("rawTerm", "lookupTerm", "name")
                if details.get(name)
            }
            blockers.setdefault(key, set()).update(terms)
        if contexts is not None and row["signal_type"] == "skill_context":
            proof = evidence[0]
            entry = contexts.setdefault(
                key,
                {
                    "source": {
                        "resumeId": str(proof["source_resume_id"]),
                        "sourceType": proof["source_type"],
                        "recordId": str(proof["source_record_id"]),
                        "revision": proof["source_revision"],
                    },
                    "diagnostics": [],
                },
            )
            entry["diagnostics"].append(
                details
                | {
                    "catalog": catalog,
                    "relation": relation,
                    "status": row["value_code"],
                    "evidence": [
                        {
                            "field": ref["source_field"],
                            "location": ref["source_locator"],
                            "origin": "original"
                            if ref["evidence_role"] == "original"
                            else "structured",
                            "snippet": ref["redacted_snippet"],
                        }
                        for ref in evidence
                    ],
                }
            )
        if not code or not (
            row["publish_status"] == "published"
            or (row["publish_status"] == "context" and details.get("inferred") is True)
        ):
            continue
        scores = {"confidence": float(row["confidence"])}
        if catalog not in CONFIDENCE_ONLY_EXPERIENCE_CATALOGS:
            scores["relevance"] = float(row["relevance"])
        candidates.setdefault(key, []).append(
            details
            | {
                "catalog": catalog,
                "conceptCode": code,
                "relation": relation,
                **scores,
                "evidence": [
                    {
                        "field": ref["source_field"],
                        "location": ref["source_locator"],
                        "origin": "original"
                        if ref["evidence_role"] == "original"
                        else "structured",
                        "snippet": ref["redacted_snippet"],
                    }
                    for ref in evidence
                ],
            }
        )
    knowledge = dict(inputs["knowledge"])
    if candidates:
        knowledge["talent_semantics"] = candidates
        for entries in candidates.values():
            for item in entries:
                lane, code = item["catalog"], item["conceptCode"]
                knowledge[lane] = dict(knowledge.get(lane, {}))
                knowledge[lane].setdefault(
                    code,
                    {
                        "label": item["name"],
                        "reference": code,
                        "qualifier": item.get("qualifier"),
                    },
                )
    if blockers:
        knowledge["talent_nonpractice_terms"] = {
            key: sorted(values) for key, values in blockers.items()
        }
    return inputs | {"knowledge": knowledge}


def published_findings(connection, publication, *, include_assistance=True):
    """Read versioned findings and reconstruct the existing public assistance envelope."""
    f = talent_portrait_finding.c
    records = sorted(
        _published_records(
            connection,
            talent_portrait_finding,
            "finding",
            publication,
            f.finding_type.in_((1, 2, 4) if include_assistance else (1, 2)),
        ),
        key=lambda entry: (entry[0]["display_order"] or 0, entry[0]["id"]),
    )
    strengths, risks, risk_items, advice = [], [], {}, []
    for row, evidence in records:
        if not evidence:
            continue
        kind = row["finding_type"]
        if kind == 4:
            refs = [
                AssistanceEvidence(
                    **_public_evidence(ref),
                    field=ref["source_field"] or "description",
                    location=ref["source_locator"],
                )
                for ref in evidence[:4]
            ]
            advice.append(
                AssistanceItem(
                    task=row["producer_key"],
                    category=row["finding_code"],
                    title=_MASK.text(row["title"]),
                    detail=_MASK.text(row["finding_text"]),
                    evidence=refs,
                )
            )
            continue
        finding = ProfileFinding(
            code=row["finding_code"],
            title=_MASK.text(row["title"]),
            detail=_MASK.text(row["finding_text"]),
            evidence=[ProfileEvidence(**_public_evidence(ref)) for ref in evidence],
        )
        if kind == 1:
            strengths.append(finding)
        elif row["verdict"]:
            risk_items.setdefault(row["verdict"], []).append(finding)
        else:
            risks.append(finding)
    meta = (publication.get("build_meta") or {}).get("model_assistance")
    assistance = (
        ProfileAssistance.model_validate(meta | {"items": advice})
        if meta and include_assistance
        else None
    )
    return strengths, risks, risk_items, assistance
