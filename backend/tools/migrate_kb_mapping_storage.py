"""Offline, resumable migration from three KB mapping tables to two plus archive.

Default: read-only preflight. Before --apply/--rollback, stop every backend and
worker writing these tables and take a restorable MySQL backup. Preserve the
0600 manifest until verification and any rollback are complete.
"""

import argparse
import json
import os
from collections import defaultdict
from contextlib import contextmanager
from hashlib import sha256
from pathlib import Path

from sqlalchemy import create_engine, inspect, text
from sqlalchemy.exc import DBAPIError

from app.core.config import Settings

OLD = (
    "audit_kb_mapping_occurrence",
    "audit_kb_mapping_review",
    "ops_kb_term_occurrence",
)
NEW = (
    "kb_mapping_occurrence",
    "kb_mapping_review_event",
    "kb_mapping_projection_archive",
)
SNAPSHOTS = {
    "decision_action": "decision_action",
    "decision_source": "decision_source",
    "decided_at": "decided_at",
    "target_name_snapshot": "target_name",
    "decision_reason_snapshot": "status_reason",
    "publish_alias": "publish_alias",
}
INDEX = "idx_kb_mapping_effective_review"
COLUMNS = {
    "effective_review_id": (
        "BIGINT NULL",
        "产生当前生效决定的审核事件 ID，可为空；不指向模型尝试",
    ),
    "decision_action": ("VARCHAR(16) NULL", "当前生效决定动作，不包括模型尝试"),
    "decision_source": ("VARCHAR(16) NULL", "当前生效决定来源"),
    "decided_at": ("DATETIME(3) NULL", "当前决定生效时间"),
    "target_name_snapshot": ("VARCHAR(192) NULL", "决定生效时的目标名称快照"),
    "decision_reason_snapshot": ("VARCHAR(512) NULL", "决定生效时的脱敏解释快照"),
    "publish_alias": (
        "TINYINT UNSIGNED NOT NULL DEFAULT 0",
        "是否由本次决定发布正式别名，0 否、1 是",
    ),
}
EXPECTED_TYPES = {
    "effective_review_id": "bigint",
    "decision_action": "varchar(16)",
    "decision_source": "varchar(16)",
    "decided_at": "datetime(3)",
    "target_name_snapshot": "varchar(192)",
    "decision_reason_snapshot": "varchar(512)",
    "publish_alias": "tinyint unsigned",
}
FORMAT = 1
BATCH = 400


class MigrationError(RuntimeError):
    """Known refused state; no raw data or SQL parameter values should be printed."""


def _sql(c, statement, values=None):
    return c.execute(text(statement), values or {})


def _state(c):
    schema = inspect(c)
    found = set(schema.get_table_names()) | set(schema.get_view_names())
    if set(OLD) <= found and not (set(NEW) & found):
        names = OLD
    elif set(NEW) <= found and not (set(OLD) & found):
        names = NEW
    else:
        raise MigrationError("物理表名不处于完整旧版或完整新版，不自动修复混合状态")
    if not set(names) <= set(schema.get_table_names()):
        raise MigrationError("迁移对象必须为实际表，不能是同名视图")
    tables = _sql(
        c,
        """
        SELECT table_name,engine FROM information_schema.tables
        WHERE table_schema=DATABASE() AND table_name IN (:o,:r,:p)
    """,
        dict(zip(("o", "r", "p"), names, strict=True)),
    ).all()
    if len(tables) != 3 or any(marker != "InnoDB" for _, marker in tables):
        raise MigrationError("仅支持三张 InnoDB 表")
    cols = {
        name: (kind, nullable, default)
        for name, kind, nullable, default in _sql(
            c,
            """
            SELECT column_name,column_type,is_nullable,column_default
            FROM information_schema.columns
            WHERE table_schema=DATABASE() AND table_name=:name
        """,
            {"name": names[0]},
        )
    }
    stored = set(cols) & set(COLUMNS)
    index = next((x for x in schema.get_indexes(names[0]) if x["name"] == INDEX), None)
    if stored or index or names == NEW:
        if stored != set(COLUMNS) or index is None:
            raise MigrationError("结果列或索引只迁移了部分，需人工核对 DDL")
        if index["column_names"] != ["effective_review_id"] or index["unique"]:
            raise MigrationError("生效事件索引结构不符")
        for key, expected in EXPECTED_TYPES.items():
            if cols[key] != (
                expected,
                "NO" if key == "publish_alias" else "YES",
                "0" if key == "publish_alias" else None,
            ):
                raise MigrationError(f"结果列定义不符：{key}")
    return names, bool(stored)


def _record_id(value):
    # Never coerce booleans/floats or abbreviated/zero-padded IDs.
    if type(value) is int:
        number = value
    elif (
        isinstance(value, str)
        and 0 < len(value) <= 19
        and value.isascii()
        and value.isdecimal()
        and not value.startswith("0")
    ):
        number = int(value)
    else:
        return None
    return number if 0 < number < 2**63 else None


def _match_terminal(state, reference, action, target):
    if state == "ignored":
        return action == "ignore" and reference is None and target is None
    return (
        state == "mapped"
        and action in ("create", "bind", "alias")
        and (reference is not None and reference == target)
    )


def _pointers(c, occurrence, event):
    # Materialize terminal occurrence fingerprints only; no source text.
    rows = {
        row.id: row
        for row in _sql(
            c,
            f"""
            SELECT id,subject_type,catalog,status,reference,review_id,auto_revision
            FROM `{occurrence}`
            WHERE status IN ('mapped','ignored')
              AND (review_id IS NOT NULL OR auto_revision IS NOT NULL)
        """,
        )
    }
    resolved = {}
    manual = {id_: r for id_, r in rows.items() if r.review_id is not None}
    manual_events = {
        row.id: row
        for row in _sql(
            c,
            f"""
            SELECT e.id,e.subject_type,e.catalog,e.action,e.decision_source,e.target_reference
            FROM `{event}` e
            JOIN (SELECT DISTINCT review_id FROM `{occurrence}`
                  WHERE review_id IS NOT NULL) m ON m.review_id=e.id
        """,
        )
    }
    for id_, row in manual.items():
        review = manual_events.get(row.review_id)
        if (
            review is not None
            and review.decision_source == "manual"
            and review.subject_type in (row.subject_type, "resume")
            and review.catalog == row.catalog
            and review.action in ("create", "bind", "ignore")
            and _match_terminal(
                row.status, row.reference, review.action, review.target_reference
            )
        ):
            resolved[id_] = review.id

    automatic = {
        id_: row
        for id_, row in rows.items()
        if row.review_id is None and row.auto_revision is not None
    }
    hits = defaultdict(list)
    if automatic:
        for review in _sql(
            c,
            f"""
            SELECT id,catalog,action,target_reference,
                   JSON_EXTRACT(result,'$.revision') AS recorded_revision,
                   JSON_EXTRACT(result,'$.items') AS membership
            FROM `{event}`
            WHERE subject_type IN ('mapping','catalog')
              AND action IN ('create','bind','alias','ignore')
              AND decision_source IN ('judge','rule')
              AND JSON_TYPE(JSON_EXTRACT(result,'$.items'))='ARRAY'
              AND JSON_EXTRACT(result,'$.revision') IS NOT NULL
        """,
        ):
            rev = json.loads(review.recorded_revision)
            if (revision := _record_id(rev)) is None:
                continue
            for occurrence_id in json.loads(review.membership):
                id_ = _record_id(occurrence_id)
                row = automatic.get(id_)
                if (
                    row
                    and row.auto_revision == revision
                    and row.catalog == review.catalog
                    and _match_terminal(
                        row.status,
                        row.reference,
                        review.action,
                        review.target_reference,
                    )
                ):
                    hits[id_].append(review.id)
    unique = {
        id_: event_ids[0] for id_, event_ids in hits.items() if len(event_ids) == 1
    }
    resolved.update(unique)
    return resolved, {
        "manual_linked": len(resolved) - len(unique),
        "manual_unlinked": len(manual) - (len(resolved) - len(unique)),
        "auto_linked": len(unique),
        "auto_unlinked": len(automatic) - len(hits),
        "auto_ambiguous": sum(len(event_ids) > 1 for event_ids in hits.values()),
    }


def _parity(c, occurrence, projection):
    """Compare by ID and canonical status/source/target, retaining masks exactly."""
    missing, mismatch = _sql(
        c,
        f"""
        SELECT SUM(p.id IS NULL AND o.catalog<>'ethnicity'),
               SUM(p.id IS NOT NULL AND (
                   NOT (BINARY o.subject_type <=> BINARY p.source_type)
                   OR NOT (o.subject_id <=> p.source_id)
                   OR NOT (BINARY o.path <=> BINARY p.source_path)
                   OR NOT (BINARY o.original <=> BINARY p.term_text_masked)
                   OR NOT (BINARY o.catalog <=> BINARY p.catalog)
                   OR NOT (BINARY o.reference <=> BINARY p.target_ref)
                   OR NOT (o.is_active <=> (p.is_deleted=0))
                   OR NOT ((CASE o.status
                       WHEN 'pending' THEN 'pending_auto'
                       WHEN 'manual' THEN 'pending_manual'
                       WHEN 'deferred' THEN 'pending_manual'
                       WHEN 'mapped' THEN 'resolved'
                       WHEN 'ignored' THEN 'ignored' END) <=> p.status)
                   OR p.publish_alias NOT IN (0,1)
               ))
        FROM `{occurrence}` o LEFT JOIN `{projection}` p ON p.id=o.id
    """,
    ).one()
    orphan = _sql(
        c,
        f"""
        SELECT COUNT(*) FROM `{projection}` p
        LEFT JOIN `{occurrence}` o ON o.id=p.id WHERE o.id IS NULL
    """,
    ).scalar_one()
    if missing or mismatch or orphan:
        raise MigrationError(
            f"旧运行表与归档投影不一致：缺失 {int(missing or 0)}，"
            f"内容差异 {int(mismatch or 0)}，孤立 {orphan}"
        )


def _digest(c, table, *, exclude=()):
    # Hash exact encodings on the database. Raw résumé/projection bytes never
    # leave MySQL into terminal output or the manifest.
    columns = [
        column["name"]
        for column in inspect(c).get_columns(table)
        if column["name"] not in exclude
    ]
    values = ", ".join(f"HEX(CAST(`{name}` AS BINARY))" for name in columns)
    digest = sha256(json.dumps(sorted(columns)).encode())
    count = 0
    with c.exec_driver_sql(
        f"SELECT SHA2(JSON_ARRAY({values}),256) FROM `{table}` ORDER BY id",
        execution_options={"stream_results": True},
    ) as result:
        for value in result.scalars():
            digest.update(value.encode("ascii"))
            count += 1
    return {"rows": count, "sha256": digest.hexdigest()}


def _manifest(c, names):
    return {
        "format": FORMAT,
        "schema": c.engine.url.database,
        "server": _sql(c, "SELECT @@server_uuid").scalar_one(),
        "occurrence": _digest(c, names[0], exclude=COLUMNS),
        "events": _digest(c, names[1]),
        "archive": _digest(c, names[2]),
    }


def _read_manifest(path):
    try:
        stat = path.stat()
        if not path.is_file() or stat.st_mode & 0o077:
            raise MigrationError("迁移清单必须是私有文件，权限不得允许组或其他用户访问")
        return json.loads(path.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        raise MigrationError("无法读取迁移清单") from None


def _create_manifest(path, data):
    # Publish only a completely written, durable file and never overwrite a
    # previous migration checkpoint.
    from tempfile import NamedTemporaryFile

    with NamedTemporaryFile(mode="w", dir=path.parent, delete=False) as tmp:
        staging = Path(tmp.name)
        try:
            json.dump(data, tmp, ensure_ascii=False, sort_keys=True)
            tmp.flush()
            os.fsync(tmp.fileno())
            os.link(staging, path)
        finally:
            staging.unlink(missing_ok=True)
    descriptor = os.open(path.parent, os.O_RDONLY)
    try:
        os.fsync(descriptor)
    finally:
        os.close(descriptor)


def _ensure_expected(c, names, wanted):
    if _manifest(c, names) != wanted:
        raise MigrationError("源表、事件或归档校验与清单不符；拒绝切换或回滚")


def _add_columns(c, occurrence):
    previous = "review_id"
    definitions = []
    for name, (ddl, comment) in COLUMNS.items():
        definitions.append(
            f"ADD COLUMN `{name}` {ddl} COMMENT '{comment}' AFTER `{previous}`"
        )
        previous = name
    definitions.append(f"ADD INDEX `{INDEX}` (effective_review_id)")
    _sql(c, f"ALTER TABLE `{occurrence}` " + ", ".join(definitions))
    c.commit()


def _snapshot_mismatches(c, occurrence, projection, *, allow_empty=False):
    wrong = " OR ".join(
        f"NOT (BINARY o.`{new}` <=> BINARY p.`{old}`)"
        if new != "publish_alias"
        else "NOT (o.publish_alias <=> COALESCE(p.publish_alias,0))"
        for new, old in SNAPSHOTS.items()
    )
    empty = " AND ".join(
        f"o.`{name}` IS NULL" if name != "publish_alias" else "o.publish_alias=0"
        for name in SNAPSHOTS
    )
    scope = f" AND NOT ({empty})" if allow_empty else ""
    return _sql(
        c,
        f"""
        SELECT COUNT(*) FROM `{occurrence}` o
        LEFT JOIN `{projection}` p ON p.id=o.id
        WHERE ({wrong}){scope}
    """,
    ).scalar_one()


def _pointer_mismatches(c, occurrence, pointers, *, allow_empty=False):
    actual = dict(
        _sql(
            c,
            f"""
        SELECT id,effective_review_id FROM `{occurrence}`
        WHERE effective_review_id IS NOT NULL
    """,
        ).all()
    )
    if allow_empty:
        return sum(target != pointers.get(id_) for id_, target in actual.items())
    return len(actual.items() ^ pointers.items())


def _verify_results(c, names, pointers, *, allow_empty=False):
    o, _, p = names
    wrong = _snapshot_mismatches(c, o, p, allow_empty=allow_empty)
    unlinked = _pointer_mismatches(c, o, pointers, allow_empty=allow_empty)
    if wrong or unlinked:
        raise MigrationError(
            f"新字段校验失败：决定快照差异 {wrong}，事件指针差异 {unlinked}"
        )


def _backfill(c, names, pointers):
    occurrence, _, projection = names
    assignments = ", ".join(
        f"o.`{field}`=p.`{old}`" for field, old in SNAPSHOTS.items()
    )
    # Suppress the column's automatic ON UPDATE: this is storage migration,
    # not a business change to the source revision.
    _sql(
        c,
        f"""
        UPDATE `{occurrence}` o JOIN `{projection}` p ON p.id=o.id
        SET {assignments}, o.updated_at=o.updated_at
    """,
    )
    values = [
        {"event": event_id, "row": id_} for id_, event_id in sorted(pointers.items())
    ]
    sql = text(f"""
        UPDATE `{occurrence}`
        SET effective_review_id=:event, updated_at=updated_at WHERE id=:row
    """)
    for start in range(0, len(values), BATCH):
        c.execute(sql, values[start : start + BATCH])


def _rename(c, source, target):
    changes = ", ".join(
        f"`{old}` TO `{new}`" for old, new in zip(source, target, strict=True)
    )
    _sql(c, "RENAME TABLE " + changes)
    c.commit()


@contextmanager
def _migration_lock(c):
    name = (
        "talent:kb-storage:" + sha256(c.engine.url.database.encode()).hexdigest()[:32]
    )
    if _sql(c, "SELECT GET_LOCK(:name,0)", {"name": name}).scalar_one() != 1:
        raise MigrationError("同一 schema 已有迁移在执行")
    try:
        yield
    finally:
        c.rollback()
        _sql(c, "SELECT RELEASE_LOCK(:name)", {"name": name})
        c.rollback()


def preflight(c):
    names, staged = _state(c)
    _parity(c, names[0], names[2])
    pointers, stats = _pointers(c, *names[:2])
    if staged:
        _verify_results(c, names, pointers, allow_empty=names == OLD)
    return {
        "phase": "cutover" if names == NEW else "staged" if staged else "legacy",
        **stats,
        **_manifest(c, names),
    }


def apply(c, path, *, checkpoint=lambda _step: None):
    with _migration_lock(c):
        names, staged = _state(c)
        _parity(c, names[0], names[2])
        if path.exists():
            wanted = _read_manifest(path)
            _ensure_expected(c, names, wanted)
        else:
            if names == NEW:
                raise MigrationError("已切换的数据库需要原迁移清单才能验证")
            wanted = _manifest(c, names)
            _create_manifest(path, wanted)
        c.commit()
        checkpoint("manifest-written")
        if names == OLD:
            if not staged:
                _add_columns(c, names[0])
            checkpoint("columns-staged")
            _ensure_expected(c, names, wanted)
            pointers, _ = _pointers(c, *names[:2])
            _verify_results(c, names, pointers, allow_empty=True)
            _backfill(c, names, pointers)
            _verify_results(c, names, pointers)
            _ensure_expected(c, names, wanted)
            c.commit()
            checkpoint("data-staged")
            # Catch changed rows during the offline interval before acquiring DDL locks.
            _ensure_expected(c, names, wanted)
            _verify_results(c, names, pointers)
            c.commit()
            _rename(c, OLD, NEW)
            checkpoint("renamed")
        return verify(c, path)


def verify(c, path):
    names, staged = _state(c)
    if names != NEW or not staged:
        raise MigrationError("尚未完成三表原子切换")
    _ensure_expected(c, names, _read_manifest(path))
    return preflight(c)


def rollback(c, path):
    with _migration_lock(c):
        names, staged = _state(c)
        _ensure_expected(c, names, _read_manifest(path))
        if names == NEW:
            verify(c, path)
            c.commit()
            _rename(c, NEW, OLD)
        elif staged:
            pointers, _ = _pointers(c, *OLD[:2])
            _verify_results(c, OLD, pointers, allow_empty=True)
        _ensure_expected(c, OLD, _read_manifest(path))
        return preflight(c)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--schema", required=True, help="明确确认目标本机数据库")
    parser.add_argument("--manifest", type=Path, help="指定私有迁移校验清单")
    parser.add_argument(
        "--writers-stopped",
        action="store_true",
        help="确认所有后端与任务写入者已停止，并已备份 MySQL",
    )
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--apply", action="store_true")
    mode.add_argument("--verify", action="store_true")
    mode.add_argument("--rollback", action="store_true")
    options = parser.parse_args()
    if (
        options.apply or options.rollback or options.verify
    ) and options.manifest is None:
        parser.error("执行、验收或回滚必须指定 --manifest")
    if (options.apply or options.rollback) and not options.writers_stopped:
        parser.error("必须停写且备份后明确提供 --writers-stopped")
    engine = create_engine(
        Settings().require_database_url(),
        connect_args={"read_timeout": 120, "write_timeout": 120},
    )
    if engine.url.host not in {"localhost", "127.0.0.1", "::1"} or (
        engine.url.database != options.schema
    ):
        parser.error("只接受显式确认的本机 schema")
    try:
        with engine.connect() as c:
            if options.apply:
                result = apply(c, options.manifest)
            elif options.rollback:
                result = rollback(c, options.manifest)
            else:
                _sql(c, "SET TRANSACTION READ ONLY")
                result = verify(c, options.manifest) if options.verify else preflight(c)
        print(json.dumps(result, ensure_ascii=False, sort_keys=True))
    except MigrationError as error:
        parser.exit(1, f"{error}\n")
    except DBAPIError as error:
        code = getattr(error.orig, "args", (None,))[0]
        code = code if type(code) is int else "unknown"
        parser.exit(1, f"MySQL 迁移中断（{code}）；请保留清单并重新预检。\n")
    finally:
        engine.dispose()


if __name__ == "__main__":
    main()
