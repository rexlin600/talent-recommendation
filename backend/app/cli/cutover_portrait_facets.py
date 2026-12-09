"""Install and backfill the unified portrait schema in a quiesced business database."""

import argparse
import json
from collections import Counter

from sqlalchemy import func, inspect, or_, select, update
from sqlalchemy.schema import CreateColumn

from app.cli.backfill_job_requirements import (
    audit_job_requirements,
    backfill_job_requirements,
)
from app.cli.backfill_talent_facets import backfill as backfill_talent_facets
from app.cli.rename_kb_mapping_audit_tables import (
    check_rename_shape as check_audit_rename_shape,
    rename_plan as audit_rename_plan,
)
from app.cli.rename_job_portrait_tables import (
    check_rename_shape,
    rename_plan as job_portrait_rename_plan,
)
from app.cli.rename_recommendation_tables import execute_renames, legacy_cutover_plan
from app.common.util.database_util import database_lock
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.models.job_portrait import (
    job_portrait,
    job_portrait_requirement,
    job_portrait_requirement_evidence,
    job_portrait_requirement_term,
)
from app.models.knowledge import (
    kb_concept_edge,
    kb_concept_expansion,
    kb_facet,
    audit_kb_mapping_occurrence,
    kb_release,
)
from app.models.recommendation import (
    recommend_match,
    recommend_match_feedback,
    recommend_match_item,
    recommend_window,
    recommend_window_item,
)
from app.models.resume import resume_intent
from app.models.system import sys_talent_search_refresh
from app.models.talent import (
    talent_portrait,
    talent_portrait_finding,
    talent_portrait_signal,
)
from app.services.concepts import import_catalog_edges, publish_lexicon, seed_facets
from app.services.talent.search_projection import sync_search_projections

_NEW_TABLES = (
    kb_facet,
    kb_release,
    kb_concept_edge,
    kb_concept_expansion,
    job_portrait_requirement,
    job_portrait_requirement_term,
    job_portrait_requirement_evidence,
    recommend_match_item,
    recommend_match_feedback,
)
_UPGRADED_COLUMNS = {
    job_portrait_requirement_term: ("max_soft", "recency_months"),
    resume_intent: (
        "preference",
        "night_shift_acceptance",
        "rotating_shift_acceptance",
        "travel_acceptance",
        "on_site_assignment_acceptance",
        "max_travel_days_per_month",
    ),
    job_portrait: ("facet_version", "lexicon_version"),
    talent_portrait: ("facet_version", "lexicon_version"),
    talent_portrait_finding: ("facet_code",),
    talent_portrait_signal: ("facet_code", "facet_version", "lexicon_version"),
    audit_kb_mapping_occurrence: (
        "job_portrait_token",
        "job_requirement_id",
        "job_requirement_term_id",
    ),
    recommend_window: ("job_title", "facet_version", "lexicon_version", "assessed_on"),
    recommend_window_item: ("profile_version",),
    recommend_match: ("facet_version", "lexicon_version", "assessed_on"),
}


def install_schema(connection):
    schema = inspect(connection)
    existing_tables = set(schema.get_table_names())
    required_tables = {
        model.name for model in _UPGRADED_COLUMNS if model not in _NEW_TABLES
    }
    # Pre-unified databases may not yet contain the two detail tables.
    views = set(schema.get_view_names())
    recommendation_renames = legacy_cutover_plan(existing_tables, views)
    portrait_renames = job_portrait_rename_plan(existing_tables, views, allow_absent=True)
    check_rename_shape(connection, schema, portrait_renames)
    audit_renames = audit_rename_plan(existing_tables, views)
    check_audit_rename_shape(connection, schema, audit_renames)
    renames = (*recommendation_renames, *portrait_renames, *audit_renames)
    renamed_tables = (existing_tables - {source for source, _ in renames}) | {
        target for _, target in renames
    }
    missing = sorted(required_tables - renamed_tables)
    if missing:
        raise RuntimeError(f"待切换库缺少预切换表结构：{'、'.join(missing)}")
    if job_portrait_requirement.name in existing_tables and not {
        "job_profile_id",
        "portrait_token",
        "facet_code",
    }.issubset(column["name"] for column in schema.get_columns(job_portrait_requirement.name)):
        raise RuntimeError(
            "现有 job_portrait_requirement 表仍为旧档案结构，请先完成岗位档案结构对齐"
        )
    if renames:
        execute_renames(connection, renames)
        schema = inspect(connection)
    for model in _NEW_TABLES:
        model.create(connection, checkfirst=True)
    quote = connection.dialect.identifier_preparer.quote
    for model, names in _UPGRADED_COLUMNS.items():
        existing = {item["name"] for item in schema.get_columns(model.name)}
        clauses = [
            f"ADD COLUMN {CreateColumn(model.c[name]).compile(dialect=connection.dialect)}"
            for name in names
            if name not in existing
        ]
        if clauses:
            connection.exec_driver_sql(
                f"ALTER TABLE {quote(model.name)} {', '.join(clauses)}"
            )
    signal_indexes = {
        index["name"] for index in schema.get_indexes(talent_portrait_signal.name)
    }
    for index in talent_portrait_signal.indexes:
        if (
            index.name == "idx_profile_signal_facet"
            and index.name not in signal_indexes
        ):
            index.create(connection)
    for index in schema.get_indexes(recommend_match.name):
        if (
            index["name"] == "uk_talent_job_match"
            and "assessed_on" not in index["column_names"]
        ):
            columns = (
                "job_id",
                "talent_id",
                "job_facts_token",
                "job_portrait_token",
                "profile_version",
                "model_version",
                "facet_version",
                "lexicon_version",
                "assessed_on",
                "is_deleted",
            )
            connection.exec_driver_sql(
                "ALTER TABLE recommend_match DROP INDEX uk_talent_job_match, "
                f"ADD UNIQUE INDEX uk_talent_job_match ({', '.join(map(quote, columns))})"
            )


def cutover(engine, actor, *, batch_size, approved_review_only=()):
    with engine.begin() as connection:
        install_schema(connection)
        seed_facets(connection)
        if connection.scalar(select(func.count()).select_from(kb_release)) == 0:
            edge_count = import_catalog_edges(connection)
            publish_lexicon(
                connection, actor, {"importedEdges": edge_count}, rebuild=True
            )
    job_counts = backfill_job_requirements(
        engine,
        actor=actor,
        batch_size=batch_size,
        approved_review_only=approved_review_only,
    )
    cursor = 0
    talent_counts = Counter()
    while True:
        with engine.begin() as connection:
            after, counts = backfill_talent_facets(
                connection, after=cursor, limit=batch_size, actor=actor, apply=True
            )
        talent_counts.update(counts)
        if after == cursor:
            break
        cursor = after
    return {"job": job_counts, "talent": dict(talent_counts)}


def refresh_search(engine, settings, batch_size):
    queue = sys_talent_search_refresh.c
    channels = []
    if settings.recommendation_es_index and settings.elasticsearch_url:
        channels.append("")
    if settings.recommendation_vector_enabled:
        if (
            not settings.recommendation_es_index
            or not settings.dashvector_endpoint
            or not settings.dashvector_collection
        ):
            raise ValueError("需要指定新版索引命名空间、DashVector 地址及集合")
        channels.append("vector_")
    if not channels:
        raise ValueError("没有配置要重建的新搜索目标")
    with engine.begin() as connection:
        connection.execute(
            update(sys_talent_search_refresh).values(
                **{
                    prefix + key: value
                    for prefix in channels
                    for key, value in (
                        ("applied_generation", 0),
                        ("retry_at", None),
                        ("failures", 0),
                    )
                }
            )
        )
    totals = Counter()
    unfinished = (
        select(func.count())
        .select_from(sys_talent_search_refresh)
        .where(
            or_(
                *(
                    queue.generation > queue[prefix + "applied_generation"]
                    for prefix in channels
                )
            )
        )
    )
    while True:
        outcome = sync_search_projections(engine, settings, batch_size)
        totals.update(outcome)
        with engine.connect() as connection:
            if not connection.scalar(unfinished):
                return dict(totals)
        if outcome["failed"] or outcome["vector_failed"] or not any(outcome.values()):
            raise RuntimeError(
                "新搜索目标尚有未确认的画像代次，请核对搜索配置和刷新结果"
            )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--apply",
        action="store_true",
        help="run while Web/RPC writers and workers are quiesced",
    )
    parser.add_argument(
        "--audit",
        action="store_true",
        help="list legacy gates requiring a recorded decision",
    )
    parser.add_argument("--approved-review-only", type=json.loads, default=[])
    parser.add_argument(
        "--refresh-search",
        action="store_true",
        help="reset delivery acknowledgements and verify the new configured targets",
    )
    parser.add_argument("--batch-size", type=int, default=100)
    args = parser.parse_args()
    if args.apply == args.audit or args.batch_size < 1:
        parser.error("choose --apply or --audit with a positive --batch-size")
    if not isinstance(args.approved_review_only, list) or not all(
        isinstance(key, str) for key in args.approved_review_only
    ):
        parser.error(
            "--approved-review-only expects the approved identifiers as a JSON string array"
        )
    settings = Settings()
    engine = database_engine(settings)
    try:
        if args.audit:
            print(
                json.dumps(
                    audit_job_requirements(engine, batch_size=args.batch_size),
                    ensure_ascii=False,
                )
            )
            return
        with database_lock(engine, "portrait-facets-cutover") as locked:
            if not locked:
                raise SystemExit("已有画像切换命令正在运行")
            result = cutover(
                engine,
                settings.resume_actor,
                batch_size=args.batch_size,
                approved_review_only=args.approved_review_only,
            )
            if result["talent"].get("stale"):
                print(json.dumps(result, ensure_ascii=False))
                raise SystemExit(
                    "当前画像来源已变化。重建受影响画像后重新核对切换结果。"
                )
            if args.refresh_search:
                result["search"] = refresh_search(engine, settings, args.batch_size)
            print(json.dumps(result, ensure_ascii=False))
    finally:
        engine.dispose()


if __name__ == "__main__":
    main()
