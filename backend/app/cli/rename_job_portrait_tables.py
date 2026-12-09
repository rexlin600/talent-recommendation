"""Atomically rename the three versioned job portrait tables in MySQL."""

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
    ("job_requirement", "job_portrait_requirement"),
    ("job_requirement_term", "job_portrait_requirement_term"),
    ("job_requirement_evidence", "job_portrait_requirement_evidence"),
)
LOCK_NAME = "job-portrait-rename"
# Identify the versioned portrait schema, not the similarly named older
# archive requirements table. The early cutover may still lack later fields.
_SIGNATURES = (
    frozenset({"id", "job_profile_id", "portrait_token", "facet_code", "legacy_table"}),
    frozenset({"id", "requirement_id", "facet_code", "kind", "label"}),
    frozenset({"id", "requirement_id", "source_table", "source_field", "source_hash"}),
)


def rename_plan(tables, views, *, rollback=False, allow_absent=False):
    """Return the all-or-none plan; absence is allowed only on initial cutover."""
    pairs = tuple((new, old) for old, new in RENAMES) if rollback else RENAMES
    sources, targets = map(frozenset, zip(*pairs, strict=True))
    namespace = sources | targets
    if namespace & views:
        raise RuntimeError("岗位画像条件表存在同名视图；未执行改名。")
    if "job_portrait" not in tables:
        raise RuntimeError("缺少岗位画像主表；未执行改名。")
    if sources <= tables and not targets & tables:
        return pairs
    if targets <= tables and not sources & tables:
        return ()
    if allow_absent and not (namespace & tables):
        return ()
    raise RuntimeError("岗位画像条件表缺失或新旧名称混存；未执行改名。")


def check_rename_shape(connection, inspector, pairs):
    """Refuse to relabel an outdated archive shape or non-atomic storage engine."""
    if not pairs:
        return
    for (name, _), signature in zip(pairs, _SIGNATURES, strict=True):
        columns = {column["name"] for column in inspector.get_columns(name)}
        if not signature <= columns:
            raise RuntimeError(f"{name} 不是已发布的岗位画像条件表结构；未执行改名。")
        if connection.dialect.name == "mysql":
            engine = connection.execute(
                text(
                    "SELECT ENGINE FROM information_schema.TABLES "
                    "WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = :name"
                ),
                {"name": name},
            ).scalar_one_or_none()
            if (engine or "").casefold() != "innodb":
                raise RuntimeError(f"{name} 不是 InnoDB 表；无法保证原子切换。")


def run(connection, *, apply=False, rollback=False):
    inspector = inspect(connection)
    pairs = rename_plan(
        set(inspector.get_table_names()), set(inspector.get_view_names()), rollback=rollback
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
            raise RuntimeError("未核实改名结果；启动应用前请检查数据库。")
    return {
        "status": "applied" if apply else "plan",
        "renames": pairs,
        "sql": rename_sql(connection, pairs),
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true", help="先停写并备份，再执行改名")
    parser.add_argument("--rollback", action="store_true", help="恢复旧表名")
    args = parser.parse_args()
    engine = database_engine(Settings())
    try:
        if args.apply:
            with database_lock(engine, LOCK_NAME) as acquired:
                if not acquired:
                    raise RuntimeError("另一岗位画像表迁移正在运行。")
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
