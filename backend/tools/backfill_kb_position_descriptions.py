"""Import reviewed role descriptions into empty local positions; never reclassify."""

import argparse
import json
from pathlib import Path

from sqlalchemy import create_engine, select

from app.core.config import Settings
from app.models.knowledge import CATALOGS
from app.services.knowledge.management import receipt, write_changes
from app.services.knowledge.mapping_catalog import catalog_transaction


def fill(c, records, *, apply=False):
    actor = "system:position-description-review"
    table = CATALOGS["position"].table
    col = table.c
    accepted = set()
    result = {"new": 0, "existing": 0, "stale": []}
    for record in records:
        ref = record["reference"]
        description = record["description"].strip()
        derivation = record.get("derivation", "reviewed")
        if derivation == "scope_only":
            reason = "仅补词条的目录范围；职责待核对，不用于归类或推荐资格"
        elif derivation == "reviewed":
            reason = "补充经审阅的岗位职责描述；不改行业或层级"
        else:
            reason = "按词条名称和目录生成说明；不是雇主用工记录，不改行业或层级"
        if ref in accepted or not description or len(description) > 512:
            raise ValueError(f"重复或无效描述：{ref}")
        accepted.add(ref)
        stmt = select(table).where(
            col.concept_code == ref, col.is_deleted == 0, col.state == 1
        )
        if apply:
            stmt = stmt.with_for_update()
        row = c.execute(stmt).mappings().one_or_none()
        if not row or row["concept_name"] != record["name"]:
            result["stale"].append(ref)
            continue
        if row["description"]:
            result["existing"] += 1
            continue
        result["new"] += 1
        if apply:
            change = write_changes(
                c, "position", ref, row, {"description": description}, actor
            )
            receipt(
                c,
                catalog="position",
                action="edit",
                target=ref,
                source="judge",
                scope="catalog",
                actor=actor,
                reason=reason,
                result=change,
            )
    if apply and result["stale"]:
        raise ValueError(f"当前目录与审阅结果不一致，整批未写入：{result['stale']}")
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--schema", required=True)
    parser.add_argument("--input", type=Path, required=True)
    parser.add_argument("--apply", action="store_true")
    opts = parser.parse_args()
    engine = create_engine(Settings().require_database_url())
    if (
        engine.url.host not in ("127.0.0.1", "localhost", "::1")
        or engine.url.database != opts.schema
    ):
        parser.error("Only the explicitly selected local database can be used")
    records = json.loads(opts.input.read_text())
    with (
        engine.connect() as c,
        catalog_transaction(c, "position") if opts.apply else c.begin(),
    ):
        result = fill(c, records, apply=opts.apply)
    print(json.dumps(result, ensure_ascii=False))


if __name__ == "__main__":
    main()
