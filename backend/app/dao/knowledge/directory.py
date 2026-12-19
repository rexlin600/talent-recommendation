"""Read the canonical directory independently of review queues."""

import json
from collections import Counter, defaultdict
from hashlib import sha256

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
    tuple_,
    union_all,
)
from sqlalchemy.sql.selectable import CTE, Subquery

from app.common.util.knowledge_util import catalog_array, match_method
from app.common.util.language_recruitment import SEARCH_ALIASES
from app.common.util.resume_profile_util import redact_resume_text
from app.dao.knowledge.automatic_review import summarize as summarize_automatic_review
from app.dao.knowledge.catalog import (
    catalog_table,
    current_lexicon_version,
    name_matches,
    parse_term_id,
    reference_value,
)
from app.dao.knowledge.mapping_review import mapping_selection
from app.exception.resume_errors import resume_not_found
from app.models.knowledge import CATALOGS
from app.models.knowledge import mapping_occurrence as occ
from app.models.knowledge import mapping_review_event as review
from app.models.knowledge.catalog import HIERARCHIES, relation_fields
from app.models.resume import resume_archive_state
from app.schemas.knowledge.management import DirectoryQuery, SourcesQuery
from app.schemas.knowledge.mapping import CatalogName, MappingQuery
from app.services.knowledge.ops_occurrence import (
    available_for_queries,
    status_filter,
    status_for_queries,
)
from app.services.knowledge.source_review_routing import (
    PROTECTED_REASON,
    protected_business_source,
)

FIELDS = {
    "skill": ("skill_kind", "description", "level_no"),
    "position": ("description", "level_no", "source"),
    "industry": ("level_no", "source", "description"),
    "language": ("language_tag", "lookup_only", "description"),
    "company": (
        "company_code",
        "unified_code",
        "main_business",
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
        "concept_code",
        "certificate_type",
        "issuer_name",
        "validity_months",
        "validity_days",
        "usage_scope",
    ),
    "region": ("level_no",),
}


def live(
    catalog: CatalogName | None, skills: Subquery | None, *, catalogs: str | None = None
) -> CTE:
    # Use the same availability checks as résumé/portrait review and talent search.
    o = occ.c
    source, filters, name = mapping_selection(
        MappingQuery(status="all", catalog=catalog, catalogs=catalogs), complete=True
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
            literal(None).label("source_version"),
        )
        .select_from(source)
        .where(*filters)
    )
    if skills is None:
        return ordinary.cte("live")
    mentions = skills.c
    skill_rows = select(
        mentions.occurrence_id, literal(None), literal(True), literal(0),
        mentions.portrait_version,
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
        if cat == "language" and ref in SEARCH_ALIASES:
            fields["search_aliases"] = list(SEARCH_ALIASES[ref])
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
            "rules": catalog_array(row.get("relation_rules")),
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
    items = list(items)
    refs = []
    for entry in items:
        refs.extend(
            (v["catalog"], r)
            for v in entry["relations"].values()
            if "labels" not in v
            for r in v["refs"]
        )
        refs.extend(
            (rule["catalog"], str(rule["ref"])) for rule in entry["rules"]
            if rule.get("catalog") in CATALOGS and rule.get("ref")
        )
    related = hydrate(c, refs, {})
    for entry in items:
        for link in entry["relations"].values():
            if "labels" in link:
                continue
            link["labels"] = [
                related.get((link["catalog"], str(r)), {}).get("label", r)
                for r in link["refs"]
            ]
        entry["rules"] = [
            {**rule, "label": related.get((rule.get("catalog"), str(rule.get("ref"))), {}).get(
                "label", rule.get("ref")
            )}
            for rule in entry["rules"]
        ]


def _major_schools(c, items):
    visible = [entry for (cat, _), entry in items.items() if cat == "major"]
    codes = {code for entry in visible for code in entry["fields"].get("school_json", [])}
    if not codes:
        return
    # school_json stores education codes while a school detail opens by ID.
    school = CATALOGS["school"].table.c
    found = {code: (str(ref), name) for code, ref, name in c.execute(
        select(school.school_code, school.id, school.school_name)
        .where(school.school_code.in_(codes), school.is_deleted == 0)
    )}
    for entry in visible:
        schools = [found[x] for x in dict.fromkeys(entry["fields"].get("school_json", [])) if x in found]
        if schools:
            entry["relations"]["school_json"] = {
                "catalog": "school",
                "refs": [ref for ref, _ in schools],
                "labels": [name for _, name in schools],
            }


def _region_lineages(c, items):
    visible = {ref: item for (cat, ref), item in items.items() if cat == "region"}
    if not visible:
        return
    tiers = {1: "province", 2: "city", 3: "district"}
    def parent(entry):
        refs = entry["relations"].get("parent_code", {}).get("refs", [])
        return str(refs[0]) if refs else None

    # An administrative chain can have at most two ancestors. Fetch by code in
    # batches for the visible page; municipalities have no invented city row.
    known = dict(visible)
    frontier = {parent(entry) for entry in visible.values()} - {None}
    for _ in range(2):
        entries = _entries(c, "region", frontier - known.keys(), {})
        known.update(entries)
        frontier = {parent(known[k]) for k in frontier if k in known} - {None}
        if not frontier:
            break
    for ref, item in visible.items():
        cursor = ref
        seen = set()
        while cursor in known and cursor not in seen:
            entry = known[cursor]
            tier = tiers.get(entry["fields"].get("level_no"))
            if tier:
                item["fields"].setdefault(tier + "_name", entry["label"])
                item["fields"].setdefault(tier + "_code", cursor)
            seen.add(cursor)
            cursor = parent(entry)


def _count_children(c, items):
    # 只统计当前页的直接下级，不加载全部下级词条。
    parents = defaultdict(list)
    for cat, ref in items:
        if cat in HIERARCHIES:
            parents[cat].append(ref)
    for cat, refs in parents.items():
        kb = CATALOGS[cat].table
        parent = kb.c.parent_code
        if cat == "language":
            # Expose names for the first four direct children in the language list.
            spec = CATALOGS[cat]
            ranked = select(
                parent.label("parent"),
                kb.c[spec.reference].label("ref"),
                kb.c[spec.label].label("name"),
                func.count().over(partition_by=parent).label("total"),
                func.row_number().over(partition_by=parent, order_by=kb.c.id).label("seq"),
            ).where(kb.c.is_deleted == 0, parent.in_(refs)).subquery()
            for ref, child, name, count in c.execute(
                select(ranked.c.parent, ranked.c.ref, ranked.c.name, ranked.c.total)
                .where(ranked.c.seq <= 4)
                .order_by(ranked.c.parent, ranked.c.seq)
            ):
                entry = items[cat, ref]
                entry["childCount"] = count
                preview = entry["relations"].setdefault(
                    "direct_children", {"catalog": cat, "refs": [], "labels": []}
                )
                preview["refs"].append(child)
                preview["labels"].append(name)
            continue
        for ref, count in c.execute(
            select(parent, func.count())
            .where(kb.c.is_deleted == 0, parent.in_(refs))
            .group_by(parent)
        ):
            items[cat, ref]["childCount"] = count


def directory_criteria(q, cat, ids, counts):
    """Shared metadata, reference, search and evidence filters for list and bulk preview."""
    spec, kb, code = catalog_table(cat)
    ref = kb.c[spec.reference]
    criteria = [kb.c.is_deleted == 0]
    if q.reference:
        criteria.append(ref == reference_value(spec, q.reference))
    if q.evidence:
        occurrence = occ.c
        linked = occurrence.reference == cast(ref, String)
        if cat == "skill":
            linked = or_(linked, occurrence.path == literal("mention.") + cast(ref, String))
        has_evidence = (
            select(occurrence.id)
            .select_from(occ.join(ids, ids.c.id == occurrence.id))
            .where(
                occurrence.catalog == cat,
                occurrence.status != "ignored",
                linked,
                func.length(func.trim(occurrence.context)) > 0,
            )
            .correlate(kb)
            .exists()
        )
        criteria.append(has_evidence if q.evidence == "present" else ~has_evidence)
    if q.parent_code:
        criteria.append(kb.c.parent_code == q.parent_code)
    if cat == "language":
        if q.language_tag:
            criteria.append(kb.c.language_tag == q.language_tag)
        if q.language_kind:
            legacy = q.language_kind
            if legacy == "地区称谓":
                criteria.append(kb.c.lookup_only == 1)
            elif legacy in ("方言", "方言区"):
                criteria.append(kb.c.language_tag == "方言")
                criteria.append(kb.c.lookup_only == 0)
            elif legacy == "标准语":
                criteria.append(kb.c.language_tag == "标准语")
            else:
                criteria.append(kb.c.language_tag.in_(("大语种", "小语种")))
        if q.language_usage:
            criteria.append(kb.c.language_tag == ("大语种" if q.language_usage == "major" else "小语种"))
        if q.language_scope == "lookup":
            criteria.append(kb.c.lookup_only == 1)
        elif q.language_scope == "regional":
            criteria.append(literal(False))
        elif q.language_scope == "dialect":
            criteria.append(kb.c.language_tag == "方言")
    if q.origin:
        criteria.append(kb.c.origin == int(q.origin))
    if q.source and cat in {"position", "industry"}:
        criteria.append(kb.c.source == int(q.source))
    if q.unused:
        used = [reference_value(spec, r) for name, r in counts if name == cat]
        if used:
            criteria.append(ref.not_in(used))
    if q.q:
        conditions = [name_matches(spec, kb, q.q), cast(ref, String) == q.q]
        if cat == "language":
            search_refs = [code for code, aliases in SEARCH_ALIASES.items() if q.q.strip() in aliases]
            if search_refs:
                conditions.append(ref.in_(search_refs))
        if cat == "company":
            # Both code columns are ASCII; MySQL rejects a comparison to
            # non-ASCII name/alias input even when another OR branch matches.
            if q.q.isascii():
                codes = tuple(dict.fromkeys((q.q, q.q.upper())))
                conditions.extend(kb.c[name].in_(codes) for name in ("company_code", "unified_code"))
        elif code and code != spec.reference:
            conditions.append(kb.c[code] == q.q)
        criteria.append(or_(*conditions))
    return criteria


def batch_directory_criteria(c, q, ids):
    """Exact filtered membership; no pagination or row hydration."""
    _, kb, _ = catalog_table(q.catalog)
    criteria = directory_criteria(q, q.catalog, ids, _counts(c, ids) if q.unused else {})
    criteria.append(kb.c.state == int(q.state))
    if q.skill_kind:
        criteria.append(kb.c.skill_kind == q.skill_kind)
    return criteria


def directory(c: Connection, q: DirectoryQuery, ids: CTE) -> dict:
    counts = _counts(c, ids)
    # The navigation uses the same status across all catalogs, independent of
    # the current catalog, query text, and catalog-specific refinements.
    catalog_totals = []
    for cat, spec in CATALOGS.items():
        table = spec.table
        conditions = [table.c.is_deleted == 0]
        if q.state:
            conditions.append(table.c.state == int(q.state))
        catalog_totals.append(
            select(literal(cat).label("catalog"), func.count().label("total"))
            .select_from(table)
            .where(*conditions)
        )
    options = dict(c.execute(union_all(*catalog_totals)).tuples().all())
    matches = []
    total = 0
    skill_kind_counts = None
    state_counts = dict.fromkeys(("1", "2", "3"), 0)
    # Read just the required page per directory. Exact hits precede fuzzy ones.
    for cat in [q.catalog] if q.catalog else CATALOGS:
        spec, kb, _ = catalog_table(cat)
        ref = kb.c[spec.reference]
        criteria = directory_criteria(q, cat, ids, counts)
        rank = (
            case((kb.c[spec.label] == q.q, 0), (cast(ref, String) == q.q, 0), else_=1)
            if q.q
            else literal(1)
        )
        # Status cards ignore only the state filter, so other states remain
        # visible when one card is selected. Keep the same scope as the list.
        count_criteria = list(criteria)
        if q.catalog == "skill" and q.skill_kind:
            count_criteria.append(kb.c.skill_kind == q.skill_kind)
        counts_by_state = dict(
            c.execute(
                select(kb.c.state, func.count()).where(*count_criteria).group_by(kb.c.state)
            ).all()
        )
        for value in state_counts:
            state_counts[value] += counts_by_state.get(int(value), 0)
        if q.state:
            criteria.append(kb.c.state == int(q.state))
        if q.catalog == "skill":
            # 各类别共用关键词、状态等筛选条件，切换类别时仍能看到其他类别的数量。
            kind = kb.c.skill_kind
            skill_kind_counts = dict(
                c.execute(
                    select(kind, func.count()).where(*criteria).group_by(kind)
                ).all()
            )
            if q.skill_kind:
                criteria.append(kind == q.skill_kind)
                total = skill_kind_counts.get(q.skill_kind, 0)
            else:
                total = sum(skill_kind_counts.values())
        else:
            total += (
                counts_by_state.get(int(q.state), 0)
                if q.state
                else sum(counts_by_state.values())
            )
        # MySQL interprets ORDER BY 1 as the first selected column. Random codes
        # must not change pagination or scatter position families among children.
        stmt = select(ref, rank).where(*criteria)
        if q.q:
            stmt = stmt.order_by(rank)
        if cat == "position":
            stmt = stmt.order_by(kb.c.level_no, kb.c.id)
        elif cat == "skill":
            stmt = stmt.order_by(kb.c.state, kb.c.id.desc())
        else:
            stmt = stmt.order_by(kb.c.id)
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
    _count_children(c, items)
    _region_lineages(c, items)
    _major_schools(c, items)
    _label_relations(c, items.values())
    result = {
        "total": total,
        "list": [items[k] for k in page if k in items],
        "catalogs": options,
        "stateCounts": state_counts,
    }
    if skill_kind_counts is not None:
        result["skillKindCounts"] = skill_kind_counts
    if q.catalog == "language":
        kb = CATALOGS["language"].table
        kind = kb.c.language_tag
        result["languageKinds"] = list(c.scalars(
            select(kind).where(kb.c.is_deleted == 0, kind.is_not(None), func.trim(kind) != "")
            .distinct().order_by(kind)
        ))
    return result


def detail(c: Connection, cat: CatalogName, ref: str, ids: CTE) -> dict:
    entry = _entries(c, cat, [ref], _counts(c, ids)).get(ref)
    if not entry:
        raise resume_not_found("未找到该词条")
    _major_schools(c, {(cat, ref): entry})
    _label_relations(c, [entry])
    entry["version"] = current_lexicon_version(c)
    return entry


def term_history(c: Connection, cat: CatalogName, ref: str) -> list[dict]:
    spec, kb, _ = catalog_table(cat)
    existing = c.scalar(
        select(kb.c[spec.reference]).where(
            kb.c[spec.reference] == reference_value(spec, ref), kb.c.is_deleted == 0
        )
    )
    if existing is None or str(existing) != ref:
        raise resume_not_found("未找到该词条")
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
    return [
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


DIRECT_MAPPING_METHODS = ("name", "alias", "rule")
MAX_GROUP_DECISIONS = 2000


def source_sense(o):
    return func.coalesce(o.sense_key, func.concat("old-", o.id))


def manual_group_members(c, ids, keys):
    if not keys:
        return {}
    o = occ.c
    sense = source_sense(o)
    members = defaultdict(list)
    for row in c.execute(
        select(
            o.catalog,
            sense.label("sense"),
            o.id,
            o.subject_type,
            ids.c.revision,
            o.auto_revision,
            o.job_portrait_token,
            o.review_id,
            o.updated_at,
            o.suggestion_json,
            o.context,
            o.qualifiers,
        )
        .select_from(occ.join(ids, ids.c.id == o.id))
        .where(
            tuple_(o.catalog, sense).in_(list(keys)),
            status_filter("manual"),
            available_for_queries(),
            ~o.path.startswith("mention."),
        )
        .order_by(o.id)
    ).mappings():
        members[row["catalog"], row["sense"]].append(row)
    return members


def manual_group_token(rows):
    return sha256(
        json.dumps(
            [list(row.values()) for row in rows],
            ensure_ascii=False,
            sort_keys=True,
            default=str,
        ).encode()
    ).hexdigest()


def sources(c: Connection, q: SourcesQuery, ids: CTE) -> dict:
    o = occ.c
    src = occ.join(ids, ids.c.id == o.id)
    status = status_for_queries()
    reference = case((o.status == "mapped", o.reference))
    filters = [available_for_queries()]
    if q.status is not None:
        filters.append(status_filter(q.status))
    if q.selected_catalogs:
        filters.append(o.catalog.in_(q.selected_catalogs))
    for column, value in (
        (o.subject_type, q.subject_type),
        (o.subject_id, q.subject_id),
        (reference, q.reference),
        (o.issue_type, q.issue),
    ):
        if value is not None:
            filters.append(column == value)
    if q.occurrence_id:
        filters.append(o.id == int(q.occurrence_id))
    if q.candidate_reference:
        filters.append(o.path == "mention." + q.candidate_reference)
    if q.method == "direct":
        filters.append(o.mapping_method.in_(DIRECT_MAPPING_METHODS))
    elif q.method:
        filters.append(o.mapping_method == q.method)
    if q.q:
        raw_match = o.original.contains(q.q, autoescape=True)
        filters.append(
            raw_match
            if q.term_summary
            else or_(raw_match, ids.c.owner.contains(q.q, autoescape=True))
        )
    # Old, unclassified occurrences cannot be bulked solely on identical spelling.
    sense = source_sense(o)
    if q.sense:
        filters.append(sense == q.sense)
    if q.group_members:
        # Dedicated skill candidate rows have a different write model.
        filters.extend((status_filter("manual"), ~o.path.startswith("mention.")))
    groups = {}
    summary_filters = tuple(filters)
    if q.grouped:
        filters.append(status_filter("manual"))
        stmt = (
            select(
                func.min(o.id).label("first_id"),
                func.count().label("n"),
                sense.label("sense"),
            )
            .select_from(src)
            .where(*filters)
            .group_by(o.catalog, sense)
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
    elif q.term_summary:
        stmt = (
            select(
                func.max(o.id).label("first_id"),
                func.max(o.updated_at).label("latest"),
                func.count().label("n"),
                status.label("effective_status"),
            )
            .select_from(src)
            .where(*filters)
            .group_by(o.catalog, o.term_key, reference, "effective_status")
        )
        total = c.scalar(select(func.count()).select_from(stmt.subquery()))
        page = c.execute(
            stmt.order_by(func.max(o.updated_at).desc(), func.max(o.id).desc())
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
            *(col for col in o if col.key not in ("status", "reference")),
            status.label("status"),
            reference.label("reference"),
            ids.c.owner,
            ids.c.confirmed,
            ids.c.revision,
            ids.c.get("source_version", literal(None).label("source_version")),
            sense.label("sense"),
            case(
                (and_(o.status == "pending", protected_business_source()), literal(PROTECTED_REASON)),
                else_=func.coalesce(o.decision_reason_snapshot, func.left(r.reason, 512), o.review_note),
            ).label("reason"),
        )
        .select_from(src.outerjoin(review, r.id == o.review_id))
        .where(*filters)
    )
    if not (q.grouped or q.term_summary):
        query = (
            query.order_by(o.updated_at.desc(), o.id.desc())
            .limit(q.page_size)
            .offset(q.offset)
        )
    rows = c.execute(query).mappings().all()
    if q.term_summary:
        order = {id_: i for i, id_ in enumerate(groups)}
        rows.sort(key=lambda row: order[row["id"]])
    members = (
        manual_group_members(c, ids, {(r["catalog"], r["sense"]) for r in rows})
        if q.grouped
        else {}
    )
    summary_counts = defaultdict(dict)
    if q.term_summary and rows:
        ref_key = func.coalesce(reference, "")
        key = tuple_(o.catalog, o.term_key, ref_key)
        for cat, term_key, ref, kind, count in c.execute(
            select(o.catalog, o.term_key, ref_key, o.subject_type, func.count())
            .select_from(src)
            .where(
                *summary_filters,
                key.in_(
                    [
                        (row["catalog"], row["term_key"], row["reference"] or "")
                        for row in rows
                    ]
                ),
            )
            .group_by(o.catalog, o.term_key, ref_key, o.subject_type)
        ):
            summary_counts[cat, term_key, ref][kind] = count
    automatic_reviews = {}
    if q.status == "pending" and rows:
        if q.term_summary:
            ref_key = func.coalesce(reference, "")
            key = tuple_(o.catalog, o.term_key, ref_key)
            keys = [(row["catalog"], row["term_key"], row["reference"] or "") for row in rows]
            display_id = case(*[(key == locator, row["id"]) for locator, row in zip(keys, rows, strict=True)])
            page_filters = (*summary_filters, key.in_(keys))
        else:
            display_id = o.id
            page_filters = (*summary_filters, o.id.in_([row["id"] for row in rows]))
        automatic_reviews = summarize_automatic_review(
            c,
            select(
                display_id.label("display_id"),
                o.id,
                o.catalog,
                o.source_hash,
                o.subject_type,
                o.subject_id,
                o.path,
                o.job_portrait_token.label("job_version"),
                ids.c.source_version.label("mention_version"),
                func.coalesce(o.source_resume_id, o.subject_id).label("resume_id"),
            )
            .select_from(src)
            .where(*page_filters),
        )
    pairs = []
    for row in rows:
        cat = row["catalog"]
        pairs.append((cat, row["reference"]))
        pairs.extend(
            (cat, candidate["reference"])
            for candidate in (row["suggestion_json"] or {}).get("candidates", [])
            if isinstance(candidate.get("reference"), str)
            and (
                CATALOGS[cat].reference != "id"
                or parse_term_id(candidate["reference"]) is not None
            )
        )
    entries = hydrate(c, pairs, {})
    result = []
    for row in rows:
        cat, ref = row["catalog"], row["reference"]
        item = entries.get((cat, ref), {})
        method = match_method(row, item.get("label"), item.get("aliases", ()))
        scope = members.get((cat, row["sense"]), ())
        if q.grouped:
            source_counts = dict(Counter(member["subject_type"] for member in scope))
        elif q.term_summary:
            source_counts = summary_counts[cat, row["term_key"], ref or ""]
        else:
            source_counts = {row["subject_type"]: 1}
        suggestion = row["suggestion_json"]
        if suggestion and isinstance(suggestion.get("candidates"), list):
            suggestion = {
                **{k: v for k, v in suggestion.items() if k != "reviewPolicy"},
                "candidates": [
                    {
                        **candidate,
                        "aliases": entries.get(
                            (cat, candidate.get("reference")), {}
                        ).get("aliases", []),
                    }
                    for candidate in suggestion["candidates"]
                ],
            }
        result.append(
            {
                **(
                    {
                        "groupCount": len(scope),
                        "groupToken": manual_group_token(scope)
                        if 0 < len(scope) <= MAX_GROUP_DECISIONS
                        else None,
                    }
                    if q.grouped
                    else {}
                ),
                "id": str(row["id"]),
                "subjectType": row["subject_type"],
                "subjectId": str(row["subject_id"]),
                "owner": None if q.grouped else row["owner"],
                "confirmed": bool(row["confirmed"]),
                "termKey": row["term_key"],
                "field": row["source_field"],
                "path": row["path"],
                "original": row["original"],
                "context": (
                    redact_resume_text(row["context"]) if q.grouped else row["context"]
                )
                if row["context"]
                else row["context"],
                "catalog": cat,
                "reference": ref,
                "label": item.get("label") or row["target_name_snapshot"],
                "targetTable": CATALOGS[cat].table.name if ref is not None else None,
                "targetName": row["target_name_snapshot"],
                "decisionAction": row["decision_action"],
                "publishedAlias": bool(row["publish_alias"]),
                "aliases": item.get("aliases", []),
                "termOrigin": item.get("origin"),
                "sourceCounts": source_counts,
                "method": method,
                "status": row["status"],
                "issue": row["issue_type"],
                "sense": row["sense"],
                "count": groups.get(row["id"], 1),
                "suggestion": suggestion,
                "reason": row["reason"] or row["review_note"],
                **({"automaticReview": automatic_reviews.get(row["id"], [])} if q.status == "pending" else {}),
                "qualifiers": row["qualifiers"],
                "autoRevision": str(row["auto_revision"])
                if row["auto_revision"]
                else None,
                "revision": row["revision"],
                **(
                    {"sourceVersion": str(row["source_version"])}
                    if row["source_version"] is not None and not q.grouped and not q.term_summary
                    else {}
                ),
                "updatedAt": str(row["updated_at"])[:19],
            }
        )
    if q.grouped:
        result.sort(key=lambda v: (-v["count"], int(v["id"])))
    return {"total": total, "list": result}
