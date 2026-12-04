"""Order the education segment used for résumé and talent summaries."""

from sqlalchemy import case, func


def education_recency_order(columns):
    """SQL order preceding the source's sort number and ID."""
    return (
        case((columns.is_ongoing == 1, 1), else_=0).desc(),
        func.coalesce(columns.start_date, columns.end_date).desc(),
        columns.end_date.desc(),
    )


def education_recency_key(row):
    """Equivalent maximum key for frozen, ordered résumé rows."""
    return (
        row.get("is_ongoing") == 1,
        str(row.get("start_date") or row.get("end_date") or ""),
        str(row.get("end_date") or ""),
        -(row.get("sort_no") or 0),
        -int(row["id"]),
    )
