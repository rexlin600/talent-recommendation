"""Attach unambiguous references from enabled knowledge base entries."""

import json
import re
from collections import defaultdict
from dataclasses import dataclass

from pydantic import BaseModel
from pydantic.alias_generators import to_camel
from sqlalchemy import (
    JSON,
    String,
    cast,
    column,
    func,
    inspect,
    literal,
    or_,
    select,
    table,
)
from sqlalchemy.dialects.mysql import JSON as MySQLJSON
from sqlalchemy.engine import Connection

from app.common.util.resume_text_util import resume_lookup_key, resume_text
from app.models.knowledge import CATALOGS, Catalog
from app.schemas.resume.profile import ResumeProfile

_REGION_CATALOG = Catalog("kb_region", "region_code", "region_name")
_ETHNICITY_CATALOG = Catalog("kb_ethnicity", "ethnicity_name", "ethnicity_name")
_OPTIONAL_CATALOGS = (_REGION_CATALOG, _ETHNICITY_CATALOG)
_CURRENT_LOCATION_DISTANCE = re.compile(
    r"\s*\(\s*住址距工作地[^()]*\)$|\s+住址距工作地\s*[\d.]+\s*(?:km|公里|米)\)?$"
)

_EDUCATION_CATALOG = {
    1: {"中职"},
    2: {"高职专科", "专科"},
    3: {"本科", "职业本科"},
    4: {"硕士", "研究生"},
    5: {"博士", "研究生"},
}


_WORK_FIELDS = (
    ("company_name", "company_id", "company"),
    ("position_title", "position_concept_code", "position"),
    ("industry_name", "industry_concept_code", "industry"),
    ("function_name", "function_concept_code", "function"),
)
_MAPPING_FIELDS = {
    "education": (
        ("school_name", "school_id", "school"),
        ("major_name", "major_concept_code", "major"),
    ),
    "work": _WORK_FIELDS,
    "projects": _WORK_FIELDS,
    "intents": (
        ("expected_title", "expected_position_concept_code", "position"),
        ("expected_industry", "expected_industry_concept_code", "industry"),
        ("expected_function", "expected_function_concept_code", "function"),
    ),
    "certificates": (("certificate_name", "certificate_id", "certificate"),),
    "skills": (("skill_name", "concept_code", "skill"),),
    "languages": (("language_name", "concept_code", "language"),),
}


@dataclass
class _Link:
    item: BaseModel
    field: str
    original: str | None
    catalog: str
    qualifier: set[str] | None
    path: str
    source_field: str


def _qualifiers(row, catalog):
    if catalog == "major":
        return _EDUCATION_CATALOG.get(getattr(row, "education_level", None))
    if catalog == "skill":
        return (
            {"TOOL"} if getattr(row, "skill_type", None) == 2 else {"SKILL", "METHOD"}
        )
    if catalog == "certificate" and getattr(row, "issuer_name", None):
        return {row.issuer_name}
    return None


def mapped_fields(section, row):
    """The raw field, destination and permitted catalog classes for one résumé row."""
    for raw, dest, catalog in _MAPPING_FIELDS.get(section, ()):
        yield raw, dest, catalog, _qualifiers(row, catalog)


def _links(profile: ResumeProfile) -> list[_Link]:
    result = []
    for section in _MAPPING_FIELDS:
        for index, row in enumerate(getattr(profile, section)):
            for original_key, reference_key, catalog, qualifiers in mapped_fields(
                section, row
            ):
                original = getattr(row, original_key)
                if not original and not getattr(row, reference_key):
                    continue
                prefix = f"{section}.{index}."
                result.append(
                    _Link(
                        row,
                        reference_key,
                        original,
                        catalog,
                        qualifiers,
                        prefix + to_camel(reference_key),
                        prefix + to_camel(original_key),
                    )
                )
    return result


def _region_fields(profile: ResumeProfile):
    yield profile.basic, "current_location", "current_city_code"
    for intent in profile.intents:
        yield intent, "expected_city", "expected_city_code"


def _source_value(item: BaseModel, field: str) -> str | None:
    raw = getattr(item, f"{field}_raw")
    return raw if raw is not None else getattr(item, field)


def _region_lookup_key(value: str | None, field: str) -> str:
    key = resume_lookup_key(value or "")
    if field == "current_location":
        key = _CURRENT_LOCATION_DISTANCE.sub("", key).strip()
    if (key[:1], key[-1:]) in (("[", "]"), ("(", ")"), ("【", "】")):
        key = key[1:-1].strip()
    return key


def _region_path(key: str) -> tuple[str, ...]:
    if not key or any(separator in key for separator in "、,;/|[]()【】"):
        return ()
    parts = tuple(re.split(r"\s*[-–—]\s*|\s+", key))
    return parts if len(parts) <= 3 and all(parts) else ()


def _catalog_entries(
    connection: Connection, catalog: Catalog, links=(), *, names=(), references=()
):
    if catalog in _OPTIONAL_CATALOGS and not inspect(connection).has_table(
        catalog.name
    ):
        return []
    columns = [
        column("id"),
        column(catalog.label),
        column("aliases", JSON),
        column("is_deleted"),
        column("state"),
    ]
    if catalog.reference not in ("id", catalog.label):
        columns.append(column(catalog.reference))
    if catalog.qualifier:
        columns.append(column(catalog.qualifier))
    if catalog is _REGION_CATALOG:
        columns.append(column("parent_code"))
    kb = table(catalog.name, *columns)
    names = set(names) | {
        name
        for link in links
        if link.original
        for name in (link.original, resume_text(link.original).strip())
    }
    aliases = {resume_lookup_key(name) for name in names}
    references = set(references) | {
        value for link in links if (value := getattr(link.item, link.field))
    }
    if catalog.reference == "id":
        references = {int(value) for value in references}
    conditions = []
    if names:
        conditions.extend(
            (
                kb.c[catalog.label].in_(sorted(names | aliases)),
                func.json_overlaps(
                    cast(func.lower(cast(kb.c.aliases, String)), MySQLJSON),
                    cast(
                        literal(
                            json.dumps(sorted(aliases), ensure_ascii=False), String()
                        ),
                        MySQLJSON,
                    ),
                ),
            )
        )
    if references:
        conditions.append(kb.c[catalog.reference].in_(sorted(references)))
    if not conditions:
        return []
    stmt = select(kb).where(kb.c.is_deleted == 0, kb.c.state == 1, or_(*conditions))
    return connection.execute(stmt).mappings().all()


def normalize_resume_demographic_locations(
    connection: Connection, profile: ResumeProfile
) -> ResumeProfile:
    """Keep the source text and populate only unambiguous standard names."""
    output = profile.model_copy(deep=True)
    ethnicity = _source_value(output.basic, "ethnicity")
    if ethnicity is not None:
        ethnicity_key = resume_lookup_key(ethnicity)
        entries = (
            _catalog_entries(connection, _ETHNICITY_CATALOG, names={ethnicity_key})
            if ethnicity_key
            else []
        )
        names = {
            entry["ethnicity_name"]
            for entry in entries
            if ethnicity_key in _entry_names(entry, "ethnicity_name")
        }
        output.basic.ethnicity_raw = ethnicity
        output.basic.ethnicity = next(iter(names)) if len(names) == 1 else None

    locations = []
    region_names = set()
    for item, value_field, code_field in _region_fields(output):
        original = _source_value(item, value_field)
        if original is not None or getattr(item, code_field) is not None:
            path = _region_path(_region_lookup_key(original, value_field))
            region_names.update(path)
            locations.append((item, value_field, code_field, original, path))
    if locations:
        entries = (
            _catalog_entries(connection, _REGION_CATALOG, names=region_names)
            if region_names
            else []
        )
        labels = {entry["region_code"]: entry["region_name"] for entry in entries}
        for item, value_field, code_field, original, path in locations:
            code = _select_region_reference(path, entries)
            setattr(item, f"{value_field}_raw", original)
            setattr(item, value_field, labels.get(code))
            setattr(item, code_field, code)
    return output


def normalize_resume_dictionaries(
    connection: Connection,
    profile: ResumeProfile,
    reviewed: dict[str, str | None] | None = None,
) -> ResumeProfile:
    """Fill verified names and codes from the corresponding source values."""
    output = normalize_resume_demographic_locations(connection, profile)
    reviewed = reviewed or {}
    by_catalog = defaultdict(list)
    for link in _links(output):
        if link.path in reviewed:
            setattr(link.item, link.field, reviewed[link.path])
        by_catalog[link.catalog].append(link)
    for name, links in by_catalog.items():
        catalog = CATALOGS[name]
        entries = _catalog_entries(connection, catalog, links)
        for link in links:
            current = getattr(link.item, link.field)
            if link.path in reviewed and (
                current is None or _is_active_reference(catalog, link, entries, current)
            ):
                continue
            resolved = _select_reference(catalog, link, entries, current)
            setattr(link.item, link.field, resolved)
    return output


def normalize_backfill_dictionaries(connection, profile, filled, reviewed):
    """Resolve dictionary links only for source fields accepted by this reparse."""
    added = set(filled)
    normalized = normalize_resume_dictionaries(connection, profile, reviewed)
    result = profile.model_copy(deep=True)
    resolved = {
        link.path: getattr(link.item, link.field) for link in _links(normalized)
    }
    for link in _links(result):
        if link.source_field in added and not getattr(link.item, link.field):
            setattr(link.item, link.field, resolved.get(link.path))
    groups = [
        (result.basic, normalized.basic, "basic", "ethnicity", None),
        (
            result.basic,
            normalized.basic,
            "basic",
            "current_location",
            "current_city_code",
        ),
    ]
    for index, (item, norm) in enumerate(zip(result.intents, normalized.intents)):
        groups.append(
            (item, norm, f"intents.{index}", "expected_city", "expected_city_code")
        )
    for item, norm, prefix, field, code in groups:
        path = f"{prefix}.{to_camel(field)}"
        if path in added or f"{path}Raw" in added:
            if not getattr(item, field) or path in added:
                setattr(item, field, getattr(norm, field))
            setattr(item, f"{field}_raw", getattr(norm, f"{field}_raw"))
            if code and not getattr(item, code):
                setattr(item, code, getattr(norm, code))
    return result


def resume_dictionary_labels(
    connection: Connection, *profiles: ResumeProfile
) -> dict[str, dict[str, str]]:
    by_catalog = defaultdict(set)
    for profile in profiles:
        for link in _links(profile):
            if reference := getattr(link.item, link.field):
                by_catalog[link.catalog].add(reference)
        for item, _, code_field in _region_fields(profile):
            if reference := getattr(item, code_field):
                by_catalog["region"].add(reference)
    result = {}
    for name, references in by_catalog.items():
        if name == "region":
            result.update(region_dictionary_labels(connection, references))
            continue
        catalog = CATALOGS[name]
        kb = table(catalog.name, column(catalog.reference), column(catalog.label))
        reference, label = kb.c[catalog.reference], kb.c[catalog.label]
        values = (
            [int(value) for value in references]
            if catalog.reference == "id"
            else sorted(references)
        )
        result[name] = {
            str(key): value
            for key, value in connection.execute(
                select(reference, label).where(reference.in_(values))
            )
        }
    return result


def region_dictionary_labels(
    connection: Connection, references: set[str]
) -> dict[str, dict[str, str]]:
    if not references or not inspect(connection).has_table(_REGION_CATALOG.name):
        return {}
    kb = table(
        _REGION_CATALOG.name,
        column("region_code"),
        column("region_name"),
        column("parent_code"),
        column("level_no"),
        column("state"),
        column("is_deleted"),
    )
    regions = {}
    queried = set()
    pending = references
    # Follow the stored parents in batches across the three supported levels.
    for _ in range(3):
        if not pending:
            break
        entries = (
            connection.execute(select(kb).where(kb.c.region_code.in_(sorted(pending))))
            .mappings()
            .all()
        )
        regions.update((entry["region_code"], entry) for entry in entries)
        queried.update(pending)
        pending = {
            entry["parent_code"] for entry in entries if entry["parent_code"]
        } - queried

    paths = {}
    for entry in sorted(regions.values(), key=lambda entry: entry["level_no"]):
        if entry["state"] != 1 or entry["is_deleted"]:
            continue
        code = entry["region_code"]
        name = entry["region_name"]
        parent = entry["parent_code"]
        if entry["level_no"] == 1 and parent is None:
            paths[code] = name
        elif parent in paths and regions[parent]["level_no"] < entry["level_no"]:
            paths[code] = f"{paths[parent]}/{name}"

    labels = {
        code: regions[code]["region_name"]
        for code in sorted(references)
        if code in regions
    }
    result = {"region": labels}
    if resolved := {code: paths[code] for code in labels if code in paths}:
        result["regionPath"] = resolved
    return result


def _is_active_reference(
    catalog: Catalog, link: _Link, entries, reference: str
) -> bool:
    qualifiers = {resume_lookup_key(value) for value in link.qualifier or ()}
    return any(
        str(entry[catalog.reference]) == reference
        and (
            not qualifiers
            or resume_lookup_key(entry[catalog.qualifier] or "") in qualifiers
        )
        for entry in entries
    )


def _select_reference(
    catalog: Catalog, link: _Link, entries, current: str | None
) -> str | None:
    key = resume_lookup_key(link.original or "")
    qualifier = {resume_lookup_key(value) for value in link.qualifier or ()}
    exact, alias = set(), set()
    for entry in entries:
        if (
            qualifier
            and resume_lookup_key(entry[catalog.qualifier] or "") not in qualifier
        ):
            continue
        reference = str(entry[catalog.reference])
        if not key and reference == current:
            return current
        label = resume_lookup_key(entry[catalog.label])
        aliases = entry["aliases"] if isinstance(entry["aliases"], list) else ()
        if key and label == key:
            exact.add(reference)
        elif key and any(
            resume_lookup_key(name) == key for name in aliases if isinstance(name, str)
        ):
            alias.add(reference)
    matches = exact or alias
    if current in matches:
        return current
    return next(iter(matches)) if len(matches) == 1 else None


def _select_region_reference(path: tuple[str, ...], entries) -> str | None:
    candidates = None
    for part in path:
        candidates = {
            entry["region_code"]
            for entry in entries
            if (candidates is None or entry["parent_code"] in candidates)
            and part in _entry_names(entry, "region_name")
        }
        if not candidates:
            return None
    return next(iter(candidates)) if candidates and len(candidates) == 1 else None


def _entry_names(entry, label_field: str) -> set[str]:
    aliases = entry["aliases"] if isinstance(entry["aliases"], list) else ()
    return {
        resume_lookup_key(name)
        for name in (entry[label_field], *aliases)
        if isinstance(name, str)
    }
