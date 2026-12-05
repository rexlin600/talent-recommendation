"""Resolve exact, active job terms while keeping the original wording."""

from collections import defaultdict

from app.common.util.resume_text_util import resume_lookup_key
from app.models.knowledge import CATALOGS
from app.services.resume.dictionary import _catalog_entries

_REQUIREMENTS = {
    1: ("skill", "SKILL"),
    2: ("skill", "TOOL"),
    3: ("skill", "METHOD"),
    4: ("language", None),
    5: ("certificate", None),
    6: ("industry", None),
    7: ("function", None),
    8: ("skill", "EXPERIENCE"),
    9: ("major", None),
}
_MUNICIPALITIES = {"110000", "120000", "310000", "500000"}


def resolve_job_industry_name(connection, concept_code):
    if not concept_code:
        return None
    catalog = CATALOGS["industry"]
    entries = _catalog_entries(connection, catalog, references=(concept_code,))
    return entries[0][catalog.label] if entries else None


def resolve_job_fields(connection, profile, details):
    targets = defaultdict(list)
    for catalog, name_field, ref in (
        ("position", "title", "title_concept_code"),
        ("company", "company_name", "company_id"),
        ("region", "work_city", "work_city_code"),
    ):
        if profile.get(name_field) and not profile.get(ref):
            targets[catalog].append((profile, profile[name_field], ref, None))
    for row in details.get("job_requirement", ()):
        spec = _REQUIREMENTS.get(row.get("requirement_type"))
        if spec and row.get("requirement_name"):
            catalog, qualifier = spec
            ref = "certificate_id" if catalog == "certificate" else "concept_code"
            if not row.get(ref):
                targets[catalog].append((row, row["requirement_name"], ref, qualifier))
    locations = details.get("job_work_location", ())
    for row in locations:
        if row.get("location_text") and not row.get("city_code"):
            targets["region"].append((row, row["location_text"], "city_code", None))
    for catalog_name, fields in targets.items():
        catalog = CATALOGS[catalog_name]
        entries = _catalog_entries(
            connection, catalog, names={name for _, name, _, _ in fields}
        )
        for row, name, field, qualifier in fields:
            key = resume_lookup_key(name)
            options = {
                entry[catalog.reference]
                for entry in entries
                if (qualifier is None or entry[catalog.qualifier] == qualifier)
                and key
                in {
                    resume_lookup_key(value)
                    for value in (entry[catalog.label], *(entry["aliases"] or []))
                    if isinstance(value, str)
                }
                and (
                    catalog_name != "region"
                    or entry["region_code"] in _MUNICIPALITIES
                    or entry["region_code"].endswith("00")
                    and entry["parent_code"] is not None
                )
            }
            if len(options) == 1:
                row[field] = options.pop()
    if (
        len(locations) == 1
        and not profile.get("work_city")
        and locations[0].get("city_code")
    ):
        profile["work_city"] = locations[0]["location_text"]
        profile["work_city_code"] = locations[0]["city_code"]
