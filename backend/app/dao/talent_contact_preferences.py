"""Current contact consent, separate from the talent's archive fields."""

from sqlalchemy import func, select

from app.common.enums.talent_enums import ContactConsent
from app.models.talent import talent, talent_contact_preference


def consent_status():
    """A missing preference is unknown, never affirmative authorization."""
    return func.coalesce(_preference("consent_status"), int(ContactConsent.UNKNOWN))


def consent_at():
    return _preference("consent_at")


def _preference(name):
    p = talent_contact_preference.c
    return (
        select(p[name])
        .where(p.talent_id == talent.c.id)
        .correlate(talent)
        .scalar_subquery()
    )
