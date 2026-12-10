"""Find eligible candidates, publish a window, and refill vacancies from its base pool."""

from concurrent.futures import ThreadPoolExecutor

from sqlalchemy import and_, func, select, update
from sqlalchemy.dialects.mysql import insert

from app.common.enums.recommendation_enums import (
    MATCH_MODEL_VERSION,
    RecommendationDecision,
    RecommendationStatus,
)
from app.common.enums.talent_enums import ProfileState
from app.common.facets import FACET_VERSION
from app.common.util.database_util import actor_fields, database_now, inserted
from app.dao.portrait_jobs import (
    current_portrait_token,
    lock_current_job,
    read_job_requirements,
    visible_window_owner,
)
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.models.recommendation import (
    recommend_match,
    recommend_match_item,
    recommend_window,
    recommend_window_item,
)
from app.models.system import sys_talent_search_refresh
from app.models.talent import talent
from app.schemas.job_portrait import PORTRAIT_KIND_DIMENSIONS, canonical_portrait_tier
from app.schemas.recommendation import RecommendationWindow
from app.services.concepts import (
    concept_labels,
    condition_reference,
    current_lexicon_version,
    requirement_expansions,
)
from app.services.job.portrait_rules import comparable_problem
from app.services.talent.job_fit import (
    compare_criteria,
    published_hard_requirement,
    published_work_evidence,
    unrestricted_requirement,
)
from app.services.talent.opportunity import assess_opportunities
from app.services.talent.profile import read_current_profile
from app.services.talent.profile_facet_projection import read_published_match_facts
from app.services.talent.profile_visibility import current_publications
from app.services.talent.recommendation_candidates import window_candidates
from app.services.talent.recommendation_rules import (
    cached_qualification_is_supported as _cached_qualification_is_supported,
)
from app.services.talent.recommendation_rules import (
    expected_hard_ids as _expected_hard_ids,
)
from app.services.talent.recommendation_rules import (
    has_effective_criteria as _has_effective_criteria,
)
from app.services.talent.recommendation_rules import (
    match_order as _match_order,
)
from app.services.talent.recommendation_rules import (
    qualification_decision as _qualification_decision,
)
from app.services.talent.recommendation_rules import (
    ranking_hits as _ranking_hits,
)
from app.services.talent.recommendation_rules import (
    recommendation_criteria as _recommendation_criteria,
)
from app.services.talent.search_projection import (
    candidate_rows,
    lexical_candidates,
)
from app.services.talent.vector_recall import vector_candidates

MODEL_VERSION = MATCH_MODEL_VERSION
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


def _fit_intent(portrait, header, today):
    summary = assess_opportunities(portrait, header, None, today)
    return summary.status, summary.fields, summary.source


def _save_match(connection, window, row, results, opportunity, today, actor):
    table = recommend_match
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


def _candidate_qualification(
    connection, row, publication, criteria, today, expected_ids
):
    """Read published evidence and return diagnostics without writing a window."""
    if publication is None:
        return None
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
        if publication["facet_version"]:
            return None
        portrait = read_current_profile(connection, row["id"])
        if (
            portrait.state != ProfileState.AVAILABLE
            or portrait.profile_version != row["profile_version"]
        ):
            return None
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
    return _qualification_decision(results, expected_ids), results, portrait


def _evaluate(
    connection,
    window,
    rows,
    header,
    criteria,
    today,
    actor,
    requirements,
    *,
    assessed_ids=None,
):
    if not _has_effective_criteria(criteria):
        return
    rows = [
        row for row in rows if assessed_ids is None or row["id"] not in assessed_ids
    ]
    if not rows:
        return
    if assessed_ids is not None:
        assessed_ids.update(row["id"] for row in rows)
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
    expected_ids = _expected_hard_ids(requirements)
    opportunities = [row for row in requirements if not published_hard_requirement(row)]
    for row in rows:
        owner = row["id"]
        if owner in seen:
            continue
        qualification = _candidate_qualification(
            connection, row, publications.get(owner), criteria, today, expected_ids
        )
        if qualification is None:
            continue
        decision, results, portrait = qualification
        if decision != RecommendationDecision.ELIGIBLE:
            # Pending/excluded facts belong to qualification diagnostics, not
            # persisted recruiting seats or visible candidate lists.
            continue
        opportunity = assess_opportunities(portrait, header, opportunities, today)
        results.extend(opportunity.results)
        match_id = _save_match(
            connection, window, row, results, opportunity, today, actor
        )
        window_item_id = inserted(
            connection,
            recommend_window_item,
            window_id=window["id"],
            talent_id=owner,
            match_id=match_id,
            profile_version=row["profile_version"],
            decision=RecommendationDecision.ELIGIBLE,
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
            connection.execute(recommend_match_item.insert(), details)


def _live_matches(connection, window, now, *, expected_hard_ids=None):
    i, m = recommend_window_item.c, recommend_match.c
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
                recommend_window_item.join(
                    recommend_match,
                    and_(
                        i.match_id == m.id,
                        i.talent_id == m.talent_id,
                        i.profile_version == m.profile_version,
                    ),
                )
            )
            .where(
                i.window_id == window["id"],
                i.decision == RecommendationDecision.ELIGIBLE,
                m.job_id == window["job_id"],
                m.is_deleted == 0,
                m.status != RecommendationStatus.EXPIRED,
            )
        )
        .mappings()
        .all()
    )
    if expected_hard_ids is not None:
        rows = [
            row
            for row in rows
            if _cached_qualification_is_supported(
                row["score_detail"], expected_hard_ids
            )
        ]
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


def _publish(connection, window, matches, now):
    i, m = recommend_window_item.c, recommend_match.c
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
            update(recommend_match)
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
        visible_window_owner(recommend_window.c.job_id),
    )
    row = (
        connection.execute(statement.with_for_update() if lock else statement)
        .mappings()
        .first()
    )
    if row is None:
        raise BusinessError(ErrorCode.NOT_FOUND, "推荐窗口不存在")
    return row


def _advance(
    connection,
    window,
    header,
    criteria,
    now,
    actor,
    requirements,
    lanes=(),
    *,
    assessed_ids=None,
):
    if not _has_effective_criteria(criteria):
        if not window["scan_complete"]:
            connection.execute(
                update(recommend_window)
                .where(recommend_window.c.id == window["id"])
                .values(scan_complete=1)
            )
        return
    assessed_ids = set() if assessed_ids is None else assessed_ids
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
            assessed_ids=assessed_ids,
        )
    cursor = window["after_talent_id"]
    scanned = window["scan_complete"]
    expected_ids = _expected_hard_ids(requirements)
    matches = _live_matches(connection, window, now, expected_hard_ids=expected_ids)
    if not scanned and (cursor == 0 or len(matches) < window["window_size"]):
        rows = candidate_rows(
            connection,
            today,
            after=cursor,
            upper=window["upper_talent_id"],
            limit=_BATCH_SIZE,
        )
        _evaluate(
            connection,
            window,
            rows,
            header,
            criteria,
            today,
            actor,
            requirements,
            assessed_ids=assessed_ids,
        )
        scanned = len(rows) < _BATCH_SIZE
        if rows:
            cursor = rows[-1]["id"]
        matches = _live_matches(connection, window, now, expected_hard_ids=expected_ids)
    _publish(connection, window, matches, now)
    connection.execute(
        update(recommend_window)
        .where(recommend_window.c.id == window["id"])
        .values(
            after_talent_id=cursor,
            scan_complete=int(scanned),
        )
    )


def _response(connection, window, header, now, *, archived=False, requirements=None):
    expected_ids = (
        _expected_hard_ids(requirements) if requirements is not None else None
    )
    criteria = (
        _recommendation_criteria(header, requirements)
        if requirements is not None
        else None
    )
    effective = _has_effective_criteria(criteria) if criteria is not None else None
    matches = (
        _live_matches(
            connection,
            window,
            now,
            expected_hard_ids=None if archived else expected_ids,
        )
        if archived or effective is not False
        else []
    )
    visible = [row for row in matches if row["position"] is not None]
    if archived:
        visible.sort(key=lambda row: row["position"])
    has_more = (
        not archived
        and effective is not False
        and (not window["scan_complete"] or len(matches) > len(visible))
    )
    return RecommendationWindow(
        id=str(window["id"]),
        job_id=str(window["job_id"]),
        title=header["title"],
        size=window["window_size"],
        has_more=has_more,
        scan_complete=bool(window["scan_complete"]),
        can_refill=has_more and len(visible) < window["window_size"],
        has_qualification_rules=None
        if criteria is None
        else any(rule.required for rule in criteria),
        has_effective_criteria=effective,
        facet_version=window["facet_version"],
        lexicon_version=window["lexicon_version"],
        archived=archived,
        items=window_candidates(connection, visible, now.date(), archived=archived),
    )


def _recall_lanes(
    settings, requirements, expansions=None, expanded_names=None, *, job_context=None
):
    terms, concepts, vector_terms = _search_input(
        requirements, expansions, expanded_names
    )
    boosts = {}
    for row in _searchable_terms(requirements):
        label = row["label"]
        boosts[label] = max(boosts.get(label, 0), row["priority"])
    # Canonical occupation and employer industry are recall hints only. They
    # never change qualification or get a score just for appearing on a JD.
    if job_context and job_context.get("title_concept_code"):
        concepts.add("position:" + str(job_context["title_concept_code"]))
    if job_context and job_context.get("industry_concept_code"):
        concepts.add("industry:" + str(job_context["industry_concept_code"]))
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
    criteria = _recommendation_criteria(header, requirements, expansions=expansions)
    assessed_ids = set()
    if previous_id is not None and _has_effective_criteria(criteria):
        items = recommend_window_item.c
        previous_owners = connection.scalars(
            select(items.talent_id)
            .where(
                items.window_id == previous_id,
                items.decision == RecommendationDecision.ELIGIBLE,
            )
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
                assessed_ids=assessed_ids,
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
        assessed_ids=assessed_ids,
    )
    return window_id


def open_window(engine, settings, job_id, size, actor):
    with engine.connect() as connection:
        selected, requirements = read_job_requirements(connection, job_id)
        lexicon_version = current_lexicon_version(connection)
        expansions = requirement_expansions(connection, lexicon_version, requirements)
        expanded_names = _recall_names(connection, settings, expansions)
    facts_token = selected["facts_token"]
    lanes = (
        _recall_lanes(
            settings, requirements, expansions, expanded_names, job_context=selected
        )
        if _has_effective_criteria(
            _recommendation_criteria(selected, requirements, expansions=expansions)
        )
        else []
    )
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
            requirements=requirements,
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
        lanes = (
            _recall_lanes(
                settings, requirements, expansions, expanded_names, job_context=header
            )
            if _has_effective_criteria(
                _recommendation_criteria(header, requirements, expansions=expansions)
            )
            else []
        )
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
        if window["model_version"] != MODEL_VERSION or not window["job_portrait_token"]:
            raise BusinessError(
                ErrorCode.VERSION_CONFLICT, "推荐依据已更新，请重新生成推荐"
            )
        if actor is not None:
            lock_current_job(connection, window["job_id"], window["job_facts_token"])
        header, requirements = read_job_requirements(
            connection,
            window["job_id"],
            expected_token=window["job_facts_token"],
            expected_portrait_token=window["job_portrait_token"],
        )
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
                _recommendation_criteria(header, requirements, expansions=expansions),
                now,
                actor,
                requirements,
            )
            window = _read_window(connection, window_id)
        return _response(connection, window, header, now, requirements=requirements)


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
