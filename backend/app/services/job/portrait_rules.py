"""Map grounded job conditions to facts used by talent matching."""

import json
import re
import unicodedata
from datetime import date
from decimal import Decimal

from app.schemas.job_portrait import JobPortraitTerm

TALENT_TARGETS = {
    "education": "教育经历 · 已取得学历",
    "education_mode": "教育经历 · 学习或招生方式",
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
}
OPPORTUNITY_FIELDS = {
    "work_city": ("work_city_code",),
    "work_mode": ("work_mode",),
    "employment_type": ("employment_type",),
    "availability": ("expected_start_date",),
    "salary": ("salary_min", "salary_max", "salary_currency", "salary_period"),
}
QUALIFICATION_TIERS = {"hard", "required"}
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
TERM_FIELDS = tuple(JobPortraitTerm.model_fields)
_LEVELS = {1: "高中", 2: "大专", 3: "本科", 4: "硕士", 5: "博士"}
_DEGREE_NAMES = {name: level for level, name in _LEVELS.items()} | {
    "中专": 1,
    "职高": 1,
    "专科": 2,
}
_RAW_DEGREE = re.compile(
    r"^(?:最低)?学历(?:要求)?\s*[:\t]\s*(.+?)\s*(?:及以上|以上)?[。.]?$"
)
_RAW_DURATION = re.compile(
    r"^(?:最低)?(?:工作年限|工作经验|工龄)\s*[:\t]\s*"
    r"(?P<lower>\d{1,2}(?:\.\d{1,2})?)\s*(?P<unit>年|个月|月)\s*(?:及以上|以上|\+)[。.]?$"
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


def term_data(row):
    return {key: row.get(key) for key in TERM_FIELDS}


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


def original_threshold(kind, quote):
    quote = unicodedata.normalize("NFKC", quote).strip()
    if kind == "education" and (degree := _RAW_DEGREE.fullmatch(quote)):
        levels = {
            _DEGREE_NAMES.get(name.strip())
            for name in re.split(r"[/、]|或(?:者)?", degree[1])
        }
        if len(levels) == 1 and None not in levels:
            return {"min_value": levels.pop(), "max_value": None, "unit": "degree"}
    if kind == "work_years" and (duration := _RAW_DURATION.fullmatch(quote)):
        return {
            "min_value": Decimal(duration["lower"]),
            "max_value": None,
            "unit": "year" if duration["unit"] == "年" else "month",
        }
    return None


def _number(value):
    return format(Decimal(str(value)).normalize(), "f")


def condition_metadata(row):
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
    tier = row["tier"]
    if kind in OPPORTUNITY_FIELDS:
        use = "opportunity"
    elif tier in QUALIFICATION_TIERS:
        use = "qualification"
    elif tier in {"preferred", "bonus"}:
        use = "ranking"
    else:
        use = "recall"
    return {"use": use, "talent_target": target, "review_reason": None}


def comparable_problem(row):
    kind, label = row["kind"], row["label"]
    if kind == "candidate_stage":
        return "招聘阶段与工龄例外需核对。"
    if kind == "work_schedule":
        return "人才画像缺少结构化班制意向。"
    if kind not in TALENT_TARGETS:
        return "缺少可对照的人才字段。"
    if row.get("rule"):
        return None
    if kind == "work_years" and row.get("unit") not in {"year", "month"}:
        return "请填写可比对的累计工作年限。"
    if kind == "salary" and not _salary_unit(row.get("unit"))[1]:
        return "缺少可比的计薪周期。"
    if kind in OPPORTUNITY_FIELDS and not any(
        value is not None for value in opportunity_values(row)
    ):
        return "请校准为可与求职意向对照的条件值。"
    if kind == "education" and row.get("unit") != "degree" and _COMPOUND.search(label):
        return "请明确可接受的学历选项。"
    if kind in OPPORTUNITY_FIELDS or row.get("unit") in {"year", "month", "degree"}:
        return None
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


def project_conditions(rows, *, work_city=None, work_city_code=None):
    """Project legacy and newly extracted rows into the same usable vocabulary."""
    distinct = {}
    for original in rows:
        row = dict(original)
        if not row["label"] or not row["label"].strip():
            continue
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
        if row.get("adjustment") is None and row["tier"] == "requirement":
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
            json.dumps(row.get("rule"), sort_keys=True, default=str),
        )
        previous = distinct.get(key)
        if previous is None:
            distinct[key] = row
        else:
            rank = {
                "hard": 0,
                "required": 1,
                "preferred": 2,
                "bonus": 3,
                "requirement": 4,
            }
            winner = min(
                (previous, row),
                key=lambda item: (not bool(item.get("adjustment")), rank[item["tier"]]),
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
        kind == "industry" and unit == "year" and lower is not None and upper is None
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
