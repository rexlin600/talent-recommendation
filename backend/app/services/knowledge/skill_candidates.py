"""Publish auditable skill proposals along with each new job or talent portrait."""

import re
from dataclasses import dataclass, replace
from hashlib import sha256

from sqlalchemy import delete, or_, select, update
from sqlalchemy.dialects.mysql import insert

from app.common.util.knowledge_code import concept_code
from app.common.util.resume_profile_util import redact_resume_text
from app.common.util.resume_text_util import resume_lookup_key
from app.common.util.term_text import is_question, term_text
from app.dao.knowledge.catalog import catalog_table
from app.models.knowledge import ops_kb_mapping_occurrence as occurrence
from app.services.knowledge.mentions import extract_mentions
from app.services.knowledge.ops_occurrence import sync as sync_operations
from app.services.knowledge.skill_terms import DENIAL
from app.services.resume.dictionary import _catalog_entries
from app.services.talent.profile.dimensions import skill_mentions
from app.services.talent.profile.practice_labels import generic_activity

CLOSED_DRAFT = "kb-judge-closed"


def reopen_generated_draft(connection, code):
    """An automatic closure can be reversed. A curator's disablement cannot."""
    _, kb, _ = catalog_table("skill")
    return connection.execute(
        update(kb)
        .where(
            kb.c.concept_code == code,
            kb.c.state == 2,
            kb.c.origin == 3,
            kb.c.updated_by == CLOSED_DRAFT,
            kb.c.catalog_revision == 0,
            kb.c.is_deleted == 0,
        )
        .values(state=3, updated_by=kb.c.created_by)
    ).rowcount


@dataclass(frozen=True)
class Observation:
    name: str
    kind: str
    source: str
    excerpt: str
    proficiency_code: int | None = None
    relation: str | None = None


def _observations(label, kind, source, quote, *, declared=False):
    clean = redact_resume_text(quote or "")
    raw = extract_mentions(label, kind=kind, declared=declared)
    grounded = (
        raw if clean == label else extract_mentions(clean, declared=True, kind=kind)
    )
    for term in raw:
        if term.relation == "negated":
            continue
        # Prefer a source excerpt containing the spelling, even for a long duty.
        witness = term
        if raw is not grounded:
            matches = [
                hit for hit in grounded if hit.label.casefold() == term.label.casefold()
            ]
            witness = next((hit for hit in matches if hit.relation != "negated"), None)
            if matches and not witness:
                continue
        if witness:
            index = witness.start
        else:
            # Unlisted names must still be literal, not an embedded substring
            # (e.g. Java from JavaScript). Ambiguous negation is left for review.
            name = re.search(
                rf"(?<![A-Za-z0-9_]){re.escape(term.label)}(?![A-Za-z0-9_+#])",
                clean,
                re.IGNORECASE,
            )
            if not name or DENIAL.search(clean) or is_question(clean):
                continue
            index = name.start()
        start = max(0, index - 70)
        yield Observation(
            term.label,
            term.kind.upper(),
            source[:128],
            clean[start : start + 256],
            witness.proficiency_code if witness else None,
            witness.relation if witness else "context",
        )


def job_skill_observations(occurrences, segments=()):
    for item in occurrences:
        if item.get("catalog") != "skill":
            continue
        for proof in item.get("evidence", ()):
            source = f"{proof.get('source_table')}.{proof.get('source_id')}.{proof.get('field')}"
            quote = proof.get("quote") or ""
            yield from _observations(
                item["label"], item.get("kind"), source, quote, declared=True
            )
    for segment in segments:
        if segment.section not in {
            "qualification",
            "required",
            "qualifications",
            "hard",
            "bonus",
            "preferred",
            "duties",
            "requirements",
            "responsibilities",
        } and segment.source_table not in {"job_duty", "job_qualification"}:
            continue
        source = f"{segment.source_table}.{segment.source_id}.{segment.field}"
        yield from _observations(segment.text, None, source, segment.text)


def talent_skill_observations(frozen, talent_semantics=None, *, labels=()):
    """Keep candidate types grounded in that row. A model label alone cannot create a global skill."""
    types = {
        (
            f"{label.clip.table}.{label.clip.record}",
            resume_lookup_key(label.name),
        ): label.kind.upper()
        for label in labels
        if label.method == "RULE" and label.catalog == "skill"
    }
    for item in _talent_observations(frozen, talent_semantics):
        if item.source.startswith(
            ("resume_work_experience.", "resume_project_experience.")
        ):
            if generic_activity(item.name):
                continue
            source = ".".join(item.source.split(".")[:2])
            kind = types.get((source, resume_lookup_key(item.name)))
            if kind and item.kind != kind:
                item = replace(item, kind=kind)
        yield item


def _talent_observations(frozen, talent_semantics):
    facts = frozen["facts"]
    for row in facts.get("resume_skill", ()):
        label = row.get("skill_name")
        if label:
            kind = "tool" if row.get("skill_type") == 2 else "skill"
            yield from _observations(
                label,
                kind,
                f"resume_skill.{row['id']}.skill_name",
                label,
                declared=True,
            )
    for table, row, label, quote, typ, _ in skill_mentions(frozen):
        kind = {2: "tool", 3: "method"}.get(typ, "skill")
        yield from _observations(
            label, kind, f"{table}.{row['id']}", quote, declared=True
        )
    for table in ("resume_work_experience", "resume_project_experience"):
        for row in facts.get(table, ()):
            for field in (
                "responsibilities",
                "work_content",
                "project_content",
                "tech_stack",
                "work_achievements",
                "project_achievements",
            ):
                text = row.get(field)
                if text:
                    yield from _observations(
                        text, None, f"{table}.{row['id']}.{field}", text
                    )
    knowledge = frozen.get("knowledge", {})
    for field in ("archived_semantics", "talent_semantics"):
        for location, group in knowledge.get(field, {}).items():
            if isinstance(group, list):
                yield from _semantic_observations(location, group)
    for location, episode in (talent_semantics or {}).get("experiences", {}).items():
        yield from _semantic_observations(location, episode.get("unresolved", ()))


def _semantic_observations(location, group):
    # The model can propose an unlisted spelling but never a new skill fact.
    # Only its validated source clips are eligible, not the explanation or
    # inferred lookup label. Diagnostics and ambiguous targets stay in review.
    for item in group:
        label = item.get("rawTerm")
        if (
            item.get("catalog") != "skill"
            or not label
            or item.get("inferred")
            or item.get("status") not in (None, "no_match")
            or item.get("polarity") not in (None, "positive")
        ):
            continue
        kind = item.get("skillKind") or item.get("qualifier")
        for clip in item.get("evidence") or [item]:
            quote = clip.get("snippet") or clip.get("quote") or clip.get("excerpt")
            if isinstance(quote, str):
                yield from _observations(label, kind, location, quote, declared=True)


def _existing(connection, kb, rows):
    # Normalized names share a deterministic code, even when the first input
    # differs in case from a later occurrence. Lock until its source is linked.
    return connection.execute(
        select(kb.c.concept_name, kb.c.concept_code, kb.c.state, kb.c.updated_by)
        .where(
            kb.c.is_deleted == 0,
            or_(
                kb.c.concept_name.in_([r["concept_name"] for r in rows]),
                kb.c.concept_code.in_([r["concept_code"] for r in rows]),
            ),
        )
        .with_for_update(read=True)
    )


def publish_skill_candidates(connection, subject, owner, observations, actor):
    """Run under the subject's publication lock. The catalog's name is globally unique."""
    evidence = {}
    for item in observations:
        name = term_text(item.name)
        if not name:
            continue
        if name != item.name:
            item = replace(item, name=name)
        key = resume_lookup_key(name)
        evidence.setdefault(key, item)
    spec, kb, _ = catalog_table("skill")
    refs = {}
    if evidence:
        active = _catalog_entries(
            connection, spec, names={item.name for item in evidence.values()}
        )
        for row in active:
            for name in (row[spec.label], *(row.get("aliases") or ())):
                if isinstance(name, str):
                    refs.setdefault(resume_lookup_key(name), set()).add(
                        row[spec.reference]
                    )
    pending = [item for key, item in sorted(evidence.items()) if key not in refs]
    if pending:
        rows = [
            {
                "concept_code": concept_code("skill", resume_lookup_key(item.name)),
                "concept_name": item.name,
                "skill_kind": item.kind,
                "state": 3,
                "origin": 3,
                "created_by": actor,
                "updated_by": actor,
            }
            for item in pending
        ]
        # Both a name collision and a repeated normalized code preserve the first
        # review decision. Never reset a disabled or approved entry on regeneration.
        for name, code, state, by in _existing(connection, kb, rows):
            refs[resume_lookup_key(name)] = (
                {code} if state != 2 or by == CLOSED_DRAFT else set()
            )
        missing = [r for r in rows if resume_lookup_key(r["concept_name"]) not in refs]
        if missing:
            connection.execute(insert(kb).on_duplicate_key_update(id=kb.c.id), missing)
            for name, code, state, by in _existing(connection, kb, missing):
                refs[resume_lookup_key(name)] = (
                    {code} if state != 2 or by == CLOSED_DRAFT else set()
                )
            # A key collision must not silently drop a mention or bind it to a different skill.
            if any(
                resume_lookup_key(row["concept_name"]) not in refs for row in missing
            ):
                raise ValueError("抽取技能编码冲突，请核对技能名称和已有编码")
    sources = {}
    for key, item in evidence.items():
        codes = refs.get(key, ())
        if len(codes) == 1:
            code = next(iter(codes))
            sources.setdefault(
                code,
                {
                    "subject_type": subject,
                    "subject_id": owner,
                    "concept_code": code,
                    "source_field": item.source,
                    "original": item.name[:192],
                    "excerpt": item.excerpt,
                },
            )
    # Only the raw phrase, locator and final binding belong on a business
    # occurrence. A pending candidate is never an approved skill reference.
    fields = occurrence.c
    owned = (
        fields.subject_type == subject,
        fields.subject_id == owner,
        fields.is_active.is_(True),
        fields.path.startswith("mention."),
    )
    previous = {
        row["path"]: row
        for row in connection.execute(
            select(occurrence).where(*owned).with_for_update()
        ).mappings()
    }
    states = (
        {
            r.concept_code: r
            for r in connection.execute(
                select(
                    kb.c.concept_code, kb.c.concept_name, kb.c.state, kb.c.skill_kind
                ).where(kb.c.concept_code.in_(sources), kb.c.is_deleted == 0)
            )
        }
        if sources
        else {}
    )
    # A catalog-only review never settles a prior occurrence. On the next
    # identical publication keep the occurrence at its old path too, even if
    # the vocabulary now resolves that spelling to another approved code.
    reviewed_codes = {
        row["reference"]
        for row in previous.values()
        if row.get("auto_revision") and row["reference"] and row["status"] == "mapped"
    }
    current_targets = (
        set(
            connection.scalars(
                select(kb.c.concept_code).where(
                    kb.c.concept_code.in_(reviewed_codes),
                    kb.c.state == 1,
                    kb.c.is_deleted == 0,
                )
            )
        )
        if reviewed_codes
        else set()
    )
    preserved = set()
    for path, row in list(previous.items()):
        key = row["term_key"]
        item = evidence.get(key)
        if (
            item is not None
            and (
                row["review_id"] is not None
                or row.get("auto_revision")
                and row["reference"] in current_targets
                or row["status"] in ("pending", "manual", "deferred")
            )
            and row["source_field"] == item.source
            and row["context"] == item.excerpt
        ):
            preserved.add(key)
            previous.pop(path)
    additions, retired = [], []
    for code, source in sorted(sources.items()):
        if resume_lookup_key(source["original"]) in preserved:
            continue
        skill = states.get(code)
        if skill is None:
            continue
        if skill.state == 2 and not reopen_generated_draft(connection, code):
            continue
        path = "mention." + code
        prior = previous.pop(path, None)
        field = source["source_field"]
        excerpt = source["excerpt"]
        digest = sha256(f"{code}\n{field}\n{excerpt}".encode()).hexdigest()
        if prior:
            if prior["source_hash"] == digest and (
                prior["review_id"]
                or skill.state == 3
                and prior["status"] == "mapped"
                and prior["auto_revision"]
                and prior["reference"]
                or prior["reference"] == code
                and skill.state == 1
                or skill.state == 3
                and prior["status"] in ("pending", "manual", "deferred")
            ):
                continue
            retired.append(prior["id"])
        additions.append(
            {
                "subject_type": subject,
                "subject_id": owner,
                "path": path,
                "source_field": field,
                "catalog": "skill",
                "original": source["original"],
                "term_key": resume_lookup_key(source["original"]),
                "context": excerpt,
                "qualifiers": [skill.skill_kind],
                "source_hash": digest,
                "status": "mapped" if skill.state == 1 else "pending",
                "reference": code if skill.state == 1 else None,
            }
        )
    retired.extend(row["id"] for row in previous.values())
    if retired:
        connection.execute(
            update(occurrence).where(fields.id.in_(retired)).values(is_active=False)
        )
        sync_operations(connection, ids=retired, actor=actor)
    if additions:
        from app.services.knowledge.locators import publish

        publish(connection, additions, actor=actor)
    removed = {path.removeprefix("mention.") for path in previous}
    if removed:
        connection.execute(
            delete(kb).where(
                kb.c.concept_code.in_(removed),
                kb.c.state == 3,
                kb.c.origin == 3,
                kb.c.updated_by == kb.c.created_by,
                ~select(fields.id)
                .where(
                    fields.path == "mention." + kb.c.concept_code,
                    fields.is_active.is_(True),
                )
                .exists(),
            )
        )
