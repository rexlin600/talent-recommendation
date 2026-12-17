"""Career metrics at publication time, using the same adopted appointments as the risk checks."""

import itertools
import re
from datetime import date, timedelta
from decimal import ROUND_HALF_UP, Decimal

from app.common.util.people_actions import MANAGEMENT, people_actions
from app.common.util.resume_profile_util import _whole_months
from app.services.talent.profile.risk import WORK, _conflicts, _events, _month, _periods


def _rounded(value, maximum):
    result = value.quantize(Decimal("0.1"), rounding=ROUND_HALF_UP)
    return result if 0 <= result <= maximum else None


def _archived_work_months(inputs):
    months = next(
        (
            r.get("total_work_months")
            for r in inputs["facts"].get("resume_basic", ())
            if r["resume_id"] == inputs["primary_resume_id"]
        ),
        None,
    )
    return months if months is not None and 0 <= months < 12000 else None


def _span(period, assessed):
    row = period.row
    if not period.start or not period.end or row.get("start_precision") == 1:
        return None
    if row.get("end_precision") == 1 or period.inverted:
        return None
    start, end = period.start[0], min(period.end[1], assessed)
    return (start, end) if start <= end else None


def _months(spans):
    merged = []
    day = timedelta(days=1)
    for start, end in sorted(spans):
        if merged and start <= merged[-1][1] + day:
            merged[-1] = merged[-1][0], max(end, merged[-1][1])
        else:
            merged.append((start, end))
    return sum(_whole_months(start, end + day) for start, end in merged)


def _seniority(work, managed, primary):
    current = [p for p in work if p.row["resume_id"] == primary]
    if not current:
        return None
    ongoing = [p for p in current if p.row.get("is_ongoing")]
    if ongoing:
        current = ongoing
    elif len(current) > 1:
        if not all(p.end for p in current):
            return None
        latest = max(p.end[1] for p in current)
        current = [p for p in current if p.end[1] == latest]
    grades = set()
    for p in current:
        title = p.row.get("position_title") or p.row.get("role_name") or ""
        if p.source_key in managed:
            grade = 5
        else:
            grade = next(
                (
                    level
                    for pattern, level in (
                        (r"专家|首席|\bprincipal\b", 4),
                        (r"高级|资深|\bsenior\b", 3),
                        (r"中级|\bmid[- ]level\b", 2),
                        (r"初级|\bjunior\b", 1),
                    )
                    if re.search(pattern, title, re.IGNORECASE)
                ),
                None,
            )
        grades.add(grade)
    return grades.pop() if len(grades) == 1 else None


def _precedes(outgoing, incoming, assessed):
    latest_end = min(assessed, max(period.end[1] for period in outgoing))
    earliest_start = min(period.start[0] for period in incoming)
    if latest_end < earliest_start:
        return True

    # When only the handover month is known, expanding its dates to the first and
    # last day does not establish parallel work. Still require ordered starts and
    # enough room for a handover without contradicting the disclosed dates.
    latest_outgoing_start = min(period.start[1] for period in outgoing)
    earliest_end = max(period.end[0] for period in outgoing)
    latest_incoming_start = min(assessed, min(period.start[1] for period in incoming))
    return (
        _month(latest_end) == _month(earliest_start)
        and latest_outgoing_start < earliest_start
        and earliest_end <= latest_incoming_start
        and not any(period.row.get("is_ongoing") for period in outgoing)
    )


def career_metrics(frozen, summary, assessed):
    # Rebuilding a portrait is not a new observation of employment.
    if confirmed := frozen.get("work_confirmed_on"):
        assessed = min(assessed, date.fromisoformat(confirmed))
    work = [
        p
        for p in _periods(frozen, assessed)
        if p.table == WORK and (not p.start or p.start[0] <= assessed)
    ]
    disputed, _ = _conflicts(work)
    management = {
        (ref["source_type"], ref["source_resume_id"], ref["source_record_id"])
        for group in summary.get("feature_groups", ())
        if group["key"] == "management"
        for item in group["items"]
        if item["basis"] == "people_management"
        and MANAGEMENT in people_actions(item["value"])
        for ref in item["evidence"]
        if ref["source_type"] == WORK
    }
    spans = {
        p.source_key: _span(p, assessed) for p in work if p.source_key not in disputed
    }
    managed = [spans.get(key) for key in management]
    archived_months = _archived_work_months(frozen)
    metrics = {
        "seniority_level": _seniority(work, management, frozen["primary_resume_id"]),
        "total_work_months": archived_months,
        "total_work_basis": "RESUME_ARCHIVE" if archived_months is not None else None,
        "management_months": _months(managed) if managed and all(managed) else None,
        "avg_tenure_months": None,
        "job_change_count": None,
    }
    if not work or not all(spans.get(p.source_key) for p in work):
        return metrics
    metrics["total_work_months"] = _months(spans.values())
    metrics["total_work_basis"] = "MERGED_PERIODS"
    if not all(p.employer for p in work):
        return metrics
    events = _events(work, disputed, assessed)
    tenures = [[spans[p.source_key] for p in event] for event in events]
    metrics["avg_tenure_months"] = _rounded(
        Decimal(sum(_months(span) for span in tenures)) / len(events), Decimal("9999.9")
    )
    chronology = sorted(events, key=lambda roles: min(p.start[0] for p in roles))
    # Parallel jobs do not establish an external transition.
    changes = 0
    for outgoing, incoming in itertools.pairwise(chronology):
        if not _precedes(outgoing, incoming, assessed):
            return metrics
        changes += int(outgoing[0].employer != incoming[0].employer)
    metrics["job_change_count"] = changes
    return metrics
