"""Publish occupational features with the exact source and meaning of each claim."""

import re
from collections import defaultdict
from unicodedata import normalize
from urllib.parse import urlsplit

from app.common.util.people_actions import (
    DIRECT_REPORTS,
    MANAGEMENT,
    PERSON_COUNT,
    STAFF,
    TEAM,
    TEAM_ARTIFACT,
    TEAM_RESPONSIBILITY,
    people_actions,
)
from app.common.util.resume_contact_mask import ResumeContactMask
from app.common.util.resume_education_order import education_recency_key
from app.services.talent.profile_dimensions import (
    ADMISSION_MODES,
    STUDY_MODES,
    experience_period,
)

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
_QS_BANDS = (10, 50, 100, 500)
_EMPLOYMENT_TYPES = {1: "全职", 2: "兼职", 3: "实习", 4: "外包或派遣", 5: "自由职业"}
_EMPLOYER_BANDS = {"FORTUNE_CN_500": "中国500强", "FORTUNE_GLOBAL_500": "世界500强"}
_EXAM = re.compile(
    r"大学英语(?:四|六|4|6)级|英语(?:专业)?[四六八]级|CET[-－\s]?[46](?!\d)|TEM[-－\s]?[48](?!\d)|IELTS|TOEFL|雅思|托福|普通话水平测试|日本语能力测试",
    re.IGNORECASE,
)
_MASK = ResumeContactMask([])

# The subject must be the résumé author. Job titles, team size and object management
# (e.g. 管理仓库) alone do not provide team leadership evidence.
_MANAGES = re.compile(
    rf"^(?:本人|我)?(?:曾|独立|直接|全面|主要|牵头|负责|日常)*"
    rf"(?:管理|带领|带教|领导|组建并管理|指导)(?:了|过)?\s*"
    rf"(?P<target>(?:{PERSON_COUNT}\s*(?:的?{TEAM}|{STAFF})|{TEAM}(?:[共约近有\s]*(?:{PERSON_COUNT}))?))"
)
_SCOPE = re.compile(PERSON_COUNT)
_MANAGEMENT_PERIOD = re.compile(
    r"(?:累计|连续|持续|历时|管理时长(?:为)?)[\d.]+\s*(?:个?月|年)"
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
    r"(?:提升|降低|增长|减少|节省|缩短|下降|提高|增加|增至|降至|降到|达到|完成|获得|实现|累计|签约|成交|续约|交付)[^，。；\n]{0,18}\d+(?:\.\d+)?\s*(?:%|％|万[元人次]?|元|小时|天|次|单|件|项|人|个|家|台|套)"
)
_TENSE = re.compile(
    r"目标|预计|预期|力争|计划|拟定|争取|希望|预算|考核(?:指标|标准)|指标为|意向|要求|需要|"
    r"未能|未达|未完成|未实现|未获得|没有(?:达到|完成|实现|获得)|尚未|有望"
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


def _official_listing(entity, key, limit, domains):
    listing = entity.get("listings", {}).get(key, {})
    if not listing or not 1 <= listing["rank_no"] <= limit:
        return None
    try:
        url = urlsplit(listing["source_url"])
    except ValueError:
        return None
    if (
        url.scheme != "https"
        or url.username
        or url.password
        or not any(
            url.hostname == domain or (url.hostname or "").endswith("." + domain)
            for domain in domains
        )
    ):
        return None
    return listing


def _attribute(kind, label, detail=None, source_url=None):
    return {
        "kind": kind,
        "label": _text(label),
        "detail": _text(detail) or None,
        "source_url": source_url,
    }


def _school_attributes(school):
    if level := school.get("school_level"):
        yield _attribute("school_level", level, school["label"])
    for key, label in _SCHOOL_FLAGS.items():
        if school.get(key) == 1:
            yield _attribute(
                key.replace("is_", "school_"),
                label.removesuffix(" 工程"),
                school["label"],
            )
    if qs := _official_listing(
        school, "QS_WUR", _QS_BANDS[-1], ("topuniversities.com",)
    ):
        band = next(band for band in _QS_BANDS if qs["rank_no"] <= band)
        rank = ("并列" if qs["is_tied"] else "") + f"第 {qs['rank_no']} 名"
        yield _attribute(
            "qs_rank",
            f"QS{band}",
            f"{qs['edition_year']} 年 · {rank}",
            qs["source_url"],
        )


def _education(item, row, frozen):
    school, refs = _catalog(frozen, "school", row.get("school_id"))
    major, major_refs = _catalog(frozen, "major", row.get("major_concept_code"))
    degree = row.get("degree_name") or _EDUCATION.get(row.get("education_level"))
    subject = major.get("label") or row.get("major_name")
    attributes = [label for key, label in _SCHOOL_FLAGS.items() if school.get(key) == 1]
    fields = _fields(
        ("school", "就读院校", row.get("school_name")),
        ("degree", "学历或学位", degree),
        ("degreeName", "原文披露学位", row.get("degree_name")),
        ("educationStatus", "就读状态", "在读" if row.get("is_ongoing") == 1 else None),
        ("major", "专业", subject),
        ("period", "就读时间", experience_period(row)),
        ("studyMode", "学习方式", STUDY_MODES.get(row.get("is_full_time"))),
        (
            "admissionMode",
            "招生方式",
            ADMISSION_MODES.get(row.get("is_unified_admission")),
        ),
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
    qs = _official_listing(school, "QS_WUR", _QS_BANDS[-1], ("topuniversities.com",))
    if attributes or qs or school.get("school_level"):
        fields = _fields(
            ("schoolAttributes", "院校目录属性", "、".join(attributes)),
            ("schoolLevel", "院校办学层次", school.get("school_level")),
        )
        value = "、".join(filter(None, (school.get("school_level"), *attributes)))
        if qs:
            rank = ("并列" if qs["is_tied"] else "") + f"第 {qs['rank_no']} 名"
            band = next(band for band in _QS_BANDS if qs["rank_no"] <= band)
            fields.extend(
                _fields(
                    ("qsRank", "QS 世界排名", rank),
                    ("qsEdition", "QS 榜单届次", qs["edition_year"]),
                    ("qsSource", "QS 排名来源", qs["source_url"]),
                    ("qsBand", "QS 排名档位", f"QS{band}"),
                )
            )
            value = "、".join(
                filter(
                    None, (value, f"QS 世界前{band}（{qs['edition_year']} 年，{rank}）")
                )
            )
        yield _feature(
            "education", "school_directory", item, value, fields=fields, refs=refs
        )


def _employer_listings(row, company):
    if not company:
        return
    raw = row.get("company_name")
    known_names = {
        normalize("NFKC", n).strip()
        for n in [company["label"], *(company.get("aliases") or ())]
        if isinstance(n, str)
    }
    if raw and normalize("NFKC", raw).strip() not in known_names:
        return
    for key in _EMPLOYER_BANDS:
        listing = _official_listing(
            company, key, 500, ("fortune.com", "fortunechina.com")
        )
        if listing:
            yield key, listing


def _employer(item, row, company, refs):
    if item["evidence"][0]["source_type"] != "resume_work_experience":
        return
    for key, listing in _employer_listings(row, company):
        name, year, rank = (
            listing["listing_name"],
            listing["edition_year"],
            listing["rank_no"],
        )
        yield _feature(
            "industry",
            "employer_distinction",
            item,
            f"{year} 年{name}第 {rank} 名",
            fields=_fields(
                ("company", "任职企业", company["label"]),
                ("listing", "榜单", name),
                ("listingYear", "榜单届次", year),
                ("listingRank", "企业排名", rank),
                ("listingSource", "发布方来源", listing["source_url"]),
                ("listingBand", "已核验榜单分类", _EMPLOYER_BANDS[key]),
            ),
            refs=refs,
        )


def _industry(item, row, frozen):
    company, company_refs = _catalog(
        frozen, "company", item["facts"].get("company_id") or row.get("company_id")
    )
    if item.get("kind") == "company":
        yield from _employer(item, row, company, company_refs)
        return
    if item.get("kind") != "industry":
        return
    facts = item["facts"]
    origin = facts["origin"]
    catalog = origin == "company_directory"
    _, term_refs = _catalog(frozen, "industry", item.get("concept_code"))
    name = row.get("company_name") or company.get("label")
    yield _feature(
        "industry",
        {
            "experience": "resume_industry",
            "company_directory": "company_directory",
            "project_context": "project_context",
            "archive_semantic": "archive_industry",
            "talent_semantic": "talent_industry",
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
                facts.get("raw") if origin == "experience" else None,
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
    term, refs = _catalog(frozen, "certificate", row.get("certificate_id"))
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
            (
                "catalogIssuer",
                "目录颁发单位",
                term.get("qualifier") if not row.get("issuer_name") else None,
            ),
            ("issuedOn", "取得日期", row.get("issued_on") or row.get("awarded_on")),
            ("validFrom", "生效日期", row.get("valid_from")),
            ("validUntil", "截止日期", row.get("valid_until")),
        ),
    )


def _management(item, row):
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
    for basis, label, phrase, scope in management_actions(row):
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


def management_actions(row):
    descriptions = (
        row.get(field)
        for field in (
            "responsibilities",
            "work_content",
            "project_content",
            "work_achievements",
            "project_achievements",
        )
    )
    seen = set()
    for description in descriptions:
        for sentence in re.split(r"[。！？；;\n]", description or ""):
            if _NON_FACT.search(sentence):
                continue
            phrases = re.split(r"[,，]", sentence)
            for index, phrase in enumerate(phrases):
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
                    if TEAM_ARTIFACT.match(phrase[direct.end() :]):
                        continue
                    count = _SCOPE.search(direct["target"])
                    scope = count.group() if count else None
                    basis, label = "people_management", "带队或带教"
                elif assigned := TEAM_RESPONSIBILITY.match(phrase):
                    count = _SCOPE.search(assigned["target"])
                    scope = count.group() if count else None
                    basis, label = "people_management", "团队管理"
                elif reports := DIRECT_REPORTS.match(phrase):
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
                if (
                    basis == "people_management"
                    and index + 1 < len(phrases)
                    and _MANAGEMENT_PERIOD.fullmatch(
                        period := phrases[index + 1].strip()
                    )
                ):
                    phrase = f"{phrase}，{period}"
                if scope and re.match(r"0+\s*[人名位]", scope):
                    continue
                yield basis, label, phrase, scope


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
    yield from _management(item, row)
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


def _source_key(ref):
    return ref["source_type"], ref["source_resume_id"], ref["source_record_id"]


def _employment_attributes(row, frozen):
    if employment_type := _EMPLOYMENT_TYPES.get(row.get("employment_type")):
        yield _attribute("employment_type", employment_type)
    if size := row.get("team_size"):
        yield _attribute("team_size", f"所在团队 {size} 人")
    company_id = row.get("company_id") or frozen["knowledge"].get(
        "work_employer_ids", {}
    ).get(row.get("company_name"))
    company, _ = _catalog(frozen, "company", company_id)
    for key, listing in _employer_listings(row, company):
        yield _attribute(
            "employer_listing",
            _EMPLOYER_BANDS[key],
            f"{company['label']} · {listing['edition_year']} 年 · 第 {listing['rank_no']} 名",
            listing["source_url"],
        )


def _context_attributes(frozen, rows, grouped):
    attributes = defaultdict(list)
    for location, row in rows.items():
        if location[0] == "resume_education":
            school, _ = _catalog(frozen, "school", row.get("school_id"))
            attributes[location].extend(_school_attributes(school))
            if study_mode := STUDY_MODES.get(row.get("is_full_time")):
                attributes[location].append(_attribute("study_mode", study_mode))
            if admission_mode := ADMISSION_MODES.get(row.get("is_unified_admission")):
                attributes[location].append(
                    _attribute("admission_mode", admission_mode)
                )
        elif location[0] == "resume_work_experience":
            attributes[location].extend(_employment_attributes(row, frozen))
    for item in grouped["management"]:
        if item["basis"] in {"project_lead", "collaboration", "people_management"}:
            row_attributes = attributes[_source_key(item["evidence"][0])]
            if not any(attr["label"] == item["label"] for attr in row_attributes):
                row_attributes.append(
                    _attribute("practice_scope", item["label"], item["value"])
                )
    for item in grouped["experience"]:
        if item["basis"] == "outcome" and _RESULT.search(item["value"]):
            row_attributes = attributes[_source_key(item["evidence"][0])]
            if not any(attr["kind"] == "measurable_outcome" for attr in row_attributes):
                row_attributes.append(
                    _attribute("measurable_outcome", "有量化成果", item["value"])
                )

    primary = frozen["primary_resume_id"]
    education = max(
        (loc for loc in rows if loc[:2] == ("resume_education", primary)),
        key=lambda loc: education_recency_key(rows[loc]),
        default=None,
    )
    education_summary = None
    if education is not None:
        degree = rows[education]
        school, _ = _catalog(frozen, "school", degree.get("school_id"))
        major, _ = _catalog(frozen, "major", degree.get("major_concept_code"))
        education_summary = {
            "school": _text(school.get("label") or degree.get("school_name")) or None,
            "major": _text(major.get("label") or degree.get("major_name")) or None,
            "attributes": attributes[education],
        }

    def latest_job_key(location):
        row = rows[location]
        return row.get("is_ongoing") == 1, row.get("start_date") or ""

    latest_work = max(
        (loc for loc in rows if loc[:2] == ("resume_work_experience", primary)),
        key=latest_job_key,
        default=None,
    )
    return {
        "item_attributes": attributes,
        "education_summary": education_summary,
        "latest_employment_attributes": attributes[latest_work] if latest_work else [],
    }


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
    derived_tags = []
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
                derived_tags.extend(_feature_tags(feat, row, frozen))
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
        **_context_attributes(frozen, rows, grouped),
        "derived_tags": derived_tags,
        "feature_groups": [
            {"key": key, "label": label, "items": grouped[key]}
            for key, label in GROUPS.items()
        ],
        "featured_feature_refs": featured,
    }


def _feature_tag(feat, tag_type, name, code=None, attribute=None):
    return {
        "kind": "tag",
        "values": {
            "tag_type": tag_type,
            "tag_name": name,
            "concept_code": code,
            **({"attribute_json": [attribute]} if attribute else {}),
        },
        "evidence": feat["evidence"],
    }


def _feature_tags(feat, row, frozen):
    basis = feat["basis"]
    if basis == "school_directory":
        school, _ = _catalog(frozen, "school", row.get("school_id"))
        for attribute in _school_attributes(school):
            name = _SCHOOL_FLAGS.get(
                attribute["kind"].replace("school_", "is_"), attribute["label"]
            )
            yield _feature_tag(feat, 14, name, attribute=attribute)
    elif basis == "employer_distinction":
        fields = {field["key"]: field["value"] for field in feat["fields"]}
        name = fields["listingBand"]
        yield _feature_tag(
            feat,
            15,
            name,
            attribute=_attribute(
                "employer_listing",
                name,
                f"{fields['company']} · {fields['listingYear']} 年 · 第 {fields['listingRank']} 名",
                fields["listingSource"],
            ),
        )
    elif basis == "people_management" and MANAGEMENT in people_actions(feat["value"]):
        term, _ = _catalog(frozen, "skill", row.get("management_concept_code"))
        yield _feature_tag(
            feat, 7, term.get("label") or "管理经验", term.get("reference")
        )
    elif basis == "work_record" and (
        name := _EMPLOYMENT_TYPES.get(row.get("employment_type"))
    ):
        yield _feature_tag(
            feat, 17, name, attribute=_attribute("employment_type", name)
        )
    elif basis in {"project_lead", "collaboration"}:
        yield _feature_tag(
            feat,
            18,
            feat["label"],
            attribute=_attribute("practice_scope", feat["label"], feat["value"]),
        )
    elif basis == "outcome" and _RESULT.search(feat["value"]):
        yield _feature_tag(
            feat,
            19,
            "有量化成果",
            attribute=_attribute("measurable_outcome", "有量化成果", feat["value"]),
        )
