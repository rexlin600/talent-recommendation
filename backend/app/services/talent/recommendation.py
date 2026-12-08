"""Find eligible candidates, publish a window, and refill vacancies from its base pool."""

from collections import defaultdict
from concurrent.futures import ThreadPoolExecutor

from sqlalchemy import func, select, update
from sqlalchemy.dialects.mysql import insert

from app.common.enums.recommendation_enums import (
    RecommendationDecision,
    RecommendationStatus,
)
from app.common.enums.talent_enums import ProfileState
from app.common.facets import FACET_VERSION
from app.common.util.database_util import actor_fields, database_now, inserted
from app.dao.portrait_jobs import (
    current_portrait_token,
    lock_current_job,
    read_current_fact,
    read_job_requirements,
)
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.models.recommendation import (
    recommend_window,
    recommend_window_item,
    talent_job_match,
    talent_job_match_item,
)
from app.models.system import sys_talent_search_refresh
from app.models.talent import talent
from app.schemas.job_portrait import PORTRAIT_KIND_DIMENSIONS, canonical_portrait_tier
from app.schemas.recommendation import (
    RecommendationCandidate,
    RecommendationExclusion,
    RecommendationReview,
    RecommendationWindow,
)
from app.services.concepts import (
    concept_labels,
    condition_reference,
    current_lexicon_version,
    requirement_expansions,
)
from app.services.job.portrait_rules import comparable_problem
from app.services.talent.job_fit import (
    catalog_criteria,
    compare_criteria,
    published_work_evidence,
    unrestricted_requirement,
)
from app.services.talent.opportunity import assess_opportunities
from app.services.talent.profile import read_current_profile
from app.services.talent.profile_facet_projection import read_published_match_facts
from app.services.talent.profile_visibility import current_publications
from app.services.talent.recommendation_feedback import feedback_by_item
from app.services.talent.search_projection import candidate_rows, lexical_candidates
from app.services.talent.vector_recall import vector_candidates

MODEL_VERSION = "facet-match-v1"
_BATCH_SIZE = 120
_CANDIDATE_CATALOGS = {
    "skill": "skill",
    "tool": "skill",
    "method": "skill",
    "language": "language",
    "certificate": "certificate",
    "industry": "industry",
    "role": "position",
    "function": "function",
    "experience": "skill",
    "project": "experience",
    "business_domain": "industry",
    "client_sector": "industry",
    "major": "major",
}
_RECALL_TEXT_KINDS = {
    *_CANDIDATE_CATALOGS,
    "company",
    "responsibility_scope",
    "achievement",
}
_RECALL_TIER_ORDER = {"hard": 0, "preferred": 1, "tag": 2}


def _searchable_terms(requirements):
    for row in requirements:
        if not row.get("enabled", True) or not row.get("use_recall", True):
            continue
        tier = canonical_portrait_tier(row["tier"])
        if tier == "hard" and row.get("basis") == "inferred":
            tier = "tag"
        rule = row.get("rule")
        terms = rule["terms"] if rule else (row,)
        for term in terms:
            if (
                term["kind"] in _RECALL_TEXT_KINDS
                and not unrestricted_requirement(term["label"])
                and not comparable_problem(term | {"rule": None})
            ):
                yield term | {
                    "dimension": PORTRAIT_KIND_DIMENSIONS[term["kind"]],
                    "priority": row.get("priority", 2),
                    "tier": tier,
                }


def _search_input(requirements, expansions=None, expanded_names=None):
    terms_and_refs = sorted(
        _searchable_terms(requirements),
        key=lambda row: (
            _RECALL_TIER_ORDER[row["tier"]],
            -row["priority"],
        ),
    )
    terms = list(dict.fromkeys(row["label"] for row in terms_and_refs))[:80]
    # Vector recall has a small query budget. Give different dimensions the
    # first slots so ten similar skill phrases do not crowd out other evidence.
    distinct_dimensions = {}
    for row in terms_and_refs:
        distinct_dimensions.setdefault(row["dimension"], row["label"])
    vector_terms = list(dict.fromkeys([*distinct_dimensions.values(), *terms]))
    concepts = {
        f"{catalog}:{code}"
        for row in terms_and_refs
        if (catalog := _CANDIDATE_CATALOGS.get(row["kind"]))
        if (code := row.get("concept_code") or row.get("certificate_id"))
    }
    for row in terms_and_refs:
        reference = condition_reference(row)
        facet = row.get("facet_code")
        if reference and facet:
            concepts.discard(f"{reference[0]}:{reference[1]}")
            concepts.add(f"{facet}|{reference[0]}:{reference[1]}")
            for catalog, code, _, _ in (expansions or {}).get(reference, ()):
                if catalog == reference[0]:
                    concepts.add(f"{facet}|{catalog}:{code}")
                    if name := (expanded_names or {}).get((catalog, code)):
                        vector_terms.append(name)
    return terms, concepts, list(dict.fromkeys(vector_terms))


def _verified_recall(connection, lanes, today, upper):
    owners = {
        hit["talent_id"] for hits in lanes for hit in hits if hit["talent_id"] <= upper
    }
    if not owners:
        return []
    queue = sys_talent_search_refresh.c
    latest = {
        row["talent_id"]: row
        for row in connection.execute(
            select(
                queue.talent_id,
                queue.generation,
                queue.applied_generation,
                queue.vector_applied_generation,
            ).where(queue.talent_id.in_(owners))
        ).mappings()
    }
    rows = {row["id"]: row for row in candidate_rows(connection, today, owners=owners)}
    fusion = {}
    for hits in lanes:
        counted = set()
        for rank, hit in enumerate(hits, 1):
            owner = hit["talent_id"]
            row = rows.get(owner)
            freshness = latest.get(owner)
            channel = (
                "vector_applied_generation"
                if hit.get("channel") == "vector"
                else "applied_generation"
            )
            if (
                owner in counted
                or row is None
                or freshness is None
                or freshness["generation"] != hit["generation"]
                or freshness[channel] != hit["generation"]
                or row["profile_version"] != hit["profile_version"]
            ):
                continue
            counted.add(owner)
            fusion[owner] = fusion.get(owner, 0) + 1 / (20 + rank)
    ordered = sorted(fusion, key=lambda owner: (-fusion[owner], owner))[:80]
    return [rows[owner] for owner in sorted(ordered)]


def _ranking_hits(results):
    ranked = [
        item
        for item in results
        if not item.required
        and item.tier in {"preferred", "tag"}
        and item.use not in {"opportunity", "review"}
        and item.use_rank is not False
    ]
    incomplete_groups = {
        (item.tier, item.experience_group)
        for item in ranked
        if item.experience_group and (item.state != "supported" or not item.evidence)
    }
    verified = [
        item
        for item in ranked
        if item.state == "supported"
        and item.evidence
        and (item.tier, item.experience_group) not in incomplete_groups
    ]
    group_priorities = {}
    hits = {"preferred": [0, 0, 0], "tag": [0, 0, 0]}
    for item in verified:
        if item.experience_group:
            key = item.tier, item.experience_group
            group_priorities[key] = max(group_priorities.get(key, 0), item.priority)
        else:
            hits[item.tier][3 - item.priority] += 1
    for (tier, _), priority in group_priorities.items():
        hits[tier][3 - priority] += 1
    return verified, hits["preferred"], hits["tag"]


def _fit_intent(portrait, header, today):
    summary = assess_opportunities(portrait, header, None, today)
    return summary.status, summary.fields, summary.source


def _save_match(connection, window, row, results, opportunity, today, actor):
    table = talent_job_match
    verified, preferred_hits, tag_hits = _ranking_hits(results)
    intent, fields, intent_source = (
        opportunity.status,
        opportunity.fields,
        opportunity.source,
    )
    detail = {
        "requirements": [
            item.model_dump(mode="json", by_alias=True) for item in results
        ],
        "intent_status": intent,
        "preferred_hits": preferred_hits,
        "tag_hits": tag_hits,
        "intent_fields": fields,
        "intent_source": intent_source.model_dump(
            mode="json", by_alias=True, exclude={"snippet"}
        )
        if intent_source
        else None,
    }
    score = min(99, 2 * sum(preferred_hits))
    statement = insert(table).values(
        job_id=window["job_id"],
        job_facts_token=window["job_facts_token"],
        job_portrait_token=window["job_portrait_token"],
        talent_id=row["id"],
        profile_version=row["profile_version"],
        model_version=window["model_version"],
        facet_version=window["facet_version"],
        lexicon_version=window["lexicon_version"],
        assessed_on=today,
        score=score,
        reason_summary=(
            "；".join(item.observation for item in verified)[:1000]
            or (
                "已通过必备条件核验"
                if any(item.required for item in results)
                else "岗位未设置必备筛选条件"
            )
        ),
        score_detail=detail,
        **actor_fields(actor),
    )
    connection.execute(statement.on_duplicate_key_update(id=table.c.id))
    return connection.scalar(
        select(table.c.id).where(
            table.c.job_id == window["job_id"],
            table.c.talent_id == row["id"],
            table.c.job_facts_token == window["job_facts_token"],
            table.c.job_portrait_token == window["job_portrait_token"],
            table.c.profile_version == row["profile_version"],
            table.c.model_version == window["model_version"],
            table.c.facet_version == window["facet_version"],
            table.c.lexicon_version == window["lexicon_version"],
            table.c.assessed_on == today,
            table.c.is_deleted == 0,
        )
    )


def _evaluate(connection, window, rows, header, criteria, today, actor, requirements):
    item = recommend_window_item.c
    seen = set(
        connection.scalars(
            select(item.talent_id).where(
                item.window_id == window["id"],
                item.talent_id.in_([row["id"] for row in rows]),
            )
        )
    )
    publications = current_publications(connection, rows, for_directory=True)
    for row in rows:
        owner = row["id"]
        if owner in seen or owner not in publications:
            continue
        needs_duration = any(rule.needs_duration for rule in criteria)
        snapshot = read_published_match_facts(
            connection,
            row["profile_id"],
            row["profile_version"],
            include_work_evidence=needs_duration,
        )
        if snapshot is not None:
            portrait, months, proof = (
                snapshot,
                snapshot.total_work_months,
                snapshot.work_evidence,
            )
        else:
            if publications[owner]["facet_version"]:
                continue
            portrait = read_current_profile(connection, owner)
            if (
                portrait.state != ProfileState.AVAILABLE
                or portrait.profile_version != row["profile_version"]
            ):
                continue
            months = row["total_work_months"]
            proof = (
                published_work_evidence(
                    connection, row["profile_id"], row["profile_version"]
                )
                if months is not None and needs_duration
                else []
            )
        results = compare_criteria(
            portrait, criteria, months, today, strict=True, work_evidence=proof
        )
        opportunity = assess_opportunities(portrait, header, requirements, today)
        hard = {result.state for result in results if result.required}
        results.extend(opportunity.results)
        match_id = None
        if "gap" in hard:
            decision = RecommendationDecision.EXCLUDED
        elif hard & {"partial", "unknown"}:
            decision = RecommendationDecision.UNKNOWN
        else:
            decision = RecommendationDecision.ELIGIBLE
            match_id = _save_match(
                connection,
                window,
                row,
                results,
                opportunity,
                today,
                actor,
            )
        window_item_id = inserted(
            connection,
            recommend_window_item,
            window_id=window["id"],
            talent_id=owner,
            match_id=match_id,
            profile_version=row["profile_version"],
            decision=decision,
        )
        details = [
            {
                "window_item_id": window_item_id,
                "requirement_id": int(result.requirement_id),
                "facet_code": result.facet_code,
                "verdict": result.state,
                "qualification": int(result.required),
                "label": result.requirement[:192],
                "result": result.model_dump(mode="json", by_alias=True),
            }
            for result in results
            if result.requirement_id
        ]
        if details:
            connection.execute(talent_job_match_item.insert(), details)


def _live_matches(connection, window, now):
    i, m = recommend_window_item.c, talent_job_match.c
    rows = (
        connection.execute(
            select(
                i.id.label("item_id"),
                i.position,
                m.id.label("match_id"),
                m.talent_id,
                m.profile_version,
                m.score,
                m.reason_summary,
                m.score_detail,
            )
            .select_from(
                recommend_window_item.join(talent_job_match, i.match_id == m.id)
            )
            .where(
                i.window_id == window["id"],
                i.decision == RecommendationDecision.ELIGIBLE,
                m.is_deleted == 0,
                m.status != RecommendationStatus.EXPIRED,
            )
        )
        .mappings()
        .all()
    )
    candidates = candidate_rows(
        connection, now.date(), owners=tuple(row["talent_id"] for row in rows)
    )
    publications = current_publications(connection, candidates, for_directory=True)
    visible = [
        row
        for row in rows
        if (live := publications.get(row["talent_id"]))
        and live["profile_version"] == row["profile_version"]
    ]
    return sorted(visible, key=_match_order)


def _match_order(row):
    detail = row["score_detail"] or {}
    intent = {"aligned": 0, "unknown": 1, "different": 2}.get(
        detail.get("intent_status"), 1
    )
    preferred = detail.get("preferred_hits", detail.get("priority_hits", (0, 0, 0)))
    return (
        -sum(preferred),
        tuple(-count for count in preferred),
        intent,
        tuple(-count for count in detail.get("tag_hits", (0, 0, 0))),
        row["talent_id"],
    )


def _publish(connection, window, matches, now):
    i, m = recommend_window_item.c, talent_job_match.c
    position = (
        connection.scalar(
            select(func.max(i.position)).where(i.window_id == window["id"])
        )
        or 0
    )
    vacancies = window["window_size"] - sum(
        row["position"] is not None for row in matches
    )
    if vacancies <= 0:
        return
    pending = [row for row in matches if row["position"] is None]
    locked = {
        row["id"]: row["profile_version"]
        for row in candidate_rows(
            connection,
            now.date(),
            owners=tuple(row["talent_id"] for row in pending),
            lock=True,
        )
    }
    valid = [
        row for row in pending if locked.get(row["talent_id"]) == row["profile_version"]
    ]
    for row in valid[:vacancies]:
        position += 1
        connection.execute(
            update(recommend_window_item)
            .where(i.id == row["item_id"])
            .values(position=position)
        )
        connection.execute(
            update(talent_job_match)
            .where(
                m.id == row["match_id"],
                m.first_recommended_at.is_(None),
            )
            .values(first_recommended_at=now)
        )


def _read_window(connection, window_id, *, lock=False):
    statement = select(recommend_window).where(
        recommend_window.c.id == window_id,
        recommend_window.c.is_deleted == 0,
    )
    row = (
        connection.execute(statement.with_for_update() if lock else statement)
        .mappings()
        .first()
    )
    if row is None:
        raise BusinessError(ErrorCode.NOT_FOUND, "推荐窗口不存在")
    return row


def _advance(connection, window, header, criteria, now, actor, requirements, lanes=()):
    today = now.date()
    if lanes:
        _evaluate(
            connection,
            window,
            _verified_recall(connection, lanes, today, window["upper_talent_id"]),
            header,
            criteria,
            today,
            actor,
            requirements,
        )
    cursor = window["after_talent_id"]
    scanned = window["scan_complete"]
    matches = _live_matches(connection, window, now)
    if not scanned and (cursor == 0 or len(matches) < window["window_size"]):
        rows = candidate_rows(
            connection,
            today,
            after=cursor,
            upper=window["upper_talent_id"],
            limit=_BATCH_SIZE,
        )
        _evaluate(
            connection, window, rows, header, criteria, today, actor, requirements
        )
        scanned = len(rows) < _BATCH_SIZE
        if rows:
            cursor = rows[-1]["id"]
        matches = _live_matches(connection, window, now)
    _publish(connection, window, matches, now)
    i = recommend_window_item.c
    counts = dict(
        connection.execute(
            select(i.decision, func.count())
            .where(
                i.window_id == window["id"],
                i.decision.in_(
                    (RecommendationDecision.UNKNOWN, RecommendationDecision.EXCLUDED)
                ),
            )
            .group_by(i.decision)
        ).all()
    )
    connection.execute(
        update(recommend_window)
        .where(recommend_window.c.id == window["id"])
        .values(
            after_talent_id=cursor,
            scan_complete=int(scanned),
            unknown_count=counts.get(RecommendationDecision.UNKNOWN, 0),
            excluded_count=counts.get(RecommendationDecision.EXCLUDED, 0),
        )
    )


def _window_item_details(connection, identifiers):
    if not identifiers:
        return {}
    match = talent_job_match_item.c
    grouped = defaultdict(list)
    for row_id, detail in connection.execute(
        select(match.window_item_id, match.result)
        .where(match.window_item_id.in_(identifiers))
        .order_by(match.qualification.desc(), match.id)
    ):
        grouped[row_id].append(detail)
    return grouped


def _window_review(connection, window, now):
    item, match = recommend_window_item.c, talent_job_match_item.c
    pending = connection.execute(
        select(item.id, item.talent_id, item.profile_version)
        .where(
            item.window_id == window["id"],
            item.decision == RecommendationDecision.UNKNOWN,
            item.profile_version.is_not(None),
        )
        .order_by(item.id)
        .limit(window["window_size"])
    ).all()
    live = (
        current_publications(
            connection,
            candidate_rows(
                connection, now.date(), owners=tuple(row.talent_id for row in pending)
            ),
            for_directory=True,
        )
        if pending
        else {}
    )
    pending = [
        row
        for row in pending
        if live.get(row.talent_id, {}).get("profile_version") == row.profile_version
    ]
    item_ids = [row.id for row in pending]
    by_item = _window_item_details(connection, item_ids)
    feedback = feedback_by_item(connection, item_ids)
    exclusions = connection.execute(
        select(match.requirement_id, func.min(match.label), func.count())
        .join(recommend_window_item, item.id == match.window_item_id)
        .where(
            item.window_id == window["id"],
            item.decision == RecommendationDecision.EXCLUDED,
            match.qualification == 1,
            match.verdict == "gap",
        )
        .group_by(match.requirement_id)
        .order_by(func.count().desc(), match.requirement_id)
    )
    return (
        [
            RecommendationReview(
                talent_id=str(row.talent_id),
                profile_version=row.profile_version,
                requirements=by_item.get(row.id, []),
                feedback=feedback.get(row.id, []),
            )
            for row in pending
        ],
        [
            RecommendationExclusion(
                requirement_id=str(requirement_id), label=label, count=count
            )
            for requirement_id, label, count in exclusions
        ],
    )


def _response(connection, window, header, now, *, archived=False):
    matches = _live_matches(connection, window, now)
    visible = sorted(
        (row for row in matches if row["position"] is not None),
        key=lambda row: row["position"],
    )
    pending, exclusions = _window_review(connection, window, now)
    item_ids = [row["item_id"] for row in visible]
    details = _window_item_details(connection, item_ids)
    feedback = feedback_by_item(connection, item_ids)
    return RecommendationWindow(
        id=str(window["id"]),
        job_id=str(window["job_id"]),
        title=header["title"],
        size=window["window_size"],
        unknown_count=window["unknown_count"],
        excluded_count=window["excluded_count"],
        has_more=not archived
        and (not window["scan_complete"] or len(matches) > len(visible)),
        pending=pending,
        exclusion_reasons=exclusions,
        facet_version=window["facet_version"],
        lexicon_version=window["lexicon_version"],
        archived=archived,
        items=[
            RecommendationCandidate(
                match_id=str(row["match_id"]),
                talent_id=str(row["talent_id"]),
                position=row["position"],
                profile_version=row["profile_version"],
                score=row["score"],
                reason=row["reason_summary"],
                requirements=details.get(row["item_id"])
                or [
                    item | {"tier": canonical_portrait_tier(item["tier"])}
                    if item.get("tier")
                    else item
                    for item in (row["score_detail"] or {}).get("requirements", [])
                ],
                intent_status=(row["score_detail"] or {}).get(
                    "intent_status", "unknown"
                ),
                intent_fields=(row["score_detail"] or {}).get("intent_fields", []),
                feedback=feedback.get(row["item_id"], []),
            )
            for row in visible
        ],
    )


def _recall_lanes(settings, requirements, expansions=None, expanded_names=None):
    terms, concepts, vector_terms = _search_input(
        requirements, expansions, expanded_names
    )
    boosts = {}
    for row in _searchable_terms(requirements):
        label = row["label"]
        boosts[label] = max(boosts.get(label, 0), row["priority"])
    if terms and settings.recommendation_vector_enabled:
        with ThreadPoolExecutor(max_workers=2) as workers:
            lexical = workers.submit(
                lexical_candidates, settings, terms, concepts, priorities=boosts
            )
            semantic = workers.submit(vector_candidates, settings, vector_terms)
            return lexical.result(), semantic.result()
    if terms or concepts:
        return (lexical_candidates(settings, terms, concepts, priorities=boosts),)
    return ()


def _build_window(
    connection,
    header,
    requirements,
    size,
    actor,
    lanes,
    *,
    previous_id=None,
    expansions=None,
):
    upper = connection.scalar(select(func.max(talent.c.id))) or 0
    now = database_now(connection)
    window_id = inserted(
        connection,
        recommend_window,
        job_id=header["job_id"],
        job_title=header.get("title"),
        job_facts_token=header["facts_token"],
        job_portrait_token=header["portrait_token"],
        model_version=MODEL_VERSION,
        facet_version=header.get("facet_version") or FACET_VERSION,
        lexicon_version=header["comparison_lexicon_version"],
        assessed_on=now.date(),
        upper_talent_id=upper,
        window_size=size,
        **actor_fields(actor),
    )
    window = _read_window(connection, window_id)
    criteria = list(catalog_criteria(header, requirements, expansions=expansions))
    if previous_id is not None:
        items = recommend_window_item.c
        previous_owners = connection.scalars(
            select(items.talent_id)
            .where(items.window_id == previous_id)
            .order_by(items.talent_id)
        )
        for owners in previous_owners.partitions(_BATCH_SIZE):
            _evaluate(
                connection,
                window,
                candidate_rows(connection, now.date(), owners=owners),
                header,
                criteria,
                now.date(),
                actor,
                requirements,
            )
    _advance(
        connection,
        window,
        header,
        criteria,
        now,
        actor,
        requirements,
        lanes,
    )
    return window_id


def open_window(engine, settings, job_id, size, actor):
    with engine.connect() as connection:
        selected, requirements = read_job_requirements(connection, job_id)
        lexicon_version = current_lexicon_version(connection)
        expansions = requirement_expansions(connection, lexicon_version, requirements)
        expanded_names = _recall_names(connection, settings, expansions)
    facts_token = selected["facts_token"]
    lanes = _recall_lanes(settings, requirements, expansions, expanded_names)
    with engine.begin() as connection:
        lock_current_job(connection, job_id, facts_token)
        header, requirements = read_job_requirements(
            connection,
            job_id,
            expected_token=facts_token,
            expected_portrait_token=selected["portrait_token"],
        )
        if lexicon_version != current_lexicon_version(connection):
            raise BusinessError(
                ErrorCode.VERSION_CONFLICT, "词库已更新，请重新生成推荐"
            )
        header["comparison_lexicon_version"] = lexicon_version
        window_id = _build_window(
            connection, header, requirements, size, actor, lanes, expansions=expansions
        )
        return _response(
            connection,
            _read_window(connection, window_id),
            header,
            database_now(connection),
        )


def _resolve_window(engine, settings, window_id):
    # Re-evaluate a window when its portrait conditions or ranking rules change.
    while True:
        with engine.connect() as connection:
            window = _read_window(connection, window_id)
            if replacement := window["replacement_window_id"]:
                window_id = replacement
                continue
            current = current_portrait_token(
                connection, window["job_id"], window["job_facts_token"]
            )
            lexicon_version = current_lexicon_version(connection)
            if (
                current is None
                or current == window["job_portrait_token"]
                and window["model_version"] == MODEL_VERSION
                and window["assessed_on"] == database_now(connection).date()
                and window["lexicon_version"] == lexicon_version
            ):
                return window_id
            header, requirements = read_job_requirements(
                connection,
                window["job_id"],
                expected_token=window["job_facts_token"],
            )
            expansions = requirement_expansions(
                connection, lexicon_version, requirements
            )
            expanded_names = _recall_names(connection, settings, expansions)
        lanes = _recall_lanes(settings, requirements, expansions, expanded_names)
        with engine.begin() as connection:
            window = _read_window(connection, window_id, lock=True)
            if replacement := window["replacement_window_id"]:
                window_id = replacement
                continue
            lock_current_job(connection, window["job_id"], window["job_facts_token"])
            latest, current_rules = read_job_requirements(
                connection,
                window["job_id"],
                expected_token=window["job_facts_token"],
            )
            if (
                latest["portrait_token"] != header["portrait_token"]
                or current_lexicon_version(connection) != lexicon_version
            ):
                continue
            latest["comparison_lexicon_version"] = lexicon_version
            actor = settings.resume_actor
            replacement = _build_window(
                connection,
                latest,
                current_rules,
                window["window_size"],
                actor,
                lanes,
                previous_id=window_id,
                expansions=expansions,
            )
            connection.execute(
                update(recommend_window)
                .where(recommend_window.c.id == window_id)
                .values(replacement_window_id=replacement, updated_by=actor)
            )
            return replacement


def read_window(engine, window_id, *, actor=None, settings=None, historical=False):
    if settings is not None and not historical:
        window_id = _resolve_window(engine, settings, window_id)
    with engine.begin() as connection:
        window = _read_window(connection, window_id, lock=actor is not None)
        if actor is None and historical:
            return _response(
                connection,
                window,
                {"title": window["job_title"] or f"历史岗位 #{window['job_id']}"},
                database_now(connection),
                archived=True,
            )
        if actor is not None:
            if (
                window["model_version"] != MODEL_VERSION
                or not window["job_portrait_token"]
            ):
                raise BusinessError(
                    ErrorCode.VERSION_CONFLICT, "推荐依据已更新，请重新生成推荐"
                )
            lock_current_job(connection, window["job_id"], window["job_facts_token"])
        if window["job_portrait_token"]:
            header, requirements = read_job_requirements(
                connection,
                window["job_id"],
                expected_token=window["job_facts_token"],
                expected_portrait_token=window["job_portrait_token"],
            )
        else:
            header = read_current_fact(
                connection, window["job_id"], window["job_facts_token"]
            )
            requirements = []
        now = database_now(connection)
        if actor is not None:
            lexicon_version = current_lexicon_version(connection)
            if lexicon_version != window["lexicon_version"]:
                raise BusinessError(
                    ErrorCode.VERSION_CONFLICT, "词库已更新，请刷新推荐窗口"
                )
            expansions = requirement_expansions(
                connection, lexicon_version, requirements
            )
            _advance(
                connection,
                window,
                header,
                list(catalog_criteria(header, requirements, expansions=expansions)),
                now,
                actor,
                requirements,
            )
            window = _read_window(connection, window_id)
        return _response(connection, window, header, now)


def _recall_names(connection, settings, expansions):
    if not settings.recommendation_vector_enabled:
        return {}
    return concept_labels(
        connection,
        {
            (catalog, reference)
            for options in expansions.values()
            for catalog, reference, _, _ in options
        },
    )


def exclusion_details(engine, window_id, requirement_id):
    with engine.connect() as connection:
        window = _read_window(connection, window_id)
        item, match = recommend_window_item.c, talent_job_match_item.c
        rows = connection.execute(
            select(item.id, item.talent_id, item.profile_version)
            .join(talent_job_match_item, match.window_item_id == item.id)
            .where(
                item.window_id == window["id"],
                item.decision == RecommendationDecision.EXCLUDED,
                match.requirement_id == requirement_id,
                match.qualification == 1,
                match.verdict == "gap",
            )
            .order_by(item.id)
            .limit(window["window_size"])
        ).all()
        if not rows:
            return []
        live = current_publications(
            connection,
            candidate_rows(
                connection,
                database_now(connection).date(),
                owners=tuple(row.talent_id for row in rows),
            ),
            for_directory=True,
        )
        rows = [
            row
            for row in rows
            if live.get(row.talent_id, {}).get("profile_version") == row.profile_version
        ]
        details = _window_item_details(connection, [row.id for row in rows])
        return [
            RecommendationReview(
                talent_id=str(row.talent_id),
                profile_version=row.profile_version,
                requirements=details.get(row.id, []),
            )
            for row in rows
        ]
