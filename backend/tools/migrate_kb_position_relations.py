"""Guarded local-only position schema migration. Never drop populated relations."""

import argparse
import json
import os
from hashlib import sha256
from pathlib import Path

from sqlalchemy import create_engine, inspect, text

from app.core.config import Settings

FIELDS = ("related_json", "function_json", "relation_rules")
DDL = (
    Path(__file__).resolve().parents[2]
    / "backend/tools/legacy_schema_sql/2026-12-15-kb-position-relations-description.sql"
)


def snapshot(c):
    redirect = "standard_code" if any(
        item["name"] == "standard_code" for item in inspect(c).get_columns("kb_position")
    ) else "NULL"
    rows = [
        tuple(r)
        for r in c.execute(
            text(
                f"SELECT id, concept_code, parent_code, {redirect}, industry_json "
                "FROM kb_position ORDER BY id"
            )
        )
    ]
    return len(rows), sha256(json.dumps(rows, default=str).encode()).hexdigest()


def migrate(c, *, apply=False, backup=None):
    columns = {item["name"] for item in inspect(c).get_columns("kb_position")}
    retired = set(FIELDS) & columns
    before = snapshot(c)
    if not retired and "description" in columns:
        return {"changed": False, "rows": before[0]}
    if retired != set(FIELDS) or "description" in columns:
        raise ValueError("非预期的部分迁移状态；不自动覆盖")
    counts = {
        field: c.scalar(
            text(
                f"SELECT COUNT(*) FROM kb_position WHERE {field} IS NOT NULL "
                f"AND NOT (JSON_TYPE({field}) IN ('ARRAY','OBJECT') AND JSON_LENGTH({field})=0)"
            )
        )
        for field in FIELDS
    }
    result = {"changed": False, "rows": before[0], "nonempty": counts}
    if not apply:
        return result
    if any(counts.values()):
        raise ValueError(f"发现已有关系，拒绝删列：{counts}")
    if backup is None:
        raise ValueError("迁移必须指定新的本地备份文件")
    history = c.execute(
        text(
            "SELECT id,related_json,function_json,relation_rules FROM kb_position ORDER BY id"
        )
    ).mappings()
    backup = Path(backup)
    descriptor = os.open(backup, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
    with os.fdopen(descriptor, "w") as file:
        json.dump(
            {
                "ddl": c.execute(text("SHOW CREATE TABLE kb_position")).one()[1],
                "before": before,
                "removed_column_values": [dict(row) for row in history],
            },
            file,
            ensure_ascii=False,
            default=str,
        )
        file.flush()
        os.fsync(file.fileno())
    c.execute(text(DDL.read_text(encoding="utf8")))
    c.commit()
    if snapshot(c) != before:
        raise RuntimeError("迁移期间保留字段不一致；请核对备份与并发写入")
    return {**result, "changed": True}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--schema", required=True)
    parser.add_argument("--backup", type=Path)
    parser.add_argument("--apply", action="store_true")
    opts = parser.parse_args()
    engine = create_engine(Settings().require_database_url())
    if (
        engine.url.host not in ("localhost", "127.0.0.1", "::1")
        or engine.url.database != opts.schema
    ):
        parser.error("Only the explicitly selected local database can be used")
    name = (
        "talent:kb-mapping:"
        + sha256(f"{opts.schema}:kb_position".encode()).hexdigest()[:40]
    )
    with engine.connect() as c:
        if (
            opts.apply
            and c.scalar(text("SELECT GET_LOCK(:name, 5)"), {"name": name}) != 1
        ):
            raise SystemExit("岗位词库正在写入，未执行迁移")
        try:
            print(
                json.dumps(
                    migrate(c, apply=opts.apply, backup=opts.backup), ensure_ascii=False
                )
            )
        finally:
            if opts.apply:
                c.execute(text("SELECT RELEASE_LOCK(:name)"), {"name": name})


if __name__ == "__main__":
    main()
