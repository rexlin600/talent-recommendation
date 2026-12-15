"""Resolve job facts against the same active knowledge catalogs as talent profiles."""

import re
from collections import defaultdict

from sqlalchemy import JSON, column, select, table

from app.common.util.resume_text_util import resume_lookup_key
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.models.knowledge import CATALOGS
from app.services.resume.dictionary import _catalog_entries, _entry_names

_MUNICIPALITIES = {"110000", "120000", "310000", "500000"}


_REGION = table(
    "kb_region",
    column("region_code"),
    column("region_name"),
    column("parent_code"),
    column("aliases", JSON),
    column("is_deleted"),
    column("state"),
)


def work_area_city_code(address):
    """Use the city, including municipalities and province-administered cities."""
    province = address.get("province_code")
    code = address.get("city_code") or address.get("district_code")
    if not code or province in _MUNICIPALITIES:
        return province
    if len(code) == 6 and code.isdigit():
        if code[:2] + "0000" in _MUNICIPALITIES:
            return code[:2] + "0000"
        if code[2:4] != "90":
            return code[:4] + "00"
    return code


def job_standard_label(connection, catalog_name, concept_code):
    if not concept_code:
        return None
    catalog = CATALOGS[catalog_name]
    entries = _catalog_entries(connection, catalog, references=(concept_code,))
    return entries[0][catalog.label] if entries else None


def resolve_job_industry_name(connection, concept_code):
    return job_standard_label(connection, "industry", concept_code)


def validate_job_standard_fields(connection, fields):
    for kind, name_key, code_key in (
        ("position", "standard_title", "title_concept_code"),
        ("industry", "standard_industry", "industry_concept_code"),
    ):
        name_added = name_key in fields
        name = fields.pop(name_key, None)
        code_added = code_key in fields
        code = fields.get(code_key)
        matches = _matching_entries(connection, kind, name) if name else []
        if name and (
            len(matches) != 1
            or code is not None
            and matches[0][CATALOGS[kind].reference] != code
        ):
            raise BusinessError(
                ErrorCode.INVALID_REQUEST,
                "标准岗位或行业名称无法唯一匹配知识库，请核对名称和编码。",
            )
        if code and not job_standard_label(connection, kind, code):
            raise BusinessError(
                ErrorCode.INVALID_REQUEST, "填写的标准岗位或行业编码不在生效知识库中。"
            )
        if name:
            fields[code_key] = matches[0][CATALOGS[kind].reference]
        elif name_added and not code_added:
            fields[code_key] = None


def _matching_entries(connection, catalog_name, name):
    catalog = CATALOGS[catalog_name]
    key = resume_lookup_key(name)
    entries = [
        entry
        for entry in _catalog_entries(connection, catalog, names=(name,))
        if key in _entry_names(entry, catalog.label)
    ]
    return [
        entry for entry in entries if key == resume_lookup_key(entry[catalog.label])
    ] or entries


def _linked_industries(connection, catalog_name, reference):
    catalog = CATALOGS[catalog_name]
    lookup = table(
        catalog.name, column(catalog.reference), column("industry_json", JSON)
    )
    return (
        connection.scalar(
            select(lookup.c.industry_json).where(
                lookup.c[catalog.reference] == reference
            )
        )
        or []
    )


def _resolve_industry(connection, profile, industry_names):
    if profile.get("industry_concept_code"):
        return
    catalog = CATALOGS["industry"]
    if industry_names:
        # Explicit industry evidence takes precedence, including ambiguous or unmapped wording.
        choices = {
            row[catalog.reference]
            for name in industry_names
            for row in _matching_entries(connection, "industry", name)
        }
        if len(choices) == 1:
            profile["industry_concept_code"] = choices.pop()
        return
    company = profile.get("company_name")
    position = profile.get("title_concept_code")
    company_refs = (
        _matching_entries(connection, "company", company)
        if company and company != "未提及"
        else []
    )
    company_codes = (
        set(_linked_industries(connection, "company", company_refs[0]["id"]))
        if len(company_refs) == 1
        else set()
    )
    position_codes = (
        set(_linked_industries(connection, "position", position)) if position else set()
    )
    choices = (
        company_codes & position_codes
        if company_codes and position_codes
        else company_codes or position_codes
    )
    active = _catalog_entries(connection, catalog, references=choices)
    if len(active) == 1:
        profile["industry_concept_code"] = active[0][catalog.reference]


class JobRegions:
    """Resolve a location's administrative hierarchy without guessing ambiguous districts."""

    def __init__(self, connection):
        self.regions = {
            row["region_code"]: row
            for row in connection.execute(
                select(_REGION).where(_REGION.c.state == 1, _REGION.c.is_deleted == 0)
            ).mappings()
        }
        aliases = defaultdict(set)
        for code, row in self.regions.items():
            for label in _entry_names(row, "region_name"):
                aliases[label].add(code)
        self.aliases = aliases
        self.prefix = (
            re.compile(
                "|".join(
                    re.escape(label)
                    for label in sorted(aliases, key=lambda label: (-len(label), label))
                )
            )
            if aliases
            else None
        )

    def _path(self, code):
        rows = []
        while code in self.regions and len(rows) < 8:
            row = self.regions[code]
            rows.append(row)
            code = row["parent_code"]
        return rows[::-1]

    def _targets(self, text):
        text = resume_lookup_key(text)
        parts = re.split(r"[/\s]+", text)
        if all(part in self.aliases for part in parts):
            matches = self.aliases[parts[-1]]
            if len(parts) == 1:
                exact = {
                    code
                    for code in matches
                    if resume_lookup_key(self.regions[code]["region_name"]) == text
                }
                return exact or set(matches)
            return {
                code
                for code in matches
                if all(
                    any(
                        part in _entry_names(row, "region_name")
                        for row in self._path(code)
                    )
                    for part in parts[:-1]
                )
            }
        matches = set()
        if self.prefix:
            start = 0
            ancestors = set()
            while found := self.prefix.match(text, start):
                matches = {
                    code
                    for code in self.aliases[found[0]]
                    if not ancestors
                    or ancestors.intersection(
                        row["region_code"] for row in self._path(code)
                    )
                }
                if not matches:
                    return ancestors
                start = found.end()
                ancestors = matches
        return matches

    def resolve(self, row):
        explicit = {
            value
            for field in ("province_code", "city_code", "district_code")
            if (value := row.get(field)) in self.regions
        }
        component_fields = ("province_name", "city_name", "district_name")
        label = (
            "/".join(str(row[key]).strip() for key in component_fields if row.get(key))
            or row.get("work_city")
            or ""
        )
        if label:
            row["work_city"] = label
        if label and not any(row.get(key) for key in component_fields):
            parts = label.split("/", maxsplit=2)
            if len(parts) > 1:
                row.update(zip(component_fields, parts, strict=False))
            else:
                field = (
                    "district_name"
                    if row.get("district_code") or label.endswith(("区", "县", "旗"))
                    else "province_name"
                    if row.get("province_code") or label.endswith(("省", "自治区"))
                    else "city_name"
                )
                row[field] = label
        original = row.get("location_text") or ""
        from_label = self._targets(label) if label else set()
        from_original = self._targets(original) if original else set()
        candidates = from_original | from_label | explicit
        compatible = {
            code
            for code in candidates
            if all(
                not group
                or group.intersection(
                    ancestor["region_code"] for ancestor in self._path(code)
                )
                for group in (from_label, from_original, *({code} for code in explicit))
            )
        }
        deepest = [
            code
            for code in compatible
            if not any(
                code != alternative
                and any(item["region_code"] == code for item in self._path(alternative))
                for alternative in compatible
            )
        ]
        if len(deepest) != 1:
            return
        selected = self._path(deepest[0])
        if not selected:
            return
        province = selected[0]
        municipality = province["region_code"] in _MUNICIPALITIES
        city = next(
            (part for part in selected[1:] if part["region_code"].endswith("00")),
            None,
        )
        district = (
            selected[-1] if not selected[-1]["region_code"].endswith("00") else None
        )
        province_name = (
            province["region_name"].removesuffix("市")
            if municipality
            else province["region_name"]
        )
        city_name = city["region_name"] if city else None
        if municipality and (
            district
            or city
            or province["region_name"] in label
            or province["region_name"] in original
        ):
            city_name = province["region_name"]
        row["province_name"] = province_name
        row["city_name"] = city_name
        row["district_name"] = district["region_name"] if district else None
        row["province_code"] = province["region_code"]
        row["city_code"] = (
            city["region_code"]
            if city
            else province["region_code"]
            if city_name
            else None
        )
        row["district_code"] = district["region_code"] if district else None
        row["work_city"] = "/".join(
            name
            for name in (
                province_name,
                city_name,
                district["region_name"] if district else None,
            )
            if name
        )
        if original and not row.get("address_detail"):
            compact = resume_lookup_key(original).replace("/", "").replace(" ", "")
            if (
                compact
                and self._targets(original)
                and not self._is_admin_name(compact, selected)
            ):
                row["address_detail"] = original

    @staticmethod
    def _is_admin_name(value, path):
        names = {""}
        for row in path:
            names |= {
                stem + part
                for stem in names
                for part in _entry_names(row, "region_name")
            }
        return value in names


def resolve_job_fields(
    connection, profile, details, *, industry_names=(), regions=None
):
    title = profile.get("title")
    if title and not profile.get("title_concept_code"):
        entries = _matching_entries(connection, "position", title)
        if len(entries) == 1:
            profile["title_concept_code"] = entries[0]["concept_code"]
    industry_names = tuple(dict.fromkeys(name for name in industry_names if name)) or (
        (profile["industry_name"],) if profile.get("industry_name") else ()
    )
    if industry_names:
        profile.setdefault("industry_name", industry_names[0][:192])
    _resolve_industry(connection, profile, industry_names)
    locations = details.get("job_work_address")
    if locations:
        regions = regions or JobRegions(connection)
        for row in locations:
            regions.resolve(row)
        first = min(locations, key=lambda row: row["sort_order"])
        profile["work_city"] = first.get("work_city")
        profile["work_city_code"] = first.get("city_code")
