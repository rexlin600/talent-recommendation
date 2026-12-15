"""Find eligible candidates, publish a window, and refill vacancies from its base pool."""

from contextlib import contextmanager
from dataclasses import dataclass
from heapq import heappush, heapreplace
from itertools import batched
from time import perf_counter

from sqlalchemy import and_, func, select, tuple_, update
from sqlalchemy.dialects.mysql import insert

from app.common.enums.recommendation_enums import (
    MATCH_MODEL_VERSION,
    RecommendationDecision,
    RecommendationStatus,
)
from app.common.enums.talent_enums import ProfileState
from app.common.facets import FACET_VERSION
from app.common.util.database_util import actor_fields, database_now, inserted
from app.dao.job.published import (
    current_portrait_token,
    lock_current_job,
    lock_window_job,
    read_job_requirements,
    visible_window_owner,
)
from app.dao.knowledge.catalog import current_lexicon_version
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
from app.schemas.job.portrait import PORTRAIT_KIND_DIMENSIONS, canonical_portrait_tier
from app.schemas.recommendation.workspace import (
    LiveRecommendationPage,
    RecommendationWindow,
)
from app.services.job.portrait.rules import (
    comparable_problem,
    is_recommendation_condition,
)
from app.services.knowledge.concepts import condition_reference, requirement_expansions
from app.services.recommendation.candidates import window_candidates
from app.services.recommendation.funnel import (
    CandidateFunnel,
    FunnelCounts,
    HardRejection,
)
from app.services.recommendation.job_fit import (
    compare_criteria,
    published_hard_requirement,
    unrestricted_requirement,
)
from app.services.recommendation.kb_projection import normalize_occupations
from app.services.recommendation.opportunity import assess_opportunities
from app.services.recommendation.relevance import job_title_terms, occupation_relevance
from app.services.recommendation.rule_policy import unknown_ids
from app.services.recommendation.rules import (
    cached_qualification_is_supported as _cached_qualification_is_supported,
)
from app.services.recommendation.rules import (
    city_rank,
    summarize_criteria,
)
from app.services.recommendation.rules import (
    expected_hard_ids as _expected_hard_ids,
)
from app.services.recommendation.rules import (
    has_effective_criteria as _has_effective_criteria,
)
from app.services.recommendation.rules import (
    match_order as _match_order,
)
from app.services.recommendation.rules import (
    qualification_decision as _qualification_decision,
)
from app.services.recommendation.rules import (
    ranking_hits as _ranking_hits,
)
from app.services.recommendation.rules import (
    recommendation_criteria as _recommendation_criteria,
)
from app.services.recommendation.search_projection import (
    candidate_rows,
    lexical_candidates,
    skill_candidates,
)
from app.services.talent.profile.facet_projection import (
    published_work_evidence,
    read_match_facts_batch,
)
from app.services.talent.profile.service import read_current_profile
from app.services.talent.profile.visibility import current_publications

MODEL_VERSION = MATCH_MODEL_VERSION
_BATCH_SIZE = 120
LIVE_WINDOW_SIZE = 500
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
        if (
            not row.get("enabled", True)
            or not row.get("use_recall", True)
            or not is_recommendation_condition(row)
        ):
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


def _search_input(requirements, expansions=None):
    terms_and_refs = sorted(
        _searchable_terms(requirements),
        key=lambda row: (
            _RECALL_TIER_ORDER[row["tier"]],
            -row["priority"],
        ),
    )
    terms = list(dict.fromkeys(row["label"] for row in terms_and_refs))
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
    return terms, concepts


def _verified_recall(connection, lanes, today, upper, *, channels=None):
    owners = {
        hit["talent_id"] for hits in lanes for hit in hits if hit["talent_id"] <= upper
    }
    if not owners:
        return []
    indexed = {
        hit["talent_id"]
        for hits in lanes
        for hit in hits
        if hit.get("channel") != "skill" and hit["talent_id"] <= upper
    }
    queue = sys_talent_search_refresh.c
    latest = (
        {
            row["talent_id"]: row
            for row in connection.execute(
                select(
                    queue.talent_id,
                    queue.generation,
                    queue.applied_generation,
                    queue.vector_applied_generation,
                ).where(queue.talent_id.in_(indexed))
            ).mappings()
        }
        if indexed
        else {}
    )
    rows = {row["id"]: row for row in candidate_rows(connection, today, owners=owners)}
    publications = current_publications(connection, rows.values(), for_directory=True)
    fusion = {}
    for hits in lanes:
        counted = set()
        for rank, hit in enumerate(hits, 1):
            owner = hit["talent_id"]
            row = rows.get(owner)
            if (
                owner in counted
                or row is None
                or row["profile_version"] != hit["profile_version"]
            ):
                continue
            publication = publications.get(owner)
            if publication is None:
                continue
            if hit.get("channel") != "skill":
                freshness = latest.get(owner)
                channel = (
                    "vector_applied_generation"
                    if hit.get("channel") == "vector"
                    else "applied_generation"
                )
                if (
                    freshness is None
                    or freshness["generation"] != hit["generation"]
                    or freshness[channel] != hit["generation"]
                ):
                    continue
            if hit.get("channel") == "vector" and (
                hit.get("resume_id") != publication["published_resume_id"]
                or hit.get("resume_revision")
                != publication["published_resume_revision"]
                or not any(
                    source["resume_id"] == hit.get("source_resume_id")
                    for source in publication["source_manifest"]["sources"]
                )
            ):
                continue
            counted.add(owner)
            if channels is not None:
                channels.setdefault(hit.get("channel", "lexical"), set()).add(owner)
            fusion[owner] = fusion.get(owner, 0) + 1 / (20 + rank)
    ordered = sorted(fusion, key=lambda owner: (-fusion[owner], owner))[:80]
    return [dict(rows[owner], recall_score=fusion[owner]) for owner in sorted(ordered)]


def _job_skill_inputs(requirements):
    codes = {
        code
        for term in _searchable_terms(requirements)
        if (term.get("catalog") or _CANDIDATE_CATALOGS.get(term["kind"])) == "skill"
        if (code := term.get("concept_ref") or term.get("concept_code"))
    }
    muted = [
        term
        for row in requirements
        if not row.get("enabled", True) or not row.get("use_recall", True)
        for term in ((row.get("rule") or {}).get("terms") or (row,))
        if (term.get("catalog") or _CANDIDATE_CATALOGS.get(term["kind"])) == "skill"
    ]
    return codes, muted


def _job_skill_lane(connection, requirements, today, *, job_id=None):
    codes, muted = _job_skill_inputs(requirements)
    return skill_candidates(connection, today, codes, job_id=job_id, muted=muted)


def _fit_intent(portrait, header, today):
    summary = assess_opportunities(portrait, header, None, today)
    return summary.status, summary.fields, summary.source


def _assessment(row, results, occupational_hits, opportunity):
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
        "occupational_hits": {
            key: match.model_dump(mode="json", by_alias=True)
            for key, match in occupational_hits.items()
        },
        "city_rank": city_rank(results, opportunity),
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
    # Keep the legacy summary for API compatibility. Only match_order determines rank.
    score = min(99, 20 * len(occupational_hits) + 2 * sum(preferred_hits))
    return {
        "talent_id": row["id"],
        "profile_version": row["profile_version"],
        "recall_score": row.get("recall_score", 0),
        "score": score,
        "reason_summary": "；".join(
            [
                *(
                    f"{item.target} · {item.matched}"
                    for item in occupational_hits.values()
                ),
                *(item.observation for item in verified),
            ]
        )[:1000],
        "score_detail": detail,
    }


def _candidate_qualification(
    connection,
    row,
    publication,
    criteria,
    today,
    expected_ids,
    *,
    job_header=None,
    demographics=None,
    snapshot=None,
):
    """Read published evidence and return diagnostics without writing a window."""
    if publication is None:
        return None
    needs_duration = any(rule.needs_duration for rule in criteria)
    if snapshot is not None:
        portrait, months, proof = (
            normalize_occupations(connection, snapshot),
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
        portrait,
        criteria,
        months,
        today,
        strict=True,
        work_evidence=proof,
        job_header=job_header,
        demographics=demographics,
    )
    return _qualification_decision(results, expected_ids), results, portrait


def _assess_rows(connection, batch, header, criteria, today, requirements, counts):
    snapshots = read_match_facts_batch(
        connection,
        [(row["profile_id"], row["profile_version"]) for row in batch.rows],
        include_work_evidence=any(rule.needs_duration for rule in criteria),
    )
    expected_ids = _expected_hard_ids(requirements)
    opportunities = [
        row
        for row in requirements
        if is_recommendation_condition(row) and not published_hard_requirement(row)
    ]
    for row in batch.rows:
        owner = row["id"]
        qualification = _candidate_qualification(
            connection,
            row,
            batch.publications[owner],
            criteria,
            today,
            expected_ids,
            job_header=header,
            demographics=batch.basics[owner],
            snapshot=snapshots.get((row["profile_id"], row["profile_version"])),
        )
        if qualification is None:
            continue
        decision, results, portrait = qualification
        if decision != RecommendationDecision.ELIGIBLE:
            counts.reject_hard(HardRejection.from_results(results))
            continue
        occupational_hits = occupation_relevance(header, portrait, results)
        if not occupational_hits:
            counts.occupation_rejected += 1
            continue
        opportunity = assess_opportunities(portrait, header, opportunities, today)
        results.extend(opportunity.results)
        yield _assessment(row, results, occupational_hits, opportunity)


def _store_assessments(connection, window, assessments, today, actor):
    """Persist one bounded batch. Resolve IDs by edition, never by auto-increment offsets."""
    if not assessments:
        return []
    m = recommend_match.c
    shared = {
        key: window[key]
        for key in (
            "job_id",
            "job_facts_token",
            "job_portrait_token",
            "model_version",
            "facet_version",
            "lexicon_version",
        )
    } | {"assessed_on": today}
    statement = insert(recommend_match)
    fields = ("talent_id", "profile_version", "score", "score_detail", "reason_summary")
    connection.execute(
        statement.on_duplicate_key_update(id=m.id),
        [
            shared | actor_fields(actor) | {key: a[key] for key in fields}
            for a in assessments
        ],
    )
    editions = [(a["talent_id"], a["profile_version"]) for a in assessments]
    matches = dict(
        connection.execute(
            select(m.talent_id, m.id).where(
                *(m[key] == value for key, value in shared.items()),
                tuple_(m.talent_id, m.profile_version).in_(editions),
                m.is_deleted == 0,
            )
        ).all()
    )
    connection.execute(
        recommend_window_item.insert(),
        [
            {
                "window_id": window["id"],
                "talent_id": a["talent_id"],
                "match_id": matches[a["talent_id"]],
                "profile_version": a["profile_version"],
                "decision": RecommendationDecision.ELIGIBLE,
                "position": a.get("position"),
                # Fusion belongs to this query, not the reusable daily match.
                "recall_score": a["recall_score"],
            }
            for a in assessments
        ],
    )
    i = recommend_window_item.c
    items = dict(
        connection.execute(
            select(i.talent_id, i.id).where(
                i.window_id == window["id"], i.talent_id.in_(matches.keys())
            )
        ).all()
    )
    details = [
        {
            "window_item_id": items[a["talent_id"]],
            "requirement_id": int(result["requirementId"]),
            "facet_code": result.get("facetCode"),
            "verdict": result["state"],
            "qualification": int(result["required"]),
            "label": result["requirement"][:192],
            "result": result,
        }
        for a in assessments
        for result in a["score_detail"]["requirements"]
        if result.get("requirementId")
    ]
    if details:
        connection.execute(recommend_match_item.insert(), details)
    return [
        dict(a, match_id=matches[a["talent_id"]], item_id=items[a["talent_id"]])
        for a in assessments
    ]


def _live_matches(
    connection, window, now, *, expected_hard_ids=None, allowed_unknown=()
):
    i, m = recommend_window_item.c, recommend_match.c
    rows = (
        connection.execute(
            select(
                i.id.label("item_id"),
                i.position,
                i.recall_score,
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
                row["score_detail"], expected_hard_ids, allowed_unknown=allowed_unknown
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
    unseated = (row for row in matches if row["position"] is None)
    for batch in batched(unseated, min(_BATCH_SIZE, vacancies)):
        locked = {
            row["id"]: row["profile_version"]
            for row in candidate_rows(
                connection,
                now.date(),
                owners=tuple(row["talent_id"] for row in batch),
                lock=True,
            )
        }
        for row in batch:
            if locked.get(row["talent_id"]) != row["profile_version"]:
                continue
            position += 1
            connection.execute(
                update(recommend_window_item)
                .where(i.id == row["item_id"])
                .values(position=position)
            )
            connection.execute(
                update(recommend_match)
                .where(m.id == row["match_id"], m.first_recommended_at.is_(None))
                .values(first_recommended_at=now)
            )
            vacancies -= 1
            if vacancies == 0:
                return


def _read_window(connection, window_id, *, lock=False):
    if lock:
        lock_window_job(connection, window_id)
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


def _has_match_inputs(header, criteria):
    if "occupational_target" in header:
        return bool(
            any(header["occupational_target"].values())
            or _has_effective_criteria(criteria)
        )
    return bool(
        _has_effective_criteria(criteria)
        or job_title_terms(header.get("title"))
        or header.get("title_concept_code")
        or header.get("industry_concept_code")
        or header.get("industry_name")
    )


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
    enabled=True,
):
    if not _has_match_inputs(header, criteria):
        if not window["scan_complete"]:
            connection.execute(
                update(recommend_window)
                .where(recommend_window.c.id == window["id"])
                .values(scan_complete=1)
            )
        return
    today = now.date()
    expected_ids = _expected_hard_ids(requirements)
    # Legacy windows freeze admission positions. Refill from their original
    # cohort, while the live endpoint always opens a new current pool.
    if not window["scan_complete"]:
        upper = window["upper_talent_id"]
        assessed = _live_pool(
            connection,
            header,
            requirements,
            criteria,
            lanes,
            upper,
            today,
            after=window["after_talent_id"],
            enabled=enabled,
        )
        for batch in batched(assessed, _BATCH_SIZE):
            _store_assessments(connection, window, batch, today, actor)
    matches = _live_matches(
        connection,
        window,
        now,
        expected_hard_ids=expected_ids,
        allowed_unknown=unknown_ids(criteria),
    )
    _publish(connection, window, matches, now)
    connection.execute(
        update(recommend_window)
        .where(recommend_window.c.id == window["id"])
        .values(
            after_talent_id=window["upper_talent_id"],
            scan_complete=1,
        )
    )


def _response(connection, window, header, now, *, archived=False, requirements=None):
    expected_ids = (
        _expected_hard_ids(requirements) if requirements is not None else None
    )
    criteria = (
        _recommendation_criteria(requirements, header=header)
        if requirements is not None
        else None
    )
    effective = _has_match_inputs(header, criteria) if criteria is not None else None
    matches = (
        _live_matches(
            connection,
            window,
            now,
            expected_hard_ids=None if archived else expected_ids,
            allowed_unknown=unknown_ids(criteria or ()),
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
        criteria=summarize_criteria(
            criteria, header.get("occupational_target"), requirements=requirements
        )
        if criteria is not None
        else None,
        facet_version=window["facet_version"],
        lexicon_version=window["lexicon_version"],
        archived=archived,
        items=window_candidates(connection, visible, now.date(), archived=archived),
    )


def _recall_input(requirements, expansions=None, *, job_context=None):
    terms, concepts = _search_input(requirements, expansions)
    boosts = {}
    for row in _searchable_terms(requirements):
        label = row["label"]
        boosts[label] = max(boosts.get(label, 0), row["priority"])
    if job_context:
        target = job_context.get("occupational_target") or {}
        scope_titles = [item["label"] for item in target.get("positions", ())]
        industries = [item["label"] for item in target.get("industries", ())]
        if "occupational_target" not in job_context:
            scope_titles = [job_context.get("title")]
            if job_context.get("industry_name"):
                industries = [job_context["industry_name"]]
        titles = list(
            dict.fromkeys(v for title in scope_titles for v in job_title_terms(title))
        )
        duties = [s["label"] for s in target.get("work_content", ())]
        terms = list(dict.fromkeys([*titles, *industries, *duties, *terms]))
        for kind, signals in (
            ("position", target.get("positions", ())),
            ("industry", target.get("industries", ())),
        ):
            for signal in signals:
                if code := signal["concept_code"]:
                    concepts.add(f"{kind}:{code}")
        if "occupational_target" not in job_context and (
            code := job_context.get("title_concept_code")
        ):
            concepts.add(f"position:{code}")
        if "occupational_target" not in job_context and (
            code := job_context.get("industry_concept_code")
        ):
            concepts.add(f"industry:{code}")
    return terms, concepts, boosts


def _recall_lanes(settings, requirements, expansions=None, *, job_context=None):
    terms, concepts, boosts = _recall_input(
        requirements, expansions, job_context=job_context
    )
    if terms or concepts:
        return (lexical_candidates(settings, terms, concepts, priorities=boosts),)
    return ()


def _new_window(connection, header, size, actor, now, upper, *, scanned=False):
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
        after_talent_id=upper if scanned else 0,
        scan_complete=int(scanned),
        **actor_fields(actor),
    )
    return _read_window(connection, window_id)


def _build_window(
    connection,
    header,
    requirements,
    size,
    actor,
    lanes,
    *,
    expansions=None,
    enabled=True,
):
    upper = connection.scalar(select(func.max(talent.c.id))) or 0
    now = database_now(connection)
    window = _new_window(connection, header, size, actor, now, upper)
    criteria = _recommendation_criteria(
        requirements, expansions=expansions, header=header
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
        enabled=enabled,
    )
    return window["id"]


@contextmanager
def _current_inputs(engine, settings, job_id):
    with engine.connect() as connection:
        selected, requirements = read_job_requirements(connection, job_id)
        lexicon_version = current_lexicon_version(connection)
        expansions = requirement_expansions(connection, lexicon_version, requirements)
    facts_token = selected["facts_token"]
    lanes = (
        _recall_lanes(settings, requirements, expansions, job_context=selected)
        if _has_match_inputs(
            selected,
            _recommendation_criteria(
                requirements, expansions=expansions, header=selected
            ),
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
        yield connection, header, requirements, lanes, expansions


def open_window(engine, settings, job_id, size, actor):
    with _current_inputs(engine, settings, job_id) as (
        connection,
        header,
        requirements,
        lanes,
        expansions,
    ):
        window_id = _build_window(
            connection,
            header,
            requirements,
            size,
            actor,
            lanes,
            expansions=expansions,
            enabled=settings.recommendation_funnel_enabled,
        )
        return _response(
            connection,
            _read_window(connection, window_id),
            header,
            database_now(connection),
            requirements=requirements,
        )


def _matched_for_job(connection, job_id):
    # A new profile version or a second visit must not resurrect a marked pair.
    # A later explicit change of the fit verdict supersedes the older judgement.
    m = recommend_match.c
    latest = (
        select(
            m.talent_id,
            m.fit_verdict,
            func.row_number()
            .over(
                partition_by=m.talent_id, order_by=(m.reviewed_at.desc(), m.id.desc())
            )
            .label("sequence"),
        )
        .where(m.job_id == job_id, m.is_deleted == 0, m.fit_verdict.is_not(None))
        .subquery()
    )
    return set(
        connection.scalars(
            select(latest.c.talent_id).where(
                latest.c.sequence == 1, latest.c.fit_verdict == 1
            )
        )
    )


def _live_pool(
    connection,
    header,
    requirements,
    criteria,
    lanes,
    upper,
    today,
    *,
    enabled=True,
    counts=None,
    after=0,
):
    counts = counts if counts is not None else FunnelCounts()
    excluded = _matched_for_job(connection, header["job_id"])
    lanes = (
        *lanes,
        _job_skill_lane(connection, requirements, today, job_id=header["job_id"]),
    )
    channels = {}
    recalled = _verified_recall(connection, lanes, today, upper, channels=channels)
    # Preserve the historical fusion tie-break for the top 80. All verified
    # hits participate in recall, regardless of their fusion rank.
    scores = {row["id"]: row["recall_score"] for row in recalled}
    funnel = CandidateFunnel(
        header, criteria, channels, scores, enabled=enabled, counts=counts
    )
    cursor = after
    while cursor < upper:
        rows = candidate_rows(
            connection, today, after=cursor, upper=upper, limit=_BATCH_SIZE
        )
        if not rows:
            break
        cursor = rows[-1]["id"]
        batch = funnel.narrow(
            connection, [row for row in rows if row["id"] not in excluded], today
        )
        for assessment in _assess_rows(
            connection, batch, header, criteria, today, requirements, counts
        ):
            counts.qualified += 1
            yield assessment


@dataclass(slots=True)
class _RankedAssessment:
    order: tuple
    assessment: dict

    def __lt__(self, other):
        # The weakest retained assessment sits at the root of the heap.
        return self.order > other.order


class _RankedPage:
    """Keep the best eligible candidates through the requested page in the live window."""

    def __init__(self, requested_page, page_size):
        self.requested_page = requested_page
        self.page_size = page_size
        self.capacity = min(requested_page * page_size, LIVE_WINDOW_SIZE)
        self.total = 0
        self.heap = []

    def add(self, assessment):
        self.total = min(self.total + 1, LIVE_WINDOW_SIZE)
        entry = _RankedAssessment(_match_order(assessment), assessment)
        if len(self.heap) < self.capacity:
            heappush(self.heap, entry)
        elif entry.order < self.heap[0].order:
            heapreplace(self.heap, entry)

    def page(self):
        page_no = min(
            self.requested_page,
            max(1, (self.total + self.page_size - 1) // self.page_size),
        )
        start = (page_no - 1) * self.page_size
        ordered = sorted(self.heap, reverse=True)[start : start + self.page_size]
        return page_no, [
            dict(entry.assessment, position=position)
            for position, entry in enumerate(ordered, start + 1)
        ]


def live_recommendations(engine, settings, job_id, page, actor):
    """Rank eligible candidates and record the visible page for feedback."""
    started = perf_counter()
    counts = FunnelCounts()
    with _current_inputs(engine, settings, job_id) as (
        connection,
        header,
        requirements,
        lanes,
        expansions,
    ):
        now = database_now(connection)
        upper = connection.scalar(select(func.max(talent.c.id))) or 0
        criteria = _recommendation_criteria(
            requirements, expansions=expansions, header=header
        )
        effective = _has_match_inputs(header, criteria)
        ranking = _RankedPage(page.page_no, page.page_size)
        if effective:
            for assessment in _live_pool(
                connection,
                header,
                requirements,
                criteria,
                lanes,
                upper,
                now.date(),
                enabled=settings.recommendation_funnel_enabled,
                counts=counts,
            ):
                ranking.add(assessment)
        page_no, ranked_rows = ranking.page()
        window = _new_window(
            connection, header, LIVE_WINDOW_SIZE, actor, now, upper, scanned=True
        )
        visible = _store_assessments(connection, window, ranked_rows, now.date(), actor)
        if visible:
            m = recommend_match.c
            connection.execute(
                update(recommend_match)
                .where(
                    m.id.in_([row["match_id"] for row in visible]),
                    m.first_recommended_at.is_(None),
                )
                .values(first_recommended_at=now)
            )
        return LiveRecommendationPage(
            id=str(window["id"]),
            job_id=str(job_id),
            title=header["title"],
            size=LIVE_WINDOW_SIZE,
            items=window_candidates(
                connection, visible, now.date(), archived=False, live_feedback=True
            ),
            total=ranking.total,
            funnel=counts.result(started),
            page_no=page_no,
            page_size=page.page_size,
            has_more=page_no * page.page_size < ranking.total,
            scan_complete=True,
            can_refill=False,
            has_effective_criteria=effective,
            has_qualification_rules=any(rule.required for rule in criteria),
            criteria=summarize_criteria(
                criteria, header.get("occupational_target"), requirements=requirements
            ),
            facet_version=window["facet_version"],
            lexicon_version=window["lexicon_version"],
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
        lanes = (
            _recall_lanes(settings, requirements, expansions, job_context=header)
            if _has_match_inputs(
                header,
                _recommendation_criteria(
                    requirements, expansions=expansions, header=header
                ),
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
                expansions=expansions,
                enabled=settings.recommendation_funnel_enabled,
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
                _recommendation_criteria(
                    requirements, expansions=expansions, header=header
                ),
                now,
                actor,
                requirements,
            )
            window = _read_window(connection, window_id)
        return _response(connection, window, header, now, requirements=requirements)
