"""Backfill the 12-character catalog keys and rewrite their stored references.

Run in a maintenance window after a full backup. Without --apply only report
planned changes. DDL is resumable, all data updates share one transaction.
"""

import argparse
import json
from collections import defaultdict
from hashlib import sha256
from pathlib import Path

from sqlalchemy import inspect, text

from app.common.util.knowledge_code import (
    PREFIXES,
    code_pattern,
    concept_code,
    valid_code,
)
from app.common.util.resume_text_util import resume_lookup_key
from app.core.config import Settings
from app.core.database.engine import database_engine

# Only these columns carry references. Raw documents, names, aliases, issuer IDs
# and free-text evidence must not be subjected to SQL string replacement.
REFERENCES = {
    "resume_education": "major_concept_code",
    "resume_intent": "expected_position_concept_code expected_industry_concept_code expected_function_concept_code",
    "resume_project_experience": "position_concept_code industry_concept_code function_concept_code",
    "resume_work_experience": "position_concept_code industry_concept_code function_concept_code",
    "resume_skill": "concept_code",
    "resume_language": "concept_code",
    "job_basic": "title_concept_code industry_concept_code",
    "job_portrait_requirement_term": "concept_ref concept_code",
    "talent_portrait_signal": "concept_code",
    "audit_kb_mapping_occurrence": "reference path",
    "audit_kb_mapping_review": "target_reference",
    "ops_kb_term_occurrence": "target_ref source_path",
}
SNAPSHOTS = {
    "audit_kb_mapping_occurrence": "suggestion_json",
    "audit_kb_mapping_review": "result",
    "parse_snapshot": "parsed_json quality_findings",
    "resume_archive_state": "portrait_knowledge_snapshot",
    "talent_portrait": "source_manifest build_meta",
    "talent_portrait_signal": "details_json",
    "job_portrait_requirement": "adjustment",
    "recommend_match": "score_detail",
    "recommend_match_item": "result",
    "talent_match_candidate": "matched_evidence",
}
KB_JSON = "industry_json function_json implies_json related_json relation_rules"
TABLES = {"kb_" + name: name for name in PREFIXES}
TABLES.update(kb_company="company", kb_school="school", kb_region="region")


def code_column(cat):
    return "major_code" if cat == "major" else "concept_code"


def migrated_code(cat, old, name, issuer=None):
    if old and valid_code(cat, old):
        return old
    if cat == "certificate":
        key = name + "\0" + issuer
    elif cat == "skill" and old.startswith("extracted-"):
        key = resume_lookup_key(name)
    else:
        key = old
    return concept_code(cat, key)


def remap(value, keys):
    if isinstance(value, str):
        if value.startswith("mention."):
            return "mention." + keys.get(value[8:], value[8:])
        return keys.get(value, value)
    if isinstance(value, list):
        return [remap(item, keys) for item in value]
    if isinstance(value, dict):
        result = {keys.get(k, k): remap(v, keys) for k, v in value.items()}
        if len(result) != len(value):
            raise ValueError("编码替换会覆盖快照中的同名键")
        return result
    return value


def columns(c):
    data = defaultdict(dict)
    for row in c.execute(
        text("""
        SELECT TABLE_NAME, COLUMN_NAME, COLUMN_TYPE, IS_NULLABLE, COLUMN_COMMENT,
               COLUMN_KEY, DATA_TYPE FROM information_schema.columns
        WHERE table_schema=DATABASE()
        """)
    ).mappings():
        data[row["TABLE_NAME"]][row["COLUMN_NAME"]] = row
    return data


def plan(c, schema, lock=False):
    keys, codes, assignments = {}, set(), {}
    suffix = " FOR UPDATE" if lock else ""
    for cat in PREFIXES:
        table = "kb_" + cat
        col = code_column(cat)
        old_col = col if col in schema[table] else "NULL"
        label = {"certificate": "certificate_name", "major": "major_name"}.get(
            cat, "concept_name"
        )
        issuer = "issuer_name" if cat == "certificate" else "NULL"
        for pk, old, name, source in c.exec_driver_sql(
            f"SELECT id,{old_col},{label},{issuer} FROM {table} ORDER BY id" + suffix
        ):
            new = migrated_code(cat, old, name, source)
            if new in codes or new in keys or old in keys or old in codes:
                raise ValueError(f"{table} id={pk} 编码冲突，未执行更新")
            codes.add(new)
            if old == new:
                continue
            assignments[table, pk] = new
            if old:
                keys[old] = new
    return keys, assignments


def changes(c, schema, keys, assignments, lock=False):
    for table in dict.fromkeys([*TABLES, *REFERENCES, *SNAPSHOTS]):
        if table not in schema:
            continue
        cat = TABLES.get(table)
        meta = schema[table]
        names = REFERENCES.get(table, "").split()
        names += SNAPSHOTS.get(table, "").split()
        if cat:
            names.extend(KB_JSON.split())
            if cat in PREFIXES and cat != "certificate":
                names.extend(["parent_code", "standard_code"])
        names = [name for name in names if name in meta]
        (pk,) = [name for name, col in meta.items() if col["COLUMN_KEY"] == "PRI"]
        extra = (
            ["source_field", "context"]
            if table == "audit_kb_mapping_occurrence"
            else []
        )
        query = f"SELECT {','.join([pk, *names, *extra])} FROM {table} ORDER BY {pk}"
        if lock:
            query += " FOR UPDATE"
        for row in c.exec_driver_sql(query).mappings():
            data = {}
            if (table, row[pk]) in assignments:
                data[code_column(cat)] = assignments[table, row[pk]]
            for name in names:
                value = row[name]
                if value is None:
                    continue
                is_json = meta[name]["DATA_TYPE"] == "json"
                old = json.loads(value) if is_json else value
                new = remap(old, keys)
                if old != new:
                    data[name] = json.dumps(new, ensure_ascii=False) if is_json else new
            if "path" in data and data["path"].startswith("mention."):
                content = "\n".join(
                    (data["path"][8:], row["source_field"], row["context"] or "")
                )
                data["source_hash"] = sha256(content.encode()).hexdigest()
            if data:
                yield table, pk, row[pk], data


def update_rows(c, schema, rows):
    # Group identical sets of columns. Bound each statement to a page of keys.
    batches = defaultdict(list)
    for table, pk, ident, data in rows:
        batches[table, pk, tuple(data)].append((ident, data))
    for (table, pk, fields), batch in batches.items():
        for start in range(0, len(batch), 200):
            chunk = batch[start : start + 200]
            args, sets = [], []
            for column in fields:
                cases = " WHEN %s THEN %s" * len(chunk)
                sets.append(f"{column}=CASE {pk}{cases} END")
                for ident, data in chunk:
                    args.extend((ident, data[column]))
            if "updated_at" in schema[table]:
                sets.append("updated_at=updated_at")
            args.extend(ident for ident, _ in chunk)
            placeholders = ",".join(["%s"] * len(chunk))
            result = c.exec_driver_sql(
                f"UPDATE {table} SET {','.join(sets)} WHERE {pk} IN ({placeholders})",
                tuple(args),
            )
            if result.rowcount != len(chunk):
                raise RuntimeError(f"{table} 记录数已变化")


def ddl(c, schema, finish=False):
    for table, meta in schema.items():
        cat = TABLES.get(table)
        if table not in REFERENCES and cat not in PREFIXES:
            continue
        actions = []
        if table == "kb_certificate" and "concept_code" not in meta:
            actions.append(
                "ADD concept_code CHAR(12) COLLATE utf8mb4_bin NULL COMMENT '标准证书编码' AFTER id"
            )
        for name, info in meta.items():
            size = info["COLUMN_TYPE"]
            widen = size == "char(8)" and name.endswith("_code")
            shrink = (
                cat in ("skill", "language")
                and name in ("concept_code", "parent_code")
                and size != "char(12)"
            )
            require = (
                table == "kb_certificate"
                and name == "concept_code"
                and info["IS_NULLABLE"] == "YES"
            )
            if not (widen if not finish else shrink or require):
                continue
            null = "NOT NULL" if require or info["IS_NULLABLE"] == "NO" else "NULL"
            comment = info["COLUMN_COMMENT"].replace("'", "''")
            actions.append(
                f"MODIFY {name} CHAR(12) COLLATE utf8mb4_bin {null} COMMENT '{comment}'"
            )
        if finish and cat in PREFIXES:
            if cat == "certificate" and not any(
                index["unique"] and index["column_names"] == ["concept_code"]
                for index in inspect(c).get_indexes(table)
            ):
                actions.append("ADD UNIQUE KEY uk_kb_certificate_code (concept_code)")
            check = f"ck_{table}_code"
            if not c.scalar(
                text(
                    "SELECT 1 FROM information_schema.table_constraints "
                    "WHERE constraint_schema=DATABASE() AND table_name=:t AND constraint_name=:n"
                ),
                {"t": table, "n": check},
            ):
                actions.append(
                    f"ADD CONSTRAINT {check} CHECK (REGEXP_LIKE({code_column(cat)}, '{code_pattern(cat)}', 'c'))"
                )
        if actions:
            yield f"ALTER TABLE {table} " + ", ".join(actions)


def migrate(engine, apply=False, mapping=None):
    from collections import Counter

    with engine.connect() as c:
        schema = columns(c)
        if {
            "kb_mapping_occurrence",
            "kb_mapping_review_event",
            "ops_kb_mapping_occurrence",
            "ops_kb_mapping_review_event",
        }.intersection(schema):
            raise ValueError("此历史编码迁移只支持旧三表结构，不可用于两表运营库")
        keys, assignments = plan(c, schema)
        counts = Counter(t for t, _, _, _ in changes(c, schema, keys, assignments))
        print("编码更新", len(assignments), "涉及记录", dict(counts))
        if not apply:
            return
        if assignments:
            if not mapping:
                raise ValueError("请用 --mapping 指定新旧编码对照文件")
            with mapping.open("x", encoding="utf-8") as stream:
                json.dump(
                    {
                        "references": keys,
                        "certificates": {
                            str(pk): code
                            for (t, pk), code in assignments.items()
                            if t == "kb_certificate"
                        },
                    },
                    stream,
                    indent=2,
                )
        for sql in ddl(c, schema):
            c.exec_driver_sql(sql)
        c.commit()
        if assignments:
            with c.begin():
                schema = columns(c)
                if plan(c, schema, lock=True) != (keys, assignments):
                    raise RuntimeError("词库已变化，请重新预检")
                update_rows(c, schema, changes(c, schema, keys, assignments, lock=True))
                if plan(c, schema)[1] or next(changes(c, schema, keys, {}), None):
                    raise RuntimeError("仍有旧编码，回滚本次更新")
                for table in {table for table, _ in assignments}:
                    c.exec_driver_sql(
                        f"UPDATE {table} SET catalog_revision=catalog_revision+1, "
                        "updated_at=updated_at ORDER BY catalog_revision DESC,id LIMIT 1"
                    )
        for sql in ddl(c, columns(c), finish=True):
            c.exec_driver_sql(sql)
        c.commit()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    parser.add_argument("--mapping", type=Path)
    args = parser.parse_args()
    engine = database_engine(Settings())
    try:
        migrate(engine, args.apply, args.mapping)
    finally:
        engine.dispose()
