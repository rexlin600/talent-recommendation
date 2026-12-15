"""Stage normalized capability proposals grounded in the local position vocabulary.

No résumé, employer, or candidate evidence is read. The batch is not a set of
hard job requirements. Only exact, enabled position anchors can admit a term,
and every inserted skill stays pending until someone reviews it.
"""

import argparse
import json
import sys
from collections import Counter, defaultdict
from pathlib import Path
from typing import Annotated, Literal

from pydantic import BaseModel, ConfigDict, Field, StringConstraints
from sqlalchemy import create_engine, select

from app.common.util.knowledge_code import concept_code
from app.common.util.knowledge_util import catalog_array
from app.common.util.resume_text_util import resume_lookup_key
from app.core.config import Settings
from app.models.knowledge import CATALOGS
from app.services.knowledge.management import receipt
from app.services.knowledge.mapping_catalog import catalog_transaction

ACTOR = "system:position-skill-lexicon"


class Capability(BaseModel):
    model_config = ConfigDict(extra="forbid")
    name: Annotated[str, StringConstraints(strip_whitespace=True, min_length=2, max_length=120)]
    kind: Literal["SKILL", "TOOL", "METHOD", "EXPERIENCE"]
    description: Annotated[str, StringConstraints(strip_whitespace=True, min_length=8, max_length=512)]
    aliases: list[str] = Field(default_factory=list, max_length=20)
    review_stage: str | None = None


class Anchor(BaseModel):
    model_config = ConfigDict(extra="forbid")
    reference: str = Field(pattern=r"^ZW[A-Z0-9]{10}$")
    name: str
    parent_name: str | None = None
    concept_names: list[str] = Field(min_length=1)
    source_rule: str


class Batch(BaseModel):
    concepts: list[Capability]
    role_mappings: list[Anchor]
    stats: dict = Field(default_factory=dict)


def read_local_positions(c):
    position = CATALOGS["position"].table
    return {r["concept_code"]: r for r in c.execute(select(position).where(
        position.c.state == 1, position.c.is_deleted == 0
    )).mappings()}


def stage(c, batch, *, apply):
    skill = CATALOGS["skill"].table
    positions = read_local_positions(c)
    rows = list(c.execute(select(skill).where(skill.c.is_deleted == 0)).mappings())
    existing_names = defaultdict(list)
    existing_codes = set(c.scalars(select(skill.c.concept_code)))
    for row in rows:
        for term in (row["concept_name"], *catalog_array(row["aliases"])):
            if isinstance(term, str):
                existing_names[resume_lookup_key(term)].append(row)
    proposals = {}
    for capability in batch.concepts:
        key = resume_lookup_key(capability.name.strip())
        if not key or key in proposals:
            raise ValueError(f"批次中存在空词或同名概念：{capability.name}")
        proposals[key] = capability
    coverage = defaultdict(set)
    unknown_anchors = []
    for mapping in batch.role_mappings:
        position = positions.get(mapping.reference)
        if not position or position["concept_name"] != mapping.name:
            unknown_anchors.append(mapping.reference)
            continue
        parent = positions.get(position["parent_code"])
        if mapping.parent_name is not None and mapping.parent_name != (
            parent["concept_name"] if parent else ""
        ):
            unknown_anchors.append(mapping.reference)
            continue
        for name in mapping.concept_names:
            key = resume_lookup_key(name)
            if key not in proposals:
                raise ValueError(f"岗位引用了批次中没有的概念：{name}")
            coverage[key].add(mapping.reference)
    if unknown_anchors and apply:
        raise ValueError(f"岗位已变动，未写入批次：{unknown_anchors[:10]}")

    alias_owners = defaultdict(set)
    for key, proposal in proposals.items():
        for alias in proposal.aliases:
            alias_key = resume_lookup_key(alias)
            if alias_key:
                alias_owners[alias_key].add(key)
    result = Counter()
    per_kind = defaultdict(Counter)
    inserted = []
    blocked = []
    reused = []
    for key, proposal in sorted(proposals.items()):
        peers = {row["concept_code"]: row for row in existing_names.get(key, ())}
        if not coverage[key]:
            state = "no_current_position_anchor"
        elif peers:
            if len(peers) == 1:
                prior = next(iter(peers.values()))
                if prior["skill_kind"] == proposal.kind and prior["state"] in {1, 3}:
                    state = "reused_existing" if prior["state"] == 1 else "reused_pending"
                    reused.append(dict(name=proposal.name, code=prior["concept_code"],
                                       kind=proposal.kind, state=prior["state"]))
                else:
                    state = "incompatible_kind_or_inactive"
            else:
                state = "ambiguous_existing"
        else:
            code = concept_code("skill", key)
            if code in existing_codes:
                state = "code_conflict"
            else:
                state = "staged_pending"
                aliases = list(dict.fromkeys(
                    token for alias in proposal.aliases
                    if (token := resume_lookup_key(alias)) and len(token) <= 120
                    and token != key and token not in existing_names and token not in proposals
                    and alias_owners[token] == {key}
                ))
                result["aliases_retained_for_review"] += len(aliases)
                inserted.append(dict(code=code, name=proposal.name.strip(), kind=proposal.kind,
                                     aliases=aliases, sources=len(coverage[key])))
                if apply:
                    c.execute(skill.insert().values(
                        concept_code=code, concept_name=proposal.name.strip(),
                        skill_kind=proposal.kind, description=proposal.description.strip(),
                        aliases=aliases, state=3, origin=2, created_by=ACTOR, updated_by=ACTOR,
                    ))
                    receipt(
                        c, catalog="skill", action="create", target=code,
                        source="judge", scope="catalog", actor=ACTOR,
                        reason="基于本机已维护岗位推导；仅作初版词表待确认，不是任职要求或候选人证据",
                        result={"state": 3, "kind": proposal.kind,
                                "position_count": len(coverage[key]),
                                "position_samples": sorted(coverage[key])[:12]},
                    )
        if state not in {"reused_existing", "reused_pending", "staged_pending"}:
            blocked.append(dict(name=proposal.name, kind=proposal.kind, reason=state))
        result[state] += 1
        per_kind[proposal.kind][state] += 1
    return {
        "mode": "applied" if apply else "preview",
        "source_positions": len(positions),
        "anchored_positions": len(set().union(*coverage.values())),
        "unknown_anchors": unknown_anchors,
        "counts": dict(result),
        "per_kind": {key: dict(value) for key, value in per_kind.items()},
        "staged": inserted, "reused": reused, "requires_review": blocked,
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--schema", required=True)
    parser.add_argument("--input", required=True, type=Path)
    parser.add_argument("--output", type=Path)
    parser.add_argument("--apply", action="store_true")
    args = parser.parse_args()
    engine = create_engine(Settings().require_database_url())
    if engine.url.host not in {"localhost", "127.0.0.1", "::1"} or engine.url.database != args.schema:
        parser.error("only an explicitly selected local schema may be used")
    batch = Batch.model_validate_json(args.input.read_text())
    with engine.connect() as c, catalog_transaction(c, "skill") if args.apply else c.begin():
        result = stage(c, batch, apply=args.apply)
    if args.output:
        args.output.write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n")
    json.dump({k: v for k, v in result.items() if k not in {"staged", "reused", "requires_review"}}, sys.stdout, ensure_ascii=False)
    print()


if __name__ == "__main__":
    main()
