"""Compare individual job requirements with current, published occupational facts."""

import re
import unicodedata
from calendar import monthrange
from collections import defaultdict
from dataclasses import dataclass, replace
from dataclasses import field as dataclass_field
from datetime import date
from decimal import Decimal
from functools import cached_property, lru_cache
from time import perf_counter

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
from app.common.util.residence_util import (
    LOCAL,
    same_residence_name,
    stated_expected_cities,
    stated_residences,
)
from app.common.util.resume_text_util import resume_lookup_key
from app.common.util.work_pattern_util import work_acceptance_options
from app.dao.job.published import read_job_requirements
from app.dao.knowledge.catalog import current_lexicon_version
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.models.talent import talent, talent_portrait, talent_portrait_evidence
from app.schemas.job.portrait import JobPortraitEvidence, canonical_portrait_tier
from app.schemas.recommendation.fit import (
    CatalogTarget,
    JobComparison,
    RequirementResult,
    RequirementTermResult,
)
from app.schemas.talent.profile import ProfileEvidence
from app.services.job.portrait.declarations import (
    DemographicRequirement,
    contains_review_declaration,
    demographic_requirement,
    local_declarations,
)
from app.services.job.portrait.executable import exclusion_subject, match_exclusion
from app.services.job.portrait.facts import MINIMUM_EDUCATION
from app.services.job.portrait.knowledge import resolve_portrait_terms
from app.services.job.portrait.occupational_terms import (
    career_subject,
    mentions_duration,
    sector_activity_subject,
)
from app.services.job.portrait.rules import (
    FUNCTION_PATTERNS,
    OPPORTUNITY_FIELDS,
    candidate_stage_declaration,
    education_allowance,
    interview_relaxation_subject,
    is_recommendation_condition,
    is_work_acceptance,
    published_hard_requirement,
    school_tiers,
    selection_rows,
    strip_leading_recency,
    term_label,
    unrestricted_condition,
    unrestricted_requirement,
)
from app.services.job.portrait.verification import Check, preference_check
from app.services.knowledge.concepts import condition_reference, requirement_expansions
from app.services.knowledge.major_scope import major_key
from app.services.knowledge.mentions import PROFICIENCY_CODES
from app.services.knowledge.role_specializations import BROAD_ROLES, confirmed_practice
from app.services.knowledge.work_activities import (
    duty_topics,
    is_standard_work_activity,
    standard_work_activities,
)
from app.services.recommendation.demographic_qualification import (
    compare_demographic,
    read_published_demographics,
)
from app.services.recommendation.opportunity import (
    assess_opportunities,
    expected_city_evidence,
    work_acceptance_evidence,
)
from app.services.recommendation.relevance import (
    EpisodeClauses,
    _industry_labels,
    duty_practice,
    evidence_clauses,
    experience_proof,
    industry_name_key,
    literal_position_covers,
    occupation_relevance,
    related_role_practice,
    related_title_terms,
)
from app.services.recommendation.rule_policy import city_choice, permits_unknown
from app.services.recommendation.verification import verify
from app.services.talent.profile.career import _months
from app.services.talent.profile.credential_facts import (
    _validity as reported_credential_validity,
)
from app.services.talent.profile.facet_projection import read_published_match_facts
from app.services.talent.profile.risk import date_bounds
from app.services.talent.profile.service import read_current_profile
from app.services.talent.profile.visibility import current_publications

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
    "expected_city",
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


def _ranking_evidence(item, catalog, legacy_field):
    # Existing published portraits can still carry the original publisher link.
    return any(
        ref.catalog == catalog and ref.reference for ref in item.catalog_refs
    ) or bool(field(item, legacy_field))


def _assess_employer_listing(facts, scope, required_year):
    for item in facts:
        if item.basis != "employer_distinction":
            continue
        company = field(item, "company")
        listing = field(item, "listing")
        year = field(item, "listingYear")
        source = _ranking_evidence(item, "company", "listingSource")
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
    major_members: tuple = ()
    role_specializations: tuple[str, ...] = ()
    use: str | None = None
    use_rank: bool | None = None
    inferred_duties: tuple[str, ...] = ()
    related_role: bool = False
    demographic: DemographicRequirement | None = None
    acceptance_options: tuple = ()
    check: Check | None = None
    job_evidence: tuple[JobPortraitEvidence, ...] = dataclass_field(
        default=(), compare=False, hash=False
    )

    @property
    def needs_duration(self):
        return self.kind == "years" or any(
            option.needs_duration for option in self.options
        )

    @property
    def needs_basic_facts(self):
        return (
            self.demographic is not None
            or self.kind == "current_location"
            or any(option.needs_basic_facts for option in self.options)
        )

    @property
    def facet_name(self):
        if city_choice(self):
            return "工作城市"
        # INTENT.CITY also describes the job's own work address elsewhere.
        if self.kind == "expected_city" or (
            self.options
            and all(option.kind == "expected_city" for option in self.options)
        ):
            return "期望城市"
        if self.facet_code == "BASIC.LOCATION":
            return "所在地"
        if self.facet_code in FACETS:
            return FACETS[self.facet_code].name
        return _DEMOGRAPHIC_FACETS[self.kind][1] if self.demographic else None


def manual_criterion(text, required):
    if required:
        if stage := candidate_stage_declaration(text):
            return Criterion(
                text, True, stage, "candidate_stage", facet_code="BASIC.STAGE"
            )
        for kind in ("experience", "major"):
            if subject := exclusion_subject(kind, text):
                return Criterion(
                    text,
                    True,
                    subject,
                    kind + "_exclusion",
                    facet_code=facet_for_job_kind(kind, text),
                )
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
    level = re.fullmatch(
        r"(了解|掌握|熟悉|熟练|精通|专家)(?:掌握|使用|操作)?(.+)", value
    )
    tail = re.fullmatch(
        r"(.+?)[/·:：]?(了解|掌握|熟悉|熟练|精通|专家)(?:及以上)?", value
    )
    if level or tail:
        name, grade = (level[2], level[1]) if level else (tail[1], tail[2])
        return Criterion(
            text,
            required,
            name,
            "skill",
            PROFICIENCY_CODES[grade],
            facet_code="SKILL.USED",
        )
    return Criterion(text, required, value, facet_code="MISC.NOTE")


def manual_criteria(connection, target):
    """Apply the same five fields to ad hoc comparisons as to published jobs."""
    basic = []
    for text in target.required:
        declarations = [
            (kind, label)
            for kind, label, _, _ in local_declarations(text)
            if kind in _DEMOGRAPHIC_FACETS
        ]
        places = stated_expected_cities(text, text) or stated_residences(text, text)
        declarations.extend(
            ("current_location", city) for city in places if city != LOCAL
        )
        if declarations:
            basic.extend(
                {"tier": "hard", "kind": kind, "label": label, "basis": "explicit"}
                for kind, label in declarations
            )
            continue
        entry = manual_criterion(text, False)
        required = entry.kind in {"degree", "years"}
        yield replace(
            entry, required=required, tier="hard" if required else "preferred"
        )
    resolve_portrait_terms(
        connection, [r for r in basic if r["kind"] == "current_location"]
    )
    yield from portrait_criteria(basic, enforce_published_hard=True)
    for tier, texts in (("preferred", target.preferred), ("tag", target.bonus)):
        for text in texts:
            yield replace(manual_criterion(text, False), tier=tier)


def catalog_criteria(header, rows, *, expansions=None, enforce_published_hard=False):
    if "portrait_token" in header:
        yield from portrait_criteria(
            rows, expansions, enforce_published_hard=enforce_published_hard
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
                _LEVELS[grade] if 0 < grade < len(_LEVELS) else "熟练度门槛不明确"
            )
        if years is not None:
            parts.append(f"至少 {years:g} 年")
        if row["evidence_origin"] == 3:
            parts.append("模型建议")
        kind = _KINDS.get(row["requirement_type"], "unrecognized")
        subject = name
        if kind == "skill":
            declared = manual_criterion(name, False)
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
            False,  # Legacy skills and experience never gate a comparison.
            subject,
            kind,
            grade,
            Decimal(str(years)) if years is not None else None,
            ref=str(ref or ""),
            experience_group=row.get("experience_group") or None,
            legacy_role=kind == "role",
            tier="preferred",
        )


_DEMOGRAPHIC_FACETS = {
    "age_declaration": ("BASIC.AGE", "年龄"),
    "gender_declaration": ("BASIC.GENDER", "性别"),
}


def portrait_criteria(rows, expansions=None, *, enforce_published_hard=False):
    expansions = expansions or {}
    for row in selection_rows(rows):
        kind = row["kind"]
        tier = canonical_portrait_tier(row["tier"])
        rule = row.get("rule")
        published_facet = row.get("facet_code")
        if demographic := demographic_requirement(row):
            attrs = _criterion_metadata(row, expansions, _DEMOGRAPHIC_FACETS[kind][0])
            attrs.update(use="qualification", use_rank=False)
            yield Criterion(
                row["label"],
                True,
                row["label"],
                kind,
                tier="hard",
                priority=row.get("priority", 2),
                demographic=demographic,
                **attrs,
            )
            continue
        if (
            contains_review_declaration(row)
            or education_allowance(row)
            or (enforce_published_hard and kind == "risk")
        ):
            continue
        mandatory = enforce_published_hard and published_hard_requirement(row)
        if check := preference_check(row):
            attrs = _criterion_metadata(row, expansions)
            attrs.update(use="ranking", use_rank=True)
            yield Criterion(
                row["label"],
                False,
                row["label"],
                "verification",
                tier="preferred",
                check=check,
                **attrs,
            )
            continue
        if is_work_acceptance(row) and row.get("use_rank"):
            operator, options = work_acceptance_options(row["label"])
            attrs = _criterion_metadata(row, expansions)
            attrs["use"] = "ranking"
            yield Criterion(
                row["label"],
                False,
                row["label"],
                "work_schedule",
                tier=tier,
                priority=row.get("priority", 2),
                operator=operator,
                acceptance_options=tuple(
                    tuple(option.items()) if option else None for option in options
                ),
                **attrs,
            )
            continue
        if kind == "candidate_stage" or (not mandatory and row.get("use") == "review"):
            continue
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
            or unrestricted_condition(row)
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
                        **_criterion_metadata(
                            term, expansions, parent_evidence=attrs["job_evidence"]
                        ),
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
    text = _duration_text(row) if row.get("project_requirement") else row["label"]
    return Criterion(text, True, row["label"], "review", tier="hard", **attrs)


def _criterion_metadata(row, expansions, facet_code=None, *, parent_evidence=()):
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
        "related_role": row["kind"] == "role"
        and any(
            re.search(r"相关(?:工作)?(?:岗位|职位|职务)", proof.quote)
            for proof in (*parent_evidence, *evidence)
        ),
        "use": row.get("use"),
        "use_rank": bool(rank) if rank is not None else None,
        "recency_months": row.get("recency_months"),
        "role_specializations": tuple(row.get("role_specializations", ())),
        "major_members": tuple(
            (k, member) for k, member, _, ok in expansions.get(major_key(row), ()) if ok
        ),
        "expansions": tuple(
            (candidate, grade, allowed)
            for catalog, candidate, grade, allowed in expansions.get(reference, ())
            if catalog == reference[0]
        ),
    }


def _typed_criteria(row, required):
    name, kind, tier = row["label"], row["kind"], row["tier"]
    unit, priority = row.get("unit"), row.get("priority", 2)
    if (
        required
        and (subject := exclusion_subject(kind, name))
        and not row.get("experience_group")
        and not row.get("recency_months")
        and not row.get("min_proficiency_code")
        and row.get("min_value") is None
        and row.get("max_value") is None
    ):
        yield Criterion(
            name, required, subject, kind + "_exclusion", tier=tier, priority=priority
        )
        return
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
    if kind not in {
        "school_tier",
        "expected_city",
        "current_location",
    } and _CHOICE.search(name):
        options = _explicit_options(name, kind, required, row)
        criterion = replace(criterion, kind="unresolved", options=options)
    if (text := _duration_text(row)) != name:
        criterion = replace(criterion, text=text)
    yield criterion


def _duration_text(row):
    name, unit = row["label"], row.get("unit")
    if unit not in {"year", "month"} or row.get("min_value") is None:
        return name
    minimum = Decimal(str(row["min_value"]))
    if mentions_duration(strip_leading_recency(name), minimum, unit):
        return name
    duration = term_label(row | {"kind": "work_years"})
    return f"{name}（{duration}）"


_VEHICLE_REQUIREMENT = re.compile(
    r"(?:本人|个人)?(?:有车|自备车(?:辆)?|自有车(?:辆)?|有私家车)"
)
_VEHICLE_STATEMENT = re.compile(
    r"^(?:本人|个人|我)?(?:有车|自备车(?:辆)?|自有车(?:辆)?|有私家车|拥有私家车)"
    r"(?:$|[，,。、；;\s]|可出差|可上班|可通勤|一辆)"
)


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
    if kind == "experience" and _VEHICLE_REQUIREMENT.fullmatch(subject):
        # “有车” is an ownership statement, not experience with anything named 车.
        match_kind = "vehicle_ownership"
    elif kind in {
        "experience",
        "project",
        "role",
        "responsibility_scope",
        "function",
        "industry",
        "business_domain",
        "client_sector",
    }:
        subject = career_subject(subject)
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
        or kind not in {"school_tier", "expected_city", "current_location"}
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
        inferred_duties=(
            duty_topics(subject)
            if match_kind == "function"
            and not required
            and not ref
            and row.get("basis") == "inferred"
            and tier in {"preferred", "tag"}
            else ()
        ),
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


def _major_match(rule, term, item):
    actual = resume_lookup_key(field(item, "major") or "").removesuffix("专业")
    if not actual:
        return False
    codes = {r.reference for r in item.catalog_refs if r.catalog == "major"}
    if rule.ref and rule.ref in codes:
        return True
    if (not rule.ref or not codes) and actual == resume_lookup_key(term).removesuffix(
        "专业"
    ):
        return True
    if codes:
        return any(("major_code", ref) in rule.major_members for ref in codes)
    return ("major_name", actual) in rule.major_members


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


_RANKED_TITLE = re.compile(r"^(?:高级|资深|中级|初级|首席|副)|(?:经理|总监|主管|助理)$")


def _role_reference_matches(rule, term, references, *labels, actual_episode=False):
    if rule.ref not in references:
        # An unclassified work record still proves its literal title. An explicit
        # different occupation code, or a free-standing feature, needs verification.
        return bool(
            actual_episode
            and rule.kind == "role"
            and not any(references)
            and term
            and any(norm(label) == term for label in labels)
        )
    if not rule.required or rule.kind != "role":
        return True
    # The code identifies the profession. An explicit level in the requirement
    # must also be visible in a source title, e.g. 初级 and 高级 may share a code.
    return not _RANKED_TITLE.search(term) or any(
        literal_position_covers(term, label) for label in labels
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
        return _role_reference_matches(
            rule,
            term.removesuffix("工作经验").removesuffix("任职经验").removesuffix("经验"),
            refs,
            field(item, "rawRole") or item.label,
        )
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
        return "unknown", "现有记录不足以判断技能使用时长上限"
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
        months = re.fullmatch(r"(\d+)\s*(?:个月|月)?", field(item, "months"))
        checks = []
        if rule.level:
            checks.append(
                _threshold(
                    PROFICIENCY_CODES[level],
                    rule.level,
                    ("实践记录 · " if item.basis == "skill_practice" else "自述")
                    + level,
                )
                if level in PROFICIENCY_CODES
                else _UNKNOWN
            )
        if needed_months is not None:
            disclosed = _UNKNOWN
            if months and years and int(months[1]) != Decimal(years[1]) * 12:
                disclosed = ("unknown", "同一项技能披露的月份和年数不一致")
            elif months:
                disclosed = _threshold(
                    int(months[1]), needed_months, f"披露使用 {months[1]} 个月"
                )
            elif years:
                disclosed = _threshold(
                    Decimal(years[1]) * 12, needed_months, f"披露使用 {years[1]} 年"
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
        f"有{matches[0].label}记录，缺少所需等级或年限的证据",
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
        return "unknown", "学位名称或比较口径不明确"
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
        return "unknown", "现有记录不足以判断直接管理累计时长上限"
    if re.search(r"(?:至多|最多|不超过)\d+(?:\.\d+)?(?:个?月|年)", subject):
        return "unknown", "现有记录不足以判断直接管理累计时长上限"
    if unit in {"year", "month"} and rule.metric_min is not None:
        min_months = rule.metric_min * (12 if unit == "year" else 1)
    if (
        re.search(r"\d", subject)
        and min_count is None
        and min_months is None
        and max_count is None
    ):
        return "unknown", "人数或直接管理时长的口径不明确"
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
                "已有本人直接管理记录，人数、直属关系或管理时长的证据不完整 · " + action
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
        return "unknown", "个人成果的指标、单位或比较周期不明确"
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
        return "unknown", "岗位成果使用的计量单位不明确"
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
            partial = "已有同指标个人成果，缺少数量或周期的证据 · " + statement
    return ("partial", partial) if partial else _UNKNOWN


def assess(rule, facts, months, as_of):
    term = norm(rule.subject)
    if rule.kind == "review":
        return (
            "unknown",
            "缺少该硬性条件的依据，不进入推荐列表"
            if rule.required
            else "岗位原文声明，不参与自动筛选和排序",
        )
    if rule.facet_code == "BASIC.EDU_DEGREE":
        return _academic_degree(rule, facts)
    if rule.facet_code == "ROLE.MANAGEMENT":
        return _direct_management(rule, facts)
    if rule.facet_code == "EXP.ACHIEVEMENT":
        return _achievement(rule, facts)
    if rule.kind == "unresolved":
        return "unknown", "现有证据不足以证明附加条件全部满足"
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
            return "unknown", "其他已披露的学历层级不明确"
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
    if not rule.kind or rule.kind == "skill":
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
        return "unknown", "缺少等级或专项年限的证据"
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
                        and _ranking_evidence(item, "school", "qsSource")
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
            and _major_match(rule, term, i)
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


def _employer_names(name, raw_name):
    # Multi-select employer fields can attest to two sectors. An occurrence
    # in a customer name or free-text description is not a sector.
    labels = set()
    for value in (name, raw_name):
        if not value or re.search(r"客户|服务对象|不涉及|非主营", value):
            continue
        for part in re.split(r"[/／、，,|；;]", value):
            labels.add(industry_name_key(part))
            if re.fullmatch(r"(?:食品|饮料|日化|酒水)" + _FMCG, norm(part)):
                labels.add("快速消费品")
    return frozenset(labels)


def _employment_industry(item, term, reference="", *, prepared=None):
    if item.kind != "work" or not (subject := industry_name_key(term)):
        return None
    for industry in item.industries:
        if industry.relationship not in {"work_industry", "employer_industry"}:
            continue
        if industry.origin not in {
            "resume_field",
            "resume_statement",
            "company_directory",
        }:
            continue
        if reference:
            if reference == getattr(industry, "concept_code", None):
                return industry
            continue
        names = prepared.employer_names if prepared is not None else _employer_names
        if subject in names(industry.name, industry.raw_name):
            return industry
    return None


_EXPERIENCE_END = re.compile(r"(?:相关)?(?:工作|任职|从业)?(?:经历|经验|背景)$")
_TITLE_END = r"(?:岗位?|员|人员|专员|顾问|工程师|技术员|代表|经理|主管|组长|总监)?"
_FMCG = r"(?:快消品|快速消费品|fmcg)"
_FMCG_SOURCE = re.compile(r"快|[FfＦｆ]")
_SALES = r"(?:渠道|终端|区域|门店|产品|业务|汽车|新车|电话|大客户)?销售"
_SERVICE = (
    r"(?:电话|热线|语音|网络|在线|线上|售前|售后|电商|淘宝|京东|天猫(?:京东)?|"
    r"企业|手机部|呼入|外呼|移动(?:呼入|外呼)?|投诉|客诉|呼叫中心)?(?:客服|客户服务)"
)
_SOFTWARE = r"(?:(?:[a-z0-9]{2,8}|人工智能)产品)?软件测试"
_DEDICATED_ROLES = {
    "客户服务": _SERVICE,
    "客服": _SERVICE,
    "呼叫中心": r"(?:呼叫中心|callcenter)(?:坐席|话务|客服)?",
    "服务台": r"(?:it)?(?:服务台|servicedesk)(?:客服|支持)?",
    "行政文秘": r"行政(?:文秘|秘书)",
    "餐饮类": r"(?:餐厅|餐饮|饭店|餐馆|中餐厅|西餐厅|日料|火锅店|奶茶店|咖啡店)(?:服务|服务员|厨师|后厨|传菜|前厅|店长|领班|收银)",
    "行政前台": r"(?:行政前台|前台行政)(?:接待)?",
    "保险营销": r"(?:车险|保险)(?:销售|营销)",
    "汽车直播": r"(?:汽车|新车|二手车|4s店)(?:直播|主播|直播带货)",
    "4s店销售": r"(?:汽车)?4s店(?:汽车|新车)?销售",
    "保险销售": r"(?:车险|保险)(?:销售|营销)",
    "车险销售": r"车险(?:销售|营销)",
    "驻店延保岗": r"驻店延保(?:销售)?",
    "面销": r"(?:线下)?面销",
    "渠道销售": r"(?:区域)?渠道销售",
    "快消品销售": _FMCG + _SALES,
    "软件测试": _SOFTWARE,
    "ai产品软件测试": r"(?:ai|人工智能)产品(?:软件)?测试",
    "销售": _SALES,
}
_SPECIALIZED_SECTOR = re.compile(
    r"(.{2,18})行业(销售|收银|运营|采购|团队管理|项目管理)$"
)
_INDIRECT_DUTY = re.compile(
    r"团队负责|团队成员|他人|同事|协助|支持|配合|代为|培训|课程|招聘|学习|计划|"
    r"未曾|未做|未从事|未负责|未参与|未销售|未涉及|从未|没有|并非|不负责|不做|"
    r"不从事|不涉及|不销售|不参与|无需|服务对象|客户行业|客户所属|客户为|客户是|"
    r"系统开发|开发系统|数据分析|报表|统计|核算|单据|流程设计|话术|数据整理"
)
_PERSONAL_ACTION = re.compile(
    r"^(?:\d{1,2}[.、)]|[•·-])?(?:工作内容|岗位职责|工作职责)?[:：]?"
    r"(?:本人|我)?(?:长期|一直|全程|日常|主要|独立|直接|曾|曾经|亲自)*"
    r"(?:负责|从事|主导|承担|开展|担任|执行)[:：]?"
)
_CONTINUOUS_ACTION = re.compile(r"(?:一直|全程|整个任职期间)(?:从事|负责|担任|承担)")


def _dedicated_title(item, pattern):
    """Use a dedicated job, never another person's title or an assistant role."""
    for value in (item.position, item.role, item.function_name):
        if not value:
            continue
        title = norm(value)
        if re.search(r"助理|见习|实习|学徒|培训生|兼职|非本人", title):
            continue
        if pattern == _SERVICE:
            # Combined titles can repeat the same job in different channels.
            # A mixed sales/service role cannot prove full-period service.
            parts = re.split(r"[|/、()]", title)
            titles = [part for part in parts if part]
            if titles and all(
                re.fullmatch(r"(?:高级|资深|初级|中级)?" + _SERVICE + _TITLE_END, part)
                for part in titles
            ):
                return value
            continue
        title = re.sub(r"\([^()]*\)$", "", title)
        if re.fullmatch(
            r"(?:高级|资深|初级|中级)?(?:" + pattern + ")" + _TITLE_END, title
        ):
            return value
    return None


def _employer_sector(text, company):
    # A named producer must match the employer on this very row. "客户公司"
    # or another brand in a portfolio cannot supply the employer's sector.
    if re.fullmatch(
        r"(?:本|我|该|所在|任职)?公司(?:所属|属于|属|处于)" + _FMCG + "行业", text
    ):
        return True
    match = re.fullmatch(
        r"(?P<employer>[\u3400-\u9fff]{2,32})生产"
        r"(?:[\u3400-\u9fff、]{1,48}[、等])?" + _FMCG,
        text,
    )
    if not match:
        return False
    producer = match["employer"].removesuffix("主要")
    return producer in {"公司", "本公司", "我公司"} or (
        len(producer) >= 4 and producer in norm(company)
    )


def _specialized_work(item, term, *, continuous=False, prepared=None):
    """Return a direct work excerpt. One isolated task cannot prove job tenure."""
    if item.kind != "work" or item.source.source_type != "resume_work_experience":
        return None
    sector = _SPECIALIZED_SECTOR.fullmatch(term)
    fmcg = industry_name_key(term) == "快速消费品"
    if fmcg and not any(
        value and _FMCG_SOURCE.search(value)
        for value in (
            item.position,
            item.role,
            item.function_name,
            item.responsibilities,
            item.activity,
            item.achievements,
        )
    ):
        return None
    if sector:
        industry, activity = sector.groups()
        scoped_term = (
            _FMCG
            if industry_name_key(industry) == "快速消费品"
            else re.escape(industry)
        )
        duty = _DEDICATED_ROLES.get(activity, re.escape(activity))
        if activity == "团队管理":
            duty = r"(?:团队管理|团队经理|主管|组长)"
        elif activity == "项目管理":
            duty = r"项目(?:管理|经理|主管)"
        pattern = scoped_term + r"(?:行业)?" + duty
        if _employment_industry(item, industry):
            pattern = rf"(?:{pattern}|{duty})"
    elif fmcg:
        pattern = (
            _FMCG
            + r"(?:行业)?(?:"
            + _SALES
            + r"|业务|渠道管理|运营|采购|生产|市场推广)"
        )
    elif term in _DEDICATED_ROLES:
        pattern = _DEDICATED_ROLES[term]
    else:
        return None
    if title := _dedicated_title(item, pattern):
        if sector and (claim := _employment_industry(item, sector[1])):
            return f"{claim.evidence} · {title}"
        return title
    if (
        term == "4s店销售"
        and "4s店" in norm(item.company)
        and (title := _dedicated_title(item, r"(?:汽车|新车)?销售"))
    ):
        return f"{item.company} · {title}"
    originals = prepared.clauses.read(item) if prepared else evidence_clauses(item)
    for _, clause in originals:
        if fmcg and not _FMCG_SOURCE.search(clause):
            continue
        text = prepared.normalized(clause) if prepared else norm(clause)
        if _INDIRECT_DUTY.search(text):
            continue
        if fmcg and _employer_sector(text, item.company):
            if text.startswith("该公司") and any(
                re.search(
                    r"(?:客户|甲方|供应商|服务对象|合作方)[^。；;\n]{0,40}该公司",
                    value or "",
                )
                for value in (item.responsibilities, item.activity, item.achievements)
            ):
                continue
            return clause
        if continuous and not _CONTINUOUS_ACTION.search(text):
            continue
        if fmcg and re.fullmatch(
            r"(?:本人|我)(?:具有|拥有|有)(?:\d{1,2}年)?"
            + _FMCG
            + r"(?:行业)?(?:工作|销售)?经验",
            text,
        ):
            return clause
        if not (action := _PERSONAL_ACTION.match(text)):
            continue
        duty = text[action.end() :].removesuffix("工作")
        if re.fullmatch(r"(?:" + pattern + r")(?:工作|业务|岗位?)?", duty):
            return clause
        if fmcg and re.fullmatch(
            r"(?:行业)?(?:销售|经销|分销|代理|采购|生产)"
            + _FMCG
            + r"(?:类)?(?:产品|商品)?",
            duty,
        ):
            return clause
        if term in {"渠道销售", "面销"} and re.fullmatch(
            r"(?:[^。；,，、]{1,18}的)?" + pattern + r"工作(?:.{0,4}主要工作.{0,4}:)?",
            text[action.end() :],
        ):
            return clause
        if term in {"车险销售", "保险销售"} and duty in (
            {"销售车险", "销售汽车保险"}
            if term == "车险销售"
            else {"销售车险", "销售保险", "销售汽车保险"}
        ):
            return clause
    return None


def _field_activity(activity, statement):
    if activity not in {"终端销售", "门店拜访", "终端拜访", "终端路线拜访"}:
        return False
    if _OTHER_ACTOR.search(statement) or re.search(
        r"未(?:曾)?|不(?:做|参与|涉及|拜访|销售)|无须|无需|计划|希望|意向|拟开展|培训|记录审核|数据统计",
        statement,
    ):
        return False
    if activity == "终端销售":
        return bool(
            re.search(
                r"终端(?:门店)?销售(?!支持|资料|文档|系统|订单|报表|数据|统计)|在终端(?:门店)?(?:负责)?销售",
                statement,
            )
        )
    if activity == "门店拜访":
        return bool(
            re.search(
                r"(?:拜访|走访).{0,7}(?:门店|商超|商店)|(?:门店|商超|商店).{0,7}(?:拜访|走访)",
                statement,
            )
        )
    if activity in {"终端拜访", "终端路线拜访"}:
        return bool(
            "终端" in statement
            and re.search(r"拜访|走访", statement)
            and (activity == "终端拜访" or re.search(r"路线|线路", statement))
        )
    return False


def _specialty_title(subject, title):
    return bool(
        subject
        and re.fullmatch(
            re.escape(subject) + r"(?:岗|人员|工程师|技术员|专员|经理|主管)?",
            norm(title),
        )
    )


def _ranked_occupation(rule, experiences, practice_index=None, prepared=None):
    """A related work title or activity can support a ranking term, never a gate."""
    if (
        rule.required
        or rule.tier not in {"preferred", "tag"}
        or rule.use_rank is False
        or rule.use in {"review", "opportunity"}
        or rule.level
        or rule.metric_min is not None
        or rule.metric_max is not None
        or _duration_floor(rule) is not None
    ):
        return None
    if rule.inferred_duties:
        if found := duty_practice(
            rule.inferred_duties,
            experiences,
            practice_index,
            clauses=prepared.clauses if prepared else None,
        ):
            action, proof = found
            return "supported", "实际工作 · " + action, [proof]
        return None
    if rule.kind not in {"role", "industry"}:
        return None
    term = re.sub(r"(?:工作经验|任职经验|经验|经历)$", "", norm(rule.subject))
    if rule.kind == "role":
        # 岗 and 岗位 denote the job slot. Preserve the field and seniority
        # (销售经理 must not reduce to 销售), even for unclassified titles.
        term = term.removesuffix("岗位").removesuffix("岗")
    broad_role = (
        rule.kind == "role" and rule.related_role and not _RANKED_TITLE.search(term)
    )
    if rule.kind == "role":
        covers = (
            prepared.title_covers if prepared is not None else literal_position_covers
        )
    for item in experiences:
        if item.kind != "work" or item.source.source_type != "resume_work_experience":
            continue
        if rule.kind == "role":
            title = next(
                (
                    title
                    for title in (item.position, item.role)
                    if title
                    and (
                        covers(term, title)
                        or broad_role
                        and term in related_title_terms(title)
                    )
                ),
                None,
            )
            if title:
                proof = experience_proof(item, title)
                return "supported", "相关任职 · " + title, [proof]
        elif not rule.ref and (
            claim := _employment_industry(item, term, prepared=prepared)
        ):
            proof = experience_proof(item, claim.evidence or claim.name)
            return "supported", "任职行业 · " + claim.name, [proof]
    if broad_role and (
        proof := related_role_practice(
            term, experiences, clauses=prepared.clauses if prepared else None
        )
    ):
        return "supported", "相关岗位实践 · " + proof.snippet, [proof]
    return None


def _statement_fragments(responsibilities, activity):
    # Different source fields and splitting semantics from evidence_clauses.
    return tuple(
        text
        for statement in (responsibilities, activity)
        if statement
        for part in re.split(r"[。；;\n，,]", statement)
        if (text := part.strip()) and not _OTHER_ACTOR.search(text)
    )


def _specialization_proof(rule, subject, item, prepared):
    if (
        item.kind != "work"
        or item.historical
        or item.source.source_type != "resume_work_experience"
        or subject not in BROAD_ROLES
        or (
            rule.ref
            and item.position_code
            and item.position_code not in rule.role_specializations
        )
    ):
        return None
    title = item.position or item.role
    clauses = prepared.clauses.read(item) if prepared else evidence_clauses(item)
    if proof := confirmed_practice(subject, norm(title), clauses):
        return f"{title} · {proof[:160]}"
    return None


def _occupational_evidence(rule, experiences, prepared=None, grade_checks=None):
    term = norm(rule.subject)
    kind = rule.kind
    if kind == "industry" and not (
        rule.level
        or _duration_floor(rule) is not None
        or rule.metric_max is not None
        or re.search("项目|客户", rule.text)
    ):
        subject = _EXPERIENCE_END.sub("", term)
        for item in experiences:
            if claim := _employment_industry(
                item, subject, rule.ref, prepared=prepared
            ):
                return (
                    "supported",
                    "任职行业 · " + claim.name,
                    [_scope_proof(item, claim.evidence)],
                )
        return None
    if (
        kind == "company"
        and not rule.ref
        and (_employer_listing(term) or _company_subject(term) in _UNSPECIFIED_EMPLOYER)
    ):
        return None
    if kind == "experience" and term.endswith(("项目经验", "项目经历")):
        kind = "project"
    if kind not in {
        "vehicle_ownership",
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
    if rule.level or _duration_floor(rule) is not None or rule.metric_max is not None:
        return None
    labels = {
        "vehicle_ownership": "本人明确说明",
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
        "vehicle_ownership": (),
        "company": ("任职经验", "工作经验", "经历"),
        "project": ("项目经验", "项目经历", "经验", "经历"),
        "business_domain": ("业务经验", "领域经验", "经验"),
        "client_sector": ("行业客户经验", "客户经验", "行业"),
        "role": ("工作经验", "任职经验", "经验", "经历"),
        "function": ("工作经验", "经验"),
        "experience": (
            "相关工作经验",
            "相关从业经验",
            "相关工作经历",
            "相关经验",
            "相关经历",
            "工作经验",
            "任职经验",
            "经验",
            "经历",
        ),
        "responsibility_scope": (),
    }
    for suffix in suffixes[kind]:
        if term.endswith(suffix):
            term = term.removesuffix(suffix)
            break
    category = term.removesuffix("类")
    broad_experience = (
        kind == "experience"
        and term.endswith("类")
        and category in BROAD_ROLES
        and not rule.ref
    )
    for item in experiences:
        source = item.source
        if broad_experience:
            evidence = _specialization_proof(rule, category, item, prepared)
            if not evidence:
                continue
            name = item.position or item.role
        elif kind == "vehicle_ownership":
            if item.kind != "work":
                continue
            evidence = next(
                (
                    part.strip()
                    for statement in (
                        item.responsibilities,
                        item.activity,
                        item.achievements,
                    )
                    for part in re.split(r"[。；;\n，,]", statement or "")
                    if _VEHICLE_STATEMENT.match(part.strip())
                ),
                None,
            )
            if not evidence:
                continue
            name = evidence
        elif kind == "company":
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
                if not _role_reference_matches(
                    rule,
                    term,
                    (item.position_code,),
                    item.position,
                    item.role,
                    actual_episode=item.kind == "work",
                ):
                    if proof := _specialization_proof(rule, term, item, prepared):
                        if grade_checks is not None:
                            grade_checks[rule] = "NARROWER"
                        return (
                            "supported",
                            f"同类岗位实践 · {item.position or item.role}",
                            [_scope_proof(item, proof)],
                        )
                    continue
                name = item.position or item.role or rule.subject
            else:
                covers = (
                    prepared.title_covers
                    if prepared is not None
                    else literal_position_covers
                )
                name = next(
                    (
                        value
                        for value in (item.position, item.role)
                        if covers(term, value)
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
        elif (
            kind == "experience"
            and not rule.ref
            and (claim := _employment_industry(item, term, prepared=prepared))
        ):
            name, evidence = claim.name, claim.evidence
        elif kind == "experience" and (
            term in _DEDICATED_ROLES
            or _SPECIALIZED_SECTOR.fullmatch(term)
            or industry_name_key(term) == "快速消费品"
        ):
            # A customer list, training material or a manager's assistant
            # cannot become experience via a substring fallback below.
            evidence = _specialized_work(item, term, prepared=prepared)
            if not evidence:
                continue
            name = rule.subject
        elif kind == "function" and rule.inferred_duties:
            # Evaluate the personal work clauses together below, with negation,
            # ownership and project-context checks, not a bare heading substring.
            continue
        elif kind in {"function", "experience", "responsibility_scope"}:
            fragments = prepared.fragments if prepared else _statement_fragments
            statements = fragments(item.responsibilities, item.activity)
            normalize = prepared.normalized if prepared else norm
            pattern = FUNCTION_PATTERNS.get(term)
            evidence = next(
                (
                    part
                    for part in statements
                    if term
                    and (
                        pattern
                        and pattern.search(part)
                        or normalize(part) == term
                        or _field_activity(term, part)
                        or is_standard_work_activity(term)
                        and term in standard_work_activities(part)
                        or re.match(
                            r"^(?:本人|独立|主导|负责|执行|承担|处理|受理|交付)", part
                        )
                        and term in normalize(part)
                    )
                ),
                None,
            )
            if evidence is None and kind == "experience":
                evidence = next(
                    (
                        name
                        for name in (item.position, item.role, item.function_name)
                        if name
                        and (
                            norm(name) == term
                            or item.kind == "work"
                            and _specialty_title(term, name)
                        )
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
            else term and industry_name_key(item.name) == industry_name_key(term)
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
        else f"{duration.name} · 已有任职记录，起止时间不完整"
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


def _industry_role_evidence(rule, sector, position, experiences, as_of):
    """A sector-qualified role must occur in one work record; only those dates count."""
    months_required = _scope_minimum_months(rule)
    spans, evidence = [], []
    for item in experiences:
        if item.kind != "work":
            continue
        roles = [norm(label) for label in (item.position, item.role) if label]
        stated_joint_role = any(sector + "行业" + position == label for label in roles)
        if not stated_joint_role and not (
            _employment_industry(item, sector)
            and any(literal_position_covers(position, label) for label in roles)
        ):
            continue
        if span := _documented_span(item, as_of):
            spans.append(span)
        evidence.append(
            _scope_proof(item, f"{sector}行业 · {item.position or item.role}")
        )
    if not evidence:
        return "unknown", "缺少同一段行业与岗位任职的证据", []
    if rule.metric_max is not None or rule.level:
        return "partial", "同段任职已证实，缺少专项上限或熟练度的证据", evidence
    if months_required is None:
        return "supported", f"同段任职 · {sector}行业 · {position}", evidence
    months = _months(spans)
    return (
        "supported" if spans and months >= months_required else "partial",
        f"同段行业与岗位任职可证 {months} 个月",
        evidence,
    )


def _sector_activity_evidence(rule, sector, activity, experiences, as_of):
    minimum = _scope_minimum_months(rule)
    spans, proofs = [], []
    for item in experiences:
        if not (industry := _employment_industry(item, sector)):
            continue
        role = item.position or item.role or ""
        primary = _field_activity(activity, role) or role == activity
        best = None
        for line in (role, item.responsibilities or "", item.activity or ""):
            for clause in re.split(r"[。；;，,\n]", line):
                if _OTHER_ACTOR.search(clause) or not (
                    _field_activity(activity, clause)
                    or is_standard_work_activity(activity)
                    and activity in standard_work_activities(clause)
                ):
                    continue
                # A single shop visit does not establish that the entire job was
                # spent on that activity. Only an explicitly continuing duty or
                # a dedicated position supports tenure in this joint scope.
                continuing = primary or re.search(
                    r"长期负责|日常负责|一直负责|主要负责|全程负责|日常工作.{0,4}(?:包括|是)",
                    clause,
                )
                if best is None or continuing:
                    best = clause.strip()
                if continuing and (span := _documented_span(item, as_of)):
                    spans.append(span)
        if best:
            proofs.append(_scope_proof(item, f"{industry.name} · {best}"))
    if not proofs:
        return "unknown", f"缺少同一段{sector}行业任职中的{activity}证据", []
    if rule.metric_max is not None or rule.level:
        return "partial", "同段经历已证实，缺少专项上限或熟练度的证据", proofs
    if minimum is None:
        return "supported", f"同段任职 · {sector}行业 · {activity}", proofs
    months = _months(spans)
    return (
        "supported" if spans and months >= minimum else "partial",
        f"同段{sector}行业与{activity}可证 {months} 个月",
        proofs,
    )


def _role_duration(rule, experiences, as_of, prepared=None, grade_checks=None):
    threshold = _scope_minimum_months(rule)
    if (
        rule.kind not in {"role", "function", "experience"}
        or threshold is None
        or rule.metric_max is not None
    ):
        return None
    name = _EXPERIENCE_END.sub("", norm(rule.subject))
    spans, evidence = [], []
    specialized = False
    for item in experiences:
        function = rule.kind == "function"
        code = item.function_code if function else item.position_code
        label = item.function_name if function else item.position or item.role
        if (
            rule.kind == "experience"
            and not rule.ref
            and name.endswith("类")
            and name[:-1] in BROAD_ROLES
        ):
            label = _specialization_proof(rule, name[:-1], item, prepared)
            specialized |= bool(label)
            matches = bool(label)
        elif rule.kind == "experience":
            # Count only the dated employment in this specialty. A single task
            # or a customer in that industry is not proof for the entire period.
            direct = _specialized_work(item, name, continuous=True, prepared=prepared)
            if (
                not direct
                and not rule.ref
                and (claim := _employment_industry(item, name))
            ):
                direct = claim.evidence
            matches = bool(direct) or _specialty_title(name, label)
            label = direct or label
        elif rule.ref:
            matches = _role_reference_matches(
                rule,
                name,
                (code,),
                item.position,
                item.role,
                actual_episode=item.kind == "work",
            )
            if not matches and not function:
                label = _specialization_proof(rule, name, item, prepared)
                specialized |= bool(label)
                matches = bool(label)
        elif function:
            matches = bool(name) and name == norm(label)
        else:
            matches = any(
                literal_position_covers(name, role)
                for role in (item.position, item.role)
            )
            if not matches and name == "开发":
                # Only dated software-development positions. Market, new
                # customer or real-estate development is a different occupation.
                matches = any(
                    re.fullmatch(
                        r"(?:高级|资深|初级|中级)?(?:java|python|php|软件|程序|后端|web前端|前端|全栈|安卓|ios|\.net|c\+\+)"
                        r"(?:后端|前端)?开发(?:工程师|人员|程序员)?",
                        norm(role),
                    )
                    for role in (item.position, item.role)
                    if role
                )
        if item.kind != "work" or not matches:
            continue
        snippet = f"{label or name} · 任职起止时间不完整"
        if span := _documented_span(item, as_of):
            first, last = span
            spans.append(span)
            snippet = f"{label or name} · {first.isoformat()}–{last.isoformat()}"
        evidence.append(_scope_proof(item, snippet))
    label = {
        "function": "同职能记录",
        "experience": "专项任职记录",
        "role": "同岗位记录",
    }[rule.kind]
    if specialized:
        label = "同类岗位实践"
    months = _months(spans)
    if spans and months >= threshold:
        if specialized and rule.ref and grade_checks is not None:
            grade_checks[rule] = "NARROWER"
        return "supported", f"{label} · 可证任职至少 {months} 个月", evidence
    if rule.facet_code and evidence:
        note = (
            f"可证任职至少 {months} 个月，尚未证实达到要求"
            if spans
            else "有相关任职，起止时间不完整"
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
        else "有使用记录，持续时长不明确"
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


def has_source_evidence(evidence):
    """Live records and stored JSON both need a non-blank source excerpt."""
    if not isinstance(evidence, (list, tuple)):
        return False
    for ref in evidence:
        snippet = (
            ref.get("snippet")
            if isinstance(ref, dict)
            else getattr(ref, "snippet", None)
        )
        if isinstance(snippet, str) and snippet.strip():
            return True
    return False


def _requirement_evidence(rule, *args, strict=False, **kwargs):
    result = _compare_requirement(rule, *args, strict=strict, **kwargs)
    # Strict catalog comparisons and recommendations share the same rule. Apply
    # this before group aggregation so an unsupported branch cannot supply the
    # missing half of an ALL or become the winning arm of an ANY.
    if (
        strict
        and rule.required
        and result[0] in {"supported", "gap"}
        and not has_source_evidence(result[2])
    ):
        return "unknown", "缺少可回查的简历或画像证据", []
    return result


def _post_education_work(facts, experiences, as_of):
    """Pair the latest documented education end with a subsequent work episode."""
    education = [item for item in facts if item.basis == "education_record"]
    ended = []
    for item in education:
        period = field(item, "period")
        match = re.search(r"— (\d{4}(?:-\d{2}){0,2})$", period)
        if field(item, "educationStatus") == "在读" or not match or not item.evidence:
            return
        end = match[1]
        bounds = _occupational_date_bounds(end, {4: 1, 7: 2, 10: 3}[len(end)])
        if not bounds or bounds[1].year >= as_of.year:
            return
        ended.append((bounds[1], item))
    if not ended:
        return
    last_day, last_school = max(ended, key=lambda pair: pair[0])
    for item in experiences:
        if (
            item.kind != "work"
            or item.employment_type == 3
            or "实习" in (item.position or "")
        ):
            continue
        start = _occupational_date_bounds(item.start_date, item.start_precision)
        span = _documented_span(item, as_of)
        if start and start[0] > last_day and span:
            yield last_school, last_day.year, item, span


_INTERN_ROLE = re.compile(
    r"(?:^|[\s（(\[/-])实习(?:生)?[）)\]]?$|实习生$|"
    r"^实习(?:销售|会计|律师|医生|教师|记者|工程师|助理|编辑|设计师|运营|行政|生)$"
)
_INTERN_COUNTERPART = re.compile(
    r"实习(?:生)?(?:带教|导师|管理|招聘|培训|指导|负责人|辅导|考核)|"
    r"(?:招聘|管理|培养|指导|带教|辅导|培训)实习生|非实习|招募实习|"
    r"求职|意向|应聘|期望|希望|曾任|曾经|已结束"
)


def _current_work(item, as_of):
    if item.kind != "work" or not item.ongoing or item.end_date or item.historical:
        return False
    if not item.start_date:
        return True
    start = _occupational_date_bounds(item.start_date, item.start_precision)
    return bool(start and start[0] <= as_of)


def _candidate_stage(rule, facts, experiences, as_of, intents, stage_facts=None):
    stage = rule.subject.removeprefix("暂不接受").removeprefix("不接受")
    if stage_facts is not None:
        observed = stage_facts.observed_on
        if observed > as_of or observed.year != as_of.year:
            return "unknown", "既有求职阶段声明无法确认当前身份", []
        for claim in stage_facts.claims:
            if (
                claim.stage == stage
                and claim.year == as_of.year
                and not claim.evidence.supplement_id
            ):
                return "gap", f"{claim.year} 年当前身份为{stage}", [claim.evidence]
    if stage == "实习生":
        active = [item for item in experiences if _current_work(item, as_of)]
        for item in active:
            title = (item.position or "").strip()
            if _INTERN_COUNTERPART.search(re.sub(r"\s+", "", title)):
                continue
            if item.employment_type == 3 or (
                item.employment_type not in {1, 2, 4, 5} and _INTERN_ROLE.search(title)
            ):
                note = (
                    "当前任职用工性质为实习"
                    if item.employment_type == 3
                    else f"当前任职：{title}"
                )
                return "gap", note, [_scope_proof(item, note)]
        for item in active:
            if item.employment_type in {1, 2, 4, 5} or re.match(
                r"^(?:个体经营|自主创业|自由职业|全职)", item.position or ""
            ):
                note = "当前任职记录标注非实习用工"
                return "supported", note, [_scope_proof(item, note)]
        choices = [option for option in intents if option.preference != "excluded"]
        types = {option.work_type for option in choices if option.work_type is not None}
        full_time_excluded = any(
            option.preference == "excluded" and option.work_type == 1
            for option in intents
        )
        if types == {1} and not full_time_excluded:
            regular = next(option for option in choices if option.work_type == 1)
            for school, year, work, (first, last) in _post_education_work(
                facts, experiences, as_of
            ):
                if (last - first).days >= 365 and work.position:
                    note = f"{year} 年结束就读后已有一年以上任职，明确求职全职"
                    return (
                        "supported",
                        note,
                        [
                            *school.evidence,
                            _scope_proof(work, note),
                            _scope_proof(regular, "期望用工类型为全职"),
                        ],
                    )
        return "unknown", "现有任职、教育和求职记录不足以核实非实习阶段", []

    if stage == "在校生" and stage_facts is None:
        # Older projections lack dated declarations. Only a live education
        # feature with no ended period can establish an explicit conflict.
        for item in facts:
            if (
                item.basis == "education_record"
                and field(item, "educationStatus") == "在读"
                and not re.search(r"— \d{4}", field(item, "period"))
            ):
                return "gap", "存在明确在读记录", item.evidence
    for school, year, work, _ in _post_education_work(facts, experiences, as_of):
        note = f"最近教育记录结束于 {year} 年，其后已有任职记录"
        return "supported", note, [*school.evidence, _scope_proof(work, note)]
    return "unknown", "缺少往年结束教育阶段及随后任职的完整证据", []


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
    intents=(),
    stage_facts=None,
    work_evidence=(),
    current_location=None,
    term_checks=None,
    grade_checks=None,
    demographics=None,
    practice_index=None,
    prepared=None,
):
    if rule.demographic:
        return compare_demographic(
            rule.kind,
            demographics,
            as_of,
            gender=rule.demographic.gender,
            minimum=rule.demographic.min_age,
            maximum=rule.demographic.max_age,
        )
    if rule.kind in {"major_exclusion", "experience_exclusion"}:
        return match_exclusion(
            rule,
            facts,
            experiences,
            as_of=as_of,
            intents=intents,
            stage_facts=stage_facts,
        )
    if rule.kind == "role" and (
        pair := re.fullmatch(r"(.{2,18})行业(.{1,16})", norm(rule.subject))
    ):
        return _industry_role_evidence(rule, pair[1], pair[2], experiences, as_of)
    if rule.kind == "candidate_stage":
        return _candidate_stage(rule, facts, experiences, as_of, intents, stage_facts)
    if rule.kind == "review":
        state, note = assess(rule, (), None, as_of)
        return state, note, []
    if rule.recency_months and not rule.options:
        return _recent_evidence(
            rule, facts, as_of, experiences, scoped=scoped, strict=strict
        )
    if (
        rule.kind == "experience"
        and not rule.options
        and (scope := sector_activity_subject(norm(rule.subject)))
    ):
        return _sector_activity_evidence(rule, *scope, experiences, as_of)
    if rule.options:
        if rule.same_experience and not scoped:
            if prepared is None:
                scopes = _scoped_facts(facts)
                by_key = {_experience_key(item.source): item for item in experiences}
            else:
                scopes, by_key = prepared.scoped, prepared.experiences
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
                intents=intents,
                current_location=current_location,
                term_checks=term_checks,
                grade_checks=grade_checks,
                practice_index=practice_index,
                prepared=prepared,
            )
            for option in rule.options
        ]
        if term_checks is not None:
            term_checks.update(zip(rule.options, options, strict=True))
        if city_choice(rule):
            # One positive beats conflicting alternatives. A gap must be
            # established for every possible city in BOTH evidence sources.
            matches = [
                (note, refs) for state, note, refs in options if state == "supported"
            ]
            if matches:
                return (
                    "supported",
                    "，".join(dict.fromkeys(n for n, _ in matches)),
                    [proof for _, refs in matches for proof in refs],
                )
            if any(state != "gap" for state, _, _ in options):
                missing = {
                    opt.facet_name
                    for opt, (status, _, _) in zip(rule.options, options, strict=True)
                    if status == "unknown"
                }
                label = "城市信息" if len(missing) != 1 else next(iter(missing))
                return "unknown", f"{label}未知，未确认工作城市匹配", []
            return (
                "gap",
                "所在地和期望城市均与工作城市不符",
                [proof for _, _, refs in options for proof in refs],
            )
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
    if rule.kind == "expected_city":
        return expected_city_evidence(rule, intents, as_of)
    if rule.kind == "current_location":
        if current_location is None:
            return *_UNKNOWN, []
        if rule.ref and current_location.code:
            agreed = regions_agree(rule.ref, current_location.code)
            if agreed is None:
                return "unknown", "当前居住地的行政区划精度不足", []
        elif same_residence_name(rule.subject, current_location.label):
            agreed = True
        else:
            return "unknown", "缺少可确认两地相同或不同的地区编码或完整地名", []
        state = "supported" if agreed else "gap"
        proof = ProfileEvidence.model_validate(
            current_location.source.model_dump(exclude={"supplement_id"})
        )
        return state, "已记录居住地 · " + current_location.label, [proof]
    # Scored classifications need the typed relationship checks below. A loose
    # feature label cannot turn assistance or a team environment into practice.
    facts = prepared.scoring if prepared is not None else _scoring_facts(facts)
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
                return "unknown", "证照有效状态不足以证明满足额外的年限或等级要求", []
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
    # Restrict the feature scan only. Experience history, expansion branches,
    # scoped joins and evidence strictness still receive their original inputs.
    assessment = (
        prepared.assessment_facts(rule)
        if prepared is not None and facts is prepared.scoring
        else facts
    )
    state, note = assess(rule, assessment, months, as_of)
    tentative = None
    if state == "unknown":
        match = (
            _industry_duration(rule, industry_durations)
            or _role_duration(rule, experiences, as_of, prepared, grade_checks)
            or _skill_duration(rule, experiences, as_of)
            or _occupational_evidence(rule, experiences, prepared, grade_checks)
            or _semantic_evidence(rule, experiences)
        )
        if match and match[0] == "partial":
            tentative = match
        elif match:
            if grade_checks is not None and rule.ref and match[0] == "supported":
                grade_checks.setdefault(rule, "EXACT")
            return match
        if not match and (
            related := _ranked_occupation(rule, experiences, practice_index, prepared)
        ):
            if grade_checks is not None and (rule.ref or rule.kind == "role"):
                grade_checks[rule] = "RELATED"
            return related
    if state != "supported" and rule.expansions and rule.ref:
        partly = None
        for reference, grade, allow_gate in rule.expansions:
            replacement = replace(
                rule, ref=reference, expansions=(), role_specializations=()
            )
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
            return "partial", f"仅命中相关概念 · {observation}", proof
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
                note + "，现有任职记录不足以证明达到所需年限",
                list(work_evidence),
            )
        return state, note, list(work_evidence)
    if state == "unknown":
        return state, note, []
    if grade_checks is not None and rule.ref and state == "supported":
        grade_checks[rule] = "EXACT"
    for item in assessment:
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
            f"有相关记录，近 {rule.recency_months} 个月内的使用时间不明确",
            full[2],
        )
    return "unknown", f"缺少可定位到近 {rule.recency_months} 个月的经历证据", []


def _match_experience_group(rules, scoped, experiences, as_of, *, strict, elapsed=None):
    best, best_score = None, (-1, -1)
    for key in sorted(scoped.keys() | experiences.keys()):
        episode = [experiences[key]] if key in experiences else []
        results = []
        for i, rule in enumerate(rules):
            if elapsed is not None:
                started = perf_counter()
            results.append(
                _requirement_evidence(
                    rule,
                    scoped.get(key, []),
                    None,
                    as_of,
                    episode,
                    scoped=True,
                    strict=strict,
                )
            )
            if elapsed is not None:
                elapsed[i] += perf_counter() - started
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


def _scoring_facts(facts):
    return [
        item
        for item in facts
        if item.basis not in {"role_record", "skill_practice", "skill_declared"}
        or not any(ref.confidence is not None for ref in getattr(item, "evidence", ()))
    ]


# The source bases read by the corresponding branches in assess(). Preserve
# source order for first-proof selection and keep other/special paths general.
_ASSESSMENT_BASES = {
    "education_record": ("major", "degree"),
    "skill_declared": ("skill",),
    "skill_practice": ("skill",),
    "role_record": ("role", "function"),
    "resume_industry": ("industry",),
    "company_directory": ("industry",),
    "project_context": ("industry",),
    "language_record": ("language", "certificate"),
    "exam_certificate": ("language", "certificate"),
    "credential": ("language", "certificate"),
    "outcome": ("achievement",),
    "project_lead": ("experience",),
    "people_management": ("experience",),
}
_ASSESSMENT_KINDS = frozenset(
    kind for kinds in _ASSESSMENT_BASES.values() for kind in kinds
)


@dataclass(frozen=True)
class ComparisonFacts:
    """One published edition. The scoped projection is needed only for joins."""

    facts: list
    experiences: dict

    # Cache only within this already-bounded fact edition, never as global
    # keys. The two industry normalizers intentionally admit different sources.
    @cached_property
    def clauses(self):
        return EpisodeClauses(self.experiences.values())

    @cached_property
    def fragments(self):
        return lru_cache(maxsize=32)(_statement_fragments)

    @cached_property
    def normalized(self):
        return lru_cache(maxsize=256)(norm)

    @cached_property
    def employer_names(self):
        return lru_cache(maxsize=64)(_employer_names)

    @cached_property
    def industry_labels(self):
        return lru_cache(maxsize=64)(_industry_labels)

    @cached_property
    def title_covers(self):
        return lru_cache(maxsize=64)(literal_position_covers)

    @cached_property
    def by_kind(self):
        available = {}
        for item in self.scoring:
            for kind in _ASSESSMENT_BASES.get(item.basis, ()):
                available.setdefault(kind, []).append(item)
        return available

    def assessment_facts(self, rule):
        if rule.kind not in _ASSESSMENT_KINDS or rule.facet_code in {
            "BASIC.EDU_DEGREE",
            "ROLE.MANAGEMENT",
            "EXP.ACHIEVEMENT",
        }:
            return self.scoring
        return self.by_kind.get(rule.kind, ())

    @cached_property
    def scoped(self):
        return _scoped_facts(self.facts)

    @cached_property
    def scoring(self):
        return _scoring_facts(self.facts)


def comparison_facts(portrait):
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
    return ComparisonFacts(facts, experiences)


@dataclass(frozen=True, slots=True)
class CompiledCriteria:
    """Preordered, deduplicated rules with sibling groups indexed by slot."""

    rules: tuple[Criterion, ...]
    groups: tuple[tuple[int, ...], ...]


def compile_criteria(criteria):
    tasks, groups = {}, defaultdict(list)
    for rule in sorted(criteria, key=lambda r: (not r.required, r.tier == "tag")):
        if not rule.options and unrestricted_requirement(rule.text):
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
                groups[rule.experience_group].append(len(tasks) - 1)
    return CompiledCriteria(tuple(tasks.values()), tuple(map(tuple, groups.values())))


def compare_criteria(
    portrait,
    criteria,
    months,
    as_of,
    *,
    strict=False,
    work_evidence=(),
    job_header=None,
    demographics=None,
    practice_index=None,
    prepared=None,
    observe=None,
):
    context = prepared if prepared is not None else comparison_facts(portrait)
    facts, experiences = context.facts, context.experiences
    occupation = getattr(portrait, "occupational_facts", None)
    residence = getattr(occupation, "current_location", None)
    if not isinstance(criteria, CompiledCriteria):
        criteria = compile_criteria(criteria)
    tasks, groups = criteria.rules, criteria.groups
    grouped = {}
    group_time = {} if observe is not None else None
    if groups:
        scoped = context.scoped
        for keys in groups:
            elapsed = [0.0] * len(keys) if observe is not None else None
            grouped.update(
                zip(
                    keys,
                    _match_experience_group(
                        [tasks[key] for key in keys],
                        scoped,
                        experiences,
                        as_of,
                        strict=strict,
                        elapsed=elapsed,
                    ),
                    strict=True,
                )
            )
            if elapsed is not None:
                group_time.update(zip(keys, elapsed, strict=True))
    results = []
    for key, rule in enumerate(tasks):
        if observe is not None:
            started = perf_counter()
        if (
            residence is None
            and demographics is not None
            and rule.demographic is None
            and rule.needs_basic_facts
        ):
            residence = demographics.residence()
        match = grouped.get(key)
        term_checks = {}
        grade_checks = {}
        if rule.check:
            match = verify(
                rule,
                facts,
                experiences.values(),
                as_of,
                _scope_proof,
                _occupational_date_bounds,
            )
        elif rule.acceptance_options:
            match = work_acceptance_evidence(
                rule.operator,
                rule.acceptance_options,
                occupation.job_intent_options if occupation else (),
                job_header or {},
                as_of,
            )
        elif match is None:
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
                intents=getattr(occupation, "job_intent_options", ()),
                stage_facts=getattr(portrait, "stage_facts", None),
                current_location=residence,
                term_checks=term_checks,
                grade_checks=grade_checks,
                demographics=demographics,
                practice_index=practice_index,
                prepared=prepared,
            )
        state, note, evidence = match
        results.append(
            RequirementResult(
                requirement=rule.text,
                requirement_id=rule.requirement_id,
                term_id=rule.term_id,
                facet_code=rule.facet_code,
                facet_name=rule.facet_name,
                required=rule.required,
                allow_unknown=permits_unknown(rule),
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
                terms=[
                    RequirementTermResult(
                        term_id=option.term_id,
                        facet_code=option.facet_code,
                        facet_name=option.facet_name,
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
        if observe is not None:
            seconds = perf_counter() - started + group_time.get(key, 0)
            observe(rule, results[-1], seconds * 1000)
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
            if header.get("portrait_token"):
                rows = [row for row in rows if is_recommendation_condition(row)]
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
            criteria = list(manual_criteria(connection, target))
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
        demographics = (
            read_published_demographics(connection, publication)
            if any(rule.needs_basic_facts for rule in criteria)
            else None
        )
    results = compare_criteria(
        portrait,
        criteria,
        months,
        assessed_on,
        strict=isinstance(target, CatalogTarget),
        work_evidence=proof,
        job_header=header,
        demographics=demographics,
    )
    occupational_target = header.get("occupational_target")
    occupational_matches = (
        list(occupation_relevance(header, portrait, results).values())
        if occupational_target is not None
        else []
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
        occupational_target=occupational_target,
        occupational_matches=occupational_matches,
        title=title,
        profile_version=version,
        job_change_token=header.get("portrait_token"),
        facet_version=header.get("facet_version"),
        lexicon_version=header.get("comparison_lexicon_version"),
        results=results,
    )
