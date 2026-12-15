"""Record reviewed same-scope function redirects without deleting historic codes."""
import argparse
import json
from pathlib import Path
from sqlalchemy import create_engine, select
from app.common.util.experience_catalog import function_redirect
from app.common.util.knowledge_util import catalog_array
from app.core.config import Settings
from app.models.knowledge import CATALOGS
from app.services.knowledge.management import receipt, write_changes
from app.services.knowledge.mapping_catalog import catalog_transaction


def merge(c, plan):
    kb = CATALOGS["function"].table
    entries = {r["concept_code"]: r for r in c.execute(select(kb).where(
        kb.c.state == 1, kb.c.is_deleted == 0
    )).mappings()}
    incoming = {function_redirect(row["relation_rules"]) for row in entries.values()}
    sources = {ref for entry in plan for ref in entry["sources"]}
    assert len(sources) == sum(len(x["sources"]) for x in plan)
    changed = []
    for item in plan:
        dest = item["target"]
        target = entries[dest]
        if dest in sources or function_redirect(target["relation_rules"]):
            raise ValueError("归一目标不能形成链或循环")
        assert target["concept_name"] == item["label"] and len(item["reason"]) >= 12
        for src in item["sources"]:
            row = entries[src]
            if function_redirect(row["relation_rules"]) == dest:
                continue
            if (src in incoming or row["concept_name"] != item["label"]
                or row["parent_code"] or row["origin"] != 3
                or function_redirect(row["relation_rules"])):
                raise ValueError(f"来源范围或依赖发生变化，未合并：{src}")
            before = catalog_array(row["relation_rules"])
            rule = dict(relation="EQUIVALENT", catalog="function", ref=dest,
                        canonical=True, enabled=True, gate=False, uses=["recall","rank"],
                        origin="reviewed_function_scope")
            actor = "system:function-scope-review"
            outcome = write_changes(c, "function", src, row, {"relation_rules": [*before, rule]}, actor)
            receipt(c, catalog="function", action="merge", target=dest, source="judge",
                    scope="catalog", actor=actor, reason=item["reason"],
                    result={**outcome,"source_function":src,"canonical_function":dest})
            changed.append(dict(source=src,target=dest,label=item["label"],reason=item["reason"]))
    return changed


def main():
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--schema",required=True)
    cli.add_argument("--input",required=True,type=Path)
    cli.add_argument("--output",required=True,type=Path)
    cli.add_argument("--apply",action="store_true")
    a=cli.parse_args()
    engine=create_engine(Settings().require_database_url())
    if engine.url.host not in {"127.0.0.1","localhost","::1"} or engine.url.database!=a.schema:
        cli.error("only explicitly selected local database")
    with engine.connect() as c,catalog_transaction(c,"function"):
        checkpoint=c.begin_nested() if not a.apply else None
        applied=merge(c,json.loads(a.input.read_text()))
        if checkpoint:
            checkpoint.rollback()
    a.output.write_text(json.dumps(applied,ensure_ascii=False,indent=2)+"\n")
    print(json.dumps({"redirects":len(applied),"groups":len({x["target"] for x in applied})},ensure_ascii=False))


if __name__=="__main__":
    main()
