"""Count current mappings rather than historical attempts or generated cases."""

from sqlalchemy import Connection, func, select
from sqlalchemy.sql.selectable import CTE

from app.dao.knowledge.catalog import catalog_table, current_lexicon_version
from app.dao.knowledge.directory import live
from app.models.knowledge import CATALOGS
from app.models.knowledge import audit_kb_mapping_occurrence as occ
from app.schemas.knowledge.mapping import CatalogName
from app.services.knowledge.skill_review import current_skill_sources


def current_sources(connection: Connection, catalog: CatalogName | None = None) -> CTE:
    """仅技能目录和跨目录查询需要核验当前画像的技能来源。"""
    skills = (
        current_skill_sources(connection, include_ignored=True)
        if catalog in (None, "skill")
        else None
    )
    return live(catalog, skills)


def overview(c, settings):

    ids = current_sources(c)
    o = occ.c
    grouped = c.execute(
        select(
            o.catalog,
            o.status,
            func.count(),
            func.count(func.distinct(o.term_key)),
            func.sum(o.auto_revision.is_not(None)),
        )
        .join(ids, ids.c.id == o.id)
        .group_by(o.catalog, o.status)
    )
    status = {}
    catalogs = {
        cat: {"catalog": cat, "pending": 0, "manual": 0, "mapped": 0, "ignored": 0}
        for cat in CATALOGS
    }
    for cat, state, n, terms, auto in grouped:
        state_sum = status.setdefault(
            state, {"terms": 0, "occurrences": 0, "automatic": 0}
        )
        state_sum["terms"] += terms
        state_sum["occurrences"] += n
        state_sum["automatic"] += int(auto)
        if state in ("pending", "manual"):
            catalogs[cat][state] = terms
        if state in ("mapped", "ignored"):
            catalogs[cat][state] = int(auto)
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
