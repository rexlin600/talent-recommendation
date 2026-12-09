"""Atomically rename the two knowledge-mapping audit tables, preserving data."""

import argparse
import json

from sqlalchemy import inspect, text

from app.cli.rename_recommendation_tables import (
    check_sql_dependents,
    execute_renames,
    rename_sql,
)
from app.common.util.database_util import database_lock
from app.core.config import Settings
from app.core.database.engine import database_engine

RENAMES = (
    ("kb_mapping_occurrence", "audit_kb_mapping_occurrence"),
    ("kb_mapping_review", "audit_kb_mapping_review"),
)
_SIGNATURES = (
    frozenset({"id", "subject_type", "subject_id", "path", "status", "review_id"}),
    frozenset({"id", "subject_type", "request_key", "catalog", "action", "result"}),
)


def rename_plan(tables, views, *, rollback=False):
    pairs = (
        tuple((target, source) for source, target in RENAMES) if rollback else RENAMES
    )
    sources, targets = map(frozenset, zip(*pairs, strict=True))
    if (sources | targets) & views:
        raise RuntimeError("知识库审核表存在同名视图；未执行改名。")
    if sources <= tables and not targets & tables:
        return pairs
    if targets <= tables and not sources & tables:
        return ()
    raise RuntimeError("知识库审核表缺失或新旧名称混存；未执行改名。")


def check_rename_shape(connection, inspector, pairs):
    for (source, _), signature in zip(pairs, _SIGNATURES, strict=False):
        if not signature <= {
            column["name"] for column in inspector.get_columns(source)
        }:
            raise RuntimeError(f"{source} 不是预期的知识库映射审核表。")
        if connection.dialect.name == "mysql":
            engine = connection.execute(
                text(
                    "SELECT ENGINE FROM information_schema.TABLES "
                    "WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=:name"
                ),
                {"name": source},
            ).scalar_one_or_none()
            if (engine or "").casefold() != "innodb":
                raise RuntimeError(f"{source} 不是 InnoDB，不能执行原子改名。")


def run(connection, *, apply=False, rollback=False):
    inspector = inspect(connection)
    pairs = rename_plan(
        set(inspector.get_table_names()),
        set(inspector.get_view_names()),
        rollback=rollback,
    )
    if not pairs:
        return {"status": "already_aligned", "renames": []}
    check_rename_shape(connection, inspector, pairs)
    if not apply and connection.dialect.name == "mysql":
        check_sql_dependents(connection, pairs)
    if apply:
        execute_renames(connection, pairs)
        after = inspect(connection)
        if rename_plan(
            set(after.get_table_names()), set(after.get_view_names()), rollback=rollback
        ):
            raise RuntimeError("未核实知识库审核表已改名。")
    return {
        "status": "applied" if apply else "plan",
        "renames": pairs,
        "sql": rename_sql(connection, pairs),
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true", help="先停写并备份，再原子改名")
    parser.add_argument("--rollback", action="store_true", help="将新名恢复为旧名")
    args = parser.parse_args()
    engine = database_engine(Settings())
    try:
        if args.apply:
            with database_lock(engine, "audit-kb-mapping-rename") as acquired:
                if not acquired:
                    raise RuntimeError("另一知识库审核表改名正在运行。")
                with engine.begin() as connection:
                    result = run(connection, apply=True, rollback=args.rollback)
        else:
            with engine.connect() as connection:
                result = run(connection, rollback=args.rollback)
        print(json.dumps(result, ensure_ascii=False, indent=2))
    finally:
        engine.dispose()


if __name__ == "__main__":
    main()
