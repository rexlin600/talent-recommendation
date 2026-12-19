"""Select and poll a run separately from issuing a page-scoped feedback receipt."""

from app.core.recommendation_access import permitted, require_rollout
from app.core.search import withdrawals
from app.schemas.recommendation.selection import RecommendationSelection
from app.schemas.recommendation.workspace import (
    LiveRecommendationPage,
    RecommendationCandidate,
)
from app.services.recommendation import es_jobs, es_windows, parallel_engine, run_cache
from app.services.recommendation.parallel_funnel import DISPLAY_LIMIT, score_detail
from app.services.recommendation.parallel_search import IncompleteSearch
from app.services.recommendation.plan import ROUTES, valid_plan


def _candidate(doc, owner, position, entry):
    verdict = entry["decision"]
    detail = score_detail(doc["score_policy"], verdict, entry["qualification"])
    soft = [
        {
            "requirement_id": item["requirement_id"],
            "requirement": item["label"],
            "tier": item["tier"],
            "required": False,
            "use_rank": True,
            "use": "ranking",
            "state": "unknown" if item["state"] == "conflict" else item["state"],
            "observation": item["reason"],
        }
        for item in detail["items"]
        if item["tier"] != "core"
    ]
    return RecommendationCandidate(
        talent_id=str(owner),
        position=position,
        profile_version=entry["profile_version"],
        match_id="1",
        recall_channels=[r for r in ROUTES if r in entry["ranks"]],
        route_hits=[
            {**h, "route_rank": entry["ranks"][h["route_id"]]} for h in entry["hits"]
        ],
        score=detail["total"],
        score_breakdown=detail,
        reason=verdict["reason"],
        requirements=[*entry["hard"], *soft],
    )


def _page(store, doc, request, cache, batch, deps):
    if (
        not batch
        or batch["deps"]["signature"] != deps["signature"]
        or cache.current_id() != batch["run_id"]
    ):
        raise run_cache.conflict()
    people = batch["people"]
    order = batch["ordered"][:DISPLAY_LIMIT]
    paged = batch.get("page_start") is not None
    total = batch["count"] if paged else len(order)
    page_no = min(request.page_no, 1 + max(0, total - 1) // request.page_size)
    start = (page_no - 1) * request.page_size
    page = order if paged else order[start : start + request.page_size]
    response = LiveRecommendationPage(
        id="1",
        run_id=batch["run_id"],
        job_id=str(doc["job_id"]),
        title=doc["title"],
        generated_at=batch["generated_at"],
        complete=batch["complete"],
        policy_version=doc["policy_version"],
        score_policy=doc["score_policy"],
        items=[_candidate(doc, i, n, people[i]) for n, i in enumerate(page, start + 1)],
        total=total,
        content_rev=batch.get("content_rev"),
        size=request.page_size,
        page_no=page_no,
        page_size=request.page_size,
        has_more=start + len(page) < total,
        scan_complete=batch["complete"],
        can_refill=False,
        facet_version=doc.get("facet_version"),
        lexicon_version=doc.get("lexicon_version"),
        has_effective_criteria=True,
        has_qualification_rules=any(
            c["use_gate"] for c in doc["execution_plan"]["condition_routes"]
        ),
        criteria=doc.get("criteria"),
        funnel=batch["funnel"],
    )
    es_windows.save_window(
        store,
        doc,
        response,
        proof_keys={i: people[i]["proof_key"] for i in page},
        evidence_versions={i: people[i]["evidence_version"] for i in page},
    )
    if cache.current_id() != batch["run_id"] or withdrawals.blocked(
        store.settings
    ).intersection(people):
        raise run_cache.conflict()
    return response


def _dependencies(store, doc):
    try:
        return parallel_engine.current_deps(store, doc)
    except IncompleteSearch as exc:
        raise run_cache.unavailable() from exc


def live(store, job_id, request):
    require_rollout(store.settings, job_id)
    doc = es_jobs.require_job(store, job_id)
    if not valid_plan(doc):
        raise run_cache.conflict()
    with run_cache.for_store(store, doc) as cache:
        if getattr(store, "fact_engine", None):
            row = cache.usable(_excluded(store, job_id))
            if not row or row["request_key"] != request.run_id:
                raise run_cache.conflict()
            return _visible_page(store, doc, request, cache, row)
        if request.run_id != cache.current_id():
            raise run_cache.conflict()
        return _page(
            store,
            doc,
            request,
            cache,
            cache.batch(request.run_id),
            _dependencies(store, doc),
        )


def review_candidates(store, job_id, request):
    require_rollout(store.settings, job_id)
    doc = es_jobs.require_job(store, job_id)
    if not valid_plan(doc) or not getattr(store, "fact_engine", None):
        raise run_cache.conflict()
    with run_cache.for_store(store, doc) as cache:
        row = cache.usable(_excluded(store, job_id))
        if not row or row["request_key"] != request.run_id:
            raise run_cache.conflict()
        batch = cache.batch(request.run_id, request=request, row=row, review=True)
        if not batch:
            raise run_cache.conflict()
        overall = batch["funnel"]["overall"]
        total = overall.get("missing_core", 0) + overall.get("incomplete", 0)
        people = batch["people"]
        cards = [_candidate(doc, k, n, p) for n, (k, p) in enumerate(people.items(), 1)]
        es_windows.validate_review(store, doc, cards, people)
        if cache.current_id() != request.run_id or withdrawals.blocked(
            store.settings
        ).intersection(people):
            raise run_cache.conflict()
        results = []
        for card in cards:
            groups = people[int(card.talent_id)]["decision"]["open_groups"]
            results.append(
                {
                    "talent_id": card.talent_id,
                    "display_name": card.display_name,
                    "status": card.score_breakdown.status,
                    "reason": card.reason,
                    "items": [
                        item
                        for item in card.score_breakdown.items
                        if item.tier == "core" and str(item.key_group) in groups
                    ],
                }
            )
        return results, total


def _excluded(store, job_id):
    return es_windows.excluded_ids(store, job_id) | withdrawals.blocked(store.settings)


def _visible_page(store, doc, request, cache, row):
    batch = cache.batch(row["request_key"], request=request, row=row)
    if not batch:
        raise run_cache.conflict()
    return _page(store, doc, request, cache, batch, batch["deps"])


def _select_window(store, doc, request, cache, context):
    poll = request.mode == "poll"
    if poll:
        state = cache.status(request.run_id)
        if not state:
            raise run_cache.conflict()
        if state["progress"]["status"] == "running":
            return RecommendationSelection(**context, calculation=state["progress"])
    current = cache.usable(_excluded(store, doc["job_id"]))
    force = request.mode == "recompute"
    if not poll:
        if current and not force:
            state = current["progress"]["state"]
        else:
            deps = _dependencies(store, doc)
            state, claimed = cache.claim(deps, request.request_id if force else None)
            if claimed:
                parallel_engine.schedule(store, doc, cache, state, deps, force=force)
    if current:
        context["page"] = _visible_page(store, doc, request, cache, current)
    return RecommendationSelection(**context, calculation=state["progress"])


def select(store, doc, project, request):
    cfg = store.settings
    job_id = doc["job_id"]
    require_rollout(cfg, job_id)
    version = doc.get("policy_version")
    context = {
        "project": project,
        "portrait_token": doc.get("portrait_token"),
        "page": None,
        "policy_version": version,
        "policy_state": doc.get("policy_state"),
        "pending_reason": (doc.get("score_policy") or {}).get("pending_reason"),
        "can_review_facts": permitted(cfg.resume_actor, cfg.talent_fact_review_actors),
    }
    if not doc["ready"]:
        return RecommendationSelection(**context)
    if (
        request.expected_portrait_token
        and request.expected_portrait_token != doc.get("portrait_token")
        or request.expected_policy_version is not None
        and request.expected_policy_version != version
    ):
        return RecommendationSelection(**context, sync_pending=True)
    if doc.get("policy_state") in {"migration", "pending"}:
        return RecommendationSelection(**context)
    if not valid_plan(doc):
        return RecommendationSelection(**context, sync_pending=True)
    with run_cache.for_store(store, doc) as cache:
        if getattr(store, "fact_engine", None):
            return _select_window(store, doc, request, cache, context)
        if request.mode == "poll":
            state = cache.status(request.run_id)
            if not state:
                raise run_cache.conflict()
            if state["progress"]["status"] == "running":
                # A progress-only poll returns no people. The indexed job
                # checks above still run, and publishing/reading a finished
                # page must pass the full dependencies and visibility checks.
                return RecommendationSelection(**context, calculation=state["progress"])
        deps = _dependencies(store, doc)
        if request.mode != "poll":
            force = request.mode == "recompute"
            state, claimed = cache.claim(deps, request.request_id if force else None)
            if claimed:
                parallel_engine.schedule(store, doc, cache, state, deps, force=force)
        progress = state["progress"]
        if state["signature"] != deps["signature"]:
            progress = {
                **progress,
                "status": "invalid",
                "stage": "检索依据或评分策略已改变，请重新选岗",
            }
        current = cache.current_id()
        if (
            progress["status"] in ("completed", "partial")
            and current != progress["run_id"]
        ):
            progress = {
                **progress,
                "status": "invalid",
                "stage": "结果已被更新批次替换",
            }
        if (
            progress["status"] != "invalid"
            and current
            and not (request.mode == "poll" and progress["status"] == "running")
        ):
            batch = cache.batch(current)
            if batch and batch["deps"]["signature"] == deps["signature"]:
                context["page"] = _page(store, doc, request, cache, batch, deps)
        return RecommendationSelection(**context, calculation=progress)


def validate_feedback(store, window, actor):
    """Idempotency receipts have already been checked by the caller."""
    snap = window["snapshot"]
    if not (run_id := snap.get("run_id")):
        return
    job_id = window["job_id"]
    require_rollout(store.settings, job_id)
    doc = es_jobs.require_job(store, job_id)
    with run_cache.for_store(store, doc) as cache:
        if getattr(store, "fact_engine", None):
            row = cache.usable(_excluded(store, job_id))
            if (
                not row
                or row["request_key"] != run_id
                or actor != window["created_by"]
                or not valid_plan(doc)
            ):
                raise run_cache.conflict()
            return
        if (
            window["created_by"] != actor
            or not cache.active(run_id)
            or run_id != cache.current_id()
            or not (batch := cache.batch(run_id))
        ):
            raise run_cache.conflict()
        doc = es_jobs.require_job(store, job_id)
        if (
            not valid_plan(doc)
            or batch["deps"]["signature"] != _dependencies(store, doc)["signature"]
        ):
            raise run_cache.conflict()
