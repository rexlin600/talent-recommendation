"""Review a same-source reparse without letting it overwrite an edited job."""

from app.common.enums.job_enums import JobParseStatus, JobStatus
from app.common.util.text_util import scrub
from app.core.search.events import search_transaction
from app.dao.job.archive import JobDAO
from app.dao.system.operations import write_operation_log
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.schemas.job.archive import JobProfileFields, JobWorkTimeFields
from app.schemas.parsing.request import ResolveJobParseReview
from app.schemas.parsing.response import (
    JobParseCancelled,
    JobParseDifference,
    JobParseReview,
    JobParseReviewResult,
)
from app.services.job.archive_write import materialize_current
from app.services.job.parsing.values import snapshot_value


def cancel(engine, job_id: int, task_id: int, actor: str) -> JobParseCancelled:
    with search_transaction(engine) as conn:
        if JobDAO(conn).cancel_attempt(job_id, task_id, actor):
            write_operation_log(
                conn, "job", job_id, action="cancel_job_parse", actor=actor
            )
    return JobParseCancelled(task_id=str(task_id))


def _read_pending(dao: JobDAO, job_id: int, *, lock: bool = False):
    head = dao.get(job_id, lock=lock)
    if head is None:
        raise BusinessError(ErrorCode.NOT_FOUND, "岗位不存在。")
    candidate = (
        dao.latest_source_attempt(job_id, head.current_input_id)
        if head.current_input_id
        else None
    )
    if (
        candidate is None
        or candidate.status != JobParseStatus.SUCCEEDED
        or not isinstance(candidate.parsed_json, dict)
        or candidate.parsed_json.get("archive_review") != "pending"
    ):
        raise BusinessError(ErrorCode.NOT_FOUND, "当前岗位没有待复核的解析结果。")
    return head, candidate


def _display(value):
    if isinstance(value, str):
        return scrub(value)
    if isinstance(value, list):
        return [_display(row) for row in value]
    if isinstance(value, dict):
        return {
            key: _display(item)
            for key, item in value.items()
            if not key.endswith("_ciphertext")
        }
    return value


def _changes(dao, job_id, candidate) -> list[JobParseDifference]:
    archived = dao.read_current_fact(job_id, include_recruiting_contacts=True) or {
        "profile": {},
        "details": {},
    }
    profile, sections = dao.normalize_profile_sections(
        candidate.parsed_json["profile"], candidate.parsed_json["details"]
    )
    changes = []
    for key in sorted(profile.keys() | archived["profile"].keys()):
        if key in {"parse_snapshot_id", "qualification_text"} or key not in profile:
            continue
        before, after = (
            snapshot_value(archived["profile"].get(key)),
            snapshot_value(profile[key]),
        )
        if before != after:
            changes.append(
                JobParseDifference(
                    field=key, current=_display(before), proposed=_display(after)
                )
            )
    for key in sorted(sections.keys() | archived["details"].keys()):
        if key == "job_contact":
            current = len(archived["details"].get(key, ()))
            proposed = len(sections.get(key, ()))
            # Contacts are intentionally not disclosed in a review preview.
            if current or proposed:
                changes.append(
                    JobParseDifference(field=key, current=current, proposed=proposed)
                )
            continue
        incoming = sections.get(key, [])
        previous = archived["details"].get(key, [])
        columns = set().union(*(item.keys() for item in incoming))
        before = snapshot_value(
            [{col: item.get(col) for col in columns} for item in previous]
        )
        after = snapshot_value(incoming)
        if before != after:
            changes.append(
                JobParseDifference(
                    field=key, current=_display(before), proposed=_display(after)
                )
            )
    return changes


def review(engine, job_id: int) -> JobParseReview:
    with engine.connect() as conn:
        dao = JobDAO(conn)
        head, candidate = _read_pending(dao, job_id)
        return JobParseReview(
            task_id=str(candidate.id),
            edit_token=head.change_token,
            can_apply=head.status != JobStatus.RECRUITING,
            changes=_changes(dao, job_id, candidate),
        )


def _restore_payload(payload):
    fields = JobProfileFields.model_validate(payload["profile"]).model_dump(
        exclude_unset=True
    )
    details = dict(payload["details"])
    if "job_work_time" in details:
        details["job_work_time"] = [
            JobWorkTimeFields.model_validate(row).model_dump(exclude_unset=True)
            for row in details["job_work_time"]
        ]
    return fields, details


def resolve(
    engine, job_id: int, body: ResolveJobParseReview, actor: str
) -> JobParseReviewResult:
    with search_transaction(engine) as conn:
        dao = JobDAO(conn)
        head, candidate = _read_pending(dao, job_id, lock=True)
        if (
            candidate.id != int(body.task_id)
            or head.change_token != body.expected_edit_token
        ):
            raise BusinessError(
                ErrorCode.VERSION_CONFLICT,
                "岗位档案或解析结果已变化，请重新查看后复核。",
            )
        payload = candidate.parsed_json
        if body.decision == "apply":
            if head.status == JobStatus.RECRUITING:
                raise BusinessError(
                    ErrorCode.VERSION_CONFLICT, "请先暂停招聘，再采纳新的解析结果。"
                )
            fields, details = _restore_payload(payload)
            materialize_current(
                dao, job_id, candidate.id, actor, fields=fields, details=details
            )
        dao.set_parse_review_decision(
            candidate.id, payload | {"archive_review": body.decision}, actor
        )
        write_operation_log(
            conn,
            "job",
            job_id,
            action="review_job_parse",
            reason=body.decision,
            actor=actor,
        )
    return JobParseReviewResult(task_id=body.task_id, decision=body.decision)
