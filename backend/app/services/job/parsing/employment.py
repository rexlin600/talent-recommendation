"""Parse compensation, benefits and the terms of each employment stage."""

import re
from decimal import Decimal
from unicodedata import normalize

from app.common.enums.job_enums import (
    Acceptance,
    CompensationItem,
    DurationUnit,
    EmploymentStage,
    PayPolicy,
)

from .evidence import ParseState
from .values import (
    UNRESTRICTED,
    archive_text,
    compact_text,
    enum_value,
    normalize_numerals,
    scaled_number,
)

_SALARY_NOTES = {"面议", "待定", "保密", "negotiable", "面谈"}
_RANGE = r"[-~～—–至到]"
_NUMBER = r"[0-9]{1,12}(?:\.[0-9]{1,4})?"
_MONEY = rf"({_NUMBER})([k千w万元]?)"
_SALARY_PERIODS = {
    1: ("月", "个月", "月薪", "每月", "按月", "month", "monthly"),
    2: ("年", "年薪", "每年", "按年", "year", "yearly", "annual"),
    3: ("日", "天", "日薪", "每天", "按日", "day", "daily"),
    4: ("小时", "时", "时薪", "每小时", "按小时", "hour", "hourly"),
}
_CURRENCY_MARKERS = {
    "人民币": "CNY",
    "cny": "CNY",
    "美元": "USD",
    "usd": "USD",
    "港币": "HKD",
    "港元": "HKD",
    "hkd": "HKD",
    "欧元": "EUR",
    "eur": "EUR",
    "英镑": "GBP",
    "gbp": "GBP",
}
ACCEPTANCE_LABELS = {
    Acceptance.NO: ("0", "否", "不接受", "不接收", "不招", "不允许", "no", "false"),
    Acceptance.YES: ("1", "是", "接受", "接收", "允许", "可接受", "yes", "true"),
    Acceptance.UNRESTRICTED: ("2", "不限", "无要求", "不限制", "any"),
}


_COMPENSATION = {
    CompensationItem.BASE_PAY: ("底薪", "基本工资"),
    CompensationItem.PERFORMANCE_PAY: ("绩效", "绩效工资", "绩效奖"),
    CompensationItem.COMMISSION: ("提成", "销售提成"),
    CompensationItem.ATTENDANCE_PAY: ("全勤", "全勤奖"),
    CompensationItem.BONUS: ("奖金", "年终奖", "季度奖"),
    CompensationItem.SOCIAL_INSURANCE: ("社保", "五险"),
    CompensationItem.HOUSING_FUND: ("公积金", "住房公积金"),
    CompensationItem.MEALS: ("餐食", "餐补", "工作餐", "包吃", "提供餐食"),
    CompensationItem.ACCOMMODATION: ("住宿", "包住", "提供住宿"),
    CompensationItem.PAID_LEAVE: ("带薪休假", "带薪年假"),
    CompensationItem.TRANSPORT: ("交通", "交通补贴", "班车"),
    CompensationItem.SUPPLEMENTAL_INSURANCE: ("补充保险", "商业保险", "补充医疗保险"),
}
_STAGE_TYPES = {
    "probation": EmploymentStage.PROBATION,
    "trial": EmploymentStage.TRIAL,
    "training": EmploymentStage.TRAINING,
}
_DURATION_UNITS = {
    "小时": DurationUnit.HOUR,
    "天": DurationUnit.DAY,
    "日": DurationUnit.DAY,
    "周": DurationUnit.WEEK,
    "星期": DurationUnit.WEEK,
    "个月": DurationUnit.MONTH,
    "月": DurationUnit.MONTH,
}


_BENEFIT_SPLIT = re.compile(r"[、，；;。\n]+|(?<!\d),|,(?!\d)")


def _money(value: str, unit: str) -> Decimal | None:
    factor = {"": 1, "元": 1, "k": 1000, "千": 1000, "w": 10000, "万": 10000}[unit]
    return scaled_number(str(Decimal(value) * factor), "9999999999.99", ".01")


def _salary(value: str, label: str) -> tuple[dict, bool]:
    text = compact_text(value)
    if text in _SALARY_NOTES:
        return {"salary_notes": value}, False
    period = enum_value(label, _SALARY_PERIODS)
    for code, names in _SALARY_PERIODS.items():
        for name in names:
            if len(name) >= 2 and text.startswith(name):
                period, text = code, text[len(name) :]
                break
    currency = None
    for marker, code in _CURRENCY_MARKERS.items():
        if marker in text:
            if currency and currency != code:
                return {"salary_notes": value}, True
            currency = code
            text = text.replace(marker, "")
    if "¥" in text or re.search(r"(?<!欧)元", text):
        if currency not in (None, "CNY"):
            return {"salary_notes": value}, True
        currency = "CNY"
        text = text.replace("¥", "")
        text = re.sub(r"([k千w万])元", r"\1", text)
    if period_hint := re.search(
        r"(?:/|每|按)(个月|小时|月|年|日|天|时|month|year|day|hour)(?=$|[,x×*·])", text
    ):
        suffix_period = enum_value(period_hint[1], _SALARY_PERIODS)
        if period and period != suffix_period:
            return {"salary_notes": value}, True
        period = suffix_period
        text = text[: period_hint.start()] + text[period_hint.end() :]
    text = re.sub(r"(?:[x×*·]|[,，])\d{1,2}(?:薪|个月|月)$", "", text)
    text = re.sub(r"(?<=\d),(?=\d{3}(?:\D|$))", "", text)
    match = re.fullmatch(
        rf"(?:不低于|至少|起薪)?{_MONEY}(?:{_RANGE}{_MONEY})?(以上|以下|起|\+)?", text
    )
    if not match:
        return {"salary_notes": value}, True
    left, left_unit, right, right_unit, bound = match.groups()
    if right and not left_unit and right_unit and Decimal(left) < 1000:
        left_unit = right_unit
    if right and not right_unit and left_unit and Decimal(right) < 1000:
        right_unit = left_unit
    low = _money(left, left_unit)
    high = _money(right, right_unit) if right else None
    if low is None or right and (high is None or high < low or bound):
        return {"salary_notes": value}, True
    if bound == "以下":
        low, high = None, low
    elif not right and not bound and not text.startswith(("不低于", "至少", "起薪")):
        high = low
    fields = {"salary_notes": value}
    if low is not None:
        fields["salary_min"] = low
    if high is not None:
        fields["salary_max"] = high
    if currency:
        fields["salary_currency"] = currency
    if period:
        fields["salary_period"] = period
    return fields, currency is None or period is None


def _stage(value: str, code: EmploymentStage) -> tuple[dict | None, bool]:
    text = compact_text(value)
    if text in UNRESTRICTED | {"无试用期", "无试岗", "无需培训", "不试岗"}:
        return None, False
    row = {"stage_type": int(code)}
    if notes := archive_text(value):
        row["notes"] = notes
    duration_text = normalize_numerals(text)
    durations = set(
        re.findall(
            rf"(?<![0-9.])({_NUMBER})(小时|个月|星期|周|天|日|月)", duration_text
        )
    )
    duration_valid = False
    if len(durations) == 1:
        amount, unit = next(iter(durations))
        duration_value = scaled_number(amount, "9999.99", ".01")
        if duration_value and not re.search(
            rf"\d(?:小时|个月|周|天|月)?{_RANGE}\d", duration_text
        ):
            row["duration_value"] = duration_value
            row["duration_unit"] = int(_DURATION_UNITS[unit])
            duration_valid = True
    if re.search(r"同正式薪资|按正式薪资|转正同薪", text):
        row["pay_policy"] = int(PayPolicy.REGULAR_PAY)
    elif re.search(r"无薪|不发工资|不支付工资", text):
        row["pay_policy"] = int(PayPolicy.UNPAID)
    elif re.search(r"有薪|带薪", text):
        row["pay_policy"] = int(PayPolicy.PAID)
    if code == EmploymentStage.TRAINING and "脱产" in text:
        row["off_job_training"] = int("不脱产" not in text and "非脱产" not in text)
    return row, bool(durations and not duration_valid)


def _form_stage(
    state: ParseState, field_name: str, code: EmploymentStage
) -> dict | None:
    fields = {
        name: item.value
        for name in (
            "enabled",
            "duration",
            "pay",
            "pay_description",
            "assessment",
            "off_job",
            "pay_on_departure",
            "notes",
        )
        if (item := state.collect(f"form_{field_name}_{name}"))
    }
    if not fields or fields.get("enabled") in {"关", "否", "关闭", "不启用", "0"}:
        return None
    row = {"stage_type": int(code)}
    notes = [fields["notes"]] if "notes" in fields else []
    if value := fields.get("duration"):
        duration = re.fullmatch(
            rf"({_NUMBER})({'|'.join(_DURATION_UNITS)})", compact_text(value)
        )
        amount = scaled_number(duration[1], "9999.99", ".01") if duration else None
        if amount:
            row["duration_value"] = amount
            row["duration_unit"] = int(_DURATION_UNITS[duration[2]])
        else:
            notes.append(f"时长：{value}")
            state.review(
                f"form_{field_name}_duration", "时长未能归为单一数值，请核对原文。"
            )
    if value := fields.get("pay"):
        pay, _ = _stage(value, code)
        if pay and "pay_policy" in pay:
            row["pay_policy"] = pay["pay_policy"]
        elif code == EmploymentStage.TRIAL and value in {"有", "无"}:
            row["pay_policy"] = int(
                PayPolicy.PAID if value == "有" else PayPolicy.UNPAID
            )
    description = "；".join(
        fields[key] for key in ("pay", "pay_description") if key in fields
    )
    if text := archive_text(description, 500):
        row["pay_description"] = text
    if text := archive_text(fields.get("assessment", "")):
        row["assessment_text"] = text
    if (value := fields.get("off_job")) and (
        flag := enum_value(value, ACCEPTANCE_LABELS)
    ) in (0, 1):
        row["off_job_training"] = flag
    if value := fields.get("pay_on_departure"):
        notes.append(f"离职是否算薪：{value}")
    if text := archive_text("；".join(notes)):
        row["notes"] = text
    return row


def _benefit_tags(value: str) -> list[str]:
    tags = []
    names = sorted(
        ((alias, labels[0]) for labels in _COMPENSATION.values() for alias in labels),
        key=lambda pair: -len(pair[0]),
    )
    for part in _BENEFIT_SPLIT.split(archive_text(value)):
        token = normalize("NFKC", part).strip()
        if not token:
            continue
        if compact_text(token) in {"五险一金", "社保及公积金", "社保和公积金"}:
            tags.extend(("社保/提供", "公积金/提供"))
            continue
        exact = next((pair for pair in names if token.startswith(pair[0])), None)
        if exact:
            alias, name = exact
            detail = token[len(alias) :].strip(" :/()") or "提供"
            if match := re.fullmatch(r"([0-9]+(?:\.[0-9]+)?)\s*元", detail):
                detail = match[1]
            tags.append(f"{name}/{detail}"[:500])
        elif token.startswith("按件提成"):
            tags.append(f"提成/{token}"[:500])
        elif name_detail := re.fullmatch(r"([^/:]{1,40})\s*[/ :]\s*(.+)", token):
            name, detail = (piece.strip() for piece in name_detail.groups())
            tags.append(f"{name}/{detail}"[:500])
        else:
            tags.append(f"其他福利/{token}"[:500])
    return tags


def add_compensation(state: ParseState) -> None:
    if item := state.collect("salary"):
        values, ambiguous = _salary(item.value, item.label)
        for key, value in values.items():
            if key == "salary_notes":
                notes = archive_text(value)
                if notes and not state.profile.get(key):
                    state.record_profile(key, notes, item)
            else:
                state.record_profile(key, value, item)
        if ambiguous:
            state.review("salary", "薪资的金额、币种或计薪周期需要核对。")
    if (item := state.collect("other_benefit_notes")) and (
        text := archive_text(item.value)
    ):
        notes = "\n".join(filter(None, (state.profile.get("benefit_notes"), text)))
        state.record_profile("benefit_notes", archive_text(notes), item)
    for key in ("salary_min", "salary_max", "salary_period", "salary_currency"):
        if not (item := state.collect(key)):
            continue
        text = compact_text(item.value)
        value = None
        if key == "salary_period":
            value = enum_value(item.value, _SALARY_PERIODS)
            if value is None and text in ("1", "2", "3", "4"):
                value = int(text)
        elif key == "salary_currency":
            value = _CURRENCY_MARKERS.get(text)
            if value is None and re.fullmatch(r"[a-z]{3}", text):
                value = text.upper()
        elif money := re.fullmatch(_MONEY, text):
            value = _money(*money.groups())
        if value is None:
            state.review(key)
        elif key in state.profile and state.profile[key] != value:
            state.profile.pop(key, None)
            state.confidence.pop(key, None)
            state.review(key, "单独标注的值与原文区间不一致，请核对。")
        else:
            state.record_profile(key, value, item)

    if (
        "salary_min" in state.profile
        and "salary_max" in state.profile
        and state.profile["salary_min"] > state.profile["salary_max"]
    ):
        for key in ("salary_min", "salary_max"):
            state.profile.pop(key)
            state.confidence.pop(key)
        state.review("salary_min", "区间下限大于上限，请核对。")


def add_benefits(state: ParseState) -> None:
    benefits = []
    for key in ("compensation", "benefit_notes", "other_benefit_notes"):
        if item := state.collect(key):
            benefits.extend(_benefit_tags(item.value))
            state.evidence.setdefault("benefits", []).extend(state.evidence[key])
    if benefits:
        state.profile["benefits"] = list(dict.fromkeys(benefits))[:100]
        state.confidence["benefits"] = 1.0


def add_employment_stages(state: ParseState) -> None:
    stage_rows = []
    if (item := state.collect("employment_summary")) and (
        text := archive_text(item.value)
    ):
        stage_rows.append({"stage_type": 0, "summary_text": text})
    for field_name, code in _STAGE_TYPES.items():
        if item := state.collect(field_name):
            row, ambiguous = _stage(item.value, code)
            if row:
                stage_rows.append(row)
            if ambiguous:
                state.review(field_name, "时长未能归为单一数值，请核对原文。")
        elif row := _form_stage(state, field_name, code):
            stage_rows.append(row)
    if stage_rows:
        state.details["job_plan"] = stage_rows
