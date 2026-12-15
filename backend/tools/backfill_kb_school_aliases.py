"""Audit and add exact school aliases attested by school/regulator sources."""
import argparse
import json
from collections import defaultdict
from pathlib import Path
from urllib.parse import urlsplit

from sqlalchemy import create_engine, select

from app.common.util.knowledge_util import catalog_array
from app.common.util.resume_text_util import resume_lookup_key
from app.core.config import Settings
from app.models.knowledge import CATALOGS
from app.services.knowledge.management import receipt, write_changes
from app.services.knowledge.mapping_catalog import catalog_transaction

ACTOR = "system:school-alias-backfill"
# An official local usage is not necessarily unique nationwide.
AMBIGUOUS = {"南大", "交大", "师大", "理工大", "华师", "西大", "东大", "人大", "成大", "NTU"}
AMBIGUOUS_KEYS = {resume_lookup_key(x) for x in AMBIGUOUS}


def run(c, proposals, apply, model_generated=False):
    table = CATALOGS["school"].table
    rows = list(c.execute(select(table).where(table.c.is_deleted == 0)).mappings())
    names, owners = defaultdict(list), defaultdict(set)
    for row in rows:
        names[row["school_name"]].append(row)
        for token in [row["school_name"], *catalog_array(row["aliases"])]:
            owners[resume_lookup_key(token)].add(row["id"])
    requests, skipped = defaultdict(list), []
    by_token = defaultdict(set)
    for school, aliases, url in proposals:
        if model_generated:
            if url != "model_generated":
                raise ValueError(f"模型生成的别名须标明来源：{school}")
        else:
            src = urlsplit(url)
            if src.scheme != "https" or not src.hostname or not src.hostname.endswith((".edu.cn", ".moe.gov.cn")):
                raise ValueError(f"非院校或教育部门披露：{school}")
        resolved = names.get(school, [])
        if len(resolved) != 1 or resolved[0]["state"] != 1:
            skipped.append({"school": school, "reason": "not uniquely active"})
            continue
        row = resolved[0]
        for alias in aliases:
            norm = resume_lookup_key(alias)
            if not norm or len(alias) > 192 or norm in AMBIGUOUS_KEYS:
                skipped.append({"school": school, "alias": alias, "reason": "ambiguous abbreviation"})
                continue
            by_token[norm].add(row["id"])
            requests[row["id"]].append((alias, norm, url))
    updates = []
    for row in rows:
        current = catalog_array(row["aliases"])
        existing = {resume_lookup_key(x) for x in [row["school_name"], *current]}
        added, refs = [], {}
        for alias, norm, url in requests[row["id"]]:
            if norm in existing:
                continue
            if (owners[norm] | by_token[norm]) - {row["id"]}:
                skipped.append({"school": row["school_name"], "alias": alias, "reason": "existing or batch collision"})
                continue
            existing.add(norm)
            added.append(alias)
            refs[alias] = url
        if not added:
            continue
        after = list(dict.fromkeys([*current, *added]))
        result = {"code": row["school_code"], "school": row["school_name"], "before": current, "after": after, "added": added, "sources": refs}
        updates.append(result)
        if apply:
            write_changes(c, "school", str(row["id"]), row, {"aliases": after}, ACTOR)
            receipt(c, catalog="school", action="alias", target=str(row["id"]), source="manual",
                    scope="catalog", actor=ACTOR, reason=("模型生成，未联网核查；已做本地归属和冲突检查" if model_generated
                           else "院校官网、学校章程或教育部核准材料"), result=result)
    updated = {x["code"] for x in updates}
    pending = [{"code": x["school_code"], "school": x["school_name"]}
               for x in rows if not catalog_array(x["aliases"]) and x["school_code"] not in updated]
    return {"total": len(rows), "after_no_alias": len(pending), "updates": updates, "skipped": skipped, "pending": pending}


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--input", required=True, type=Path)
    cli.add_argument("--output", required=True, type=Path)
    cli.add_argument("--apply", action="store_true")
    cli.add_argument("--model-generated", action="store_true")
    args = cli.parse_args()
    e = create_engine(Settings().require_database_url())
    if e.url.host not in {"localhost", "127.0.0.1", "::1"} or e.url.database != "talent_recommendation":
        cli.error("only the local knowledge base is valid")
    with e.connect() as c, catalog_transaction(c, "school"):
        result = run(c, json.loads(args.input.read_text()), args.apply, args.model_generated)
    args.output.write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n")
    print(len(result["updates"]), sum(len(r["added"]) for r in result["updates"]),
          result["after_no_alias"], result["skipped"])
