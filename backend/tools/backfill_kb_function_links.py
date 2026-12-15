"""Apply reviewed equivalent spellings and recall-only function relations locally."""
import argparse
from collections import defaultdict
import json
from pathlib import Path

from sqlalchemy import create_engine, select

from app.common.util.experience_catalog import function_redirect
from app.common.util.knowledge_util import catalog_array
from app.common.util.resume_text_util import resume_lookup_key
from app.core.config import Settings
from app.models.knowledge import CATALOGS
from app.services.knowledge.management import _check_links, receipt, write_changes
from app.services.knowledge.mapping_catalog import catalog_transaction, publish_alias

ACTOR = "system:function-link-review"


def revise(c, data):
    kb = CATALOGS["function"].table
    all_rows = list(c.execute(select(kb).where(kb.c.is_deleted == 0)).mappings())
    rows = {r["concept_code"]: r for r in all_rows if r["state"] == 1}
    names, occupied = defaultdict(set), defaultdict(set)
    for r in all_rows:
        code = r["concept_code"]
        standard = function_redirect(r["relation_rules"]) or code
        if r["state"] == 1 and standard in rows:
            names[r["concept_name"]].add(standard)
        for spelling in (r["concept_name"], *catalog_array(r["aliases"])):
            occupied[resume_lookup_key(spelling)].add(standard)

    def resolve(label):
        refs = names[label]
        return next(iter(refs)) if len(refs) == 1 else None

    alias_count = 0
    skipped = defaultdict(list)
    for x in data["aliases"]:
        ref = resolve(x["name"])
        key = resume_lookup_key(x["alias"])
        owners = occupied[key]
        if not ref or not key or (owners and owners != {ref}):
            skipped["ambiguous_alias"].append(x)
            continue
        if owners:
            continue
        publish_alias(c, "function", ref, x["alias"], [], ACTOR)
        occupied[key].add(ref)
        receipt(c, catalog="function", action="alias", target=ref, source="judge",
                scope="catalog", actor=ACTOR, reason=x["reason"], result={"alias": key})
        alias_count += 1

    def ancestors(ref):
        seen = set()
        while (ref := rows.get(ref, {}).get("parent_code")) and ref not in seen:
            seen.add(ref)
        return seen

    pairs = set()
    edges = defaultdict(dict)
    for x in data["pairs"]:
        a, b = resolve(x["left"]), resolve(x["right"])
        if not a or not b:
            skipped["ambiguous_relation"].append(x)
            continue
        if a == b or a in ancestors(b) or b in ancestors(a):
            skipped["canonical_or_hierarchy"].append(x)
            continue
        pair = frozenset((a, b))
        if pair in pairs:
            continue
        pairs.add(pair)
        edges[a][b] = x["reason"]
        edges[b][a] = x["reason"]

    inserted = set()
    for ref, links in sorted(edges.items()):
        row = rows[ref]
        prior = catalog_array(row["related_json"])
        rules = catalog_array(row["relation_rules"])
        # Existing explicit overrides are never weakened or overwritten by this import.
        occupied_refs = {x["ref"] for x in rules if x["relation"] == "RELATED" and
                         x["catalog"] == "function"}
        fresh = {dst: why for dst, why in links.items() if dst not in occupied_refs}
        if not fresh:
            continue
        changes = _check_links(c, "function", ref, row,
                               {"related_json": list(dict.fromkeys([*prior, *fresh]))})
        changes["relation_rules"] = rules + [
            dict(relation="RELATED", catalog="function", ref=dst,
                 enabled=True, gate=False, uses=["recall"])
            for dst in fresh
        ]
        updated = write_changes(c, "function", ref, row, changes, ACTOR)
        receipt(c, catalog="function", action="edit", target=ref, source="judge",
                scope="catalog", actor=ACTOR, reason="职能协作关联，仅用于召回",
                result={**updated, "relation_evidence": fresh})
        inserted.update(frozenset((ref, dst)) for dst in fresh)
    return dict(new_aliases=alias_count, new_related_pairs=len(inserted), skipped=dict(skipped))


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--schema", required=True)
    p.add_argument("--input", required=True, type=Path)
    p.add_argument("--report", required=True, type=Path)
    p.add_argument("--apply", action="store_true")
    args = p.parse_args()
    engine = create_engine(Settings().require_database_url())
    if engine.url.host not in {"127.0.0.1", "localhost", "::1"} or engine.url.database != args.schema:
        p.error("only an explicitly selected local schema may be used")
    with engine.connect() as c, catalog_transaction(c, "function"):
        preview = c.begin_nested() if not args.apply else None
        result = revise(c, json.loads(args.input.read_text()))
        if preview:
            preview.rollback()
    args.report.write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n")
    print(json.dumps({**result, "skipped": {k: len(v) for k,v in result["skipped"].items()}},
                     ensure_ascii=False))


if __name__ == "__main__":
    main()
