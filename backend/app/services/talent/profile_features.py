"""Publish occupational features with the exact source and meaning of each claim."""

import re
from collections import defaultdict

from app.common.util.resume_contact_mask import ResumeContactMask
from app.services.talent.profile_dimensions import experience_period

GROUPS = {
    "education": "教育背景",
    "industry": "行业背景",
    "role": "岗位与职能",
    "skill": "技能与方法",
    "language": "语言与资质",
    "management": "管理与协作",
    "experience": "任职、项目与成果",
}
_LEVELS = {1: "了解", 2: "掌握", 3: "熟练", 4: "精通", 5: "专家"}
_EDUCATION = {
    1: "高中及以下",
    2: "大专",
    3: "本科",
    4: "硕士",
    5: "博士",
    6: "其他学历",
}
_SCHOOL_FLAGS = {"is_985": "985 工程", "is_211": "211 工程", "is_double": "双一流"}
_EXAM = re.compile(
    r"大学英语(?:四|六|4|6)级|英语(?:专业)?[四六八]级|CET[-－\s]?[46](?!\d)|TEM[-－\s]?[48](?!\d)|IELTS|TOEFL|雅思|托福|普通话水平测试|日本语能力测试",
    re.IGNORECASE,
)
_MASK = ResumeContactMask([])

# The subject must be the résumé author. Job titles, team size and object management
# (e.g. 管理仓库) alone do not provide team leadership evidence.
_COUNT = r"[一二两三四五六七八九十百\d]+(?:[-至到～~][一二两三四五六七八九十百\d]+)?\s*(?:余|多)?\s*(?:名|人|位)"
_STAFF = r"(?:工程师|设计师|开发人员|技术人员|员工|成员|同事|销售人员|下属|实习生|业务员|专员|学员)"
_TEAM = r"(?:[\u4e00-\u9fff]{0,5}?(?:团队成员|团队|小组|班组)|下属|部门员工)"
_MANAGES = re.compile(
    rf"^(?:本人|我)?(?:曾|独立|直接|全面|主要|牵头|负责|日常)*"
    rf"(?:管理|带领|带教|领导|组建并管理|指导)(?:了|过)?\s*"
    rf"(?P<target>(?:{_COUNT}\s*(?:的?{_TEAM}|{_STAFF})|{_TEAM}(?:[共约近有\s]*(?:{_COUNT}))?))"
)
_TEAM_RESPONSIBILITY = re.compile(
    rf"^(?:本人|我)?(?:主要|曾|全面)?负责(?P<target>(?:{_COUNT}的?)?{_TEAM})(?:的)?(?:日常|人员|绩效)?管理(?:工作)?(?:$|[，,。])"
)
_REPORTS = re.compile(rf"^(?:本人|我的)?直接下属[为共约有：:\s]*(?P<count>{_COUNT})")
_SCOPE = re.compile(_COUNT)
_TEAM_ARTIFACT = re.compile(
    r"^(?:的)?(?:负责人|主管|经理|设备|工具|文件|文档|档案|资料|名单|日程|日历|账号|帐号|邮箱|会议|数据|群聊|经费|预算|资产|考勤记录|招聘需求|管理系统|协作平台)"
)
_PROJECT_LEAD = re.compile(
    r"^(?:本人|我)?(?:独立|主要|全程|牵头|全面)*(?:牵头|主导|统筹)(?:了|开展)?[^，,；;。]{0,14}(?:项目|上线|交付|实施|活动)"
)
_COLLAB = re.compile(
    r"^(?:本人|我)?(?:负责|主动|参与)?(?:跨部门(?:协作|合作|协调)|协调(?:跨部门|多个部门|各部门)|与[^，,；;。]{1,15}(?:团队|部门)(?:共同|协作|合作|配合|协同))"
)
_NON_FACT = re.compile(
    r"岗位要求|岗位描述|任职资格|职位要求|任职要求|招聘要求|岗位职责要求|候选人需|应聘者|招聘具备|要求具备|应具备|需具备|计划|预计|目标是|目标为|力争|有望|希望|拟(?:于|在|将|完成)|尚未|未能|未曾|(?:从未|并未|没有)(?:管理|带领|直接下属)|不(?:负责|涉及)|无需|未达|不具备"
)
_BULLET = re.compile(r"^\s*(?:[•●◆-]|[（(]?\d{1,2}[、.．)）])\s*")
_RESULT = re.compile(
    r"(?:提升|降低|增长|减少|节省|缩短|下降|提高|增加|增至|降至|降到|达到|完成|获得|实现|累计)[^，。；\n]{0,18}\d+(?:\.\d+)?\s*(?:%|％|万[元人次]?|元|小时|天|次|单|件|项|人|个)"
)
_TENSE = re.compile(
    r"目标|预计|预期|力争|计划|拟定|争取|希望|预算|考核(?:指标|标准)|指标为|意向|要求|需要|未能|未达|尚未|有望"
)


def _text(value, limit=None):
    if value is None:
        return ""
    safe = _MASK.text(str(value).strip())
    return safe[: limit - 1] + "…" if limit and len(safe) > limit else safe


def _fields(*entries):
    return [
        {"key": key, "label": name, "value": text}
        for key, name, value in entries
        if (text := _text(value))
    ]


def _feature(group, basis, item, value, *, label=None, fields=(), refs=(), quote=None):
    evidence = item["evidence"]
    if quote:
        evidence = [evidence[0] | {"snippet": _text(quote, 500)}]
    return {
        "group_key": group,
        "basis": basis,
        "label": _text(label or item["label"]),
        "value": _text(value, 180),
        "fields": list(fields),
        "catalog_refs": list(refs),
        "historical": item.get("historical", False),
        "evidence": evidence,
    }


def _catalog(frozen, name, key):
    term = frozen["knowledge"].get(name, {}).get(str(key), {}) if key else {}
    refs = (
        [{"catalog": name, "reference": str(term["reference"]), "label": term["label"]}]
        if term
        else []
    )
    return term, refs


def _education(item, row, frozen):
    school, refs = _catalog(frozen, "school", row.get("school_id"))
    major, major_refs = _catalog(frozen, "major", row.get("major_concept_code"))
    degree = row.get("degree_name") or _EDUCATION.get(row.get("education_level"))
    subject = major.get("label") or row.get("major_name")
    attributes = [label for key, label in _SCHOOL_FLAGS.items() if school.get(key) == 1]
    fields = _fields(
        ("school", "就读院校", row.get("school_name")),
        ("degree", "学历或学位", degree),
        ("major", "专业", subject),
        ("period", "就读时间", experience_period(row)),
        ("coursework", "课程", row.get("coursework")),
        ("activities", "在校活动", row.get("activity_description")),
    )
    yield _feature(
        "education",
        "education_record",
        item,
        " · ".join(filter(None, (degree, subject))) or item["label"],
        fields=fields,
        refs=refs + major_refs,
    )
    if attributes:
        value = "、".join(attributes)
        yield _feature(
            "education",
            "school_directory",
            item,
            value,
            fields=_fields(("schoolAttributes", "院校目录属性", value)),
            refs=refs,
        )


def _industry(item, row, frozen):
    if item.get("kind") != "industry":
        return
    facts = item["facts"]
    origin = facts["origin"]
    catalog = origin == "company_directory"
    _, term_refs = _catalog(frozen, "industry", item.get("concept_code"))
    company, company_refs = _catalog(frozen, "company", row.get("company_id"))
    name = row.get("company_name") or company.get("label")
    yield _feature(
        "industry",
        {
            "experience": "resume_industry",
            "company_directory": "company_directory",
            "project_context": "project_context",
        }[origin],
        item,
        (facts.get("raw") if origin == "project_context" else name) or item["label"],
        refs=(company_refs if catalog else []) + term_refs,
        fields=_fields(
            ("company", "关联企业", name),
            ("project", "项目", row.get("project_name")),
            (
                "context",
                "项目业务场景原文",
                facts.get("raw") if origin == "project_context" else None,
            ),
            (
                "rawIndustry",
                "经历记载的行业",
                row.get("industry_name") if origin == "experience" else None,
            ),
        ),
    )


def _role(item, row, frozen):
    _, refs = _catalog(frozen, item["kind"], item.get("concept_code"))
    company, project = row.get("company_name"), row.get("project_name")
    raw = item["facts"].get("raw")
    yield _feature(
        "role",
        "role_record",
        item,
        company or project or raw or item["label"],
        refs=refs,
        fields=_fields(
            ("company", "任职企业", company),
            ("project", "项目", project),
            ("rawRole", "原文岗位或职能", raw),
        ),
    )


def _skills(item, row, frozen):
    _, refs = _catalog(frozen, "skill", item.get("concept_code"))
    if item.get("kind") == "skill_use":
        practice = item["facts"]["usage"]
        yield _feature(
            "skill",
            "skill_practice",
            item,
            practice,
            refs=refs,
            fields=_fields(
                ("practice", "实践记录", practice),
                ("company", "企业", row.get("company_name")),
                ("project", "项目", row.get("project_name")),
            ),
        )
        return
    skill_facts = item["facts"]
    level = (
        None
        if item.get("historical")
        else skill_facts.get("proficiency_text")
        or _LEVELS.get(skill_facts.get("proficiency_code"))
    )
    years = row.get("years_of_experience")
    yield _feature(
        "skill",
        "skill_declared",
        item,
        level or "简历技能记录",
        refs=refs,
        fields=_fields(
            ("level", "披露的熟练度", level),
            ("years", "披露的使用年限", f"{years} 年" if years is not None else None),
            ("lastUsed", "最近使用", row.get("last_used_date")),
        ),
    )


def _credentials(item, row, frozen):
    kind = item.get("kind")
    if kind == "language":
        _, refs = _catalog(frozen, "language", item.get("concept_code"))
        grade = row.get("proficiency_text") or _LEVELS.get(row.get("proficiency_code"))
        yield _feature(
            "language",
            "language_record",
            item,
            grade or "语言记录",
            refs=refs,
            fields=_fields(
                ("ability", "原文能力维度", row.get("ability_name")),
                ("level", "原文披露等级", grade),
                ("validUntil", "截止日期", row.get("valid_until")),
            ),
        )
        return
    _, refs = _catalog(frozen, "certificate", row.get("certificate_id"))
    raw = row.get("certificate_name") or row.get("award_name")
    basis = (
        "award"
        if kind == "award"
        else "exam_certificate"
        if _EXAM.search(raw or "")
        and not re.search("备考|培训|模拟|课程|报考", raw or "")
        else "credential"
    )
    yield _feature(
        "language",
        basis,
        item,
        raw or item["label"],
        refs=refs,
        fields=_fields(
            ("name", "原文名称", raw),
            ("issuer", "颁发单位", row.get("issuer_name")),
            ("issuedOn", "取得日期", row.get("issued_on") or row.get("awarded_on")),
            ("validFrom", "生效日期", row.get("valid_from")),
            ("validUntil", "截止日期", row.get("valid_until")),
        ),
    )


def _management(item, row, descriptions):
    size = row.get("team_size")
    if size and size > 0:
        yield _feature(
            "management",
            "team_context",
            item,
            f"所在团队 {size} 人",
            label="团队规模",
            fields=_fields(
                ("teamSize", "所在团队人数", size),
                ("company", "任职企业", row.get("company_name")),
            ),
            quote=f"团队人数 {size}",
        )
    seen = set()
    for description in descriptions:
        for sentence in re.split(r"[。！？；;\n]", description or ""):
            if _NON_FACT.search(sentence):
                continue
            for phrase in re.split(r"[,，]", sentence):
                phrase = _BULLET.sub("", phrase.strip())
                # A descriptive prefix is appropriate for these résumé sections only.
                phrase = re.sub(
                    r"^(?:团队管理|项目管理|团队协作|管理职责|团队建设|职责)[：:]\s*",
                    "",
                    phrase,
                )
                if not phrase or phrase in seen:
                    continue
                seen.add(phrase)
                scope = None
                if direct := _MANAGES.match(phrase):
                    if _TEAM_ARTIFACT.match(phrase[direct.end() :]):
                        continue
                    count = _SCOPE.search(direct["target"])
                    scope = count.group() if count else None
                    basis, label = "people_management", "带队或带教"
                elif assigned := _TEAM_RESPONSIBILITY.match(phrase):
                    count = _SCOPE.search(assigned["target"])
                    scope = count.group() if count else None
                    basis, label = "people_management", "团队管理"
                elif reports := _REPORTS.match(phrase):
                    basis, label, scope = (
                        "people_management",
                        "直接下属",
                        reports["count"],
                    )
                elif _PROJECT_LEAD.match(phrase):
                    basis, label = "project_lead", "项目统筹"
                elif _COLLAB.match(phrase):
                    basis, label = "collaboration", "跨团队协作"
                else:
                    continue
                if scope and re.match(r"0+\s*[人名位]", scope):
                    continue
                yield _feature(
                    "management",
                    basis,
                    item,
                    phrase,
                    label=label,
                    quote=phrase,
                    fields=_fields(
                        ("action", "实际行动", phrase),
                        ("managedScope", "原文涉及人数", scope),
                        (
                            "role",
                            "岗位或角色",
                            row.get("role_name") or row.get("position_title"),
                        ),
                        ("project", "项目", row.get("project_name")),
                        ("company", "企业", row.get("company_name")),
                    ),
                )


def _experience(item, row, frozen):
    job = item["kind"] == "work"
    activity = row.get("work_content" if job else "project_content")
    outcome = row.get("work_achievements" if job else "project_achievements")
    role = row.get("position_title") or row.get("role_name")
    company = row.get("company_name")
    fields = _fields(
        ("company", "企业", company),
        ("role", "岗位或角色", role),
        ("period", "时间", experience_period(row)),
        ("responsibilities", "职责", row.get("responsibilities")),
        ("activity", "实际工作" if job else "项目内容", activity),
        ("outcome", "成果原文", outcome),
        ("techStack", "技术栈", row.get("tech_stack")),
        ("teamSize", "所在团队人数", row.get("team_size")),
    )
    yield _feature(
        "experience",
        "work_record" if job else "project_record",
        item,
        " · ".join(dict.fromkeys(filter(None, (company, role, experience_period(row)))))
        or item["label"],
        fields=fields,
    )
    descriptions = (row.get("responsibilities"), activity, outcome)
    yield from _management(item, row, descriptions)
    # Results explicitly recorded as achievements may be qualitative. For duties,
    # accept only a stated measured outcome, never a target or hiring requirement.
    results = []
    for text in descriptions:
        for sentence in re.split(r"[。！？；;\n]", text or ""):
            sentence = sentence.strip()
            if (
                sentence
                and not _TENSE.search(sentence)
                and (text == outcome or _RESULT.search(sentence))
                and sentence not in results
            ):
                results.append(sentence)
    for result in results:
        yield _feature(
            "experience",
            "outcome",
            item,
            result,
            label=item["label"],
            quote=result,
            fields=_fields(
                ("outcome", "成果原文", result),
                ("company", "企业", company),
                ("project", "项目", row.get("project_name")),
                ("role", "岗位或角色", role),
            ),
        )


def occupational_features(frozen, dimensions, assessed_at):
    rows = {
        (table, row["resume_id"], row["id"]): row
        for table, records in frozen["facts"].items()
        for row in records
        if row["resume_id"] == frozen["primary_resume_id"] or row.get("supplement_id")
    }
    builders = {
        "education": _education,
        "industry_company": _industry,
        "position_function": _role,
        "skill_method": _skills,
        "credential_language": _credentials,
        "experience": _experience,
    }
    grouped = {key: [] for key in GROUPS}
    eligible = defaultdict(list)
    for dimension, build in builders.items():
        for item in dimensions[dimension]:
            ref = item["evidence"][0]
            row = rows.get(
                (ref["source_type"], ref["source_resume_id"], ref["source_record_id"])
            )
            if not row or not item.get("kind"):
                continue
            for feat in build(item, row, frozen):
                group, basis = feat["group_key"], feat["basis"]
                index = len(grouped[group])
                grouped[group].append(feat)
                if not feat["historical"] and not (
                    row.get("valid_until")
                    and row["valid_until"] < assessed_at.isoformat()
                ):
                    eligible[basis].append((group, index))
    featured = []
    for basis in (
        "outcome",
        "people_management",
        "skill_practice",
        "language_record",
        "exam_certificate",
        "project_lead",
        "credential",
        "award",
        "skill_declared",
        "collaboration",
    ):
        for group, index in eligible[basis]:
            feat = grouped[group][index]
            if basis in {"language_record", "skill_declared"} and not any(
                field["key"] == "level" for field in feat["fields"]
            ):
                continue
            if not any(entry["group"] == group for entry in featured):
                featured.append({"group": group, "index": index})
                break
        if len(featured) == 3:
            break
    return {
        "feature_groups": [
            {"key": key, "label": label, "items": grouped[key]}
            for key, label in GROUPS.items()
        ],
        "featured_feature_refs": featured,
    }
