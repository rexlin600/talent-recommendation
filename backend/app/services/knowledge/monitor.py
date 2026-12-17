"""Count current mappings rather than historical attempts or generated cases."""

from sqlalchemy import Connection, case, func, select
from sqlalchemy.sql.selectable import CTE

from app.dao.knowledge.catalog import catalog_table, current_lexicon_version
from app.dao.knowledge.directory import DIRECT_MAPPING_METHODS, live
from app.models.knowledge import CATALOGS
from app.models.knowledge import mapping_occurrence as occ
from app.schemas.knowledge.mapping import CatalogName
from app.services.knowledge.ops_occurrence import (
    available_for_queries,
    status_for_queries,
)
from app.services.knowledge.skill_review import current_skill_sources


def current_sources(
    connection: Connection,
    catalog: CatalogName | None = None,
    *,
    catalogs: str | None = None,
) -> CTE:
    """仅技能目录和跨目录查询需要核验当前画像的技能来源。"""
    selected = tuple(value.strip() for value in catalogs.split(",")) if catalogs else ()
    include_skill = "skill" in selected if selected else catalog in (None, "skill")
    skills = (
        current_skill_sources(connection, include_ignored=True)
        if include_skill
        else None
    )
    return live(catalog, skills, catalogs=catalogs)


def overview(c, settings):

    ids = current_sources(c)
    o = occ.c
    state = status_for_queries()
    grouped = c.execute(
        select(
            o.catalog,
            state.label("effective_status"),
            func.count(),
            func.count(func.distinct(o.term_key)),
            func.sum(o.auto_revision.is_not(None)),
            func.sum(case((o.mapping_method == "judge", 1), else_=0)),
            func.sum(case((o.mapping_method.in_(DIRECT_MAPPING_METHODS), 1), else_=0)),
        )
        .select_from(occ.join(ids, ids.c.id == o.id))
        .where(available_for_queries())
        .group_by(o.catalog, "effective_status")
    )
    status = {}
    catalogs = {
        cat: {
            "catalog": cat,
            "pending": 0,
            "manual": 0,
            "mapped": 0,
            "ignored": 0,
            "sourceCounts": dict.fromkeys(
                ("pending", "manual", "mapped", "ignored", "judge", "direct"), 0
            ),
        }
        for cat in CATALOGS
    }
    judge_mapped = direct_mapped = 0
    for cat, state, n, terms, auto, judge, direct in grouped:
        state_sum = status.setdefault(
            state, {"terms": 0, "occurrences": 0, "automatic": 0}
        )
        state_sum["terms"] += terms
        state_sum["occurrences"] += n
        state_sum["automatic"] += int(auto)
        source_counts = catalogs[cat]["sourceCounts"]
        if state in source_counts:
            source_counts[state] = n
        if state in ("pending", "manual"):
            catalogs[cat][state] = terms
        if state in ("mapped", "ignored"):
            catalogs[cat][state] = n
        if state == "mapped":
            source_counts["judge"] = int(judge)
            source_counts["direct"] = int(direct)
            judge_mapped += int(judge)
            direct_mapped += int(direct)
    # Match the candidate screen, including withdrawal of superseded portraits.
    _, kb, _ = catalog_table("skill")
    live = current_skill_sources(c)
    skills = c.scalar(
        select(func.count(func.distinct(live.c.concept_code)))
        .select_from(live.join(kb, kb.c.concept_code == live.c.concept_code))
        .where(live.c.status == "manual", kb.c.is_deleted == 0, kb.c.state == 3)
    )
    return {
        "manualSkills": skills,
        "judgeMappedOccurrences": judge_mapped,
        "directMappedOccurrences": direct_mapped,
        "mode": settings.knowledge_governance_mode,
        "version": current_lexicon_version(c),
        "model": settings.knowledge_model_review_enabled
        and bool(settings.dashscope_api_key),
        "status": status,
        "catalogs": sorted(
            catalogs.values(),
            key=lambda item: (-item["manual"], -item["pending"], item["catalog"]),
        ),
    }
