"""Read active vocabulary revisions and materialize concept relations."""

import re
from collections import defaultdict

from app.common.facets import FACETS
from app.common.util.resume_text_util import resume_lookup_key
from app.models.knowledge import CATALOGS
from app.services.knowledge.relations import lookup as concept_expansions

_GRADE_STRENGTH = {"EXACT": 5, "NARROWER": 4, "IMPLIES": 3, "BROADER": 2, "RELATED": 1}


def _expanded_relations(edges):
    hierarchy, equivalents, matches = defaultdict(set), defaultdict(set), {}

    def remember(required, candidate, grade, allow_gate):
        key = (*required, *candidate)
        previous = matches.get(key)
        if required != candidate and (
            previous is None
            or (allow_gate, _GRADE_STRENGTH[grade])
            > (previous[1], _GRADE_STRENGTH[previous[0]])
        ):
            matches[key] = grade, allow_gate

    for edge in edges:
        uses = getattr(edge, "allowed_uses", None)
        if uses is not None and not set(uses).intersection({"gate", "recall", "rank"}):
            continue
        gate_allowed = edge.allow_gate and (uses is None or "gate" in uses)
        source = edge.from_catalog, edge.from_ref
        target = edge.to_catalog, edge.to_ref
        if edge.relation == "BROADER":
            hierarchy[source].add((target, bool(gate_allowed)))
        elif edge.relation == "EQUIVALENT":
            equivalents[source].add((target, bool(gate_allowed)))
            equivalents[target].add((source, bool(gate_allowed)))
        else:
            grade = "IMPLIES" if edge.relation == "IMPLIES" else "RELATED"
            remember(target, source, grade, bool(gate_allowed and grade == "IMPLIES"))
            if grade == "RELATED":
                remember(source, target, grade, False)

    for start in hierarchy.keys() | equivalents.keys():
        seen = set()
        frontier = [(start, False, True)]
        while frontier:
            node, broader, permitted = frontier.pop()
            if (node, broader, permitted) in seen:
                continue
            seen.add((node, broader, permitted))
            if node != start:
                remember(node, start, "NARROWER" if broader else "EXACT", permitted)
                if broader:
                    remember(start, node, "BROADER", False)
            frontier.extend(
                (target, broader, permitted and gate)
                for target, gate in equivalents.get(node, ())
            )
            frontier.extend(
                (target, True, permitted and gate)
                for target, gate in hierarchy.get(node, ())
            )
    return matches


def condition_reference(row):
    facet = FACETS.get(row.get("facet_code"))
    catalog = row.get("catalog") or (
        facet.catalogs[0] if facet and len(facet.catalogs) == 1 else None
    )
    reference = (
        row.get("concept_ref") or row.get("certificate_id") or row.get("concept_code")
    )
    return (catalog, str(reference)) if catalog and reference else None


def position_family_codes(connection, version, code):
    """Only an actual hierarchy/related edge establishes a family, never a shared parent."""
    reference = ("position", code)
    relations = concept_expansions(connection, version, [reference]).get(reference, ())
    return frozenset(
        linked
        for catalog, linked, grade, _ in relations
        if catalog == "position" and grade in {"BROADER", "NARROWER", "RELATED"}
    )


_VAGUE_POSITION_NAMES = {
    "经理",
    "工程师",
    "助理",
    "代表",
    "员工",
    "专员",
    "主管",
    "顾问",
    "岗位",
    "manager",
    "engineer",
    "assistant",
    "specialist",
    "director",
    "staff",
}


def _position_names(row):
    labels = (row["concept_name"], *(row.get("aliases") or ()))
    return {
        key
        for label in labels
        for part in re.split(r"[/／、]", label)
        if len(key := resume_lookup_key(part)) >= 2 and key not in _VAGUE_POSITION_NAMES
    }


def position_equivalent_codes(connection, version, code):
    """Compare approved names among the job's published family, including equivalent edges."""
    from app.services.resume.dictionary import _catalog_entries

    reference = ("position", code)
    direct = concept_expansions(connection, version, [reference]).get(reference, ())
    exact = {
        linked
        for cat, linked, grade, gate in direct
        if cat == "position" and grade == "EXACT" and gate
    }
    parents = [
        (cat, linked)
        for cat, linked, grade, _ in direct
        if cat == "position" and grade == "BROADER"
    ]
    neighbors = {
        linked
        for relations in concept_expansions(connection, version, parents).values()
        for cat, linked, grade, gate in relations
        if cat == "position" and grade == "NARROWER" and gate
    }
    rows = _catalog_entries(
        connection, CATALOGS["position"], references=neighbors | {code} | exact
    )
    active = {row["concept_code"]: row for row in rows}
    if code not in active:
        return frozenset()
    target = active[code]
    names = _position_names(target)
    for candidate, row in active.items():
        common = names & _position_names(row)
        if candidate in neighbors and (
            resume_lookup_key(target["concept_name"]) in common
            or resume_lookup_key(row["concept_name"]) in common
            or any(len(name) >= 3 for name in common)
        ):
            exact.add(candidate)
    return frozenset((exact & active.keys()) - {code})


def requirement_expansions(connection, version, rows):
    from app.services.knowledge.major_scope import major_scopes

    rows = list(rows)
    references = {
        reference
        for row in rows
        if row.get("enabled", True)
        for term in ((row.get("rule") or {}).get("terms") or (row,))
        if (reference := condition_reference(term))
    }
    options = concept_expansions(connection, version, references)
    options.update(major_scopes(connection, rows))
    return options


def concept_labels(connection, references):
    from app.services.resume.dictionary import _catalog_entries as dictionary_entries

    grouped = defaultdict(set)
    for catalog, reference in references:
        if catalog in CATALOGS:
            grouped[catalog].add(reference)
    names = {}
    for catalog, codes in grouped.items():
        spec = CATALOGS[catalog]
        for row in dictionary_entries(connection, spec, references=codes):
            names[catalog, str(row[spec.reference])] = row[spec.label]
    return names
