"""Public, source-backed fields and compact previews of a published edition."""

from app.common.util.resume_contact_mask import ResumeContactMask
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


def item_fields(item):
    facts = item.get("facts") or {}
    entries = [
        ("kind", "记录类型", _KINDS.get(item.get("kind"))),
        ("period", "经历期间", experience_period(facts)),
    ]
    for key, label in _FIELDS.items():
        value = facts.get(key)
        if value is not None and value != "":
            if key in _CHOICES:
                value = _CHOICES[key].get(value)
            entries.append((key, label, value))
    return [
        {"key": key, "label": label, "value": _MASK.text(str(value))}
        for key, label, value in entries
        if value is not None and value != ""
    ]


def directory_preview(dimensions, assessment):
    facets = []
    for key, label in DIMENSION_LABELS.items():
        items = dimensions[key]
        values = dict.fromkeys(_MASK.text(item["label"]) for item in items)
        facets.append(
            {
                "key": key,
                "label": label,
                "count": len(items),
                "values": list(values)[:FACET_LIMIT],
            }
        )
    risk = None
    if assessment:
        checks = assessment["checks"]
        labels = [check["label"] for check in checks if check["status"] == "triggered"]
        risk = {
            "assessed_on": assessment["assessed_on"],
            "triggered_count": len(labels),
            "insufficient_count": sum(
                check["status"] == "insufficient" for check in checks
            ),
            "labels": labels,
        }
    return {"facets": facets, "risk": risk}
