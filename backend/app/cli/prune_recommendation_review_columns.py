"""Remove the obsolete workbench-only diagnostic counters without deleting rows."""

import argparse
import json

from sqlalchemy import inspect, text

from app.common.util.database_util import database_lock
from app.core.config import Settings
from app.core.database.engine import database_engine

COLUMNS = ("unknown_count", "excluded_count")
WINDOW = "recommend_window"
SCHEMA_SIGNATURE = frozenset(
    {
        "id",
        "job_id",
        "job_facts_token",
        "replacement_window_id",
        "after_talent_id",
        "scan_complete",
        "window_size",
    }
)


def plan(tables):
    schema = set(tables)
    if not SCHEMA_SIGNATURE <= schema:
        raise RuntimeError("未找到预期的推荐窗口表结构，未执行迁移。")
    present = schema.intersection(COLUMNS)
    if present == set(COLUMNS):
        return COLUMNS
    if not present:
        return ()
    raise RuntimeError("发现部分计数列已经移除。请核对库结构后重试。")


def run(connection, *, apply=False):
    inspector = inspect(connection)
    if WINDOW not in inspector.get_table_names():
        raise RuntimeError("推荐窗口表不存在。")
    upcoming = plan(column["name"] for column in inspector.get_columns(WINDOW))
    if not upcoming:
        return {"status": "already_clean", "columns": []}
    if connection.dialect.name != "mysql":
        raise RuntimeError("只支持 MySQL。")
    engine = connection.execute(
        text(
            "SELECT ENGINE FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=:table_name"
        ),
        {"table_name": WINDOW},
    ).scalar_one_or_none()
    if (engine or "").casefold() != "innodb":
        raise RuntimeError("期望 InnoDB 推荐窗口表。")
    index_columns = {
        name for item in inspector.get_indexes(WINDOW) for name in item["column_names"]
    }
    if index_columns.intersection(upcoming):
        raise RuntimeError("发现计数列上的依赖索引，未执行迁移。")
    check = connection.exec_driver_sql(
        """SELECT
        (SELECT COUNT(*) FROM information_schema.VIEWS WHERE TABLE_SCHEMA=DATABASE()
         AND (VIEW_DEFINITION IS NULL OR
            (LOCATE('recommend_window', VIEW_DEFINITION)>0 AND (
            LOCATE('unknown_count', VIEW_DEFINITION)>0 OR LOCATE('excluded_count', VIEW_DEFINITION)>0)))) +
        (SELECT COUNT(*) FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA=DATABASE()
         AND (LOCATE('unknown_count', ACTION_STATEMENT)>0 OR LOCATE('excluded_count', ACTION_STATEMENT)>0))
        """
    ).scalar_one()
    if check:
        raise RuntimeError("发现或无法排查窗口计数列依赖，请先核对视图与触发器。")
    if apply:
        limit = connection.exec_driver_sql(
            "SELECT @@SESSION.lock_wait_timeout"
        ).scalar_one()
        connection.exec_driver_sql("SET SESSION lock_wait_timeout=5")
        try:
            connection.exec_driver_sql(
                "ALTER TABLE recommend_window DROP COLUMN unknown_count, DROP COLUMN excluded_count"
            )
        finally:
            connection.exec_driver_sql(f"SET SESSION lock_wait_timeout={int(limit)}")
        if plan(column["name"] for column in inspect(connection).get_columns(WINDOW)):
            raise RuntimeError("不能验证迁移结果，请停止并检查目标库。")
    return {"status": "applied" if apply else "plan", "columns": list(upcoming)}


def sync_scope_comments(connection):
    """Align only the changed metadata; reuse existing types and defaults verbatim."""
    definitions = (
        (
            "recommend_window_item",
            {
                "match_id": "关联的人岗匹配结果 ID，旧版未通过的核验记录可为空",
                "decision": "资格核验 eligible 已通过并允许列入推荐、unknown 旧版缺证记录、excluded 旧版未通过记录；新版本只保存 eligible",
            },
        ),
    )
    for table, comments in definitions:
        columns = {col["name"]: col for col in inspect(connection).get_columns(table)}
        changes = [
            name
            for name, value in comments.items()
            if columns[name].get("comment") != value
        ]
        if not changes:
            continue
        ddl = connection.exec_driver_sql(f"SHOW CREATE TABLE `{table}`").one()[1]
        clauses = []
        for name in changes:
            prefix = f"`{name}` "
            line = next(
                row.strip()
                for row in ddl.splitlines()
                if row.strip().startswith(prefix)
            )
            definition = line.rstrip(",").split(" COMMENT ", 1)[0]
            clauses.append(f"MODIFY COLUMN {definition} COMMENT %s")
        connection.exec_driver_sql(
            f"ALTER TABLE `{table}` " + ", ".join(clauses),
            tuple(comments[name] for name in changes),
        )
    comment = "通过硬性资格的人才逐条条件证据快照；兼容历史核验快照"
    if (
        inspect(connection).get_table_comment("recommend_match_item").get("text")
        != comment
    ):
        connection.exec_driver_sql(
            "ALTER TABLE recommend_match_item COMMENT = %s", (comment,)
        )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--apply", action="store_true", help="停写并验证备份后，移除两个无用计数列"
    )
    args = parser.parse_args()
    engine = database_engine(Settings())
    try:
        if args.apply:
            with database_lock(engine, "recommend-review-counters-prune") as held:
                if not held:
                    raise RuntimeError("另一个推荐计数列迁移正在运行。")
                with engine.begin() as connection:
                    result = run(connection, apply=True)
                    sync_scope_comments(connection)
        else:
            with engine.connect() as connection:
                result = run(connection)
        print(json.dumps(result, ensure_ascii=False, indent=2))
    finally:
        engine.dispose()


if __name__ == "__main__":
    main()
