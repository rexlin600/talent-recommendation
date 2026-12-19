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

from app.common.util.project_industry_context import employer_nature_label
from app.common.util.resume_text_util import (
    is_employer_placeholder,
    resume_lookup_key,
    resume_text,
)
from app.models.knowledge import CATALOGS, Catalog
from app.schemas.resume.profile import ResumeProfile
from app.services.knowledge.occupational_terms import same_skill_spelling

_REGION_CATALOG = CATALOGS["region"]
_OPTIONAL_CATALOGS = (_REGION_CATALOG,)
_CURRENT_LOCATION_DISTANCE = re.compile(
    r"\s*\(\s*(?:住址)?距工作地[约<>≤≥\d.\s]*(?:km|公里|米)\)$|\s+住址距工作地\s*[\d.]+\s*(?:km|公里|米)\)?$"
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


def major_catalog_kinds(education_level: int | None) -> set[str] | None:
    return (
        _EDUCATION_CATALOG.get(education_level) if education_level is not None else None
    )


def _qualifiers(row, catalog):
    if catalog == "major":
        return major_catalog_kinds(getattr(row, "education_level", None))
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


def _links(
    profile: ResumeProfile, *, include_employer_nature: bool = False
) -> list[_Link]:
    result = []
    for section in _MAPPING_FIELDS:
        for index, row in enumerate(getattr(profile, section)):
            for original_key, reference_key, catalog, qualifiers in mapped_fields(
                section, row
            ):
                original = getattr(row, original_key)
                if (
                    catalog == "industry"
                    and employer_nature_label(original)
                    and not include_employer_nature
                ):
                    continue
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
    result.extend(
        _Link(
            item,
            code_field,
            raw,
            catalog,
            None,
            f"{prefix}.{to_camel(code_field)}",
            f"{prefix}.{to_camel(value_field)}",
        )
        for catalog, prefix, item, value_field, code_field in _demographic_fields(
            profile
        )
        if (raw := _source_value(item, value_field)) or getattr(item, code_field)
    )
    return result


def _demographic_fields(profile: ResumeProfile):
    yield "region", "basic", profile.basic, "current_location", "current_city_code"
    for index, intent in enumerate(profile.intents):
        yield (
            "region",
            f"intents.{index}",
            intent,
            "expected_city",
            "expected_city_code",
        )


def _set_standard_text(
    item: BaseModel,
    value_field: str,
    code_field: str,
    code: str | None,
    label: str | None,
):
    setattr(item, f"{value_field}_raw", _source_value(item, value_field))
    setattr(item, value_field, label)
    setattr(item, code_field, code)


def write_reviewed_demographics(profile, paths, code, label):
    """Apply a reviewed binding to the addressed rows, preserving the source phrase."""
    for _, prefix, item, value_field, code_field in _demographic_fields(profile):
        if f"{prefix}.{to_camel(code_field)}" in paths:
            _set_standard_text(item, value_field, code_field, code, label)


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
    if not key or any(separator in key for separator in "、,;|[]()【】"):
        return ()
    parts = tuple(re.split(r"\s*[/–—-]\s*|\s+", key))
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
    connection: Connection,
    profile: ResumeProfile,
    reviewed: dict[str, str | None] | None = None,
) -> ResumeProfile:
    """Keep the source text and populate only unambiguous standard names."""
    output = profile.model_copy(deep=True)
    reviews = reviewed or {}
    ethnicity = _source_value(output.basic, "ethnicity")
    if ethnicity is not None or output.basic.ethnicity_code is not None:
        path = "basic.ethnicityCode"
        prior = reviews.get(path)
        from app.common.enums.ethnicity import CODES, NAMES

        code = CODES.get(resume_lookup_key(ethnicity or ""))
        if path in reviews and (prior is None or prior in NAMES):
            code = prior
        _set_standard_text(
            output.basic, "ethnicity", "ethnicity_code", code, NAMES.get(code)
        )

    locations = []
    region_names = set()
    reviewed_codes = set()
    for catalog, prefix, item, value_field, code_field in _demographic_fields(output):
        if catalog != "region":
            continue
        original = _source_value(item, value_field)
        if original is not None or getattr(item, code_field) is not None:
            key = _region_lookup_key(original, value_field)
            path = _region_path(key)
            region_names.update(path)
            if path:
                region_names.add(key)
            review_path = f"{prefix}.{to_camel(code_field)}"
            if code := reviews.get(review_path):
                reviewed_codes.add(code)
            locations.append((item, value_field, code_field, path, key, review_path))
    if locations:
        entries = (
            _catalog_entries(
                connection,
                _REGION_CATALOG,
                names=region_names,
                references=reviewed_codes,
            )
            if region_names or reviewed_codes
            else []
        )
        labels = {entry["region_code"]: entry["region_name"] for entry in entries}
        for item, value_field, code_field, path, key, review_path in locations:
            reviewed_code = reviews.get(review_path)
            if review_path in reviews and (
                reviewed_code is None or reviewed_code in labels
            ):
                code = reviewed_code
            else:
                code = _select_region_reference(path, entries, key)
            _set_standard_text(item, value_field, code_field, code, labels.get(code))
    return output


def normalize_resume_dictionaries(
    connection: Connection,
    profile: ResumeProfile,
    reviewed: dict[str, str | None] | None = None,
) -> ResumeProfile:
    """Fill verified names and codes from the corresponding source values."""
    output = normalize_resume_demographic_locations(connection, profile, reviewed)
    reviewed = reviewed or {}
    for job in output.work:
        # A manual save or a reviewed legacy parse also enters through this path.
        if is_employer_placeholder(job.company_name):
            job.company_name = None
    for row in (*output.work, *output.projects, *output.intents):
        raw = getattr(row, "industry_name", None) or getattr(
            row, "expected_industry", None
        )
        if employer_nature_label(raw):
            ref = (
                "expected_industry_concept_code"
                if hasattr(row, "expected_industry")
                else "industry_concept_code"
            )
            setattr(row, ref, None)
    by_catalog = defaultdict(list)
    for link in _links(output):
        if link.catalog == "region":
            continue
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
        (result.basic, normalized.basic, "basic", "ethnicity", "ethnicity_code"),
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
            if not getattr(item, code):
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
    result = {}
    from app.common.enums.ethnicity import NAMES

    for profile in profiles:
        code = profile.basic.ethnicity_code
        if code in NAMES:
            result.setdefault("ethnicity", {})[code] = NAMES[code]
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


def selected_resume_regions(
    connection: Connection, profile: ResumeProfile
) -> dict[str, str]:
    """Recognize a manual selection by its code and full enabled region path."""
    selections = {}
    for catalog, prefix, item, value_field, code_field in _demographic_fields(profile):
        if catalog != "region" or getattr(item, f"{value_field}_raw") is not None:
            continue
        if (code := getattr(item, code_field)) and (path := getattr(item, value_field)):
            selections[f"{prefix}.{to_camel(code_field)}"] = (code, path)
    paths = region_dictionary_labels(
        connection, {code for code, _ in selections.values()}
    ).get("regionPath", {})
    return {
        field: code
        for field, (code, path) in selections.items()
        if paths.get(code) == path
    }


def selected_resume_education_terms(
    connection: Connection, profile: ResumeProfile, reviewed: dict[str, str | None]
) -> dict[str, str]:
    """Validate explicit directory choices that supersede earlier reviews."""
    if not reviewed:
        return {}
    candidates = defaultdict(list)
    for link in _links(profile):
        if (
            link.catalog in {"school", "major"}
            and link.path in reviewed
            and (reference := getattr(link.item, link.field))
            and reference != reviewed[link.path]
        ):
            candidates[link.catalog].append((link, reference))

    selections = {}
    for name, choices in candidates.items():
        catalog = CATALOGS[name]
        entries = {
            str(entry[catalog.reference]): entry
            for entry in _catalog_entries(
                connection, catalog, references={reference for _, reference in choices}
            )
        }
        for link, reference in choices:
            entry = entries.get(reference)
            if (
                entry
                and entry[catalog.label] == link.original
                and _is_active_reference(catalog, link, (entry,), reference)
            ):
                selections[link.path] = reference
    return selections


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


def _literal_skill(catalog, link, entry):
    return (
        catalog.qualifier == "skill_kind"
        and any(
            isinstance(v, str)
            and resume_lookup_key(v) == resume_lookup_key(link.original or "")
            for v in (entry[catalog.label], *(entry.get("aliases") or ()))
        )
        and same_skill_spelling(
            link.original, entry[catalog.label], entry["skill_kind"], link.qualifier
        )
    )


def _is_active_reference(
    catalog: Catalog, link: _Link, entries, reference: str
) -> bool:
    qualifiers = {resume_lookup_key(value) for value in link.qualifier or ()}
    return any(
        str(entry[catalog.reference]) == reference
        and (
            not qualifiers
            or resume_lookup_key(entry[catalog.qualifier] or "") in qualifiers
            or _literal_skill(catalog, link, entry)
        )
        for entry in entries
    )


def _select_reference(
    catalog: Catalog, link: _Link, entries, current: str | None
) -> str | None:
    key = resume_lookup_key(link.original or "")
    qualifier = {resume_lookup_key(value) for value in link.qualifier or ()}
    exact, alias, other = set(), set(), set()
    for entry in entries:
        if (
            qualifier
            and resume_lookup_key(entry[catalog.qualifier] or "") not in qualifier
        ):
            if _literal_skill(catalog, link, entry):
                other.add(str(entry[catalog.reference]))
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
    matches = exact or alias or other
    if current in matches:
        return current
    return next(iter(matches)) if len(matches) == 1 else None


def _select_region_reference(path: tuple[str, ...], entries, key: str) -> str | None:
    if not path:
        return None
    if len(path) == 1:
        names = {
            entry["region_code"]
            for entry in entries
            if key == resume_lookup_key(entry["region_name"])
        }
        if names:
            return next(iter(names)) if len(names) == 1 else None
    candidates = None
    for part in path:
        candidates = {
            entry["region_code"]
            for entry in entries
            if (candidates is None or entry["parent_code"] in candidates)
            and part in _entry_names(entry, "region_name")
        }
        if not candidates:
            break
    if candidates:
        return next(iter(candidates)) if len(candidates) == 1 else None
    full_matches = {
        entry["region_code"]
        for entry in entries
        if key in _entry_names(entry, "region_name")
    }
    return next(iter(full_matches)) if len(full_matches) == 1 else None


def _entry_names(entry, label_field: str) -> set[str]:
    aliases = entry["aliases"] if isinstance(entry["aliases"], list) else ()
    return {
        resume_lookup_key(name)
        for name in (entry[label_field], *aliases)
        if isinstance(name, str)
    }
