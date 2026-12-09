"""Release a versioned relation graph without joining business catalogs through a view."""

from collections import defaultdict

from sqlalchemy import (
    column,
    delete,
    func,
    insert,
    literal,
    select,
    table,
    tuple_,
    update,
)
from sqlalchemy.dialects.mysql import JSON

from app.common.facets import (
    FACET_VERSION,
    FACETS,
    LEGACY_FACET_NAMES,
    RECOMMENDATION_FACETS,
)
from app.models.knowledge import (
    CATALOGS,
    kb_concept_edge,
    kb_concept_expansion,
    kb_facet,
    kb_release,
)

_CATALOG_RELATIONS = {
    "position": {
        "parent_code": "BROADER",
        "standard_code": "EQUIVALENT",
        "industry_json": "INDUSTRY_OF",
    },
    "industry": {"parent_code": "BROADER"},
    "function": {"parent_code": "BROADER", "standard_code": "EQUIVALENT"},
    "skill": {
        "parent_code": "BROADER",
        "implies_json": "IMPLIES",
        "related_json": "RELATED",
    },
    "language": {"parent_code": "BROADER"},
    "major": {"parent_code": "BROADER"},
    "region": {"parent_code": "BROADER"},
    "certificate": {"industry_json": "INDUSTRY_OF"},
}
_GRADE_STRENGTH = {"EXACT": 5, "NARROWER": 4, "IMPLIES": 3, "BROADER": 2, "RELATED": 1}


def current_lexicon_version(connection):
    return connection.scalar(select(func.max(kb_release.c.version))) or 1


def facet_registry_rows(facets):
    return {
        facet.code: {
            "version": FACET_VERSION,
            "facet_code": facet.code,
            "facet_name": facet.name,
            "dimension": facet.dimension,
            "pair_kind": facet.pair_kind,
            "value_kind": facet.value_kind,
            "comparator": facet.comparator,
            "catalogs": list(facet.catalogs),
            "allowed_uses": list(facet.uses),
            "qualifier": facet.qualifier,
            "unit": facet.unit,
        }
        for facet in facets.values()
    }


def seed_facets(connection):
    rows = facet_registry_rows(RECOMMENDATION_FACETS)
    existing = {
        item.facet_code: dict(item._mapping)
        for item in connection.execute(
            select(kb_facet).where(kb_facet.c.version == FACET_VERSION)
        )
    }
    if existing:
        if existing != rows:
            raise ValueError(
                "当前推荐字段注册表与定义不一致；旧库请先检查 prune_kb_facets。"
            )
        return
    connection.execute(insert(kb_facet), list(rows.values()))


def prune_kb_facets(connection, *, apply=False):
    """Prune non-recommendation definitions and align retained business labels."""
    expected = facet_registry_rows(RECOMMENDATION_FACETS)
    legacy = facet_registry_rows(FACETS)
    query = select(kb_facet).order_by(kb_facet.c.version, kb_facet.c.facet_code)
    stored = [
        dict(row)
        for row in connection.execute(
            query.with_for_update() if apply else query
        ).mappings()
    ]
    if any(row["version"] != FACET_VERSION for row in stored):
        raise ValueError("存在未知字段字典版本，未执行清理。")
    current = {row["facet_code"]: row for row in stored}
    if not expected.keys() <= current.keys() <= legacy.keys():
        raise ValueError("存在缺失或未知字段定义，未执行清理。")
    removing = sorted(current.keys() - expected.keys())
    renaming = {}
    for code, row in current.items():
        definition = legacy[code]
        if row == definition:
            continue
        old_name = LEGACY_FACET_NAMES.get(code)
        if not old_name or row != (definition | {"facet_name": old_name}):
            raise ValueError("存在改写的字段定义，未执行清理。")
        renaming[code] = {"from": old_name, "to": definition["facet_name"]}
    if apply and removing:
        result = connection.execute(
            delete(kb_facet).where(
                kb_facet.c.version == FACET_VERSION, kb_facet.c.facet_code.in_(removing)
            )
        )
        if result.rowcount != len(removing):
            raise RuntimeError("清理数量与预检不一致，事务将回滚。")
    if apply:
        for code, change in sorted(renaming.items()):
            changed = connection.execute(
                update(kb_facet)
                .where(
                    kb_facet.c.version == FACET_VERSION,
                    kb_facet.c.facet_code == code,
                    kb_facet.c.facet_name == change["from"],
                )
                .values(facet_name=change["to"])
            )
            if changed.rowcount != 1:
                raise RuntimeError("更名数量与预检不一致，事务将回滚。")
    return {
        "version": FACET_VERSION,
        "retained": len(expected),
        "removed" if apply else "would_remove": removing,
        "renamed" if apply else "would_rename": renaming,
    }


def _catalog_entries(connection, catalog_name, fields):
    spec = CATALOGS[catalog_name]
    catalog = table(
        spec.name,
        column(spec.reference),
        column("state"),
        column("is_deleted"),
        *(
            column(field, JSON() if field.endswith("_json") else None)
            for field in fields
        ),
        *(column("review_status"),) if catalog_name == "industry" else (),
    )
    query = select(catalog).where(catalog.c.is_deleted == 0, catalog.c.state == 1)
    if catalog_name == "industry":
        query = query.where(catalog.c.review_status != 2)
    return connection.execute(query).mappings().all()


def import_catalog_edges(connection):
    catalogs = {
        name: _catalog_entries(connection, name, fields)
        for name, fields in _CATALOG_RELATIONS.items()
    }
    active = {
        name: {str(row[CATALOGS[name].reference]) for row in rows}
        for name, rows in catalogs.items()
    }
    edge = kb_concept_edge.c
    configured = {
        (row.from_catalog, row.from_ref, row.relation, row.to_catalog, row.to_ref)
        for row in connection.execute(
            select(kb_concept_edge).where(edge.origin != "catalog")
        )
    }
    imported = {}
    for catalog, rows in catalogs.items():
        for row in rows:
            reference = str(row[CATALOGS[catalog].reference])
            for field, relation in _CATALOG_RELATIONS[catalog].items():
                destinations = row[field]
                entries = (
                    destinations if isinstance(destinations, list) else (destinations,)
                )
                target_catalog = "industry" if relation == "INDUSTRY_OF" else catalog
                for target in entries:
                    if (
                        not isinstance(target, str)
                        or target not in active[target_catalog]
                    ):
                        continue
                    key = (catalog, reference, relation, target_catalog, target)
                    if key not in configured and (catalog, reference) != (
                        target_catalog,
                        target,
                    ):
                        imported[key] = {
                            "from_catalog": catalog,
                            "from_ref": reference,
                            "relation": relation,
                            "to_catalog": target_catalog,
                            "to_ref": target,
                            "origin": "catalog",
                            "allow_gate": relation in {"BROADER", "EQUIVALENT"},
                        }
    connection.execute(delete(kb_concept_edge).where(edge.origin == "catalog"))
    if imported:
        connection.execute(insert(kb_concept_edge), list(imported.values()))
    return len(imported)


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
        source = edge.from_catalog, edge.from_ref
        target = edge.to_catalog, edge.to_ref
        if edge.relation == "BROADER":
            hierarchy[source].add(target)
        elif edge.relation == "EQUIVALENT":
            equivalents[source].add(target)
            equivalents[target].add(source)
        else:
            grade = "IMPLIES" if edge.relation == "IMPLIES" else "RELATED"
            remember(
                target, source, grade, bool(edge.allow_gate and grade == "IMPLIES")
            )
            if grade == "RELATED":
                remember(source, target, grade, False)

    for start in hierarchy.keys() | equivalents.keys():
        seen = set()
        frontier = [(start, False)]
        while frontier:
            node, broader = frontier.pop()
            if (node, broader) in seen:
                continue
            seen.add((node, broader))
            if node != start:
                remember(node, start, "NARROWER" if broader else "EXACT", True)
                if broader:
                    remember(start, node, "BROADER", False)
            frontier.extend((target, broader) for target in equivalents.get(node, ()))
            frontier.extend((target, True) for target in hierarchy.get(node, ()))
    return matches


def publish_lexicon(connection, actor, summary, *, rebuild=False):
    latest = connection.scalar(
        select(kb_release.c.version)
        .order_by(kb_release.c.version.desc())
        .limit(1)
        .with_for_update()
    )
    result = connection.execute(
        insert(kb_release).values(created_by=actor, change_summary=summary)
    )
    version = result.inserted_primary_key[0]
    expansion = kb_concept_expansion
    if latest is not None and not rebuild:
        columns = [column for column in expansion.c if column.name != "lexicon_version"]
        connection.execute(
            insert(expansion).from_select(
                [expansion.c.lexicon_version, *columns],
                select(literal(version), *columns).where(
                    expansion.c.lexicon_version == latest
                ),
            )
        )
    else:
        matches = _expanded_relations(
            connection.execute(
                select(kb_concept_edge).where(kb_concept_edge.c.enabled.is_(True))
            )
        )
        rows = [
            {
                "lexicon_version": version,
                "req_catalog": req_catalog,
                "req_ref": req_ref,
                "cand_catalog": cand_catalog,
                "cand_ref": cand_ref,
                "grade": grade,
                "allow_gate": allow_gate,
            }
            for (req_catalog, req_ref, cand_catalog, cand_ref), (
                grade,
                allow_gate,
            ) in matches.items()
        ]
        for index in range(0, len(rows), 1000):
            connection.execute(insert(expansion), rows[index : index + 1000])
    return version


def concept_expansions(connection, version, references):
    if not references:
        return {}
    ex = kb_concept_expansion.c
    matches = defaultdict(list)
    for row in connection.execute(
        select(kb_concept_expansion).where(
            ex.lexicon_version == version,
            tuple_(ex.req_catalog, ex.req_ref).in_(sorted(set(references))),
        )
    ):
        matches[(row.req_catalog, row.req_ref)].append(
            (row.cand_catalog, row.cand_ref, row.grade, row.allow_gate)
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


def requirement_expansions(connection, version, rows):
    references = {
        reference
        for row in rows
        if row.get("enabled", True)
        for term in ((row.get("rule") or {}).get("terms") or (row,))
        if (reference := condition_reference(term))
    }
    return concept_expansions(connection, version, references)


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
