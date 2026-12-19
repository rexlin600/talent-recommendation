"""Map grounded job conditions to facts used by talent matching."""

import json
import re
import unicodedata
from datetime import date
from decimal import Decimal

from app.common.util.residence_util import LOCAL, named_residence
from app.common.util.work_pattern_util import (
    is_simple_travel_condition,
    stated_work_pattern,
    work_acceptance_options,
)
from app.schemas.job.portrait import (
    PORTRAIT_KIND_DIMENSIONS,
    RECENCY_KINDS,
    canonical_portrait_tier,
)
from app.services.job.portrait.declarations import (
    DECLARATION_KINDS,
    contains_review_declaration,
    demographic_requirement,
    is_private_condition_text,
    is_sourced_declaration,
    local_declarations,
)
from app.services.job.portrait.executable import (
    compile_requirement,
    exclusion_subject,
    major_alternatives,
)
from app.services.job.portrait.occupational_terms import (
    DURATION_NUMBER,
    career_qualification,
    duration_amount,
)
from app.services.job.portrait.verification import check_for, preference_check
from app.services.job.portrait.workplace import CITY_KINDS, workplace_choice

TALENT_TARGETS = {
    "age_declaration": "基本信息 · 出生日期或本人披露的年龄",
    "gender_declaration": "基本信息 · 已记录的性别",
    "education": "教育经历 · 已取得学历",
    "education_mode": "教育经历 · 学习或招生方式",
    "school_tier": "教育经历 · 院校目录属性",
    "current_location": "基本信息 · 当前居住地的地区编码或本人记录的完整地名",
    "major": "教育经历 · 专业",
    "work_years": "人才画像 · 累计工作月数",
    "work_schedule": "本人求职意向 · 可接受的班次、出差或驻场安排",
    "skill": "技能与经历 · 本人实践或技能记录",
    "tool": "技能与经历 · 工具使用",
    "method": "技能与经历 · 方法实践",
    "language": "语言记录 · 语种与等级",
    "certificate": "证照记录 · 证书及有效期",
    "industry": "任职经历 · 雇主行业",
    "company": "任职经历 · 雇主",
    "business_domain": "工作或项目经历 · 本人处理的业务",
    "client_sector": "工作或项目经历 · 服务的客户行业",
    "role": "工作或项目经历 · 岗位与角色",
    "responsibility_scope": "工作或项目经历 · 本人负责范围",
    "experience": "任职经历 · 相关经历",
    "project": "项目经历 · 本人参与的项目",
    "achievement": "工作或项目经历 · 本人成果",
    "work_city": "同组求职意向 · 期望城市",
    "expected_city": "求职意向 · 期望城市",
    "work_mode": "同组求职意向 · 办公方式",
    "employment_type": "同组求职意向 · 用工类型",
    "availability": "同组求职意向 · 最早可到岗日",
    "salary": "同组求职意向 · 期望薪资及币种和周期",
    "risk": "人才画像 · 风险提示",
}
OPPORTUNITY_FIELDS = {
    "work_city": ("work_city_code",),
    "work_mode": ("work_mode",),
    "employment_type": ("employment_type",),
    "availability": ("expected_start_date",),
    "salary": ("salary_min", "salary_max", "salary_currency", "salary_period"),
}
QUALIFICATION_TIERS = {"hard", "required"}
_TIER_ORDER = {"hard": 0, "preferred": 1, "tag": 2}
FACT_KINDS = {
    "education",
    "education_mode",
    "school_tier",
    "major",
    "work_years",
    "expected_city",
    "current_location",
    "certificate",
    "language",
}
_SCHOOL_TIER = re.compile(r"(985|211|双一流)(?:工程)?(?:院校|高校|大学)?")
_SCHOOL_TRAILING = re.compile(
    r"(?:工程|院校|高校|大学|毕业生?|学历|优先(?:考虑)?|加分|者|者优先|及以上)+$"
)
SCOPED_KINDS = {
    "role",
    "responsibility_scope",
    "industry",
    "company",
    "business_domain",
    "client_sector",
    "experience",
    "project",
    "achievement",
    "skill",
    "tool",
    "method",
}
_RECENCY = re.compile(
    r"^(?:(?:必须|须|需(?:要)?|要求)(?:在)?\s*)?(?:最近|过去|近)\s*"
    r"(?P<count>[1-9]\d{0,2})\s*(?P<unit>年|个月|月)\s*(?:之?内|以内)?\s*[,，]?\s*"
)
TERM_FIELDS = (
    "kind",
    "label",
    "concept_code",
    "certificate_id",
    "min_value",
    "max_value",
    "unit",
    "min_proficiency_code",
)
_LEVELS = {1: "高中", 2: "大专", 3: "本科", 4: "硕士", 5: "博士"}
_DEGREE_NAMES = {name: level for level, name in _LEVELS.items()} | {
    "中专": 1,
    "职高": 1,
    "专科": 2,
}
_RAW_DEGREE = re.compile(
    r"^(?:最低)?学历(?:要求)?\s*[:\t]\s*(.+?)\s*(?:及以上|以上)?[。.]?$"
)
_PERIODS = {
    "month": (1, "月"),
    "year": (2, "年"),
    "day": (3, "日"),
    "hour": (4, "小时"),
}
_WORK_MODES = {"现场": 1, "混合": 2, "远程": 3}
_EMPLOYMENT_TYPES = {"全职": 1, "兼职": 2, "实习": 3, "合同用工": 4}
_ALTERNATIVES = re.compile(r"或(?:者)?|\bor\b", re.IGNORECASE)
_COMPOUND = re.compile(
    r"[,，;；、/]|同时|并(?:且|具备|掌握|负责|使用|持有)|以及|且需|\d+(?:\.\d+)?(?:年|个月)"
)
_PROFICIENCY_SUFFIX = re.compile(r"/\s*(?:了解|掌握|熟练|精通|专家)(?:及以上)?$")
_VERBATIM_DUTY = re.compile(
    r"[，,。；;]|^(?:负责|协助|完成|根据|确保|参与|跟进|前置|全量|精准|梳理)"
)
_NON_REQUIREMENT = re.compile(r"不要求|不需要|无需|无须|不得|不限(?!于)|可无|不强制")
_SPLIT_REQUIRED = "请将并列或可替代要求校准为条件组。"
_STAGE_DECLARATION = re.compile(
    r"(暂)?不(?:接受|接收|招收?|考虑)(实习生|应届(?:毕业)?生|在校生)"
)
_LEGACY_STAGE_FIELDS = {
    "accepts_interns": "不接受实习生",
    "accepts_fresh_graduates": "不接受应届生",
}
_INTERVIEW_RELAXATION = re.compile(
    r"(?<![不未])可(?:以|酌情)?(?:适当|适度)?放宽面试(?:要求|条件|标准)"
)
_INTERVIEW_RELAXATION_SUFFIX = re.compile(r"\s*[(（]可放宽面试要求[)）]\s*$")
_QUALIFICATION_CLAUSES = re.compile(r"[，,；;。\n\r]+")
_SOFT_LEAD = re.compile(
    r"^(?:(?P<preferred>优先(?:条件|要求|考虑|项|录用)?)|"
    r"(?P<bonus>加分(?:条件|要求|项)?)):"
)
_SOFT_TAIL = re.compile(
    r"(?:(?P<preferred>优先(?:考虑|录用)?)|(?P<bonus>作为加分项|加分))$"
)
_QUALIFICATION_LEAD = re.compile(
    r"^(?:(?:(?:相关|所学)?专业|任职(?:资格|要求)|证书|技能)(?:要求)?:)?"
    r"(?:具有|具备|拥有|持有|熟悉)?"
)
_RELAXATION_EXAMPLES = re.compile(r"\((?:如|例如)[^()]*\)$")
_RISK_CHECK_PATTERNS = (
    ("project_period_conflict", r"项目(?:任职|经历)?的?(?:时间|日期)(?:冲突|矛盾)"),
    ("employment_type_conflict", r"任职(?:经历)?的?(?:性质|类型)(?:冲突|矛盾)"),
    ("education_period_overlap", r"(?:教育|学历)(?:经历)?的?(?:时间|日期)重叠"),
    ("career_period_overlap", r"(?:任职|工作|项目)(?:经历)?的?(?:时间|日期)重叠"),
    ("date_conflict", r"(?:履历|任职|工作|经历)(?:经历)?的?(?:时间|日期)(?:冲突|矛盾)"),
)
_RISK_REVIEW_CUE = re.compile(r"(?<!不)(?:核验|核对|核实|复核|背景调查)")
_RISK_REVIEW_WAIVER = re.compile(
    r"(?:不必|不需|免于|免做).{0,4}(?:核验|核对|核实|复核|背景调查)"
)

# Use these specific actions only when the source states the action and object.
# The same patterns can compare an applicant's own activity without guessing
# that an employer's industry or a team project proves personal practice.
DUTY_PATTERNS = {
    "监管转办投诉处理": re.compile(
        r"(?:承接|受理|处理|办理|负责).{0,12}监管.{0,8}(?:投诉|客诉)|监管.{0,8}(?:投诉|客诉).{0,12}(?:处理|受理|办结)"
    ),
    "客户投诉处理": re.compile(
        r"(?:处理|受理|承接|负责|跟进).{0,16}(?:客户投诉|客户.{0,4}投诉|客诉)|(?:客户投诉|客诉).{0,10}(?:处理|闭环|化解)"
    ),
}


def normalized_label(value):
    return re.sub(r"\s+", "", unicodedata.normalize("NFKC", value).casefold())


_BARE_ANSWERS = {"有", "无", "没有", "是", "否", "yes", "no", "true", "false", "√", "×"}
_EMPTY_FIELD_VALUE = re.compile(
    r"[-‐‑‒–—―/]+|0|n/?a|(?:任职|岗位|职位|招聘)(?:要求|资格|条件|职责)|任职资格要求"
    r"|硬性(?:条件|要求)|优先条件|加分项|qualifications?|requirements?"
)


def is_recommendation_condition(row) -> bool:
    """Only a substantive requirement can affect eligibility or ranking."""
    if row.get("rule"):
        return True
    label = normalized_label(row["label"]).strip("。.!?,;:")
    if label in _BARE_ANSWERS or unrestricted_condition(row):
        return False
    if (
        canonical_portrait_tier(row["tier"]) != "tag"
        or row.get("experience_group")
        or any(
            row.get(key) is not None
            for key in (
                "min_value",
                "max_value",
                "recency_months",
                "min_proficiency_code",
            )
        )
    ):
        return True
    sources = row.get("evidence") or ()
    # The title already contributes to occupational relevance via the job header.
    return not (
        sources
        and all(
            proof.get("source_table") == "job_basic"
            and proof.get("field") == "title"
            and normalized_label(proof.get("quote") or "").strip("。.!?,;:") == label
            for proof in sources
        )
    )


_UNRESTRICTED = re.compile(
    r"(?:(?:最低|最高)?(?:性别|年龄|学历|专业|证书|资质|经验|岗位经验|工作经验|工作年限|年限|技能|行业|地点|城市|用工方式|语言|工作方式)"
    r"(?:要求)?[:：]?)?(?:不限|不限制|无要求|无特殊要求|不作要求|无硬性要求|不限任何)"
    r"|不限(?:性别|年龄|学历|专业|证书|经验|岗位经验|工作经验|工作年限|年限|技能|行业|城市|语言)"
    r"|无(?:性别|年龄|学历|证书|经验|岗位经验|工作经验|工作年限)要求"
    r"|(?:无需|无须|不要求)(?:任何|相关)?(?:学历|工作经验|工作年限|经验)"
    r"|无(?:相关)?(?:工作)?经验(?:也|亦)?可|(?:男女|性别)(?:均可|皆可|都可|不限)"
)
_UNRESTRICTED_EN = re.compile(
    r"(?:no (?:prior )?(?:experience|degree|education|certificate|license|qualification) required|"
    r"(?:experience|degree|education|certificate|license|qualification) not required|"
    r"not required|no requirements?|no restrictions?|any degree)",
    re.IGNORECASE,
)


def placeholder_requirement(label):
    """Imported forms sometimes contain an empty marker or just another heading."""
    text = normalized_label(label).strip("。.!?,;:")
    return not text or bool(_EMPTY_FIELD_VALUE.fullmatch(text))


def unrestricted_requirement(label):
    """Recognize a bare limit waiver without hiding a qualified preference."""
    bare = str(label or "").strip(" 。.;；")
    return bool(
        placeholder_requirement(bare)
        or _UNRESTRICTED.fullmatch(normalized_label(bare))
        or _UNRESTRICTED_EN.fullmatch(" ".join(bare.split()))
    )


def unrestricted_condition(row):
    if row.get("rule"):
        return False
    if row["kind"] == "major" and normalized_label(row["label"]) == "无":
        return True
    return unrestricted_requirement(row["label"]) or (
        row["kind"] == "work_years"
        and row.get("unit") in {"year", "month"}
        and _bound(row, "min_value") == 0
        and row.get("max_value") is None
    )


def candidate_stage_declaration(value):
    """Return the job's stated recruitment restriction as an archive fact."""
    restriction = _STAGE_DECLARATION.fullmatch(normalized_label(value).strip("。.;"))
    if restriction:
        stage = restriction[2].replace("应届毕业生", "应届生")
        return f"{restriction[1] or ''}不接受{stage}"
    return None


def interview_relaxation(value):
    return bool(_INTERVIEW_RELAXATION.search(unicodedata.normalize("NFKC", value)))


def interview_relaxation_subject(value):
    """Keep the interview exception in the result label, outside the matching subject."""
    return _INTERVIEW_RELAXATION_SUFFIX.sub("", value)


def school_tiers(label):
    text = normalized_label(label).strip("。.")
    text = re.sub(r"^(?:必须|必备|须为|需为|毕业于|来自|具有|是|为)+", "", text)
    text = _SCHOOL_TRAILING.sub("", text)
    matches = [
        _SCHOOL_TIER.fullmatch(part) for part in re.split(r"或(?:者)?|[/、]", text)
    ]
    if not all(matches):
        return ()
    return tuple(dict.fromkeys(match[1] for match in matches))


def term_data(row):
    return {key: row.get(key) for key in TERM_FIELDS} | {
        "max_soft": bool(row.get("max_soft")),
        "recency_months": row.get("recency_months"),
    }


def rule_data(rule):
    if rule is None:
        return None
    return {
        "operator": rule["operator"],
        "same_experience": bool(rule.get("same_experience")),
        "terms": [term_data(term) for term in rule["terms"]],
    }


def strip_leading_recency(label):
    return _RECENCY.sub("", unicodedata.normalize("NFKC", label)).strip()


def _recency_months(row, evidence):
    if row["kind"] not in RECENCY_KINDS:
        return None
    subject = normalized_label(strip_leading_recency(row["label"]))
    if not subject:
        return None
    periods = set()
    for proof in evidence:
        quote = unicodedata.normalize("NFKC", proof["quote"]).strip()
        if not (match := _RECENCY.match(quote)) or subject not in normalized_label(
            quote[match.end() :]
        ):
            continue
        months = int(match["count"]) * (12 if match["unit"] == "年" else 1)
        if 1 <= months <= 1200:
            periods.add(months)
    return periods.pop() if len(periods) == 1 else None


def _bound(row, key):
    value = row.get(key)
    return Decimal(str(value)) if value is not None else None


def term_label(row):
    kind, lower, upper, unit = (
        row["kind"],
        _bound(row, "min_value"),
        _bound(row, "max_value"),
        row.get("unit"),
    )
    if kind == "education" and unit == "degree" and lower in _LEVELS:
        return f"{_LEVELS[lower]}及以上"
    if (
        kind == "work_years"
        and unit in {"year", "month"}
        and (lower is not None or upper is not None)
    ):
        suffix = "年" if unit == "year" else "个月"
        lower_text = _number(lower) if lower is not None else None
        upper_text = _number(upper) if upper is not None else None
        if lower_text is None:
            return f"至多 {upper_text} {suffix}工作经验"
        if upper_text is None:
            return f"至少 {lower_text} {suffix}工作经验"
        return f"{lower_text}–{upper_text} {suffix}工作经验"
    if kind == "salary" and row.get("adjustment") is not None:
        currency, period = _salary_unit(unit)
        if currency and period:
            amount = (
                f"至多 {_number(upper)}"
                if lower is None
                else f"至少 {_number(lower)}"
                if upper is None
                else f"{_number(lower)}–{_number(upper)}"
            )
            return f"{amount} {currency}/{_PERIODS[period][1]}"
    return row["label"]


_DEGREE_GATE = re.compile(
    r"(?:(?:最低)?学历(?:要求)?[:为\s]*)?(?:至少|最低|不低于|具备|取得)?\s*"
    r"(高中|中专|职高|大专|专科|本科|硕士|博士)"
    r"(?:研究生)?\s*(?:学历)?\s*(?:及以上|以上|及以上学历|以上学历)?"
)
_DURATION_GATE = re.compile(
    r"(?P<prefix>至少|最低|不少于|不低于|至多|最高|不超过)?\s*"
    rf"(?P<lower>{DURATION_NUMBER})\s*"
    rf"(?:[-~–—至到]\s*(?P<upper>{DURATION_NUMBER})\s*)?"
    r"(?P<unit>年|个月|月)\s*(?P<suffix>及以上|以上|\+|及以下|以下)?"
    r"(?:的)?\s*(?:累计|总)?(?:工作经验|工作年限|工作经历|工龄)?"
)
_SOFT_WORK_MAX = re.compile(
    r"(?:上限(?:可放宽|可协商|仅供参考)|(?:超出|超过)(?:该范围|上述年限|上限)?(?:也|亦)?(?:可考虑|可接受)|"
    r"优先(?:考虑)?|为佳)\s*\)?\s*$"
)


def original_threshold(kind, quote):
    quote = unicodedata.normalize("NFKC", quote).strip().rstrip("。.")
    quote = re.sub(
        r"^(?:(?:应聘者|候选人)\s*)?(?:一定要|一定得|要求|必须|须|需要|需)"
        r"\s*[:：]?\s*(?:具备|具有|取得|拥有|有)?\s*",
        "",
        quote,
    )
    if kind == "education":
        degree = _RAW_DEGREE.fullmatch(quote)
        if degree:
            levels = {
                _DEGREE_NAMES.get(name.strip())
                for name in re.split(r"[/、]|或(?:者)?", degree[1])
            }
            if len(levels) == 1 and None not in levels:
                return {"min_value": levels.pop(), "max_value": None, "unit": "degree"}
        if degree := _DEGREE_GATE.fullmatch(quote):
            return {
                "min_value": _DEGREE_NAMES[degree[1]],
                "max_value": None,
                "unit": "degree",
            }
    if kind == "work_years":
        labeled = re.match(
            r"^(?:最低)?(?:累计|总)?(?:工作经验|工作年限|工龄)(?:要求)?\s*[:\t]?\s*",
            quote,
        )
        if labeled or re.search("工作经验|工作年限|工作经历|工龄", quote):
            value = quote[labeled.end() :] if labeled else quote
            value = re.sub(r"^(?:具备|拥有|有|须有|需有|必须有)\s*", "", value)
            if duration := _DURATION_GATE.fullmatch(value):
                lower = duration_amount(duration["lower"])
                upper = (
                    duration_amount(duration["upper"]) if duration["upper"] else None
                )
                if duration["prefix"] in {"至多", "最高", "不超过"} or duration[
                    "suffix"
                ] in {"及以下", "以下"}:
                    lower, upper = None, lower if upper is None else None
                if (lower is None and upper is not None) or (
                    lower is not None and (upper is None or lower <= upper)
                ):
                    return {
                        "min_value": lower if lower != 0 else None,
                        "max_value": upper,
                        "unit": "year" if duration["unit"] == "年" else "month",
                    }
    return None


def soft_work_threshold(quote):
    """Accept a soft upper limit when it is stated next to a comparable range."""
    text = unicodedata.normalize("NFKC", quote).strip().rstrip("。.")
    marker = _SOFT_WORK_MAX.search(text)
    if marker is None:
        return None
    phrase = text[: marker.start()].rstrip("，,；;、 （()）")
    threshold = original_threshold("work_years", phrase)
    if threshold is None or threshold["max_value"] is None:
        return None
    return threshold | {"max_soft": True}


def _retains_soft_work_max(row):
    if row["kind"] != "work_years" or row.get("max_value") is None:
        return False

    def bounds(term):
        scale = 12 if term.get("unit") == "year" else 1
        lower, upper = (_bound(term, key) for key in ("min_value", "max_value"))
        return (lower * scale if lower is not None else None, upper * scale)

    value = bounds(row)
    return any(
        bounds(proof) == value
        for item in row.get("evidence", ())
        if (proof := soft_work_threshold(item["quote"])) is not None
    )


def _number(value):
    return format(Decimal(str(value)).normalize(), "f")


def risk_review_key(label):
    text = unicodedata.normalize("NFKC", label)
    if (
        not _RISK_REVIEW_CUE.search(text)
        or _NON_REQUIREMENT.search(text)
        or _RISK_REVIEW_WAIVER.search(text)
    ):
        return None
    return next(
        (key for key, pattern in _RISK_CHECK_PATTERNS if re.search(pattern, text)), None
    )


_EDUCATION_ALLOWANCE = re.compile(
    r"(?:接受(?:自考|函授|非全日制)(?:学历)?|"
    r"(?:自考|函授|非全日制)(?:学历)?(?:也|亦)?(?:可接受|均可|不限)|"
    r"(?:学习方式|学历形式|招生方式)不限)"
)


def education_allowance(row):
    """A standalone permission, not an equality predicate or a gate."""
    return (
        row["kind"] == "education_mode"
        and not row.get("rule")
        and _EDUCATION_ALLOWANCE.fullmatch(
            re.sub(r"\s+", "", unicodedata.normalize("NFKC", row["label"])).rstrip(
                "。."
            )
        )
        is not None
    )


def hard_dimension(row):
    """Only standalone basic facts can decide eligibility, including inside groups."""
    if demographic_requirement(row):
        return row["kind"]
    rule = row.get("rule") or {}
    if row.get("experience_group") or rule.get("same_experience"):
        return None
    terms = rule.get("terms", [row])
    if not terms or any(
        t.get("recency_months") or t.get("min_proficiency_code") for t in terms
    ):
        return None
    kinds = {row["kind"], *(term["kind"] for term in terms)}
    if kinds <= CITY_KINDS:
        return "city"
    if kinds <= {"education", "work_years"} and all(
        term.get("facet_code") != "BASIC.EDU_DEGREE"
        and not (term["kind"] == "education" and "学位" in term["label"])
        and not (
            term["kind"] == "work_years" and term.get("unit") not in {"year", "month"}
        )
        for term in terms
    ):
        return row["kind"]
    return None


def published_hard_requirement(row):
    return bool(
        row.get("enabled", True)
        and row.get("basis") == "explicit"
        and (
            canonical_portrait_tier(row["tier"]) == "hard"
            or demographic_requirement(row)
        )
        and hard_dimension(row)
        and is_recommendation_condition(row)
        and not education_allowance(row)
        and not unrestricted_condition(row)
    )


def selection_row(row):
    """Project JD wording onto the product's five fields, including old publications."""
    if row.get("tier") == "required":
        row = row | {"tier": "hard"}
    if row.get("tier") != "hard" or hard_dimension(row):
        return row
    # Preserve the original evidence and edits. Recompile uses instead of
    # inheriting either the old gate or its disabled ranking flag.
    soft = row | {"tier": "preferred", "strength": "SHOULD", "use_gate": False}
    for key in ("use", "use_rank", "use_recall", "review_reason"):
        soft.pop(key, None)
    check = check_for(row)
    if (check and not check.automatic) or (
        not check
        and (
            comparable_problem(soft)
            or contains_review_declaration(soft)
            or row.get("basis") != "explicit"
            or row["kind"] == "education"
            and "学位" in row["label"]
        )
    ):
        return soft | {
            "tier": "tag",
            "strength": None,
            "use": "review",
            "use_rank": False,
            "use_recall": False,
        }
    return soft | {"use": "ranking", "use_rank": True}


def selection_rows(rows):
    """Compile all accepted cities into one OR, even for separately edited rows."""
    rows = [selection_row(row) for row in rows]
    positions = [
        i
        for i, row in enumerate(rows)
        if row["kind"] in CITY_KINDS and published_hard_requirement(row)
    ]
    if positions:
        rows[positions[0]] = workplace_choice([rows[i] for i in positions])
        for i in reversed(positions[1:]):
            del rows[i]
    return rows


def is_work_acceptance(row):
    """A sourced qualification or an explicitly calibrated travel requirement."""
    return (
        row["kind"] == "work_schedule"
        and row.get("basis") == "explicit"
        and not row.get("rule")
        and work_acceptance_options(row["label"]) is not None
        and (
            bool(row.get("adjustment"))
            and is_simple_travel_condition(row["label"])
            or any(
                item.get("source_table") in {"job_qualification", "job_parse_snapshot"}
                and normalized_label(row["label"]) in normalized_label(item["quote"])
                for item in row.get("evidence") or ()
            )
        )
    )


def condition_metadata(row, *, honor_registered_uses=True):
    row = selection_row(row)
    kind = row["kind"]
    rule = row.get("rule")
    if spec := row.get("rule_spec"):
        purpose = spec["purpose"]
        enabled = bool(row.get("enabled", True))
        return {
            "use": {"score": "ranking", "recall": "recall", "review": "review"}[
                purpose
            ],
            "use_gate": False,
            "use_rank": enabled and purpose == "score",
            "use_recall": enabled
            and purpose != "review"
            and spec.get("allow_recall", True),
            "talent_target": TALENT_TARGETS.get(kind) or "本人已采纳的材料及已发布事实",
            "review_reason": "仅提示核实，不参与筛选或计分。"
            if purpose == "review"
            else None,
        }
    if rule:
        rule = rule if isinstance(rule, dict) else rule.model_dump()
        target = " · ".join(
            dict.fromkeys(
                TALENT_TARGETS[term["kind"]]
                for term in rule["terms"]
                if term["kind"] in TALENT_TARGETS
            )
        )
    else:
        target = TALENT_TARGETS.get(kind)
    if preference_check(row):
        return {
            "use": "ranking",
            "use_gate": False,
            "use_rank": True,
            "use_recall": False,
            "talent_target": target,
            "review_reason": None,
        }
    if row["tier"] == "tag" and (
        check_for(row | {"tier": "hard"})
        or row["kind"] == "candidate_stage"
        or row["kind"] == "education"
        and "学位" in row["label"]
    ):
        return {
            "use": "review",
            "use_gate": False,
            "use_rank": False,
            "use_recall": False,
            "talent_target": target,
            "review_reason": "保留岗位原文，不参与筛选或排序。",
        }
    if demographic_requirement(row):
        return {
            "tier": "hard",
            "strength": "MUST",
            "use": "qualification",
            "use_gate": True,
            "use_rank": False,
            "use_recall": False,
            "talent_target": target,
            "review_reason": None,
        }
    if contains_review_declaration(row | {"rule": rule}):
        return {
            "use": "review",
            "use_gate": False,
            "use_rank": False,
            "use_recall": False,
            "talent_target": target,
            "review_reason": "招聘方原文声明，不参与筛选或排序。",
        }
    if not is_recommendation_condition(row):
        if (
            unrestricted_condition(row)
            or normalized_label(row["label"]).strip("。.!?,;:") in _BARE_ANSWERS
        ):
            return {
                "use": "review",
                "use_gate": False,
                "use_rank": False,
                "use_recall": False,
                "talent_target": target,
                "review_reason": "此栏未提供可用于匹配的岗位要求。",
            }
        # A vacancy title is a recall signal already carried by the job header.
        return {
            "use": "recall",
            "use_rank": False,
            "talent_target": target,
            "review_reason": None,
        }
    if is_work_acceptance(row) and (
        row["tier"] == "preferred"
        or row.get("adjustment")
        or row.get("use_rank")
        or "加分" in row["label"]
    ):
        return {
            "use": "ranking",
            "talent_target": target,
            "review_reason": None,
        }
    reason = comparable_problem(row)
    if reason:
        return {"use": "review", "talent_target": target, "review_reason": reason}
    tier = canonical_portrait_tier(row["tier"])
    if kind in OPPORTUNITY_FIELDS or kind == "work_schedule":
        use = "opportunity"
    elif tier == "hard" and row.get("basis") == "explicit":
        use = "qualification"
    elif (
        tier == "preferred"
        or tier == "tag"
        and kind in {"expected_city", "current_location"}
    ):
        use = "ranking"
    else:
        use = "recall"
    if (
        honor_registered_uses
        and row.get("enabled", True)
        and (
            use == "qualification"
            and row.get("use_gate") == 0
            or use == "ranking"
            and row.get("use_rank") == 0
            or use == "recall"
            and row.get("use_recall") == 0
            and row.get("use_rank") == 0
        )
    ):
        return {
            "use": "review",
            "talent_target": target,
            "review_reason": "保留岗位原文和证据，不参与筛选或排序。",
        }
    return {"use": use, "talent_target": target, "review_reason": None}


def is_explicit_exclusion(row):
    return bool(
        row.get("tier") == "hard"
        and row.get("basis") == "explicit"
        and row.get("enabled", True)
        and not row.get("rule")
        and not row.get("experience_group")
        and not any(
            row.get(k) is not None
            for k in (
                "min_value",
                "max_value",
                "min_proficiency_code",
                "recency_months",
                "unit",
            )
        )
        and exclusion_subject(row["kind"], row["label"])
    )


def compile_hard_requirement(row, *, manual=False):
    """Share the same conservative leaf checks across all publication paths."""
    if check_for(row):
        return row
    if row.get("rule") or (
        not comparable_problem(row) and row.get("kind") not in {"major", "experience"}
    ):
        return row
    result = compile_requirement(row, manual=manual)
    if result is row:
        return row
    terms = result["rule"]["terms"] if result.get("rule") else [result]
    if any(typed_problem(term) or comparable_problem(term) for term in terms):
        return row
    if result["kind"] != row["kind"]:
        result = result | {
            "dimension": PORTRAIT_KIND_DIMENSIONS[result["kind"]],
            "facet_code": None,
            "catalog": None,
            "concept_ref": None,
            "term_id": None,
        }
    return result


def compound_duty_source(row):
    """Only independent keywords of an automatic, verbatim duty may be searched."""
    label = row.get("label")
    return bool(
        label
        and row.get("kind") == "responsibility_scope"
        and row.get("enabled", True)
        and row.get("use") == "review"
        and row.get("basis") == "explicit"
        and row.get("review_reason") == _SPLIT_REQUIRED
        and not row.get("rule")
        and not row.get("adjustment")
        and not _NON_REQUIREMENT.search(label)
        and (_COMPOUND.search(label) or _ALTERNATIVES.search(label))
        and any(
            e.get("source_table") == "job_duty" and e.get("quote") == label
            for e in row.get("evidence") or ()
        )
    )


def comparable_problem(row):
    kind, label = row["kind"], row["label"]
    if exclusion_subject(kind, label):
        return (
            None
            if is_explicit_exclusion(row)
            else "排除项须单独填写，不能与数值门槛或条件组选项混用。"
        )
    if kind in DECLARATION_KINDS:
        return (
            None
            if demographic_requirement(row)
            else "招聘方原文声明，不参与筛选或排序。"
        )
    if education_allowance(row):
        return "学历认可说明，不参与筛选或排序。"
    if kind == "candidate_stage":
        return "招录阶段声明缺少可用于自动筛选的人才证据。"
    if kind == "risk":
        return "结合人才画像的风险提示及原始证据进行人工核验。"
    if kind == "work_schedule":
        return (
            None
            if is_work_acceptance(row) or work_pattern_values(row)
            else "岗位班次或出差安排缺少可核对的明确条件。"
        )
    if kind not in TALENT_TARGETS:
        return "该条件没有可直接举证的人才字段，须人工确认或校准为可核对的要求。"
    if row.get("rule"):
        return None
    if kind == "major" and major_alternatives(label):
        return None
    if kind in {"major", "experience", "skill", "tool", "method"} and re.search(
        r"不接受|不考虑|不要|排除|介意|不录用|拒绝", label
    ):
        return "排除对象或限定范围不明确，不能当作正向条件比较，请人工确认。"
    if kind == "work_years" and row.get("unit") not in {"year", "month"}:
        return "请填写可比对的累计工作年限。"
    if kind in {"expected_city", "current_location"}:
        if row.get("concept_code") or named_residence(label):
            return None
        field = "期望城市" if kind == "expected_city" else "所在地"
        return f"请为{field}填写明确地名，多个可选城市请使用任选条件。"
    if kind == "school_tier":
        return None if school_tiers(label) else "请明确可核对的院校目录属性。"
    if kind == "salary" and not _salary_unit(row.get("unit"))[1]:
        return "缺少可比的计薪周期。"
    if kind in OPPORTUNITY_FIELDS and not any(
        value is not None for value in opportunity_values(row)
    ):
        return "请校准为可与求职意向对照的条件值。"
    if kind == "education" and row.get("unit") != "degree" and _COMPOUND.search(label):
        return "请明确可接受的学历选项。"
    if kind in OPPORTUNITY_FIELDS or (
        kind in {"education", "work_years"}
        and row.get("unit") in {"year", "month", "degree"}
    ):
        return None
    if row.get("recency_months"):
        label = strip_leading_recency(label)
    subject = (
        _PROFICIENCY_SUFFIX.sub("", label)
        if kind in {"skill", "tool", "method", "language"}
        else label
    )
    if (
        _COMPOUND.search(subject)
        or _ALTERNATIVES.search(label)
        or _NON_REQUIREMENT.search(label)
    ):
        return _SPLIT_REQUIRED
    return None


def _qualification_subject(value):
    return (
        _QUALIFICATION_LEAD.sub("", normalized_label(value)).rstrip("者").strip(":。.;")
    )


def _declared_stage(row):
    label = candidate_stage_declaration(row["label"])
    if not label:
        return None
    for item in row.get("evidence") or ():
        quote = item["quote"]
        if any(
            candidate_stage_declaration(clause) == label
            for clause in _QUALIFICATION_CLAUSES.split(quote)
        ) or (
            _LEGACY_STAGE_FIELDS.get(item.get("field")) == label
            and quote.strip() == "0"
        ):
            return label
    return None


def _split_soft_cue(value):
    if marker := _SOFT_LEAD.match(value):
        return marker.lastgroup, value[marker.end() :]
    if marker := _SOFT_TAIL.search(value):
        return marker.lastgroup, value[: marker.start()]
    return None, value


def _waiver_experience(value):
    text = unicodedata.normalize("NFKC", value)
    if not (waiver := _INTERVIEW_RELAXATION.search(text)):
        return None
    phrase = text[: waiver.start()].rstrip(" (,")
    phrase = _RELAXATION_EXAMPLES.sub("", phrase).strip()
    return _QUALIFICATION_LEAD.sub("", phrase).removeprefix("有").strip()


def _source_soft_condition(row):
    """Use a soft cue only when the quoted clause names this very condition."""
    label = normalized_label(_waiver_experience(row["label"]) or row["label"]).strip(
        "。.;"
    )
    _, label = _split_soft_cue(label)
    subject = _qualification_subject(label)
    if not subject:
        return None

    for item in row.get("evidence") or ():
        quote = unicodedata.normalize("NFKC", item["quote"])
        if (experience := _waiver_experience(quote)) and (
            _qualification_subject(experience) == subject
        ):
            return "preferred", f"{experience}（可放宽面试要求）"
        for part in _QUALIFICATION_CLAUSES.split(quote):
            clause = normalized_label(part).strip(".")
            tier, stated = _split_soft_cue(clause)
            if not tier:
                continue
            if subject == _qualification_subject(stated) or subject in {
                _qualification_subject(option) for option in stated.split("、")
            }:
                preferred = tier == "preferred" or career_qualification(
                    row["kind"], part
                )
                return ("preferred" if preferred else "tag"), row["label"]
    return None


def work_cities(rows):
    """Use the city of each work area, even when the office has a district."""
    cities = {}
    for item in rows:
        if (
            item["kind"] != "work_city"
            or not item.get("enabled", True)
            or item.get("adjustment")
            or not named_residence(item["label"])
        ):
            continue
        label = "/".join(item["label"].split("/")[:2])
        code = item.get("concept_code")
        cities.setdefault(code or normalized_label(label), item | {"label": label})
    return cities


def bind_work_cities(row, cities):
    """Keep alternative locations in one requirement with their address evidence."""
    targets = [
        {
            "kind": "current_location",
            "label": city["label"],
            "concept_code": city.get("concept_code"),
        }
        for city in cities.values()
    ]
    if len(targets) == 1:
        row.update(targets[0])
    else:
        row["rule"] = {"operator": "any", "same_experience": False, "terms": targets}
        label = " 或 ".join(term["label"] for term in targets)
        if len(label) <= 192:
            row["label"] = label
    row["evidence"] = [
        *(row.get("evidence") or ()),
        *(proof for city in cities.values() for proof in city.get("evidence", ())),
    ][:8]


def merge_duration_repeats(rows, protected=()):
    """Keep a typed tenure gate when the same JD clause was also copied as a project."""
    anchors = {}
    copies = []
    for index, row in enumerate(rows):
        if (
            row["kind"] not in {"experience", "project"}
            or row["tier"] != "hard"
            or row.get("basis") != "explicit"
            or not row.get("enabled", True)
            or not row.get("use_gate", True)
            or row.get("term_id") in protected
            or any(
                row.get(k)
                for k in (
                    "rule",
                    "adjustment",
                    "experience_group",
                    "recency_months",
                    "concept_ref",
                    "concept_code",
                    "min_proficiency_code",
                )
            )
            or row.get("max_value") is not None
            or len(row.get("evidence") or ()) != 1
        ):
            continue
        proof = row["evidence"][0]
        if (
            proof.get("source_table") != "job_parse_snapshot"
            or not proof.get("source_id")
            or not proof.get("line_no")
            or not proof.get("field")
        ):
            continue
        source = (
            str(proof["source_id"]),
            proof["field"],
            proof["line_no"],
            row.get("priority"),
        )
        quote = normalized_label(proof["quote"])
        label = normalized_label(row["label"])
        if row["kind"] == "project":
            if (
                not row.get("unit")
                and row.get("min_value") is None
                and re.fullmatch(
                    r"(?:硬性要求:?)?(?:\d+[、.])?" + re.escape(label), quote
                )
            ):
                copies.append((index, source, label, proof))
            continue
        # The full source must say only the same specialty and the same minimum.
        # Never collapse a project qualification with additional qualifiers.
        match = re.fullmatch(
            rf"{re.escape(label)}(?:工作)?(?:经验|经历)(?:至少|满)?"
            rf"(?P<n>{DURATION_NUMBER})(?P<unit>年|个月)(?:及以上|以上|\+)?",
            quote,
        )
        if (
            match
            and "项目" not in label
            and _bound(row, "min_value") == duration_amount(match["n"])
            and row.get("unit") == ("year" if match["unit"] == "年" else "month")
        ):
            anchors[source, quote] = index
    merged = list(rows)
    for index, source, label, proof in copies:
        if (target := anchors.get((source, label))) is None:
            continue
        anchor = merged[target]
        evidence = anchor["evidence"]
        if proof not in evidence:
            merged[target] = anchor | {"evidence": [*evidence, proof]}
        merged[index] = None
    return [row for row in merged if row is not None]


def project_conditions(rows, *, work_city=None, work_city_code=None):
    """Project legacy and newly extracted rows into the same usable vocabulary."""
    rows = list(rows)
    cities = work_cities(rows)
    if not cities and work_city and named_residence(work_city):
        cities[work_city] = {"label": work_city, "concept_code": work_city_code}
    distinct = {}
    for original in rows:
        row = dict(original)
        # Historical tiers and dimensions are normalized from the condition type.
        row["tier"] = canonical_portrait_tier(row["tier"])
        row["dimension"] = PORTRAIT_KIND_DIMENSIONS[row["kind"]]
        if (
            row["kind"] == "current_location"
            and row["label"] == LOCAL
            and not row.get("adjustment")
            and not row.get("rule")
            and 1 <= len(cities) <= 8
        ):
            bind_work_cities(row, cities)
        sourced_declaration = is_sourced_declaration(row)
        if (
            (row["kind"] in DECLARATION_KINDS and not sourced_declaration)
            or not row["label"]
            or not row["label"].strip()
            or (not sourced_declaration and is_private_condition_text(row["label"]))
            or any(
                is_private_condition_text(term["label"])
                for term in (row.get("rule") or {}).get("terms", ())
            )
        ):
            continue
        if row.get("evidence"):
            evidence = [
                item
                for item in row["evidence"]
                if not is_private_condition_text(item["quote"])
                or (
                    sourced_declaration
                    and any(
                        kind == row["kind"]
                        and label == row["label"]
                        and quote == item["quote"]
                        for kind, label, _, quote in local_declarations(item["quote"])
                    )
                )
            ]
            if not evidence and not row.get("adjustment"):
                continue
            row["evidence"] = evidence
        if row["kind"] == "risk":
            risk_key = risk_review_key(row["label"])
            if (
                not risk_key
                or row.get("rule")
                or not any(
                    risk_review_key(item["quote"]) == risk_key
                    for item in row.get("evidence", ())
                )
            ):
                continue
            row.update(tier="tag", basis="explicit", concept_code=risk_key)
        elif (
            row["kind"] in OPPORTUNITY_FIELDS
            or row["kind"] == "work_schedule"
            and not is_work_acceptance(row)
            or row["tier"] == "hard"
            and row.get("basis") != "explicit"
        ):
            row["tier"] = "tag"
        if row.get("adjustment") is None and row["kind"] == "work_years":
            row["max_soft"] = _retains_soft_work_max(row)
        if row.get("adjustment") is None and row.get("basis") == "explicit":
            evidence = row.get("evidence") or ()
            if not row.get("rule"):
                row["recency_months"] = _recency_months(row, evidence)
            else:
                row["rule"] = row["rule"] | {
                    "terms": [
                        term
                        | {
                            "recency_months": _recency_months(term, evidence)
                            if _RECENCY.match(
                                unicodedata.normalize("NFKC", term["label"])
                            )
                            else None
                        }
                        for term in row["rule"]["terms"]
                    ]
                }
        if demographic_requirement(row):
            row["tier"] = "hard"
        elif row.get("adjustment") is None:
            if row["kind"] == "candidate_stage" and (label := _declared_stage(row)):
                row.update(tier="hard", basis="explicit", label=label)
            elif (
                row["tier"] in {"hard", "preferred", "tag"}
                and row["kind"]
                not in OPPORTUNITY_FIELDS.keys() | {"risk", "work_schedule"}
                or interview_relaxation(row["label"])
            ) and (sourced := _source_soft_condition(row)):
                row["tier"], row["label"] = sourced
        if work_city and row["kind"] == "work_city" and not row.get("adjustment"):
            city, mentioned = (
                normalized_label(work_city),
                normalized_label(row["label"]),
            )
            if mentioned == city:
                row["concept_code"] = row.get("concept_code") or work_city_code
            elif mentioned.startswith(city) and not row.get("concept_code"):
                # District or street evidence belongs to the archive address.
                continue
        if row.get("adjustment") is None and row["tier"] == "tag":
            if row["kind"] == "company" and all(
                item["field"] == "company_name" for item in row.get("evidence", ())
            ):
                continue
            elif (
                row["kind"] in {"company", "business_domain", "client_sector"}
                and row["basis"] == "inferred"
            ):
                # Narrative employer or client context is not a candidate requirement.
                continue
            elif (
                row["kind"] in SCOPED_KINDS
                and row["basis"] == "inferred"
                and not row.get("rule")
                and len(row["label"]) > 32
                and _VERBATIM_DUTY.search(row["label"])
            ):
                continue
        key = (
            row["kind"],
            normalized_label(row["label"]),
            row.get("experience_group"),
            row.get("min_value"),
            row.get("max_value"),
            row.get("unit"),
            row.get("recency_months"),
            json.dumps(rule_data(row.get("rule")), sort_keys=True, default=str),
        )
        previous = distinct.get(key)
        if previous is None:
            distinct[key] = row
        else:
            winner = min(
                (previous, row),
                key=lambda item: (
                    not bool(item.get("adjustment")),
                    _TIER_ORDER[item["tier"]],
                ),
            )
            evidence = []
            for quote in [
                *(previous.get("evidence") or []),
                *(row.get("evidence") or []),
            ]:
                if quote not in evidence:
                    evidence.append(quote)
            distinct[key] = winner | {"evidence": evidence[:8]}
    return merge_duration_repeats(list(distinct.values()))


def _salary_unit(unit):
    currency, _, period = (unit or "").partition("/")
    if not re.fullmatch(r"[A-Z]{3}", currency) or period not in _PERIODS:
        return None, None
    return currency, period


def opportunity_values(row):
    kind, label = row["kind"], row["label"].strip()
    if kind == "work_city":
        return (row.get("concept_code"),)
    if kind == "work_mode":
        return (_WORK_MODES.get(label.removesuffix("办公")),)
    if kind == "employment_type":
        return (_EMPLOYMENT_TYPES.get(label),)
    if kind == "availability":
        try:
            return (
                date.fromisoformat(label.removeprefix("期望 ").removesuffix(" 到岗")),
            )
        except ValueError:
            return (None,)
    currency, period = _salary_unit(row.get("unit"))
    return (
        row.get("min_value"),
        row.get("max_value"),
        currency,
        _PERIODS[period][0] if period else None,
    )


def work_pattern_values(row):
    if row.get("basis") != "explicit":
        return {}
    pattern = stated_work_pattern(row["label"])
    schedule = bool(pattern.keys() & {"night_shift", "rotating_shift"})
    travel = bool(pattern.keys() & {"travel", "assignment"})
    if not pattern or schedule and travel:
        return {}
    evidence = row.get("evidence", ())
    proofs = [stated_work_pattern(proof["quote"]) for proof in evidence]
    clock_fields = {}
    for proof in evidence:
        if proof.get("source_table") in {
            "job_work_time",
            "job_work_schedule",
        } and proof.get("field") in {
            "start_time",
            "end_time",
        }:
            clock_fields.setdefault(proof["source_id"], {})[proof["field"]] = proof[
                "quote"
            ]
    proofs.extend(
        stated_work_pattern(f"{clock['start_time']}–{clock['end_time']}")
        for clock in clock_fields.values()
        if "start_time" in clock and "end_time" in clock
    )
    if all(
        any(proof.get(key) == value for proof in proofs)
        for key, value in pattern.items()
    ):
        return pattern
    return {}


def calibrated_opportunity(header, rows):
    """Apply effective manual opportunity values without changing the archive."""
    updated = dict(header)
    for kind, fields in OPPORTUNITY_FIELDS.items():
        choices = [row for row in rows if row["kind"] == kind]
        effective = next(
            (row for row in choices if row.get("adjustment") and row["enabled"]), None
        )
        if effective is not None:
            updated.update(zip(fields, opportunity_values(effective), strict=True))
        elif choices and all(not row["enabled"] for row in choices):
            updated.update(dict.fromkeys(fields))
        elif kind != "salary" and not any(
            updated.get(field) is not None for field in fields
        ):
            # A unique, explicitly stated opportunity may fill an unrecorded archive field.
            values = {
                opportunity_values(row)
                for row in choices
                if row["enabled"] and row["basis"] == "explicit"
            }
            values.discard((None,) * len(fields))
            if len(values) == 1:
                updated.update(zip(fields, values.pop(), strict=True))
    return updated


def typed_problem(row):
    kind, unit = row["kind"], row.get("unit")
    lower, upper = _bound(row, "min_value"), _bound(row, "max_value")
    if kind == "education":
        if unit != "degree" or lower not in _LEVELS or upper is not None:
            return "请选择最低学历。"
    elif kind == "work_years":
        if unit not in {"year", "month"} or not lower and upper is None:
            return "请填写累计工作时间及单位。"
    elif kind == "salary":
        if lower is None and upper is None or not _salary_unit(unit)[1]:
            return "请填写薪酬范围、币种和计薪周期。"
    elif (lower is not None or upper is not None or unit) and not (
        (
            kind in {"industry", "role", "skill", "tool", "method"}
            and unit == "year"
            or kind == "experience"
            and unit in {"year", "month"}
        )
        and lower is not None
        and upper is None
    ):
        return "这个人才字段不支持数值门槛。"
    if row.get("min_proficiency_code") and kind not in {
        "skill",
        "tool",
        "method",
        "language",
    }:
        return "这个人才字段不支持熟练度门槛。"
    return None


def is_relaxation(previous, edited):
    if (
        previous["tier"] in QUALIFICATION_TIERS
        and edited["tier"] not in QUALIFICATION_TIERS
    ):
        return True
    if previous["kind"] != edited["kind"]:
        return False
    if edited.get("max_soft") and not previous.get("max_soft"):
        return True
    if (previous_recency := previous.get("recency_months")) and (
        edited.get("recency_months") is None
        or edited["recency_months"] > previous_recency
    ):
        return True
    original, current = previous.get("rule"), edited.get("rule")
    if original and current:
        before, after = original["operator"], current["operator"]
        if (
            before == "all"
            and after == "any"
            or original["same_experience"]
            and not current["same_experience"]
        ):
            return True
        old_terms = {normalized_label(term["label"]) for term in original["terms"]}
        new_terms = {normalized_label(term["label"]) for term in current["terms"]}
        if before == after and (
            new_terms < old_terms if before == "all" else old_terms < new_terms
        ):
            return True
    if previous.get("unit") == edited.get("unit") or (
        previous["kind"] == "work_years"
        and {previous.get("unit"), edited.get("unit")} <= {"year", "month"}
    ):
        for key, direction in (("min_value", -1), ("max_value", 1)):
            before, after = previous.get(key), edited.get(key)
            if before is not None and (
                after is None
                or direction
                * (
                    Decimal(str(after)) * (12 if edited.get("unit") == "year" else 1)
                    - Decimal(str(before))
                    * (12 if previous.get("unit") == "year" else 1)
                )
                > 0
            ):
                return True
    return (edited.get("min_proficiency_code") or 0) < (
        previous.get("min_proficiency_code") or 0
    )
