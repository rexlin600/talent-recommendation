"""Run recall, verify every eligible person, then switch to one immutable result."""

import logging
from concurrent.futures import FIRST_COMPLETED, ThreadPoolExecutor, wait
from threading import BoundedSemaphore
from time import monotonic

from app.core.search import withdrawals
from app.services.recommendation import (
    decision,
    es_jobs,
    es_windows,
    parallel_search,
    run_cache,
)
from app.services.recommendation.es_store import RecommendationStore
from app.services.recommendation.parallel_funnel import PASSED, aggregate
from app.services.recommendation.parallel_search import IncompleteSearch, snapshot
from app.services.recommendation.parallel_verification import Verifier
from app.services.recommendation.plan import digest, valid_plan

_log = logging.getLogger(__name__)
_RUNNERS = ThreadPoolExecutor(max_workers=4, thread_name_prefix="recommend-run")
_SLOTS = BoundedSemaphore(12)


def current_deps(store, doc):
    with snapshot(store) as (_, roster):
        excluded = es_windows.excluded_ids(store, doc["job_id"]) | withdrawals.blocked(
            store.settings
        )
        return run_cache.dependencies(store, doc, roster, excluded)


def _one(store, doc, entry, verifier, fixed, deadline, generate):
    for attempt in range(2):
        remaining = deadline - monotonic()
        if remaining <= 0:
            raise TimeoutError
        try:
            return decision.decide(
                store.settings,
                doc,
                entry,
                verifier.items,
                fixed,
                verifier.header,
                store.today,
                generate=generate,
                timeout=min(
                    remaining, store.settings.recommendation_decision_timeout_seconds
                ),
            )
        except Exception as exc:
            if attempt:
                _log.warning("Decision response unavailable (%s)", type(exc).__name__)
                raise


def _judge(
    store, doc, cache, state, deps, verifier, people, *, force, deadline, generate=None
):
    cfg = store.settings
    run_id = state["progress"]["run_id"]
    cache.update(state, stage="复核五类硬性条件", total=len(people))
    fixed = {}
    invalid = 0
    for i, entry in people.items():
        try:
            results = verifier.verify(entry)
        except (
            ValueError,
            TypeError,
            KeyError,
            AttributeError,
            ArithmeticError,
            IndexError,
        ):
            entry["qualification"] = "invalid"
            invalid += 1
            continue
        if entry["qualification"] in PASSED:
            fixed[i] = results
    if people and all(e["qualification"] == "invalid" for e in people.values()):
        raise IncompleteSearch("硬条件核实材料不可用，未发布本批结果")
    keys = {
        i: digest(
            [
                deps["judgment"],
                i,
                people[i]["profile_version"],
                people[i]["proof_key"],
                people[i]["evidence_version"],
                digest(people[i]["document"].get("evidence_coverage")),
            ]
        )
        for i in fixed
    }
    reused = {} if force else cache.load_decisions(keys)
    written, proposals = {}, {}
    for owner, previous in reused.items():
        people[owner]["decision"] = previous
    queue = iter(i for i in fixed if i not in reused)
    completed = len(people) - len(fixed) + len(reused)
    cache.update(
        state, stage="逐人核实岗位和计分条件", completed=completed, reused=len(reused)
    )
    pool = ThreadPoolExecutor(
        max_workers=cfg.recommendation_decision_workers,
        thread_name_prefix="recommend-decision",
    )
    pending = {}
    try:
        while monotonic() < deadline:
            if not cache.active(run_id):
                raise IncompleteSearch("已有更新的计算请求")
            while len(pending) < cfg.recommendation_decision_workers:
                owner = next(queue, None)
                if owner is None:
                    break
                task = pool.submit(
                    _one,
                    store,
                    doc,
                    people[owner],
                    verifier,
                    fixed[owner],
                    deadline,
                    generate,
                )
                pending[task] = owner
            if not pending:
                break
            done, _ = wait(
                list(pending),
                timeout=min(2, max(0, deadline - monotonic())),
                return_when=FIRST_COMPLETED,
            )
            if not done:
                continue
            for task in done:
                owner = pending.pop(task)
                try:
                    result, proposed = task.result()
                except Exception as exc:  # noqa: BLE001 - partial success must not mix verdicts from old runs.
                    people[owner]["error"] = (
                        "unfinished" if isinstance(exc, TimeoutError) else "failed"
                    )
                else:
                    people[owner]["decision"] = result
                    written[keys[owner]] = result
                    if proposed:
                        proposals[owner] = proposed
                completed += 1
            cache.update(state, completed=completed)
        for owner in [*pending.values(), *queue]:
            people[owner]["error"] = "unfinished"
    finally:
        pool.shutdown(wait=False, cancel_futures=True)
    if fixed and not any(people[owner].get("decision") for owner in fixed):
        raise IncompleteSearch("本批决策判断均未完成，请稍后刷新")
    warnings = [f"{invalid} 人资格材料无法校验，未参与排序"] if invalid else []
    return written, proposals, warnings


def _submit_facts(engine, offers, actor, run_id):
    if not engine or not offers:
        return
    from app.services.talent.profile.fact_review import propose

    for doc, proposals in offers:
        try:
            with engine.begin() as conn:
                propose(
                    conn,
                    doc,
                    proposals,
                    actor=actor,
                    run_id=run_id,
                    producer=decision.DECISION_VERSION,
                )
        except Exception as exc:  # noqa: BLE001 - these suggestions are never inputs to the batch.
            _log.warning("Personal fact suggestion not queued (%s)", type(exc).__name__)


def _compute(store, doc, cache, state, deps, *, force, generate, encode):
    cfg = store.settings
    run_id = state["progress"]["run_id"]
    start = monotonic()
    previous = cache.current() if not force else None
    written, offers = {}, []
    if (
        previous
        and previous["deps"]["recall"] == deps["recall"]
        and set(previous["deps"]["excluded"]).issubset(deps["excluded"])
    ):
        # Preserve the complete assessed set. Removing a match can promote #501.
        batch = previous
        batch["people"] = {
            i: p for i, p in previous["people"].items() if i not in deps["excluded"]
        }
        batch["reused"] = sum("decision" in p for p in batch["people"].values())
        n = len(batch["people"])
        cache.update(
            state,
            stage="复用已有判断并按当前分值重排",
            completed=n,
            total=n,
            reused=batch["reused"],
        )
    else:
        with snapshot(store) as (pit, roster):
            if roster != deps["roster"]:
                raise run_cache.conflict()
            header, gates, people, queries, coverage = parallel_search.recall(
                store, doc, pit, deps["excluded"], cache.scope, encode=encode
            )
        if withdrawals.blocked(cfg).intersection(people):
            raise run_cache.conflict()
        verifier = Verifier(doc, header, gates, store.today)
        written, proposals, warnings = _judge(
            store,
            doc,
            cache,
            state,
            deps,
            verifier,
            people,
            force=force,
            deadline=start + cfg.recommendation_batch_seconds,
            generate=generate,
        )
        for i, p in people.items():
            person = p.pop("document", None)
            if i in proposals:
                offers.append(
                    (
                        {
                            k: person[k]
                            for k in (
                                "talent_id",
                                "profile_id",
                                "profile_version",
                                "resume_id",
                                "resume_revision",
                            )
                        },
                        proposals[i],
                    )
                )
        if coverage is None:
            warnings.append("材料覆盖统计未完成")
        batch = {
            "people": people,
            "requests": [q.report() for q in queries],
            "coverage": coverage,
            "warnings": warnings,
            "reused": state["progress"]["reused"],
        }
    batch.update(
        run_id=run_id,
        deps=deps,
        elapsed_ms=round(1000 * (monotonic() - start)),
        generated_at=run_cache.now(),
    )
    cache.update(state, stage="全局排序并复核发布版本")
    ranked, funnel = aggregate(batch, doc)
    batch.update(
        ordered=ranked,
        funnel=funnel.model_dump(mode="json", exclude_defaults=True),
        complete=not funnel.partial_reasons,
    )
    current = RecommendationStore(store.client, cfg)
    latest = es_jobs.require_job(current, doc["job_id"])
    if (
        not valid_plan(latest)
        or current_deps(current, latest)["signature"] != deps["signature"]
    ):
        raise run_cache.conflict()
    return batch, written, offers


def run(store, doc, state, deps, *, force, engine=None, generate=None, encode=None):
    """Reusable by the foreground verification suite as well as the web worker."""
    from app.exception.errors import BusinessError

    with run_cache.connect(store.settings, doc["job_id"]) as cache:
        try:
            if not cache.active(state["progress"]["run_id"]):
                return
            batch, decisions, offers = _compute(
                store,
                doc,
                cache,
                state,
                deps,
                force=force,
                generate=generate,
                encode=encode,
            )
            if cache.commit(state, batch, decisions):
                _submit_facts(
                    engine, offers, store.settings.resume_actor, batch["run_id"]
                )
        except IncompleteSearch as exc:
            cache.update(state, status="failed", stage=str(exc))
        except BusinessError as exc:
            cache.update(
                state,
                status="invalid" if exc.status_code == 409 else "failed",
                stage=str(exc),
            )
        except Exception as exc:  # noqa: BLE001 - never log documents or provider payloads.
            last = exc.__traceback__
            while last and last.tb_next:
                last = last.tb_next
            _log.warning(
                "Recommendation calculation failed (%s %s:%d)",
                type(exc).__name__,
                last.tb_frame.f_code.co_name if last else "-",
                last.tb_lineno if last else 0,
            )
            cache.update(
                state,
                status="failed",
                stage="本次计算未完成，请检查检索与判断服务后重试",
            )


def schedule(store, doc, cache, state, deps, *, force):
    if not _SLOTS.acquire(blocking=False):
        cache.update(state, status="failed", stage="推荐计算繁忙，请稍后重试")
        return
    try:
        task = _RUNNERS.submit(
            run,
            store,
            doc,
            {**state, "progress": dict(state["progress"])},
            deps,
            force=force,
            engine=getattr(store, "fact_engine", None),
        )
    except RuntimeError:
        _SLOTS.release()
        cache.update(state, status="failed", stage="推荐计算服务正在重启")
        return
    task.add_done_callback(lambda _: _SLOTS.release())
