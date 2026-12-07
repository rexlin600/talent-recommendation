"""Compare individual job requirements with current, published occupational facts."""

import re
import unicodedata
from collections import defaultdict
from dataclasses import dataclass, replace
from datetime import date
from decimal import Decimal

from sqlalchemy import select

from app.common.enums.talent_enums import ProfileState
from app.common.util.credential_privacy import mask_credential_identifiers
from app.common.util.people_actions import MANAGEMENT, MENTORING, people_actions
from app.dao.portrait_jobs import read_job_requirements
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.models.talent import talent_profile, talent_profile_evidence
from app.schemas.portrait_fit import CatalogTarget, JobComparison, RequirementResult
from app.schemas.talent_profile import ProfileEvidence
from app.services.job.portrait_facts import MINIMUM_EDUCATION
from app.services.job.portrait_rules import (
    FUNCTION_PATTERNS,
    OPPORTUNITY_FIELDS,
    term_label,
)
from app.services.talent.profile import read_current_profile
from app.services.talent.profile_credential_facts import (
    _validity as reported_credential_validity,
)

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
    r"团队(?:负责|完成|承接|处理)|同事|第三方|协助|学习|观摩|未(?:曾|参与|负责|处理)|没有|计划|待(?:处理|参与)|需要|要求"
)
_OVERALL_LANGUAGE = {"", "综合", "听说读写", "听、说、读、写"}


def norm(text):
    return re.sub(r"\s+", "", unicodedata.normalize("NFKC", str(text or "")).casefold())


def exam_key(text):
    key = re.sub(r"(?:考试)?证书$|考试$", "", norm(text))
    return _EXAMS.get(key, key.replace("-", ""))


def field(item, key):
    return next((f.value for f in item.fields if f.key == key), "")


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
    degree = re.fullmatch(
        r"(高中及以下|高中|大专|专科|本科|硕士|博士)(?:学历)?(?:及以上|或以上|以上)?(?:学历)?",
        value,
    )
    if degree:
        return Criterion(text, required, degree[1], "degree")
    duration = re.fullmatch(
        r"(?:至少|最低)?(\d{1,2}(?:\.\d)?)年(?:及以上|以上)?(?:的)?(?:累计)?工作经验",
        value,
    )
    if duration:
        return Criterion(
            text, required, "工作经验", "years", years=Decimal(duration[1])
        )
    level = re.fullmatch(r"(了解|掌握|熟练|精通)(?:掌握|使用|操作)?(.+)", value)
    tail = re.fullmatch(r"(.+?)[/·:：]?(了解|掌握|熟练|精通)(?:及以上)?", value)
    if level or tail:
        name, grade = (level[2], level[1]) if level else (tail[1], tail[2])
        return Criterion(text, required, name, "skill", _LEVELS.index(grade))
    return Criterion(text, required, value)


def catalog_criteria(header, rows):
    if "portrait_id" in header:
        yield from _portrait_criteria(rows)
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
        )


def _portrait_criteria(rows):
    for row in rows:
        kind, tier = row["kind"], row["tier"]
        if (
            not row.get("enabled", True)
            or unrestricted_requirement(row["label"])
            or kind in _OPPORTUNITY_KINDS
        ):
            continue
        required = tier in {"hard", "required"} and row["basis"] == "explicit"
        if rule := row.get("rule"):
            terms = (
                term | {"tier": tier, "priority": row.get("priority", 2)}
                for term in rule["terms"]
            )
            options = tuple(
                criterion
                for term in terms
                for criterion in _typed_criteria(term, required)
            )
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
            )
        else:
            yield from _typed_criteria(row, required)


def _typed_criteria(row, required):
    name, kind, tier = row["label"], row["kind"], row["tier"]
    unit, priority = row.get("unit"), row.get("priority", 2)
    minimum = (
        Decimal(str(row["min_value"])) if row.get("min_value") is not None else None
    )
    maximum = (
        Decimal(str(row["max_value"])) if row.get("max_value") is not None else None
    )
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
    if _CHOICE.search(name):
        options = _explicit_options(name, kind, required, row)
        criterion = replace(criterion, kind="unresolved", options=options)
    yield criterion


def _portrait_criterion(name, required, row):
    kind, tier = row["kind"], row["tier"]
    match_kind = {"tool": "skill", "method": "skill"}.get(kind, kind)
    subject = re.sub(
        r"^(?:必须具备|必须持有|需持有|须持有|需具备|须具备|具备|持有|取得)",
        "",
        name.strip(),
    )
    priority = row.get("priority", 2)
    grade = row.get("min_proficiency_code") or 0
    years = (
        Decimal(str(row["min_value"]))
        if row.get("unit") == "year" and row.get("min_value") is not None
        else None
    )
    if match_kind == "industry" and years is not None:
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
        or _COMPOUND.search(norm(subject))
        or kind == "industry"
        and row.get("max_value") is not None
    ):
        match_kind = "unresolved"
    ref = row.get("certificate_id" if match_kind == "certificate" else "concept_code")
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


def _skill(rule, skills):
    matches = [
        item
        for item in skills
        if _fields_match(norm(rule.subject), item, "", "skill", rule.ref)
    ]
    if rule.level >= len(_LEVELS) or not matches:
        return _UNKNOWN
    if not (rule.level or rule.years is not None):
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
        if rule.years is not None:
            checks.append(
                _threshold(Decimal(years[1]), rule.years, f"披露使用 {years[1]} 年")
                if years
                else _UNKNOWN
            )
        if all(state == "supported" for state, _ in checks):
            return "supported", item.label + " · " + "，".join(
                note for _, note in checks
            )
        gap = next((note for state, note in checks if state == "gap"), None)
        candidates.append(("gap", item.label + " · " + gap) if gap else _UNKNOWN)
    if candidates and all(state == "gap" for state, _ in candidates):
        return candidates[0]
    return "unknown", f"有{matches[0].label}记录，所需等级或年限尚待核实"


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


def assess(rule, facts, months, as_of):
    term = norm(rule.subject)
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
            norm(field(i, "degree")) for i in facts if i.basis == "education_record"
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
    if rule.level or rule.years is not None:
        return "unknown", "这项要求的等级或专项年限需要进一步核实"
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
    if not rule.kind and term in {
        "985",
        "985院校",
        "985工程",
        "985工程院校",
        "211",
        "211院校",
        "211工程",
        "211工程院校",
        "双一流",
        "qs100",
        "qs前100",
        "名企背景",
    }:
        for item in facts:
            if item.basis == "school_directory":
                attrs = {
                    norm(v).removesuffix("工程")
                    for v in field(item, "schoolAttributes").split("、")
                }
                if term.removesuffix("院校").removesuffix("工程") in attrs:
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
            if (
                item.basis == "employer_distinction"
                and term == "名企背景"
                and field(item, "listingSource")
                and field(item, "company")
                and field(item, "listing")
                and re.fullmatch(r"(?:19|20)\d{2}", field(item, "listingYear"))
            ):
                return (
                    "supported",
                    f"{field(item, 'company')} · {field(item, 'listingYear')} 年{field(item, 'listing')}",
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
            and any(
                _fields_match(
                    term.removesuffix("经验"), i, "rawRole", catalog, rule.ref
                )
                for catalog in (
                    ("function",)
                    if rule.kind == "function"
                    else ("position", "function")
                )
            )
        ):
            return "supported", "经历中的岗位或角色 · " + field(i, "rawRole")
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
    if rule.kind not in {
        "company",
        "business_domain",
        "client_sector",
        "project",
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
        "function": "经手职能",
        "experience": "相关经历",
        "responsibility_scope": "本人负责范围",
    }
    suffixes = {
        "company": ("任职经验", "工作经验", "经历"),
        "project": ("项目经验", "项目经历", "经验", "经历"),
        "business_domain": ("业务经验", "领域经验", "经验"),
        "client_sector": ("行业客户经验", "客户经验", "行业"),
        "function": ("工作经验", "经验"),
        "experience": ("相关经验", "工作经验", "任职经验", "经验", "经历"),
        "responsibility_scope": (),
    }
    for suffix in suffixes[rule.kind]:
        if term.endswith(suffix):
            term = term.removesuffix(suffix)
            break
    for item in experiences:
        source = item.source
        if rule.kind == "company":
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
        elif rule.kind == "project":
            if item.kind != "project" or not item.project or norm(item.project) != term:
                continue
            name, evidence = item.project, item.project
        elif rule.kind in {"function", "experience", "responsibility_scope"}:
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
                    if not _OTHER_ACTOR.search(part)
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
            if evidence is None and rule.kind == "experience":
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
            }[rule.kind]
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
            labels[rule.kind] + " · " + name,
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


def _industry_duration(rule, durations):
    if rule.kind != "industry" or rule.years is None or rule.level:
        return None
    term = norm(rule.subject)
    if re.search(r"项目|客户", rule.text):
        return None
    term = term.removesuffix("工作经验").removesuffix("经验").removesuffix("行业")
    for duration in durations:
        if (
            duration.min_months is None
            or duration.min_months < rule.years * 12
            or (
                duration.concept_code != rule.ref
                if rule.ref
                else not term or norm(duration.name).removesuffix("行业") != term
            )
        ):
            continue
        note = f"{duration.name} · 可证任职至少 {duration.min_months} 个月"
        return (
            "supported",
            note,
            [
                ProfileEvidence(
                    resume_id=source.resume_id,
                    revision=source.revision,
                    source_type=source.source_type,
                    record_id=source.record_id,
                    supplement_id=source.supplement_id,
                    snippet=source.snippet or note,
                )
                for source in duration.sources
            ],
        )
    # Recorded months are a lower bound. Missing appointments can increase it.
    return None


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
    profile = talent_profile.c
    return connection.execute(
        select(profile.id, profile.total_work_months).where(
            profile.talent_id == talent_id,
            profile.profile_version == profile_version,
            profile.state == ProfileState.AVAILABLE,
            profile.is_deleted == 0,
        )
    ).first()


def published_work_evidence(connection, profile_id, profile_version):
    evidence = talent_profile_evidence.c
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
            if ref.source_type in _EXPERIENCE_TABLES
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
        fields = ("position_candidates", "function_candidates")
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


def _requirement_evidence(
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
):
    if rule.options:
        if rule.same_experience and not scoped:
            scopes = _scoped_facts(facts)
            by_key = {_experience_key(item.source): item for item in experiences}
            for key in sorted(scopes.keys() | by_key.keys()):
                result = _requirement_evidence(
                    rule,
                    scopes.get(key, []),
                    None,
                    as_of,
                    [by_key[key]] if key in by_key else [],
                    scoped=True,
                    strict=strict,
                )
                if result[0] == "supported":
                    return "supported", "同段经历 · " + result[1], result[2]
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
            )
            for option in rule.options
        ]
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
    if state == "unknown":
        match = (
            _industry_duration(rule, industry_durations)
            or _occupational_evidence(rule, experiences)
            or _semantic_evidence(rule, experiences)
        )
        if match:
            return match
    if rule.kind == "years" and state != "unknown":
        return state, note, list(work_evidence)
    if state == "unknown":
        return state, note, []
    for item in facts:
        if assess(rule, [item], months, as_of) == (state, note):
            return state, note, getattr(item, "evidence", [])
    return state, note, []


def _match_experience_group(rules, scoped, experiences, as_of, *, strict):
    best, best_score = None, -1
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
        score = sum(state == "supported" for state, _, _ in results)
        if score > best_score:
            best, best_score = results, score
    return best or [
        ("unknown", "当前画像没有一段经历同时满足本组必备项", []) for _ in rules
    ]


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
    for rule in sorted(criteria, key=lambda r: not r.required):
        if unrestricted_requirement(rule.text):
            continue
        key = (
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
            )
        state, note, evidence = match
        results.append(
            RequirementResult(
                requirement=rule.text,
                required=rule.required,
                tier=rule.tier,
                priority=rule.priority,
                state=state,
                observation=note,
                experience_group=rule.experience_group,
                evidence=evidence,
            )
        )
    return results


def compare_job(engine, talent_id, target):
    with engine.connect() as connection:
        portrait = read_current_profile(connection, talent_id)
        if (
            portrait.state != ProfileState.AVAILABLE
            or portrait.profile_version != target.expected_profile_version
        ):
            raise BusinessError(
                ErrorCode.VERSION_CONFLICT, "人才画像已更新，请刷新后重新对照"
            )
        if isinstance(target, CatalogTarget):
            header, rows = read_job_requirements(connection, int(target.job_id))
            title = header["title"] or f"岗位 #{target.job_id}"
            criteria = list(catalog_criteria(header, rows))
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
        career = _published_career(connection, talent_id, portrait.profile_version)
        months = career.total_work_months if career else None
        proof = (
            published_work_evidence(connection, career.id, portrait.profile_version)
            if (
                career
                and months is not None
                and any(rule.needs_duration for rule in criteria)
            )
            else []
        )
    return JobComparison(
        title=title,
        profile_version=portrait.profile_version,
        results=compare_criteria(
            portrait,
            criteria,
            months,
            date.today(),
            strict=isinstance(target, CatalogTarget),
            work_evidence=proof,
        ),
    )
