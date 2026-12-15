"""Build occupational facts from the exact résumé revisions being published."""

from itertools import chain

from app.common.constants.talent_constants import EXPERIENCE_CLASSIFICATION_VERSION
from app.schemas.talent.occupational_facts import OccupationalFacts
from app.services.talent.profile.credential_facts import credential_facts
from app.services.talent.profile.experience_facts import experience_facts
from app.services.talent.profile.intent_facts import intent_facts


def _current_location(frozen):
    owner = str(frozen.get("primary_resume_id"))
    revision = next(
        (
            row["revision"]
            for row in frozen["sources"]
            if str(row["resume_id"]) == owner
        ),
        None,
    )
    if revision is None:
        return None
    for row in frozen["facts"].get("resume_basic", ()):
        if str(row["resume_id"]) != owner:
            continue
        derived = frozen.get("primary_residence") or {}
        code = row.get("current_city_code") or derived.get("code")
        label = (
            frozen.get("knowledge", {}).get("region_paths", {}).get(code)
            or row.get("current_location_raw")
            or row.get("current_location")
            or derived.get("label")
        )
        if label:
            return {
                "code": code,
                "label": label,
                "source": {
                    "resume_id": owner,
                    "revision": revision,
                    "source_type": "resume_basic",
                    "record_id": str(row["id"]),
                    "snippet": (derived.get("quote") or derived.get("label") or label)[
                        :500
                    ],
                },
            }
    return None


def occupational_facts(frozen, dimensions, assessed_at) -> OccupationalFacts:
    facts = OccupationalFacts.model_validate(
        {
            "classificationRuleVersion": EXPERIENCE_CLASSIFICATION_VERSION,
            **experience_facts(frozen, dimensions, assessed_at),
            "credentials": credential_facts(frozen, assessed_at),
            "jobIntentOptions": intent_facts(frozen),
            "currentLocation": _current_location(frozen),
        }
    )
    revisions = {str(row["resume_id"]): row["revision"] for row in frozen["sources"]}
    source_rows = {
        (table, str(row["resume_id"]), str(row["id"])): row
        for table, rows in frozen["facts"].items()
        for row in rows
    }
    for source in chain(
        (item.source for item in facts.experiences),
        (item.parent_work for item in facts.experiences if item.parent_work),
        (source for item in facts.industry_durations for source in item.sources),
        (item.source for item in facts.credentials),
        (item.source for item in facts.job_intent_options),
        ([facts.current_location.source] if facts.current_location else []),
    ):
        key = source.source_type, source.resume_id, source.record_id
        row = source_rows.get(key)
        if row is None or source.revision != revisions.get(source.resume_id):
            raise ValueError("职业事实的来源必须属于本次发布的简历版本")
        expected_supplement = row.get("supplement_id")
        if source.supplement_id != (
            str(expected_supplement) if expected_supplement else None
        ):
            raise ValueError("职业事实的采纳记录必须属于本次冻结的来源")
    return facts
