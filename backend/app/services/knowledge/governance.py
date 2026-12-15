"""Publish only uniquely identified technical terms with independent, current evidence."""

from collections import defaultdict

from app.common.util.knowledge_code import concept_code
from app.common.util.resume_text_util import resume_lookup_key as key
from app.services.knowledge.mentions import TRUSTED_SKILLS


def trusted_groups(rows, witnesses):
    """A disabled, manual, ambiguously typed or previously decided term blocks auto-merge."""
    by_name = defaultdict(set)
    records = {r["concept_code"]: r for r in rows}
    for code, r in records.items():
        for name in (r["concept_name"], *(r.get("aliases") or ())):
            by_name[key(name)].add(code)
    for canonical, (kind, aliases) in TRUSTED_SKILLS.items():
        names = (canonical, *aliases)
        codes = set().union(*(by_name[key(n)] for n in names))
        if not codes:
            continue
        if any(len(by_name[key(n)]) > 1 for n in names):
            continue
        matches = [records[c] for c in sorted(codes)]
        if not all(
            r["state"] == 3
            and r["origin"] == 3
            and not r["aliases"]
            and r["skill_kind"] == kind.upper()
            and r["created_by"] == r["updated_by"]
            and r["concept_code"] == concept_code("skill", key(r["concept_name"]))
            for r in matches
        ):
            continue
        if not by_name[key(canonical)]:
            continue
        target = next(iter(by_name[key(canonical)]))
        subjects = set().union(*(witnesses.get(c, set()) for c in codes))
        if not {"job", "talent"}.issubset(subjects):
            continue
        yield {
            "code": target,
            "name": canonical,
            "kind": kind.upper(),
            "aliases": list(aliases),
            "merged": sorted(codes - {target}),
        }
