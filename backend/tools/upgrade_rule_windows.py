"""Offline upgrade after migrate_recommendation. Default is a read-only inventory.

Snapshot the database and stop old publishers before --apply. Destructive removal
of the obsolete catalog and its derived columns requires --retire-catalog too.
"""

import argparse
from collections import defaultdict
from uuid import uuid4

from sqlalchemy import MetaData, Table, UniqueConstraint, inspect, select, text, update
from sqlalchemy.schema import CreateColumn

from app.common.util.database_util import database_lock
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.dao.job.portrait import JobPortraitDAO
from app.models.job import job_portrait as profiles
from app.models.job import job_portrait_requirement as roots
from app.models.job import job_portrait_requirement_evidence as proofs
from app.models.job import job_portrait_requirement_term as leaves
from app.models.recommendation import (
    recommend_match,
    recommend_window,
    recommend_window_item,
)
from app.services.job.portrait.duties import prefill
from tools.migrate_recommendation import migrate

TABLES = (recommend_match, recommend_window, recommend_window_item)
COLUMNS = {
    "resume_intent": ("expected_function", "expected_function_concept_code"),
    "resume_work_experience": ("function_name", "function_concept_code"),
    "resume_project_experience": ("function_name", "function_concept_code"),
}
RETIRED = "kb_function"
OLD_CODES = {"INTENT.FUNCTION", "ROLE.FUNCTION"}
OLD = "function"


def additions(c):
    inspector = inspect(c)
    for table in TABLES:
        columns = {col["name"]: col for col in inspector.get_columns(table.name)}
        indexes = {
            i["name"]: (bool(i["unique"]), i["column_names"])
            for i in inspector.get_indexes(table.name)
        }
        parts = []
        for col in table.columns:
            if col.name not in columns:
                if not col.nullable:
                    raise RuntimeError(f"缺少基线字段 {col}")
                parts.append(
                    "ADD COLUMN " + str(CreateColumn(col).compile(dialect=c.dialect))
                )
            elif col.name in {
                "calc_key",
                "calc_slot",
                "check_digest",
                "scope_hash",
                "active_slot",
                "progress",
                "route_stats",
                "route_hits",
                "full_rank",
            }:
                old = columns[col.name]
                if (
                    not old["nullable"]
                    or col.type._type_affinity != old["type"]._type_affinity
                    or getattr(old["type"], "length", None)
                    != getattr(col.type, "length", None)
                    or bool(old.get("computed")) != (col.computed is not None)
                ):
                    raise RuntimeError(f"已有字段和目标结构不一致 {col}")
        for idx in sorted(
            [
                *table.indexes,
                *(i for i in table.constraints if isinstance(i, UniqueConstraint)),
            ],
            key=lambda v: v.name,
        ):
            unique = isinstance(idx, UniqueConstraint) or bool(idx.unique)
            names = [col.name for col in idx.columns]
            if idx.name in indexes:
                if indexes[idx.name] == (unique, names):
                    continue
                if idx.name != "uk_talent_job_match" or indexes[idx.name] != (
                    True,
                    names[:-1],
                ):
                    raise RuntimeError("已有索引不兼容 " + idx.name)
                parts.append("DROP INDEX " + idx.name)
            parts.append(
                f"ADD {'UNIQUE ' if unique else ''}INDEX {idx.name} ({','.join(names)})"
            )
        if parts:
            yield f"ALTER TABLE {table.name} " + ", ".join(parts)


def obsolete(c):
    inspector = inspect(c)
    for table, names in COLUMNS.items():
        present = {col["name"] for col in inspector.get_columns(table)}
        clauses = ["DROP COLUMN " + name for name in names if name in present]
        if clauses:
            yield f"ALTER TABLE {table} " + ", ".join(clauses)
    if inspector.has_table(RETIRED):
        yield "DROP TABLE " + RETIRED


def _current_comment(table, name, comment):
    if table == recommend_window_item.name:
        if (name == "decision" and comment.startswith("资格核验 eligible")) or (
            name == "recall_score" and comment.startswith("本窗口复核有效的召回融合分")
        ):
            return recommend_window_item.c[name].comment
        return comment
    return comment.replace("function 职能、", "").replace("所属经历或职能", "所属经历")


def comment_updates(c):
    # MySQL needs the entire definition for MODIFY. Reflect the installed
    # columns to preserve their nullability, defaults, type and collation.
    targets = {
        roots.name: ("kind",),
        leaves.name: ("kind", "catalog"),
        "ops_kb_mapping_occurrence": ("catalog",),
        "ops_kb_mapping_review_event": ("catalog",),
        "talent_portrait_signal": ("catalog_type", "relevance"),
        recommend_window_item.name: ("decision", "recall_score"),
    }
    meta = MetaData()
    for name, fields in targets.items():
        table = Table(name, meta, autoload_with=c, resolve_fks=False)
        changes = []
        for field in fields:
            column = table.c[field]
            updated = _current_comment(name, field, column.comment or "")
            if updated and updated != column.comment:
                column.comment = updated
                changes.append(
                    "MODIFY COLUMN "
                    + str(CreateColumn(column).compile(dialect=c.dialect))
                )
        if changes:
            yield (
                f"ALTER TABLE {name} "
                + ", ".join(changes)
                + ", ALGORITHM=INPLACE, LOCK=NONE"
            )


def _retired(c):
    return (c.kind == OLD) | c.facet_code.in_(OLD_CODES)


def affected(c):
    p, r, t = profiles.c, roots.c, leaves.c
    return list(
        c.execute(
            select(p.id)
            .select_from(
                profiles.join(
                    roots,
                    (p.id == r.job_profile_id) & (p.change_token == r.portrait_token),
                ).outerjoin(leaves, (r.id == t.requirement_id) & (t.is_deleted == 0))
            )
            .where(
                p.is_deleted == 0,
                r.is_deleted == 0,
                _retired(r) | _retired(t) | (t.catalog == OLD),
            )
            .distinct()
            .order_by(p.id)
        ).scalars()
    )


def _convert(item):
    if (
        item.get("kind") == OLD
        or item.get("facet_code") in OLD_CODES
        or item.get("catalog") == OLD
    ):
        item.update(
            kind="responsibility_scope",
            facet_code="ROLE.RESPONSIBILITY",
            catalog=None,
            concept_code=None,
            concept_ref=None,
        )
        return True
    return False


def _rows(c, profile):
    # Old facet identifiers must never be passed to the new runtime registry.
    data = (
        c.execute(
            select(roots)
            .where(
                roots.c.job_profile_id == profile.id,
                roots.c.portrait_token == profile.change_token,
                roots.c.is_deleted == 0,
            )
            .order_by(roots.c.sort_order)
        )
        .mappings()
        .all()
    )
    by_id, quotes = defaultdict(list), defaultdict(list)
    ids = [i["id"] for i in data]
    for table, target in ((leaves, by_id), (proofs, quotes)):
        for row in c.execute(
            select(table)
            .where(table.c.requirement_id.in_(ids), table.c.is_deleted == 0)
            .order_by(table.c.sort_order)
        ).mappings():
            target[row["requirement_id"]].append(dict(row))
    for r in data:
        row = dict(r)
        terms = by_id[r["id"]]
        if not terms:
            raise RuntimeError(f"缺少父条件 {r['id']} 的原始子项")
        changed = any([_convert(row), *[_convert(t) for t in terms]])
        if r["group_operator"]:
            row["rule"] = {
                "operator": r["group_operator"],
                "same_experience": bool(r["same_experience"]),
                "terms": terms,
            }
        else:
            if len(terms) != 1:
                raise RuntimeError("非组合条件的子项数量异常")
            row.update(
                {
                    k: v
                    for k, v in terms[0].items()
                    if k not in r or k in ("kind", "label", "facet_code")
                },
                rule=None,
            )
        row["evidence"] = [
            {
                "source_table": e["source_table"],
                "source_id": str(e["source_id"]),
                "field": e["source_field"],
                "line_no": e["line_no"],
                "quote": e["quote"],
            }
            for e in quotes[r["id"]]
        ]
        if changed:
            # Preserve the whole expression for review. A duty candidate is never
            # silently promoted into a key group or assigned the old points.
            concrete = not row["rule"] and any(
                prefill(e["quote"]) for e in row["evidence"] if e["quote"]
            )
            row.update(
                legacy_table=roots.name,
                legacy_id=r["id"],
                use_gate=False,
                use_recall=False,
                use_rank=False,
                tier="hard" if r["use_gate"] else r["tier"],
                rule_spec={
                    "version": 1,
                    "purpose": "review",
                    "allow_recall": False,
                    "evidence_requirement": "请核对原句中的本人动作、对象及职责归属"
                    if concrete
                    else "原分类已退役，请整条核实要求、来源和组合后再启用",
                },
            )
        yield row


def migrate_jobs(c):
    dao = JobPortraitDAO(c)
    for pid in affected(c):
        profile = c.execute(
            select(profiles).where(profiles.c.id == pid).with_for_update()
        ).one()
        new = uuid4().hex
        rows = list(_rows(c, profile))
        versions = dao._publish_conditions(
            pid,
            profile.job_id,
            new,
            rows,
            "rules-upgrade",
            resolve=False,
            preserve_uses=True,
            confirming=True,
            stage_legacy=True,
        )
        c.execute(
            update(profiles)
            .where(
                profiles.c.id == pid, profiles.c.change_token == profile.change_token
            )
            .values(change_token=new, updated_by="rules-upgrade", **versions)
        )
    if affected(c):
        raise RuntimeError("当前版仍有旧目录引用，中止下线")


def upgrade(engine, *, apply=False, retire_catalog=False):
    prerequisites = migrate(engine, apply=apply)
    with database_lock(engine, "rule-windows") as acquired:
        if not acquired:
            raise RuntimeError("其他实例正在迁移")
        with engine.connect() as c:
            c.exec_driver_sql("SET SESSION lock_wait_timeout=5")
            statements = list(additions(c))
            drops = list(obsolete(c))
            comments = list(comment_updates(c))
            impact = affected(c)
            if apply:
                for sql in statements:
                    c.exec_driver_sql(sql)
                c.commit()
                if list(additions(c)):
                    raise RuntimeError("窗口结构校验失败")
                if retire_catalog:
                    migrate_jobs(c)
                    c.execute(
                        text(
                            "UPDATE ops_kb_mapping_occurrence SET is_active=0 WHERE catalog=:cat AND is_active=1"
                        ),
                        {"cat": OLD},
                    )
                    c.execute(
                        text(
                            "UPDATE talent_portrait_signal SET is_deleted=id, updated_by='rules-upgrade' WHERE is_deleted=0 AND (catalog_type=:cat OR facet_code IN ('ROLE.FUNCTION','INTENT.FUNCTION'))"
                        ),
                        {"cat": OLD},
                    )
                    c.commit()
                    for sql in [*comments, *drops]:
                        c.exec_driver_sql(sql)
                    c.commit()
                    if list(obsolete(c)) or list(comment_updates(c)):
                        raise RuntimeError("目录清理后仍有旧结构或字段说明")
            return {
                "prerequisites": prerequisites,
                "window_alters": len(statements),
                "affected_profiles": len(impact),
                "retirement_alters": len(drops),
                "comment_alters": len(comments),
                "applied": apply,
                "retired": apply and retire_catalog,
            }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    parser.add_argument(
        "--retire-catalog",
        action="store_true",
        help="After backup, remove obsolete derived fields and catalog",
    )
    args = parser.parse_args()
    engine = database_engine(Settings())
    try:
        print(upgrade(engine, apply=args.apply, retire_catalog=args.retire_catalog))
    finally:
        engine.dispose()


if __name__ == "__main__":
    main()
