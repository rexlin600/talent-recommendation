"""Apply locally reviewed same-concept aliases and soft RELATED pairs."""

import argparse
from collections import defaultdict
import json
from pathlib import Path

from sqlalchemy import create_engine, select

from app.core.config import Settings
from app.models.knowledge import CATALOGS
from app.services.knowledge.management import _check_links, receipt, write_changes
from app.services.knowledge.mapping_catalog import catalog_transaction, publish_alias


def revise(c, data, *, apply):
    skill = CATALOGS["skill"].table
    actor = "system:skill-lexicon-review"
    items = {
        row["concept_code"]: row for row in c.execute(
            select(skill).where(skill.c.state == 1, skill.c.is_deleted == 0)
        ).mappings()
    }
    savepoint = c.begin_nested() if not apply else None

    def check(spec):
        code = spec["concept_code"]
        row = items.get(code)
        if row is None or any(row[key] != spec[key] for key in ("concept_name", "skill_kind")):
            raise ValueError(f"技能编码、名称或类型已变化：{code}")
        return code

    aliases = pairs = skipped_parent = 0
    for entry in data["aliases"]:
        code = check(entry)
        stmt = select(skill.c.aliases).where(skill.c.concept_code == code)
        before = c.scalar(stmt) or []
        publish_alias(c, "skill", code, entry["alias"], [{entry["skill_kind"]}], actor)
        after = c.scalar(stmt) or []
        if before != after:
            receipt(c, catalog="skill", action="alias", target=code, source="judge",
                    scope="catalog", actor=actor, reason=entry["reason"],
                    result={"before": before, "after": after})
            aliases += 1

    updates = defaultdict(dict)
    seen = set()
    for entry in data["related_pairs"]:
        a, b = check(entry["left"]), check(entry["right"])
        if not (
            entry["action"] == "RELATED" and not entry["allow_gate"] and not entry["equivalent"]
            and a != b and frozenset({a, b}) not in seen
        ):
            raise ValueError(f"非法关联或重复关联：{a}/{b}")
        seen.add(frozenset({a, b}))
        if items[a]["parent_code"] == b or items[b]["parent_code"] == a:
            skipped_parent += 1
            continue
        if b not in (items[a]["related_json"] or []) or a not in (items[b]["related_json"] or []):
            updates[a][b] = entry["reason"]
            updates[b][a] = entry["reason"]
            pairs += 1
    for code, targets in updates.items():
        row = items[code]
        refs = list(dict.fromkeys([*(row["related_json"] or []), *targets]))
        changes = _check_links(c, "skill", code, row, {"related_json": refs})
        if not changes:
            continue
        result = write_changes(c, "skill", code, row, changes, actor)
        result["evidence"] = targets
        receipt(c, catalog="skill", action="edit", target=code, source="judge",
                scope="catalog", actor=actor, reason="相关词仅作召回；不表示等价、上下级或硬条件",
                result=result)
    if savepoint:
        savepoint.rollback()
    return {"new_aliases": aliases, "new_related_pairs": pairs, "already_parent": skipped_parent}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--schema", required=True)
    parser.add_argument("--input", type=Path, required=True)
    parser.add_argument("--apply", action="store_true")
    args = parser.parse_args()
    engine = create_engine(Settings().require_database_url())
    if engine.url.host not in {"localhost", "127.0.0.1", "::1"} or engine.url.database != args.schema:
        parser.error("Only an explicitly selected local schema is accepted")
    with engine.connect() as c, catalog_transaction(c, "skill"):
        result = revise(c, json.loads(args.input.read_text()), apply=args.apply)
    print(json.dumps(result, ensure_ascii=False))


if __name__ == "__main__":
    main()
