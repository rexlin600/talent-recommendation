"""Upgrade a backed-up, quiesced kb-results database. No new tables."""

import argparse
import json
from pathlib import Path

from sqlalchemy import create_engine, inspect, text

from app.core.config import Settings
from app.dao.knowledge.catalog import current_lexicon_version
from app.models.knowledge import CATALOGS
from app.services.knowledge.concepts import _expanded_relations
from app.services.knowledge.relations import direct_relations

DDL = (
    Path(__file__).resolve().parents[2]
    / "backend/tools/legacy_schema_sql/2026-12-14-knowledge-management.sql"
)
RETIRED = ("kb_concept_expansion", "kb_concept_edge", "kb_ethnicity", "kb_facet")


def _managed(schema, tables):
    if set(RETIRED) & tables or any(x.name not in tables for x in CATALOGS.values()):
        return False
    fields = {
        spec.name: {col["name"] for col in schema.get_columns(spec.name)}
        for spec in CATALOGS.values()
    }
    # The current catalogs have different relation columns. Only the earlier
    # layout required relation_rules on nearly every directory.
    if all(
        {col.name for col in spec.table.columns} <= fields[spec.name]
        for spec in CATALOGS.values()
    ):
        return True
    return all(
        {spec.label, spec.reference, "catalog_revision"} <= fields[spec.name]
        and (
            spec.name in {"kb_position", "kb_certificate", "kb_skill"}
            or "relation_rules" in fields[spec.name]
        )
        for spec in CATALOGS.values()
    )


def migrate(engine, *, apply=False, retire=False):
    with engine.connect() as c:
        schema = inspect(c)
        tables = set(schema.get_table_names())
        if _managed(schema, tables):
            print("当前库已使用主表关系，修订号", current_lexicon_version(c))
            return
        if not set(RETIRED) <= tables:
            raise ValueError("需要具备四张旧表的 kb-results 版本")
        before = current_lexicon_version(c) + c.scalar(
            text("SELECT COALESCE(MAX(catalog_revision),0) FROM kb_ethnicity")
        )
        rows = c.execute(text("SELECT * FROM kb_concept_edge")).all()
        print("原修订号", before, "原直接关系", len(rows))
        if not apply:
            return
        from app.common.enums.ethnicity import CODES, NAMES
        from app.common.util.resume_text_util import resume_lookup_key

        for code, label, aliases in c.execute(
            text(
                "SELECT ethnicity_code,ethnicity_name,aliases FROM kb_ethnicity WHERE state=1 AND is_deleted=0"
            )
        ):
            if NAMES.get(code) != label or any(
                CODES.get(resume_lookup_key(a)) != code
                for a in json.loads(aliases or "[]")
            ):
                raise ValueError("存在自定义民族编码或别名，请先核对代码枚举")
        if "catalog_revision" not in {
            x["name"] for x in inspect(c).get_columns("kb_skill")
        }:
            raise ValueError("需要先完成 kb-results")
        old_version = c.scalar(
            text("SELECT COALESCE(MAX(lexicon_version),0) FROM kb_concept_expansion")
        )
        upgraded = all(
            "relation_rules"
            in {col["name"] for col in inspect(c).get_columns(spec.name)}
            for spec in CATALOGS.values()
        )
        for sql in DDL.read_text().split(";"):
            statement = "\n".join(
                line for line in sql.splitlines() if not line.startswith("--")
            ).strip()
            if not statement:
                continue
            table = statement.split()[2]
            columns = inspect(c).get_columns(table)
            if statement.split()[4] in {v["name"] for v in columns}:
                continue
            c.exec_driver_sql(statement)
        c.commit()
        with c.begin():
            from collections import defaultdict

            native = direct_relations(c)
            overrides = defaultdict(list)
            for row in rows:
                key = (
                    row.from_catalog,
                    row.from_ref,
                    row.relation,
                    row.to_catalog,
                    row.to_ref,
                )
                if row.from_catalog not in CATALOGS or row.to_catalog not in CATALOGS:
                    raise ValueError(("未知目录", key))
                uses = json.loads(row.allowed_uses) if row.allowed_uses else None
                if (
                    row.enabled
                    and row.origin == "catalog"
                    and key in native
                    and native[key].allow_gate == row.allow_gate
                    and uses is None
                ):
                    continue
                spec = CATALOGS[row.from_catalog]
                if (
                    row.enabled
                    and row.relation == "RELATED"
                    and row.from_catalog == row.to_catalog
                ):
                    c.execute(
                        text(f"""UPDATE {spec.name} SET related_json=JSON_ARRAY_APPEND(COALESCE(related_json,JSON_ARRAY()),'$',:dest)
                        WHERE {spec.reference}=:src AND NOT JSON_CONTAINS(COALESCE(related_json,JSON_ARRAY()),JSON_QUOTE(:dest))"""),
                        {"src": row.from_ref, "dest": row.to_ref},
                    )
                overrides[key[:2]].append(
                    {
                        "relation": row.relation,
                        "catalog": row.to_catalog,
                        "ref": row.to_ref,
                        "gate": bool(row.allow_gate),
                        "enabled": bool(row.enabled),
                        "uses": uses,
                        "origin": row.origin,
                    }
                )
            for (cat, ref), rules in overrides.items():
                spec = CATALOGS[cat]
                if not c.execute(
                    text(
                        f"UPDATE {spec.name} SET relation_rules=:rules WHERE {spec.reference}=:src"
                    ),
                    {"rules": json.dumps(rules), "src": ref},
                ).rowcount:
                    raise ValueError(("无法恢复关系", cat, ref))
            after = _expanded_relations(direct_relations(c).values())
            old = {
                tuple(row[:4]): (row.grade, bool(row.allow_gate))
                for row in c.execute(
                    text(
                        """SELECT req_catalog,req_ref,cand_catalog,cand_ref,grade,allow_gate FROM kb_concept_expansion WHERE lexicon_version=(SELECT MAX(lexicon_version) FROM kb_concept_expansion)"""
                    )
                )
            }
            missing = [k for k, v in old.items() if after.get(k) != v]
            added = after.keys() - old.keys()
            print(
                "旧扩展", len(old), "缺失或变化", len(missing), "主表新增", len(added)
            )
            if missing or (old and added):
                raise ValueError(
                    ("匹配等级或授权发生变化", missing[:5], list(added)[:3])
                )
            # Carry over the retired high-water mark and invalidate pre-migration documents.
            if not upgraded or current_lexicon_version(c) <= old_version:
                for spec in CATALOGS.values():
                    if c.execute(
                        text(
                            f"UPDATE {spec.name} SET catalog_revision=:version ORDER BY catalog_revision DESC LIMIT 1"
                        ),
                        {"version": max(before, old_version) + 1},
                    ).rowcount:
                        break
            c.execute(
                text(
                    "UPDATE audit_kb_mapping_occurrence SET is_active=0 WHERE catalog='ethnicity' AND is_active=1"
                )
            )
            c.execute(
                text(
                    "UPDATE audit_kb_mapping_occurrence SET mapping_method='manual' WHERE review_id IS NOT NULL AND mapping_method IS NULL"
                )
            )
            print("新修订号", current_lexicon_version(c))
        if retire:
            c.exec_driver_sql("DROP TABLE " + ",".join(RETIRED))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    parser.add_argument(
        "--retire", action="store_true", help="核验后删除四张旧表，须已备份"
    )
    opts = parser.parse_args()
    if opts.retire and not opts.apply:
        parser.error("--retire 必须与 --apply 一起使用")
    migrate(
        create_engine(Settings().require_database_url()),
        apply=opts.apply,
        retire=opts.retire,
    )
