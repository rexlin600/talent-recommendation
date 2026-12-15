"""Build local position-skill coverage from staged batch receipts (read-only)."""

import argparse
from collections import Counter, defaultdict
import json
import os
from pathlib import Path
import tempfile

from sqlalchemy import create_engine, select

from app.core.config import Settings
from app.models.knowledge import CATALOGS
from tools.stage_position_skill_lexicon import read_local_positions


def load_edges(directory, positions, skills):
    edges = defaultdict(dict)
    anomalies = Counter()
    batch_results = []
    for source in sorted(directory.glob("B*/候选词表.json")):
        result_file = source.with_name("入库结果.json")
        if not result_file.exists():
            continue
        receipt = json.loads(result_file.read_text())
        if receipt.get("mode") != "applied":
            continue
        batch_results.append({"batch": source.parent.name, **receipt["counts"]})
        known = {r["name"]: r["code"] for r in receipt["staged"] + receipt["reused"]}
        for row in json.loads(source.read_text())["role_mappings"]:
            role = positions.get(row["reference"])
            if role is None or role["concept_name"] != row["name"]:
                anomalies["stale_role_anchor"] += 1
                continue
            parent = positions.get(role["parent_code"])
            if row.get("parent_name") is not None and (
                parent is None or parent["concept_name"] != row["parent_name"]
            ):
                anomalies["stale_parent_anchor"] += 1
                continue
            for name in row["concept_names"]:
                code = known.get(name)
                if code not in skills:
                    anomalies["unresolved_skill_edge"] += 1
                    continue
                edges[role["concept_code"]].setdefault(code, set()).add(source.parent.name)
    return edges, anomalies, batch_results


def iter_catalog(positions, skills, edges):
    for code, pos in sorted(positions.items()):
        chain = [code]
        parent_code = pos["parent_code"]
        while parent_code and parent_code in positions and parent_code not in chain:
            chain.append(parent_code)
            parent_code = positions[parent_code]["parent_code"]
        inherited = {}
        for ancestor in reversed(chain[1:]):
            for skill, batches in edges[ancestor].items():
                inherited[skill] = (ancestor, batches)
        # Repeating an inherited canonical term under an exact role is not a
        # role-specific hint. Alias resolution already happened during staging.
        direct = {skill: batches for skill, batches in edges[code].items()
                  if skill not in inherited}
        hints = [
            {"skill_code": skill, "name": skills[skill]["concept_name"],
             "kind": skills[skill]["skill_kind"], "catalog_state": skills[skill]["state"],
             "scope": "family_hint" if origin != code or len(chain) == 1 else "role_hint",
             "source_position_code": origin, "source_batches": sorted(batches)}
            for skill, (origin, batches) in sorted(
                (inherited | {c: (code, b) for c, b in direct.items()}).items())
        ]
        state = ("uncovered" if not hints else
                 "family_root" if len(chain) == 1 else
                 "has_role_hints" if direct else "family_only")
        if parent_code:
            state = "invalid_hierarchy"
        yield {"position_code": code, "title": pos["concept_name"],
               "parent_code": pos["parent_code"], "family_code": chain[-1],
               "coverage": state, "hints": hints}


def write_atomic(path, lines):
    with tempfile.NamedTemporaryFile(mode="w", encoding="utf-8", dir=path.parent,
                                     delete=False) as stream:
        temp = Path(stream.name)
        try:
            stream.writelines(lines)
            stream.flush()
            os.fsync(stream.fileno())
            temp.replace(path)
        finally:
            temp.unlink(missing_ok=True)


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--directory", type=Path, required=True)
    cli.add_argument("--schema", required=True)
    args = cli.parse_args()
    eng = create_engine(Settings().require_database_url())
    if eng.url.host not in {"localhost", "127.0.0.1", "::1"} or eng.url.database != args.schema:
        cli.error("only an explicitly selected local schema may be used")
    with eng.connect() as conn, conn.begin():
        positions = read_local_positions(conn)
        skill = CATALOGS["skill"].table
        skills = {row["concept_code"]: row for row in conn.execute(
            select(skill.c.concept_code, skill.c.concept_name, skill.c.skill_kind, skill.c.state)
            .where(skill.c.is_deleted == 0, skill.c.state.in_([1, 3]))
        ).mappings()}
    edges, anomalies, batches = load_edges(args.directory, positions, skills)
    counts = Counter()
    pairs = Counter()
    distinct = set()
    uncovered = []

    def lines():
        for row in iter_catalog(positions, skills, edges):
            counts[row["coverage"]] += 1
            if row["coverage"] in {"uncovered", "invalid_hierarchy"}:
                uncovered.append({"code": row["position_code"], "family": row["family_code"],
                                  "title": row["title"], "state": row["coverage"]})
            for hint in row["hints"]:
                pairs[hint["scope"]] += 1
                distinct.add(hint["skill_code"])
            yield json.dumps(row, ensure_ascii=False, separators=(",", ":")) + "\n"

    write_atomic(args.directory / "岗位覆盖清单.jsonl", lines())
    report = {"enabled_positions": len(positions),
              "family_roots": sum(not p["parent_code"] for p in positions.values()),
              "coverage": dict(counts), "position_skill_pairs_by_scope": dict(pairs),
              "unique_canonical_concepts": len(distinct), "batch_receipts": batches,
              "exceptions": dict(anomalies), "uncovered_positions": uncovered}
    write_atomic(args.directory / "覆盖统计.json", [
        json.dumps(report, ensure_ascii=False, indent=2) + "\n"])
    print(json.dumps({k: v for k, v in report.items() if k != "uncovered_positions"},
                     ensure_ascii=False))


if __name__ == "__main__":
    main()
