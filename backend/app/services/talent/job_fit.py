"""Compare individual job requirements with current, published occupational facts."""

import re
import unicodedata
from calendar import monthrange
from collections import defaultdict
from dataclasses import dataclass, replace
from dataclasses import field as dataclass_field
from datetime import date
from decimal import Decimal

from sqlalchemy import select

from app.common.enums.talent_enums import ProfileState
from app.common.facets import (
    FACETS,
    QUALIFICATION,
    aggregate_verdict,
    facet_for_job_kind,
)
from app.common.util.credential_privacy import mask_credential_identifiers
from app.common.util.database_util import database_now
from app.common.util.people_actions import MANAGEMENT, MENTORING, people_actions
from app.common.util.region_util import regions_agree
from app.dao.portrait_jobs import read_job_requirements
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.models.talent import talent, talent_portrait, talent_portrait_evidence
from app.schemas.job_portrait import JobPortraitEvidence, canonical_portrait_tier
from app.schemas.portrait_fit import (
    CatalogTarget,
    JobComparison,
    RequirementResult,
    RequirementTermResult,
)
from app.schemas.talent_profile import ProfileEvidence
from app.services.concepts import (
    condition_reference,
    current_lexicon_version,
    requirement_expansions,
)
from app.services.job.portrait_facts import MINIMUM_EDUCATION
from app.services.job.portrait_rules import (
    FUNCTION_PATTERNS,
    OPPORTUNITY_FIELDS,
    education_allowance,
    interview_relaxation_subject,
    school_tiers,
    strip_leading_recency,
    term_label,
)
from app.services.talent.opportunity import assess_opportunities
from app.services.talent.profile import read_current_profile
from app.services.talent.profile_career import _months
from app.services.talent.profile_credential_facts import (
    _validity as reported_credential_validity,
)
from app.services.talent.profile_facet_projection import read_published_match_facts
from app.services.talent.profile_risk import date_bounds
from app.services.talent.profile_visibility import current_publications

_LEVELS = ("", "了解", "掌握", "熟练", "精通", "专家")
_COARSE_EDUCATION = "高中及以下"
_EXACT_ACADEMIC = {
    "初中": 0,
    "初级中学": 0,
    "小学": 0,
    "普通高中": 1,
    "高级中学": 1,
    "高中毕业": 1,
    "中专": 1,
    "职业高中": 1,
    "职高": 1,
    "中等专业学校": 1,
    "专科": 2,
    "大学专科": 2,
    "大学本科": 3,
    "学士": 3,
    "学士学位": 3,
    "硕士研究生": 4,
    "博士研究生": 5,
} | {name: code for code, name in MINIMUM_EDUCATION.items()}
_ACADEMIC = _EXACT_ACADEMIC | {_COARSE_EDUCATION: 1}
_EXAMS = {
    "大学英语四级": "cet4",
    "大学英语六级": "cet6",
    "英语专业四级": "tem4",
    "英语专业八级": "tem8",
}
_MANDARIN = ["三级乙等", "三级甲等", "二级乙等", "二级甲等", "一级乙等", "一级甲等"]
_KINDS = {
    1: "skill",
    2: "skill",
    3: "skill",
    4: "language",
    5: "certificate",
    6: "industry",
    7: "role",
    8: "experience",
    9: "major",
}
_UNKNOWN = ("unknown", "当前画像未披露足够信息")
_MANAGEMENT = {
    "管理能力",
    "团队管理能力",
    "带教经验",
    "人员管理",
    "团队管理",
    "带队",
    "带教",
    "带队经验",
    "管理经验",
    "团队管理经验",
}
_PROJECT_MANAGEMENT = {"项目统筹", "项目管理经验", "项目负责经验"}
_EXPERIENCE_TABLES = {"resume_work_experience", "resume_project_experience"}
_LICENSE = re.compile(r"驾驶执照|驾驶证|驾照")
_LICENSE_CLASSES = re.compile(r"(?<![a-z0-9])(?:a[123]|b[12]|c[1-6]|d|e|f)(?![a-z0-9])")
_VALIDITY = re.compile(r"有效期内|现行有效|当前有效|未过期|有效")
_PRACTICE = re.compile(
    r"实操|实际使用|实际操作|独立使用|独立操作|项目实践|实践经验|操作经验|使用经验"
)
_DRIVING_NEED = re.compile(
    r"驾驶.*(?:实操|实践|经验)|(?:实际|独立|熟练|能|会)驾驶|实操.*驾驶"
)
_DRIVING_ACTION = re.compile(
    r"(?:驾驶(?!执照|证|技能|经验|培训|理论|课程|考试)|驾车|开车)(?:了|过)?(?:[a-c][1-6])?[\u4e00-\u9fa5]{0,12}(?:货车|客车|叉车|轿车|车辆|汽车|摩托车|车|配送|运输|作业|交付)"
)
_NON_PRACTICE = re.compile(
    r"不会|不能|未曾|未驾驶|未驾车|未开车|没有|无实操|计划|拟|待|要求|可驾驶|能驾驶|需要|学习|培训|协助|跟随|陪同|他人|他司|团队|同事|第三方|车队|学员|审核|监督|协调|安排|指导|组织|乘坐"
)
_UNRESTRICTED = re.compile(
    r"(?:(?:最低|最高)?(?:学历|专业|证书|资质|经验|岗位经验|工作经验|工作年限|年限|技能|行业|地点|城市|用工方式|语言|工作方式)"
    r"(?:要求)?[:：]?)?(?:不限|不限制|无要求|无特殊要求|不作要求|无硬性要求|不限任何)"
    r"|不限(?:学历|专业|证书|经验|岗位经验|工作经验|工作年限|年限|技能|行业|城市|语言)"
    r"|无(?:学历|证书|经验|岗位经验|工作经验|工作年限)要求"
)
_UNRESTRICTED_EN = re.compile(
    r"(?:no (?:prior )?(?:experience|degree|education|certificate|license|qualification) required|"
    r"(?:experience|degree|education|certificate|license|qualification) not required|"
    r"not required|no requirements?|no restrictions?|any degree)",
    re.IGNORECASE,
)
_CHOICE = re.compile(r"或者|(?<!或)或|\bor\b", re.IGNORECASE)
_PERSONAL_OUTCOME = re.compile(
    r"本人|个人|我(?:独立|主导|成功|实现|达成)|独立(?:完成|实现|达成)"
)
_LEADING_YEARS = re.compile(
    r"^(?:至少|满|不少于)?\s*\d+(?:\.\d+)?\s*年(?:及以上|以上)?(?:的)?\s*"
)
_TRAILING_YEARS = re.compile(
    r"\s*(?:至少|满|不少于)?\s*\d+(?:\.\d+)?\s*年(?:及以上|以上)?(?:的)?(?:工作经验|任职经验|经验)$"
)
_COMPOUND = re.compile(
    r"不要求|不需要|无需|无须|不得|以及|并且|且需|同时具备|[、,，;/；]|\d+(?:\.\d+)?年"
)
_PORTRAIT_COMPARABLE = {
    "education_mode",
    "school_tier",
    "current_location",
    "skill",
    "tool",
    "method",
    "language",
    "certificate",
    "industry",
    "company",
    "business_domain",
    "client_sector",
    "role",
    "function",
    "responsibility_scope",
    "experience",
    "project",
    "achievement",
    "major",
}
_OPPORTUNITY_KINDS = {*OPPORTUNITY_FIELDS, "work_schedule"}
_OTHER_ACTOR = re.compile(
    r"团队(?:负责|完成|承接|处理)|同事|第三方|协助|学习|观摩|未曾|没有|计划|待(?:处理|参与)|需要|要求"
    r"|(?:未|不)\s*(?:(?:直接|独立|实际|亲自|单独)\s*)*"
    r"(?:负责|承担|执行|完成|处理|受理|交付|参与|涉及|复核|核对|办理|操作|开展|登记)"
)
_OVERALL_LANGUAGE = {"", "综合", "听说读写", "听、说、读、写"}
_FORTUNE_LISTING = re.compile(
    r"(?:(?P<year>(?:19|20)\d{2})年)?(?:《财富》|财富|fortune)?"
    r"(?P<scope>中国|世界|全球)(?:500|五百)强(?:企业|公司)?"
)
_EMPLOYER_CONTEXT = re.compile(r"(?:(?:任职|工作)?(?:经验|经历)|背景)$")
_UNSPECIFIED_EMPLOYER = {"头部企业", "行业头部企业", "头部公司", "行业头部公司"}


def norm(text):
    return re.sub(r"\s+", "", unicodedata.normalize("NFKC", str(text or "")).casefold())


def exam_key(text):
    key = re.sub(r"(?:考试)?证书$|考试$", "", norm(text))
    return _EXAMS.get(key, key.replace("-", ""))


def field(item, key):
    return next((f.value for f in item.fields if f.key == key), "")


def _company_subject(term):
    return _EMPLOYER_CONTEXT.sub("", re.sub(r"^(?:具有|具备|有)", "", term))


def _employer_listing(term):
    subject = _company_subject(term)
    if subject == "名企":
        return "", None
    if match := _FORTUNE_LISTING.fullmatch(subject):
        scope = "中国500强" if match["scope"] == "中国" else "世界500强"
        return scope, match["year"]
    return None


def _assess_employer_listing(facts, scope, required_year):
    for item in facts:
        if item.basis != "employer_distinction":
            continue
        company = field(item, "company")
        listing = field(item, "listing")
        year = field(item, "listingYear")
        source = field(item, "listingSource")
        if not (
            company and listing and source and re.fullmatch(r"(?:19|20)\d{2}", year)
        ):
            continue
        if required_year and year != required_year:
            continue
        if scope:
            published = _employer_listing(norm(field(item, "listingBand") or listing))
            if not published or published[0] != scope:
                continue
        return "supported", f"{company} · {year} 年{listing}"
    return _UNKNOWN


def unrestricted_requirement(label):
    """Recognize a bare limit waiver without hiding a qualified preference."""
    bare = str(label or "").strip(" 。.;；")
    return bool(
        _UNRESTRICTED.fullmatch(norm(bare))
        or _UNRESTRICTED_EN.fullmatch(" ".join(bare.split()))
    )


@dataclass(frozen=True)
class Criterion:
    text: str
    required: bool
    subject: str
    kind: str = ""
    level: int = 0
    years: Decimal | None = None
    maximum: bool = False
    ref: str = ""
    experience_group: str | None = None
    tier: str | None = None
    options: tuple["Criterion", ...] = ()
    priority: int = 2
    operator: str = "any"
    same_experience: bool = False
    months_threshold: Decimal | None = None
    legacy_role: bool = False
    requirement_id: str | None = None
    term_id: str | None = None
    facet_code: str | None = None
    max_soft: bool = False
    metric_min: Decimal | None = None
    metric_max: Decimal | None = None
    metric_unit: str | None = None
    recency_months: int | None = None
    expansions: tuple = ()
    use: str | None = None
    use_rank: bool | None = None
    job_evidence: tuple[JobPortraitEvidence, ...] = dataclass_field(
        default=(), compare=False, hash=False
    )

    @property
    def needs_duration(self):
        return self.kind == "years" or any(
            option.needs_duration for option in self.options
        )


def manual_criterion(text, required):
    value = norm(text).strip("。；;")
    value = re.sub(
        r"^(?:须具备|需具备|具备|具有|拥有|持有|取得|会使用|有(?=.+经验$))", "", value
    )
    if re.fullmatch(r"(?:学士|硕士|博士)学位(?:及以上)?", value):
        return Criterion(
            text, required, value, "academic_degree", facet_code="BASIC.EDU_DEGREE"
        )
    degree = re.fullmatch(
        r"(高中及以下|高中|大专|专科|本科|硕士|博士)(?:学历)?(?:及以上|或以上|以上)?(?:学历)?",
        value,
    )
    if degree:
        return Criterion(
            text, required, degree[1], "degree", facet_code="BASIC.EDU_LEVEL"
        )
    duration = re.fullmatch(
        r"(?:至少|最低)?(\d{1,2}(?:\.\d)?)年(?:及以上|以上)?(?:的)?(?:累计)?工作经验",
        value,
    )
    if duration:
        return Criterion(
            text,
            required,
            "工作经验",
            "years",
            years=Decimal(duration[1]),
            facet_code="BASIC.WORK_MONTHS",
        )
    level = re.fullmatch(r"(了解|掌握|熟练|精通)(?:掌握|使用|操作)?(.+)", value)
    tail = re.fullmatch(r"(.+?)[/·:：]?(了解|掌握|熟练|精通)(?:及以上)?", value)
    if level or tail:
        name, grade = (level[2], level[1]) if level else (tail[1], tail[2])
        return Criterion(
            text, required, name, "skill", _LEVELS.index(grade), facet_code="SKILL.USED"
        )
    return Criterion(text, required, value, facet_code="MISC.NOTE")


def published_hard_requirement(row):
    """Keep explicit published must-haves even when automation cannot verify them."""
    return (
        row.get("enabled", True)
        and canonical_portrait_tier(row["tier"]) == "hard"
        and row.get("basis") == "explicit"
        and row["kind"] != "risk"
        and not education_allowance(row)
        and not unrestricted_requirement(row["label"])
    )


def catalog_criteria(header, rows, *, expansions=None, enforce_published_hard=False):
    if "portrait_token" in header:
        yield from _portrait_criteria(
            rows, expansions or {}, enforce_published_hard=enforce_published_hard
        )
        return
    degree = header.get("education_level_min")
    if degree in MINIMUM_EDUCATION:
        level = MINIMUM_EDUCATION[degree]
        yield Criterion(f"{level}及以上", True, level, "degree")
    for key, suffix in [("work_years_min", "至少"), ("work_years_max", "至多")]:
        years = header.get(key)
        if years is not None:
            yield Criterion(
                f"{suffix}{years:g} 年工作经验",
                True,
                "工作经验",
                "years",
                years=Decimal(str(years)),
                maximum=key == "work_years_max",
            )
    for row in rows:
        name = row["requirement_name"]
        if unrestricted_requirement(name):
            continue
        grade = row["min_proficiency_code"] or 0
        years = row["min_years"]
        parts = [name]
        if grade:
            parts.append(
                _LEVELS[grade] if 0 < grade < len(_LEVELS) else "熟练度门槛待核实"
            )
        if years is not None:
            parts.append(f"至少 {years:g} 年")
        if row["evidence_origin"] == 3:
            parts.append("模型建议")
        kind = _KINDS.get(row["requirement_type"], "unrecognized")
        subject = name
        if kind == "skill":
            declared = manual_criterion(name, row["effective_must_have"])
            if declared.kind == "skill":
                grade = max(declared.level, grade)
                subject = declared.subject
        # A concept ID identifies the subject; it does not remove qualifiers in the requirement.
        if re.search(
            r"不要求|不需要|无需|无须|不得|并|且|或者|或|以及|至少|以上|以下|至多|[与和、,，;/；]|\d+(?:\.\d+)?年|经验丰富",
            norm(subject),
        ):
            kind = "unresolved"
        ref = row["certificate_id"] if kind == "certificate" else row["concept_code"]
        yield Criterion(
            " · ".join(parts),
            row["effective_must_have"],
            subject,
            kind,
            grade,
            Decimal(str(years)) if years is not None else None,
            ref=str(ref or ""),
            experience_group=row.get("experience_group") or None,
            legacy_role=kind == "role",
        )


def _portrait_criteria(rows, expansions, *, enforce_published_hard=False):
    for row in rows:
        kind = row["kind"]
        tier = canonical_portrait_tier(row["tier"])
        rule = row.get("rule")
        published_facet = row.get("facet_code")
        if education_allowance(row) or (enforce_published_hard and kind == "risk"):
            continue
        mandatory = enforce_published_hard and published_hard_requirement(row)
        review_only = mandatory and (
            row.get("use_gate") in (False, 0)
            or row.get("use") in {"review", "opportunity"}
            or kind in {*_OPPORTUNITY_KINDS, "candidate_stage"}
            or bool(rule)
            and not rule["terms"]
            or bool(rule)
            and any(
                term["kind"] in {"candidate_stage", "risk"} for term in rule["terms"]
            )
        )
        if review_only:
            yield _unverified_hard_criterion(row, expansions)
            continue
        if (
            not row.get("enabled", True)
            or unrestricted_requirement(row["label"])
            or kind in _OPPORTUNITY_KINDS
            or not published_facet
            and kind in {"candidate_stage", "risk"}
            or tier == "hard"
            and row["basis"] != "explicit"
            or rule
            and any(
                term["kind"] in {"candidate_stage", "risk"} for term in rule["terms"]
            )
        ):
            continue
        facet_code = published_facet or facet_for_job_kind(kind, row["label"])
        facet = FACETS.get(facet_code)
        attrs = _criterion_metadata(row, expansions, facet_code)
        if (
            published_facet
            and facet
            and (
                facet.pair_kind in {"REVIEW_ONLY", "DISPLAY_ONLY"}
                or mandatory
                and QUALIFICATION not in facet.uses
                and not rule
            )
        ):
            if mandatory:
                yield _unverified_hard_criterion(row, expansions, facet_code)
            else:
                yield Criterion(
                    row["label"], False, row["label"], "review", tier=tier, **attrs
                )
            continue
        required = (
            mandatory
            if enforce_published_hard
            else row.get("use_gate", tier == "hard")
            and (not facet or QUALIFICATION in facet.uses or bool(rule))
        )
        if rule:
            terms = (
                term | {"tier": tier, "priority": row.get("priority", 2)}
                for term in rule["terms"]
            )
            branches = [
                [
                    replace(
                        criterion,
                        **_criterion_metadata(term, expansions),
                    )
                    for criterion in _typed_criteria(term, required)
                ]
                for term in terms
            ]
            if mandatory and any(not branch for branch in branches):
                yield _unverified_hard_criterion(row, expansions, facet_code)
                continue
            options = tuple(option for branch in branches for option in branch)
            yield Criterion(
                row["label"],
                required,
                row["label"],
                "group",
                tier=tier,
                options=options,
                operator=rule["operator"],
                same_experience=rule["same_experience"],
                priority=row.get("priority", 2),
                **attrs,
            )
        else:
            compiled = tuple(_typed_criteria(row | {"tier": tier}, required))
            if mandatory and not compiled:
                yield _unverified_hard_criterion(row, expansions, facet_code)
            for criterion in compiled:
                yield replace(criterion, **attrs)


def _unverified_hard_criterion(row, expansions, facet_code=None):
    attrs = _criterion_metadata(row, expansions, facet_code)
    attrs["use"] = "review"
    return Criterion(row["label"], True, row["label"], "review", tier="hard", **attrs)


def _criterion_metadata(row, expansions, facet_code=None):
    identifier = row.get("id") or row.get("requirement_id")
    term_id = row.get("term_id")
    evidence = []
    for proof in row.get("evidence") or []:
        data = dict(proof)
        for key in ("source_id", "sourceId"):
            if isinstance(data.get(key), int):
                data[key] = str(data[key])
        evidence.append(JobPortraitEvidence.model_validate(data))
    reference = condition_reference(row)
    rank = row.get("use_rank")
    return {
        "requirement_id": str(identifier) if identifier else None,
        "term_id": str(term_id) if term_id else None,
        "facet_code": facet_code
        or row.get("facet_code")
        or facet_for_job_kind(row["kind"], row["label"]),
        "job_evidence": tuple(evidence),
        "use": row.get("use"),
        "use_rank": bool(rank) if rank is not None else None,
        "recency_months": row.get("recency_months"),
        "expansions": tuple(
            (candidate, grade, allowed)
            for catalog, candidate, grade, allowed in expansions.get(reference, ())
            if catalog == reference[0]
        ),
    }


def _typed_criteria(row, required):
    name, kind, tier = row["label"], row["kind"], row["tier"]
    unit, priority = row.get("unit"), row.get("priority", 2)
    minimum = (
        Decimal(str(row["min_value"])) if row.get("min_value") is not None else None
    )
    maximum = (
        Decimal(str(row["max_value"])) if row.get("max_value") is not None else None
    )
    if row.get("facet_code") == "BASIC.EDU_DEGREE":
        yield Criterion(
            name, required, name, "academic_degree", tier=tier, priority=priority
        )
        return
    if kind == "education" and unit == "degree" and minimum in MINIMUM_EDUCATION:
        level = MINIMUM_EDUCATION[minimum]
        yield Criterion(
            f"{level}及以上", required, level, "degree", tier=tier, priority=priority
        )
        return
    if (
        kind == "work_years"
        and unit in {"year", "month"}
        and (minimum is not None or maximum is not None)
    ):
        thresholds = tuple(
            Criterion(
                term_label(
                    row
                    | {
                        "min_value": None if cap else limit,
                        "max_value": limit if cap else None,
                    }
                ),
                required,
                "工作经验",
                "years",
                months_threshold=limit * 12 if unit == "year" else limit,
                maximum=cap,
                max_soft=bool(cap and row.get("max_soft")),
                tier=tier,
                priority=priority,
            )
            for cap, limit in ((False, minimum), (True, maximum))
            if limit is not None and (cap or limit > 0)
        )
        if len(thresholds) == 2:
            yield Criterion(
                name,
                required,
                name,
                "group",
                tier=tier,
                priority=priority,
                options=thresholds,
                operator="all",
            )
        elif thresholds:
            yield thresholds[0]
        return
    criterion = _portrait_criterion(name, required, row)
    if kind != "school_tier" and _CHOICE.search(name):
        options = _explicit_options(name, kind, required, row)
        criterion = replace(criterion, kind="unresolved", options=options)
    yield criterion


def _portrait_criterion(name, required, row):
    kind, tier = row["kind"], row["tier"]
    match_kind = {"tool": "skill", "method": "skill"}.get(kind, kind)
    subject = re.sub(
        r"^(?:必须(?:具备|持有|取得|是|为)?|必备|需(?:具备|持有|取得|为)|"
        r"须(?:具备|持有|取得|为)|具备|持有|取得)",
        "",
        interview_relaxation_subject(name).strip(),
    )
    subject = re.sub(r"(?:者)?(?:优先(?:考虑)?|加分)$", "", subject).strip()
    if row.get("recency_months"):
        subject = strip_leading_recency(subject)
    if kind == "current_location":
        subject = re.sub(r"^(?:现居|现住|目前居住在?|当前居住在?|常驻)", "", subject)
    priority = row.get("priority", 2)
    grade = row.get("min_proficiency_code") or 0
    years = (
        Decimal(str(row["min_value"]))
        if row.get("unit") == "year" and row.get("min_value") is not None
        else None
    )
    if match_kind in {"industry", "role"} and years is not None:
        subject = _TRAILING_YEARS.sub("", _LEADING_YEARS.sub("", subject))
    if match_kind in {"skill", "language"}:
        declared = manual_criterion(subject, required)
        if declared.kind == "skill":
            subject, grade = declared.subject, max(grade, declared.level)
    if (
        kind == "education"
        and (declared := manual_criterion(subject, required)).kind == "degree"
    ):
        return replace(declared, text=name, tier=tier, priority=priority)
    if (
        kind not in _PORTRAIT_COMPARABLE
        or kind not in {"school_tier", "current_location"}
        and not (kind == "company" and _employer_listing(norm(subject)))
        and _COMPOUND.search(norm(subject))
        or kind == "industry"
        and row.get("max_value") is not None
    ):
        match_kind = "unresolved"
    ref = row.get("concept_ref") or row.get(
        "certificate_id" if match_kind == "certificate" else "concept_code"
    )
    return Criterion(
        name,
        required,
        subject,
        match_kind,
        level=grade,
        years=years,
        ref=str(ref or ""),
        experience_group=row.get("experience_group"),
        tier=tier,
        priority=priority,
        metric_min=Decimal(str(row["min_value"]))
        if row.get("min_value") is not None
        else None,
        metric_max=Decimal(str(row["max_value"]))
        if row.get("max_value") is not None
        else None,
        metric_unit=row.get("unit"),
    )


def _explicit_options(name, kind, required, row):
    if (
        kind
        not in {
            "education",
            "major",
            "skill",
            "tool",
            "method",
            "language",
            "certificate",
        }
        or any(row.get(field) is not None for field in ("min_value", "max_value"))
        or row.get("min_proficiency_code")
    ):
        return ()
    name = re.sub(r"(?:\s*均可|\s*二选一|\s*满足其一|\s*任选其一)[。.]*$", "", name)
    parts = [value.strip() for value in _CHOICE.split(name)]
    if not 2 <= len(parts) <= 4 or not all(
        value
        and not re.search(r"若|如有|如果|且|和|与|并|同时|以下|不少于|[()（）]", value)
        for value in parts
    ):
        return ()
    options = tuple(
        _portrait_criterion(
            value, required, row | {"certificate_id": None, "concept_code": None}
        )
        for value in parts
    )
    return options if all(option.kind != "unresolved" for option in options) else ()


def _threshold(value, threshold, note, maximum=False):
    supported = value <= threshold if maximum else value >= threshold
    return ("supported" if supported else "gap", note)


def _fields_match(term, feature, field_name, catalog="", reference=""):
    if reference:
        return any(
            ref.catalog == catalog and ref.reference == reference
            for ref in feature.catalog_refs
        )
    return (
        bool(term)
        and norm(field(feature, field_name) if field_name else feature.label) == term
    )


def _role_record_matches(rule, item, term):
    untyped = not rule.kind or rule.legacy_role
    catalogs = (
        {"position", "function"}
        if untyped
        else {"position" if rule.kind == "role" else "function"}
    )
    refs = [ref.reference for ref in item.catalog_refs if ref.catalog in catalogs]
    if rule.ref:
        return rule.ref in refs
    # Legacy role records share one basis for positions and functions. Typed
    # conditions need a catalog or the separate fields of the source episode.
    return (untyped or bool(refs)) and _fields_match(
        term.removesuffix("经验"), item, "rawRole"
    )


def _skill(rule, skills):
    matches = [
        item
        for item in skills
        if _fields_match(norm(rule.subject), item, "", "skill", rule.ref)
    ]
    if rule.level >= len(_LEVELS) or not matches:
        return _UNKNOWN
    needed_months = _duration_floor(rule)
    if rule.metric_unit in {"year", "month"} and rule.metric_max is not None:
        return "unknown", "技能使用时长的上限需要单独核实"
    if not (rule.level or needed_months is not None):
        practiced = next((i for i in matches if i.basis == "skill_practice"), None)
        if practiced:
            return "supported", f"{practiced.label}有使用实践"
        return "supported", f"自述技能 · {matches[0].label}"
    # A qualification with two gates needs both within one disclosure.
    candidates = []
    for item in matches:
        level = field(item, "level")
        years = re.fullmatch(r"(\d+(?:\.\d+)?)\s*年", field(item, "years"))
        checks = []
        if rule.level:
            checks.append(
                _threshold(_LEVELS.index(level), rule.level, "自述" + level)
                if level in _LEVELS[1:]
                else _UNKNOWN
            )
        if needed_months is not None:
            disclosed = (
                _threshold(
                    Decimal(years[1]) * 12, needed_months, f"披露使用 {years[1]} 年"
                )
                if years
                else _UNKNOWN
            )
            if rule.facet_code and disclosed[0] == "gap":
                disclosed = "partial", disclosed[1]
            checks.append(disclosed)
        if all(state == "supported" for state, _ in checks):
            return "supported", item.label + " · " + "，".join(
                note for _, note in checks
            )
        gap = next((note for state, note in checks if state == "gap"), None)
        candidates.append(("gap", item.label + " · " + gap) if gap else _UNKNOWN)
    if candidates and all(state == "gap" for state, _ in candidates):
        return candidates[0]
    return (
        "partial" if rule.facet_code else "unknown",
        f"有{matches[0].label}记录，所需等级或年限尚待核实",
    )


def _mandarin_grade(text):
    for index, grade in enumerate(_MANDARIN):
        if text in (grade, grade[0] + grade[2]):
            return index
    return None


def _education_mode(term, facts):
    modes = {
        "非全日制": ("studyMode", "非全日制"),
        "全日制": ("studyMode", "全日制"),
        "非统招": ("admissionMode", "非统招"),
        "统招": ("admissionMode", "统招"),
    }
    checks = {}
    for name, (key, value) in modes.items():
        if name in term and key not in checks:
            checks[key] = value
            term = term.replace(name, "")
    level = next(
        (
            (name, code)
            for name, code in sorted(
                _EXACT_ACADEMIC.items(), key=lambda pair: -len(pair[0])
            )
            if name in term
        ),
        None,
    )
    if level:
        term = term.replace(level[0], "")
    term = re.sub(r"要求|学历|及以上|或以上|以上|教育|[、·]", "", term)
    if not checks or term:
        return _UNKNOWN
    for item in facts:
        if item.basis != "education_record" or not all(
            norm(field(item, key)) == expected for key, expected in checks.items()
        ):
            continue
        if level:
            actual = _EXACT_ACADEMIC.get(norm(field(item, "degree")))
            if actual is None or actual < level[1]:
                continue
        return "supported", "同段教育记录 · " + "、".join(
            filter(None, (field(item, "degree"), *checks.values()))
        )
    return _UNKNOWN


_DEGREE_NAMES = re.compile(
    r"(?:取得|已获(?:得)?|获得|授予)?"
    r"(?P<discipline>哲学|经济学|法学|教育学|文学|历史学|理学|工学|农学|医学|军事学|管理学|艺术学|"
    r"工程|金融|工商管理|公共管理|临床医学)?(?P<type>专业|学术型|专业型)?"
    r"(?P<name>学士|硕士|博士)(?:专业)?学位"
)
_DEGREE_DISCLOSURE = re.compile(
    r"(?P<discipline>哲学|经济学|法学|教育学|文学|历史学|理学|工学|农学|医学|军事学|管理学|艺术学|"
    r"工程|金融|工商管理|公共管理|临床医学)?(?P<name>学士|硕士|博士)"
)
_DEGREE_LEVEL = {"学士": 1, "硕士": 2, "博士": 3}


def _academic_degree(rule, facts):
    target = norm(rule.subject)
    minimum = target.endswith(("及以上", "或以上", "以上"))
    target = re.sub(r"(?:及以上|或以上|以上)$", "", target)
    requirement = _DEGREE_NAMES.fullmatch(target)
    if not requirement:
        return "unknown", "学位名称或比较口径需要确认"
    for item in facts:
        if (
            item.basis != "education_record"
            or norm(field(item, "educationStatus")) == "在读"
        ):
            continue
        original = field(item, "degreeName")
        if not original and _DEGREE_NAMES.fullmatch(norm(field(item, "degree"))):
            original = field(item, "degree")
        value = norm(original)
        match = _DEGREE_NAMES.fullmatch(value)
        if not match:
            # A named degree in the archive field carries more information than
            # the display's fallback education level. Bare 硕士/博士 stay ambiguous.
            match = _DEGREE_DISCLOSURE.fullmatch(value)
            if not match or not (match["discipline"] or value == "学士"):
                continue
        if (
            requirement["discipline"]
            and match["discipline"] != requirement["discipline"]
        ):
            continue
        if requirement["type"] and match.groupdict().get("type") != requirement["type"]:
            continue
        actual, wanted = (
            _DEGREE_LEVEL[match["name"]],
            _DEGREE_LEVEL[requirement["name"]],
        )
        if actual == wanted or minimum and actual > wanted:
            return "supported", "原文披露学位 · " + original
    return "unknown", "当前画像缺少符合要求的已取得学位记录"


_MANAGEMENT_HEADCOUNT = re.compile(
    r"(?P<action>直接下属(?:为|共|有)?|(?:直接)?管理(?:了|过)?)(?P<approx>约)?(?P<count>\d+)"
    r"(?P<estimate>余|多)?(?:人|名|位)(?P<object>直属下属|直属成员|直属人员|直接下属|下属|团队成员|成员|团队)?"
)
_MANAGEMENT_DURATION = re.compile(
    r"(?:连续|持续|累计|历时|满|达|管理时长(?:为)?)(?P<amount>\d+(?:\.\d+)?)(?P<unit>个?月|年)"
)
_MANAGEMENT_REQUIRED_COUNT = re.compile(
    r"(?P<count>\d+)(?:人|名|位)(?:直属|直接|下属|成员|团队)"
)
_MANAGEMENT_REQUIRED_DURATION = re.compile(
    r"(?P<amount>\d+(?:\.\d+)?)(?P<unit>个?月|年)(?:以上|及以上)?(?:的)?(?:直接|团队|管理|带队|$)"
)


def _disclosed_months(match):
    return Decimal(match["amount"]) * (12 if match["unit"] == "年" else 1)


def _direct_management(rule, facts):
    subject = norm(rule.subject)
    count = _MANAGEMENT_REQUIRED_COUNT.search(subject)
    min_count = Decimal(count["count"]) if count else None
    max_count = None
    min_months = rule.months_threshold
    if min_months is None and rule.years is not None:
        min_months = rule.years * 12
    if min_months is None:
        duration = _MANAGEMENT_DURATION.search(
            subject
        ) or _MANAGEMENT_REQUIRED_DURATION.search(subject)
        min_months = _disclosed_months(duration) if duration else None
    unit = rule.metric_unit
    if unit in {"person", "people", "headcount", "count"}:
        if rule.metric_min is not None:
            min_count = rule.metric_min
        max_count = rule.metric_max
    elif min_count is not None and re.search(r"至多|最多|不超过|以下", subject):
        max_count, min_count = min_count, None
    if unit in {"year", "month"} and rule.metric_max is not None:
        return "unknown", "直接管理累计时长的上限需要单独核实"
    if re.search(r"(?:至多|最多|不超过)\d+(?:\.\d+)?(?:个?月|年)", subject):
        return "unknown", "直接管理累计时长的上限需要单独核实"
    if unit in {"year", "month"} and rule.metric_min is not None:
        min_months = rule.metric_min * (12 if unit == "year" else 1)
    if (
        re.search(r"\d", subject)
        and min_count is None
        and min_months is None
        and max_count is None
    ):
        return "unknown", "人数或直接管理时长的口径需要确认"
    strict_count = bool(re.search(r"(?:超过|大于)\d+(?:人|名|位)", subject))
    strict_months = bool(re.search(r"(?:超过|大于)\d+(?:\.\d+)?(?:个?月|年)", subject))
    needs_reports = bool(re.search(r"直属|直接下属", subject))
    partial = None
    for item in facts:
        if item.basis != "people_management":
            continue
        action = field(item, "action") or item.value
        if MANAGEMENT not in people_actions(action):
            continue
        origin = norm(action)
        count = _MANAGEMENT_HEADCOUNT.search(origin)
        direct_reports = bool(
            count
            and (
                count["action"].startswith("直接下属")
                or count["object"] in {"直属成员", "直属下属", "直属人员", "直接下属"}
            )
        )
        if not direct_reports and not re.match(
            r"^(?:本人|我)?(?:曾|独立|主要)?直接管理", origin
        ):
            continue
        duration = _MANAGEMENT_DURATION.search(origin)
        checked_count = (
            Decimal(count["count"])
            if count and not count["approx"] and (direct_reports or not needs_reports)
            else None
        )
        count_passes = (
            min_count is None
            or checked_count is not None
            and (
                checked_count > min_count
                if strict_count
                else checked_count >= min_count
            )
        )
        months_pass = (
            min_months is None
            or duration is not None
            and (
                _disclosed_months(duration) > min_months
                if strict_months
                else _disclosed_months(duration) >= min_months
            )
        )
        if (
            (not needs_reports or direct_reports)
            and count_passes
            and (
                max_count is None
                or checked_count is not None
                and not count["estimate"]
                and checked_count <= max_count
            )
            and months_pass
        ):
            return "supported", "本人直接管理 · " + action
        if partial is None:
            partial = (
                "已有本人直接管理记录，所需人数、直属关系或管理时长待核实 · " + action
            )
    return ("partial", partial) if partial else _UNKNOWN


_OUTCOME_METRIC = re.compile(
    r"(?P<actor>本人|个人|我|独立)?(?:在)?"
    r"(?P<period>一年内|1年内|12个月内|半年内|6个月内|一季度内|3个月内|一月内|1个月内|每年|每季度|每月|(?:19|20)\d\d年)?"
    r"(?:内|累计|独立|由本人)?(?P<metric>签约|成交|续约|交付|开发|新增|完成)"
    r"(?:了|达成)?(?P<quantifier>不少于|达到|至少|超过|至多|不超过|约)?"
    r"(?P<amount>\d+(?:\.\d+)?)(?P<estimate>余|多|\+)?"
    r"(?P<unit>家|台|套|件|单|项|个|次|人|名)"
    r"(?P<object>[\u4e00-\u9fff]{1,16}?)(?:及以上|以上|及以下|以下)?"
)
_OUTCOME_PERIOD = {
    "一年内": "12个月内",
    "1年内": "12个月内",
    "半年内": "6个月内",
    "一季度内": "3个月内",
    "一月内": "1个月内",
}
_OUTCOME_UNCERTAIN = re.compile(
    r"预计|计划|拟|目标|力争|未达|未完成|尚未|团队共同|团队完成|团队共计|协助|参与"
)


def _achievement(rule, facts):
    subject = norm(rule.subject).strip("。；;")
    target = _OUTCOME_METRIC.fullmatch(subject)
    if not target or target["quantifier"] == "约":
        return "unknown", "个人成果的指标、单位或比较周期需要确认"
    period = _OUTCOME_PERIOD.get(target["period"], target["period"])
    min_value = rule.metric_min
    max_value = rule.metric_max
    if min_value is None and max_value is None:
        if re.search(r"至多|不超过|以下", subject):
            max_value = Decimal(target["amount"])
        else:
            min_value = Decimal(target["amount"])
    unit = rule.metric_unit
    if unit and unit not in {target["unit"], "count"}:
        return "unknown", "岗位成果使用的计量单位需要确认"
    partial = None
    strict_minimum = target["quantifier"] == "超过"
    for item in facts:
        if item.basis != "outcome":
            continue
        statement = field(item, "outcome") or item.value
        value = norm(statement).strip("。；;")
        if _OUTCOME_UNCERTAIN.search(value):
            continue
        measured = _OUTCOME_METRIC.fullmatch(value)
        if (
            not measured
            or not (measured["actor"] or _PERSONAL_OUTCOME.search(value))
            or any(measured[key] != target[key] for key in ("metric", "object", "unit"))
        ):
            continue
        seen_period = _OUTCOME_PERIOD.get(measured["period"], measured["period"])
        amount = Decimal(measured["amount"])
        quantifier = measured["quantifier"]
        taken_as_exact = not measured["estimate"] and not quantifier
        lower_passes = min_value is None or (
            amount > min_value if strict_minimum else amount >= min_value
        )
        if (
            (not period or seen_period == period)
            and quantifier not in {"约", "至多", "不超过"}
            and lower_passes
            and (max_value is None or taken_as_exact and amount <= max_value)
        ):
            return "supported", "本人披露成果 · " + statement
        if partial is None:
            partial = "已有同指标个人成果，所需数量或周期待核实 · " + statement
    return ("partial", partial) if partial else _UNKNOWN


def assess(rule, facts, months, as_of):
    term = norm(rule.subject)
    if rule.kind == "review":
        return (
            "unknown",
            "须人工核实该硬性条件，确认前不能进入推荐列表"
            if rule.required
            else "此项由招聘人员查看来源后核实",
        )
    if rule.facet_code == "BASIC.EDU_DEGREE":
        return _academic_degree(rule, facts)
    if rule.facet_code == "ROLE.MANAGEMENT":
        return _direct_management(rule, facts)
    if rule.facet_code == "EXP.ACHIEVEMENT":
        return _achievement(rule, facts)
    if rule.kind == "unresolved":
        return "unknown", "这项要求含有额外条件，请逐项核实"
    if rule.kind == "years":
        return (
            _UNKNOWN
            if months is None
            else _threshold(
                Decimal(months),
                rule.months_threshold
                if rule.months_threshold is not None
                else rule.years * 12,
                f"当前画像累计工作 {months} 个月",
                rule.maximum,
            )
        )
    if rule.kind == "degree":
        reported = [
            norm(field(i, "degree"))
            for i in facts
            if i.basis == "education_record"
            and norm(field(i, "educationStatus")) != "在读"
        ]
        levels = _EXACT_ACADEMIC if term == MINIMUM_EDUCATION[1] else _ACADEMIC
        degrees = [levels[label] for label in reported if label in levels]
        if not degrees:
            return _UNKNOWN
        highest = max(degrees)
        if highest < _ACADEMIC[term] and any(label not in levels for label in reported):
            return "unknown", "其他已披露学历的层级尚待核实"
        highest_label = MINIMUM_EDUCATION.get(highest, "初中及以下")
        if (
            highest == 1
            and _COARSE_EDUCATION in reported
            and not any(_EXACT_ACADEMIC.get(label) == 1 for label in reported)
        ):
            highest_label = _COARSE_EDUCATION
        return _threshold(highest, _ACADEMIC[term], "已披露最高学历 · " + highest_label)
    if rule.kind == "education_mode":
        return _education_mode(term, facts)
    skills = [i for i in facts if i.basis in ("skill_declared", "skill_practice")]
    if rule.kind == "skill":
        return _skill(rule, skills)
    if rule.kind == "language" and rule.level and rule.years is None:
        grades = [
            (norm(field(item, "level")), item)
            for item in facts
            if item.basis == "language_record"
            and norm(field(item, "ability")) in _OVERALL_LANGUAGE
            and _fields_match(term, item, "", "language", rule.ref)
            and _current_credential(item, as_of)
        ]
        matched = [
            (_LEVELS.index(grade), item)
            for grade, item in grades
            if grade in _LEVELS[1:]
        ]
        if matched:
            level, item = max(matched, key=lambda value: value[0])
            return _threshold(
                level, rule.level, item.label + " · 自述" + _LEVELS[level]
            )
        return _UNKNOWN
    if (
        rule.level
        or rule.years is not None
        or (
            rule.kind in {"industry", "role", "function"}
            and (
                _scope_minimum_months(rule) is not None
                or rule.metric_unit in {"year", "month"}
                and rule.metric_max is not None
            )
        )
    ):
        return "unknown", "这项要求的等级或专项年限需要进一步核实"
    if (
        rule.kind in ("", "company")
        and not rule.ref
        and (employer := _employer_listing(term))
    ):
        return _assess_employer_listing(facts, *employer)
    mandarin = re.fullmatch(
        r"普通话(?:水平)?([一二三]级[甲乙]等|[一二三][甲乙])(?:及以上)?", term
    )
    if mandarin and rule.kind in ("", "language", "certificate"):
        found = []
        for i in facts:
            if i.basis not in ("language_record", "exam_certificate", "credential"):
                continue
            grade = field(i, "level") if norm(i.label) == "普通话" else ""
            if i.basis in ("exam_certificate", "credential"):
                match = re.fullmatch(
                    r"普通话(?:水平(?:测试)?)?([一二三]级[甲乙]等)(?:证书)?",
                    norm(field(i, "name")),
                )
                if match:
                    grade = match[1]
            if _mandarin_grade(grade) is not None and _current_credential(i, as_of):
                found.append(_mandarin_grade(grade))
        if found:
            return _threshold(
                max(found),
                _mandarin_grade(mandarin[1]),
                "已披露普通话" + _MANDARIN[max(found)],
            )
        return _UNKNOWN
    school_attributes = school_tiers(term) if rule.kind in {"", "school_tier"} else ()
    if school_attributes or not rule.kind and term in {"qs100", "qs前100"}:
        for item in facts:
            if item.basis == "school_directory":
                attrs = {
                    norm(v).removesuffix("工程")
                    for v in field(item, "schoolAttributes").split("、")
                }
                if attrs.intersection(school_attributes):
                    return "supported", item.label + " · " + field(
                        item, "schoolAttributes"
                    )
                if term in {"qs100", "qs前100"}:
                    rank = re.fullmatch(
                        r"(?:并列|=)?(?:第)?([1-9]\d{0,2})(?:名)?",
                        norm(field(item, "qsRank")),
                    )
                    edition = field(item, "qsEdition")
                    if (
                        rank
                        and int(rank[1]) <= 100
                        and field(item, "qsSource")
                        and re.fullmatch(r"(?:19|20)\d{2}", edition)
                    ):
                        return (
                            "supported",
                            f"{item.label} · QS {edition} 第 {rank[1]} 名",
                        )
        return _UNKNOWN
    if rule.kind in ("", "experience", "responsibility_scope") and term in (
        _MANAGEMENT | _PROJECT_MANAGEMENT
    ):
        for item in facts:
            action = field(item, "action") or item.value
            if term in _PROJECT_MANAGEMENT and item.basis == "project_lead":
                return "supported", action
            if item.basis == "people_management" and term in _MANAGEMENT:
                required_action = MENTORING if term.startswith("带教") else MANAGEMENT
                if required_action in people_actions(action):
                    return "supported", action
        return _UNKNOWN
    if not rule.kind:
        if term.endswith(("项目实践", "项目经验")):
            subject = term[:-4]
            used = next(
                (
                    i
                    for i in skills
                    if norm(i.label) == subject
                    and i.basis == "skill_practice"
                    and field(i, "project")
                ),
                None,
            )
            if used:
                return "supported", f"{used.label}用于{field(used, 'project')}"
        result = _skill(rule, skills)
        if result[0] == "supported":
            return result
    for i in facts:
        if rule.kind in ("", "certificate", "language") and i.basis in (
            "exam_certificate",
            "credential",
        ):
            same = (
                any(
                    r.catalog == "certificate" and r.reference == rule.ref
                    for r in i.catalog_refs
                )
                if rule.ref
                else exam_key(term) == exam_key(field(i, "name") or i.label)
            )
            if same and _current_credential(i, as_of):
                return "supported", "持有" + i.label
        if (
            rule.kind in ("", "language")
            and i.basis == "language_record"
            and _fields_match(term, i, "", "language", rule.ref)
            and _current_credential(i, as_of)
        ):
            return "supported", "已披露语言 · " + i.label
        if (
            rule.kind in ("", "major")
            and i.basis == "education_record"
            and _fields_match(term.removesuffix("专业"), i, "major", "major", rule.ref)
        ):
            return "supported", "所学专业 · " + field(i, "major")
        if (
            rule.kind in ("", "role", "function")
            and i.basis == "role_record"
            and _role_record_matches(rule, i, term)
        ):
            label = "经历中的职能" if rule.kind == "function" else "经历中的岗位或角色"
            return "supported", f"{label} · {field(i, 'rawRole') or i.label}"
        if rule.kind == "achievement" and i.basis == "outcome":
            statement = field(i, "outcome") or i.value
            if term == norm(statement) and _PERSONAL_OUTCOME.search(statement):
                return "supported", "个人成果记录 · " + statement
        if rule.kind in ("", "industry") and i.basis in (
            "resume_industry",
            "company_directory",
            "project_context",
        ):
            project_only = term.endswith(("项目经验", "项目场景"))
            if (i.basis == "project_context") != project_only:
                continue
            short = (
                term.removesuffix("项目经验")
                .removesuffix("项目场景")
                .removesuffix("经验")
                .removesuffix("行业")
            )
            same = (
                any(
                    r.catalog == "industry" and r.reference == rule.ref
                    for r in i.catalog_refs
                )
                if rule.ref
                else short
                in {
                    norm(i.label).removesuffix("行业"),
                    norm(field(i, "rawIndustry")).removesuffix("行业"),
                }
                - {""}
            )
            if same:
                return "supported", (
                    "项目业务场景 · " if i.basis == "project_context" else "任职行业 · "
                ) + i.label
    return _UNKNOWN


def _occupational_evidence(rule, experiences):
    term = norm(rule.subject)
    kind = rule.kind
    if (
        kind == "company"
        and not rule.ref
        and (_employer_listing(term) or _company_subject(term) in _UNSPECIFIED_EMPLOYER)
    ):
        return None
    if kind == "experience" and term.endswith(("项目经验", "项目经历")):
        kind = "project"
    if kind not in {
        "company",
        "business_domain",
        "client_sector",
        "project",
        "role",
        "function",
        "experience",
        "responsibility_scope",
    }:
        return None
    if rule.level or rule.years is not None:
        return None
    labels = {
        "company": "任职企业",
        "project": "项目记录",
        "business_domain": "本人处理的业务",
        "client_sector": "服务的客户行业",
        "role": "经历中的岗位或角色",
        "function": "经手职能",
        "experience": "相关经历",
        "responsibility_scope": "本人负责范围",
    }
    suffixes = {
        "company": ("任职经验", "工作经验", "经历"),
        "project": ("项目经验", "项目经历", "经验", "经历"),
        "business_domain": ("业务经验", "领域经验", "经验"),
        "client_sector": ("行业客户经验", "客户经验", "行业"),
        "role": ("工作经验", "任职经验", "经验", "经历"),
        "function": ("工作经验", "经验"),
        "experience": ("相关经验", "工作经验", "任职经验", "经验", "经历"),
        "responsibility_scope": (),
    }
    for suffix in suffixes[kind]:
        if term.endswith(suffix):
            term = term.removesuffix(suffix)
            break
    for item in experiences:
        source = item.source
        if kind == "company":
            if (
                item.kind != "work"
                or not item.company
                or (
                    not rule.ref
                    and norm(item.company) != term
                    or rule.ref
                    and rule.ref not in {item.company_code, item.company_id}
                )
            ):
                continue
            name, evidence = item.company, item.company
        elif kind == "project":
            if item.kind != "project" or not item.project:
                continue
            project = norm(item.project)
            if project != term and (
                not (title := term.removesuffix("项目"))
                or project.removesuffix("项目") != title
            ):
                continue
            name, evidence = item.project, item.project
        elif kind == "role":
            if rule.ref:
                if rule.ref != item.position_code:
                    continue
                name = item.position or item.role or rule.subject
            else:
                name = next(
                    (
                        value
                        for value in (item.position, item.role)
                        if norm(value) == term
                    ),
                    None,
                )
                if not name:
                    continue
            evidence = name
        elif kind == "function" and (
            rule.ref == item.function_code
            if rule.ref
            else item.function_name and norm(item.function_name) == term
        ):
            name = evidence = item.function_name or rule.subject
        elif kind in {"function", "experience", "responsibility_scope"}:
            statements = (
                part.strip()
                for statement in (item.responsibilities, item.activity)
                if statement
                for part in re.split(r"[。；;\n，,]", statement)
                if part.strip()
            )
            pattern = FUNCTION_PATTERNS.get(term)
            evidence = next(
                (
                    part
                    for part in statements
                    if term
                    and not _OTHER_ACTOR.search(part)
                    and (
                        pattern
                        and pattern.search(part)
                        or norm(part) == term
                        or re.match(
                            r"^(?:本人|独立|主导|负责|执行|承担|处理|受理|交付)", part
                        )
                        and term in norm(part)
                    )
                ),
                None,
            )
            if evidence is None and kind == "experience":
                evidence = next(
                    (
                        name
                        for name in (item.position, item.role, item.function_name)
                        if name and norm(name) == term
                    ),
                    None,
                )
            if evidence is None:
                continue
            name = rule.subject
        else:
            relationship = {
                "business_domain": "direct_business",
                "client_sector": "customer_industry",
            }[kind]
            match = next(
                (
                    industry
                    for industry in item.industries
                    if industry.relationship == relationship
                    and (
                        not rule.required
                        or industry.origin in {"resume_field", "resume_statement"}
                    )
                    and (
                        industry.concept_code == rule.ref
                        if rule.ref
                        else term
                        in {norm(industry.name), norm(industry.raw_name)} - {""}
                    )
                ),
                None,
            )
            if match is None:
                continue
            name, evidence = match.name, match.evidence
        return (
            "supported",
            labels[kind] + " · " + name,
            [
                ProfileEvidence(
                    resume_id=source.resume_id,
                    revision=source.revision,
                    source_type=source.source_type,
                    record_id=source.record_id,
                    supplement_id=source.supplement_id,
                    snippet=mask_credential_identifiers(evidence, mask_bare=False)[
                        :500
                    ],
                )
            ],
        )
    return None


def _duration_floor(rule):
    if rule.maximum:
        return None
    if rule.months_threshold is not None:
        return rule.months_threshold
    if rule.metric_unit in {"year", "month"} and rule.metric_min is not None:
        return rule.metric_min * (12 if rule.metric_unit == "year" else 1)
    return rule.years * 12 if rule.years is not None else None


def _scope_minimum_months(rule):
    return None if rule.level else _duration_floor(rule)


def _industry_duration(rule, durations):
    threshold = _scope_minimum_months(rule)
    if rule.kind != "industry" or threshold is None:
        return None
    term = norm(rule.subject)
    if re.search(r"项目|客户", rule.text):
        return None
    term = term.removesuffix("工作经验").removesuffix("经验").removesuffix("行业")
    matching = [
        item
        for item in durations
        if (
            item.concept_code == rule.ref
            if rule.ref
            else term and norm(item.name).removesuffix("行业") == term
        )
    ]
    if not matching:
        return None
    duration = max(
        matching, key=lambda item: -1 if item.min_months is None else item.min_months
    )
    months = duration.min_months
    supported = months is not None and months >= threshold
    if not supported and not rule.facet_code:
        return None
    observation = (
        f"{duration.name} · 可证任职至少 {months} 个月"
        if months is not None
        else f"{duration.name} · 已有任职记录，日期范围待核实"
    )
    return (
        "supported" if supported else "partial",
        observation if supported else observation + "，尚未证实达到要求",
        [
            ProfileEvidence(
                resume_id=source.resume_id,
                revision=source.revision,
                source_type=source.source_type,
                record_id=source.record_id,
                supplement_id=source.supplement_id,
                snippet=source.snippet or observation,
            )
            for source in duration.sources
        ],
    )


def _occupational_date_bounds(value, precision):
    # The public occupation stores only the disclosed date precision.
    if not value:
        return None
    date_text = str(value)
    if len(date_text) < {1: 4, 2: 7, 3: 10}.get(precision, 11):
        return None
    date_text += {4: "-01-01", 7: "-01"}.get(len(date_text), "")
    try:
        return date_bounds(date_text, precision)
    except ValueError:
        return None


def _documented_span(item, as_of):
    start = _occupational_date_bounds(item.start_date, item.start_precision)
    end = _occupational_date_bounds(item.end_date, item.end_precision)
    if item.ongoing:
        if item.end_date:
            return None
        end = (as_of, as_of)
    if start and end:
        first, last = start[1], min(end[0], as_of)
        if first <= last:
            return first, last
    return None


def _scope_proof(item, snippet):
    return ProfileEvidence(
        resume_id=item.source.resume_id,
        revision=item.source.revision,
        source_type=item.source.source_type,
        record_id=item.source.record_id,
        supplement_id=item.source.supplement_id,
        snippet=mask_credential_identifiers(snippet, mask_bare=False)[:500],
    )


def _role_duration(rule, experiences, as_of):
    threshold = _scope_minimum_months(rule)
    if rule.kind not in {"role", "function"} or threshold is None:
        return None
    name = norm(rule.subject).removesuffix("工作经验").removesuffix("经验")
    spans, evidence = [], []
    for item in experiences:
        function = rule.kind == "function"
        code = item.function_code if function else item.position_code
        label = item.function_name if function else item.position or item.role
        terms = (
            {norm(item.function_name)}
            if function
            else {norm(item.position), norm(item.role)}
        )
        if item.kind != "work" or (
            rule.ref != code if rule.ref else name not in terms - {""}
        ):
            continue
        snippet = f"{label or name} · 任职日期范围待核实"
        if span := _documented_span(item, as_of):
            first, last = span
            spans.append(span)
            snippet = f"{label or name} · {first.isoformat()}–{last.isoformat()}"
        evidence.append(_scope_proof(item, snippet))
    label = "同职能记录" if rule.kind == "function" else "同岗位记录"
    months = _months(spans)
    if spans and months >= threshold:
        return "supported", f"{label} · 可证任职至少 {months} 个月", evidence
    if rule.facet_code and evidence:
        note = (
            f"可证任职至少 {months} 个月，尚未证实达到要求"
            if spans
            else "有相关任职，日期范围待核实"
        )
        return "partial", f"{label} · {note}", evidence
    return None


def _skill_duration(rule, experiences, as_of):
    threshold = _scope_minimum_months(rule)
    if not rule.facet_code or rule.kind != "skill" or threshold is None:
        return None
    name = norm(rule.subject)
    spans, evidence = [], []
    for item in experiences:
        matching = [
            skill
            for skill in item.skills
            if (
                skill.concept_code == rule.ref
                if rule.ref
                else name and norm(skill.name) == name
            )
        ]
        if not matching:
            continue
        scope = _documented_span(item, as_of)
        proved = next(
            (
                skill
                for skill in matching
                if re.search(
                    rf"(?:^|[，,。；;])(?:本人|我)?全程(?:使用|应用|运用|采用|操作){re.escape(norm(skill.name))}(?![a-z0-9_])",
                    norm(skill.evidence),
                )
            ),
            None,
        )
        if scope and proved:
            spans.append(scope)
        evidence.append(_scope_proof(item, (proved or matching[0]).evidence))
    if not evidence:
        return None
    months = _months(spans)
    label = "同项技能实践"
    if spans and months >= threshold:
        return "supported", f"{label} · 可证持续使用至少 {months} 个月", evidence
    note = (
        f"可证持续使用至少 {months} 个月，尚未证实达到要求"
        if spans
        else "有使用记录，持续时长待核实"
    )
    return "partial", f"{label} · {note}", evidence


def _current_credential(item, as_of):
    for key, future in (("validUntil", False), ("validFrom", True), ("issuedOn", True)):
        raw = field(item, key)
        if raw:
            try:
                stamp = date.fromisoformat(raw)
            except ValueError:
                return False
            if (future and stamp > as_of) or (not future and stamp < as_of):
                return False
    return True


def _published_career(connection, talent_id, profile_version):
    profile = talent_portrait.c
    return connection.execute(
        select(profile.id, profile.total_work_months).where(
            profile.talent_id == talent_id,
            profile.profile_version == profile_version,
            profile.state == ProfileState.AVAILABLE,
            profile.is_deleted == 0,
        )
    ).first()


def published_work_evidence(connection, profile_id, profile_version):
    evidence = talent_portrait_evidence.c
    rows = connection.execute(
        select(
            evidence.source_resume_id,
            evidence.source_revision,
            evidence.source_type,
            evidence.source_record_id,
            evidence.supplement_id,
            evidence.redacted_snippet,
        )
        .where(
            evidence.profile_id == profile_id,
            evidence.profile_version == profile_version,
            evidence.target_kind == "metric",
            evidence.target_id == profile_id,
            evidence.target_key == "total_work_months",
            evidence.is_deleted == 0,
        )
        .order_by(evidence.id)
    ).mappings()
    return [
        ProfileEvidence(
            resume_id=str(row["source_resume_id"]),
            revision=row["source_revision"],
            source_type=row["source_type"],
            record_id=str(row["source_record_id"]),
            supplement_id=str(row["supplement_id"]) if row["supplement_id"] else None,
            snippet=row["redacted_snippet"]
            or (
                "已确认简历的归档工龄"
                if row["source_type"] == "resume_basic"
                else "累计工龄采用的任职记录"
            ),
        )
        for row in rows
    ]


def _experience_key(source):
    return source.resume_id, source.revision, source.source_type, source.record_id


def _scoped_facts(facts):
    scopes = defaultdict(list)
    for item in facts:
        keys = {
            _experience_key(ref)
            for ref in getattr(item, "evidence", ())
            if ref.source_type in _EXPERIENCE_TABLES | {"resume_education"}
        }
        # A conclusion from several different episodes cannot prove a single one.
        if len(keys) == 1:
            scopes[next(iter(keys))].append(item)
    return scopes


def _semantic_evidence(rule, experiences):
    """Use accepted LLM relationships for a preferred concept with no extra gates."""
    if rule.required or not rule.ref or rule.level or rule.years is not None:
        return None
    if rule.kind == "industry":
        project = norm(rule.subject).endswith(("项目经验", "项目场景"))
        fields = ("industry_candidates",)
        relations = (
            {"project_context"} if project else {"work_industry", "employer_industry"}
        )
    elif rule.kind in {"business_domain", "client_sector"}:
        fields = ("industry_candidates",)
        relations = {
            "direct_business" if rule.kind == "business_domain" else "customer_industry"
        }
    elif rule.kind == "role":
        fields = (
            ("position_candidates", "function_candidates")
            if rule.legacy_role
            else ("position_candidates",)
        )
        relations = {"stated_role", "owned_role"}
    elif rule.kind == "function":
        fields = ("function_candidates",)
        relations = {"stated_role", "owned_role"}
    elif rule.kind == "skill":
        fields = ("skill_candidates",)
        relations = {"practiced_skill"}
    else:
        return None
    for experience in experiences:
        for item in (
            candidate for name in fields for candidate in getattr(experience, name, ())
        ):
            if (
                item.concept_code != rule.ref
                or item.relationship not in relations
                or item.confidence is None
            ):
                continue
            evidence = [
                proof
                for proof in item.evidence
                if proof.basis in {"archive_semantic", "talent_semantic"}
            ]
            if not evidence:
                continue
            source = experience.source
            return (
                "supported",
                "同段证据支持 · " + item.name,
                [
                    ProfileEvidence(
                        resume_id=source.resume_id,
                        revision=source.revision,
                        source_type=source.source_type,
                        record_id=source.record_id,
                        supplement_id=source.supplement_id,
                        snippet=proof.snippet,
                        confidence=item.confidence,
                    )
                    for proof in evidence
                ],
            )
    return None


def _credential_match(rule, item, subject):
    if _LICENSE.search(subject):
        classes = set(_LICENSE_CLASSES.findall(subject))
        return item.family == "driver_license" and classes.issubset(
            {value.casefold() for value in item.license_classes}
        )
    if rule.ref:
        return item.certificate_id == rule.ref
    label = _VALIDITY.sub("", subject)
    label = re.sub(r"^(?:持有|具有|取得|具备|须有)", "", label)
    return exam_key(item.name) == exam_key(label)


def _credential_validity(rule, credentials, as_of):
    subject = norm(rule.subject)
    candidates = [
        item
        for item in credentials
        if item.possession_status == "reported"
        and _credential_match(rule, item, subject)
    ]
    negative = []
    for item in candidates:
        status = reported_credential_validity(
            item.issued_on,
            item.valid_from,
            item.valid_until,
            item.validity_note,
            as_of,
            historical=False,
        )
        if status in {"expired", "revoked", "suspended", "not_yet_valid"}:
            negative.append(item)
        elif status == "valid":
            return (
                "supported",
                item.name + " · 简历披露有效期或有效状态",
                [_credential_evidence(item)],
            )
    if candidates and len(negative) == len(candidates):
        item = negative[0]
        return (
            "gap",
            item.name + " · 披露状态或有效期不满足",
            [_credential_evidence(item)],
        )
    return "unknown", "当前材料未提供可核对的证照有效期或有效状态", []


def _credential_evidence(item):
    evidence = item.source
    statement = [evidence.snippet or item.name, item.validity_note]
    if item.valid_until:
        statement.append(f"有效期至 {item.valid_until.isoformat()}")
    return ProfileEvidence(
        resume_id=evidence.resume_id,
        revision=evidence.revision,
        source_type=evidence.source_type,
        record_id=evidence.record_id,
        supplement_id=evidence.supplement_id,
        snippet=" · ".join(filter(None, statement))[:500],
    )


def _driving_practice(rule, facts):
    classes = set(_LICENSE_CLASSES.findall(norm(rule.subject)))
    for item in facts:
        refs = [
            ref
            for ref in getattr(item, "evidence", ())
            if ref.source_type in _EXPERIENCE_TABLES and ref.confidence is None
        ]
        if item.basis not in {"work_record", "project_record", "outcome"} or not refs:
            continue
        for value in (
            field(item, "responsibilities"),
            field(item, "activity"),
            field(item, "outcome"),
        ):
            for sentence in re.split(r"[。！？；;\n]", value):
                text = norm(sentence)
                if (
                    _DRIVING_ACTION.search(text)
                    and not _NON_PRACTICE.search(text)
                    and classes.issubset(set(_LICENSE_CLASSES.findall(text)))
                ):
                    snippet = mask_credential_identifiers(
                        sentence.strip(), mask_bare=False
                    )
                    return (
                        "supported",
                        snippet,
                        [refs[0].model_copy(update={"snippet": snippet[:500]})],
                    )
    return "unknown", "驾驶证与岗位名称均无法单独证明驾驶实操，当前缺少本人执行记录", []


def _requirement_evidence(rule, *args, strict=False, **kwargs):
    result = _compare_requirement(rule, *args, strict=strict, **kwargs)
    # Strict catalog comparisons and recommendations share the same rule. Apply
    # this before group aggregation so an unsupported branch cannot supply the
    # missing half of an ALL or become the winning arm of an ANY.
    if strict and rule.required and result[0] in {"supported", "gap"} and not result[2]:
        return "unknown", "现有判断缺少可回查的简历或画像证据，需补充核验", []
    return result


def _compare_requirement(
    rule,
    facts,
    months,
    as_of,
    experiences,
    credentials=(),
    industry_durations=(),
    *,
    scoped=False,
    strict=False,
    work_evidence=(),
    current_location=None,
    term_checks=None,
    grade_checks=None,
):
    if rule.kind == "review":
        state, note = assess(rule, (), None, as_of)
        return state, note, []
    if rule.recency_months and not rule.options:
        return _recent_evidence(
            rule, facts, as_of, experiences, scoped=scoped, strict=strict
        )
    if rule.options:
        if rule.same_experience and not scoped:
            scopes = _scoped_facts(facts)
            by_key = {_experience_key(item.source): item for item in experiences}
            closest = None
            for key in sorted(scopes.keys() | by_key.keys()):
                checks = {}
                result = _requirement_evidence(
                    rule,
                    scopes.get(key, []),
                    None,
                    as_of,
                    [by_key[key]] if key in by_key else [],
                    scoped=True,
                    strict=strict,
                    term_checks=checks,
                    grade_checks=grade_checks,
                )
                if result[0] == "supported":
                    if term_checks is not None:
                        term_checks.update(checks)
                    return "supported", "同段经历 · " + result[1], result[2]
                if rule.facet_code and result[0] == "partial" and closest is None:
                    closest = (result, checks)
            if closest is not None:
                result, checks = closest
                if term_checks is not None:
                    term_checks.update(checks)
                return "partial", "已有相关经历，仍缺同段证据 · " + result[1], result[2]
            return "unknown", "当前画像缺少满足本条件组的同段经历证据", []
        options = [
            _requirement_evidence(
                option,
                facts,
                months,
                as_of,
                experiences,
                credentials,
                industry_durations,
                scoped=scoped,
                strict=strict,
                work_evidence=work_evidence,
                current_location=current_location,
                term_checks=term_checks,
                grade_checks=grade_checks,
            )
            for option in rule.options
        ]
        if term_checks is not None:
            term_checks.update(zip(rule.options, options, strict=True))
        if rule.facet_code:
            state = _FIT_STATES[
                aggregate_verdict(
                    [_FIT_VERDICTS[state] for state, _, _ in options],
                    operator=rule.operator.upper(),
                )
            ]
            use = {"supported", "partial"} if state == "partial" else {state}
            selected = [
                (note, proof) for status, note, proof in options if status in use
            ]
            if rule.operator == "any" and state == "supported":
                selected = selected[:1]
            note = "，".join(dict.fromkeys(note for note, _ in selected))
            return (
                state,
                note or "尚无足够材料确认组合条件",
                [ref for _, proof in selected for ref in proof],
            )
        if rule.operator == "all":
            if gaps := [
                (note, proof) for state, note, proof in options if state == "gap"
            ]:
                return "gap", "存在明确差距 · " + gaps[0][0], gaps[0][1]
            if all(state == "supported" for state, _, _ in options):
                return (
                    "supported",
                    "全部满足 · "
                    + "；".join(dict.fromkeys(note for _, note, _ in options)),
                    [item for _, _, proof in options for item in proof],
                )
            return "unknown", "尚无足够材料确认全部条件", []
        for state, note, proof in options:
            if state == "supported":
                return "supported", "满足其中一项 · " + note, proof
        if all(state == "gap" for state, _, _ in options):
            return (
                "gap",
                "各可选条件均有明确差距",
                [item for _, _, proof in options for item in proof],
            )
        return "unknown", "尚无足够材料确认满足任一可选条件", []
    if rule.kind == "current_location":
        if current_location is None or not rule.ref:
            return *_UNKNOWN, []
        agreed = regions_agree(rule.ref, current_location.code)
        if agreed is None:
            return "unknown", "当前居住地的行政区划精度不足", []
        state = "supported" if agreed else "gap"
        proof = ProfileEvidence.model_validate(
            current_location.source.model_dump(exclude={"supplement_id"})
        )
        return state, "已记录居住地 · " + current_location.label, [proof]
    # Scored classifications need the typed relationship checks below. A loose
    # feature label cannot turn assistance or a team environment into practice.
    facts = [
        item
        for item in facts
        if item.basis not in {"role_record", "skill_practice", "skill_declared"}
        or not any(ref.confidence is not None for ref in getattr(item, "evidence", ()))
    ]
    if scoped:
        if rule.kind not in {
            "degree",
            "academic_degree",
            "education_mode",
            "major",
            "skill",
            "industry",
            "company",
            "business_domain",
            "client_sector",
            "role",
            "function",
            "experience",
            "project",
            "achievement",
            "responsibility_scope",
        }:
            return "unknown", "这项要求缺少可在单段经历中核对的证据", []
        if rule.required and rule.kind == "skill":
            facts = [item for item in facts if item.basis == "skill_practice"]
    if strict and rule.required and rule.kind not in {"unresolved", "unrecognized"}:
        need = norm(rule.subject)
        if rule.kind == "certificate" and _VALIDITY.search(need):
            if rule.level or rule.years is not None:
                return "unknown", "证照有效状态与额外的年限或等级要求需要分别核对", []
            return _credential_validity(rule, credentials, as_of)
        if rule.kind != "certificate" and _DRIVING_NEED.search(need):
            if rule.level or rule.years is not None:
                return "unknown", "当前驾驶记录没有足够的等级或专项年限证据", []
            return _driving_practice(rule, facts)
        if rule.kind == "skill" and _PRACTICE.search(need):
            facts = [
                item
                for item in facts
                if item.basis == "skill_practice"
                and any(
                    ref.source_type in _EXPERIENCE_TABLES
                    for ref in getattr(item, "evidence", ())
                )
            ]
            skill = _PRACTICE.sub("", need)
            rule = replace(rule, subject=skill.strip("·：:（()）"))
    state, note = assess(rule, facts, months, as_of)
    tentative = None
    if state == "unknown":
        match = (
            _industry_duration(rule, industry_durations)
            or _role_duration(rule, experiences, as_of)
            or _skill_duration(rule, experiences, as_of)
            or _occupational_evidence(rule, experiences)
            or _semantic_evidence(rule, experiences)
        )
        if match and match[0] == "partial":
            tentative = match
        elif match:
            if grade_checks is not None and rule.ref and match[0] == "supported":
                grade_checks[rule] = "EXACT"
            return match
    if state != "supported" and rule.expansions and rule.ref:
        partly = None
        for reference, grade, allow_gate in rule.expansions:
            replacement = replace(rule, ref=reference, expansions=())
            option = _requirement_evidence(
                replacement,
                facts,
                months,
                as_of,
                experiences,
                credentials,
                industry_durations,
                scoped=scoped,
                strict=strict,
                work_evidence=work_evidence,
                current_location=current_location,
            )
            if option[0] != "supported":
                continue
            if allow_gate and option[2]:
                if grade_checks is not None:
                    grade_checks[rule] = grade
                return "supported", option[1], option[2]
            if option[2] and partly is None:
                partly = (grade, option)
        if partly is not None and state != "gap":
            grade, (_, observation, proof) = partly
            if grade_checks is not None:
                grade_checks[rule] = grade
            return "partial", f"相关概念待核实 · {observation}", proof
    if tentative is not None:
        return tentative
    if rule.kind == "years" and state != "unknown":
        if rule.max_soft and state == "gap":
            return "supported", note + "，高于期望范围", list(work_evidence)
        if (
            rule.facet_code
            and state == "gap"
            and not rule.maximum
            and work_evidence
            and all(proof.source_type != "resume_basic" for proof in work_evidence)
        ):
            return (
                "partial",
                note + "，仍需补充其他任职材料以确认完整年限",
                list(work_evidence),
            )
        return state, note, list(work_evidence)
    if state == "unknown":
        return state, note, []
    if grade_checks is not None and rule.ref and state == "supported":
        grade_checks[rule] = "EXACT"
    for item in facts:
        if assess(rule, [item], months, as_of) == (state, note):
            return state, note, getattr(item, "evidence", [])
    return state, note, []


_FIT_VERDICTS = {
    "supported": "MET",
    "partial": "PARTIAL",
    "gap": "UNMET",
    "unknown": "UNKNOWN",
}
_FIT_STATES = {verdict: state for state, verdict in _FIT_VERDICTS.items()}


def _recent_evidence(rule, facts, as_of, experiences, *, scoped, strict):
    cutoff_year, cutoff_index = divmod(
        as_of.year * 12 + as_of.month - 1 - rule.recency_months, 12
    )
    cutoff_month = cutoff_index + 1
    cutoff = date(
        cutoff_year,
        cutoff_month,
        min(as_of.day, monthrange(cutoff_year, cutoff_month)[1]),
    )
    scoped_facts = _scoped_facts(facts)
    recent = []
    for experience in experiences:
        start = _occupational_date_bounds(
            experience.start_date, experience.start_precision
        )
        end = _occupational_date_bounds(experience.end_date, experience.end_precision)
        # A bounded practice may have happened at any time during the source episode.
        # Accept it only when the source places the whole episode inside the window.
        if (
            start
            and start[0] >= cutoff
            and start[1] <= as_of
            and (
                (end and end[1] <= as_of and end[0] >= start[1])
                or experience.ongoing is True
            )
        ):
            recent.append(experience)
    plain = replace(rule, recency_months=None)
    recent_facts = [
        item
        for experience in recent
        for item in scoped_facts.get(_experience_key(experience.source), ())
    ]
    answer = _requirement_evidence(
        plain, recent_facts, None, as_of, recent, scoped=scoped, strict=strict
    )
    if answer[0] == "supported" and answer[2]:
        return (
            "supported",
            f"近 {rule.recency_months} 个月内的经历 · {answer[1]}",
            answer[2],
        )
    full = _requirement_evidence(
        plain, facts, None, as_of, experiences, scoped=scoped, strict=strict
    )
    if full[0] in {"supported", "partial"} and full[2]:
        return (
            "partial",
            f"有相关记录，近 {rule.recency_months} 个月内的使用时间待核实",
            full[2],
        )
    return "unknown", f"缺少可定位到近 {rule.recency_months} 个月的经历证据", []


def _match_experience_group(rules, scoped, experiences, as_of, *, strict):
    best, best_score = None, (-1, -1)
    for key in sorted(scoped.keys() | experiences.keys()):
        episode = [experiences[key]] if key in experiences else []
        results = [
            _requirement_evidence(
                rule,
                scoped.get(key, []),
                None,
                as_of,
                episode,
                scoped=True,
                strict=strict,
            )
            for rule in rules
        ]
        if any(
            rule.required and match[0] != "supported"
            for rule, match in zip(rules, results, strict=True)
        ):
            continue
        supported = [
            rule
            for rule, (state, _, proof) in zip(rules, results, strict=True)
            if state == "supported" and (rule.required or proof)
        ]
        score = (
            sum(rule.tier != "tag" for rule in supported),
            sum(rule.tier == "tag" for rule in supported),
        )
        if score > best_score:
            best, best_score = results, score
    return best or [
        ("unknown", "当前画像没有一段经历同时满足本组必备项", []) for _ in rules
    ]


def _review_question(rule):
    label = f"「{rule.text}」"
    if rule.same_experience or rule.experience_group:
        return f"请指出哪一段教育、任职或项目同时支持{label}，并补充对应事实、职责或起止月份。"
    if (
        rule.kind in {"years", "experience"}
        or rule.needs_duration
        or rule.recency_months
    ):
        return f"请补充{label}所指经历的起止年月、本人职责和可核验的实践记录。"
    if rule.kind == "certificate":
        return f"请确认{label}的证书名称、等级及有效期；已经续期时补充续期状态，不需提供证件号码。"
    if rule.kind in {
        "degree",
        "education",
        "academic_degree",
        "education_mode",
        "major",
    }:
        return f"请补充符合{label}的教育记录、专业及学历或学位是否已取得。"
    if rule.kind in {"skill", "project", "responsibility_scope", "achievement"}:
        return (
            f"请举例说明本人在哪项工作或项目中完成了{label}，具体负责哪些步骤或产出。"
        )
    return f"请核实{label}所需的具体事实或凭证。"


def compare_criteria(
    portrait, criteria, months, as_of, *, strict=False, work_evidence=()
):
    facts = [
        item
        for group in portrait.feature_groups
        for item in group.items
        if not item.historical
    ]
    occupation = getattr(portrait, "occupational_facts", None)
    experiences = (
        {
            _experience_key(item.source): item
            for item in occupation.experiences
            if not item.historical
        }
        if occupation
        else {}
    )
    tasks, groups = {}, defaultdict(list)
    for rule in sorted(criteria, key=lambda r: (not r.required, r.tier == "tag")):
        if unrestricted_requirement(rule.text):
            continue
        key = (
            rule.requirement_id,
            norm(rule.text),
            rule.kind,
            rule.ref,
            rule.experience_group,
            rule.options,
        )
        if key not in tasks:
            tasks[key] = rule
            if rule.experience_group:
                groups[rule.experience_group].append(key)
    grouped = {}
    if groups:
        scoped = _scoped_facts(facts)
        for keys in groups.values():
            grouped.update(
                zip(
                    keys,
                    _match_experience_group(
                        [tasks[key] for key in keys],
                        scoped,
                        experiences,
                        as_of,
                        strict=strict,
                    ),
                    strict=True,
                )
            )
    results = []
    for key, rule in tasks.items():
        match = grouped.get(key)
        term_checks = {}
        grade_checks = {}
        if match is None:
            match = _requirement_evidence(
                rule,
                facts,
                months,
                as_of,
                experiences.values(),
                occupation.credentials if occupation else (),
                occupation.industry_durations if occupation else (),
                strict=strict,
                work_evidence=work_evidence,
                current_location=getattr(occupation, "current_location", None),
                term_checks=term_checks,
                grade_checks=grade_checks,
            )
        state, note, evidence = match
        results.append(
            RequirementResult(
                requirement=rule.text,
                requirement_id=rule.requirement_id,
                term_id=rule.term_id,
                facet_code=rule.facet_code,
                facet_name=FACETS[rule.facet_code].name
                if rule.facet_code in FACETS
                else None,
                required=rule.required,
                tier=rule.tier,
                priority=rule.priority,
                use=rule.use,
                use_rank=rule.use_rank,
                state=state,
                observation=note,
                experience_group=rule.experience_group,
                evidence=evidence,
                job_evidence=list(rule.job_evidence),
                match_grade=grade_checks.get(rule) if state != "unknown" else None,
                operator=rule.operator if rule.options else None,
                same_experience=rule.same_experience,
                review_question=_review_question(rule)
                if state in ("partial", "unknown")
                else None,
                terms=[
                    RequirementTermResult(
                        term_id=option.term_id,
                        facet_code=option.facet_code,
                        facet_name=FACETS[option.facet_code].name
                        if option.facet_code in FACETS
                        else None,
                        requirement=option.text,
                        state=term_match[0],
                        observation=term_match[1],
                        evidence=term_match[2],
                        job_evidence=list(option.job_evidence),
                        match_grade=grade_checks.get(option)
                        if term_match[0] != "unknown"
                        else None,
                    )
                    for option in rule.options
                    if (term_match := term_checks.get(option)) is not None
                ],
            )
        )
    return results


def compare_job(engine, talent_id, target):
    with engine.connect() as connection:
        t, p = talent.c, talent_portrait.c
        candidates = connection.execute(
            select(
                t.id,
                t.state,
                t.resume_primary_id.label("primary_resume_id"),
                p.state.label("profile_state"),
                p.profile_version,
            )
            .select_from(talent.join(talent_portrait, t.id == p.talent_id))
            .where(
                t.id == talent_id,
                t.tenant_id == 0,
                t.is_deleted == 0,
                p.is_deleted == 0,
            )
        ).mappings()
        publication = current_publications(
            connection, candidates, for_directory=True
        ).get(talent_id)
        if (
            not publication
            or publication["profile_version"] != target.expected_profile_version
        ):
            raise BusinessError(
                ErrorCode.VERSION_CONFLICT, "人才画像已更新，请刷新后重新对照"
            )
        header = {}
        if isinstance(target, CatalogTarget):
            header, rows = read_job_requirements(
                connection,
                int(target.job_id),
                expected_portrait_token=target.expected_change_token,
            )
            title = header["title"] or f"岗位 #{target.job_id}"
            header["comparison_lexicon_version"] = current_lexicon_version(connection)
            expansions = requirement_expansions(
                connection, header["comparison_lexicon_version"], rows
            )
            criteria = list(
                catalog_criteria(
                    header, rows, expansions=expansions, enforce_published_hard=True
                )
            )
        else:
            title = target.title
            criteria = [
                manual_criterion(t, required)
                for required, texts in (
                    (True, target.required),
                    (False, target.preferred),
                )
                for t in texts
            ]
        needs_duration = any(rule.needs_duration for rule in criteria)
        version = publication["profile_version"]
        snapshot = read_published_match_facts(
            connection,
            publication["profile_id"],
            version,
            include_work_evidence=needs_duration,
        )
        if snapshot is not None:
            portrait, months, proof = (
                snapshot,
                snapshot.total_work_months,
                snapshot.work_evidence,
            )
        else:
            if publication.get("facet_version"):
                raise BusinessError(
                    ErrorCode.VERSION_CONFLICT, "当前画像缺少匹配事实，请重新发布画像"
                )
            portrait = read_current_profile(connection, talent_id)
            if (
                portrait.state != ProfileState.AVAILABLE
                or portrait.profile_version != version
            ):
                raise BusinessError(
                    ErrorCode.VERSION_CONFLICT, "人才画像已更新，请刷新后重新对照"
                )
            career = _published_career(connection, talent_id, version)
            months = career.total_work_months if career else None
            proof = (
                published_work_evidence(connection, career.id, version)
                if career and months is not None and needs_duration
                else []
            )
        assessed_on = database_now(connection).date()
    results = compare_criteria(
        portrait,
        criteria,
        months,
        assessed_on,
        strict=isinstance(target, CatalogTarget),
        work_evidence=proof,
    )
    if isinstance(target, CatalogTarget) and header.get("portrait_token"):
        results.extend(
            assess_opportunities(
                portrait,
                header,
                [row for row in rows if not published_hard_requirement(row)],
                assessed_on,
            ).results
        )
    return JobComparison(
        title=title,
        profile_version=version,
        job_change_token=header.get("portrait_token"),
        facet_version=header.get("facet_version"),
        lexicon_version=header.get("comparison_lexicon_version"),
        results=results,
    )
