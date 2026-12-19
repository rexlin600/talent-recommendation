"""Bounded same-edition recovery for already recalled people, never an ES write."""

from itertools import batched

from sqlalchemy.exc import SQLAlchemyError

from app.common.util.search_document import Redactor
from app.services.talent.search import _private_names, passages
from app.services.talent.search.archive import adopted_materials
from app.services.talent.search.events import attach_events


def _limited(doc, sections):
    return any(
        stats.get("limited") and (sections is None or name in sections)
        for name, stats in doc.get("evidence_coverage", {}).items()
    )


def _extend(person, data):
    old = person["evidence_coverage"]
    sections = {name for name, stats in old.items() if stats.get("limited")}
    revisions = {r["resume_id"]: r["revision"] for r in person["resume_sources"]}
    if revisions != data["sources"]:
        person["active"] = False
        return
    # Every skipped field has a full redacted-source hash and first skipped
    # offset. Old documents lacking that witness cannot safely be expanded.
    skipped = {
        (g["source_ref"], g["source_hash"], g["revision"], g["start"])
        for name in sections
        for g in old[name].get("gaps", ())
        if g["reason"] == "limit"
    }
    if len(skipped) != sum(old[k]["limited"] for k in sections):
        return
    # Keep the ES cap intact. Permit only one extra page of adopted evidence
    # in memory. A second overflow remains incomplete in that section.
    before = person["evidence_passages"]
    recovered, stats = passages.passages(
        data["archive"],
        Redactor(_private_names(data, ())),
        limit=len(before) + passages.MAX_PASSAGES,
    )

    def locator(p):
        return p["source_ref"], p["source_hash"], p["revision"], p["start"]

    present = {locator(p) for p in recovered}
    remaining = {
        locator(g)
        for name in sections
        for g in stats[name].get("gaps", ())
        if g["reason"] == "limit"
    }
    if (
        not skipped <= present | remaining
        or not {locator(p) for p in before} <= present
    ):
        return
    # Do not let a new, unindexed field appear as part of the old edition.
    fields = {entry[:3] for entry in skipped | {locator(p) for p in before}}
    if any(k[:3] not in fields for k in present):
        return
    if any(stats[k]["records"] != old[k]["records"] for k in sections):
        return
    person["evidence_passages"] = recovered
    for name in sections:
        old[name] = {**old[name], **stats[name], "reread": True}
    if "experiences" in person:
        attach_events({u["scope_id"]: u for u in person["experiences"]}, person)


def _checked_sources(conn, docs):
    """Limit stale-edition failures to the affected people in one SQL snapshot."""
    try:
        return adopted_materials(conn, docs)
    except (ValueError, TypeError, KeyError):
        if len(docs) == 1:
            return {}
    # The normal path loads one batch. Only a version or ownership mismatch
    # triggers bisection, to a depth of at most three for the eight-person cap.
    keys = tuple(docs)
    middle = len(keys) // 2
    return _checked_sources(
        conn, {i: docs[i] for i in keys[:middle]}
    ) | _checked_sources(conn, {i: docs[i] for i in keys[middle:]})


def complete(engine, persons, *, sections=None):
    """No SQL for ordinary documents. Any unavailable source keeps its gap."""
    if engine is None:
        return
    requested = {
        p["talent_id"]: p
        for p in persons
        if p and p.get("active") and _limited(p, sections)
    }
    pending = iter(requested)
    for group in batched(pending, 8):
        docs = {i: requested[i] for i in group}
        try:
            with engine.connect() as conn:
                materials = _checked_sources(conn, docs)
        except SQLAlchemyError:
            # We cannot tell which members may have changed if a split
            # failed. Keep them out of this run, including when the gap was
            # in a non-critical section. Do not hammer an unavailable DB.
            for key in (*group, *pending):
                requested[key]["active"] = False
            return
        for key, person in docs.items():
            if key in materials:
                _extend(person, materials[key])
            else:
                person["active"] = False
