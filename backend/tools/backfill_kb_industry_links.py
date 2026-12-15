"""Apply reviewed industry-to-industry links as recall only, not equality."""
import argparse
from collections import defaultdict
import json
from pathlib import Path

from sqlalchemy import create_engine, select
from app.common.util.knowledge_util import catalog_array
from app.core.config import Settings
from app.models.knowledge import CATALOGS
from app.services.knowledge.management import _check_links, receipt, write_changes
from app.services.knowledge.mapping_catalog import catalog_transaction


def revise(c, proposals):
    kb = CATALOGS["industry"].table
    rows = {r["concept_code"]: r for r in c.execute(select(kb).where(
        kb.c.state == 1, kb.c.is_deleted == 0
    )).mappings()}
    matches = defaultdict(list)
    for ref, row in rows.items():
        matches[row["concept_name"]].append(ref)

    def resolve(label):
        if len(matches[label]) != 1:
            raise ValueError(f"行业名称未唯一命中：{label}")
        return matches[label][0]

    def upstream(ref):
        seen = set()
        while (ref := rows.get(ref, {}).get("parent_code")) and ref not in seen:
            seen.add(ref)
        return seen

    edges = defaultdict(dict)
    seen, skipped = set(), 0
    for proposal in proposals:
        a, b = resolve(proposal["left"]), resolve(proposal["right"])
        reason = proposal["reason"].strip()
        key = frozenset((a, b))
        if len(key) != 2 or key in seen or len(reason) < 8:
            raise ValueError(f"关联重复、引用自身或缺少理由：{proposal}")
        seen.add(key)
        if a in upstream(b) or b in upstream(a):
            skipped += 1
            continue
        edges[a][b] = reason
        edges[b][a] = reason
    updates = 0
    for ref, related in sorted(edges.items()):
        row = rows[ref]
        prior = catalog_array(row["related_json"])
        rules = catalog_array(row["relation_rules"])
        by_ref = {r["ref"]: r for r in rules if
                  r["relation"] == "RELATED" and r["catalog"] == "industry"}
        append = {dst: why for dst, why in related.items() if dst not in by_ref}
        if not append:
            continue
        changes = _check_links(c, "industry", ref, row,
                               {"related_json": list(dict.fromkeys([*prior, *append]))})
        changes["relation_rules"] = rules + [
            dict(relation="RELATED", catalog="industry", ref=dst,
                 gate=False, uses=["recall"], enabled=True)
            for dst in append
        ]
        actor = "system:industry-link-review"
        result = write_changes(c, "industry", ref, row, changes, actor)
        result["relation_evidence"] = append
        receipt(c, catalog="industry", action="edit", target=ref, source="judge",
                scope="catalog", actor=actor, reason="行业业务链关联，仅用于召回",
                result=result)
        updates += 1
    return {"proposed_pairs": len(seen), "excluded_hierarchy_pairs": skipped,
            "items_changed": updates}


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--schema", required=True)
    p.add_argument("--input", required=True, type=Path)
    p.add_argument("--apply", action="store_true")
    args = p.parse_args()
    engine = create_engine(Settings().require_database_url())
    if engine.url.host not in {"127.0.0.1", "localhost", "::1"} or engine.url.database != args.schema:
        p.error("only an explicitly selected local schema may be used")
    with engine.connect() as c, catalog_transaction(c, "industry"):
        preview = c.begin_nested() if not args.apply else None
        result = revise(c, json.loads(args.input.read_text()))
        if preview:
            preview.rollback()
    print(json.dumps(result, ensure_ascii=False))


if __name__ == "__main__":
    main()
