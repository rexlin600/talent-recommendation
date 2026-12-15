"""Record operator feedback against the actual versions shown in a window."""

from collections import defaultdict

from sqlalchemy import Engine, and_, select, update

from app.common.enums.recommendation_enums import (
    MATCH_MODEL_VERSION,
    RecommendationDecision,
)
from app.common.util.database_util import database_now, inserted, one
from app.common.util.datetime_util import api_time
from app.common.util.resume_profile_util import redact_resume_text
from app.dao.job.published import (
    current_portrait_token,
    lock_current_job,
    lock_window_job,
    visible_window_owner,
)
from app.dao.knowledge.catalog import current_lexicon_version
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.models.recommendation import (
    recommend_match,
    recommend_match_feedback,
    recommend_match_item,
    recommend_window,
    recommend_window_item,
)
from app.schemas.recommendation.workspace import (
    RecommendationFeedback,
    RecommendationFeedbackInput,
)
from app.services.recommendation.search_projection import candidate_rows
from app.services.talent.profile.visibility import current_publications


def _feedback(row):
    return RecommendationFeedback(
        id=str(row["id"]),
        kind=row["kind"],
        requirement_id=str(row["requirement_id"])
        if row["requirement_id"] is not None
        else None,
        verdict=row["verdict"],
        reason=row["reason"],
        created_at=api_time(row["created_at"]),
    )


def feedback_by_item(connection, window_item_ids):
    if not window_item_ids:
        return {}
    feedback = recommend_match_feedback
    rows = connection.execute(
        select(feedback)
        .where(feedback.c.window_item_id.in_(window_item_ids))
        .order_by(feedback.c.id)
    ).mappings()
    grouped = defaultdict(list)
    for row in rows:
        grouped[row["window_item_id"]].append(_feedback(row))
    return grouped


def feedback_by_match(connection, match_ids):
    """Keep feedback visible across pages evaluated against the same published basis."""
    if not match_ids:
        return {}
    item, feedback = recommend_window_item.c, recommend_match_feedback.c
    rows = connection.execute(
        select(item.match_id, recommend_match_feedback)
        .select_from(
            recommend_window_item.join(
                recommend_match_feedback, feedback.window_item_id == item.id
            )
        )
        .where(item.match_id.in_(match_ids))
        .order_by(feedback.id)
    ).mappings()
    grouped = defaultdict(list)
    for row in rows:
        grouped[row["match_id"]].append(_feedback(row))
    return grouped


def _lock_displayed_item(connection, window_id, talent_id):
    item = recommend_window_item.c
    window = recommend_window.c
    statement = (
        select(
            item.id,
            item.profile_version,
            item.match_id,
            window.job_id,
            window.job_facts_token,
            window.job_portrait_token,
            window.lexicon_version,
            window.model_version,
            window.replacement_window_id,
        )
        .select_from(
            recommend_window_item.join(
                recommend_window, item.window_id == window.id
            ).join(
                recommend_match,
                and_(
                    recommend_match.c.id == item.match_id,
                    recommend_match.c.job_id == window.job_id,
                    recommend_match.c.talent_id == item.talent_id,
                    recommend_match.c.profile_version == item.profile_version,
                ),
            )
        )
        .where(
            window.id == window_id,
            window.is_deleted == 0,
            visible_window_owner(window.job_id),
            item.talent_id == talent_id,
            item.decision == RecommendationDecision.ELIGIBLE,
            item.position > 0,
            recommend_match.c.is_deleted == 0,
        )
        .with_for_update()
    )
    result = one(connection, statement)
    if result is None:
        raise BusinessError(ErrorCode.NOT_FOUND, "未找到该次推荐记录")
    return result


def _validate_feedback_basis(connection, item, requirement_id):
    lock_current_job(connection, item["job_id"], item["job_facts_token"])
    if (
        item["replacement_window_id"]
        or item["model_version"] != MATCH_MODEL_VERSION
        or current_portrait_token(connection, item["job_id"], item["job_facts_token"])
        != item["job_portrait_token"]
        or current_lexicon_version(connection) != item["lexicon_version"]
    ):
        raise BusinessError(
            ErrorCode.VERSION_CONFLICT, "推荐依据已更新，请查看新窗口后反馈"
        )
    if requirement_id is not None:
        details = recommend_match_item.c
        if (
            connection.scalar(
                select(details.id).where(
                    details.window_item_id == item["id"],
                    details.requirement_id == requirement_id,
                )
            )
            is None
        ):
            raise BusinessError(ErrorCode.INVALID_REQUEST, "此条件不在该次对照结果内")


def record_feedback(
    engine: Engine,
    window_id: int,
    talent_id: int,
    body: RecommendationFeedbackInput,
    actor: str,
) -> RecommendationFeedback:
    """Record feedback once per request key under the displayed item's row lock."""
    feedback = recommend_match_feedback
    key = str(body.request_key)
    requirement_id = int(body.requirement_id) if body.requirement_id else None
    values = {
        "kind": body.kind,
        "verdict": body.verdict,
        "requirement_id": requirement_id,
        "reason": redact_resume_text(body.reason),
        "created_by": actor,
    }
    with engine.begin() as connection:
        lock_window_job(connection, window_id)
        item = _lock_displayed_item(connection, window_id, talent_id)
        now = database_now(connection)
        current = current_publications(
            connection,
            candidate_rows(connection, now.date(), owners=(talent_id,)),
            for_directory=True,
        )
        if (
            not current
            or current[talent_id]["profile_version"] != item["profile_version"]
        ):
            raise BusinessError(
                ErrorCode.VERSION_CONFLICT, "人才画像或推荐授权已变更，请刷新"
            )

        # Check current consent before replaying a receipt. A matching replay
        # may still be returned after the job rules for new feedback change.
        previous = one(
            connection,
            select(feedback).where(
                feedback.c.window_item_id == item["id"], feedback.c.request_key == key
            ),
        )
        if previous:
            if any(previous[name] != value for name, value in values.items()):
                raise BusinessError(
                    ErrorCode.VERSION_CONFLICT, "该编号已用于不同的反馈"
                )
            return _feedback(previous)

        _validate_feedback_basis(connection, item, requirement_id)
        identifier = inserted(
            connection, feedback, window_item_id=item["id"], request_key=key, **values
        )
        if body.kind == "fit":
            connection.execute(
                update(recommend_match)
                .where(recommend_match.c.id == item["match_id"])
                .values(
                    fit_verdict=body.verdict,
                    feedback_reason=values["reason"],
                    reviewed_at=now,
                    reviewed_by=actor,
                    updated_by=actor,
                )
            )
        return _feedback(
            connection.execute(select(feedback).where(feedback.c.id == identifier))
            .mappings()
            .one()
        )
