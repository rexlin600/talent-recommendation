"""Narrow automatic writes. Recheck sources and commit only the final state."""

import json
import logging
from collections import Counter, defaultdict
from time import time_ns

from sqlalchemy import select, text, update

from app.common.util.resume_crypto_util import ResumeCrypto
from app.dao.job.portrait import JobPortraitDAO
from app.dao.knowledge.catalog import current_lexicon_version
from app.dao.resume.archive import ResumeDAO
from app.dao.resume.profile import _COLLECTION_TABLES, read_profile
from app.dao.talent.construction import mark_profile_pending
from app.dao.talent.profile import refresh_resume_portrait_knowledge
from app.exception.errors import BusinessError
from app.models.knowledge import CATALOGS
from app.models.knowledge import ops_kb_mapping_occurrence as occ
from app.models.resume import resume_basic
from app.models.talent import talent_resume
from app.schemas.knowledge.mapping import NewTerm
from app.services.knowledge.decision_groups import suggestion
from app.services.knowledge.management import receipt
from app.services.knowledge.mapping_catalog import (
    catalog_transaction,
    create_term,
    resolve_target,
)
from app.services.knowledge.ops_occurrence import sync as sync_operations
from app.services.knowledge.skill_review import current_skill_sources
from app.services.knowledge.source_review_routing import has_manual_edit_protection
from app.services.knowledge.term_groups import ACTOR, _business
from app.services.resume.dictionary import _links
from app.services.resume.mapping_index import occurrence_values


class Stale(Exception):
    """Decline writes if anything changed after review."""


def set_archive(c, s, item, target, expected):
    dao = ResumeDAO(c)
    owner = item["subject_id"]
    row = dao.get(owner, lock=True)
    if (
        not row
        or row["status"] != 3
        or not row["confirmed_at"]
        or has_manual_edit_protection(row["manual_profile_protection"])
    ):
        raise Stale("人工保护或未确认")
    if item["path"].startswith("semantic."):
        semantic(c, item, row, target)
        return
    ids = {}
    profile = read_profile(dao, row, ResumeCrypto(s.resume_data_key), record_ids=ids)
    if not profile:
        raise Stale("简历不可读")
    actual = next(
        (r for r in occurrence_values(profile) if r["path"] == item["path"]), None
    )
    if not actual or actual["source_hash"] != item["source_hash"]:
        raise Stale("原始字段变化")
    link = next(l for l in _links(profile) if l.path == item["path"])
    parts = link.path.split(".")
    table = resume_basic if parts[0] == "basic" else _COLLECTION_TABLES[parts[0]]
    field = table.c[link.field]
    conditions = [
        table.c.resume_id == owner,
        table.c.is_deleted == 0,
        field == expected,
    ]
    if parts[0] != "basic":
        conditions.append(table.c.id == int(ids[parts[0]][int(parts[1])]))
    if (
        c.execute(
            update(table)
            .where(*conditions)
            .values({link.field: target, "updated_by": ACTOR})
        ).rowcount
        != 1
    ):
        raise Stale("档案已修订")
    refresh_resume_portrait_knowledge(
        c, owner, contacts=profile.contacts, candidate_name=profile.basic.name
    )


def semantic(c, item, row, target):
    """Keep machine scores separate from reviewed scores. Only reuse existing grounded scores."""
    from app.models.resume import resume_archive_state as archive
    from app.services.resume.archive_semantics import bind_reviewed_candidate
    from app.services.resume.archive_semantics_review import (
        _add_candidate,
        _current_review_input,
    )

    snapshot = row["portrait_knowledge_snapshot"] or {}
    data = snapshot.get("semantic", {})
    match = _current_review_input(data, item)
    if not match:
        raise Stale("语义来源失效")
    exp, src = match
    records = data.setdefault("automaticResults", {})
    if target:
        _, candidate = bind_reviewed_candidate(
            c, src, target, exp.get("thresholds") or {}
        )
        if not candidate:
            raise Stale("原有得分不支持自动归一")
        if any(
            x["conceptCode"] == target and x["catalog"] == item["catalog"]
            for x in exp.get("candidates", ())
        ):
            raise Stale("已有引用")
        _add_candidate(exp, candidate)
        records[item["path"]] = candidate
    else:
        old = records.pop(item["path"], None)
        if not old or old not in exp.get("candidates", ()):
            raise Stale("语义已变更")
        exp["candidates"].remove(old)
    c.execute(
        update(archive)
        .where(archive.c.resume_id == item["subject_id"])
        .values(portrait_knowledge_snapshot=snapshot)
    )


log = logging.getLogger(__name__)


def _locked_inputs(c, decisions):
    """Refresh all source identities after inference, including inherited documents."""
    evidence = [r for d in decisions for a in d.results for r in a.rows]
    ids = [r.id for r in evidence]
    current = {
        r.id: r
        for _, _, r in _business(c, [r.id for r in evidence if not r.draft], lock=True)
    }
    if any(r.draft for r in evidence):
        src = current_skill_sources(c)
        valid = {
            r.occurrence_id: (
                r.concept_code,
                r.portrait_version,
                r.source_hash,
                r.status,
            )
            for r in c.execute(select(src).where(src.c.occurrence_id.in_(ids)))
        }
        for r in evidence:
            if r.draft and valid.get(r.id) == (r.draft, r.version, r.hash, r.status):
                current[r.id] = r
    locked = {
        i["id"]: i
        for i in c.execute(
            select(occ)
            .where(
                occ.c.id.in_(ids), occ.c.is_active.is_(True), occ.c.review_id.is_(None)
            )
            .order_by(occ.c.id)
            .with_for_update()
        ).mappings()
    }
    return {
        r.id: locked[r.id]
        for r in evidence
        if current.get(r.id) == r
        and r.id in locked
        and locked[r.id]["source_hash"] == r.hash
        and locked[r.id]["status"] == r.status
    }


def _relation(c, cat, code, target):
    if code == target:
        raise Stale("自关系")
    resolve_target(c, cat, target, [])
    spec = CATALOGS[cat]
    # Only called for a newly created term under the directory writer lock.
    c.execute(
        text(f"UPDATE {spec.name} SET related_json=:refs WHERE {spec.reference}=:code"),
        {"refs": json.dumps([target]), "code": code},
    )


def _term(c, settings, decision, live, revision):
    term = decision.term
    cat = term.catalog
    counts = Counter()
    jobs = defaultdict(dict)
    people = set()
    created = None
    related = None
    for a in decision.results:
        v = a.verdict
        action = v.action
        target = v.target
        note = v.reason
        q = [set(r.qualifiers) for r in a.rows]
        drafts = {r.draft for r in a.rows if r.draft}
        if action == "ALIAS":
            action = "BIND"
        if action == "IGNORE":
            # Model agreement alone cannot discard a plausible requirement/skill.
            action = "UNCERTAIN"
            note = "请核实这段原文是否确实没有独立含义"
        if action == "CREATE" and cat == "language":
            # A new language concept requires a reviewed classification.
            action, target, note = "UNCERTAIN", None, "请先确认语种，再新增语言词条"
        if action == "CREATE":
            if created is None:
                created = create_term(
                    c, cat, NewTerm(label=term.label, qualifier=v.kind), q, ACTOR
                )
                counts["created"] += 1
                if cat == "skill":
                    c.execute(
                        text(
                            "UPDATE kb_skill SET origin=IF(origin=4,2,origin) WHERE concept_code=:code AND updated_by=:actor"
                        ),
                        {"code": created, "actor": ACTOR},
                    )
            target = created
            if v.related and not related and "related_json" in CATALOGS[cat].table.c:
                _relation(c, cat, target, v.related)
                related = v.related
                counts["related"] += 1
        if target:
            resolve_target(c, cat, target, q)
        if action == "UNCERTAIN":
            target = None
        for code in drafts:
            if action == "BIND" and a.method == "rule":
                c.execute(
                    text(
                        "UPDATE kb_skill SET state=2,updated_by=:actor WHERE concept_code=:code AND state=3 AND is_deleted=0"
                    ),
                    {"actor": ACTOR, "code": code},
                )
        outcome = (
            suggestion(term, a)
            if action == "UNCERTAIN"
            else {"issue_type": None, "sense_key": None, "suggestion_json": None}
        )
        method = "judge" if a.method == "judge" else "rule"
        event_id = receipt(
            c,
            catalog=cat,
            action=action.lower(),
            target=target,
            source=method,
            scope="catalog" if action == "CREATE" else "local",
            actor=ACTOR,
            reason=note,
            result={
                "items": [str(r.id) for r in a.rows],
                "revision": revision,
                "related": related,
            },
        )
        touched = []
        applied = {}
        for r in a.rows:
            item = live[r.id]
            status = (
                "manual"
                if action == "UNCERTAIN"
                else ("mapped" if target else "ignored")
            )
            if not r.draft and target:
                if r.source == "resume":
                    set_archive(c, settings, item, target, None)
                    tr = talent_resume.c
                    people.update(
                        c.scalars(
                            select(tr.talent_id).where(
                                tr.resume_id == r.owner, tr.is_deleted == 0
                            )
                        )
                    )
                elif r.source == "job":
                    jobs[r.owner, r.version][item["job_requirement_term_id"]] = (
                        cat,
                        target,
                    )
                else:
                    people.add(r.owner)
            c.execute(
                update(occ)
                .where(occ.c.id == r.id)
                .values(
                    status=status,
                    review_note=note,
                    mapping_method=method,
                    **outcome,
                    reference=target,
                    auto_revision=revision if status != "manual" else None,
                    effective_review_id=event_id if status != "manual" else None,
                )
            )
            if action != "UNCERTAIN":
                applied[r.id] = (
                    {"CREATE": "create", "IGNORE": "ignore"}.get(action, "bind"),
                    "judge" if method == "judge" else "direct",
                    action == "ALIAS",
                    None,
                )
            touched.append(r.id)
            counts[status] += 1
        sync_operations(c, ids=touched, actor=ACTOR, applied=applied)
    return counts, jobs, people


def apply(c, settings, category, decisions, base_version, *, on_conflict=None):
    """Hold the catalog writer lock only during publication."""
    with catalog_transaction(c, category):
        if current_lexicon_version(c) != base_version:
            raise Stale("词库已变更")
        revision = time_ns() // 1000
        live = _locked_inputs(c, decisions)
        totals = Counter()
        jobs = defaultdict(dict)
        people = set()
        for d in decisions:
            if not all(r.id in live for a in d.results for r in a.rows):
                if on_conflict:
                    on_conflict(d.term)
                totals["stale"] += 1
                continue
            try:
                with c.begin_nested():
                    counts, changes, owners = _term(c, settings, d, live, revision)
            except (Stale, BusinessError) as exc:
                # The candidate or field could have been corrected during inference.
                # Do not leave a partly created concept or turn a race into a rejection.
                log.warning(
                    "kb_term_conflict term=%s type=%s",
                    d.term.fingerprint[:12],
                    type(exc).__name__,
                )
                if on_conflict:
                    on_conflict(d.term)
                totals["conflicts"] += 1
                continue
            totals.update(counts)
            totals["terms_applied"] += 1
            for pair, bindings in changes.items():
                jobs[pair].update(bindings)
            people.update(owners)
        if totals["created"] or totals["aliases"]:
            version = current_lexicon_version(c)
            if version != base_version:
                totals["lexicon_version"] = version
        for (owner, token), bindings in sorted(jobs.items()):
            JobPortraitDAO(c).apply_mapping_review(owner, token, bindings, ACTOR)
        for owner in sorted(people):
            mark_profile_pending(c, owner, ACTOR)
        return totals
