"""Public, source-backed fields and compact fact fields of a published portrait."""

from sqlalchemy import and_, or_, select

from app.common.util.resume_contact_mask import ResumeContactMask
from app.common.util.resume_text_util import resume_lookup_key
from app.models.knowledge import (
    RESUME_MAPPING_SUBJECT,
    TALENT_MAPPING_SUBJECT,
    kb_mapping_occurrence,
)
from app.models.talent import (
    talent_profile_evidence,
    talent_profile_finding,
    talent_profile_tag,
)
from app.schemas.talent_profile import (
    ProfileEvidence,
    ProfileFinding,
    ProfileTag,
    ProfileTagReview,
)
from app.services.talent.profile_dimensions import experience_period

DIMENSION_LABELS = {
    "education": "基本信息",
    "intent": "求职意向",
    "industry_company": "行业与企业",
    "position_function": "岗位与职能",
    "experience": "经历与项目",
    "credential_language": "证书与语言",
    "skill_method": "技能与方法",
}
FACET_LIMIT = 2
TAG_CATEGORIES = {
    1: ("兴趣爱好", None),
    2: ("岗位", "position_function"),
    3: ("职位类型", "position_function"),
    4: ("经历行业", "industry_company"),
    5: ("企业行业", "industry_company"),
    6: ("职能", "position_function"),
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
}
CAREER_FIELDS = (
    "seniority_level",
    "total_work_years",
    "management_years",
    "avg_tenure_months",
    "job_change_count",
)
_TAG_CATALOG = {
    2: "position",
    3: "position",
    4: "industry",
    5: "industry",
    6: "function",
    7: "skill",
    8: "school",
    9: "major",
    10: "company",
    11: "skill",
    12: "language",
    13: "certificate",
    16: "ethnicity",
}
_MASK = ResumeContactMask([])
_KINDS = {
    "position": "岗位",
    "function": "职能",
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
}
# Only these occupational fields can leave a frozen payload through this view.
_FIELDS = {
    "raw": "简历原词",
    "school_name": "就读院校",
    "major_name": "专业",
    "degree_name": "学位或学历原文",
    "education_level": "学历层次",
    "is_full_time": "全日制学习",
    "coursework": "课程",
    "activity_description": "在校经历",
    "company_name": "企业",
    "parent_company_name": "所属任职公司",
    "department_name": "部门",
    "employment_type": "雇佣类型",
    "position_title": "职位",
    "role_name": "承担角色",
    "industry_name": "行业",
    "function_name": "职能",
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
    "expected_function": "期望职能",
    "expected_job_type": "工作性质",
    "salary_text": "期望薪资原文",
    "salary_min": "薪资下限",
    "salary_max": "薪资上限",
    "salary_currency": "薪资币种",
    "salary_period": "计薪周期",
    "salary_months": "计薪月数",
    "notice_period_days": "到岗所需天数",
    "expected_position_concept_code": "期望岗位编码",
    "expected_industry_concept_code": "期望行业编码",
    "expected_function_concept_code": "期望职能编码",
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
    "is_full_time": {0: "否", 1: "是"},
    "employment_type": {
        1: "全职",
        2: "兼职",
        3: "实习",
        4: "外包或派遣",
        5: "自由职业",
    },
    "expected_job_type": {1: "全职", 2: "兼职", 3: "实习", 4: "不限"},
    "salary_period": {1: "按月", 2: "按年", 3: "按日", 4: "按小时"},
    "origin": {
        "experience": "经历原文",
        "company_directory": "企业目录",
        "project_context": "项目业务场景",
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


def published_tags_and_strengths(connection, owner, manifest):
    """Read each published label and statement with its target-specific evidence."""
    revisions = {row["resume_id"]: row["revision"] for row in manifest["sources"]}
    proof = talent_profile_evidence.c

    def records(model, columns, *filters):
        c = model.c
        query = (
            select(
                c.id,
                *columns,
                proof.source_type,
                proof.source_record_id,
                proof.source_resume_id,
                proof.evidence_snippet,
                proof.supplement_id,
                proof.confidence,
            )
            .select_from(
                model.outerjoin(
                    talent_profile_evidence,
                    and_(
                        proof.talent_id == c.talent_id,
                        proof.item_type == model.name,
                        proof.item_id == c.id,
                        proof.is_deleted == 0,
                    ),
                )
            )
            .where(c.talent_id == owner, c.is_deleted == 0, *filters)
            .order_by(c.id, proof.id)
        )
        entries = {}
        for row in connection.execute(query).mappings():
            _, evidence = entries.setdefault(row["id"], (row, []))
            resume_id = row["source_resume_id"]
            if resume_id in revisions and row["evidence_snippet"]:
                evidence.append(
                    ProfileEvidence(
                        resume_id=str(resume_id),
                        revision=revisions[resume_id],
                        source_type=row["source_type"],
                        record_id=str(row["source_record_id"]),
                        snippet=_MASK.text(row["evidence_snippet"]),
                        supplement_id=str(row["supplement_id"])
                        if row["supplement_id"]
                        else None,
                        confidence=row["confidence"],
                    )
                )
        return entries.values()

    t = talent_profile_tag.c
    tags = [
        ProfileTag(
            tag_type=row["tag_type"],
            category=TAG_CATEGORIES.get(row["tag_type"], ("其他", None))[0],
            name=_MASK.text(row["tag_name"]),
            concept_code=row["concept_code"],
            evidence=evidence,
            attributes=row["attribute_json"] or [],
        )
        for row, evidence in records(
            talent_profile_tag,
            (t.tag_type, t.tag_name, t.concept_code, t.attribute_json),
        )
    ]
    if "knowledge" in manifest and any(not tag.concept_code for tag in tags):
        c = kb_mapping_occurrence.c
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
    f = talent_profile_finding.c
    strengths = [
        ProfileFinding(
            code=row["finding_code"],
            title=_MASK.text(row["title"]),
            detail=_MASK.text(row["finding_text"]),
            evidence=evidence,
        )
        for row, evidence in records(
            talent_profile_finding,
            (f.finding_code, f.title, f.finding_text),
            f.finding_type == 1,
        )
        if evidence
    ]
    return tags, strengths
