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
            "state": item["state"],
            "observation": item["reason"],
        }
        for item in detail["items"]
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


def _excerpts(store, response, people):
    """Resolve only the current page. Never place candidate passages in a receipt."""
    ids = [item.talent_id for item in response.items]
    if not ids:
        return
    docs = es_windows._mget(
        store,
        store.talents,
        ids,
        fields=[*es_windows._VISIBILITY_FIELDS, "source_key", "evidence_passages"],
    )
    for item in response.items:
        person = docs.get(item.talent_id)
        previous = people[int(item.talent_id)]
        if (
            not es_windows._is_current(
                person,
                {"talent_id": item.talent_id, "profile_version": item.profile_version},
                store.today,
            )
            or person.get("source_key") != previous["evidence_version"]
            or person.get("proof_key") != previous["proof_key"]
        ):
            raise run_cache.conflict()
        refs = {p["passage_id"]: p for p in person.get("evidence_passages", ())}
        for verdict in (item.score_breakdown, *item.score_breakdown.items):
            for ref in verdict.evidence_refs:
                if ref.passage_id:
                    p = refs.get(ref.passage_id)
                    if (
                        not p
                        or p["scope_key"] != ref.scope_key
                        or p["revision"] != ref.revision
                    ):
                        raise run_cache.conflict()
                    ref.excerpt = p["text"]


def _page(store, doc, request, cache, batch, deps):
    if (
        not batch
        or batch["deps"]["signature"] != deps["signature"]
        or cache.current_id() != batch["run_id"]
    ):
        raise run_cache.conflict()
    people = batch["people"]
    order = batch["ordered"][:DISPLAY_LIMIT]
    page_no = min(request.page_no, 1 + max(0, len(order) - 1) // request.page_size)
    start = (page_no - 1) * request.page_size
    page = order[start : start + request.page_size]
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
        total=len(order),
        size=request.page_size,
        page_no=page_no,
        page_size=request.page_size,
        has_more=start + len(page) < len(order),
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
        store, doc, response, proof_keys={i: people[i]["proof_key"] for i in page}
    )
    _excerpts(store, response, people)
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
    with run_cache.connect(store.settings, job_id) as cache:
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
    with run_cache.connect(cfg, job_id) as cache:
        deps = _dependencies(store, doc)
        if request.mode == "poll":
            state = cache.status(request.run_id)
            if not state:
                raise run_cache.conflict()
        else:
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
    with run_cache.connect(store.settings, job_id) as cache:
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
