"""Transactional persistence for résumé intake, parsing and archives."""

from collections.abc import Collection
from datetime import datetime

from sqlalchemy import Table, and_, case, cast, func, or_, select, update
from sqlalchemy.dialects.mysql import BINARY
from sqlalchemy.engine import Connection, RowMapping

from app.common.enums.resume_enums import (
    IngestMethod,
    ParseStatus,
    ResumeChannel,
    ResumeStatus,
)
from app.common.util.database_util import actor_fields, inserted, locked_insert, one
from app.common.util.datetime_util import database_time
from app.dao.parsing.batches import add_progress, resume_batch
from app.models.parsing import ParseBatchType
from app.models.resume import (
    resume,
    resume_archive_fields,
    resume_archive_source,
    resume_archive_state,
    resume_award,
    resume_basic,
    resume_education,
    resume_intent,
    resume_language,
    resume_link,
    resume_parse_task,
    resume_project_experience,
    resume_skill,
    resume_work_experience,
)
from app.schemas.resume.parsing import ParseStageConsumption

DETAIL_TABLES = (
    resume_basic,
    resume_education,
    resume_intent,
    resume_work_experience,
    resume_project_experience,
    resume_award,
    resume_language,
    resume_skill,
    resume_link,
)
SINGLETON_DETAILS = (resume_basic,)

# The unified physical row can contain megabytes of parse text and JSON. Read
# that payload only for result/evidence views, not attempt lists or lease checks.
RESUME_ATTEMPT_COLUMNS = tuple(
    resume_parse_task.c[name]
    for name in (
        "id",
        "resume_id",
        "batch_type",
        "parse_task_id",
        "attempt_no",
        "status",
        "parser_version",
        "locked_by",
        "lease_expire_at",
        "retry_at",
        "target_revision",
        "created_at",
        "started_at",
        "finished_at",
        "failure_code",
        "failure_reason",
    )
)


class ResumeDAO:
    """Queries share the caller's transaction. Write workflows lock resume before its children."""

    def __init__(self, connection: Connection):
        self.connection = connection

    def get(self, resume_id: int, *, lock: bool = False) -> RowMapping | None:
        stmt = (
            select(resume, *resume_archive_fields)
            .select_from(resume_archive_source)
            .where(resume.c.id == resume_id, resume.c.is_deleted == 0)
        )
        return one(self.connection, stmt.with_for_update() if lock else stmt)

    def by_document(
        self, channel_code: int, source_key: str, sha256: str
    ) -> RowMapping | None:
        return one(
            self.connection,
            select(resume, *resume_archive_fields)
            .select_from(resume_archive_source)
            .where(
                resume.c.channel_code == channel_code,
                resume.c.source_key == source_key,
                resume.c.sha256 == sha256,
            )
            .with_for_update(),
        )

    def insert_document(
        self, *, actor: str, channel_code: int, source_key: str, sha256: str, **values
    ) -> RowMapping:
        allowed = {
            "ingest_method",
            "source_url",
            "fetched_at",
            "file_id",
            "file_name",
            "mime_type",
            "file_extension",
            "size_bytes",
            "structured_content",
            "credentials",
            "identity_match_allowed",
        }
        if values.keys() - allowed:
            raise ValueError(
                "Document input may not override ownership, status or audit fields."
            )
        allowed_identity = values.pop("identity_match_allowed", False)
        channel = ResumeChannel(channel_code)
        imported = (
            channel == ResumeChannel.MANUAL
            or values.get("ingest_method", IngestMethod.UPLOAD) == IngestMethod.UPLOAD
        )
        values["platform_code"] = (
            ResumeChannel.OTHER.value if imported else channel.platform_code
        )
        if imported or values.get("fetched_at") is None:
            values["fetched_at"] = func.current_timestamp(3)
        locked_insert(
            self.connection,
            resume,
            channel_code=channel_code,
            source_key=source_key,
            sha256=sha256,
            **values,
            **actor_fields(actor),
        )
        document = self.by_document(channel_code, source_key, sha256)
        if document["revision"] is None:
            locked_insert(
                self.connection,
                resume_archive_state,
                resume_id=document["id"],
                identity_match_allowed=int(allowed_identity),
            )
            document = self.by_document(channel_code, source_key, sha256)
        return document

    def change_status(
        self,
        resume_id: int,
        status: ResumeStatus,
        actor: str,
        *,
        invalid_reason: str | None = None,
    ) -> bool:
        status = ResumeStatus(status)
        if invalid_reason is not None:
            invalid_reason = invalid_reason.strip()
            if status != ResumeStatus.FAILED or not 1 <= len(invalid_reason) <= 1000:
                raise ValueError(
                    "An invalid document reason requires a failed resume and 1–1000 characters."
                )
        changed = bool(
            self.connection.execute(
                update(resume)
                .where(
                    resume.c.id == resume_id,
                    resume.c.is_deleted == 0,
                )
                .values(status=status, updated_by=actor, invalid_reason=invalid_reason)
            ).rowcount
        )
        return changed

    def next_attempt(
        self,
        resume_id: int,
        actor: str,
        *,
        parser_version: str | None = None,
        retry_at: datetime | None = None,
        target_revision: int | None = None,
        failure_reason: str | None = None,
        batch_key: str | None = None,
        batch_label: str | None = None,
    ) -> int:
        """The caller must hold the parent lock. Deleted attempts still reserve their numbers."""
        task = resume_parse_task.c
        previous = one(
            self.connection,
            select(task.attempt_no, task.parse_task_id, task.status, task.is_deleted)
            .where(
                task.batch_type == ParseBatchType.RESUME, task.resume_id == resume_id
            )
            .order_by(task.attempt_no.desc())
            .limit(1)
            .with_for_update(),
        )
        if previous is not None and not previous.is_deleted:
            batch_id = previous.parse_task_id
            old_status = previous.status
        else:
            batch_id = resume_batch(
                self.connection,
                batch_key or f"resume:{resume_id}",
                actor,
                label=batch_label,
            )
            old_status = None
        if batch_id is None:
            raise ValueError("Cannot enqueue a parse in a deleted batch")
        document = one(self.connection, select(resume).where(resume.c.id == resume_id))
        source = {
            key: document[key]
            for key in (
                "ingest_method",
                "source_url",
                "file_id",
                "file_name",
                "mime_type",
                "file_extension",
                "size_bytes",
                "sha256",
            )
        }
        attempt = inserted(
            self.connection,
            resume_parse_task,
            batch_type=ParseBatchType.RESUME,
            parse_task_id=batch_id,
            resume_id=resume_id,
            input_id=resume_id,
            received_at=document["fetched_at"],
            attempt_no=(previous.attempt_no if previous else 0) + 1,
            parser_version=parser_version,
            retry_at=retry_at,
            target_revision=target_revision,
            failure_reason=failure_reason,
            **source,
            **actor_fields(actor),
        )
        add_progress(self.connection, attempt, old=old_status, new=ParseStatus.PENDING)
        return attempt

    def tasks(self, resume_id: int) -> list[RowMapping]:
        task = resume_parse_task.c
        has_snapshot = (task.has_result == 1).label("has_snapshot")
        return list(
            self.connection.execute(
                select(*RESUME_ATTEMPT_COLUMNS, has_snapshot)
                .where(
                    task.resume_id == resume_id,
                    task.is_deleted == 0,
                    task.batch_type == ParseBatchType.RESUME,
                )
                .order_by(task.attempt_no.desc())
            ).mappings()
        )

    def task(self, task_id: int, *, lock: bool = False) -> RowMapping | None:
        task = resume_parse_task.c
        stmt = select(*RESUME_ATTEMPT_COLUMNS).where(
            task.id == task_id,
            task.is_deleted == 0,
            task.batch_type == ParseBatchType.RESUME,
        )
        return one(self.connection, stmt.with_for_update() if lock else stmt)

    def running_task_count(self, exclude_task_ids: Collection[int]) -> int:
        task = resume_parse_task.c
        query = (
            select(func.count(task.id))
            .join(resume, resume.c.id == task.resume_id)
            .where(
                task.status == ParseStatus.RUNNING,
                task.is_deleted == 0,
                task.batch_type == ParseBatchType.RESUME,
                resume.c.status == ResumeStatus.PARSING,
                resume.c.is_deleted == 0,
            )
        )
        if exclude_task_ids:
            query = query.where(task.id.not_in(exclude_task_ids))
        return self.connection.scalar(query)

    def pending_tasks(self, limit: int) -> list[RowMapping]:
        task = resume_parse_task.c
        return list(
            self.connection.execute(
                select(task.id, task.resume_id)
                .where(
                    task.status == ParseStatus.PENDING,
                    task.is_deleted == 0,
                    task.batch_type == ParseBatchType.RESUME,
                    or_(
                        task.retry_at.is_(None),
                        task.retry_at <= func.current_timestamp(3),
                    ),
                )
                .order_by(task.id)
                .limit(limit)
            ).mappings()
        )

    def expired_tasks(self, now: datetime, limit: int) -> list[RowMapping]:
        task = resume_parse_task.c
        return list(
            self.connection.execute(
                select(task.id, task.resume_id)
                .where(
                    task.status == ParseStatus.RUNNING,
                    task.is_deleted == 0,
                    task.batch_type == ParseBatchType.RESUME,
                    task.lease_expire_at <= now,
                )
                .order_by(task.lease_expire_at, task.id)
                .limit(limit)
            ).mappings()
        )

    def claim_task(
        self, task_id: int, owner: str, now: datetime, expires: datetime
    ) -> bool:
        task = resume_parse_task.c
        result = self.connection.execute(
            update(resume_parse_task)
            .where(
                task.id == task_id,
                task.is_deleted == 0,
                task.batch_type == ParseBatchType.RESUME,
                task.status == ParseStatus.PENDING,
                or_(task.retry_at.is_(None), task.retry_at <= now),
            )
            .values(
                status=ParseStatus.RUNNING,
                locked_by=owner,
                lease_expire_at=expires,
                started_at=now,
                failure_reason=None,
                updated_by=owner,
            )
        )
        if result.rowcount:
            add_progress(
                self.connection,
                task_id,
                old=ParseStatus.PENDING,
                new=ParseStatus.RUNNING,
            )
        return bool(result.rowcount)

    def finish_task(
        self,
        task_id: int,
        owner: str,
        now: datetime,
        status: ParseStatus,
        *,
        parser_version: str | None = None,
        failure_code: str | None = None,
        failure_reason: str | None = None,
        parsing: ParseStageConsumption | None = None,
        mapping: ParseStageConsumption | None = None,
    ) -> bool:
        if status not in (ParseStatus.SUCCEEDED, ParseStatus.FAILED):
            raise ValueError("A worker may finish only with success or failure.")
        parsing = parsing or ParseStageConsumption()
        mapping = mapping or ParseStageConsumption()
        task = resume_parse_task.c
        result = self.connection.execute(
            update(resume_parse_task)
            .where(
                task.id == task_id,
                task.is_deleted == 0,
                task.batch_type == ParseBatchType.RESUME,
                task.status == ParseStatus.RUNNING,
                cast(task.locked_by, BINARY()) == owner.encode(),
                task.lease_expire_at > now,
            )
            .values(
                status=status,
                parser_version=parser_version,
                finished_at=now,
                failure_code=failure_code,
                failure_reason=failure_reason,
                parse_started_at=database_time(parsing.started_at),
                parse_finished_at=database_time(parsing.finished_at),
                mapping_started_at=database_time(mapping.started_at),
                mapping_finished_at=database_time(mapping.finished_at),
                parse_token_usage=parsing.token_usage,
                mapping_token_usage=mapping.token_usage,
                updated_by=owner,
            )
        )
        if result.rowcount:
            add_progress(self.connection, task_id, old=ParseStatus.RUNNING, new=status)
        return bool(result.rowcount)

    def expire_task(self, task_id: int, now: datetime, actor: str) -> bool:
        task = resume_parse_task.c
        result = self.connection.execute(
            update(resume_parse_task)
            .where(
                task.id == task_id,
                task.is_deleted == 0,
                task.batch_type == ParseBatchType.RESUME,
                task.status == ParseStatus.RUNNING,
                task.lease_expire_at <= now,
            )
            .values(
                status=ParseStatus.FAILED,
                finished_at=now,
                failure_code="LEASE_EXPIRED",
                failure_reason="解析租约已过期",
                updated_by=actor,
            )
        )
        if result.rowcount:
            add_progress(
                self.connection,
                task_id,
                old=ParseStatus.RUNNING,
                new=ParseStatus.FAILED,
            )
        return bool(result.rowcount)

    def cancel_active_tasks(self, resume_id: int, now: datetime, actor: str) -> None:
        task = resume_parse_task.c
        criteria = (
            task.batch_type == ParseBatchType.RESUME,
            task.resume_id == resume_id,
            task.is_deleted == 0,
            task.status.in_((ParseStatus.PENDING, ParseStatus.RUNNING)),
        )
        active = self.connection.execute(
            select(task.id, task.status, task.attempt_no)
            .where(*criteria)
            .order_by(task.attempt_no.desc())
            .with_for_update()
        ).all()
        self.connection.execute(
            update(resume_parse_task)
            .where(*criteria)
            .values(
                status=ParseStatus.CANCELLED,
                finished_at=now,
                failure_reason=None,
                updated_by=actor,
            )
        )
        latest = self.connection.scalar(
            select(task.attempt_no)
            .where(
                task.batch_type == ParseBatchType.RESUME,
                task.resume_id == resume_id,
                task.is_deleted == 0,
            )
            .order_by(task.attempt_no.desc())
            .limit(1)
        )
        if active and active[0].attempt_no == latest:
            add_progress(
                self.connection,
                active[0].id,
                old=active[0].status,
                new=ParseStatus.CANCELLED,
            )

    def snapshot(self, task_id: int) -> RowMapping | None:
        snapshot = resume_parse_task.c
        return one(
            self.connection,
            select(resume_parse_task).where(
                snapshot.id == task_id,
                snapshot.batch_type == ParseBatchType.RESUME,
                snapshot.is_deleted == 0,
                snapshot.has_result == 1,
            ),
        )

    def identity_sources(self, resume_ids: list[int]):
        """Load only the applied and latest successful evidence for one list page."""
        if not resume_ids:
            return ()
        state = resume_archive_state.c
        task = resume_parse_task.c
        latest = resume_parse_task.alias("identity_latest").c
        latest_id = (
            select(latest.id)
            .where(
                latest.resume_id == state.resume_id,
                latest.batch_type == ParseBatchType.RESUME,
                latest.status == ParseStatus.SUCCEEDED,
                latest.has_result == 1,
                latest.is_deleted == 0,
            )
            .order_by(latest.attempt_no.desc())
            .limit(1)
            .correlate(resume_archive_state)
            .scalar_subquery()
        )
        return self.connection.execute(
            select(
                state.resume_id,
                state.profile_parse_task_id,
                task.id,
                task.parsed_json["warnings"].label("warnings"),
                task.parsed_json["backfill"].label("backfill"),
                case(
                    (
                        and_(
                            task.raw_text.contains("出生"),
                            task.raw_text.contains("姓名"),
                        ),
                        task.raw_text,
                    )
                ).label("birth_text"),
            )
            .select_from(
                resume_archive_state.join(
                    resume_parse_task, task.resume_id == state.resume_id
                )
            )
            .where(
                state.resume_id.in_(resume_ids),
                task.batch_type == ParseBatchType.RESUME,
                task.is_deleted == 0,
                task.has_result == 1,
                or_(task.id == state.profile_parse_task_id, task.id == latest_id),
            )
            .order_by(task.attempt_no.desc())
        ).mappings()

    def latest_successful_snapshot(self, resume_id: int) -> RowMapping | None:
        task = resume_parse_task.c
        return one(
            self.connection,
            select(task.id, task.raw_text, task.parsed_json, task.evidence_context_id)
            .where(
                task.resume_id == resume_id,
                task.batch_type == ParseBatchType.RESUME,
                task.status == ParseStatus.SUCCEEDED,
                task.has_result == 1,
                task.is_deleted == 0,
            )
            .order_by(task.attempt_no.desc())
            .limit(1),
        )

    def previous_snapshot(self, resume_id: int, attempt_no: int) -> RowMapping | None:
        task = resume_parse_task.c
        return one(
            self.connection,
            select(task.attempt_no, task.parsed_json)
            .where(
                task.resume_id == resume_id,
                task.batch_type == ParseBatchType.RESUME,
                task.attempt_no < attempt_no,
                task.status == ParseStatus.SUCCEEDED,
                task.has_result == 1,
                task.is_deleted == 0,
            )
            .order_by(task.attempt_no.desc())
            .limit(1),
        )

    def add_snapshot(self, task_id: int, actor: str, **fields) -> int:
        self.complete_snapshot(task_id, actor, **fields)
        return task_id

    def complete_snapshot(
        self,
        snapshot_id: int,
        actor: str,
        *,
        parser_version: str,
        parsed_json: dict,
        raw_text: str | None = None,
    ) -> None:
        snapshot = resume_parse_task.c
        fields = {
            "parser_version": parser_version,
            "parsed_json": parsed_json,
            "updated_by": actor,
            "has_result": 1,
        }
        if raw_text is not None:
            fields["raw_text"] = raw_text
        self.connection.execute(
            update(resume_parse_task)
            .where(
                snapshot.id == snapshot_id,
                snapshot.is_deleted == 0,
                snapshot.batch_type == ParseBatchType.RESUME,
            )
            .values(**fields)
        )

    def details(
        self, table: Table, resume_id: int, *, award_kind: int | None = None
    ) -> list[RowMapping]:
        self._check_details(table)
        sort = (table.c.sort_no, table.c.id) if "sort_no" in table.c else (table.c.id,)
        if (table is resume_award and award_kind not in (1, 2)) or (
            table is not resume_award and award_kind is not None
        ):
            raise ValueError("Awards and certificates require an explicit kind.")
        criteria = (resume_award.c.kind == award_kind,) if award_kind else ()
        return list(
            self.connection.execute(
                select(table)
                .where(
                    table.c.resume_id == resume_id,
                    table.c.is_deleted == 0,
                    *criteria,
                )
                .order_by(*sort)
            ).mappings()
        )

    def sync_details(
        self,
        table: Table,
        resume_id: int,
        actor: str,
        rows: list[dict],
        *,
        award_kind: int | None = None,
    ) -> list[int]:
        """Update current detail rows while the caller holds the résumé lock."""
        self._check_details(table)
        if table in SINGLETON_DETAILS and len(rows) > 1:
            raise ValueError(f"{table.name} accepts at most one active row.")
        protected = {
            "id",
            "resume_id",
            "created_by",
            "created_at",
            "updated_by",
            "updated_at",
            "is_deleted",
        }
        if any(protected.intersection(row) for row in rows):
            raise ValueError("Detail rows may not override ownership or audit fields.")
        existing = (
            self.details(table, resume_id, award_kind=award_kind)
            if award_kind is not None
            else self.details(table, resume_id)
        )
        ids = []
        for position, values in enumerate(rows):
            if award_kind is not None:
                values = {**values, "kind": award_kind}
            if "sort_no" in table.c:
                values = {**values, "sort_no": position}
            if position >= len(existing):
                ids.append(
                    inserted(
                        self.connection,
                        table,
                        resume_id=resume_id,
                        **values,
                        **actor_fields(actor),
                    )
                )
                continue
            current = existing[position]
            changed = {
                key: value for key, value in values.items() if current[key] != value
            }
            if changed:
                self.connection.execute(
                    update(table)
                    .where(table.c.id == current["id"])
                    .values(**changed, updated_by=actor)
                )
            ids.append(current["id"])
        removed = [row["id"] for row in existing[len(rows) :]]
        if removed:
            self.connection.execute(
                update(table)
                .where(table.c.id.in_(removed))
                .values(is_deleted=table.c.id, updated_by=actor)
            )
        return ids

    @staticmethod
    def _check_details(table: Table) -> None:
        if table not in DETAIL_TABLES:
            raise ValueError("Expected a resume detail table.")
