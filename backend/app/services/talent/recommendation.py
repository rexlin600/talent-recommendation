"""Find eligible candidates, publish a window, and refill vacancies from its base pool."""

from concurrent.futures import ThreadPoolExecutor

from sqlalchemy import func, select, update
from sqlalchemy.dialects.mysql import insert

from app.common.enums.job_enums import WorkMode
from app.common.enums.recommendation_enums import (
    RecommendationDecision,
    RecommendationStatus,
)
from app.common.enums.talent_enums import ProfileState
from app.common.util.database_util import actor_fields, database_now, inserted
from app.dao.portrait_jobs import (
    calibrated_portrait_id,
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
)
from app.models.system import sys_talent_search_refresh
from app.models.talent import talent
from app.schemas.job_portrait import PORTRAIT_KIND_DIMENSIONS
from app.schemas.recommendation import RecommendationCandidate, RecommendationWindow
from app.services.job.portrait_rules import calibrated_opportunity, comparable_problem
from app.services.talent.job_fit import (
    catalog_criteria,
    compare_criteria,
    norm,
    published_work_evidence,
    unrestricted_requirement,
)
from app.services.talent.profile import read_current_profile
from app.services.talent.profile_visibility import current_publications
from app.services.talent.search_projection import candidate_rows, lexical_candidates
from app.services.talent.vector_recall import vector_candidates

MODEL_VERSION = "evidence-match-v5"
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
_CANDIDATE_PRIORITY = {
    "required": 0,
    "hard": 1,
    "preferred": 2,
    "requirement": 3,
    "bonus": 4,
}
_PREFERENCE_SCORE = {"preferred": 2, "bonus": 1, None: 1}
_ARRANGEMENTS = {
    "现场": WorkMode.ON_SITE,
    "现场办公": WorkMode.ON_SITE,
    "到岗办公": WorkMode.ON_SITE,
    "坐班": WorkMode.ON_SITE,
    "混合": WorkMode.HYBRID,
    "混合办公": WorkMode.HYBRID,
    "远程": WorkMode.REMOTE,
    "远程办公": WorkMode.REMOTE,
}


def _searchable_terms(requirements):
    for row in requirements:
        if not row.get("enabled", True):
            continue
        rule = row.get("rule")
        terms = (
            [
                term | {"dimension": PORTRAIT_KIND_DIMENSIONS[term["kind"]]}
                for term in rule["terms"]
            ]
            if rule
            else [row]
        )
        for term in terms:
            if (
                term["kind"] in _RECALL_TEXT_KINDS
                and not unrestricted_requirement(term["label"])
                and not comparable_problem(term | {"rule": None})
            ):
                yield term | {"priority": row.get("priority", 2), "tier": row["tier"]}


def _search_input(requirements):
    terms_and_refs = sorted(
        _searchable_terms(requirements),
        key=lambda row: (
            -row["priority"],
            _CANDIDATE_PRIORITY[row["tier"]],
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
    # Existing role signals can still be bound to the function catalog.
    concepts.update(
        f"function:{row['concept_code']}"
        for row in terms_and_refs
        if row["kind"] == "role" and row.get("concept_code")
    )
    return terms, concepts, vector_terms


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
                header["work_city_code"]
                if header.get("work_mode") != WorkMode.REMOTE
                else None,
            ),
            (
                "行业",
                intent.industry and intent.industry.concept_code,
                header["industry_concept_code"],
            ),
        ):
            if own and job:
                tests[name] = own == job
        work_type = header.get("employment_type")
        if work_type in (1, 2, 3, 4) and intent.work_type in (1, 2, 3, 4):
            tests["用工类型"] = intent.work_type == work_type
        work_mode = header.get("work_mode")
        arrangement = _ARRANGEMENTS.get(norm(intent.work_arrangement))
        if work_mode is not None and arrangement:
            tests["办公方式"] = arrangement == work_mode
        start_on = header.get("expected_start_date")
        if (
            start_on
            and intent.available_on
            and min(start_on, intent.available_on) >= today
        ):
            tests["到岗日期"] = intent.available_on <= start_on
        salary = intent.salary
        if (
            salary
            and not salary.flexible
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


def _save_match(connection, window, row, portrait, header, results, today, actor):
    table = talent_job_match
    verified = [
        item
        for item in results
        if not item.required
        and item.tier in _PREFERENCE_SCORE
        and item.state == "supported"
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
    group_score = {}
    priority_hits = [0, 0, 0]
    preference_score = 0
    for item in verified:
        value = (item.priority, _PREFERENCE_SCORE[item.tier])
        if item.experience_group:
            group_score[item.experience_group] = max(
                group_score.get(item.experience_group, (0, 0)), value
            )
        else:
            priority_hits[3 - item.priority] += 1
            preference_score += value[1]
    for priority, weight in group_score.values():
        priority_hits[3 - priority] += 1
        preference_score += weight
    intent, fields, intent_source = _fit_intent(portrait, header, today)
    detail = {
        "requirements": [
            item.model_dump(mode="json", by_alias=True) for item in results
        ],
        "intent_status": intent,
        "priority_hits": priority_hits,
        "intent_fields": fields,
        "intent_source": intent_source.model_dump(
            mode="json", by_alias=True, exclude={"snippet"}
        )
        if intent_source
        else None,
    }
    score = (
        min(99, preference_score)
        + {"aligned": 100, "unknown": 0, "different": -100}[intent]
    )
    statement = insert(table).values(
        job_id=window["job_id"],
        job_facts_token=window["job_facts_token"],
        job_portrait_id=window["job_portrait_id"],
        talent_id=row["id"],
        profile_version=row["profile_version"],
        model_version=window["model_version"],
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
            table.c.job_portrait_id == window["job_portrait_id"],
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
            if (months is not None and any(rule.needs_duration for rule in criteria))
            else []
        )
        results = compare_criteria(
            portrait, criteria, months, today, strict=True, work_evidence=proof
        )
        hard = {result.state for result in results if result.required}
        match_id = None
        if "gap" in hard:
            decision = RecommendationDecision.EXCLUDED
        elif "unknown" in hard:
            decision = RecommendationDecision.UNKNOWN
        else:
            decision = RecommendationDecision.ELIGIBLE
            match_id = _save_match(
                connection, window, row, portrait, header, results, today, actor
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
    priorities = tuple(-count for count in detail.get("priority_hits", (0, 0, 0)))
    return intent, priorities, -row["score"], row["talent_id"]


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


def _response(connection, window, header, now):
    matches = _live_matches(connection, window, now)
    visible = sorted(
        (row for row in matches if row["position"] is not None),
        key=lambda row: row["position"],
    )
    return RecommendationWindow(
        id=str(window["id"]),
        job_id=str(window["job_id"]),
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


def _recall_lanes(settings, requirements):
    terms, concepts, vector_terms = _search_input(requirements)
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
    connection, header, requirements, size, actor, lanes, *, previous_id=None
):
    upper = connection.scalar(select(func.max(talent.c.id))) or 0
    window_id = inserted(
        connection,
        recommend_window,
        job_id=header["job_id"],
        job_facts_token=header["facts_token"],
        job_portrait_id=header["portrait_id"],
        model_version=MODEL_VERSION,
        upper_talent_id=upper,
        window_size=size,
        **actor_fields(actor),
    )
    now = database_now(connection)
    window = _read_window(connection, window_id)
    criteria = list(catalog_criteria(header, requirements))
    effective = calibrated_opportunity(header, requirements)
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
                effective,
                criteria,
                now.date(),
                actor,
            )
    _advance(
        connection,
        window,
        effective,
        criteria,
        now,
        actor,
        lanes,
    )
    return window_id


def open_window(engine, settings, job_id, size, actor):
    with engine.connect() as connection:
        selected, requirements = read_job_requirements(connection, job_id)
    facts_token = selected["facts_token"]
    lanes = _recall_lanes(settings, requirements)
    with engine.begin() as connection:
        lock_current_job(connection, job_id, facts_token)
        header, requirements = read_job_requirements(
            connection, job_id, expected_token=facts_token
        )
        if selected["portrait_id"] != header["portrait_id"]:
            raise BusinessError(
                ErrorCode.VERSION_CONFLICT, "岗位画像已更新，请重新生成推荐。"
            )
        window_id = _build_window(connection, header, requirements, size, actor, lanes)
        return _response(
            connection,
            _read_window(connection, window_id),
            header,
            database_now(connection),
        )


def _resolve_window(engine, settings, window_id):
    # Keep prior windows as history. Link a replacement once per edited version.
    while True:
        with engine.connect() as connection:
            window = _read_window(connection, window_id)
            if replacement := window["replacement_window_id"]:
                window_id = replacement
                continue
            current = calibrated_portrait_id(
                connection, window["job_id"], window["job_facts_token"]
            )
            if current is None or current == window["job_portrait_id"]:
                return window_id
            header, requirements = read_job_requirements(
                connection,
                window["job_id"],
                expected_token=window["job_facts_token"],
            )
        lanes = _recall_lanes(settings, requirements)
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
            if latest["portrait_id"] != header["portrait_id"]:
                continue
            actor = settings.resume_actor
            replacement = _build_window(
                connection,
                latest,
                current_rules,
                window["window_size"],
                actor,
                lanes,
                previous_id=window_id,
            )
            connection.execute(
                update(recommend_window)
                .where(recommend_window.c.id == window_id)
                .values(replacement_window_id=replacement, updated_by=actor)
            )
            return replacement


def read_window(engine, window_id, *, actor=None, settings=None):
    if settings is not None:
        window_id = _resolve_window(engine, settings, window_id)
    with engine.begin() as connection:
        window = _read_window(connection, window_id, lock=actor is not None)
        if actor is not None:
            if (
                window["model_version"] != MODEL_VERSION
                or not window["job_portrait_id"]
            ):
                raise BusinessError(
                    ErrorCode.VERSION_CONFLICT, "推荐依据已更新，请重新生成推荐"
                )
            lock_current_job(connection, window["job_id"], window["job_facts_token"])
        if window["job_portrait_id"]:
            header, requirements = read_job_requirements(
                connection,
                window["job_id"],
                expected_token=window["job_facts_token"],
                portrait_id=window["job_portrait_id"],
            )
        else:
            header = read_current_fact(
                connection, window["job_id"], window["job_facts_token"]
            )
            requirements = []
        now = database_now(connection)
        if actor is not None:
            _advance(
                connection,
                window,
                calibrated_opportunity(header, requirements),
                list(catalog_criteria(header, requirements)),
                now,
                actor,
            )
            window = _read_window(connection, window_id)
        return _response(connection, window, header, now)
