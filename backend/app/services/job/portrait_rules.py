"""Map grounded job conditions to facts used by talent matching."""

import json
import re
import unicodedata
from datetime import date
from decimal import Decimal

from app.common.util.resume_contact_mask import ResumeContactMask
from app.common.util.work_pattern_util import stated_work_pattern
from app.schemas.job_portrait import (
    PORTRAIT_KIND_DIMENSIONS,
    RECENCY_KINDS,
    canonical_portrait_tier,
)

_PROTECTED = re.compile(
    r"性别|男(?:士|性|生)|女(?:士|性|生)|男女|年龄|岁以[上下]|\d+\s*周?岁|"
    r"未婚|已婚|婚育|婚姻|怀孕|生育|民族|户籍|籍贯|国籍|外籍|出生日期|宗教|残疾|身高|体重|"
    r"政治面貌|中共党员|共产党员|党员|共青团员|团员|身份证|手机号|联系电话|微信号|二维码|"
    r"https?://|www\.|[\w.+-]+@[\w.-]+\.[a-zA-Z]{2,}|(?<!\d)1[3-9]\d{9}(?!\d)|"
    r"(?<![0-9A-Za-z])[1-9]\d{16}[0-9Xx](?![0-9A-Za-z])|"
    r"\b(?:age|gender|sex|male|female|marital status|date of birth|ethnicity|religion|"
    r"nationality|citizenship|disability status|health condition|passport number)\b",
    re.IGNORECASE,
)
_CONTACT_MASK = ResumeContactMask([])


def is_private_condition_text(value: str) -> bool:
    return bool(
        _PROTECTED.search(unicodedata.normalize("NFKC", value))
        or _CONTACT_MASK.text(value) != value
    )


TALENT_TARGETS = {
    "education": "教育经历 · 已取得学历",
    "education_mode": "教育经历 · 学习或招生方式",
    "school_tier": "教育经历 · 院校目录属性",
    "current_location": "基本信息 · 已核对行政区划的当前居住地",
    "major": "教育经历 · 专业",
    "work_years": "人才画像 · 累计工作月数",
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
    "function": "工作或项目经历 · 本人职能",
    "responsibility_scope": "工作或项目经历 · 本人负责范围",
    "experience": "任职经历 · 相关经历",
    "project": "项目经历 · 本人参与的项目",
    "achievement": "工作或项目经历 · 本人成果",
    "work_city": "同组求职意向 · 期望城市",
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
    "function",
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
FUNCTION_PATTERNS = {
    "监管转办投诉处理": re.compile(
        r"(?:承接|受理|处理|办理|负责).{0,12}监管.{0,8}(?:投诉|客诉)|监管.{0,8}(?:投诉|客诉).{0,12}(?:处理|受理|办结)"
    ),
    "客户投诉处理": re.compile(
        r"(?:处理|受理|承接|负责|跟进).{0,16}(?:客户投诉|客户.{0,4}投诉|客诉)|(?:客户投诉|客诉).{0,10}(?:处理|闭环|化解)"
    ),
}


def normalized_label(value):
    return re.sub(r"\s+", "", unicodedata.normalize("NFKC", value).casefold())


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
    r"(?:必须(?:具备|取得)?|需(?:具备|取得)?|须(?:具备|取得)?|具备|取得)?\s*"
    r"(高中|中专|职高|大专|专科|本科|硕士|博士)"
    r"(?:研究生)?\s*(?:学历)?\s*(?:及以上|以上|及以上学历|以上学历)?"
)
_DURATION_GATE = re.compile(
    r"(?P<prefix>至少|最低|不少于|不低于|至多|最高|不超过)?\s*"
    r"(?P<lower>\d{1,2}(?:\.\d{1,2})?)\s*"
    r"(?:[-~–—至到]\s*(?P<upper>\d{1,2}(?:\.\d{1,2})?)\s*)?"
    r"(?P<unit>年|个月|月)\s*(?P<suffix>及以上|以上|\+|及以下|以下)?"
    r"(?:的)?\s*(?:累计|总)?(?:工作经验|工作年限|工作经历|工龄)?"
)
_SOFT_WORK_MAX = re.compile(
    r"(?:上限(?:可放宽|可协商|仅供参考)|(?:超出|超过)(?:该范围|上述年限|上限)?(?:也|亦)?(?:可考虑|可接受)|"
    r"优先(?:考虑)?|为佳)\s*\)?\s*$"
)


def original_threshold(kind, quote):
    quote = unicodedata.normalize("NFKC", quote).strip().rstrip("。.")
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
            r"^(?:最低)?(?:累计)?(?:工作经验|工作年限|工龄)(?:要求)?\s*[:\t]?\s*",
            quote,
        )
        if labeled or re.search("工作经验|工作年限|工作经历|工龄", quote):
            value = quote[labeled.end() :] if labeled else quote
            value = re.sub(r"^(?:具备|拥有|有|须有|需有|必须有)\s*", "", value)
            if duration := _DURATION_GATE.fullmatch(value):
                lower = Decimal(duration["lower"])
                upper = Decimal(duration["upper"]) if duration["upper"] else None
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


def condition_metadata(row, *, honor_registered_uses=True):
    kind = row["kind"]
    rule = row.get("rule")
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
    reason = comparable_problem(row)
    if reason:
        return {"use": "review", "talent_target": target, "review_reason": reason}
    tier = canonical_portrait_tier(row["tier"])
    if kind in OPPORTUNITY_FIELDS or kind == "work_schedule":
        use = "opportunity"
    elif tier == "hard" and row.get("basis") == "explicit":
        use = "qualification"
    elif tier == "preferred":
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
            "review_reason": "该比较面保留原要求及证据，交由人工核验。",
        }
    return {"use": use, "talent_target": target, "review_reason": None}


def comparable_problem(row):
    kind, label = row["kind"], row["label"]
    if education_allowance(row):
        return "学历认可说明，不参与筛选或排序。"
    if kind == "candidate_stage":
        return "招录阶段声明缺少可用于自动筛选的人才证据。"
    if kind == "risk":
        return "结合人才画像的风险提示及原始证据进行人工核验。"
    if kind == "work_schedule":
        return (
            None
            if work_pattern_values(row)
            else "岗位班次或出差安排缺少可核对的明确条件。"
        )
    if kind not in TALENT_TARGETS:
        return "缺少可对照的人才字段。"
    if row.get("rule"):
        return None
    if kind == "work_years" and row.get("unit") not in {"year", "month"}:
        return "请填写可比对的累计工作年限。"
    if kind == "current_location" and not row.get("concept_code"):
        return "请为当前居住地选择唯一的行政区划。"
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
        return "请将并列或可替代要求校准为条件组。"
    return None


def _derive_function(row):
    label = row["label"]
    for name, pattern in FUNCTION_PATTERNS.items():
        if pattern.search(label) and not _NON_REQUIREMENT.search(label):
            return row | {"label": name, "basis": "inferred", "concept_code": None}
    if len(label) <= 32 and not _VERBATIM_DUTY.search(label):
        return row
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
                return "preferred", row["label"]
    return None


def project_conditions(rows, *, work_city=None, work_city_code=None):
    """Project legacy and newly extracted rows into the same usable vocabulary."""
    distinct = {}
    for original in rows:
        row = dict(original)
        # Historical tiers and dimensions are normalized from the condition type.
        row["tier"] = canonical_portrait_tier(row["tier"])
        row["dimension"] = PORTRAIT_KIND_DIMENSIONS[row["kind"]]
        if (
            not row["label"]
            or not row["label"].strip()
            or is_private_condition_text(row["label"])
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
        if row.get("adjustment") is None:
            if row["kind"] == "candidate_stage" and (label := _declared_stage(row)):
                row.update(tier="hard", basis="explicit", label=label)
            elif (
                row["tier"] in {"hard", "tag"}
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
            if row["kind"] == "function" and not row.get("rule"):
                row = _derive_function(row)
                if row is None:
                    continue
            elif row["kind"] == "company" and all(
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
    return list(distinct.values())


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
        if proof.get("source_table") in {"job_work_time", "job_work_schedule"} and proof.get("field") in {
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
        kind in {"industry", "role", "skill", "tool", "method"}
        and unit == "year"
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
