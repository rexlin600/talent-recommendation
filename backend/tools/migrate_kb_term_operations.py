"""Add and verify the local knowledge operations table without deleting legacy data."""

import argparse
from pathlib import Path

from sqlalchemy import create_engine, func, inspect, select, text

from app.core.config import Settings
from app.models.knowledge import (
    CATALOGS,
    audit_kb_mapping_occurrence,
    ops_kb_term_occurrence,
)
from app.services.knowledge.ops_occurrence import backfill, status_for_queries

DDL = (
    Path(__file__).resolve().parents[2]
    / "backend/tools/legacy_schema_sql/2026-12-15-kb-term-operations.sql"
)


def reconcile(conn):
    old, new = audit_kb_mapping_occurrence.c, ops_kb_term_occurrence.c
    source = audit_kb_mapping_occurrence.outerjoin(
        ops_kb_term_occurrence, new.id == old.id
    )
    source_filters = (old.catalog.in_(CATALOGS),)
    old_count = conn.scalar(
        select(func.count()).select_from(source).where(*source_filters)
    )
    missing = conn.scalar(
        select(func.count())
        .select_from(source)
        .where(*source_filters, new.id.is_(None))
    )
    # Keep the old result reference as an independent comparison, not a fallback.
    states = dict(
        conn.execute(select(new.status, func.count()).group_by(new.status)).all()
    )
    inconsistencies = conn.scalar(
        select(func.count())
        .select_from(source)
        .where(
            *source_filters,
            new.id.is_not(None),
            (
                (old.is_active != (new.is_deleted == 0))
                | (
                    status_for_queries()
                    != func.if_(old.status == "deferred", "manual", old.status)
                )
                | ((old.status == "mapped") & ~new.target_ref.op("<=>")(old.reference))
            ),
        )
    )
    orphaned = conn.scalar(
        select(func.count())
        .select_from(
            ops_kb_term_occurrence.outerjoin(
                audit_kb_mapping_occurrence, old.id == new.id
            )
        )
        .where(old.id.is_(None))
    )
    print(
        f"可迁移来源 {old_count}，缺失 {missing}，状态或引用不一致 {inconsistencies}，孤立记录 {orphaned}；分布 {states}"
    )
    return missing + inconsistencies + orphaned


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--apply", action="store_true", help="创建新表并回填；不修改旧表"
    )
    parser.add_argument("--schema", required=True, help="确认目标为指定本机 schema")
    options = parser.parse_args()
    engine = create_engine(Settings().require_database_url())
    if (
        engine.url.host not in ("127.0.0.1", "localhost", "::1")
        or engine.url.database != options.schema
    ):
        parser.error("Only the explicitly selected local database can be used")
    print(f"目标: {engine.url.host}:{engine.url.port}/{engine.url.database}")
    with engine.connect() as c:
        if options.apply:
            # The migration contains exactly one CREATE TABLE plus annotation.
            c.execute(text(DDL.read_text(encoding="utf-8")))
            c.commit()
        elif not inspect(c).has_table(ops_kb_term_occurrence.name):
            print(
                "新表未创建；旧来源记录",
                c.scalar(select(func.count()).select_from(audit_kb_mapping_occurrence)),
            )
            return
    if options.apply:
        print("本次回填行数", backfill(engine))
    with engine.connect() as c:
        if reconcile(c):
            raise SystemExit(1)


if __name__ == "__main__":
    main()
