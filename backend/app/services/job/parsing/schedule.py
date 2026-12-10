"""Resolve fixed working hours from explicit times and schedule prose."""

import re
from datetime import time
from unicodedata import normalize

from .evidence import ParseState
from .observations import SCHEDULE_FIELDS
from .values import normalize_numerals

_MORNING = r"早上|早晨|上午|清晨|凌晨|早|朝"
_AFTERNOON = r"下午|晚上|晚间|傍晚|夜间|中午|晚"
_DAY_PART = rf"{_MORNING}|{_AFTERNOON}"
_HOUR_AND_MINUTE = r"[0-9]{1,2}(?:\s*:\s*[0-9]{2}|\s*点(?:\s*(?:半|[0-9]{1,2}\s*分))?)?"
_WORK_CLOCK = rf"(?:(?:{_DAY_PART})\s*)?{_HOUR_AND_MINUTE}"
_CLOCK_LEFT = r"(?<![0-9])(?<![0-9][.:])"
_CLOCK_RIGHT = (
    r"(?![0-9]|\.[0-9]|\s*:\s*[0-9]|"
    r"\s*(?:点|小时|分钟|[hH]\b|天|周(?![0-9日天末休])|月(?![休薪])|年|元))"
)
_CLOCK_GAP = r"\s*(?:[,;、]\s*)?"
_NEXT_DAY = r"次日|翌日|第2天"
_NEXT_DAY_CLOCK = rf"(?:(?P<next_day>{_NEXT_DAY})\s*)?"
_CLOCK_RANGE = r"[-‐‑–—−~]+|至|到"
_WORK_INTERVALS = (
    re.compile(
        rf"{_CLOCK_LEFT}(?P<start>{_WORK_CLOCK})"
        rf"\s*(?:{_CLOCK_RANGE})\s*{_NEXT_DAY_CLOCK}"
        rf"(?P<end>{_WORK_CLOCK}){_CLOCK_RIGHT}"
    ),
    re.compile(
        rf"(?P<start>(?:{_MORNING})\s*{_HOUR_AND_MINUTE}){_CLOCK_GAP}"
        rf"(?P<end>(?:{_AFTERNOON})\s*{_HOUR_AND_MINUTE}){_CLOCK_RIGHT}"
    ),
    re.compile(
        rf"上班(?:时间)?\s*:?\s*(?P<start>{_WORK_CLOCK}){_CLOCK_GAP}"
        rf"下班(?:时间)?\s*:?\s*{_NEXT_DAY_CLOCK}"
        rf"(?P<end>{_WORK_CLOCK}){_CLOCK_RIGHT}"
    ),
    re.compile(
        rf"{_CLOCK_LEFT}(?P<start>{_WORK_CLOCK})\s*上班{_CLOCK_GAP}"
        rf"{_NEXT_DAY_CLOCK}(?P<end>{_WORK_CLOCK})\s*下班"
    ),
)
_WORK_CLOCK_PARTS = re.compile(
    rf"(?P<part>{_DAY_PART})?\s*(?P<hour>[0-9]{{1,2}})"
    r"(?:\s*:\s*(?P<minute>[0-9]{2})|"
    r"\s*点(?:\s*(?:(?P<half>半)|(?P<spoken_minute>[0-9]{1,2})\s*分))?)?"
)
_SHIFT_NAME = r"[早中白日晚夜]班"
_NEGATED_SHIFT = re.compile(
    rf"(?:不(?:用|需(?:要)?)?|无(?:需|须)?|没有)\s*"
    rf"(?:轮班|倒班|轮换|轮值|换班|排班|{_SHIFT_NAME})"
)
_VARIABLE_SCHEDULE = re.compile(
    r"轮班|倒班|轮换|轮值|换班|[0-9]\s*班\s*倒|"
    r"[早中晚白夜]{2,3}\s*(?:[0-9]\s*)?班|排班(?!\s*(?:轮休|休))|"
    r"弹性|灵活(?:上下班|上班|下班|打卡)|不定时(?!\s*(?:工作制|工时制|加班))|"
    r"(?:时间|上班|下班)\s*(?:不固定|不明确|不确定|待定|视情况)|随(?:业务|项目|医院)|"
    rf"或(?:者)?\s*(?:(?:{_DAY_PART})\s*[0-9]|[0-9]{{1,2}}(?::[0-9]{{2}}|点))"
)
_APPROXIMATE_START = re.compile(r"(?:约|大概|参考(?:时间|时段)?)\s*[:(]?\s*$")
_UNCERTAIN_END = re.compile(
    rf"\s*(?:左右|前后|之间|(?:{_CLOCK_RANGE}|/)\s*{_WORK_CLOCK}{_CLOCK_RIGHT}|"
    rf"(?:{_DAY_PART})\s*{_HOUR_AND_MINUTE}|"
    rf"(?:[,;、]\s*)?下班(?:时间)?\s*:?\s*{_WORK_CLOCK})"
)
_WEEKDAY_PREFIX = re.compile(r"(?:周|星期|礼拜)\s*$")
_BREAK_LABEL = r"午休|工间休息|休息(?:时间|时段)?|午餐(?:时间)?|用餐(?:时间)?"
_NON_WORK_PREFIX = re.compile(
    rf"(?:{_BREAK_LABEL}|营业时间|培训时间|面试时间|直播时间)\s*[:(]?\s*$"
)
_BREAK_SUFFIX = re.compile(
    rf"\s*(?:\(\s*(?:{_BREAK_LABEL})\s*\)|"
    rf"(?:{_BREAK_LABEL})(?=\s*(?:[,;、。)]|$)))"
)


def _work_clock(value: str) -> time | None:
    match = _WORK_CLOCK_PARTS.fullmatch(value)
    if match is None:
        return None
    hour = int(match["hour"])
    minute = (
        30 if match["half"] else int(match["minute"] or match["spoken_minute"] or 0)
    )
    part = match["part"]
    if hour == 12 and part in {"凌晨", "晚上", "晚间", "夜间", "晚"}:
        hour = 0
    elif part == "中午" and hour == 1:
        hour = 13
    elif (
        part not in (None, "中午") and re.fullmatch(_AFTERNOON, part) and 0 < hour < 12
    ):
        hour += 12
    if part and re.fullmatch(_MORNING, part) and hour > 12:
        return None
    return time(hour, minute) if hour < 24 and minute < 60 else None


def _fixed_work_interval(match: re.Match[str]) -> tuple[time, time] | None:
    start = _work_clock(match["start"])
    midnight = re.fullmatch(r"24(?:\s*:\s*00|\s*点)?", match["end"]) is not None
    end = time(0) if midnight else _work_clock(match["end"])
    if start is None or end is None:
        return None
    next_day = midnight or bool(match.groupdict().get("next_day"))
    if (
        not next_day
        and max(start.hour, end.hour) < 13
        and match["start"].isdigit()
        and match["end"].isdigit()
    ):
        return None  # Bare hours like 9-6 do not establish morning and evening.
    overnight = end < start and (end.hour == 0 or (start.hour >= 13 and end.hour < 12))
    if end <= start and not next_day and not overnight:
        return None
    return start, end


def work_schedule_times(
    description: str | None, start: time | None = None, end: time | None = None
) -> tuple[time | None, time | None]:
    """Show one fixed interval and fill gaps only when the saved times agree."""
    if not description:
        return start, end
    text = normalize_numerals(normalize("NFKC", description)).replace("点零", "点0")
    shift_text = _NEGATED_SHIFT.sub("", text)
    shifts = set(re.findall(_SHIFT_NAME, shift_text))
    if _VARIABLE_SCHEDULE.search(shift_text) or len(shifts) > 1:
        return None, None
    intervals = set()
    for pattern in _WORK_INTERVALS:
        for match in pattern.finditer(text):
            prefix = text[max(0, match.start() - 24) : match.start()]
            if _NON_WORK_PREFIX.search(prefix) or _BREAK_SUFFIX.match(
                text, match.end()
            ):
                continue
            if match["start"].isdigit() and _WEEKDAY_PREFIX.search(prefix):
                continue
            if _APPROXIMATE_START.search(prefix) or _UNCERTAIN_END.match(
                text, match.end()
            ):
                return None, None
            intervals.add(_fixed_work_interval(match))
    if len(intervals) > 1:
        return None, None
    if not intervals or (interval := intervals.pop()) is None:
        return start, end
    inferred_start, inferred_end = interval
    if (start is not None and start != inferred_start) or (
        end is not None and end != inferred_end
    ):
        return start, end
    return start or inferred_start, end or inferred_end


def add_work_schedule(state: ParseState) -> None:
    schedule = {}
    for field_name in SCHEDULE_FIELDS:
        state.set_text(field_name, state.collect(field_name), 16000, schedule)
    for field_name in ("start_time", "end_time"):
        if item := state.collect(field_name):
            clock = normalize_numerals(normalize("NFKC", item.value))
            if field_name == "end_time":
                clock = re.sub(rf"^(?:{_NEXT_DAY})\s*", "", clock)
            if value := _work_clock(clock):
                schedule[field_name] = value
            else:
                state.review(field_name)
    work_times = work_schedule_times(
        schedule.get("schedule_text"),
        schedule.get("start_time"),
        schedule.get("end_time"),
    )
    for field_name, value in zip(("start_time", "end_time"), work_times, strict=True):
        if value is not None:
            schedule.setdefault(field_name, value)
            if field_name not in state.evidence and "schedule_text" in state.evidence:
                state.evidence[field_name] = state.evidence["schedule_text"]
    if schedule:
        state.details["job_work_time"] = [schedule]
