"""Run recall, verify every eligible person, then switch to one immutable result."""

import logging
from concurrent.futures import ThreadPoolExecutor
from itertools import batched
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
        from app.services.recommendation.progress import cursor

        return run_cache.dependencies(
            store, doc, roster, excluded, progress=cursor(store)
        )


def _judge(store, doc, cache, state, deps, verifier, people, *, deadline):
    """One deterministic pass per uncached pair, including people beyond 200."""
    run_id = state["progress"]["run_id"]
    cache.update(state, stage="复核资格与逐项证据", total=len(people))
    keys = {
        i: digest(
            [
                deps["judgment"],
                i,
                p["proof_key"],
                person["profile_version"],
                person["source_key"],
                digest(person.get("evidence_coverage")),
            ]
        )
        for i, p in people.items()
        if (person := p.get("document")) and person.get("active")
    }
    for owner, key in keys.items():
        people[owner]["check_digest"] = key
    reused = cache.load_decisions(keys)
    written, proposals = {}, {}
    invalid = 0
    for index, (owner, entry) in enumerate(people.items(), 1):
        if index == 1 or index % 50 == 0:
            if not cache.active(run_id):
                raise IncompleteSearch("已有更新的计算请求")
            cache.update(state, completed=index - 1, reused=len(reused))
        if owner in reused:
            entry.update(reused[owner])
            continue
        if monotonic() >= deadline:
            entry.update(qualification="invalid", error="unfinished")
            invalid += 1
            continue
        try:
            findings = verifier.verify(entry)
            if entry["qualification"] in PASSED:
                entry["decision"] = decision.decide(doc["execution_plan"], findings)
                if proposed := entry.pop("proposals", None):
                    proposals[owner] = proposed
                if all(v["material"] == "complete" for v in findings.values()):
                    written[keys[owner]] = {
                        k: entry[k]
                        for k in (
                            "qualification",
                            "hard",
                            "profile_version",
                            "evidence_version",
                            "decision",
                        )
                    }
            elif entry["qualification"] == "invalid":
                invalid += 1
        except (
            ValueError,
            TypeError,
            KeyError,
            AttributeError,
            ArithmeticError,
            IndexError,
        ) as exc:
            entry.setdefault("qualification", "invalid")
            entry.pop("decision", None)
            entry["error"] = "failed"
            invalid += 1
            _log.warning("Evidence check failed (%s)", type(exc).__name__)
    if people and invalid == len(people):
        raise IncompleteSearch("本批核实材料不可用，未发布结果")
    cache.update(state, completed=len(people), reused=len(reused))
    warnings = [f"{invalid} 人材料无法校验，未参与排序"] if invalid else []
    missing = sum(
        any(
            f["material"] != "complete"
            for f in (p.get("decision") or {}).get("items", {}).values()
        )
        for p in people.values()
    )
    if missing:
        warnings.append(f"{missing} 人部分来源缺失或截断，仅计已核实的完整条目")
    return written, proposals, warnings


def _submit_facts(engine, offers, actor, run_id):
    if not engine or not offers:
        return
    from app.services.talent.profile.fact_review import propose_many

    def submit(chunk):
        try:
            with engine.begin() as conn:
                propose_many(
                    conn,
                    chunk,
                    actor=actor,
                    run_id=run_id,
                    producer=decision.DECISION_VERSION,
                )
        except (ValueError, KeyError, TypeError):
            # Quarantine a malformed profile without dropping its neighbours.
            if len(chunk) == 1:
                _log.warning("Personal fact proposal has inconsistent input")
                return
            middle = len(chunk) // 2
            submit(chunk[:middle])
            submit(chunk[middle:])
        except Exception as exc:  # noqa: BLE001 - suggestions never affect the published list.
            _log.warning("Personal facts not queued (%s)", type(exc).__name__)

    # Competing jobs acquire overlapping owner locks in the same order.
    for chunk in batched(sorted(offers, key=lambda x: int(x[0]["talent_id"])), 32):
        submit(chunk)


def _reusable(store, previous, deps):
    """A score-only change or removal may keep a verified set, never advance its coverage."""
    if not previous or not previous["complete"]:
        return False
    old = previous["deps"]
    if not set(old["excluded"]).issubset(deps["excluded"]):
        return False
    if old["recall"] == deps["recall"]:
        return True
    if (
        not getattr(store, "fact_engine", None)
        or old.get("query") != deps["query"]
        or not old.get("progress")
        or not deps["progress"]
        or old["progress"]["dataset"] != deps["progress"]["dataset"]
    ):
        return False
    # We missed one or more publications. Recheck the *entire* previous set
    # including reserves. Only a subsequent search may claim the new cursor.
    people = previous["people"]
    current = es_windows._mget(
        store, store.talents, people, fields=["proof_key", "active", "talent_id"]
    )
    return all(
        (row := current.get(str(owner)))
        and row["active"]
        and row["talent_id"] == owner
        and row["proof_key"] == person["proof_key"]
        for owner, person in people.items()
        if owner not in deps["excluded"]
    )


def _still_current(store, doc, deps, people):
    latest = current_deps(store, doc)
    if latest["signature"] == deps["signature"]:
        return True
    # A harmless neighbouring ES release cannot starve a background run.
    # A moving vector boundary, unknown change set or touched member must retry.
    before, after = deps.get("progress"), latest.get("progress")
    fence = getattr(store, "fence", None)
    return bool(
        before
        and after
        and fence
        and fence.previous == deps["roster"]
        and fence.changed
        and not fence.inputs.intersection(people)
        and before.get("dataset") == after.get("dataset")
        and before.get("vector_seq") == after.get("vector_seq")
        and latest["read_version"] == deps["read_version"]
    )


def _compute(store, doc, cache, state, deps, *, force, encode):
    cfg = store.settings
    run_id = state["progress"]["run_id"]
    start = monotonic()
    previous = None if force else cache.current()
    written, offers = {}, []
    if _reusable(store, previous, deps):
        # Preserve the complete assessed set. Removing a match can promote #201.
        batch = previous
        batch["previous_search"] = (
            previous.get("last_searched_at") or previous["generated_at"]
        )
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
        from app.services.talent.search.reread import complete

        verifier = Verifier(doc, header, gates, store.today)
        complete(
            getattr(store, "fact_engine", None),
            (p.get("document") for p in people.values()),
            sections={s for item in verifier.items.values() for s in item["sections"]},
        )
        written, proposals, warnings = _judge(
            store,
            doc,
            cache,
            state,
            deps,
            verifier,
            people,
            deadline=start + cfg.recommendation_batch_seconds,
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
        project_count_version=run_cache.project_count_version(doc),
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
    if not valid_plan(latest) or not _still_current(
        current, latest, deps, batch["people"]
    ):
        raise run_cache.conflict()
    return batch, written, offers


def _permit(store, *, background):
    """Keep one interactive slot available even during a full refresh."""
    seconds = store.settings.recommendation_batch_seconds
    return run_cache.capacity(
        store,
        "",
        range(3) if background else (3, 0, 1, 2),
        wait_seconds=min(5, seconds / 4),
        lease_seconds=seconds + 30,
    )


def run(store, doc, state, deps, *, force, engine=None, encode=None, background=False):
    """Reusable by the foreground verification suite as well as the web worker."""
    from app.exception.errors import BusinessError

    with run_cache.for_store(store, doc) as cache:
        try:
            if not cache.active(state["progress"]["run_id"]):
                return
            with _permit(store, background=background):
                batch, decisions, offers = _compute(
                    store,
                    doc,
                    cache,
                    state,
                    deps,
                    force=force,
                    encode=encode,
                )
            if cache.commit(state, batch, decisions):
                _submit_facts(
                    engine, offers, store.settings.resume_actor, batch["run_id"]
                )
        except IncompleteSearch as exc:
            cache.update(state, status="failed", stage=str(exc))
        except TimeoutError:
            cache.update(
                state, status="failed", stage="推荐计算繁忙或超时，稍后自动重试"
            )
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
                stage="本次计算未完成，请检查检索与核实材料后重试",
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
