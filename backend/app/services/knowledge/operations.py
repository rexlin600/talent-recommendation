"""Batch orchestration shared by XXL-JOB and the local command line."""

import logging
from collections import Counter, defaultdict
from dataclasses import replace
from datetime import UTC, datetime, timedelta
from itertools import batched
from threading import Lock
from time import monotonic
from weakref import WeakKeyDictionary

import httpx

from app.common.util.database_util import database_lock
from app.common.util.resume_text_util import resume_lookup_key as key
from app.dao.knowledge.automatic_review import receipt_rows, save
from app.dao.knowledge.catalog import current_lexicon_version
from app.exception.errors import BusinessError
from app.services.knowledge.binding import Stale, apply
from app.services.knowledge.judge import BatchIds, prepare
from app.services.knowledge.model_review import adjudicate
from app.services.knowledge.review_context import enrich
from app.services.knowledge.source_roles import role_reader
from app.services.knowledge.term_groups import discover
from app.services.knowledge.vocabulary import (
    CatalogIndex,
    catalog_rows,
    structural_noise,
)

log = logging.getLogger(__name__)
# Cooldowns affect scheduling only. Losing this memory cannot lose work or
# restore already approved terms. No network I/O while holding row locks.
_retry = {}
_drained = WeakKeyDictionary()
_mutex = Lock()


def _cooldown(name):
    with _mutex:
        attempts = _retry.get(name, (0, 0))[0] + 1
        seconds = min(1800, 15 * 2 ** min(attempts, 7))
        _retry[name] = (attempts, monotonic() + seconds)
    return seconds


def _failure_code(exc):
    if isinstance(exc, httpx.HTTPStatusError):
        return "request_http", exc.response.status_code
    if isinstance(exc, httpx.TimeoutException):
        return "request_timeout", None
    if isinstance(exc, httpx.RequestError):
        return "request_transport", None
    return "processing_error", None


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


def _select_batch(available, limit):
    """Reserve one fifth of a full batch for old machine abstentions, within limit."""
    if limit is None or len(available) <= limit:
        return available
    fresh = [t for t in available if t.pending]
    old = [t for t in available if not t.pending]
    reserved = min(len(old), max(1, limit // 5) if limit > 1 else 0)
    batch = fresh[: limit - reserved]
    return batch + old[: limit - len(batch)]


def _review_batch(settings, batch, indexes, roles, *, metrics=None):
    """Batch external inference, then reconstruct one atomic decision per spelling."""
    ids = BatchIds()
    plans, errors, answers = {}, {}, {}
    grouped = defaultdict(list)
    owners = {}
    for n, term in enumerate(batch):
        try:
            plan = prepare(settings, term, indexes[term.catalog], roles, ids)
            plans[n] = plan
            for g in plan.groups:
                grouped[term.catalog].append(g)
                owners[g["group"]] = n
        except Exception as exc:  # noqa: BLE001 - one malformed source cannot block others
            errors[n] = exc

    for cat, groups in grouped.items():
        failed = {}
        try:
            answers.update(
                adjudicate(
                    settings,
                    {"catalog": cat, "groups": groups},
                    expand=lambda i, names: plans[owners[i]].expand(i, names),
                    failures=failed,
                    metrics=metrics,
                )
            )
        except Exception as exc:  # noqa: BLE001 - isolate client setup and catalog failures
            failed = {g["group"]: exc for g in groups}
        for i, exc in failed.items():
            errors[owners[i]] = exc

    for n, term in enumerate(batch):
        if n not in errors:
            try:
                plan = plans[n]
                decision = plan.resolve(
                    {g["group"]: answers[g["group"]] for g in plan.groups}
                )
            except Exception as exc:  # noqa: BLE001 - never release an incomplete spelling
                errors[n] = exc
        if n in errors:
            exc = errors[n]
            code, status = _failure_code(exc)
            log.warning(
                "kb_judge_error term=%s type=%s http_status=%s",
                term.fingerprint[:12],
                type(exc).__name__,
                status,
            )
            yield term, None, (code, status)
        else:
            yield term, decision, None


def _known_decisions(c, settings, waiting, limit):
    """Retry machine abstentions when a previously missing name becomes unique.

    This path cannot call a model, approve a synonym or create a concept.
    Use the normal guard and write path even for an exact name.
    """
    local = settings.model_copy(update={"knowledge_model_review_enabled": False})
    selected = []
    categories = defaultdict(list)
    for term in waiting:
        if not term.pending and not any(r.recheck for r in term.rows):
            categories[term.catalog].append(term)
    for cat, terms in categories.items():
        wanted = {term.word for term in terms}
        found = set()
        for _, name, aliases, _ in catalog_rows(c, cat):
            for label in (name, *aliases):
                if isinstance(label, str) and (word := key(label)) in wanted:
                    found.add(word)
        candidates = [
            t
            for t in terms
            if t.word in found
            or structural_noise(cat, t.word)
            or cat == "industry"
            and any(".part." in row.path for row in t.rows)
        ]
        if not candidates:
            continue
        index = CatalogIndex(c, cat)
        for term in enrich(c, candidates):
            result = prepare(local, term, index).resolve({})
            actions = tuple(
                a for a in result.results if a.verdict.action in {"BIND", "IGNORE"}
            )
            if actions:
                selected.append(replace(result, results=actions))
                if limit and len(selected) >= limit:
                    return selected
    return selected


def review(
    engine,
    s,
    limit=None,
    *,
    catalog=None,
    terms=(),
    include_manual=False,
    shadow=False,
    known_only=False,
    scheduled=False,
):
    if s.knowledge_governance_mode == "off":
        return {"disabled": 1}
    shadow = shadow or s.knowledge_governance_mode == "shadow"
    with database_lock(engine, "kb-judge") as acquired:
        if not acquired:
            return {"busy": 1}
        with engine.connect() as c:
            base = current_lexicon_version(c)
            if (
                scheduled
                and known_only
                and engine in _drained
                and _drained[engine] == base
            ):
                return {"selected": 0}
            inputs = discover(
                c,
                catalog=catalog,
                terms=terms,
                include_manual=include_manual or known_only,
            )
            now = monotonic()

            def identity(t):
                return engine.url.database, t.fingerprint

            available = [
                t for t in inputs if terms or _retry.get(identity(t), (0, 0))[1] <= now
            ]
            if known_only:
                known = _known_decisions(c, s, available, limit)
                batch = [d.term for d in known]
                if (
                    scheduled
                    and not batch
                    and not shadow
                    and len(available) == len(inputs)
                ):
                    _drained[engine] = base
            else:
                batch = enrich(c, _select_batch(available, limit))
                indexes = {
                    cat: CatalogIndex(c, cat)
                    for cat in sorted({t.catalog for t in batch})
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
        if rechecks := sum(all(r.status == "manual" for r in t.rows) for t in batch):
            stats["selected_manual"] = rechecks

        receipts = []

        def record(term, code, *, status=None, cooldown=False):
            at = datetime.now(UTC)
            seconds = _cooldown(identity(term)) if cooldown else 0
            if not shadow:
                receipts.extend(
                    receipt_rows(
                        term,
                        code=code,
                        attempted_at=at,
                        retry_at=at + timedelta(seconds=seconds) if seconds else None,
                        http_status=status,
                    )
                )

        by_category = defaultdict(list)
        results = (
            ((d.term, d, None) for d in known)
            if known_only
            else _review_batch(s, batch, indexes, roles, metrics=stats)
        )
        for term, d, failure in results:
            if failure:
                code, status = failure
                record(term, code, status=status, cooldown=True)
                stats["retry"] += 1
                continue
            if not d.results:
                record(term, "no_decision", cooldown=True)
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
                ready_terms = {d.term.fingerprint for d in ready}
                for d in skill_decisions:
                    if d.term.fingerprint not in ready_terms:
                        record(d.term, "deferred")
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
                        on_conflict=lambda t: record(
                            t, "write_conflict", cooldown=True
                        ),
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
                for d in decisions:
                    record(d.term, "write_conflict", cooldown=True)
                break
        if receipts:
            by_occurrence = {row["request_key"]: row for row in receipts}
            with engine.begin() as c:
                save(c, list(by_occurrence.values()))
        log.info("kb_review_complete %s", dict(stats))
        return dict(stats)


def run(engine, settings, stage, limit):
    if stage == "review":
        from app.services.knowledge.catalog_review import review_next

        result = review(engine, settings, limit)
        remaining = None if limit is None else limit - result.get("selected", 0)
        if result.get("busy") or result.get("disabled"):
            return result
        if settings.knowledge_governance_mode == "live" and (
            remaining is None or remaining > 0
        ):
            reused = review(
                engine, settings, remaining, known_only=True, scheduled=True
            )
            if reused.get("selected"):
                result["rebound"] = reused.get("mapped", 0)
                for key_name in ("selected", "mapped", "ignored", "conflicts", "stale"):
                    if key_name in reused:
                        result[key_name] = result.get(key_name, 0) + reused[key_name]
                if remaining is not None:
                    remaining -= reused["selected"]
        if remaining is None or remaining > 0:
            with database_lock(engine, "kb-catalog-judge") as acquired:
                if acquired:
                    result.update(review_next(engine, settings, limit=remaining))
        return result
    if stage == "refresh":
        from app.services.knowledge.reconcile import process_changes

        return process_changes(engine, settings, limit)
    raise ValueError("Unknown review step")


def sweep(
    engine, settings, *, batch_size=250, limit=None, catalog=None, terms=(), shadow=True
):
    """Visit a fixed set of spellings once, publishing prerequisites before roles."""
    if settings.knowledge_governance_mode == "off":
        return {"disabled": 1}
    with engine.connect() as c:
        initial = discover(c, catalog=catalog, terms=terms)
    by_catalog = defaultdict(list)
    for term in initial[:limit]:
        by_catalog[term.catalog].append(term.label)
    totals = Counter()
    for cat in dict.fromkeys(("skill", "industry", "position", *by_catalog)):
        for chunk in batched(by_catalog.get(cat, ()), batch_size):
            stats = review(
                engine, settings, batch_size, catalog=cat, terms=chunk, shadow=shadow
            )
            totals.update(
                {k: v for k, v in stats.items() if k not in {"available", "shadow"}}
            )
            if stats.get("busy") or stats.get("disabled"):
                break
        if totals["busy"] or totals["disabled"]:
            break
    with engine.connect() as c:
        remaining = discover(c, catalog=catalog, terms=terms)
    return dict(
        totals,
        available=len(initial),
        remaining=len(remaining),
        shadow=int(shadow or settings.knowledge_governance_mode == "shadow"),
    )
