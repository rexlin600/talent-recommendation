"""Map resume workflow rows to API response schemas."""

import re
from datetime import date, datetime

from app.common.constants.database_constants import DATABASE_TIME_ZONE
from app.common.enums.resume_enums import ParseStatus, ResumeStatus
from app.common.enums.talent_enums import BindingMethod
from app.common.util.datetime_util import api_time
from app.common.util.resume_profile_util import (
    decode_education_flag,
    is_salutation,
    redact_resume_text,
)
from app.schemas.resume.response import (
    ParseAttempt,
    ResumeEducationPreview,
    ResumeItem,
    ResumeStageConsumption,
    ResumeWorkPreview,
    TalentConstructionPath,
    TalentOutcome,
)


def talent_outcome(bind_reason: object) -> TalentOutcome | None:
    value = bind_reason.get("outcome") if isinstance(bind_reason, dict) else None
    return value if value in ("new", "existing") else None


def talent_construction_path(
    status: ResumeStatus,
    confirmed: bool,
    bind_method: int | None,
    bind_reason: object,
) -> TalentConstructionPath | None:
    if status == ResumeStatus.FAILED or not confirmed:
        return None
    if bind_method == BindingMethod.MANUAL:
        return "manual_review"
    if bind_method == BindingMethod.AUTOMATIC:
        outcome = talent_outcome(bind_reason)
        if outcome == "new":
            return "auto_new"
        if outcome == "existing":
            return "secondary_confirmation"
    return None


def parse_attempt_response(row) -> ParseAttempt:
    return ParseAttempt(
        id=str(row["id"]),
        attempt_no=row["attempt_no"],
        status=row["status"],
        has_snapshot=row.get("has_snapshot"),
        parser_version=row["parser_version"],
        created_at=api_time(row["created_at"]),
        started_at=api_time(row["started_at"]),
        finished_at=api_time(row["finished_at"]),
        failure_code=row["failure_code"],
        failure_reason=redact_resume_text(row["failure_reason"]),
    )


def _age_on(
    year: int | None, month: int | None, day: int | None, today: date
) -> int | None:
    if year is None or month is None:
        return None
    try:
        birthday = date(year, month, day if day is not None else 1)
    except ValueError:
        return None
    if birthday > today:
        return None
    if day is None:
        return today.year - year - (today.month < month)
    return today.year - year - ((today.month, today.day) < (month, day))


_ISSUE_SOURCE_REFERENCE = re.compile(
    r"(?i)[a-z][a-z0-9+.-]*://|[a-z]:[\\/]|\\\\|(?<![/a-z0-9_])(?:~|\.\.?)?/\S"
    r"|[\w.-]+[\\/][\w.-]+[\\/][\w.-]+|(?:原文|raw\s+text)\s*[:：]"
)


def _safe_issue(reason) -> str | None:
    if not isinstance(reason, str) or not (value := reason.strip()):
        return None
    if _ISSUE_SOURCE_REFERENCE.search(value):
        return None
    return redact_resume_text(value)


def resume_issue(row) -> str | None:
    status = row["status"]
    if status == ResumeStatus.PENDING and row["parse_status"] == ParseStatus.PENDING:
        return _safe_issue(row["parse_issue"])
    if status == ResumeStatus.FAILED:
        if row.get("invalid_reason"):
            reason = _safe_issue(row["invalid_reason"])
            return f"无效简历，{reason}" if reason else "无效简历"
        if row.get("parse_status") == ParseStatus.CANCELLED:
            return "已取消解析，可重新解析。"
        return _safe_issue(row.get("parse_issue")) or "未能解析简历，请检查原文后重试。"
    return None


def _stage_consumption(row, prefix: str) -> ResumeStageConsumption | None:
    started_at = api_time(row.get(f"{prefix}_started_at"))
    if started_at is None:
        return None
    return ResumeStageConsumption(
        started_at=started_at,
        finished_at=api_time(row.get(f"{prefix}_finished_at")),
        **(row.get(f"{prefix}_token_usage") or {}),
    )


def _identity_review_hint(row, conflict):
    if not row.get("identity_review_pending"):
        return None
    if conflict:
        return conflict.label
    if not row["identity_match_allowed"]:
        return "未开启身份比对"
    reasons = []
    if not (row["name"] or "").strip():
        reasons.append("缺少姓名")
    elif is_salutation(row["name"]):
        reasons.append("仅有称谓")
    if not row["contact_count"]:
        reasons.append("缺少有效联系方式")
    return "、".join(reasons) or "请核对归属证据"


def resume_item_response(
    row, *, education=(), work=(), today: date | None = None, identity_conflict=None
) -> ResumeItem:
    parsed_at = row["parsed_at"]
    birth_year = row["birth_year"]
    if birth_year is not None and not 1900 <= birth_year <= 2100:
        birth_year = None
    age = _age_on(
        birth_year,
        row["birth_month"],
        row["birth_day"],
        today or datetime.now(DATABASE_TIME_ZONE).date(),
    )
    education_preview = [
        ResumeEducationPreview(
            **{
                key: decode_education_flag(entry.get(key))
                if key == "is_ongoing"
                else entry.get(key)
                for key in ResumeEducationPreview.model_fields
            }
        )
        for entry in education
    ]
    work_preview = [
        ResumeWorkPreview(
            **{key: entry.get(key) for key in ResumeWorkPreview.model_fields}
        )
        for entry in work
    ]
    top_education = education_preview[0] if education_preview else None
    recent_work = work_preview[0] if work_preview else None
    return ResumeItem(
        id=str(row["id"]),
        status=row["status"],
        channel_code=row["channel_code"],
        platform_code=row["platform_code"],
        ingest_method=row["ingest_method"],
        name=row["name"],
        identity_conflict=identity_conflict,
        identity_review_pending=bool(row.get("identity_review_pending")),
        identity_review_hint=_identity_review_hint(row, identity_conflict),
        current_location=row["current_location"],
        gender_code=row["gender_code"],
        age=age,
        work_duration_years=row.get("work_duration_years"),
        birth_year=birth_year,
        work_duration_months=row["work_duration_months"],
        education_level=top_education.education_level if top_education else None,
        education_count=education[0]["preview_count"] if education else 0,
        work_count=work[0]["preview_count"] if work else 0,
        education_preview=education_preview,
        work_preview=work_preview,
        school=top_education.school_name if top_education else None,
        degree=top_education.degree_name if top_education else None,
        company=recent_work.company_name if recent_work else None,
        position=recent_work.position_title if recent_work else None,
        file_name=row["file_name"],
        file_extension=row["file_extension"],
        file_available=bool(row["file_id"]),
        confirmed_at=api_time(row["confirmed_at"]),
        created_at=api_time(row["created_at"]),
        updated_at=api_time(row["updated_at"]),
        parsed_at=api_time(parsed_at),
        parse_completed_at=api_time(parsed_at)
        if row["parse_status"] == ParseStatus.SUCCEEDED
        else None,
        parse_consumption=_stage_consumption(row, "parse"),
        mapping_consumption=_stage_consumption(row, "mapping"),
        issue=resume_issue(row),
        talent_outcome=talent_outcome(row.get("bind_reason"))
        if row["status"] != ResumeStatus.FAILED
        else None,
        talent_construction_path=talent_construction_path(
            row["status"],
            row["confirmed_at"] is not None,
            row.get("bind_method"),
            row.get("bind_reason"),
        ),
    )
