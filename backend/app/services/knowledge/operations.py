"""Batch orchestration shared by XXL-JOB and the local command line."""

import logging
from collections import Counter, defaultdict
from concurrent.futures import ThreadPoolExecutor
from threading import Lock
from time import monotonic

from app.common.util.database_util import database_lock
from app.dao.knowledge.catalog import current_lexicon_version
from app.exception.errors import BusinessError
from app.services.knowledge.binding import Stale, apply
from app.services.knowledge.judge import decide
from app.services.knowledge.source_roles import role_reader
from app.services.knowledge.term_groups import discover
from app.services.knowledge.vocabulary import CatalogIndex

log = logging.getLogger(__name__)
# Cooldowns affect scheduling only. Losing this memory cannot lose work or
# restore already approved terms. No network I/O while holding row locks.
_retry = {}
_mutex = Lock()


def _cooldown(name):
    with _mutex:
        attempts = _retry.get(name, (0, 0))[0] + 1
        _retry[name] = (attempts, monotonic() + min(1800, 15 * 2 ** min(attempts, 7)))


def _stage_creations(decisions):
    """Keep a proposed name and its longer spellings out of the same release.

    Inference uses the starting catalog. A pending form gets another chance to
    bind to the shorter entry after publication. Spelling cannot authorize a
    merge. Hold no lock or persistent record for the postponed form.
    """
    creates = {}
    for decision in decisions:
        if decision.term.catalog != "skill":
            continue
        verdict = decision.results[0].verdict
        if verdict.action == "CREATE":
            creates[decision.term.word] = verdict.kind
    ready = defaultdict(set)
    postponed = set()
    for name in sorted(creates, key=lambda k: (len(k.replace(" ", "")), k)):
        compact = name.replace(" ", "")
        prior = ready[creates[name]]
        if compact in prior or any(
            compact[:i] in prior or compact[-i:] in prior
            for i in range(2, len(compact))
        ):
            postponed.add(name)
        else:
            prior.add(compact)
    return [d for d in decisions if d.term.word not in postponed]


def review(
    engine, s, limit=None, *, catalog=None, terms=(), include_manual=False, shadow=False
):
    if s.knowledge_governance_mode == "off":
        return {"disabled": 1}
    shadow = shadow or s.knowledge_governance_mode == "shadow"
    with database_lock(engine, "kb-judge") as acquired:
        if not acquired:
            return {"busy": 1}
        with engine.connect() as c:
            inputs = discover(
                c, catalog=catalog, terms=terms, include_manual=include_manual
            )
            base = current_lexicon_version(c)
            now = monotonic()

            def identity(t):
                return engine.url.database, t.fingerprint

            batch = [
                t for t in inputs if terms or _retry.get(identity(t), (0, 0))[1] <= now
            ][:limit]
            indexes = {
                cat: CatalogIndex(c, cat) for cat in sorted({t.catalog for t in batch})
            }
            roles = role_reader(
                c,
                s,
                [
                    r.owner
                    for t in batch
                    if t.catalog == "position"
                    for r in t.rows
                    if r.source == "resume"
                ],
            )
        stats = Counter(available=len(inputs), selected=len(batch))

        def process(term):
            for attempt in range(2):
                try:
                    return decide(s, term, indexes[term.catalog], roles)
                except Exception as exc:  # noqa: BLE001 - isolate provider failures by term
                    log.warning(
                        "kb_judge_error term=%s attempt=%d type=%s",
                        term.fingerprint[:12],
                        attempt + 1,
                        type(exc).__name__,
                    )
            _cooldown(identity(term))
            return None

        by_category = defaultdict(list)
        with ThreadPoolExecutor(max_workers=s.knowledge_review_concurrency) as pool:
            for d in pool.map(process, batch):
                if d is None:
                    stats["retry"] += 1
                    continue
                if not d.results:
                    _cooldown(identity(d.term))
                    stats["unavailable"] += 1
                    continue
                _retry.pop(identity(d.term), None)
                by_category[d.term.catalog].append(d)
                for a in d.results:
                    stats["proposed_" + a.verdict.action.lower()] += 1
                    log.info(
                        "kb_result term=%s catalog=%s method=%s action=%s rows=%d",
                        d.term.fingerprint[:12],
                        d.term.catalog,
                        a.method,
                        a.verdict.action,
                        len(a.rows),
                    )
        if skill_decisions := by_category.get("skill"):
            ready = _stage_creations(skill_decisions)
            if len(ready) != len(skill_decisions):
                stats["recheck_after_release"] = len(skill_decisions) - len(ready)
                by_category["skill"] = ready
        if shadow:
            return dict(stats, shadow=1)
        for cat, decisions in by_category.items():
            try:
                with engine.connect() as c:
                    outcome = apply(
                        c,
                        s,
                        cat,
                        decisions,
                        base,
                        on_conflict=lambda t: _cooldown(identity(t)),
                    )
                if version := outcome.pop("lexicon_version", None):
                    stats["catalogs_changed"] += 1
                    base = version
                stats.update(outcome)
            except (Stale, BusinessError) as exc:
                log.warning(
                    "kb_batch_changed catalog=%s type=%s", cat, type(exc).__name__
                )
                stats["stale"] += len(decisions)
                break
        log.info("kb_review_complete %s", dict(stats))
        return dict(stats)


def run(engine, settings, stage, limit):
    if stage == "review":
        from app.services.knowledge.catalog_review import review_next

        result = review(engine, settings, limit)
        if not result.get("busy") and (
            limit is None or result.get("selected", 0) < limit
        ):
            with database_lock(engine, "kb-catalog-judge") as acquired:
                if acquired:
                    result.update(review_next(engine, settings))
        return result
    if stage == "refresh":
        from app.services.knowledge.reconcile import process_changes

        return process_changes(engine, settings, limit)
    raise ValueError("Unknown review step")
