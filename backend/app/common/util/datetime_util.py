from datetime import datetime

from app.common.constants.database_constants import DATABASE_TIME_ZONE


def api_time(value: datetime | None) -> datetime | None:
    if value is None:
        return None
    return (
        value.replace(tzinfo=DATABASE_TIME_ZONE)
        if value.tzinfo is None
        else value.astimezone(DATABASE_TIME_ZONE)
    )


def database_time(value: datetime | None) -> datetime | None:
    return (
        value.astimezone(DATABASE_TIME_ZONE).replace(tzinfo=None)
        if value is not None
        else None
    )
