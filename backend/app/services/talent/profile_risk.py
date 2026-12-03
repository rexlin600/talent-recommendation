"""Assess dated career evidence only after the base dimensions have been built."""

import calendar
import re
from collections import defaultdict
from dataclasses import dataclass
from datetime import date
from itertools import combinations, pairwise
from unicodedata import normalize

from app.common.util.project_industry_context import (
    career_industry_contexts,
    work_industry_contexts,
)
from app.common.util.resume_contact_mask import ResumeContactMask
from app.services.talent.profile_dimensions import PROJECT, WORK, experience_period

RULE_VERSION = "career-risk-1"
_MASK = ResumeContactMask([])
_EMPLOYMENT = {1: "全职", 2: "兼职", 3: "实习", 4: "外包或派遣", 5: "自由职业"}


def date_bounds(value, precision):
    if not value or precision not in (1, 2, 3):
        return None
    day = date.fromisoformat(str(value))
    if precision == 1:
        return date(day.year, 1, 1), date(day.year, 12, 31)
    if precision == 2:
        return day.replace(day=1), day.replace(
            day=calendar.monthrange(day.year, day.month)[1]
        )
    return day, day


def _month(day):
    return day.year * 12 + day.month - 1


def _month_label(index):
    year, month = divmod(index, 12)
    return f"{year:04}-{month + 1:02}"


def _name(value):
    return normalize("NFKC", str(value or "")).strip().casefold()


def _evidence(table, row, text):
    return {
        "source_type": table,
        "source_resume_id": row["resume_id"],
        "source_record_id": row["id"],
        "snippet": _MASK.text(str(text))[:500],
    }


def _item(code, title, detail, refs):
    unique = {}
    for ref in refs:
        unique[
            ref["source_type"],
            ref["source_resume_id"],
            ref["source_record_id"],
            ref["snippet"],
        ] = ref
    return {
        "code": code,
        "title": _MASK.text(title),
        "detail": _MASK.text(detail),
        "evidence": list(unique.values()),
    }


@dataclass
class Period:
    row: dict
    table: str
    employer: str
    start: tuple | None
    end: tuple | None

    @property
    def label(self):
        return (
            self.row.get("project_name")
            or self.row.get("company_name")
            or self.row.get("position_title")
            or "经历"
        )

    @property
    def source_key(self):
        return self.table, self.row["resume_id"], self.row["id"]

    @property
    def inverted(self):
        return bool(self.start and self.end and self.start[0] > self.end[1])

    @property
    def ref(self):
        parts = [
            self.label,
            self.row.get("position_title"),
            experience_period(self.row),
            _EMPLOYMENT.get(self.row.get("employment_type")),
        ]
        return _evidence(
            self.table, self.row, " · ".join(dict.fromkeys(filter(None, parts)))
        )


def _periods(frozen, assessed):
    knowledge = frozen.get("knowledge", {})
    for table in (WORK, PROJECT):
        for row in frozen["facts"].get(table, []):
            if row["resume_id"] != frozen["primary_resume_id"] and not row.get(
                "supplement_id"
            ):
                continue
            name = row.get("company_name")
            entity = row.get("company_id") or knowledge.get(
                "work_employer_ids", {}
            ).get(name)
            company = knowledge.get("company", {}).get(str(entity), {})
            employer = f"id:{entity}" if company else _name(name)
            end = date_bounds(row.get("end_date"), row.get("end_precision"))
            if (
                row.get("is_ongoing") == 1
                and not end
                and row["resume_id"] == frozen["primary_resume_id"]
            ):
                end = (assessed, assessed)
            yield Period(
                row,
                table,
                employer,
                date_bounds(row.get("start_date"), row.get("start_precision")),
                end,
            )


def _check(key, label, items, evaluated, basis, missing, context=()):
    return {
        "key": key,
        "label": label,
        "status": "triggered"
        if items
        else "not_triggered"
        if evaluated
        else "insufficient",
        "basis": basis if items or evaluated else missing,
        "items": items,
        "context_items": list(context),
    }


def _disjoint(a, b):
    return a and b and (a[1] < b[0] or b[1] < a[0])


def _conflicts(periods):
    items, disputed = [], set()
    groups = defaultdict(list)
    for p in periods:
        if p.inverted:
            disputed.add(p.source_key)
            items.append(
                _item(
                    "PERIOD_ORDER",
                    f"核对{p.label}的起止时间",
                    "按已披露日期精度，开始时间仍晚于结束时间。",
                    [p.ref],
                )
            )
        if p.table == WORK and p.employer:
            role = _name(
                p.row.get("position_concept_code")
                or p.row.get("position_title")
                or p.row.get("role_name")
            )
            if role:
                groups[p.employer, role].append(p)
    for group in groups.values():
        for a, b in combinations(group, 2):
            if a.row["resume_id"] == b.row["resume_id"] or a.inverted or b.inverted:
                continue
            if (
                a.row.get("employment_type")
                and b.row.get("employment_type")
                and a.row["employment_type"] != b.row["employment_type"]
            ):
                continue
            # One agreed boundary anchors the same appointment. The employer and
            # title alone could refer to two contracts or a later rehire.
            mismatch = None
            if a.end and a.end == b.end and _disjoint(a.start, b.start):
                mismatch = "入职"
            elif a.start and a.start == b.start and _disjoint(a.end, b.end):
                mismatch = "结束"
            if mismatch:
                disputed.update([a.source_key, b.source_key])
                items.append(
                    _item(
                        "APPOINTMENT_DATE_CONFLICT",
                        f"核对{a.label}同次任职的{mismatch}日期",
                        f"两份来源的雇主、岗位和另一日期边界一致，{mismatch}日期互不相容，请核对是否为不同合同或再次入职。",
                        [a.ref, b.ref],
                    )
                )
    evaluated = bool(periods) and all(p.start and p.end for p in periods)
    return disputed, _check(
        "date_conflict",
        "时间或经历冲突",
        items,
        evaluated,
        "对齐同次经历并按披露精度比较日期。",
        "部分经历缺少可比较的起止日期。",
    )


def _gap(work, disputed, assessed):
    # The largest plausible coverage gives the smallest defensible gaps.
    # An unknown boundary may cover the space up to its nearest known boundary.
    spans = []
    inverted_windows = []
    for p in work:
        if p.inverted:
            # Correcting a swapped period could put the appointment anywhere
            # between its recorded boundaries. It cannot justify either boundary
            # of a new gap, or conceal a separate gap decades later.
            inverted_windows.append((_month(p.end[0]), _month(p.start[1])))
            continue
        lo = p.start[0] if p.start else date.min
        hi = min(p.end[1], assessed) if p.end else assessed
        if lo <= hi:
            spans.append((_month(lo), _month(hi), p))
    spans.sort(key=lambda s: (s[0], s[1]))
    items, right, previous = [], None, None
    for lo, hi, p in spans:
        if (
            right is not None
            and lo - right - 1 >= 6
            and not any(a < lo and b > right for a, b in inverted_windows)
        ):
            count = lo - right - 1
            items.append(
                _item(
                    "EMPLOYMENT_GAP",
                    f"{_month_label(right + 1)} 至 {_month_label(lo - 1)} 缺任职记录",
                    f"两段任职之间有至少 {count} 个完整自然月未被已采纳任职覆盖。可核实同期安排。",
                    [previous.ref, p.ref],
                )
            )
        if right is None or hi > right:
            right, previous = hi, p
    evaluated = bool(work) and not any(
        p.source_key in disputed
        or not p.start
        or not p.end
        or p.row.get("start_precision") == 1
        or p.row.get("end_precision") == 1
        for p in work
    )
    return _check(
        "employment_gap",
        "履历空档",
        items,
        evaluated,
        "合并已采纳任职区间，检查相邻任职间连续至少 6 个完整自然月的空白。",
        "任职日期、精度或来源存在缺口，无法排除达到阈值的履历空白。",
    )


def _events(work, disputed, assessed):
    """Collapse duplicate and consecutive roles with the same employer into an appointment."""
    employers = defaultdict(list)
    for p in work:
        if p.employer and (p.start or p.end) and p.source_key not in disputed:
            employers[p.employer].append(p)
    events = []
    for roles in employers.values():
        # Unknown boundaries may join two accounts of one appointment. Keep
        # this broad deduplication interval separate from proven window overlap.
        roles.sort(key=lambda p: (p.start[0] if p.start else date.min, p.row["id"]))
        group, last, exact_end = [], None, False
        for p in roles:
            first_possible = p.start[0] if p.start else date.min
            last_possible = p.end[1] if p.end else assessed
            if group:
                later_month = _month(first_possible) > _month(last) + 1
                day_gap = (
                    exact_end
                    and p.row.get("start_precision") == 3
                    and (first_possible - last).days > 1
                )
                note = " ".join(
                    str(p.row.get(field) or "")
                    for field in ("responsibilities", "work_content", "position_title")
                )
                internal = re.search(
                    r"内部(?:晋升|调动|调岗|轮岗)|(?:公司内|内部)升任", note
                )
                if (later_month or day_gap) and not internal:
                    events.append(group)
                    group, last, exact_end = [], None, False
            group.append(p)
            if last is None or last_possible >= last:
                last = last_possible
                exact_end = bool(p.end and p.row.get("end_precision") == 3)
        if group:
            events.append(group)
    return events


def _presence_bounds(p):
    if p.start and p.end:
        latest_start = min(p.start[1], p.end[1])
        earliest_end = max(p.start[0], p.end[0])
    else:
        # A single documented start/end proves the person's presence at that
        # boundary. It does not prove coverage extending before or after it.
        earliest_end, latest_start = p.start or p.end
    return latest_start, earliest_end


def _window_bounds(p, assessed):
    latest_start, earliest_end = _presence_bounds(p)
    if latest_start > assessed:
        return None
    return _month(latest_start), _month(earliest_end)


def _move_item(groups, end, assessed, current):
    spans = [[_presence_bounds(p) for p in group] for group in groups]
    overlap = any(
        max(a, b) <= min(c, d, assessed)
        and _month(max(a, b)) <= end
        and _month(min(c, d)) >= end - 11
        for first, second in combinations(spans, 2)
        for a, c in first
        for b, d in second
    )
    labels, refs = [], []
    for group in groups:
        kinds = "、".join(
            dict.fromkeys(
                _EMPLOYMENT.get(p.row.get("employment_type"), "雇佣类型未披露")
                for p in group
            )
        )
        labels.append(f"{group[0].label}（{kinds}）")
        refs.extend(p.ref for p in group)
    description = (
        "有并行任职，交叠的工作不能计为一次跳转。"
        if overlap
        else "可核对任职衔接和合同，段数不等于外部雇主变更次数。"
    )
    prefix = "评估月窗口" if current else "历史窗口"
    return _item(
        "MULTIPLE_APPOINTMENTS",
        f"{prefix} · {_month_label(end - 11)} 至 {_month_label(end)} 有 {len(groups)} 段独立任职",
        "、".join(labels) + "。" + description,
        refs,
    )


def _moves(work, disputed, assessed):
    events = _events(work, disputed, assessed)
    # Each event enters or leaves a window at a dated boundary. Between
    # boundaries the same appointments remain in scope.
    as_of = _month(assessed)
    bounds = [
        [bound for p in group if (bound := _window_bounds(p, assessed))]
        for group in events
    ]

    def members(end):
        return [
            i
            for i, spans in enumerate(bounds)
            if any(lo <= end and hi >= end - 11 for lo, hi in spans)
        ]

    current = members(as_of)
    items = (
        [_move_item([events[i] for i in current], as_of, assessed, True)]
        if len(current) >= 2
        else []
    )
    ends = {as_of - 1}
    for spans in bounds:
        for lo, hi in spans:
            ends.update([lo, hi + 11])
    best, historic_end = [], None
    for end in sorted(e for e in ends if 12 <= e < as_of):
        matched = members(end)
        if matched != current and len(matched) >= max(2, len(best)):
            best, historic_end = matched, end
    if best:
        items.append(
            _move_item([events[i] for i in best], historic_end, assessed, False)
        )
    evaluated = bool(events) and all(
        p.employer
        and p.start
        and p.end
        and p.source_key not in disputed
        and p.row.get("start_precision") != 1
        and p.row.get("end_precision") != 1
        for p in work
    )
    return _check(
        "frequent_moves",
        "频繁跳槽提示",
        items,
        evaluated,
        "滚动 12 个自然月，列出评估月窗口及任职组合不同的历史代表窗口。独立任职达到 2 段即提示。",
        "缺少足以判定独立任职及窗口交集的雇主或日期。",
    )


def _industry_observations(p, frozen, entries):
    row, kb = p.row, frozen.get("knowledge", {})
    terms = kb.get("industry", {})
    claims = list(career_industry_contexts(row))
    for lane, quote, name in claims:
        code = kb.get("career_industry_terms", {}).get(name)
        if code in terms and (lane != "employer" or p.table == WORK):
            yield lane, code, _evidence(p.table, row, quote)
    for quote, name in work_industry_contexts(row):
        code = kb.get("work_industry_terms", {}).get(name) or kb.get(
            "career_industry_terms", {}
        ).get(name)
        if code in terms:
            yield "business", code, _evidence(p.table, row, quote)
    for item in entries:
        code = item.get("concept_code")
        if code not in terms or item.get("kind") != "industry":
            continue
        origin = item["facts"].get("origin")
        if origin == "company_directory" and p.table == WORK:
            yield "employer", code, item["evidence"][0]


def _industries(periods, disputed, frozen, dimensions):
    terms = frozen.get("knowledge", {}).get("industry", {})
    entries = defaultdict(list)
    for item in dimensions.get("industry_company", []):
        if item.get("kind") == "industry":
            ref = item["evidence"][0]
            entries[
                ref["source_type"], ref["source_resume_id"], ref["source_record_id"]
            ].append(item)
    lanes = defaultdict(list)
    incomplete_work = False
    for p in periods:
        if p.source_key in disputed or not p.start or not p.end or p.inverted:
            if p.table == WORK:
                incomplete_work = True
            continue
        row = p.row
        record = entries[p.table, row["resume_id"], row["id"]]
        by_relation = defaultdict(dict)
        for lane, code, ref in _industry_observations(p, frozen, record):
            level = terms[code].get("level_no")
            if level in (1, 2):
                by_relation[lane, level][code] = ref
        if p.table == WORK and not any(
            lane != "client" and len(sources) == 1
            for (lane, _), sources in by_relation.items()
        ):
            incomplete_work = True
        for lane_level, sources in by_relation.items():
            lanes[lane_level].append((p.start[0], p.end[1], p, sources))
    items, context = [], []
    evaluated = False
    labels = {"employer": "雇主行业", "business": "本人业务行业", "client": "客户行业"}
    for (lane, _), intervals in sorted(lanes.items()):
        # Simultaneous industries describe scope. Only ordered, unambiguous
        # adjacent blocks can establish a transition on this relationship.
        blocks = []
        for start, end, p, sources in sorted(
            intervals, key=lambda x: (x[0], x[1], x[2].row["id"])
        ):
            if not blocks or blocks[-1][1] < start:
                blocks.append([start, end, dict(sources), [p.ref]])
            else:
                block = blocks[-1]
                block[1] = max(block[1], end)
                block[2].update(sources)
                block[3].append(p.ref)
        for a, b in pairwise(blocks):
            if len(a[2]) != 1 or len(b[2]) != 1:
                continue
            if lane != "client":
                evaluated = True
            first, second = next(iter(a[2])), next(iter(b[2]))
            if first == second:
                continue
            label = labels[lane]
            detail = (
                f"按同一版行业目录核对，先前经历记载{terms[first]['label']}，随后经历记载{terms[second]['label']}。"
                "两段经历的已披露日期可按先后排列，详见来源。"
            )
            if lane == "client":
                detail += "这里记录服务对象的变化，与雇主或本人业务行业分别展示。"
            dest = context if lane == "client" else items
            dest.append(
                _item(
                    lane.upper() + "_INDUSTRY_CHANGE",
                    label
                    + "变化 · "
                    + terms[first]["label"]
                    + " → "
                    + terms[second]["label"],
                    detail,
                    [*a[3], *a[2].values(), *b[3], *b[2].values()],
                )
            )
    return _check(
        "industry_change",
        "跨行业",
        items,
        evaluated and not incomplete_work,
        "在同一行业层级分别比较有日期依据的雇主与本人业务路径。客户行业另行说明。",
        "缺少可按时间和同层行业概念比较的雇主或本人业务经历。",
        context,
    )


def assess_career_risks(frozen, dimensions, assessed):
    periods = list(_periods(frozen, assessed))
    disputed, conflicts = _conflicts(periods)
    observed = [p for p in periods if not p.start or p.start[0] <= assessed]
    work = [p for p in observed if p.table == WORK]
    return {
        "rule_version": RULE_VERSION,
        "assessed_on": assessed.isoformat(),
        "checks": [
            _gap(work, disputed, assessed),
            conflicts,
            _industries(observed, disputed, frozen, dimensions),
            _moves(work, disputed, assessed),
        ],
    }
