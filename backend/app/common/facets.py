"""Shared, versioned language for published job requirements and talent facts."""

import re
from dataclasses import dataclass
from unicodedata import normalize

from app.common.util.work_pattern_util import stated_work_pattern

FACET_VERSION = 1

QUALIFICATION = "qualification"
RANKING = "ranking"
RECALL = "recall"
OPPORTUNITY = "opportunity"
REVIEW = "review"
DISPLAY = "display"

_CAREER = (QUALIFICATION, RANKING, RECALL)
_EVALUATED = (QUALIFICATION, RANKING)
_INTENT_RECALL = (OPPORTUNITY, RECALL)
_CHECKED = (QUALIFICATION, REVIEW)


@dataclass(frozen=True, slots=True)
class Facet:
    code: str
    name: str
    dimension: str
    pair_kind: str
    value_kind: str
    comparator: str
    uses: tuple[str, ...]
    catalogs: tuple[str, ...] = ()
    qualifier: str | None = None
    unit: str | None = None


RISK_FACETS = {
    "employment_gap": ("RISK.EMPLOYMENT_GAP", "GAP期长"),
    "date_conflict": ("RISK.DATE_CONFLICT", "时间冲突"),
    "industry_change": ("RISK.CAREER_CHANGE", "跨行/跨岗"),
    "frequent_moves": ("RISK.FREQUENT_MOVES", "频繁跳槽"),
    "project_period_conflict": ("RISK.PROJECT_PERIOD", "项目任职日期矛盾"),
    "ongoing_date_conflict": ("RISK.ONGOING_DATE", "至今日期矛盾"),
    "employment_type_conflict": ("RISK.EMPLOYMENT_TYPE", "任职性质矛盾"),
    "certificate_expired": ("RISK.CERTIFICATE_EXPIRY", "披露证照已到期"),
    "education_period_overlap": ("RISK.EDUCATION_OVERLAP", "教育经历时间重叠"),
    "career_period_overlap": ("RISK.CAREER_OVERLAP", "经历时间重叠"),
}


FACETS = {
    facet.code: facet
    for facet in (
        Facet(
            "BASIC.EDU_LEVEL",
            "学历",
            "education",
            "REQ_CAP",
            "ORDERED_ENUM",
            "ORDER_GTE",
            _EVALUATED,
        ),
        Facet(
            "BASIC.EDU_DEGREE", "学位", "education", "REQ_CAP", "ENUM", "EQ", _EVALUATED
        ),
        Facet(
            "BASIC.EDU_MAJOR",
            "专业",
            "education",
            "REQ_CAP",
            "CONCEPT",
            "CONCEPT_COVERS",
            _CAREER,
            ("major",),
        ),
        Facet(
            "BASIC.EDU_STUDY_MODE",
            "学习方式",
            "education",
            "REQ_CAP",
            "ENUM",
            "EQ",
            _CHECKED,
        ),
        Facet(
            "BASIC.EDU_ADMISSION",
            "招生方式",
            "education",
            "REVIEW_ONLY",
            "ENUM",
            "REVIEW",
            (REVIEW, DISPLAY),
        ),
        Facet(
            "BASIC.SCHOOL",
            "毕业院校",
            "education",
            "DISPLAY_ONLY",
            "CONCEPT",
            "DISPLAY",
            (DISPLAY,),
            ("school",),
        ),
        Facet(
            "BASIC.SCHOOL_ATTR",
            "院校属性与榜单",
            "education",
            "REVIEW_ONLY",
            "SET",
            "REVIEW",
            (DISPLAY, REVIEW),
            ("school",),
        ),
        Facet(
            "BASIC.WORK_MONTHS",
            "工作年限",
            "education",
            "REQ_CAP",
            "RANGE",
            "RANGE_CONTAINS",
            _EVALUATED,
            unit="month",
        ),
        Facet(
            "BASIC.STAGE",
            "候选人阶段",
            "education",
            "REVIEW_ONLY",
            "ENUM",
            "REVIEW",
            (REVIEW, DISPLAY),
        ),
        Facet(
            "BASIC.LOCATION",
            "当前所在地",
            "education",
            "REQ_CAP",
            "CONCEPT",
            "GEO_COVERS",
            _CHECKED,
            ("region",),
        ),
        Facet(
            "INTENT.POSITION",
            "期望岗位",
            "intent",
            "OFFER_INTENT",
            "CONCEPT",
            "CONCEPT_COVERS",
            _INTENT_RECALL,
            ("position",),
        ),
        Facet(
            "INTENT.FUNCTION",
            "期望职能",
            "intent",
            "OFFER_INTENT",
            "CONCEPT",
            "CONCEPT_COVERS",
            _INTENT_RECALL,
            ("function",),
        ),
        Facet(
            "INTENT.INDUSTRY",
            "期望行业",
            "intent",
            "OFFER_INTENT",
            "CONCEPT",
            "CONCEPT_COVERS",
            _INTENT_RECALL,
            ("industry",),
        ),
        Facet(
            "INTENT.CITY",
            "工作地点",
            "intent",
            "OFFER_INTENT",
            "CONCEPT",
            "GEO_COVERS",
            (OPPORTUNITY,),
            ("region",),
        ),
        Facet(
            "INTENT.SALARY",
            "薪资",
            "intent",
            "OFFER_INTENT",
            "RANGE",
            "SALARY_OVERLAP",
            (OPPORTUNITY,),
        ),
        Facet(
            "INTENT.EMPLOYMENT",
            "用工类型",
            "intent",
            "OFFER_INTENT",
            "SET",
            "INTERSECTS",
            (OPPORTUNITY,),
        ),
        Facet(
            "INTENT.WORK_MODE",
            "办公方式",
            "intent",
            "OFFER_INTENT",
            "SET",
            "INTERSECTS",
            (OPPORTUNITY,),
        ),
        Facet(
            "INTENT.AVAILABLE",
            "到岗时间",
            "intent",
            "OFFER_INTENT",
            "DATE_OR_NOTICE",
            "DATE_NOT_AFTER",
            (OPPORTUNITY,),
        ),
        Facet(
            "INTENT.SCHEDULE",
            "班次与工时",
            "intent",
            "OFFER_INTENT",
            "SCHEDULE",
            "SCHEDULE",
            (OPPORTUNITY, REVIEW),
        ),
        Facet(
            "INTENT.TRAVEL",
            "出差与驻场",
            "intent",
            "OFFER_INTENT",
            "SCHEDULE",
            "SCHEDULE",
            (OPPORTUNITY, REVIEW),
        ),
        Facet(
            "INTENT.ACTIVITY",
            "求职状态与确认时间",
            "intent",
            "DISPLAY_ONLY",
            "ENUM",
            "DISPLAY",
            (DISPLAY,),
        ),
        Facet(
            "INDUSTRY.EMPLOYER",
            "雇主行业",
            "industry_company",
            "REQ_CAP",
            "CONCEPT",
            "CONCEPT_COVERS",
            _CAREER,
            ("industry",),
        ),
        Facet(
            "INDUSTRY.BUSINESS",
            "本人业务与产品",
            "industry_company",
            "REQ_CAP",
            "CONCEPT",
            "CONCEPT_COVERS",
            _CAREER,
            ("industry",),
        ),
        Facet(
            "INDUSTRY.CUSTOMER",
            "客户行业与服务场景",
            "industry_company",
            "REQ_CAP",
            "CONCEPT",
            "CONCEPT_COVERS",
            _CAREER,
            ("industry",),
        ),
        Facet(
            "COMPANY.EMPLOYER",
            "任职企业",
            "industry_company",
            "REQ_CAP",
            "CONCEPT",
            "CONCEPT_COVERS",
            _CAREER,
            ("company",),
        ),
        Facet(
            "COMPANY.ATTR",
            "企业属性",
            "industry_company",
            "REQ_CAP",
            "SET",
            "INTERSECTS",
            (REVIEW, RANKING),
            ("company",),
        ),
        Facet(
            "ROLE.POSITION",
            "任职岗位",
            "position_function",
            "REQ_CAP",
            "CONCEPT",
            "CONCEPT_COVERS",
            _CAREER,
            ("position",),
        ),
        Facet(
            "ROLE.FUNCTION",
            "职能",
            "position_function",
            "REQ_CAP",
            "CONCEPT",
            "CONCEPT_COVERS",
            _CAREER,
            ("function",),
        ),
        Facet(
            "ROLE.RESPONSIBILITY",
            "责任范围",
            "position_function",
            "REQ_CAP",
            "PRACTICE",
            "PRACTICE",
            _CAREER,
            ("function",),
        ),
        Facet(
            "ROLE.MANAGEMENT",
            "直接管理经验",
            "position_function",
            "REQ_CAP",
            "RANGE",
            "RANGE_CONTAINS",
            _EVALUATED,
        ),
        Facet(
            "ROLE.SENIORITY",
            "职级",
            "position_function",
            "REQ_CAP",
            "ORDERED_ENUM",
            "ORDER_GTE",
            (RANKING, DISPLAY),
        ),
        Facet(
            "EXP.EMPLOYMENT_HISTORY",
            "任职经历与性质",
            "experience",
            "REQ_CAP",
            "PRACTICE",
            "PRACTICE",
            (*_CAREER, DISPLAY),
            ("skill",),
            "EXPERIENCE",
        ),
        Facet(
            "EXP.PROJECT",
            "相关项目经历",
            "experience",
            "REQ_CAP",
            "PRACTICE",
            "PRACTICE",
            _CAREER,
            ("industry", "skill"),
        ),
        Facet(
            "EXP.ACHIEVEMENT",
            "个人成果",
            "experience",
            "REQ_CAP",
            "PRACTICE",
            "MEASUREMENT",
            (*_CAREER, DISPLAY),
        ),
        Facet(
            "CRED.CERTIFICATE",
            "证书与资质",
            "credential_language",
            "REQ_CAP",
            "CREDENTIAL",
            "HELD_VALID",
            _CAREER,
            ("certificate",),
        ),
        Facet(
            "CRED.LANGUAGE",
            "语言",
            "credential_language",
            "REQ_CAP",
            "PRACTICE",
            "LANGUAGE",
            _CAREER,
            ("language",),
        ),
        Facet(
            "CRED.HONOR",
            "荣誉与奖励",
            "credential_language",
            "DISPLAY_ONLY",
            "PRACTICE",
            "DISPLAY",
            (DISPLAY,),
        ),
        Facet(
            "SKILL.USED",
            "技能",
            "skill_method",
            "REQ_CAP",
            "PRACTICE",
            "PRACTICE",
            _CAREER,
            ("skill",),
            "SKILL",
        ),
        Facet(
            "SKILL.TOOL",
            "工具",
            "skill_method",
            "REQ_CAP",
            "PRACTICE",
            "PRACTICE",
            _CAREER,
            ("skill",),
            "TOOL",
        ),
        Facet(
            "SKILL.METHOD",
            "方法",
            "skill_method",
            "REQ_CAP",
            "PRACTICE",
            "PRACTICE",
            _CAREER,
            ("skill",),
            "METHOD",
        ),
        *(
            Facet(code, name, "risk", "REVIEW_ONLY", "FINDING", "REVIEW", (REVIEW,))
            for code, name in RISK_FACETS.values()
        ),
        Facet(
            "COMPLIANCE.CONTACTABLE",
            "联系与推荐授权",
            "policy",
            "POLICY",
            "BOOL",
            "POLICY",
            (),
        ),
        Facet(
            "MISC.NOTE",
            "暂未归类说明",
            "other",
            "DISPLAY_ONLY",
            "NOTE",
            "REVIEW",
            (DISPLAY, REVIEW),
        ),
    )
}


# FACETS also decodes already published rows, risk findings, and display facts.
# Keep those definitions outside the recommendation registry without changing
# their version or allowing old explicit hard requirements to pass.
_RECOMMENDATION_USES = frozenset({QUALIFICATION, RANKING, RECALL, OPPORTUNITY})
_RECOMMENDATION_EXCLUSIONS = {
    # Derived for talent detail/directory queries; job fit never consumes it.
    "ROLE.SENIORITY",
}
RECOMMENDATION_FACETS = {
    code: facet
    for code, facet in FACETS.items()
    if _RECOMMENDATION_USES.intersection(facet.uses)
    and code not in _RECOMMENDATION_EXCLUSIONS
}


# Proven legacy names accepted only by the local label migration.
LEGACY_FACET_NAMES = {
    "BASIC.EDU_LEVEL": "已取得学历",
    "BASIC.LOCATION": "当前居住地",
    "BASIC.WORK_MONTHS": "累计工作年限",
    "INTENT.CITY": "期望工作地",
    "INTENT.SALARY": "薪酬区间",
    "INTENT.SCHEDULE": "班次与工时接受度",
    "INTENT.TRAVEL": "出差与驻场接受度",
    "ROLE.FUNCTION": "实际职能",
    "CRED.CERTIFICATE": "证书与执业资格",
    "CRED.LANGUAGE": "语种、等级与业务使用",
    "SKILL.USED": "技能实践",
    "SKILL.TOOL": "工具使用",
    "SKILL.METHOD": "方法实践",
}


_JOB_KIND_FACETS = {
    "education": "BASIC.EDU_LEVEL",
    "major": "BASIC.EDU_MAJOR",
    "education_mode": "BASIC.EDU_STUDY_MODE",
    "school_tier": "BASIC.SCHOOL_ATTR",
    "current_location": "BASIC.LOCATION",
    "candidate_stage": "BASIC.STAGE",
    "work_years": "BASIC.WORK_MONTHS",
    "work_city": "INTENT.CITY",
    "work_mode": "INTENT.WORK_MODE",
    "employment_type": "INTENT.EMPLOYMENT",
    "work_schedule": "INTENT.SCHEDULE",
    "availability": "INTENT.AVAILABLE",
    "salary": "INTENT.SALARY",
    "industry": "INDUSTRY.EMPLOYER",
    "company": "COMPANY.EMPLOYER",
    "business_domain": "INDUSTRY.BUSINESS",
    "client_sector": "INDUSTRY.CUSTOMER",
    "role": "ROLE.POSITION",
    "function": "ROLE.FUNCTION",
    "responsibility_scope": "ROLE.RESPONSIBILITY",
    "experience": "EXP.EMPLOYMENT_HISTORY",
    "project": "EXP.PROJECT",
    "achievement": "EXP.ACHIEVEMENT",
    "certificate": "CRED.CERTIFICATE",
    "language": "CRED.LANGUAGE",
    "skill": "SKILL.USED",
    "tool": "SKILL.TOOL",
    "method": "SKILL.METHOD",
}

_RISK_ALIASES = {
    "履历空档": "RISK.EMPLOYMENT_GAP",
    "时间或经历冲突": "RISK.DATE_CONFLICT",
    "跨行业": "RISK.CAREER_CHANGE",
    "频繁跳槽提示": "RISK.FREQUENT_MOVES",
}
_COMPANY_ATTRIBUTE = re.compile(
    r"(?:曾?在|具有|具备|有)?(?:世界(?:500|五百)强|中国(?:500|五百)强|(?:500|五百)强|"
    r"上市|发债|高新技术|高新|央企|中央企业|国企|国有企业)"
    r"(?:企业|公司|集团)?(?:背景|任职(?:经历|经验)?|(?:工作)?(?:经历|经验))?"
    r"(?:者)?(?:优先(?:考虑)?|加分)?"
)
_DIRECT_MANAGEMENT = re.compile(
    r"(?:需(?:要)?|必须|曾经?|具备|有)?(?:直接|独立)?(?:管理|带领|带过)"
    r"(?:至少|不少于|大于等于)?[0-9]+(?:名|人)(?:直属)?(?:团队成员|成员|下属|团队)"
    r"(?:的)?(?:经历|经验)?(?:者优先|优先)?"
)


def facet_for_job_kind(
    kind: str, label: str = "", *, risk_key: str | None = None
) -> str:
    """Translate a legacy condition without inventing an automatic use for it."""
    if kind == "work_schedule":
        pattern = stated_work_pattern(label)
        if pattern and pattern.keys() <= {"travel", "travel_days", "assignment"}:
            return "INTENT.TRAVEL"
    if kind == "risk":
        if risk_key in RISK_FACETS:
            return RISK_FACETS[risk_key][0]
        return next(
            (code for code, name in RISK_FACETS.values() if name in label),
            next(
                (code for alias, code in _RISK_ALIASES.items() if alias in label),
                "MISC.NOTE",
            ),
        )
    if (
        kind == "education_mode"
        and any(term in label for term in ("统招", "招生方式"))
        and all(term not in label for term in ("全日制", "学习方式"))
    ):
        return "BASIC.EDU_ADMISSION"
    if kind in {"company", "responsibility_scope"}:
        normalized = re.sub(r"\s+", "", normalize("NFKC", label))
        if kind == "company" and _COMPANY_ATTRIBUTE.fullmatch(normalized):
            return "COMPANY.ATTR"
        if kind == "responsibility_scope" and _DIRECT_MANAGEMENT.fullmatch(normalized):
            return "ROLE.MANAGEMENT"
    return _JOB_KIND_FACETS.get(kind, "MISC.NOTE")


def aggregate_verdict(verdicts: list[str], *, operator: str) -> str:
    """Combine confirmed child verdicts while retaining unresolved alternatives."""
    if operator not in {"ALL", "ANY"}:
        raise ValueError(f"Unsupported facet group operator {operator!r}")
    if not verdicts:
        return "UNKNOWN"
    states = set(verdicts)
    if operator == "ALL":
        if "UNMET" in states:
            return "UNMET"
        if states == {"MET"}:
            return "MET"
    elif "MET" in states:
        return "MET"
    elif states == {"UNMET"}:
        return "UNMET"
    return "PARTIAL" if states & {"MET", "PARTIAL"} else "UNKNOWN"
