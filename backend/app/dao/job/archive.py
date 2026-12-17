"""Transactional persistence for job intake, archives and publication."""

import re
from collections.abc import Mapping, Sequence
from datetime import datetime

from sqlalchemy import (
    and_,
    case,
    cast,
    delete,
    func,
    insert,
    or_,
    select,
    update,
)
from sqlalchemy.dialects.mysql import BINARY
from sqlalchemy.dialects.mysql import (
    insert as mysql_insert,
)
from sqlalchemy.engine import Connection

from app.common.constants.validation_constants import MAX_SIGNED_ID
from app.common.enums.job_enums import (
    JobIngestMethod,
    JobParseStatus,
    JobQualityStatus,
    JobStatus,
)
from app.common.util.database_util import (
    actor_fields,
    database_now,
    inserted,
    locked_insert,
    one,
)
from app.common.util.datetime_util import database_time
from app.core.search.events import changed
from app.dao.parsing.batches import add_progress
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.models.job import (
    JOB_ARCHIVE_FIELD_TABLES,
    JOB_BASIC_FACT_DEFAULTS,
    job,
    job_basic,
    job_contact,
    job_duty,
    job_interview,
    job_onboarding,
    job_parse_snapshot,
    job_parse_task,
    job_plan,
    job_portrait,
    job_primary_address,
    job_work_address,
    job_work_time,
    primary_job_address_id,
)
from app.models.parsing import ParseBatchType
from app.schemas.job.archive import JobSearch

_SOURCE_FIELDS = {
    "source_url",
    "source_locator",
    "source_updated_at",
    "jd_text",
    "file_id",
    "file_name",
    "mime_type",
    "file_extension",
    "size_bytes",
    "structured_content",
}
_INPUT_FIELDS = tuple(
    sorted(
        (_SOURCE_FIELDS - {"jd_text"})
        | {
            "source_version",
            "source_sequence",
            "ingest_method",
            "received_at",
            "sha256",
        }
    )
)
_ADDRESS_PROJECTIONS = {
    "work_city": job_primary_address.c.work_city,
    "work_city_code": job_primary_address.c.city_code.label("work_city_code"),
}
_INPUT_ID_OFFSET = 2**62
_PROFILE_FIELDS = JOB_ARCHIVE_FIELD_TABLES.keys() | {"valid_until"}
_ARCHIVE_TABLE_FIELDS = {
    table: tuple(
        field for field, owner in JOB_ARCHIVE_FIELD_TABLES.items() if owner is table
    )
    for table in dict.fromkeys(JOB_ARCHIVE_FIELD_TABLES.values())
}
_RECRUITING_FIELDS = (
    "open_headcount",
    "headcount_change_note",
    "recruiting_started_on",
    "recruiting_ends_on",
)
_DETAIL_ORDER = {
    job_work_time.name: "id",
    job_work_address.name: "sort_order",
    job_plan.name: "stage_type",
    job_contact.name: "sort_order",
    job_onboarding.name: "id",
    job_interview.name: "round_no",
}
_DETAILS = {name: job.metadata.tables[name] for name in _DETAIL_ORDER}
_SINGLETON_DETAILS = {job_work_time.name, job_onboarding.name}
_DETAIL_ORDER_BOUNDS = {
    job_work_address.name: (1, 65535),
    job_contact.name: (1, 65535),
    job_interview.name: (0, 65535),
    job_plan.name: (0, 3),
}
_DETAIL_META = {
    "id",
    "job_id",
    "created_by",
    "created_at",
    "updated_by",
    "updated_at",
    "is_deleted",
}
_CONFIRMATION_FIELDS = {"confirmed_by", "confirmed_at", "review_note"}
_DATA_FIELDS = _PROFILE_FIELDS | _CONFIRMATION_FIELDS | _ADDRESS_PROJECTIONS.keys()
_SUMMARY_PROFILE_FIELDS = (
    "title",
    "company_name",
    "source_job_no",
    "salary_min",
    "salary_max",
    "salary_currency",
    "salary_period",
    "benefits",
    "planned_headcount",
    "employment_type",
    "work_mode",
    "urgency",
    "expected_start_date",
)
_UNCHANGED = object()
_ACTIVE_PARSE = (JobParseStatus.PENDING, JobParseStatus.RUNNING)
_USABLE_QUALITY = (JobQualityStatus.PASSED, JobQualityStatus.REVIEW)
_REOPENABLE = (JobStatus.PAUSED, JobStatus.CLOSED)
_RECRUITING_TRANSITIONS = {
    JobStatus.DRAFT: (JobStatus.RECRUITING,),
    JobStatus.RECRUITING: (JobStatus.PAUSED, JobStatus.CLOSED, JobStatus.FILLED),
    JobStatus.PAUSED: (JobStatus.RECRUITING,),
    JobStatus.CLOSED: (JobStatus.RECRUITING,),
    JobStatus.FILLED: (),
}


def _invalid(message):
    return BusinessError(ErrorCode.INVALID_REQUEST, message)


def _conflict(message):
    return BusinessError(ErrorCode.VERSION_CONFLICT, message)


def publication_blocker(row, *, allow_reopen=False) -> str | None:
    """Only the recruiting editor can reopen a paused or closed job."""
    if row.status == JobStatus.RECRUITING:
        return "岗位已在招聘中。"
    if row.status == JobStatus.FILLED:
        return "岗位已满员，不能重新开启。"
    if row.status in _REOPENABLE and not allow_reopen:
        return "请在岗位详情中重新开启招聘。"
    if (
        row.status in (JobStatus.PENDING, JobStatus.PARSING)
        or row.latest_parse_status in _ACTIVE_PARSE
    ):
        return "请等待当前来源解析完成，再发布岗位。"
    if row.latest_parse_status == JobParseStatus.CANCELLED:
        return "解析已取消，请重新解析。"
    if row.latest_parse_status == JobParseStatus.FAILED:
        return "解析失败，请重新解析。"
    if row.latest_parse_status != JobParseStatus.SUCCEEDED:
        return "当前来源尚未解析成功。"
    if row.latest_parse_quality_status not in _USABLE_QUALITY:
        return "最新解析结果未通过质量校验。"
    if row.status != JobStatus.DRAFT and not (
        allow_reopen and row.status in _REOPENABLE
    ):
        return "只有解析成功的草稿可以发布。"
    if not row.has_usable_archive:
        return "暂无当前来源对应的可用档案，请检查岗位来源。"
    if not (row.title or "").strip():
        return "请填写岗位名称后发布。"
    if row.archive_expired:
        return "档案有效期已经截止。"
    return None


def allowed_transitions(row):
    """Expose only manual transitions that can pass the locked write checks."""
    targets = _RECRUITING_TRANSITIONS.get(row.status, ())
    if JobStatus.RECRUITING in targets and publication_blocker(row, allow_reopen=True):
        return ()
    return targets


def _archive_join():
    joined = job.outerjoin(
        job_primary_address, job_primary_address.c.id == primary_job_address_id()
    )
    for table in _ARCHIVE_TABLE_FIELDS:
        joined = joined.outerjoin(
            table, and_(table.c.job_id == job.c.id, table.c.is_deleted == 0)
        )
    return joined


def _detail_fields(name):
    return set(_DETAILS[name].c.keys()) - _DETAIL_META


class JobDAO:
    """Writes use the caller's transaction. Multi-table changes use a savepoint."""

    def __init__(self, connection: Connection):
        self.connection = connection

    def get(self, job_id: int, *, lock: bool = False):
        statement = (
            select(
                job,
                *(table.c[field] for field, table in JOB_ARCHIVE_FIELD_TABLES.items()),
                *(job_basic.c[field] for field in _RECRUITING_FIELDS),
                *_ADDRESS_PROJECTIONS.values(),
            )
            .select_from(_archive_join())
            .where(*self._job_scope(job_id))
        )
        return one(self.connection, statement.with_for_update() if lock else statement)

    def _job_scope(self, job_id):
        return (
            job.c.id == job_id,
            job.c.is_deleted == 0,
        )

    def _lock_job(self, job_id: int):
        row = one(
            self.connection,
            select(job).where(*self._job_scope(job_id)).with_for_update(),
        )
        if row is None:
            raise _conflict("岗位不存在或已删除。")
        return row

    @staticmethod
    def require_archive_editable(head):
        if head.status == JobStatus.RECRUITING:
            raise _conflict("请先暂停招聘，再修改岗位档案或来源。")

    def _field_source_ids(self, job_id):
        row = one(
            self.connection,
            select(
                *(table.c.id.label(table.name) for table in _ARCHIVE_TABLE_FIELDS),
                job_primary_address.c.id.label(job_work_address.name),
            )
            .select_from(_archive_join())
            .where(*self._job_scope(job_id)),
        )
        return {name: value for name, value in row.items() if value is not None}

    def _summary_query(self):
        j = job.c
        snapshot = job_parse_snapshot.alias("latest_job_parse_snapshot")
        parse_item = job_parse_snapshot.c
        current_input = (
            select(parse_item.id)
            .where(
                *self._task_scope(),
                parse_item.job_id == j.id,
                parse_item.input_id == j.current_input_id,
            )
            .correlate(job)
        )
        latest_snapshot_id = (
            current_input.order_by(parse_item.attempt_no.desc())
            .limit(1)
            .scalar_subquery()
        )
        # A retry can succeed while the user retains the earlier, edited archive.
        usable_archive = current_input.where(
            parse_item.id == j.parse_snapshot_id,
            parse_item.status == JobParseStatus.SUCCEEDED,
            parse_item.quality_status.in_(_USABLE_QUALITY),
        ).exists()
        profile_fields = {
            field: JOB_ARCHIVE_FIELD_TABLES[field].c[field]
            for field in _SUMMARY_PROFILE_FIELDS
        } | _ADDRESS_PROJECTIONS
        schedule = job_work_time.c
        duty = job_duty.c
        summary_text = func.coalesce(
            func.nullif(duty.summary_text, ""),
            func.substr(duty.responsibilities[0].as_string(), 1, 100),
        )
        query = (
            select(
                j.id,
                j.status,
                j.change_token.label("edit_token"),
                *(job_basic.c[field] for field in _RECRUITING_FIELDS),
                j.parse_snapshot_id.is_not(None).label("has_archive"),
                usable_archive.label("has_usable_archive"),
                (j.valid_until <= func.current_timestamp(3)).label("archive_expired"),
                j.confirmed_at.is_not(None).label("archive_confirmed"),
                j.current_input_id,
                j.created_at,
                j.updated_at,
                *profile_fields.values(),
                summary_text.label("summary_text"),
                schedule.schedule_text,
                schedule.start_time,
                schedule.end_time,
                j.file_name.label("source_file_name"),
                snapshot.c.status.label("latest_parse_status"),
                snapshot.c.quality_status.label("latest_parse_quality_status"),
            )
            .select_from(
                _archive_join()
                .outerjoin(
                    job_work_time,
                    and_(schedule.job_id == j.id, schedule.is_deleted == 0),
                )
                .outerjoin(
                    snapshot,
                    and_(
                        snapshot.c.id == latest_snapshot_id, snapshot.c.job_id == j.id
                    ),
                )
            )
            .where(j.is_deleted == 0)
        )
        return query, profile_fields

    def summary(self, job_id: int):
        query, _ = self._summary_query()
        return one(self.connection, query.where(job.c.id == job_id))

    def search(self, params: JobSearch):
        query, profile_fields = self._summary_query()
        addresses = job_work_address.c

        def address_contains(term):
            return (
                select(addresses.id)
                .where(
                    addresses.job_id == job.c.id,
                    addresses.is_deleted == 0,
                    or_(
                        addresses.work_city.contains(term, autoescape=True),
                        addresses.location_text.contains(term, autoescape=True),
                        addresses.address_detail.contains(term, autoescape=True),
                    ),
                )
                .correlate(job)
                .exists()
            )

        term = params.q.strip()
        if term:
            query = query.where(
                or_(
                    *(
                        profile_fields[field].contains(term, autoescape=True)
                        for field in ("title", "company_name", "source_job_no")
                    ),
                    address_contains(term),
                    job.c.file_name.contains(term, autoescape=True),
                )
            )
        if city := (params.city or "").strip():
            query = query.where(address_contains(city))
        for field, value in (
            ("employment_type", params.employment_type),
            ("work_mode", params.work_mode),
        ):
            if value is not None:
                query = query.where(profile_fields[field] == value)
        if params.updated_from is not None:
            query = query.where(job.c.updated_at >= database_time(params.updated_from))
        if params.updated_to is not None:
            query = query.where(job.c.updated_at < database_time(params.updated_to))
        grouped = query.with_only_columns(job.c.status, func.count()).group_by(
            job.c.status
        )
        counts = dict.fromkeys(JobStatus, 0)
        for status, count in self.connection.execute(grouped):
            counts[status] = count
        if statuses := params.filtered_statuses:
            query = query.where(job.c.status.in_(statuses))
        rows = list(
            self.connection.execute(
                query.order_by(job.c.updated_at.desc(), job.c.id.desc())
                .offset(params.offset)
                .limit(params.page_size)
            ).mappings()
        )
        return rows, counts

    def _input_projection(self, *, prefer_current: bool, recover_historical_text=False):
        t, j = job_parse_snapshot.c, job.c

        def selected(field, stored=None):
            value = t[stored or field]
            if prefer_current:
                value = case((j.current_input_id == t.input_id, j[field]), else_=value)
            return value

        text = selected("jd_text", "input_text")
        if recover_historical_text:
            history = job_parse_snapshot.alias("input_text_history").c
            saved_text = (
                select(history.input_text)
                .where(
                    history.job_id == t.job_id,
                    history.batch_type == ParseBatchType.JOB,
                    history.input_id == t.input_id,
                    history.is_deleted == 0,
                    history.input_text.is_not(None),
                )
                .order_by(history.attempt_no.desc())
                .limit(1)
                .correlate(job_parse_snapshot)
                .scalar_subquery()
            )
            text = func.coalesce(text, t.input_text, saved_text)

        return (
            select(
                t.input_id.label("id"),
                t.job_id.label("job_id"),
                *(selected(field).label(field) for field in _INPUT_FIELDS),
                text.label("jd_text"),
            )
            .join(job, t.job_id == j.id)
            .where(
                t.input_id > 0,
                t.batch_type == ParseBatchType.JOB,
                t.is_deleted == 0,
                j.is_deleted == 0,
            )
        )

    def _latest_inputs(self, *, prefer_current=True):
        t = job_parse_snapshot.c
        newer = job_parse_snapshot.alias("input_revision").c
        latest = (
            select(newer.id)
            .where(
                newer.job_id == t.job_id,
                newer.batch_type == ParseBatchType.JOB,
                newer.input_id == t.input_id,
                newer.is_deleted == 0,
            )
            .order_by(newer.attempt_no.desc())
            .limit(1)
            .correlate(job_parse_snapshot)
            .scalar_subquery()
        )
        return self._input_projection(
            prefer_current=prefer_current, recover_historical_text=True
        ).where(t.id == latest)

    def sources(self, job_id: int):
        t = job_parse_snapshot.c
        return list(
            self.connection.execute(
                self._latest_inputs()
                .where(t.job_id == job_id)
                .order_by(t.received_at.desc(), t.input_id.desc())
            ).mappings()
        )

    def source_snapshot_texts(self, job_id: int):
        t = job_parse_snapshot.c
        return list(
            self.connection.execute(
                select(t.input_id, t.raw_text)
                .where(
                    *self._task_scope(),
                    t.job_id == job_id,
                    t.status == JobParseStatus.SUCCEEDED,
                    t.raw_text.is_not(None),
                )
                .order_by(t.input_id, t.attempt_no.desc())
            ).mappings()
        )

    def source_attempts(self, job_id: int):
        t = job_parse_snapshot.c
        return list(
            self.connection.execute(
                select(
                    t.id,
                    t.parse_task_id,
                    t.input_id,
                    t.attempt_no,
                    t.status,
                    t.parser_version,
                    t.model_version,
                    t.started_at,
                    t.finished_at,
                    t.failure_code,
                    t.failure_reason,
                    case((t.status == JobParseStatus.SUCCEEDED, t.id)).label(
                        "snapshot_id"
                    ),
                    t.raw_text.label("snapshot_raw_text"),
                    t.parsed_json.label("snapshot_parsed_json"),
                    t.field_confidence.label("snapshot_field_confidence"),
                    t.quality_status.label("snapshot_quality_status"),
                    t.quality_findings.label("snapshot_quality_findings"),
                )
                .where(*self._task_scope(), t.job_id == job_id)
                .order_by(t.input_id, t.attempt_no.desc())
            ).mappings()
        )

    def create_import_batch(
        self,
        batch_key: str | None,
        submitted_at: datetime,
        actor: str,
        *,
        label: str | None = None,
    ) -> int:
        """Allocate the batch before registering its individual source attempts."""
        if batch_key is not None and not batch_key.strip():
            raise _invalid("导入批次键不能为空。")
        return inserted(
            self.connection,
            job_parse_task,
            batch_type=ParseBatchType.JOB,
            batch_key=batch_key,
            batch_label=label,
            submitted_at=submitted_at,
            **actor_fields(actor),
        )

    def _import_batches(self):
        t = job_parse_task.c
        return select(
            t.id,
            t.batch_key,
            t.batch_label.label("label"),
            t.submitted_at.label("created_at"),
        ).where(
            t.batch_type == ParseBatchType.JOB,
            t.is_deleted == 0,
        )

    def import_batch(self, batch_id: int):
        return one(
            self.connection,
            self._import_batches().where(job_parse_task.c.id == batch_id),
        )

    def import_batch_by_key(self, batch_key: str):
        return one(
            self.connection,
            self._import_batches().where(job_parse_task.c.batch_key == batch_key),
        )

    def list_import_batches(self, offset: int, limit: int):
        batches = (
            self._import_batches()
            .where(job_parse_task.c.batch_key.is_not(None))
            .subquery()
        )
        rows = (
            self.connection.execute(
                select(batches)
                .order_by(batches.c.id.desc())
                .offset(offset)
                .limit(limit)
            )
            .mappings()
            .all()
        )
        return rows, self.connection.scalar(select(func.count()).select_from(batches))

    def _batch_scope(self, batch_id: int):
        if self.import_batch(batch_id) is None:
            raise _conflict("解析批次不存在或已删除。")
        return (*self._task_scope(), job_parse_snapshot.c.parse_task_id == batch_id)

    def batch_status(self, batch_id: int) -> dict[int, int]:
        t = job_parse_snapshot.c
        latest = (
            select(
                t.job_id.label("job_id"),
                t.input_id,
                func.max(t.attempt_no).label("attempt_no"),
            )
            .where(*self._batch_scope(batch_id))
            .group_by(t.job_id, t.input_id)
            .subquery()
        )
        query = (
            select(t.status, func.count())
            .join(
                latest,
                and_(
                    t.job_id == latest.c.job_id,
                    t.input_id == latest.c.input_id,
                    t.attempt_no == latest.c.attempt_no,
                ),
            )
            .where(
                t.parse_task_id == batch_id,
                t.batch_type == ParseBatchType.JOB,
                t.is_deleted == 0,
            )
            .group_by(t.status)
        )
        return {status: count for status, count in self.connection.execute(query)}

    def batch_tasks(self, batch_id: int, *, after_id: int = 0, limit: int = 50):
        t = job_parse_snapshot.c
        statement = (
            select(job_parse_snapshot)
            .where(*self._batch_scope(batch_id), t.id > after_id)
            .order_by(t.id)
            .limit(limit)
        )
        return list(self.connection.execute(statement).mappings())

    def batch_for_snapshot(self, snapshot_id: int) -> int | None:
        t = job_parse_snapshot.c
        return self.connection.scalar(
            select(t.parse_task_id).where(*self._task_scope(), t.id == snapshot_id)
        )

    def ingest(
        self,
        source_system: str,
        source_job_key: str,
        source_version: str,
        sha256: str,
        ingest_method: int,
        parser_version: str,
        actor: str,
        *,
        batch_id: int | None = None,
        source_sequence: int | None = None,
        **source_fields,
    ) -> dict:
        if source_fields.keys() - _SOURCE_FIELDS:
            raise _invalid("岗位来源包含无效字段。")
        if not all(
            value.strip()
            for value in (source_system, source_job_key, source_version, parser_version)
        ):
            raise _invalid("岗位来源键、来源版本和解析器版本不能为空。")
        if not re.fullmatch(r"[0-9a-fA-F]{64}", sha256):
            raise _invalid("岗位来源摘要必须为 SHA-256。")
        if not (
            source_fields.get("file_id")
            or source_fields.get("jd_text")
            or source_fields.get("structured_content") is not None
        ):
            raise _invalid("岗位来源必须包含文件、JD 原文或结构化内容。")
        try:
            method = JobIngestMethod(ingest_method)
        except ValueError:
            raise _invalid("岗位接入方式无效。") from None
        digest = sha256.lower()
        t = job_parse_snapshot.c
        with self.connection.begin_nested():
            identity = {
                "source_system": source_system,
                "source_job_key": source_job_key,
            }
            locked_insert(self.connection, job, **identity, **actor_fields(actor))
            parent = one(
                self.connection, select(job).filter_by(**identity).with_for_update()
            )
            if parent.is_deleted:
                raise _conflict("该来源已归属于删除的岗位。")
            if parent.current_input_id is None:
                for table in (job_basic, job_portrait):
                    locked_insert(
                        self.connection, table, job_id=parent.id, **actor_fields(actor)
                    )
            previous = one(
                self.connection,
                select(t.id, t.input_id, t.parse_task_id, t.is_deleted, t.sha256)
                .where(
                    t.job_id == parent.id,
                    t.batch_type == ParseBatchType.JOB,
                    t.source_version == source_version,
                    t.attempt_no == 1,
                )
                .with_for_update(),
            )
            if previous is not None:
                if previous.is_deleted or previous.sha256.lower() != digest:
                    raise _conflict("同一来源版本已绑定其他内容。")
                if batch_id is not None and previous.parse_task_id != batch_id:
                    raise _conflict("该来源已归属其他解析批次。")
                return {
                    "job_id": parent.id,
                    "source_id": previous.input_id,
                    "task_id": previous.id,
                    "batch_id": previous.parse_task_id,
                }
            now = database_now(self.connection)
            if batch_id is None:
                batch_id = self.create_import_batch(None, now, actor)
            elif self.import_batch(batch_id) is None:
                raise _conflict("解析批次不存在或已删除。")
            metadata = {
                "source_version": source_version,
                "source_sequence": source_sequence,
                "sha256": digest,
                "ingest_method": method,
                "received_at": now,
            }
            metadata.update(
                (field, source_fields[field])
                for field in _INPUT_FIELDS
                if field in source_fields
            )
            text = source_fields.get("jd_text")
            task_id = inserted(
                self.connection,
                job_parse_snapshot,
                batch_type=ParseBatchType.JOB,
                parse_task_id=batch_id,
                job_id=parent.id,
                input_id=0,
                parser_version=parser_version,
                input_text=text,
                raw_text=text,
                **metadata,
                **actor_fields(actor),
            )
            source_id = _INPUT_ID_OFFSET + task_id
            if source_id > MAX_SIGNED_ID:
                raise BusinessError(
                    ErrorCode.RESOURCE_LIMIT, "岗位来源编号已达到上限。"
                )
            self.connection.execute(
                update(job_parse_snapshot)
                .where(t.id == task_id)
                .values(input_id=source_id)
            )
            add_progress(self.connection, task_id, new=JobParseStatus.PENDING)
            activate = (
                parent.current_input_id is None
                or (
                    source_sequence is not None
                    and parent.source_sequence is not None
                    and source_sequence > parent.source_sequence
                )
                or (
                    method in (JobIngestMethod.MANUAL, JobIngestMethod.FILE)
                    and source_sequence is None
                    and parent.source_sequence is None
                )
            )
            if activate and parent.status not in (
                JobStatus.RECRUITING,
                JobStatus.FILLED,
            ):
                self._activate_input(
                    parent.id, source_id, metadata | {"jd_text": text}, actor
                )
            changed(self.connection, "job", parent.id)
            return {
                "job_id": parent.id,
                "source_id": source_id,
                "task_id": task_id,
                "batch_id": batch_id,
            }

    def _lock_latest_input(self, job_id, input_id):
        t = job_parse_snapshot.c
        return one(
            self.connection,
            self._input_projection(prefer_current=True, recover_historical_text=True)
            .where(
                t.job_id == job_id,
                t.batch_type == ParseBatchType.JOB,
                t.input_id == input_id,
            )
            .order_by(t.attempt_no.desc())
            .limit(1)
            .with_for_update(),
        )

    def _activate_input(self, job_id, source_id, metadata, actor):
        j = job.c
        self.connection.execute(
            update(job)
            .where(j.id == job_id)
            .values(
                status=JobStatus.PENDING,
                current_input_id=source_id,
                jd_text=metadata.get("jd_text"),
                change_token=j.change_token + 1,
                updated_by=actor,
                **{field: metadata.get(field) for field in _INPUT_FIELDS},
            )
        )

        changed(self.connection, "job", job_id)

    def read_source(self, source_id: int):
        """Read current input from the job and historical inputs from their snapshots."""
        return one(
            self.connection,
            self._latest_inputs().where(job_parse_snapshot.c.input_id == source_id),
        )

    def read_attempt_input(self, task_id: int):
        """Read the intake payload frozen for a particular parse attempt."""
        return one(
            self.connection,
            self._input_projection(prefer_current=False).where(
                *self._task_scope(), job_parse_snapshot.c.id == task_id
            ),
        )

    def _task_scope(self):
        t, j = job_parse_task.c, job.c
        snapshot = job_parse_snapshot.c
        batches = (
            select(t.id)
            .where(
                t.batch_type == ParseBatchType.JOB,
                t.is_deleted == 0,
            )
            .correlate(None)
        )
        jobs = select(j.id).where(j.is_deleted == 0).correlate(None)
        return (
            snapshot.is_deleted == 0,
            snapshot.batch_type == ParseBatchType.JOB,
            snapshot.input_id > 0,
            snapshot.job_id.in_(jobs),
            snapshot.parse_task_id.in_(batches),
        )

    def retry_parse(
        self,
        source_id: int,
        parser_version: str,
        actor: str,
        *,
        reuse_pending: bool = False,
    ) -> int:
        if not parser_version.strip():
            raise _invalid("解析器版本不能为空。")
        t = job_parse_snapshot.c
        job_id = self.connection.scalar(
            select(t.job_id)
            .where(*self._task_scope(), t.input_id == source_id)
            .limit(1)
        )
        if job_id is None:
            raise _conflict("岗位来源已失效。")
        parent = self._lock_job(job_id)
        if parent.current_input_id == source_id:
            self.require_archive_editable(parent)
            if parent.status == JobStatus.FILLED:
                raise _conflict("已满员的岗位不能重新解析。")
        source = self._lock_latest_input(job_id, source_id)
        if source is None:
            raise _conflict("岗位来源已失效。")
        last = one(
            self.connection,
            select(job_parse_snapshot)
            .where(
                t.input_id == source_id,
                t.batch_type == ParseBatchType.JOB,
                t.job_id == source.job_id,
            )
            .order_by(t.attempt_no.desc())
            .limit(1)
            .with_for_update(),
        )
        if (
            last
            and not last.is_deleted
            and last.status in (JobParseStatus.PENDING, JobParseStatus.RUNNING)
        ):
            if reuse_pending:
                return last.id
            raise _conflict("该来源已有待处理或执行中的解析尝试。")
        attempt_no = last.attempt_no + 1 if last else 1
        if attempt_no > 65535:
            raise BusinessError(
                ErrorCode.RESOURCE_LIMIT, "该来源已达到解析尝试次数上限。"
            )
        batch_id = (
            last.parse_task_id
            if last
            else self.create_import_batch(None, database_now(self.connection), actor)
        )
        if self.import_batch(batch_id) is None:
            raise _conflict("所属解析批次已失效。")
        previous_status = last.status if last and not last.is_deleted else None
        if last and last.is_deleted:
            previous_status = self.connection.scalar(
                select(t.status)
                .where(
                    t.batch_type == ParseBatchType.JOB,
                    t.input_id == source_id,
                    t.job_id == source.job_id,
                    t.parse_task_id == batch_id,
                    t.is_deleted == 0,
                )
                .order_by(t.attempt_no.desc())
                .limit(1)
                .with_for_update()
            )
        attempt = inserted(
            self.connection,
            job_parse_snapshot,
            batch_type=ParseBatchType.JOB,
            parse_task_id=batch_id,
            job_id=source.job_id,
            input_id=source_id,
            attempt_no=attempt_no,
            parser_version=parser_version,
            input_text=source.jd_text,
            raw_text=source.jd_text,
            **{field: source[field] for field in _INPUT_FIELDS},
            **actor_fields(actor),
        )
        self._parse_progress(
            attempt, actor, old=previous_status, new=JobParseStatus.PENDING
        )
        return attempt

    def _parse_progress(self, task_id, actor, *, old, new, quality=None):
        """Count the attempt and advance only the selected input in this transaction."""
        attempt = add_progress(self.connection, task_id, old=old, new=new)
        if attempt is None:
            return
        if new == JobParseStatus.PENDING:
            state = JobStatus.PENDING
        elif new == JobParseStatus.RUNNING:
            state = JobStatus.PARSING
        elif new == JobParseStatus.SUCCEEDED and quality in _USABLE_QUALITY:
            state = JobStatus.DRAFT
        else:
            # The snapshot retains the precise failure, cancellation or quality result.
            state = JobStatus.FAILED
        j = job.c
        result = self.connection.execute(
            update(job)
            .where(
                *self._job_scope(attempt.instance_id),
                j.current_input_id == attempt.input_id,
                j.status.not_in((JobStatus.RECRUITING, JobStatus.FILLED)),
            )
            .values(status=state, change_token=j.change_token + 1, updated_by=actor)
        )
        if result.rowcount:
            changed(self.connection, "job", attempt.instance_id)

    def pending_tasks(self, limit: int):
        t = job_parse_snapshot.c
        return list(
            self.connection.execute(
                select(job_parse_snapshot)
                .where(
                    *self._task_scope(),
                    t.status == JobParseStatus.PENDING,
                )
                .order_by(t.id)
                .limit(limit)
            ).mappings()
        )

    def expired_tasks(self, now: datetime, limit: int):
        t = job_parse_snapshot.c
        return list(
            self.connection.execute(
                select(job_parse_snapshot)
                .where(
                    *self._task_scope(),
                    t.status == JobParseStatus.RUNNING,
                    t.lease_expire_at <= now,
                )
                .order_by(t.lease_expire_at, t.id)
                .limit(limit)
            ).mappings()
        )

    def claim_task(
        self,
        task_id: int,
        worker: str,
        now: datetime,
        expires: datetime,
        *,
        parser_version: str | None = None,
        model_version: str | None = None,
    ) -> bool:
        if not worker.strip() or expires <= now:
            raise _invalid("解析工作者和有效期不能为空，租约必须在开始后到期。")
        t = job_parse_snapshot.c
        result = self.connection.execute(
            update(job_parse_snapshot)
            .where(
                *self._task_scope(),
                t.id == task_id,
                t.status == JobParseStatus.PENDING,
            )
            .values(
                status=JobParseStatus.RUNNING,
                locked_by=worker,
                started_at=now,
                lease_expire_at=expires,
                updated_by=worker,
                **({"parser_version": parser_version} if parser_version else {}),
                **({"model_version": model_version[:64]} if model_version else {}),
            )
        )
        if result.rowcount:
            self._parse_progress(
                task_id,
                worker,
                old=JobParseStatus.PENDING,
                new=JobParseStatus.RUNNING,
            )
        return bool(result.rowcount)

    def checkpoint_extraction(
        self,
        job_id: int,
        source_id: int,
        task_id: int,
        worker: str,
        raw_text: str,
        metadata: Mapping,
    ) -> bool:
        """Save extracted text and keep improvements to an incomplete checkpoint."""
        parent = self.get(job_id, lock=True)
        if parent is None:
            return False
        t = job_parse_snapshot.c
        source = one(
            self.connection,
            select(t.id, t.input_text, t.structured_content)
            .where(
                *self._task_scope(),
                t.id == task_id,
                t.job_id == job_id,
                t.input_id == source_id,
                t.file_id.is_not(None),
                t.status == JobParseStatus.RUNNING,
                cast(t.locked_by, BINARY()) == worker.encode(),
                t.lease_expire_at > database_now(self.connection),
            )
            .with_for_update(),
        )
        if source is None:
            return False
        previous = source.structured_content
        previous = previous if isinstance(previous, dict) else {}
        prior_complete = previous.get("extraction_complete", "fields" in previous)
        if source.input_text is not None:
            if prior_complete:
                return True
            if metadata.get("extraction_complete") is not True:
                old_pages = {span[2] for span in (previous.get("pages") or ())}
                new_pages = {span[2] for span in (metadata.get("pages") or ())}
                extends_text = len(raw_text) > len(
                    source.input_text
                ) and raw_text.startswith(source.input_text)
                if not (
                    old_pages < new_pages or old_pages == new_pages and extends_text
                ):
                    return True
        self.connection.execute(
            update(job_parse_snapshot)
            .where(t.id == source.id)
            .values(
                input_text=raw_text,
                raw_text=raw_text,
                structured_content=dict(metadata),
                updated_by=worker,
            )
        )
        if (
            parent.current_input_id == source_id
            and parent.status != JobStatus.RECRUITING
        ):
            self.connection.execute(
                update(job)
                .where(job.c.id == job_id)
                .values(
                    jd_text=raw_text,
                    structured_content=dict(metadata),
                    updated_by=worker,
                )
            )
        return True

    def finish_task(
        self,
        task_id: int,
        worker: str,
        now: datetime,
        *,
        parsed_json=None,
        quality_status: int | None = None,
        failure_code: str | None = None,
        failure_reason: str | None = None,
        **snapshot_fields,
    ) -> bool:
        succeeded = parsed_json is not None
        if snapshot_fields.keys() - {
            "raw_text",
            "field_confidence",
            "quality_findings",
        }:
            raise _invalid("解析结果包含无效字段。")
        if succeeded:
            if (
                quality_status not in set(JobQualityStatus)
                or failure_code
                or failure_reason
            ):
                raise _invalid("成功解析需要质量结论，失败原因应留空。")
        elif (
            quality_status is not None
            or snapshot_fields
            or not (failure_code or failure_reason)
        ):
            raise _invalid("失败解析需要记录失败原因。")
        t = job_parse_snapshot.c
        result_fields = (
            {
                "parsed_json": parsed_json,
                "quality_status": quality_status,
                **snapshot_fields,
            }
            if succeeded
            else {}
        )
        result = self.connection.execute(
            update(job_parse_snapshot)
            .where(
                *self._task_scope(),
                t.id == task_id,
                t.status == JobParseStatus.RUNNING,
                cast(t.locked_by, BINARY()) == worker.encode(),
                t.lease_expire_at > now,
            )
            .values(
                status=JobParseStatus.SUCCEEDED if succeeded else JobParseStatus.FAILED,
                finished_at=now,
                failure_code=failure_code,
                failure_reason=failure_reason,
                updated_by=worker,
                **result_fields,
            )
        )
        if result.rowcount:
            self._parse_progress(
                task_id,
                worker,
                old=JobParseStatus.RUNNING,
                new=JobParseStatus.SUCCEEDED if succeeded else JobParseStatus.FAILED,
                quality=quality_status,
            )
        return bool(result.rowcount)

    def cancel_attempt(self, job_id: int, task_id: int, actor: str) -> bool:
        self._lock_job(job_id)
        t = job_parse_snapshot.c
        scope = (*self._task_scope(), t.job_id == job_id, t.id == task_id)
        attempt = one(self.connection, select(t.status).where(*scope).with_for_update())
        if attempt is None:
            raise BusinessError(ErrorCode.NOT_FOUND, "该岗位的解析任务不存在。")
        if attempt.status == JobParseStatus.CANCELLED:
            return False
        if attempt.status not in (JobParseStatus.PENDING, JobParseStatus.RUNNING):
            raise _conflict("只有待执行或执行中的解析任务可以取消。")
        self.connection.execute(
            update(job_parse_snapshot)
            .where(*scope, t.status == attempt.status)
            .values(
                status=JobParseStatus.CANCELLED,
                locked_by=None,
                lease_expire_at=None,
                finished_at=database_now(self.connection),
                updated_by=actor,
            )
        )
        self._parse_progress(
            task_id, actor, old=attempt.status, new=JobParseStatus.CANCELLED
        )
        return True

    def latest_source_attempt(self, job_id: int, source_id: int):
        t = job_parse_snapshot.c
        return one(
            self.connection,
            select(job_parse_snapshot)
            .where(*self._task_scope(), t.job_id == job_id, t.input_id == source_id)
            .order_by(t.attempt_no.desc())
            .limit(1),
        )

    def set_parse_review_decision(
        self, task_id: int, payload: dict, actor: str
    ) -> None:
        t = job_parse_snapshot.c
        self.connection.execute(
            update(job_parse_snapshot)
            .where(
                *self._task_scope(),
                t.id == task_id,
                t.status == JobParseStatus.SUCCEEDED,
            )
            .values(parsed_json=payload, updated_by=actor)
        )

    def expire_task(self, task_id: int, now: datetime, actor: str) -> bool:
        t = job_parse_snapshot.c
        result = self.connection.execute(
            update(job_parse_snapshot)
            .where(
                *self._task_scope(),
                t.id == task_id,
                t.status == JobParseStatus.RUNNING,
                t.lease_expire_at <= now,
            )
            .values(
                status=JobParseStatus.FAILED,
                finished_at=now,
                failure_code="LEASE_EXPIRED",
                failure_reason="解析租约已过期",
                updated_by=actor,
            )
        )
        if result.rowcount:
            self._parse_progress(
                task_id,
                actor,
                old=JobParseStatus.RUNNING,
                new=JobParseStatus.FAILED,
            )
        return bool(result.rowcount)

    def snapshot(self, task_id: int, *, job_id: int | None = None):
        t = job_parse_snapshot.c
        query = select(job_parse_snapshot).where(
            *self._task_scope(),
            t.id == task_id,
            t.status == JobParseStatus.SUCCEEDED,
        )
        if job_id is not None:
            query = query.where(t.job_id == job_id)
        return one(self.connection, query)

    def _snapshot_origin(self, job_id, snapshot_id):
        if snapshot_id is None:
            return None
        f = job_parse_snapshot.c
        return one(
            self.connection,
            select(f.input_id.label("source_id"), f.quality_status)
            .where(
                *self._task_scope(),
                f.job_id == job_id,
                f.id == snapshot_id,
                f.status == JobParseStatus.SUCCEEDED,
            )
            .with_for_update(),
        )

    def read_current_fact(self, job_id: int, *, include_recruiting_contacts=False):
        """Read the typed archive and evidence anchors for the current job."""
        head = self.get(job_id)
        if head is None or head.parse_snapshot_id is None:
            return None
        return {
            "profile": {
                **{
                    field: head[field] for field in _DATA_FIELDS | {"parse_snapshot_id"}
                },
                "qualification_text": "\n".join(head.qualifications or ()) or None,
            },
            "details": {
                name: self._detail_rows(name, job_id)
                for name, table in _DETAILS.items()
                if table is not job_contact or include_recruiting_contacts
            },
            "field_source_ids": self._field_source_ids(job_id),
        }

    def _detail_rows(self, name, job_id, *, lock=False):
        table = _DETAILS[name]
        c = table.c
        statement = (
            select(table)
            .where(c.job_id == job_id, c.is_deleted == 0)
            .order_by(c[_DETAIL_ORDER[name]])
        )
        return list(
            self.connection.execute(
                statement.with_for_update() if lock else statement
            ).mappings()
        )

    def normalize_profile_sections(
        self, fields, details, *, previous_profile=None, load_details=None
    ):
        """Normalize input defaults and address aliases before persisting the archive."""
        fields, details = dict(fields), dict(details or {})
        # Immutable parse snapshots may still use the source schema. Adapt on
        # write, not by mutating old snapshots or creating duplicate tables.
        for legacy, name in (
            ("job_work_schedule", job_work_time.name),
            ("job_employment_plan", job_plan.name),
        ):
            if legacy in details:
                details.setdefault(name, details.pop(legacy))
        if "qualification_text" in fields:
            original = fields.pop("qualification_text")
            fields.setdefault(
                "qualifications",
                [line.strip() for line in original.splitlines() if line.strip()]
                if original
                else None,
            )
        if (
            {"salary_min", "salary_max"} & fields.keys()
            and "salary_currency" not in fields
            and not (previous_profile or {}).get("salary_currency")
            and any(fields.get(key) is not None for key in ("salary_min", "salary_max"))
        ):
            fields["salary_currency"] = "CNY"
        if job_interview.name in details:
            rows = []
            for source in details[job_interview.name]:
                row = dict(source)
                role = row.pop("interviewer_role", None)
                days = row.pop("feedback_days", None)
                if role:
                    row["notes"] = "\n".join(
                        filter(None, (row.get("notes"), f"面试官角色：{role}"))
                    )
                if days is not None and row.get("feedback_time") is None:
                    row["feedback_time"] = "当天" if days == 0 else f"{days} 天内"
                rows.append(row)
            details[job_interview.name] = rows

        schedule = fields.pop("schedule_text", _UNCHANGED)
        if schedule is not _UNCHANGED and job_work_time.name not in details:
            existing = load_details(job_work_time) if load_details is not None else []
            row = (
                {key: existing[0][key] for key in _detail_fields(job_work_time.name)}
                if existing
                else {}
            )
            row["schedule_text"] = schedule
            details[job_work_time.name] = (
                [row] if any(value is not None for value in row.values()) else []
            )

        address_changes = {}
        for source, field in (
            ("work_city", "work_city"),
            ("work_city_code", "city_code"),
        ):
            if source in fields:
                address_changes[field] = fields.pop(source)
        address_table = job_work_address.name
        if address_changes and address_table not in details:
            existing = (
                load_details(job_work_address) if load_details is not None else []
            )
            rows = [
                {field: row[field] for field in _detail_fields(address_table)}
                for row in existing
            ]
            if "work_city" in address_changes:
                city = address_changes["work_city"]
                if not rows or rows[0]["work_city"] != city:
                    address_changes = {
                        "province_code": None,
                        "city_code": None,
                        "district_code": None,
                        "location_text": city,
                        "address_detail": None,
                        **address_changes,
                    }
            if rows:
                rows[0].update(address_changes)
                rows = [
                    row
                    for row in rows
                    if any(value for key, value in row.items() if key != "sort_order")
                ]
            elif any(address_changes.values()):
                rows = [{"sort_order": 1, **address_changes}]
            details[address_table] = rows

        for field, default in JOB_BASIC_FACT_DEFAULTS.items():
            if field in fields or previous_profile is None:
                value = fields.get(field)
                if field == "company_name" and isinstance(value, str):
                    value = value.strip() or None
                fields[field] = default if value is None else value
        return fields, details

    def materialize_current(
        self,
        job_id: int,
        snapshot_id: int,
        actor: str,
        *,
        fields: Mapping,
        details: Mapping[str, Sequence[Mapping]] | None = None,
    ) -> bool:
        """Replace the current archive with the result of parsing its selected input."""
        with self.connection.begin_nested():
            head = self._lock_job(job_id)
            origin = self._snapshot_origin(job_id, snapshot_id)
            if (
                origin is None
                or origin.source_id != head.current_input_id
                or origin.quality_status == JobQualityStatus.BLOCKED
            ):
                raise _conflict("解析结果与当前来源不符或未通过校验。")
            if snapshot_id == head.parse_snapshot_id:
                return False
            self.require_archive_editable(head)
            fields, details = self.normalize_profile_sections(fields, details)
            self._validate_profile(fields)
            prepared = self._prepare_details(job_id, details, actor)
            self._write_current_archive(
                job_id,
                snapshot_id,
                dict.fromkeys(_PROFILE_FIELDS) | fields,
                prepared,
                _DETAILS.keys(),
                actor,
            )
            return True

    def save_current(
        self,
        job_id: int,
        edit_token: int,
        actor: str,
        *,
        fields: Mapping,
        details: Mapping[str, Sequence[Mapping]] | None = None,
    ) -> bool:
        """Apply a patch to the current archive and invalidate its confirmation on change."""
        with self.connection.begin_nested():
            head = self._lock_job(job_id)
            self._check_edit_token(head, edit_token)
            self.require_archive_editable(head)
            origin = self._snapshot_origin(job_id, head.parse_snapshot_id)
            if origin is None or origin.source_id != head.current_input_id:
                raise _conflict("请等待当前来源解析完成，再编辑岗位档案。")
            saved = self.read_current_fact(job_id, include_recruiting_contacts=True)
            profile, stored = saved["profile"], saved["details"]
            fields, details = self.normalize_profile_sections(
                fields,
                details,
                previous_profile=profile,
                load_details=lambda table: stored[table.name],
            )
            self._validate_profile(fields, profile)
            prepared = self._prepare_details(job_id, details, actor, previous=stored)
            changed_details = {
                name
                for name, rows in prepared.items()
                if self._detail_values(name, rows)
                != self._detail_values(name, stored[name])
            }
            if not changed_details and all(
                profile[field] == value for field, value in fields.items()
            ):
                return False
            self._write_current_archive(
                job_id,
                head.parse_snapshot_id,
                {
                    k: v
                    for k, v in (profile | fields).items()
                    if k != "qualification_text"
                },
                stored | prepared,
                changed_details,
                actor,
            )
            return True

    @staticmethod
    def _check_edit_token(head, edit_token):
        if head.change_token != edit_token:
            raise _conflict("岗位已更新，请刷新后重试。")

    @staticmethod
    def _detail_values(name, rows):
        columns = _detail_fields(name)
        return [{field: row[field] for field in columns} for row in rows]

    def _write_current_archive(
        self, job_id, snapshot_id, profile, details, changed_details, actor
    ):
        self._replace_archive_fields(job_id, profile, actor)
        self._replace_details(
            job_id, {name: details.get(name, []) for name in changed_details}, actor
        )
        j = job.c
        self.connection.execute(
            update(job)
            .where(j.id == job_id)
            .values(
                parse_snapshot_id=snapshot_id,
                valid_until=profile.get("valid_until"),
                facts_token=j.facts_token + 1,
                change_token=j.change_token + 1,
                updated_by=actor,
                **dict.fromkeys(_CONFIRMATION_FIELDS),
            )
        )

        changed(self.connection, "job", job_id)

    def invalidate_current_portrait(self, job_id: int, actor: str) -> bool:
        """Clear a published portrait derived from facts that are no longer current."""
        p = job_portrait.c
        cleared = self.connection.execute(
            update(job_portrait)
            .where(p.job_id == job_id, p.facts_token.is_not(None))
            .values(
                facts_token=None,
                change_token=None,
                facet_version=None,
                lexicon_version=None,
                published_producer_version=None,
                is_calibrated=0,
                input_digest=None,
                model_version=None,
                producer_version=None,
                state=None,
                attempt_no=0,
                locked_by=None,
                lease_expire_at=None,
                started_at=None,
                finished_at=None,
                failure_code=None,
                failure_reason=None,
                updated_by=actor,
            )
        )
        if cleared.rowcount:
            changed(self.connection, "job", job_id)
        return bool(cleared.rowcount)

    @staticmethod
    def _validate_profile(fields, previous=None):
        if fields.keys() - _PROFILE_FIELDS:
            raise _invalid("岗位档案包含无效字段。")
        values = dict(previous or {}) | dict(fields)
        low, high = values.get("salary_min"), values.get("salary_max")
        if (
            low is not None
            and low < 0
            or high is not None
            and high < 0
            or low is not None
            and high is not None
            and low > high
        ):
            raise _invalid("薪资区间无效。")
        currency = values.get("salary_currency")
        if currency is not None and not re.fullmatch(r"[A-Z]{3}", currency):
            raise _invalid("薪资币种需要三位大写代码。")
        period = values.get("salary_period")
        if period is not None and period not in range(1, 5):
            raise _invalid("计薪周期编码无效。")
        summary = values.get("summary_text")
        if summary is not None and (not isinstance(summary, str) or len(summary) > 100):
            raise _invalid("岗位摘要须在 100 字以内。")
        for field in (
            "responsibilities",
            "work_context",
            "benefits",
            "qualifications",
            "content_items",
        ):
            JobDAO._validate_ordered_text(values.get(field))
        for field in ("qualification_summary", "content_summary"):
            if (value := values.get(field)) is not None and (
                not isinstance(value, str) or len(value) > 100
            ):
                raise _invalid("档案摘要须在 100 字以内。")

    @staticmethod
    def _validate_ordered_text(value):
        if value is not None and (
            not isinstance(value, list)
            or any(not isinstance(item, str) or not item.strip() for item in value)
        ):
            raise _invalid("岗位档案有序列表须由非空文本组成。")

    def _prepare_details(self, job_id, details, actor, *, previous=None):
        if details.keys() - _DETAILS.keys():
            raise _invalid("岗位档案包含未知明细。")
        prepared = {}
        now = database_now(self.connection) if details else None
        for name, rows in details.items():
            if name in _SINGLETON_DETAILS and len(rows) > 1:
                raise _invalid("单条章节每个岗位最多只能保存一条记录。")
            allowed = _detail_fields(name)
            internal = {"preserve_contact_id"} if name == job_contact.name else set()
            if any(row.keys() - allowed - internal for row in rows):
                raise _invalid("岗位档案明细包含无效字段。")
            if name in _DETAIL_ORDER_BOUNDS:
                key = _DETAIL_ORDER[name]
                low, high = _DETAIL_ORDER_BOUNDS[name]
                numbers = [row.get(key) for row in rows]
                if any(
                    type(number) is not int or not low <= number <= high
                    for number in numbers
                ) or len(set(numbers)) != len(numbers):
                    raise _invalid("岗位档案明细的编号须有效且唯一。")
                rows = sorted(rows, key=lambda row: row[key])
            if name == job_onboarding.name:
                for row in rows:
                    self._validate_ordered_text(row.get("items"))
            elif name == job_plan.name:
                for row in rows:
                    self._validate_ordered_text(row.get("assessment_items"))
            elif name == job_work_address.name:
                rows = [
                    dict(row)
                    | {
                        "location_text": row.get("location_text")
                        or row.get("work_city")
                        or "/".join(
                            filter(
                                None,
                                (
                                    row.get("province_name"),
                                    row.get("city_name"),
                                    row.get("district_name"),
                                ),
                            )
                        )
                        or row.get("address_detail")
                        or row.get("district_code")
                        or row.get("city_code")
                        or row.get("province_code")
                    }
                    for row in rows
                ]
                if any(not row["location_text"] for row in rows):
                    raise _invalid("岗位工作地址须包含地点说明或行政区划。")
            prepared[name] = [
                {key: row.get(key) for key in allowed}
                | {
                    "id": row.get("preserve_contact_id")
                    if name == job_contact.name
                    else position,
                    "job_id": job_id,
                    "created_at": now,
                    "updated_at": now,
                    "is_deleted": 0,
                    **actor_fields(actor),
                }
                for position, row in enumerate(rows, 1)
            ]

        round_name, contact_name = job_interview.name, job_contact.name
        if round_name in prepared or contact_name in prepared:
            combined = (previous or {}) | prepared
            numbers = {row["round_no"] for row in combined.get(round_name, [])} - {0}
            if any(
                row["interview_round_no"] is not None
                and row["interview_round_no"] not in numbers
                for row in combined.get(contact_name, [])
            ):
                raise _invalid("招聘联系人只能关联当前岗位的面试轮次。")
            contact_ids = {
                row["id"]
                for row in combined.get(contact_name, [])
                if row["id"] is not None
            }
            if any(
                row.get("contact_id") is not None
                and int(row["contact_id"]) not in contact_ids
                for row in combined.get(round_name, [])
            ):
                raise _invalid("面试轮次只能使用当前岗位中保留的招聘联系人。")
        return prepared

    def _replace_archive_fields(self, job_id, profile, actor):
        for table, fields in _ARCHIVE_TABLE_FIELDS.items():
            values = {field: profile.get(field) for field in fields}
            if any(value is not None for value in values.values()):
                statement = mysql_insert(table).values(
                    job_id=job_id, **values, **actor_fields(actor)
                )
                self.connection.execute(
                    statement.on_duplicate_key_update(
                        **values, is_deleted=0, updated_by=actor
                    )
                )
            else:
                self.connection.execute(delete(table).where(table.c.job_id == job_id))

    def _replace_details(self, job_id, details, actor):
        for name, rows in details.items():
            table = _DETAILS[name]
            self.connection.execute(delete(table).where(table.c.job_id == job_id))
            if rows:
                columns = _detail_fields(name)
                records = [
                    {col: row[col] for col in columns}
                    | {"job_id": job_id, **actor_fields(actor)}
                    for row in rows
                ]
                if name == job_contact.name:
                    # Explicitly retain existing IDs during reorder/edits.
                    # The parent row lock and scoped validation protect ownership.
                    for row, values in zip(rows, records, strict=True):
                        if row["id"] is not None:
                            values["id"] = row["id"]
                    for values in records:
                        self.connection.execute(insert(table).values(**values))
                else:
                    self.connection.execute(insert(table), records)

    def update_recruiting(
        self,
        job_id: int,
        edit_token: int,
        actor: str,
        *,
        status: JobStatus,
        open_headcount: int | None,
        headcount_change_note=_UNCHANGED,
        recruiting_started_on=_UNCHANGED,
        recruiting_ends_on=_UNCHANGED,
    ) -> None:
        parent = self._lock_job(job_id)
        self._check_edit_token(parent, edit_token)
        recruiting = one(
            self.connection,
            select(job_basic)
            .where(job_basic.c.job_id == job_id, job_basic.c.is_deleted == 0)
            .with_for_update(),
        )
        if recruiting is None:
            raise _conflict("岗位缺少招聘明细。")
        try:
            state = JobStatus(status)
        except ValueError:
            raise _invalid("招聘状态编码无效。") from None
        if parent.status not in _RECRUITING_TRANSITIONS:
            raise _conflict("请等待当前来源解析完成，解析失败时请重新解析。")
        if (
            state != parent.status
            and state not in _RECRUITING_TRANSITIONS[parent.status]
        ):
            raise _conflict("当前岗位不允许切换到该状态。")
        if open_headcount is not None and open_headcount < 0:
            raise _invalid("当前招聘缺口不能为负数。")
        if headcount_change_note is _UNCHANGED:
            headcount_change_note = recruiting.headcount_change_note
        elif headcount_change_note is not None and (
            not isinstance(headcount_change_note, str)
            or len(headcount_change_note) > 2000
        ):
            raise _invalid("招聘缺口变更备注须在 2000 字以内。")
        first_day = (
            recruiting.recruiting_started_on
            if recruiting_started_on is _UNCHANGED
            else recruiting_started_on
        )
        last_day = (
            recruiting.recruiting_ends_on
            if recruiting_ends_on is _UNCHANGED
            else recruiting_ends_on
        )
        confirmation = {}
        if state == JobStatus.RECRUITING and parent.status != state:
            if blocker := publication_blocker(self.summary(job_id), allow_reopen=True):
                raise _conflict(blocker)
            now = database_now(self.connection)
            if parent.confirmed_at is None:
                confirmation = {"confirmed_by": actor, "confirmed_at": now}
            if first_day is None or recruiting_started_on is _UNCHANGED:
                first_day = now.date()
        if first_day is not None and last_day is not None and first_day > last_day:
            raise _invalid("招聘截止日期不能早于招聘开始日期。")
        with self.connection.begin_nested():
            self.connection.execute(
                update(job_basic)
                .where(job_basic.c.id == recruiting.id)
                .values(
                    open_headcount=open_headcount,
                    headcount_change_note=headcount_change_note,
                    recruiting_started_on=first_day,
                    recruiting_ends_on=last_day,
                    updated_by=actor,
                )
            )
            self.connection.execute(
                update(job)
                .where(job.c.id == job_id)
                .values(
                    status=state,
                    change_token=job.c.change_token + 1,
                    updated_by=actor,
                    **confirmation,
                )
            )
        changed(self.connection, "job", job_id)
