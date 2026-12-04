"""Find eligible candidates, publish a window, and refill vacancies from its base pool."""

from concurrent.futures import ThreadPoolExecutor

from sqlalchemy import func, select, update
from sqlalchemy.dialects.mysql import insert

from app.common.enums.talent_enums import ProfileState
from app.common.util.database_util import actor_fields, database_now, inserted
from app.dao.portrait_jobs import lock_current_job, read_job_requirements
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.models.recommendation import (
    recommend_window,
    recommend_window_item,
    talent_job_match,
)
from app.models.system import sys_talent_search_refresh
from app.models.talent import talent
from app.schemas.recommendation import RecommendationCandidate, RecommendationWindow
from app.services.talent.job_fit import (
    catalog_criteria,
    compare_criteria,
    published_work_evidence,
)
from app.services.talent.profile import read_current_profile
from app.services.talent.profile_visibility import current_publications
from app.services.talent.search_projection import candidate_rows, lexical_candidates
from app.services.talent.vector_recall import vector_candidates

MODEL_VERSION = "evidence-match-v2"
_BATCH_SIZE = 120
_CANDIDATE_CATALOGS = {
    1: "skill",
    2: "skill",
    3: "skill",
    4: "language",
    5: "certificate",
    6: "industry",
    7: "function",
    8: "skill",
    9: "major",
}


def _search_input(requirements):
    preferred = [row for row in requirements if not row["effective_must_have"]]
    terms = list(dict.fromkeys(row["requirement_name"] for row in preferred))[:20]
    concepts = {
        f"{_CANDIDATE_CATALOGS[row['requirement_type']]}:{code}"
        for row in preferred
        if row["requirement_type"] in _CANDIDATE_CATALOGS
        and (code := row["concept_code"] or row["certificate_id"])
    }
    return terms, concepts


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


def _fit_intent(portrait, header):
    facts = portrait.occupational_facts
    if not facts:
        return "unknown", [], None
    aligned, different = [], []
    for intent in facts.job_intent_options:
        tests = {}
        for name, own, job in (
            (
                "岗位",
                intent.role and intent.role.concept_code,
                header["title_concept_code"],
            ),
            (
                "地点",
                intent.location and intent.location.code,
                header["work_city_code"],
            ),
            (
                "行业",
                intent.industry and intent.industry.concept_code,
                header["industry_concept_code"],
            ),
        ):
            if own and job:
                tests[name] = own == job
        salary = intent.salary
        if (
            salary
            and salary.currency
            and salary.period
            and salary.currency == header["salary_currency"]
            and salary.period == header["salary_period"]
        ):
            if (
                salary.min is not None
                and header["salary_max"] is not None
                and salary.min > header["salary_max"]
            ) or (
                salary.max is not None
                and header["salary_min"] is not None
                and salary.max < header["salary_min"]
            ):
                tests["薪资"] = False
            elif all(
                value is not None
                for value in (
                    salary.min,
                    salary.max,
                    header["salary_min"],
                    header["salary_max"],
                )
            ):
                tests["薪资"] = True
        conflicts = [key for key, value in tests.items() if not value]
        if conflicts:
            different.append((conflicts, intent.source))
        elif tests:
            aligned.append((list(tests), intent.source))
    if aligned:
        fields, source = max(aligned, key=lambda item: len(item[0]))
        return "aligned", fields, source
    if different and len(different) == len(facts.job_intent_options):
        fields, source = min(different, key=lambda item: len(item[0]))
        return "different", fields, source
    return "unknown", [], None


def _save_match(connection, window, row, portrait, header, results, actor):
    table = talent_job_match
    verified = [
        item for item in results if not item.required and item.state == "supported"
    ]
    preference_groups = {
        item.experience_group for item in verified if item.experience_group
    }
    preference_groups.difference_update(
        item.experience_group
        for item in results
        if not item.required and item.state != "supported"
    )
    verified = [
        item
        for item in verified
        if not item.experience_group or item.experience_group in preference_groups
    ]
    preferred_count = len(preference_groups) + sum(
        item.experience_group is None for item in verified
    )
    intent, fields, intent_source = _fit_intent(portrait, header)
    detail = {
        "requirements": [
            item.model_dump(mode="json", by_alias=True) for item in results
        ],
        "intent_status": intent,
        "intent_fields": fields,
        "intent_source": intent_source.model_dump(
            mode="json", by_alias=True, exclude={"snippet"}
        )
        if intent_source
        else None,
    }
    score = (
        min(99, preferred_count)
        + {"aligned": 100, "unknown": 0, "different": -100}[intent]
    )
    statement = insert(table).values(
        job_id=window["job_id"],
        job_version=window["job_version"],
        talent_id=row["id"],
        profile_version=row["profile_version"],
        model_version=window["model_version"],
        score=score,
        reason_summary=(
            "；".join(item.observation for item in verified)[:1000]
            or "已通过岗位硬条件核验"
        ),
        score_detail=detail,
        **actor_fields(actor),
    )
    connection.execute(statement.on_duplicate_key_update(id=table.c.id))
    return connection.scalar(
        select(table.c.id).where(
            table.c.job_id == window["job_id"],
            table.c.talent_id == row["id"],
            table.c.job_version == window["job_version"],
            table.c.profile_version == row["profile_version"],
            table.c.model_version == window["model_version"],
            table.c.is_deleted == 0,
        )
    )


def _evaluate(connection, window, rows, header, criteria, today, actor):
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
            if (months is not None and any(rule.kind == "years" for rule in criteria))
            else []
        )
        results = compare_criteria(
            portrait, criteria, months, today, strict=True, work_evidence=proof
        )
        hard = {result.state for result in results if result.required}
        match_id = None
        if "gap" in hard:
            decision = "excluded"
        elif "unknown" in hard:
            decision = "unknown"
        else:
            decision = "eligible"
            match_id = _save_match(
                connection, window, row, portrait, header, results, actor
            )
        connection.execute(
            recommend_window_item.insert().values(
                window_id=window["id"],
                talent_id=owner,
                match_id=match_id,
                decision=decision,
            )
        )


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
                i.decision == "eligible",
                m.is_deleted == 0,
                m.status != 5,
            )
            .order_by(m.score.desc(), m.talent_id)
        )
        .mappings()
        .all()
    )
    candidates = candidate_rows(
        connection, now.date(), owners=tuple(row["talent_id"] for row in rows)
    )
    publications = current_publications(connection, candidates, for_directory=True)
    return [
        row
        for row in rows
        if (live := publications.get(row["talent_id"]))
        and live["profile_version"] == row["profile_version"]
    ]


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


def _advance(connection, window, header, criteria, now, actor, lanes=()):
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
        _evaluate(connection, window, rows, header, criteria, today, actor)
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
                i.decision.in_(("unknown", "excluded")),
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
            unknown_count=counts.get("unknown", 0),
            excluded_count=counts.get("excluded", 0),
        )
    )


def _response(connection, window, header, now):
    matches = _live_matches(connection, window, now)
    visible = sorted(
        (row for row in matches if row["position"] is not None),
        key=lambda row: row["position"],
    )
    return RecommendationWindow(
        id=str(window["id"]),
        job_id=str(window["job_id"]),
        job_version=window["job_version"],
        title=header["title"],
        size=window["window_size"],
        unknown_count=window["unknown_count"],
        excluded_count=window["excluded_count"],
        has_more=not window["scan_complete"] or len(matches) > len(visible),
        items=[
            RecommendationCandidate(
                match_id=str(row["match_id"]),
                talent_id=str(row["talent_id"]),
                position=row["position"],
                profile_version=row["profile_version"],
                score=row["score"],
                reason=row["reason_summary"],
                requirements=row["score_detail"]["requirements"],
                intent_status=row["score_detail"].get("intent_status", "unknown"),
                intent_fields=row["score_detail"].get("intent_fields", []),
            )
            for row in visible
        ],
    )


def open_window(engine, settings, job_id, job_version, size, actor):
    with engine.connect() as connection:
        _, requirements = read_job_requirements(connection, job_id, job_version)
    terms, concepts = _search_input(requirements)
    if terms and settings.recommendation_vector_enabled:
        with ThreadPoolExecutor(max_workers=2) as workers:
            lexical = workers.submit(lexical_candidates, settings, terms, concepts)
            semantic = workers.submit(vector_candidates, settings, terms)
            lanes = lexical.result(), semantic.result()
    else:
        lanes = (lexical_candidates(settings, terms, concepts),)
    with engine.begin() as connection:
        lock_current_job(connection, job_id, job_version)
        header, requirements = read_job_requirements(connection, job_id, job_version)
        upper = connection.scalar(select(func.max(talent.c.id))) or 0
        window_id = inserted(
            connection,
            recommend_window,
            job_id=job_id,
            job_version=job_version,
            model_version=MODEL_VERSION,
            upper_talent_id=upper,
            window_size=size,
            **actor_fields(actor),
        )
        now = database_now(connection)
        _advance(
            connection,
            _read_window(connection, window_id),
            header,
            list(catalog_criteria(header, requirements)),
            now,
            actor,
            lanes,
        )
        return _response(connection, _read_window(connection, window_id), header, now)


def read_window(engine, window_id, *, actor=None):
    with engine.begin() as connection:
        window = _read_window(connection, window_id, lock=actor is not None)
        if actor is not None:
            lock_current_job(connection, window["job_id"], window["job_version"])
        header, requirements = read_job_requirements(
            connection, window["job_id"], window["job_version"]
        )
        now = database_now(connection)
        if actor is not None:
            if window["model_version"] != MODEL_VERSION:
                raise BusinessError(
                    ErrorCode.VERSION_CONFLICT, "推荐规则已更新，请重新生成推荐"
                )
            _advance(
                connection,
                window,
                header,
                list(catalog_criteria(header, requirements)),
                now,
                actor,
            )
            window = _read_window(connection, window_id)
        return _response(connection, window, header, now)
