from collections.abc import Collection
from datetime import datetime

from sqlalchemy import Table, cast, func, or_, select, update
from sqlalchemy.dialects.mysql import BINARY
from sqlalchemy.engine import Connection, RowMapping

from app.common.enums.resume_enums import (
    IngestMethod,
    ParseStatus,
    ResumeChannel,
    ResumeStatus,
)
from app.common.util.database_util import actor_fields, inserted, locked_insert, one
from app.models.resume import (
    resume,
    resume_award,
    resume_basic,
    resume_certificate,
    resume_contact,
    resume_education,
    resume_intent,
    resume_language,
    resume_link,
    resume_parse_snapshot,
    resume_parse_task,
    resume_project_experience,
    resume_self_evaluation,
    resume_skill,
    resume_work_experience,
)

DETAIL_TABLES = (
    resume_basic,
    resume_contact,
    resume_education,
    resume_intent,
    resume_work_experience,
    resume_project_experience,
    resume_certificate,
    resume_award,
    resume_language,
    resume_skill,
    resume_self_evaluation,
    resume_link,
)
SINGLETON_DETAILS = (resume_basic, resume_self_evaluation)


class ResumeDAO:
    """Queries share the caller's transaction. Write workflows lock resume before its children."""

    def __init__(self, connection: Connection):
        self.connection = connection

    def get(self, resume_id: int, *, lock: bool = False) -> RowMapping | None:
        stmt = select(resume).where(resume.c.id == resume_id, resume.c.is_deleted == 0)
        return one(self.connection, stmt.with_for_update() if lock else stmt)

    def by_document(
        self, channel_code: int, source_key: str, sha256: str
    ) -> RowMapping | None:
        return one(
            self.connection,
            select(resume)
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
        return self.by_document(channel_code, source_key, sha256)

    def change_status(
        self,
        resume_id: int,
        status: ResumeStatus,
        actor: str,
        *,
        invalid_reason: str | None = None,
    ) -> bool:
        if status == ResumeStatus.INVALID:
            invalid_reason = (invalid_reason or "").strip()
            if not invalid_reason or len(invalid_reason) > 1000:
                raise ValueError(
                    "Invalid resumes require a reason of 1–1000 characters."
                )
        elif invalid_reason is not None:
            raise ValueError("An invalidation reason requires the invalid status.")
        return bool(
            self.connection.execute(
                update(resume)
                .where(
                    resume.c.id == resume_id,
                    resume.c.is_deleted == 0,
                )
                .values(status=status, updated_by=actor, invalid_reason=invalid_reason)
            ).rowcount
        )

    def next_attempt(
        self,
        resume_id: int,
        actor: str,
        *,
        parser_version: str | None = None,
        retry_at: datetime | None = None,
        target_revision: int | None = None,
        failure_reason: str | None = None,
    ) -> int:
        """The caller must hold the parent lock. Deleted attempts still reserve their numbers."""
        task = resume_parse_task.c
        latest = self.connection.scalar(
            select(task.attempt_no)
            .where(task.resume_id == resume_id)
            .order_by(task.attempt_no.desc())
            .limit(1)
            .with_for_update()
        )
        return inserted(
            self.connection,
            resume_parse_task,
            resume_id=resume_id,
            attempt_no=(latest or 0) + 1,
            parser_version=parser_version,
            retry_at=retry_at,
            target_revision=target_revision,
            failure_reason=failure_reason,
            **actor_fields(actor),
        )

    def tasks(self, resume_id: int) -> list[RowMapping]:
        task = resume_parse_task.c
        snapshot = resume_parse_snapshot.c
        has_snapshot = (
            select(snapshot.id)
            .where(snapshot.parse_task_id == task.id, snapshot.is_deleted == 0)
            .exists()
        )
        return list(
            self.connection.execute(
                select(resume_parse_task, has_snapshot.label("has_snapshot"))
                .where(
                    task.resume_id == resume_id,
                    task.is_deleted == 0,
                )
                .order_by(task.attempt_no.desc())
            ).mappings()
        )

    def task(self, task_id: int, *, lock: bool = False) -> RowMapping | None:
        task = resume_parse_task.c
        stmt = select(resume_parse_task).where(task.id == task_id, task.is_deleted == 0)
        return one(self.connection, stmt.with_for_update() if lock else stmt)

    def running_task_count(self, exclude_task_ids: Collection[int]) -> int:
        task = resume_parse_task.c
        query = (
            select(func.count(task.id))
            .join(resume, resume.c.id == task.resume_id)
            .where(
                task.status == ParseStatus.RUNNING,
                task.is_deleted == 0,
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
    ) -> bool:
        if status not in (ParseStatus.SUCCEEDED, ParseStatus.FAILED):
            raise ValueError("A worker may finish only with success or failure.")
        task = resume_parse_task.c
        return bool(
            self.connection.execute(
                update(resume_parse_task)
                .where(
                    task.id == task_id,
                    task.is_deleted == 0,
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
                    updated_by=owner,
                )
            ).rowcount
        )

    def expire_task(self, task_id: int, now: datetime, actor: str) -> bool:
        task = resume_parse_task.c
        return bool(
            self.connection.execute(
                update(resume_parse_task)
                .where(
                    task.id == task_id,
                    task.is_deleted == 0,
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
            ).rowcount
        )

    def cancel_active_tasks(self, resume_id: int, now: datetime, actor: str) -> None:
        task = resume_parse_task.c
        self.connection.execute(
            update(resume_parse_task)
            .where(
                task.resume_id == resume_id,
                task.is_deleted == 0,
                task.status.in_((ParseStatus.PENDING, ParseStatus.RUNNING)),
            )
            .values(
                status=ParseStatus.CANCELLED,
                finished_at=now,
                failure_reason=None,
                updated_by=actor,
            )
        )

    def snapshot(self, task_id: int) -> RowMapping | None:
        snapshot = resume_parse_snapshot.c
        return one(
            self.connection,
            select(resume_parse_snapshot).where(
                snapshot.parse_task_id == task_id,
                snapshot.is_deleted == 0,
            ),
        )

    def add_snapshot(self, task_id: int, actor: str, **fields) -> int:
        return inserted(
            self.connection,
            resume_parse_snapshot,
            parse_task_id=task_id,
            **actor_fields(actor),
            **fields,
        )

    def complete_snapshot(
        self,
        snapshot_id: int,
        actor: str,
        *,
        parser_version: str,
        parsed_json: dict,
        raw_text: str | None = None,
    ) -> None:
        snapshot = resume_parse_snapshot.c
        fields = {
            "parser_version": parser_version,
            "parsed_json": parsed_json,
            "updated_by": actor,
        }
        if raw_text is not None:
            fields["raw_text"] = raw_text
        self.connection.execute(
            update(resume_parse_snapshot)
            .where(snapshot.id == snapshot_id, snapshot.is_deleted == 0)
            .values(**fields)
        )

    def details(self, table: Table, resume_id: int) -> list[RowMapping]:
        self._check_details(table)
        sort = (table.c.sort_no, table.c.id) if "sort_no" in table.c else (table.c.id,)
        return list(
            self.connection.execute(
                select(table)
                .where(
                    table.c.resume_id == resume_id,
                    table.c.is_deleted == 0,
                )
                .order_by(*sort)
            ).mappings()
        )

    def sync_details(
        self, table: Table, resume_id: int, actor: str, rows: list[dict]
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
        existing = self.details(table, resume_id)
        ids = []
        for position, values in enumerate(rows):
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
