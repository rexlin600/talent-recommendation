"""Read the canonical directory independently of review queues."""

from collections import defaultdict

from sqlalchemy import (
    Connection,
    String,
    and_,
    case,
    cast,
    func,
    literal,
    or_,
    select,
    union_all,
)
from sqlalchemy.sql.selectable import CTE, Subquery

from app.common.util.knowledge_util import catalog_array, match_method
from app.dao.knowledge.catalog import (
    catalog_table,
    current_lexicon_version,
    name_matches,
    reference_value,
)
from app.dao.knowledge.mapping_review import mapping_selection
from app.exception.resume_errors import resume_not_found
from app.models.knowledge import CATALOGS
from app.models.knowledge import audit_kb_mapping_occurrence as occ
from app.models.knowledge import audit_kb_mapping_review as review
from app.models.knowledge.catalog import relation_fields
from app.models.resume import resume_archive_state
from app.schemas.knowledge.management import DirectoryQuery, SourcesQuery
from app.schemas.knowledge.mapping import CatalogName, MappingQuery

FIELDS = {
    "skill": ("skill_kind", "description", "popularity", "level_no", "review_note"),
    "position": ("level_no", "source"),
    "industry": ("level_no", "source", "review_status"),
    "function": ("level_no",),
    "language": ("language_kind", "level_no"),
    "company": (
        "company_code",
        "unified_code",
        "main_business",
        "fortune_cn_year",
        "fortune_cn_rank",
        "fortune_global_year",
        "fortune_global_rank",
    ),
    "school": (
        "school_code",
        "country_code",
        "province_code",
        "city_code",
        "school_category",
        "school_level",
        "is_985",
        "is_211",
        "is_double",
        "qs_year",
        "qs_rank",
    ),
    "major": ("catalog_kind", "level_no", "school_json"),
    "certificate": (
        "certificate_type",
        "issuer_name",
        "validity_months",
        "usage_scope",
    ),
    "region": ("level_no",),
}


def live(catalog: CatalogName | None, skills: Subquery | None) -> CTE:
    # Use the same availability checks as résumé/portrait review and talent search.
    o = occ.c
    source, filters, name = mapping_selection(
        MappingQuery(status="all", catalog=catalog), complete=True
    )
    ordinary = (
        select(
            o.id,
            name.label("owner"),
            or_(
                o.subject_type == "job",
                resume_archive_state.c.confirmed_at.is_not(None),
            ).label("confirmed"),
            case(
                (
                    and_(o.subject_type == "resume", ~o.path.startswith("semantic.")),
                    func.coalesce(resume_archive_state.c.revision, 0),
                ),
                else_=func.coalesce(o.review_id, 0),
            ).label("revision"),
        )
        .select_from(source)
        .where(*filters)
    )
    if skills is None:
        return ordinary.cte("live")
    mentions = skills.c
    skill_rows = select(
        mentions.occurrence_id, literal(None), literal(True), literal(0)
    )
    return union_all(ordinary, skill_rows).cte("live")


def _counts(c: Connection, ids: CTE) -> dict:
    o = occ.c
    rows = c.execute(
        select(
            o.catalog,
            o.reference,
            o.subject_type,
            func.count(func.distinct(o.subject_id)),
        )
        .join(ids, ids.c.id == o.id)
        .where(o.status == "mapped", o.reference.is_not(None))
        .group_by(o.catalog, o.reference, o.subject_type)
    )
    counts = defaultdict(dict)
    for category, ref, kind, n in rows:
        counts[category, ref][kind] = n
    return counts


def _entries(c, cat, refs, counts):
    spec = CATALOGS[cat]
    if not refs:
        return {}
    kb = spec.table
    values = [reference_value(spec, ref) for ref in refs]
    statement = select(kb).where(kb.c[spec.reference].in_(values), kb.c.is_deleted == 0)
    out = {}
    for row in c.execute(statement).mappings():
        ref = str(row[spec.reference])
        fields = {}
        for k in FIELDS[cat]:
            v = row[k]
            if v is not None:
                fields[k] = catalog_array(v) if k.endswith("_json") else v
        links = {}
        for k, (_, target) in relation_fields(cat).items():
            v = row[k]
            links[k] = {
                "catalog": target,
                "refs": catalog_array(v) if k.endswith("_json") else ([v] if v else []),
            }
        out[ref] = {
            "catalog": cat,
            "reference": ref,
            "label": row[spec.label],
            "aliases": catalog_array(row["aliases"]),
            "fields": fields,
            "relations": links,
            "state": row["state"],
            "origin": row["origin"],
            "revision": row["catalog_revision"],
            "updatedAt": str(row["updated_at"])[:19],
            "counts": counts.get((cat, ref), {}),
            "rules": catalog_array(row["relation_rules"]),
        }
    return out


def hydrate(c, pairs, counts):
    wanted = defaultdict(set)
    for cat, ref in pairs:
        if cat in CATALOGS and ref:
            wanted[cat].add(ref)
    entries = {
        (cat, ref): item
        for cat, refs in wanted.items()
        for ref, item in _entries(c, cat, refs, counts).items()
    }
    return entries


def _label_relations(c, items):
    related = hydrate(
        c,
        [
            (v["catalog"], r)
            for entry in items
            for v in entry["relations"].values()
            for r in v["refs"]
        ],
        {},
    )
    for entry in items:
        for link in entry["relations"].values():
            link["labels"] = [
                related.get((link["catalog"], str(r)), {}).get("label", r)
                for r in link["refs"]
            ]


def directory(c: Connection, q: DirectoryQuery, ids: CTE) -> dict:
    counts = _counts(c, ids)
    options = {
        cat: c.scalar(
            select(func.count())
            .select_from(spec.table)
            .where(spec.table.c.is_deleted == 0)
        )
        for cat, spec in CATALOGS.items()
    }
    matches = []
    total = 0
    # Read just the required page per directory. Exact hits precede fuzzy ones.
    for cat in [q.catalog] if q.catalog else CATALOGS:
        spec, kb, code = catalog_table(cat)
        ref = kb.c[spec.reference]
        criteria = [kb.c.is_deleted == 0]
        if q.state:
            criteria.append(kb.c.state == int(q.state))
        if q.origin:
            criteria.append(kb.c.origin == int(q.origin))
        if q.unused:
            used = [reference_value(spec, r) for name, r in counts if name == cat]
            if used:
                criteria.append(ref.not_in(used))
        if q.q:
            conditions = [name_matches(spec, kb, q.q), cast(ref, String) == q.q]
            if code and code != spec.reference:
                conditions.append(kb.c[code] == q.q)
            criteria.append(or_(*conditions))
        rank = (
            case((kb.c[spec.label] == q.q, 0), (cast(ref, String) == q.q, 0), else_=1)
            if q.q
            else literal(1)
        )
        total += (
            options[cat]
            if len(criteria) == 1
            else c.scalar(select(func.count()).select_from(kb).where(*criteria))
        )
        stmt = (
            select(ref, rank)
            .where(*criteria)
            .order_by(rank, kb.c.state, kb.c.id.desc())
        )
        if q.catalog:
            stmt = stmt.offset(q.offset).limit(q.page_size)
        else:
            stmt = stmt.limit(q.offset + q.page_size)
        matches.extend(
            (priority, (cat, str(value))) for value, priority in c.execute(stmt)
        )
    if q.q:
        matches.sort(key=lambda x: x[0])
    start = 0 if q.catalog else q.offset
    page = [v for _, v in matches[start : start + q.page_size]]
    items = hydrate(c, page, counts)
    _label_relations(c, items.values())
    return {
        "total": total,
        "list": [items[k] for k in page if k in items],
        "catalogs": options,
    }


def detail(c: Connection, cat: CatalogName, ref: str, ids: CTE) -> dict:
    entry = _entries(c, cat, [ref], _counts(c, ids)).get(ref)
    if not entry:
        raise resume_not_found("未找到该词条")
    _label_relations(c, [entry])
    r = review.c
    history = c.execute(
        select(
            r.action,
            r.created_at,
            r.created_by,
            r.decision_source,
            r.reason,
            r.decision_scope,
        )
        .where(
            r.catalog == cat,
            or_(
                r.target_reference == ref,
                func.json_unquote(func.json_extract(r.result, "$.receipt.reference"))
                == ref,
                func.json_unquote(func.json_extract(r.result, "$.source")) == ref,
            ),
        )
        .order_by(r.id.desc())
        .limit(50)
    ).all()
    entry["history"] = [
        {
            "action": row.action,
            "at": str(row.created_at)[:19],
            "by": row.created_by,
            "method": row.decision_source,
            "reason": row.reason,
            "scope": row.decision_scope,
        }
        for row in history
    ]
    entry["version"] = current_lexicon_version(c)
    return entry


def sources(c: Connection, q: SourcesQuery, ids: CTE) -> dict:
    o = occ.c
    src = occ.join(ids, ids.c.id == o.id)
    filters = []
    for column, value in (
        (o.catalog, q.catalog),
        (o.subject_type, q.subject_type),
        (o.subject_id, q.subject_id),
        (o.reference, q.reference),
        (o.status, q.status),
        (o.issue_type, q.issue),
    ):
        if value is not None:
            filters.append(column == value)
    if q.q:
        filters.append(
            or_(
                o.original.contains(q.q, autoescape=True),
                ids.c.owner.contains(q.q, autoescape=True),
            )
        )
    # Old, unclassified occurrences cannot be bulked solely on identical spelling.
    sense = func.coalesce(o.sense_key, func.concat("old-", o.id))
    if q.sense:
        filters.append(sense == q.sense)
    if q.grouped:
        filters.append(o.status == "manual")
        stmt = (
            select(
                func.min(o.id).label("first_id"),
                func.count().label("n"),
                sense.label("sense"),
            )
            .select_from(src)
            .where(*filters)
            .group_by(sense)
        )
        total = c.scalar(select(func.count()).select_from(stmt.subquery()))
        page = c.execute(
            stmt.order_by(func.count().desc(), func.min(o.id))
            .offset(q.offset)
            .limit(q.page_size)
        ).all()
        if not page:
            return {"total": total, "list": []}
        groups = {r.first_id: r.n for r in page}
        filters.append(o.id.in_(groups))
    else:
        total = c.scalar(select(func.count()).select_from(src).where(*filters))
    r = review.c
    query = (
        select(
            occ,
            ids.c.owner,
            ids.c.confirmed,
            ids.c.revision,
            sense.label("sense"),
            r.reason.label("reason"),
        )
        .select_from(src.outerjoin(review, r.id == o.review_id))
        .where(*filters)
    )
    if not q.grouped:
        query = (
            query.order_by(o.updated_at.desc(), o.id.desc())
            .limit(q.page_size)
            .offset(q.offset)
        )
    rows = c.execute(query).mappings().all()
    entries = hydrate(c, [(v["catalog"], v["reference"]) for v in rows], {})
    result = []
    for row in rows:
        cat, ref = row["catalog"], row["reference"]
        item = entries.get((cat, ref), {})
        method = match_method(row, item.get("label"), item.get("aliases", ()))
        result.append(
            {
                "id": str(row["id"]),
                "subjectType": row["subject_type"],
                "subjectId": str(row["subject_id"]),
                "owner": row["owner"],
                "confirmed": bool(row["confirmed"]),
                "termKey": row["term_key"],
                "field": row["source_field"],
                "path": row["path"],
                "original": row["original"],
                "context": row["context"],
                "catalog": cat,
                "reference": ref,
                "label": item.get("label"),
                "method": method,
                "status": row["status"],
                "issue": row["issue_type"],
                "sense": row["sense"],
                "count": groups[row["id"]] if q.grouped else 1,
                "suggestion": row["suggestion_json"],
                "reason": row["reason"] or row["review_note"],
                "qualifiers": row["qualifiers"],
                "autoRevision": str(row["auto_revision"])
                if row["auto_revision"]
                else None,
                "revision": row["revision"],
                "updatedAt": str(row["updated_at"])[:19],
            }
        )
    if q.grouped:
        result.sort(key=lambda v: (-v["count"], int(v["id"])))
    return {"total": total, "list": result}
