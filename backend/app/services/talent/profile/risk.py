"""Assess dated career evidence only after the base dimensions have been built."""

import calendar
import re
from collections import defaultdict
from dataclasses import dataclass
from datetime import date, timedelta
from itertools import combinations
from unicodedata import normalize

from app.common.util.project_industry_context import (
    career_industry_contexts,
    work_industry_contexts,
)
from app.common.util.resume_contact_mask import ResumeContactMask
from app.common.util.resume_profile_util import _whole_months
from app.services.talent.profile.credential_facts import credential_facts
from app.services.talent.profile.dimensions import PROJECT, WORK, experience_period

RULE_VERSION = "career-risk-3"
EDUCATION_OVERLAP_RULE_VERSION = "education-overlap-1"
EDUCATION_OVERLAP_KEY = "education_period_overlap"
EDUCATION_OVERLAP_LABEL = "教育经历时间重叠"
CAREER_OVERLAP_KEY = "career_period_overlap"
CAREER_OVERLAP_LABEL = "经历时间重叠"
TIMELINE_RISK_PRODUCERS = {
    EDUCATION_OVERLAP_KEY: EDUCATION_OVERLAP_RULE_VERSION,
    CAREER_OVERLAP_KEY: "career-overlap-1",
}
LEGACY_RISK_CHECKS = (
    ("employment_gap", "GAP期长"),
    ("date_conflict", "时间冲突"),
    ("industry_change", "跨行/跨岗"),
    ("frequent_moves", "频繁跳槽"),
)
BASE_RISK_CHECKS = LEGACY_RISK_CHECKS + (
    ("project_period_conflict", "项目任职日期矛盾"),
    ("ongoing_date_conflict", "至今日期矛盾"),
    ("employment_type_conflict", "任职性质矛盾"),
    ("certificate_expired", "披露证照已到期"),
)
RISK_CHECKS = (
    *BASE_RISK_CHECKS,
    (EDUCATION_OVERLAP_KEY, EDUCATION_OVERLAP_LABEL),
    (CAREER_OVERLAP_KEY, CAREER_OVERLAP_LABEL),
)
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
    safe_title = _MASK.text(title)
    return {
        "code": code,
        "title": safe_title if len(safe_title) <= 150 else safe_title[:149] + "…",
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


def _appointment_role(period):
    row = period.row
    return _name(
        row.get("position_concept_code")
        or row.get("position_title")
        or row.get("role_name")
    )


def _conflicts(periods, assessed=None):
    items, disputed = [], set()
    groups = defaultdict(list)
    for p in periods:
        if p.inverted and p.row.get("end_date"):
            disputed.add(p.source_key)
            items.append(
                _item(
                    "PERIOD_ORDER",
                    f"核对{p.label}的起止时间",
                    "按已披露日期精度，开始时间仍晚于结束时间。",
                    [p.ref],
                )
            )
        if p.table == WORK and p.employer and (role := _appointment_role(p)):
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
                anchor_precision = a.row.get("end_precision")
            elif a.start and a.start == b.start and _disjoint(a.end, b.end):
                mismatch = "结束"
                anchor_precision = a.row.get("start_precision")
            if mismatch:
                disputed.update([a.source_key, b.source_key])
                if assessed is not None and anchor_precision not in (2, 3):
                    # Keep a weakly aligned pair out of duration calculations.
                    # A shared year alone does not establish a conflicting contract.
                    continue
                items.append(
                    _item(
                        "APPOINTMENT_DATE_CONFLICT",
                        f"核对{a.label}同次任职的{mismatch}日期",
                        f"两份来源的雇主、岗位和另一日期边界一致，{mismatch}日期互不相容，请核对是否为不同合同或再次入职。",
                        [a.ref, b.ref],
                    )
                )
    if assessed is not None:
        full_time = [
            p
            for p in periods
            if p.table == WORK
            and p.start
            and p.end
            and p.row.get("employment_type") == 1
            and p.source_key not in disputed
        ]
        for a, b in combinations(full_time, 2):
            if not _different_employers(a, b):
                continue
            # Only the intersection that survives every permitted day at both ends.
            # A single shared boundary day can also describe a normal handover.
            start = max(a.start[1], b.start[1])
            end = min(a.end[0], b.end[0], assessed)
            if start < end:
                items.append(
                    _item(
                        "OVERLAPPING_FULL_TIME",
                        f"{a.label}与{b.label}的全职时间重叠",
                        f"两段经历均注明全职，按披露日期至少在 {start} 至 {end} 同期任职。",
                        [a.ref, b.ref],
                    )
                )
    evaluated = (
        bool(periods) and not disputed and all(p.start and p.end for p in periods)
    )
    return disputed, _check(
        "date_conflict",
        "时间冲突",
        items,
        evaluated,
        "比较起止顺序、不同来源的同次任职日期和不同雇主的明确全职重叠。",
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
            and previous.source_key not in disputed
            and p.source_key not in disputed
            and p.start
            and p.start[1] <= assessed
            and not any(a < lo and b > right for a, b in inverted_windows)
        ):
            count = lo - right - 1
            items.append(
                _item(
                    "EMPLOYMENT_GAP",
                    f"履历间隔 {count} 个月 · {_month_label(right + 1)} 至 {_month_label(lo - 1)}",
                    f"两段任职之间有至少 {count} 个完整自然月未被已采纳任职覆盖。可核实同期安排。",
                    [previous.ref, p.ref],
                )
            )
        if (
            right is None
            or hi > right
            or (hi == right and p.source_key not in disputed)
        ):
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
        "GAP期长",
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


def _different_employers(a, b):
    if not a.employer or not b.employer or a.employer == b.employer:
        return False
    if a.employer.startswith("id:") and b.employer.startswith("id:"):
        return True

    # Without two catalog identities, a shortened spelling can refer to the same firm.
    def stem(p):
        name = re.sub(r"[\W_]+", "", _name(p.row.get("company_name")))
        return re.sub(r"(?:集团|股份|有限责任|有限|公司)+$", "", name)

    first, second = stem(a), stem(b)
    return bool(first and second and first not in second and second not in first)


def _employment_blocks(work, disputed, assessed):
    """A possible parallel or unknown full-time appointment interrupts a sequence."""
    possible = [p for p in work if p.row.get("employment_type") in (None, 1)]
    events = _events(possible, disputed, assessed)
    included = {p.source_key for roles in events for p in roles}
    events.extend([p] for p in possible if p.source_key not in included)
    spans = []
    for roles in events:
        first = min(p.start[0] if p.start else date.min for p in roles)
        last = max(min(p.end[1], assessed) if p.end else assessed for p in roles)
        if len(roles) == 1 and roles[0].inverted:
            first, last = roles[0].end[0], min(roles[0].start[1], assessed)
        valid = all(
            p.employer
            and p.row.get("employment_type") == 1
            and p.start
            and p.end
            and p.start[1] <= assessed
            and p.source_key not in disputed
            for p in roles
        )
        spans.append((min(first, last), max(first, last), roles if valid else None))
    blocks = []
    for first, last, roles in sorted(spans, key=lambda span: span[:2]):
        if blocks and first <= blocks[-1][1]:
            prior, end, _ = blocks[-1]
            blocks[-1] = prior, max(end, last), None
        else:
            blocks.append((first, last, roles))
    return blocks


def _moves(work, disputed, assessed):
    # Every link is a documented departure from a short full-time appointment
    # followed by a distinct employer. A long gap is not an observed handover.
    chains, chain = [], []
    for current in _employment_blocks(work, disputed, assessed):
        linked = False
        if chain and current[2]:
            first, last, outgoing = chain[-1]
            linked = (
                all(
                    p.row.get("end_date") and not p.row.get("is_ongoing")
                    for p in outgoing
                )
                and _whole_months(first, last + timedelta(days=1)) < 12
                and _different_employers(outgoing[0], current[2][0])
                and _month(min(p.start[1] for p in current[2]))
                - _month(max(p.end[0] for p in outgoing))
                <= 1
            )
        if not linked:
            if len(chain) >= 3:
                chains.append(chain)
            chain = []
        if current[2]:
            chain.append(current)
    if len(chain) >= 3:
        chains.append(chain)
    items = []
    for sequence in chains:
        count = len(sequence) - 1
        employers = " → ".join(roles[0].label for _, _, roles in sequence)
        items.append(
            _item(
                "CONFIRMED_SHORT_TENURES",
                f"连续 {count} 段短期全职后更换雇主",
                f"{employers}。已结束的连续 {count} 段全职任期各不足 12 个月，随后在同月或次月入职其他雇主。",
                [p.ref for _, _, roles in sequence for p in roles],
            )
        )
    evaluated = bool(work) and all(
        p.row.get("employment_type")
        and (
            p.row.get("employment_type") != 1
            or (
                p.start
                and p.end
                and p.employer
                and p.source_key not in disputed
                and p.row.get("start_precision") != 1
                and p.row.get("end_precision") != 1
            )
        )
        for p in work
    )
    return _check(
        "frequent_moves",
        "频繁跳槽",
        items,
        evaluated,
        "至少连续两段已结束的全职任期各不足 12 个月，每次均衔接到另一雇主。",
        "缺少可确认的全职性质、雇主或任职日期。",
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
        code = row.get("context_industry_codes", {}).get(
            name,
            kb.get("work_industry_terms", {}).get(name)
            or kb.get("career_industry_terms", {}).get(name),
        )
        if code in terms:
            yield "business", code, _evidence(p.table, row, quote)
    for item in entries:
        code = item.get("concept_code")
        if code not in terms or item.get("kind") != "industry":
            continue
        origin = item["facts"].get("origin")
        if origin == "company_directory" and p.table == WORK:
            yield "employer", code, item["evidence"][0]


def _family(kb, catalog, reference):
    """Resolve an enabled top-level family within the frozen edition; cycles are unknown."""
    entries = kb.get(catalog, {})
    visited = set()
    current = reference
    while current and current not in visited:
        visited.add(current)
        term = entries.get(current)
        if not term:
            break
        standard = term.get("canonical_ref") or term.get("standard_code")
        if standard and standard != current:
            current = standard
        elif term.get("level_no") == 1 and not term.get("parent_code"):
            return current, term["label"]
        else:
            current = term.get("parent_code")
    return None


def _latest_job(work, disputed, primary, assessed):
    jobs = [
        p
        for p in work
        if p.row["resume_id"] == primary and p.row.get("employment_type") in (None, 1)
    ]
    if not jobs:
        return None
    ongoing = [p for p in jobs if p.row.get("is_ongoing") == 1]
    if ongoing:
        if len(ongoing) != 1 or ongoing[0].row.get("end_date"):
            return None
        latest = ongoing[0]
        if any(p is not latest and (not p.end or p.end[1] >= assessed) for p in jobs):
            return None
    else:
        if not all(p.end and p.end[1] <= assessed for p in jobs):
            return None
        latest = max(jobs, key=lambda p: p.end[0])
        if any(p is not latest and p.end[1] >= latest.end[0] for p in jobs):
            return None
    if not latest.start or latest.start[1] > assessed or latest.source_key in disputed:
        return None
    return latest


def _observed_category(job, catalog, frozen, dimensions):
    fields = {
        "position": "position_title",
        "function": "function_name",
        "industry": "industry_name",
    }
    raw = job.row.get(fields[catalog]) or (
        job.row.get("role_name") if catalog == "position" else None
    )
    family = _family(
        frozen["knowledge"], catalog, job.row.get(f"{catalog}_concept_code")
    )
    if raw or catalog != "industry":
        return family, [_evidence(WORK, job.row, raw)] if raw else []
    # Directory/explicit business facts can supply an undisclosed industry. If
    # multiple families are plausible, a client or arbitrary project is no substitute.
    entries = [
        item
        for item in dimensions.get("industry_company", ())
        if item.get("kind") == "industry"
        and any(
            (ref["source_type"], ref["source_resume_id"], ref["source_record_id"])
            == job.source_key
            for ref in item["evidence"]
        )
    ]
    families = defaultdict(list)
    for lane, code, ref in _industry_observations(job, frozen, entries):
        if lane in ("employer", "business"):
            families[_family(frozen["knowledge"], catalog, code)].append(ref)
    return next(iter(families.items())) if len(families) == 1 else (None, [])


def _target_change(work, disputed, frozen, dimensions, assessed):
    primary = frozen["primary_resume_id"]
    intents = [
        r
        for r in frozen["facts"].get("resume_intent", ())
        if r["resume_id"] == primary and r.get("is_primary") == 1
    ]
    job = _latest_job(work, disputed, primary, assessed)
    kb = frozen.get("knowledge", {})
    items, comparisons = [], []
    all_comparable = True
    if job and len(intents) == 1:
        intent = intents[0]
        for catalog, target_field in (
            ("position", "expected_title"),
            ("function", "expected_function"),
            ("industry", "expected_industry"),
        ):
            requested = intent.get(target_field)
            if not requested:
                continue
            target = _family(
                kb, catalog, intent.get(f"expected_{catalog}_concept_code")
            )
            observed, cited = _observed_category(job, catalog, frozen, dimensions)
            if not target or not observed or not cited:
                all_comparable = False
                continue
            comparisons.append((catalog, observed, target, cited, requested))
        role_matches = any(
            src == dst for cat, src, dst, _, _ in comparisons if cat != "industry"
        )
        for catalog, observed, target, cited, requested in comparisons:
            if observed == target or (catalog != "industry" and role_matches):
                continue
            label = {"position": "岗位", "function": "职能", "industry": "行业"}[
                catalog
            ]
            code = (
                "INDUSTRY_TARGET_MISMATCH"
                if catalog == "industry"
                else "ROLE_TARGET_MISMATCH"
            )
            if any(found["code"] == code for found in items):
                continue
            items.append(
                _item(
                    code,
                    f"最近任职与求职意向的{label}大类不同",
                    f"最近任职的{label}大类为{observed[1]}，主求职意向“{requested}”对应{target[1]}。",
                    [job.ref, *cited, _evidence("resume_intent", intent, requested)],
                )
            )
    return _check(
        "industry_change",
        "跨行/跨岗",
        items,
        bool(comparisons) and all_comparable,
        "以最近任职与已明确的主求职意向对照标准目录大类。",
        "缺少明确的求职目标、最近任职或可比的标准大类。",
    )


def _linked_project_period(periods, work, disputed, assessed):
    appointments = {(p.row["resume_id"], p.row["id"]): p for p in work}
    items, evaluated = [], False
    for project in periods:
        if project.table != PROJECT or not project.start or not project.end:
            continue
        job = appointments.get(
            (project.row["resume_id"], project.row.get("work_experience_id"))
        )
        if (
            not job
            or not job.start
            or not job.end
            or job.source_key in disputed
            or project.source_key in disputed
            or project.end[1] > assessed
        ):
            continue
        evaluated = True
        if project.end[1] < job.start[0] or project.start[0] > job.end[1]:
            items.append(
                _item(
                    "PROJECT_OUTSIDE_LINKED_WORK",
                    f"核对{project.label}与关联任职的日期",
                    "按已披露的日期精度，项目和其明确关联的任职仍完全处于不同时间段。",
                    [project.ref, job.ref],
                )
            )
    return _check(
        "project_period_conflict",
        "项目任职日期矛盾",
        items,
        evaluated,
        "比较明确关联的项目与任职，两个可证期间完全不相交时提示核对。",
        "缺少明确的任职关联或可比较的项目和任职日期。",
    )


def _ongoing_date(periods, primary, assessed):
    ongoing = [
        p
        for p in periods
        if p.row["resume_id"] == primary and p.row.get("is_ongoing") and p.start
    ]
    items = [
        _item(
            "ONGOING_NOT_STARTED",
            f"核对{p.label}的至今标记",
            f"材料标为至今，但最早可能开始日 {p.start[0]} 晚于评估日 {assessed}。",
            [p.ref],
        )
        for p in ongoing
        if p.start[0] > assessed
    ]
    return _check(
        "ongoing_date_conflict",
        "至今日期矛盾",
        items,
        bool(ongoing),
        "检查主简历标为至今的经历是否明确始于评估日之后。",
        "没有可用来核对至今标记的起始日期。",
    )


def _employment_type_conflict(work, disputed, assessed):
    groups = defaultdict(list)
    for p in work:
        row = p.row
        if (
            p.source_key not in disputed
            and p.employer
            and p.start
            and p.end
            and p.start[1] <= p.end[0]
            and p.end[1] <= assessed
            and not row.get("is_ongoing")
            and row.get("start_precision") in (2, 3)
            and row.get("end_precision") in (2, 3)
            and row.get("employment_type") in (1, 2)
            and (role := _appointment_role(p))
        ):
            groups[p.employer, role, p.start, p.end].append(p)
    items, evaluated = [], False
    for group in groups.values():
        for a, b in combinations(group, 2):
            if a.row["resume_id"] == b.row["resume_id"]:
                continue
            evaluated = True
            if a.row["employment_type"] != b.row["employment_type"]:
                items.append(
                    _item(
                        "APPOINTMENT_EMPLOYMENT_TYPE_CONFLICT",
                        f"核对{a.label}同次任职的用工性质",
                        "两份已采用来源记录相同雇主、岗位、入职和离职期间，分别标为全职与兼职。",
                        [a.ref, b.ref],
                    )
                )
    return _check(
        "employment_type_conflict",
        "任职性质矛盾",
        items,
        evaluated,
        "核对多来源中雇主、岗位与起止日期相同的全职或兼职记录。",
        "缺少可确认属于同次任职的多来源用工性质。",
    )


def _credential_keys(fact):
    keys = [("name", _name(fact["name"]))]
    if reference := fact.get("certificateId"):
        keys.append(("catalog", reference))
    if fact["family"] == "driver_license":
        keys.append(("family", fact["family"]))
    return keys


def _expired_certificate(frozen, assessed):
    # Check alternative adopted disclosures before flagging an old certificate.
    # A recorded expiry describes one document, including before a renewal.
    by_key, structured = defaultdict(list), []
    for fact in credential_facts(frozen, assessed):
        for key in _credential_keys(fact):
            by_key[key].append(fact)
        if fact["source"]["sourceType"] == "resume_certificate":
            structured.append(fact)
    items = []
    for fact in structured:
        if fact["validityStatus"] != "expired" or any(
            other["validityStatus"] != "expired"
            for key in _credential_keys(fact)
            for other in by_key[key]
        ):
            continue
        source = fact["source"]
        expiry = fact["validUntil"]
        date_note = f"披露到期日为 {expiry}" if expiry else "材料标注该证照已到期"
        items.append(
            _item(
                "CERTIFICATE_EXPIRED",
                f"核对{fact['name']}的续期情况",
                f"{date_note}，评估日为 {assessed}。核对当前有效证件。",
                [
                    {
                        "source_type": source["sourceType"],
                        "source_resume_id": int(source["resumeId"]),
                        "source_record_id": int(source["recordId"]),
                        "snippet": f"{source['snippet']} · {expiry or fact['validityNote'] or '已到期'}"[
                            :500
                        ],
                    },
                ],
            )
        )
    return _check(
        "certificate_expired",
        "披露证照已到期",
        items,
        any(fact["validityStatus"] != "unknown" for fact in structured),
        "证照已明确到期，且已采用资料中相同资质没有其他可能有效的披露。",
        "未发现有效期限可核对的证照记录。",
    )


def next_risk_assessment_on(frozen, certificates, assessed):
    """First date that can change a date-sensitive verdict on the same facts."""
    boundaries = [
        period.start[0]
        for period in _periods(frozen, assessed)
        if period.row["resume_id"] == frozen["primary_resume_id"]
        and period.row.get("is_ongoing")
        and period.start
        and period.start[0] > assessed
    ]
    for certificate in certificates:
        if (
            certificate["source"]["sourceType"] != "resume_certificate"
            or certificate["validityStatus"] in ("revoked", "suspended")
            or not (value := certificate.get("validUntil"))
        ):
            continue
        expires = date.fromisoformat(value)
        if assessed <= expires < date.max:
            boundaries.append(expires + timedelta(days=1))
    return min(boundaries, default=None)


def _timeline_identity_name(value):
    return "".join(character for character in _name(value) if character.isalnum())


def _distinct_education(left, right):
    # Prefer standard references and compare names only when a reference is absent.
    # Extra detail on one otherwise compatible record can describe the same study.
    for code, name in (
        ("school_id", "school_name"),
        ("major_concept_code", "major_name"),
        ("education_level", "degree_name"),
    ):
        a, b = left.get(code), right.get(code)
        if code == "education_level":
            a = a if a in range(1, 6) else None
            b = b if b in range(1, 6) else None
        if not (a and b):
            a, b = (_timeline_identity_name(row.get(name)) for row in (left, right))
        if a and b and a != b:
            return True
    return False


def _education_period_ref(row):
    title = (
        "／".join(
            dict.fromkeys(
                row[field].strip()
                for field in ("school_name", "major_name", "degree_name")
                if row.get(field) and row[field].strip()
            )
        )
        or "教育经历"
    )
    period = experience_period(row)
    ref = _evidence("resume_education", row, f"{title} · {period}")
    return title, ref | {"evidence_role": "comparison"}


def _timeline_period(table, row, assessed):
    start = date_bounds(row.get("start_date"), row.get("start_precision"))
    end = date_bounds(row.get("end_date"), row.get("end_precision"))
    if end is None and not row.get("end_date") and row.get("is_ongoing") == 1:
        end = (assessed, assessed)
    entity = row.get("company_id")
    employer = f"id:{entity}" if entity else _name(row.get("company_name"))
    return Period(row, table, employer, start, end)


def _distinct_timeline_periods(left, right):
    if left.table != right.table:
        return True
    if left.table == "resume_education":
        return _distinct_education(left.row, right.row)
    if _different_employers(left, right):
        return True
    a, b = left.row, right.row
    roles = a.get("position_concept_code"), b.get("position_concept_code")
    if not all(roles):
        roles = tuple(
            _timeline_identity_name(row.get("position_title") or row.get("role_name"))
            for row in (a, b)
        )
    types = a.get("employment_type"), b.get("employment_type")
    return bool(all(roles) and roles[0] != roles[1]) or (
        all(kind in _EMPLOYMENT for kind in types) and types[0] != types[1]
    )


def _timeline_ref(period):
    if period.table == "resume_education":
        return _education_period_ref(period.row)
    kind = "实习" if period.row.get("employment_type") == 3 else "工作"
    return f"{period.label}（{kind}）", period.ref | {"evidence_role": "comparison"}


def _timeline_overlap(periods, assessed, *, education_only, covered_work_pairs=()):
    available = [
        period
        for period in periods
        if period.start and period.end and not period.inverted
    ]
    incomplete = len(available) != len(periods)
    items = []
    for left, right in combinations(available, 2):
        if not education_only and left.table == right.table == "resume_education":
            continue
        if (
            not _distinct_timeline_periods(left, right)
            or frozenset((left.source_key, right.source_key)) in covered_work_pairs
        ):
            continue
        # Use the latest possible start and earliest possible end. Equality can be
        # a normal handover, and an ambiguous month/year does not prove overlap.
        start = max(left.start[1], right.start[1])
        end = min(left.end[0], right.end[0], assessed)
        if start >= end:
            incomplete |= max(left.start[0], right.start[0]) < min(
                left.end[1], right.end[1], assessed
            )
            continue
        left_title, left_ref = _timeline_ref(left)
        right_title, right_ref = _timeline_ref(right)
        detail = "学习方式与时间" if education_only else "各段的时间和实际安排"
        items.append(
            _item(
                "EDUCATION_PERIOD_OVERLAP"
                if education_only
                else "CAREER_PERIOD_OVERLAP",
                f"{left_title}与{right_title}的时间重叠",
                f"按已披露的日期精度，两段经历至少在 {start} 至 {end} 同期，请核对{detail}。",
                [left_ref, right_ref],
            )
        )
    key, label, scope = (
        (EDUCATION_OVERLAP_KEY, EDUCATION_OVERLAP_LABEL, "教育经历")
        if education_only
        else (CAREER_OVERLAP_KEY, CAREER_OVERLAP_LABEL, "教育、工作和实习经历")
    )
    return _check(
        key,
        label,
        items,
        bool(available) and not incomplete,
        f"比较主简历中可区分的{scope}，仅提示按已披露日期可确定的时间重叠。",
        f"主简历的{scope}缺少可比较的起止日期，或日期精度不足以确认是否重叠。",
    )


def timeline_overlap_checks(education, work, assessed, *, covered_work_pairs=()):
    """Assess primary-resume timelines; project work can be concurrent."""
    schooling = [
        _timeline_period("resume_education", row, assessed) for row in education
    ]
    appointments = [_timeline_period(WORK, row, assessed) for row in work]
    return (
        _timeline_overlap(schooling, assessed, education_only=True),
        _timeline_overlap(
            schooling + appointments,
            assessed,
            education_only=False,
            covered_work_pairs=covered_work_pairs,
        ),
    )


def _full_time_overlap_pairs(conflicts):
    return {
        frozenset(
            (ref["source_type"], ref["source_resume_id"], ref["source_record_id"])
            for ref in item["evidence"]
        )
        for item in conflicts["items"]
        if item["code"] == "OVERLAPPING_FULL_TIME"
    }


def assess_career_risks(frozen, dimensions, assessed):
    periods = list(_periods(frozen, assessed))
    disputed, conflicts = _conflicts(periods, assessed)
    observed = [p for p in periods if not p.start or p.start[0] <= assessed]
    work = [p for p in observed if p.table == WORK]
    return {
        "rule_version": RULE_VERSION,
        "assessed_on": assessed.isoformat(),
        "checks": [
            _gap(work, disputed, assessed),
            conflicts,
            _target_change(work, disputed, frozen, dimensions, assessed),
            _moves(work, disputed, assessed),
            _linked_project_period(periods, work, disputed, assessed),
            _ongoing_date(periods, frozen["primary_resume_id"], assessed),
            _employment_type_conflict(work, disputed, assessed),
            _expired_certificate(frozen, assessed),
            *timeline_overlap_checks(
                (
                    row
                    for row in frozen["facts"].get("resume_education", ())
                    if row["resume_id"] == frozen["primary_resume_id"]
                ),
                (
                    period.row
                    for period in periods
                    if period.table == WORK
                    and period.row["resume_id"] == frozen["primary_resume_id"]
                ),
                assessed,
                covered_work_pairs=_full_time_overlap_pairs(conflicts),
            ),
        ],
    }
