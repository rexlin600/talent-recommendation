"""Calendar bounds for total work experience. Never persist the possible total."""

from datetime import date


def year_month(day: date) -> int:
    return day.year * 100 + day.month


def ongoing_confirmed_ym(frozen: dict) -> int | None:
    """Only the current primary CV can assert continuing employment."""
    if not (stamp := frozen.get("work_confirmed_on")):
        return None
    if any(
        row["resume_id"] == frozen["primary_resume_id"]
        and row.get("is_ongoing")
        and not row.get("end_date")
        and row.get("start_date")
        and row["start_date"] <= stamp
        for row in frozen["facts"].get("resume_work_experience", ())
    ):
        return year_month(date.fromisoformat(stamp))
    return None


def possible_work_months(months: int, confirmed_ym: int | None, today: date) -> int:
    """Upper bound for recall only, counting parallel employment at most once."""
    if not confirmed_ym:
        return months
    year, month = divmod(confirmed_ym, 100)
    if not 1 <= month <= 12 or not 1 <= year <= today.year:
        return months
    return months + max(0, (today.year - year) * 12 + today.month - month)
