"""Collect the actual source terms before generating any of the seven dimensions."""

from dataclasses import asdict
from types import SimpleNamespace

from pydantic.alias_generators import to_camel

from app.common.util.people_actions import MANAGEMENT, people_actions
from app.common.util.project_industry_context import (
    explicit_project_industries,
    work_industry_contexts,
)
from app.common.util.resume_text_util import resume_lookup_key
from app.services.resume.dictionary import mapped_fields
from app.services.resume.portrait_mapping import PortraitTerm, resolve_portrait_terms
from app.services.talent.profile_dimensions import (
    PROJECT,
    WORK,
    skill_mentions,
)
from app.services.talent.profile_features import management_actions

_SECTIONS = {
    WORK: "work",
    PROJECT: "projects",
    "resume_intent": "intents",
    "resume_education": "education",
    "resume_certificate": "certificates",
    "resume_skill": "skills",
    "resume_language": "languages",
}
_SKILL_KINDS = ("METHOD", "SKILL", "TOOL")


def resolve_fact_fields(connection, frozen):
    """Bind exact results into the frozen copy and keep the candidates for publication."""
    bindings = []
    terms = {}

    def add(
        table,
        row,
        catalog,
        name,
        field,
        *,
        quote,
        choices=(),
        key=None,
        reference=None,
        resume_field=None,
    ):
        if key is None:
            reference = row.get(field)
        term = PortraitTerm(
            catalog=catalog,
            original=name,
            source_type=table,
            source_record_id=row["id"],
            source_resume_id=row["resume_id"],
            context=quote[:256],
            qualifiers=tuple(sorted(choices or ())),
            reference=str(reference) if reference else None,
            resume_field=resume_field,
        )
        path = term.path
        terms.setdefault(path, term)
        bindings.append((row, field, key, path))

    declared = {}
    for table, rows in frozen["facts"].items():
        for row in rows:
            for raw, field, catalog, choices in mapped_fields(
                _SECTIONS.get(table), SimpleNamespace(**row)
            ):
                name = row.get(raw)
                if catalog == "position" and not name and table in (WORK, PROJECT):
                    name = row.get("role_name")
                if not name:
                    continue
                context = (
                    row.get("project_name")
                    or row.get("company_name")
                    or row.get("school_name")
                    or name
                )
                add(
                    table,
                    row,
                    catalog,
                    name,
                    field,
                    quote=context,
                    choices=choices,
                    resume_field=f"{_SECTIONS[table]}.{to_camel(field)}"
                    if row.get(raw)
                    else None,
                )
                if catalog == "skill" and row.get(field):
                    declared.setdefault(resume_lookup_key(name), set()).add(row[field])
            if table == "resume_basic":
                name = row.get("ethnicity_raw") or row.get("ethnicity")
                if name:
                    add(table, row, "ethnicity", name, "ethnicity_code", quote=name)
            if table not in (WORK, PROJECT):
                continue
            if table == PROJECT or not row.get("industry_name"):
                contexts = (
                    explicit_project_industries(row)
                    if table == PROJECT
                    else work_industry_contexts(row)
                )
                for quote, name in contexts:
                    add(
                        table,
                        row,
                        "industry",
                        name,
                        "context_industry_codes",
                        key=name,
                        quote=quote,
                    )
            for basis, _, quote, _ in management_actions(row):
                if basis == "people_management" and MANAGEMENT in people_actions(quote):
                    add(
                        table,
                        row,
                        "skill",
                        "管理经验",
                        "management_concept_code",
                        quote=quote,
                        choices=("EXPERIENCE",),
                    )
                    break
    for table, row, name, quote, typ, _ in skill_mentions(frozen):
        key = resume_lookup_key(name)
        known = declared.get(key, set())
        add(
            table,
            row,
            "skill",
            name,
            "practice_skill_codes",
            key=key,
            quote=quote,
            choices={2: ("TOOL",), 3: ("METHOD",)}.get(typ, _SKILL_KINDS),
            reference=next(iter(known)) if len(known) == 1 else None,
        )
    shared_origins = {}
    resolved = resolve_portrait_terms(
        connection,
        frozen["talent_id"],
        list(terms.values()),
        shared_origins=shared_origins,
    )
    by_path = dict(zip(terms, resolved, strict=True))
    for row, field, key, path in bindings:
        reference = by_path[path]
        if key is not None:
            row.setdefault(field, {})[key] = reference
        elif reference and field in {"company_id", "school_id", "certificate_id"}:
            row[field] = int(reference)
        else:
            row[field] = reference
    frozen["portrait_terms"] = [
        asdict(term) for path, term in terms.items() if path not in shared_origins
    ]
    frozen["portrait_references"] = [
        ref for path, ref in by_path.items() if path not in shared_origins
    ]
    frozen["resume_review_sources"] = {
        str(occurrence_id): f"{terms[path].source_type}.{terms[path].source_record_id}"
        for path, occurrence_id in shared_origins.items()
        if by_path[path] is None
    }
