"""Reopen only automatic bindings that added unsupported scope to a source."""

from collections import Counter, defaultdict

from sqlalchemy import select

from app.common.util.database_util import database_lock
from app.common.util.resume_text_util import resume_lookup_key as key
from app.dao.job.portrait import JobPortraitDAO
from app.dao.knowledge.automatic_review import automatic_bindings, requeue
from app.dao.talent.construction import mark_profile_pending
from app.models.knowledge import CATALOGS
from app.models.talent import talent_resume
from app.services.knowledge.binding import Stale, set_archive
from app.services.knowledge.management import receipt
from app.services.knowledge.mapping_catalog import catalog_transaction
from app.services.knowledge.occupational_terms import adds_scope
from app.services.knowledge.ops_occurrence import sync
from app.services.knowledge.review_context import archive_signals
from app.services.knowledge.skill_candidates import CLOSED_DRAFT, reopen_generated_draft
from app.services.knowledge.skill_review import current_skill_sources
from app.services.knowledge.term_groups import ACTOR, Term, _business

CATALOGS_TO_CHECK = ("skill", "major", "industry", "position")
_REASON = "原词未明确限定这一专业、业务范围或职责，撤回自动引用，按原词重新归一"


def _unsupported(row):
    aliases = row["target_aliases"] or ()
    return adds_scope(row["catalog"], row["original"], row["target_label"]) and not any(
        isinstance(a, str) and key(a) == key(row["original"]) for a in aliases
    )


def _current(c, rows, lock):
    """The same archive, portrait and protection guards as a fresh review."""
    mentions = {
        r["id"]: r["path"][8:] for r in rows if r["path"].startswith("mention.")
    }
    allowed = set()
    if mentions:
        src = current_skill_sources(c)
        visible = set(
            c.scalars(
                select(src.c.occurrence_id).where(
                    src.c.occurrence_id.in_(mentions.keys())
                )
            )
        )
        skill = CATALOGS["skill"].table.c
        stmt = select(
            skill.concept_code,
            skill.state,
            skill.updated_by,
            skill.created_by,
            skill.catalog_revision,
            skill.origin,
        ).where(skill.concept_code.in_(set(mentions.values())), skill.is_deleted == 0)
        generated = {
            s.concept_code
            for s in c.execute(stmt.with_for_update() if lock else stmt)
            if s.origin == 3
            and not s.catalog_revision
            and (
                s.state == 3
                and s.updated_by == s.created_by
                or s.state == 2
                and s.updated_by == CLOSED_DRAFT
            )
        }
        allowed.update(i for i in visible if mentions[i] in generated)
    ordinary = [r["id"] for r in rows if r["id"] not in mentions]
    terms = [
        Term(cat, label, (r,))
        for cat, label, r in _business(c, ordinary, lock=lock, bound=True)
    ]
    scoped = {}
    archive_signals(c, terms, lock=lock, sources=scoped)
    allowed.update(t.rows[0].id for t in terms)
    for row in rows:
        i = row["id"]
        expanded = scoped.get(i, {}).get("lookup_label")
        if i in allowed and not (
            expanded and key(expanded) == key(row["target_label"])
        ):
            yield row


def _withdraw(c, settings, cat, rows):
    people = set()
    jobs = defaultdict(dict)
    for row in rows:
        owner = row["subject_id"]
        if row["path"].startswith("mention."):
            reopen_generated_draft(c, row["path"][8:])
        elif row["subject_type"] == "resume":
            set_archive(c, settings, row, None, row["reference"])
            tr = talent_resume.c
            people.update(
                c.scalars(
                    select(tr.talent_id).where(
                        tr.resume_id == owner, tr.is_deleted == 0
                    )
                )
            )
        elif row["subject_type"] == "talent":
            people.add(owner)
        else:
            jobs[owner, row["job_portrait_token"]][row["job_requirement_term_id"]] = (
                cat,
                None,
            )
    ids = [r["id"] for r in rows]
    requeue(c, ids, _REASON)
    sync(c, ids=ids, actor=ACTOR)
    receipt(
        c,
        catalog=cat,
        action="recheck_scope",
        target=None,
        source="rule",
        scope="local",
        actor=ACTOR,
        reason=_REASON,
        result={
            "withdrawn": [
                [str(r["id"]), str(r["auto_revision"]), r["reference"]] for r in rows
            ]
        },
    )
    for (owner, token), changes in sorted(jobs.items()):
        JobPortraitDAO(c).apply_mapping_review(owner, token, changes, ACTOR)
    for person in sorted(people):
        mark_profile_pending(c, person, ACTOR)


def recheck(
    engine, settings, *, apply=False, catalog=None, terms=(), limit=None, batch_size=250
):
    """No provider requests here. Reuse the normal, bounded review after withdrawal."""
    if catalog and catalog not in CATALOGS_TO_CHECK:
        raise ValueError("unsupported catalog")
    write = apply and settings.knowledge_governance_mode == "live"
    wanted = tuple(key(t) for t in terms)
    stats = Counter(selected=0, requeued=0, shadow=int(not write))
    with database_lock(engine, "kb-judge") as acquired:
        if not acquired:
            return {"busy": 1}
        for cat in (catalog,) if catalog else CATALOGS_TO_CHECK:
            cursor = 0
            while limit is None or stats["selected"] < limit:
                with engine.connect() as c:
                    page = automatic_bindings(
                        c, cat, after=cursor, limit=batch_size, terms=wanted
                    )
                    if not page:
                        break
                    cursor = page[-1]["id"]
                    candidates = [r for r in page if _unsupported(r)]
                    if not candidates:
                        continue
                    rows = list(_current(c, candidates, False))
                if limit is not None:
                    rows = rows[: limit - stats["selected"]]
                if not rows:
                    continue
                stats["selected"] += len(rows)
                stats[cat] += len(rows)
                if not write:
                    continue
                with engine.connect() as c, catalog_transaction(c, cat):
                    fresh = automatic_bindings(c, cat, ids=[r["id"] for r in rows])
                    current = list(_current(c, fresh, True))
                    if current != rows:
                        raise Stale("来源或词条已变化，请重新检查")
                    _withdraw(c, settings, cat, current)
                stats["requeued"] += len(rows)
    return dict(stats)
