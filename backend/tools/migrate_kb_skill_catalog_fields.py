"""Archive obsolete skill metadata and restore the optional soft-related field."""

import argparse
import json
import os
from hashlib import sha256
from pathlib import Path

from sqlalchemy import create_engine, inspect, text

from app.core.config import Settings

RETIRED = ("review_note", "popularity", "industry_json")
RELATED = "related_json"
RELATED_COMMENT = "相关技能概念编码，仅辅助召回，不用于硬条件"


def fingerprint(connection, retained):
    rows = [
        tuple(row)
        for row in connection.exec_driver_sql(
            f"SELECT {','.join(retained)} FROM kb_skill ORDER BY id"
        )
    ]
    return len(rows), sha256(json.dumps(rows, default=str).encode()).hexdigest()


def migrate(connection, *, apply=False, backup=None):
    names = [c["name"] for c in inspect(connection).get_columns("kb_skill")]
    removed = [column for column in RETIRED if column in names]
    retained = [column for column in names if column not in removed]
    changed = bool(removed or RELATED not in names)
    result = {"changed": False, "remove": removed, "add_related": RELATED not in names}
    if not changed or not apply:
        return result
    if backup is None:
        raise ValueError("应用迁移时必须指定新的本地备份文件")
    before = fingerprint(connection, retained)
    archived = []
    if removed:
        archived = [
            dict(row)
            for row in connection.exec_driver_sql(
                f"SELECT id,concept_code,{','.join(removed)} FROM kb_skill ORDER BY id"
            ).mappings()
            if any(row[column] is not None for column in removed)
        ]
    fd = os.open(backup, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
    with os.fdopen(fd, "w") as output:
        json.dump(
            {
                "ddl": connection.exec_driver_sql("SHOW CREATE TABLE kb_skill").one()[1],
                "values": archived,
                "retained_fingerprint": before,
            },
            output,
            ensure_ascii=False,
            default=str,
        )
        output.flush()
        os.fsync(output.fileno())
    clauses = [f"DROP COLUMN {column}" for column in removed]
    if RELATED not in names:
        clauses.append(
            f"ADD COLUMN {RELATED} JSON NULL COMMENT '{RELATED_COMMENT}' AFTER implies_json"
        )
    connection.exec_driver_sql("ALTER TABLE kb_skill " + ", ".join(clauses))
    connection.commit()
    if fingerprint(connection, retained) != before:
        raise RuntimeError("迁移前后保留字段不一致；请核对本地备份")
    return {**result, "changed": True, "rows": before[0], "archived_rows": len(archived)}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--schema", required=True)
    parser.add_argument("--backup", type=Path)
    parser.add_argument("--apply", action="store_true")
    options = parser.parse_args()
    engine = create_engine(Settings().require_database_url())
    if engine.url.host not in {"localhost", "127.0.0.1", "::1"} or engine.url.database != options.schema:
        parser.error("Only an explicitly selected local schema is accepted")
    key = "talent:kb-mapping:" + sha256(f"{options.schema}:kb_skill".encode()).hexdigest()[:40]
    with engine.connect() as connection:
        if options.apply and connection.scalar(text("SELECT GET_LOCK(:key,5)"), {"key": key}) != 1:
            raise RuntimeError("技能词库正在写入，未修改")
        try:
            print(json.dumps(migrate(connection, apply=options.apply, backup=options.backup), ensure_ascii=False))
        finally:
            if options.apply:
                connection.execute(text("SELECT RELEASE_LOCK(:key)"), {"key": key})


if __name__ == "__main__":
    main()
