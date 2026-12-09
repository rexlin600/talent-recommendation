"""Plan/apply a metadata-only rename for the recommendation domain (MySQL)."""

import argparse
import json

from sqlalchemy import inspect, text

from app.common.util.database_util import database_lock
from app.core.config import Settings
from app.core.database.engine import database_engine

RENAMES = (
    ("talent_job_match", "recommend_match"),
    ("talent_job_match_item", "recommend_match_item"),
    ("talent_job_match_feedback", "recommend_match_feedback"),
)
WINDOW_TABLES = frozenset({"recommend_window", "recommend_window_item"})


def rename_plan(tables, views, *, rollback=False):
    """Reject a partial or ambiguous namespace before any DDL runs."""
    pairs = tuple((after, before) for before, after in RENAMES) if rollback else RENAMES
    sources, destinations = map(frozenset, zip(*pairs, strict=True))
    if (sources | destinations | WINDOW_TABLES) & views:
        raise RuntimeError("推荐域存在同名视图；不能安全执行表名迁移。")
    if not WINDOW_TABLES <= tables:
        raise RuntimeError("推荐窗口基础表不完整；请先完成统一画像结构升级。")
    if sources <= tables and not destinations & tables:
        return pairs
    if destinations <= tables and not sources & tables:
        return ()
    raise RuntimeError("推荐表新旧名称混存或缺失；未执行任何改名。请检查库结构。")


def legacy_cutover_plan(tables, views):
    """Compatibility for the initial portrait cutover, which creates new detail tables."""
    old_names, new_names = map(frozenset, zip(*RENAMES, strict=True))
    if (old_names | new_names | WINDOW_TABLES) & views:
        raise RuntimeError("推荐域存在同名视图；请先解决结构冲突。")
    if tables & old_names and tables & new_names:
        raise RuntimeError("推荐域存在混存的新旧表；请先核对存量数据。")
    if RENAMES[0][0] in tables:
        return tuple((source, target) for source, target in RENAMES if source in tables)
    return ()


def rename_sql(connection, pairs):
    quote = connection.dialect.identifier_preparer.quote_identifier
    return "RENAME TABLE " + ", ".join(
        f"{quote(before)} TO {quote(after)}" for before, after in pairs
    )


def check_sql_dependents(connection, pairs):
    """MySQL does not rewrite arbitrary stored SQL that refers to old names."""
    sources = tuple(before.casefold() for before, _ in pairs)
    for catalog, schema, label, definition in (
        ("VIEWS", "TABLE_SCHEMA", "TABLE_NAME", "VIEW_DEFINITION"),
        ("TRIGGERS", "TRIGGER_SCHEMA", "TRIGGER_NAME", "ACTION_STATEMENT"),
        ("ROUTINES", "ROUTINE_SCHEMA", "ROUTINE_NAME", "ROUTINE_DEFINITION"),
        ("EVENTS", "EVENT_SCHEMA", "EVENT_NAME", "EVENT_DEFINITION"),
    ):
        definitions = connection.execute(
            text(
                f"SELECT {label}, {definition} FROM information_schema.{catalog} "
                f"WHERE {schema} = DATABASE()"
            )
        )
        blockers = [
            name
            for name, body in definitions
            if body is None or any(source in body.casefold() for source in sources)
        ]
        if blockers:
            raise RuntimeError(
                f"{catalog} 存在依赖旧表名或定义不可见的对象（{len(blockers)} 个）；"
                "请先核对并迁移这些对象。"
            )


def execute_renames(connection, pairs):
    """Use one atomic RENAME statement and bound lock wait; no row reconstruction."""
    if not pairs:
        return
    if connection.dialect.name != "mysql":
        raise RuntimeError("该迁移仅适用于当前 MySQL 数据库。")
    check_sql_dependents(connection, pairs)
    previous = connection.exec_driver_sql(
        "SELECT @@SESSION.lock_wait_timeout"
    ).scalar_one()
    connection.exec_driver_sql("SET SESSION lock_wait_timeout = 5")
    try:
        connection.exec_driver_sql(rename_sql(connection, pairs))
    finally:
        connection.exec_driver_sql(f"SET SESSION lock_wait_timeout = {int(previous)}")


def run(connection, *, apply=False, rollback=False):
    inspector = inspect(connection)
    pairs = rename_plan(
        set(inspector.get_table_names()),
        set(inspector.get_view_names()),
        rollback=rollback,
    )
    if not pairs:
        return {"status": "already_aligned", "renames": []}
    if not apply and connection.dialect.name == "mysql":
        check_sql_dependents(connection, pairs)
    if apply:
        execute_renames(connection, pairs)
        current = inspect(connection)
        if rename_plan(
            set(current.get_table_names()),
            set(current.get_view_names()),
            rollback=rollback,
        ):
            raise RuntimeError("未能核实迁移后的表名；不要启动应用，请检查数据库。")
    return {
        "status": "applied" if apply else "plan",
        "renames": pairs,
        "sql": rename_sql(connection, pairs),
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--apply", action="store_true", help="先停写并备份，再执行表名迁移"
    )
    parser.add_argument("--rollback", action="store_true", help="把新表名改回旧表名")
    args = parser.parse_args()
    settings = Settings()
    engine = database_engine(settings)
    try:
        if args.apply:
            with database_lock(engine, "recommend-rename") as acquired:
                if not acquired:
                    raise RuntimeError("另一个推荐表迁移正在运行。")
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
