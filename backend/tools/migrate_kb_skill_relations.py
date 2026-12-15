"""Guarded local-only skill migration. Audit existing soft links before retiring them."""

import argparse
import json
import os
from hashlib import sha256
from pathlib import Path

from sqlalchemy import create_engine, inspect, text

from app.core.config import Settings

FIELDS = ("standard_code", "related_json", "relation_rules")


def snapshot(c):
    rows = [
        tuple(r)
        for r in c.execute(
            text(
                "SELECT id, concept_code, concept_name, description, parent_code, aliases, implies_json "
                "FROM kb_skill ORDER BY id"
            )
        )
    ]
    return len(rows), sha256(json.dumps(rows, default=str).encode()).hexdigest()


def migrate(c, *, apply=False, backup=None, retire_soft=False):
    columns = {item["name"] for item in inspect(c).get_columns("kb_skill")}
    if {"related_json", "description"} <= columns and not (
        {"standard_code", "relation_rules", "industry_json", "review_note", "popularity"} & columns
    ):
        return {"changed": False, "rows": snapshot(c)[0]}
    retired = set(FIELDS) & columns
    before = snapshot(c)
    legacy_industry = "industry_json" in columns
    removed = [field for field in FIELDS if field in retired]
    if legacy_industry:
        removed.append("industry_json")
    if not removed:
        return {"changed": False, "rows": before[0]}
    history = [dict(r) for r in c.execute(text(
        f"SELECT id,{','.join(removed)} FROM kb_skill ORDER BY id"
    )).mappings()]
    old_links = 0
    unsupported = []
    for row in history:
        def data(field):
            value = row.get(field)
            return json.loads(value) if isinstance(value, str) else value

        codes = data("related_json") or []
        rules = data("relation_rules") or []
        if row.get("standard_code") or data("industry_json"):
            unsupported.append(row["id"])
            continue
        if not isinstance(codes, list) or not isinstance(rules, list) or not all(
            isinstance(rule, dict)
            and rule.get("relation") == "RELATED"
            and rule.get("catalog") == "skill"
            and rule.get("gate") is False
            and rule.get("enabled", True) is True
            and rule.get("uses") == ["recall"]
            for rule in rules
        ) or {rule["ref"] for rule in rules} != set(codes):
            unsupported.append(row["id"])
        else:
            old_links += len(rules)
    result = {"changed": False, "rows": before[0], "soft_links": old_links,
              "unsupported": unsupported, "legacy_industry_column": legacy_industry}
    if not apply:
        return result
    if unsupported or (old_links and not retire_soft):
        raise ValueError(f"存在需核对的技能关系，拒绝删列：{result}")
    if backup is None:
        raise ValueError("迁移必须指定新的本地备份文件")
    backup = Path(backup)
    descriptor = os.open(backup, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
    with os.fdopen(descriptor, "w") as file:
        json.dump(
            {
                "ddl": c.execute(text("SHOW CREATE TABLE kb_skill")).one()[1],
                "before": before,
                "removed_column_values": history,
            },
            file,
            ensure_ascii=False,
            default=str,
        )
        file.flush()
        os.fsync(file.fileno())
    ddl = "ALTER TABLE kb_skill " + ", ".join(f"DROP COLUMN {field}" for field in removed)
    c.execute(text(ddl))
    c.commit()
    if snapshot(c) != before:
        raise RuntimeError("迁移期间保留字段不一致；请核对备份与并发写入")
    # Retired recall relationships must invalidate published vocabulary caches.
    if old_links:
        last = c.execute(text(
            "SELECT id, catalog_revision FROM kb_skill ORDER BY catalog_revision DESC, id LIMIT 1"
        )).first()
        c.execute(text(
            "UPDATE kb_skill SET catalog_revision=:revision WHERE id=:id"
        ), {"revision": last.catalog_revision + 1, "id": last.id})
        c.commit()
    return {**result, "changed": True}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--schema", required=True)
    parser.add_argument("--backup", type=Path)
    parser.add_argument("--apply", action="store_true")
    parser.add_argument("--retire-soft-recall-links", action="store_true")
    opts = parser.parse_args()
    engine = create_engine(Settings().require_database_url())
    if (
        engine.url.host not in ("localhost", "127.0.0.1", "::1")
        or engine.url.database != opts.schema
    ):
        parser.error("Only the explicitly selected local database can be used")
    name = (
        "talent:kb-mapping:"
        + sha256(f"{opts.schema}:kb_skill".encode()).hexdigest()[:40]
    )
    with engine.connect() as c:
        if (
            opts.apply
            and c.scalar(text("SELECT GET_LOCK(:name, 5)"), {"name": name}) != 1
        ):
            raise SystemExit("技能词库正在写入，未执行迁移")
        try:
            print(
                json.dumps(
                    migrate(c, apply=opts.apply, backup=opts.backup, retire_soft=opts.retire_soft_recall_links), ensure_ascii=False
                )
            )
        finally:
            if opts.apply:
                c.execute(text("SELECT RELEASE_LOCK(:name)"), {"name": name})


if __name__ == "__main__":
    main()
