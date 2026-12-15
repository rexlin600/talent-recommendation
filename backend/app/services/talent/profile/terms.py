"""Collect the actual source terms before generating any of the seven dimensions."""

from dataclasses import asdict
from types import SimpleNamespace

from pydantic.alias_generators import to_camel

from app.common.util.people_actions import MANAGEMENT, people_actions
from app.common.util.project_industry_context import (
    employer_nature_label,
    explicit_project_industries,
    work_industry_contexts,
)
from app.common.util.resume_text_util import resume_lookup_key
from app.services.resume.dictionary import mapped_fields
from app.services.resume.portrait_mapping import (
    PortraitTerm,
    _shared_resume_fields,
    resolve_portrait_terms,
)
from app.services.talent.profile.dimensions import (
    PROJECT,
    WORK,
    skill_mentions,
)
from app.services.talent.profile.features import management_actions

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


def resolve_fact_fields(connection, frozen, *, include_context=True):
    """Resolve direct source bindings and optionally enrich selected portrait facts."""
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
            if include_context:
                for key in (
                    "context_industry_codes",
                    "management_concept_code",
                    "practice_skill_codes",
                ):
                    row.pop(key, None)
            for raw, field, catalog, choices in mapped_fields(
                _SECTIONS.get(table), SimpleNamespace(**row)
            ):
                name = row.get(raw)
                if (
                    include_context
                    and catalog == "position"
                    and not name
                    and table in (WORK, PROJECT)
                ):
                    name = row.get("role_name")
                if not name or catalog == "industry" and employer_nature_label(name):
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
            if not include_context or table not in (WORK, PROJECT):
                continue
            raw_industry = row.get("industry_name")
            if (
                table == PROJECT
                or not raw_industry
                or employer_nature_label(raw_industry)
            ):
                contexts = (
                    explicit_project_industries(row)
                    if table == PROJECT
                    else work_industry_contexts(row)
                )
                for quote, name in contexts:
                    if employer_nature_label(name):
                        continue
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
    if include_context:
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
    direct = [term for term in terms.values() if term.resume_field]
    derived = [term for term in terms.values() if not term.resume_field]
    shared_origins = {
        path: occurrence["id"]
        for path, occurrence in _shared_resume_fields(connection, direct).items()
    }
    # A confirmed source may predate a verified employer alias in the catalog.
    # Resolve it for this portrait while leaving the archive decision with the résumé.
    retry_employers = [
        term
        for term in direct
        if include_context
        and term.source_type == WORK
        and term.catalog == "company"
        and term.reference is None
    ]
    retry_skills = [
        term
        for term in direct
        if include_context and term.catalog == "skill" and term.reference is None
    ]
    lookup = derived + retry_employers + retry_skills
    resolved = resolve_portrait_terms(
        connection,
        frozen["talent_id"],
        lookup,
    )
    by_path = {term.path: term.reference for term in direct}
    by_path.update(
        (term.path, reference) for term, reference in zip(lookup, resolved, strict=True)
    )
    for row, field, key, path in bindings:
        reference = by_path[path]
        if key is not None:
            row.setdefault(field, {})[key] = reference
        elif reference and field in {"company_id", "school_id", "certificate_id"}:
            row[field] = int(reference)
        else:
            row[field] = reference
    # The source résumé owns unresolved direct fields. Matched fields also
    # belong to this portrait and must be discoverable from the directory.
    published = derived + [term for term in direct if by_path[term.path] is not None]
    frozen["portrait_terms"] = [asdict(term) for term in published]
    frozen["portrait_references"] = [
        str(by_path[t.path]) if by_path[t.path] is not None else None for t in published
    ]
    frozen["resume_review_sources"] = {
        str(occurrence_id): f"{terms[path].source_type}.{terms[path].source_record_id}"
        for path, occurrence_id in shared_origins.items()
        if by_path[path] is None
    }
