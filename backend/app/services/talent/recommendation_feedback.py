"""Record operator feedback against the actual versions shown in a window."""

from collections import defaultdict

from sqlalchemy import and_, select, update

from app.common.enums.recommendation_enums import (
    MATCH_MODEL_VERSION,
    RecommendationDecision,
)
from app.common.util.database_util import database_now, inserted
from app.common.util.datetime_util import api_time
from app.common.util.resume_profile_util import redact_resume_text
from app.dao.portrait_jobs import (
    current_portrait_token,
    lock_current_job,
    visible_window_owner,
)
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.models.recommendation import (
    recommend_match,
    recommend_match_feedback,
    recommend_match_item,
    recommend_window,
    recommend_window_item,
)
from app.schemas.recommendation import RecommendationFeedback
from app.services.concepts import current_lexicon_version
from app.services.talent.profile_visibility import current_publications
from app.services.talent.search_projection import candidate_rows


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


def record_feedback(engine, window_id, talent_id, body, actor):
    feedback, window, item = (
        recommend_match_feedback,
        recommend_window.c,
        recommend_window_item.c,
    )
    key = str(body.request_key)
    requirement_id = int(body.requirement_id) if body.requirement_id else None
    reason = redact_resume_text(body.reason)
    with engine.begin() as connection:
        result = (
            connection.execute(
                select(
                    item.id,
                    item.talent_id,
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
            .mappings()
            .one_or_none()
        )
        if result is None:
            raise BusinessError(ErrorCode.NOT_FOUND, "未找到该次推荐记录")
        now = database_now(connection)
        current = current_publications(
            connection,
            candidate_rows(connection, now.date(), owners=(talent_id,)),
            for_directory=True,
        )
        if (
            not current
            or current[talent_id]["profile_version"] != result["profile_version"]
        ):
            raise BusinessError(
                ErrorCode.VERSION_CONFLICT, "人才画像或推荐授权已变更，请刷新"
            )
        previous = (
            connection.execute(
                select(feedback).where(
                    feedback.c.window_item_id == result["id"],
                    feedback.c.request_key == key,
                )
            )
            .mappings()
            .one_or_none()
        )
        if previous:
            if any(
                previous[name] != value
                for name, value in {
                    "kind": body.kind,
                    "verdict": body.verdict,
                    "requirement_id": requirement_id,
                    "reason": reason,
                    "created_by": actor,
                }.items()
            ):
                raise BusinessError(
                    ErrorCode.VERSION_CONFLICT, "该编号已用于不同的反馈"
                )
            return _feedback(previous)
        lock_current_job(connection, result["job_id"], result["job_facts_token"])
        if (
            result["replacement_window_id"]
            or result["model_version"] != MATCH_MODEL_VERSION
            or current_portrait_token(
                connection, result["job_id"], result["job_facts_token"]
            )
            != result["job_portrait_token"]
            or current_lexicon_version(connection) != result["lexicon_version"]
        ):
            raise BusinessError(
                ErrorCode.VERSION_CONFLICT, "推荐依据已更新，请查看新窗口后反馈"
            )
        if requirement_id is not None:
            details = recommend_match_item.c
            if (
                connection.scalar(
                    select(details.id).where(
                        details.window_item_id == result["id"],
                        details.requirement_id == requirement_id,
                    )
                )
                is None
            ):
                raise BusinessError(
                    ErrorCode.INVALID_REQUEST, "此条件不在该次对照结果内"
                )
        identifier = inserted(
            connection,
            feedback,
            window_item_id=result["id"],
            request_key=key,
            kind=body.kind,
            verdict=body.verdict,
            requirement_id=requirement_id,
            reason=reason,
            created_by=actor,
        )
        if body.kind == "fit":
            connection.execute(
                update(recommend_match)
                .where(
                    recommend_match.c.id == result["match_id"],
                )
                .values(
                    fit_verdict=body.verdict,
                    feedback_reason=reason,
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
