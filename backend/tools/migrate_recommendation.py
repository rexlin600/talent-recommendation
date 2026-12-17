"""Install the additive recommendation schema and check immutable binding keys.

Run without --apply to inspect. No data rewrite, historical reclassification,
DROP or inferred approval takes place in this schema migration.
"""

import argparse

from sqlalchemy import inspect
from sqlalchemy.dialects.mysql import JSON

from app.common.util.database_util import database_lock
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.models.job import job_recommend_policy
from app.models.talent import talent_fact_review

_ADDITIONS = (job_recommend_policy, talent_fact_review)
_REQUIREMENTS = "job_portrait_requirement"


def missing(connection):
    db = inspect(connection)
    tables = set(db.get_table_names())
    if not {"job_portrait", _REQUIREMENTS, "talent_portrait"} <= tables:
        raise RuntimeError("请先安装岗位和人才画像基础表。")
    plan = []
    spec = next(
        (c for c in db.get_columns(_REQUIREMENTS) if c["name"] == "rule_spec"), None
    )
    if spec is None:
        plan.append("rule_spec")
    elif not spec["nullable"] or not isinstance(spec["type"], JSON):
        raise RuntimeError("rule_spec 必须是可空 JSON，请检查现有列。")
    for table in _ADDITIONS:
        if table.name not in tables:
            plan.append(table.name)
            continue
        columns = {c["name"]: c for c in db.get_columns(table.name)}
        indexes = {
            i["name"]: (bool(i["unique"]), i["column_names"])
            for i in db.get_indexes(table.name)
        }
        for column in table.columns:
            c = columns.get(column.name)
            if (
                not c
                or c["nullable"] != column.nullable
                or c["type"]._type_affinity != column.type._type_affinity
                or getattr(c["type"], "length", None)
                != getattr(column.type, "length", None)
            ):
                raise RuntimeError(f"已有列与定义不符，请检查 {column}。")
        for index in table.indexes:
            if indexes.get(index.name) != (
                bool(index.unique),
                [c.name for c in index.columns],
            ):
                raise RuntimeError(f"已有索引与定义不符，请检查 {index.name}。")
        if db.get_pk_constraint(table.name)["constrained_columns"] != ["id"]:
            raise RuntimeError(f"{table.name} 缺少 id 主键。")
    return plan


def migrate(engine, *, apply=False):
    with database_lock(engine, "recommendation-schema") as acquired:
        if not acquired:
            raise RuntimeError("其他实例正在迁移。")
        with engine.connect() as conn:
            plan = missing(conn)
            if not apply or not plan:
                return plan
            conn.exec_driver_sql("SET SESSION lock_wait_timeout=5")
            if "rule_spec" in plan:
                conn.exec_driver_sql(
                    "ALTER TABLE job_portrait_requirement ADD COLUMN rule_spec JSON DEFAULT NULL "
                    "COMMENT '带版本的条件用途、受控比较式、范围与证据要求', ALGORITHM=INSTANT"
                )
            for table in _ADDITIONS:
                if table.name in plan:
                    table.create(conn)
            conn.commit()
            if missing(conn):
                raise RuntimeError("迁移后结构校验失败。")
            return plan


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--apply", action="store_true", help="Apply missing additions only"
    )
    args = parser.parse_args()
    engine = database_engine(Settings())
    try:
        actions = migrate(engine, apply=args.apply)
        print("installed" if args.apply else "planned", actions)
    finally:
        engine.dispose()


if __name__ == "__main__":
    main()
