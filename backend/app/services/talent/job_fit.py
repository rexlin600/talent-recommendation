"""Compare individual job requirements with current, published occupational facts."""

import re
import unicodedata
from dataclasses import dataclass
from datetime import date
from decimal import Decimal

from sqlalchemy import select

from app.common.enums.talent_enums import ProfileState
from app.common.util.people_actions import MANAGEMENT, MENTORING, people_actions
from app.dao.portrait_jobs import read_job_requirements
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.models.resume import resume_basic
from app.schemas.portrait_fit import CatalogTarget, JobComparison, RequirementResult
from app.services.talent.profile import read_current_profile

_LEVELS = ("", "了解", "掌握", "熟练", "精通", "专家")
_DEGREES = ("", "高中及以下", "大专", "本科", "硕士", "博士")
_ACADEMIC = {
    "专科": 2,
    "大学专科": 2,
    "大学本科": 3,
    "学士": 3,
    "学士学位": 3,
    "硕士研究生": 4,
    "博士研究生": 5,
} | {v: i for i, v in enumerate(_DEGREES) if v}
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


def norm(text):
    return re.sub(r"\s+", "", unicodedata.normalize("NFKC", str(text or "")).casefold())


def exam_key(text):
    key = re.sub(r"(?:考试)?证书$|考试$", "", norm(text))
    return _EXAMS.get(key, key.replace("-", ""))


def field(item, key):
    return next((f.value for f in item.fields if f.key == key), "")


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


def manual_criterion(text, required):
    value = norm(text).strip("。；;")
    value = re.sub(
        r"^(?:须具备|需具备|具备|具有|拥有|持有|取得|会使用|有(?=.+经验$))", "", value
    )
    degree = re.fullmatch(
        r"(高中及以下|大专|专科|本科|硕士|博士)(?:学历)?(?:及以上|或以上|以上)?(?:学历)?",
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
    degree = header.get("education_level_min")
    if degree and 0 < degree < len(_DEGREES):
        yield Criterion(f"{_DEGREES[degree]}及以上", True, _DEGREES[degree], "degree")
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
        )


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
                rule.years * 12,
                f"主简历披露累计工作 {months} 个月",
                rule.maximum,
            )
        )
    if rule.kind == "degree":
        reported = [field(i, "degree") for i in facts if i.basis == "education_record"]
        degrees = [_ACADEMIC[norm(d)] for d in reported if norm(d) in _ACADEMIC]
        if not degrees:
            return _UNKNOWN
        highest = max(degrees)
        if highest < _ACADEMIC[term] and any(
            norm(d) not in _ACADEMIC for d in reported
        ):
            return "unknown", "其他已披露学历的层级尚待核实"
        return _threshold(
            highest, _ACADEMIC[term], "已披露最高学历 · " + _DEGREES[highest]
        )
    skills = [i for i in facts if i.basis in ("skill_declared", "skill_practice")]
    if rule.kind == "skill":
        return _skill(rule, skills)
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
    if rule.kind in ("", "experience") and term in _MANAGEMENT | _PROJECT_MANAGEMENT:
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
            rule.kind in ("", "role")
            and i.basis == "role_record"
            and _fields_match(
                term.removesuffix("经验"), i, "rawRole", "function", rule.ref
            )
        ):
            return "supported", "经历中的岗位或角色 · " + field(i, "rawRole")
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
            header, rows = read_job_requirements(
                connection, int(target.job_id), target.job_version
            )
            title, version = (
                header["title"] or f"岗位 #{target.job_id}",
                target.job_version,
            )
            criteria = list(catalog_criteria(header, rows))
        else:
            title, version = target.title, None
            criteria = [
                manual_criterion(t, required)
                for required, texts in (
                    (True, target.required),
                    (False, target.preferred),
                )
                for t in texts
            ]
        months = connection.scalar(
            select(resume_basic.c.total_work_months).where(
                resume_basic.c.resume_id == int(portrait.primary_resume_id),
                resume_basic.c.is_deleted == 0,
            )
        )
    facts = [
        i for group in portrait.feature_groups for i in group.items if not i.historical
    ]
    results = []
    seen = set()
    for rule in sorted(criteria, key=lambda r: not r.required):
        key = (norm(rule.text), rule.kind, rule.ref)
        if key in seen:
            continue
        seen.add(key)
        state, note = assess(rule, facts, months, date.today())
        results.append(
            RequirementResult(
                requirement=rule.text,
                required=rule.required,
                state=state,
                observation=note,
            )
        )
    return JobComparison(
        title=title,
        job_version=version,
        profile_version=portrait.profile_version,
        results=results,
    )
