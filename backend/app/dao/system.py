from datetime import timedelta
from uuid import uuid4

from sqlalchemy import Connection, func, insert, literal, select, update

from app.common.util.database_util import database_now, inserted, one
from app.models.system import sys_export, sys_export_item, sys_operation_log


def write_operation_log(
    connection: Connection,
    domain: str,
    subject_id: int,
    *,
    action: str,
    reason: str | None = None,
    actor: str,
) -> None:
    connection.execute(
        insert(sys_operation_log).values(
            domain=domain,
            subject_id=subject_id,
            action=action,
            reason=reason,
            created_by=actor,
        )
    )


def list_operation_logs(
    connection: Connection,
    domain: str,
    subject_id: int,
    *,
    limit: int | None = None,
    excluded_actions: tuple[str, ...] = (),
):
    log = sys_operation_log.c
    query = select(sys_operation_log).where(
        log.domain == domain, log.subject_id == subject_id
    )
    if excluded_actions:
        query = query.where(log.action.notin_(excluded_actions))
    return connection.execute(query.order_by(log.id.desc()).limit(limit)).mappings()


class ExportDAO:
    """Persist export jobs for a specific business domain."""

    def __init__(self, connection: Connection, domain: str):
        self.connection = connection
        self.domain = domain

    def create(
        self,
        *,
        kind: str,
        item_count: int,
        actor: str,
        retry_of: int | None = None,
    ) -> int:
        return inserted(
            self.connection,
            sys_export,
            domain=self.domain,
            kind=kind,
            status="pending",
            retry_of=retry_of,
            item_count=item_count,
            created_by=actor,
        )

    def add_item(
        self,
        export_id: int,
        *,
        ordinal: int,
        subject_id: int,
        payload_cipher: bytes | None = None,
        file_id: str | None = None,
        file_name: str | None = None,
    ) -> None:
        self.connection.execute(
            insert(sys_export_item).values(
                export_id=export_id,
                ordinal=ordinal,
                subject_id=subject_id,
                payload_cipher=payload_cipher,
                file_id=file_id,
                file_name=file_name,
            )
        )

    def copy_items(self, source_id: int, target_id: int) -> None:
        item = sys_export_item.c
        fields = (
            item.ordinal,
            item.subject_id,
            item.payload_cipher,
            item.file_id,
            item.file_name,
        )
        self.connection.execute(
            insert(sys_export_item).from_select(
                ["export_id", *(column.name for column in fields)],
                self._items(source_id, literal(target_id), *fields),
            )
        )

    def list_items(self, export_id: int):
        item = sys_export_item.c
        return self.connection.execute(
            self._items(
                export_id, item.ordinal, item.subject_id, item.file_id, item.file_name
            ).order_by(item.ordinal)
        ).mappings()

    def stream_payloads(self, export_id: int):
        item = sys_export_item.c
        return self.connection.execute(
            self._items(export_id, item.subject_id, item.payload_cipher, item.file_name)
            .order_by(item.ordinal)
            .execution_options(yield_per=1)
        ).mappings()

    def _items(self, export_id: int, *columns):
        item = sys_export_item.c
        job = sys_export.c
        return (
            select(*columns)
            .select_from(sys_export_item.join(sys_export, job.id == item.export_id))
            .where(item.export_id == export_id, job.domain == self.domain)
        )

    def get(self, export_id: int, *, lock: bool = False):
        job = sys_export.c
        query = select(sys_export).where(job.domain == self.domain, job.id == export_id)
        return one(self.connection, query.with_for_update() if lock else query)

    def count(self) -> int:
        return self.connection.scalar(
            select(func.count())
            .select_from(sys_export)
            .where(sys_export.c.domain == self.domain)
        )

    def list(self, offset: int, limit: int):
        job = sys_export.c
        return self.connection.execute(
            select(sys_export)
            .where(job.domain == self.domain)
            .order_by(job.id.desc())
            .offset(offset)
            .limit(limit)
        ).mappings()

    def expire(self, limit: int, error_message: str) -> int:
        job = sys_export.c
        now = database_now(self.connection)
        ids = list(
            self.connection.scalars(
                select(job.id)
                .where(
                    job.domain == self.domain,
                    job.status == "running",
                    job.lease_expire_at <= now,
                )
                .order_by(job.lease_expire_at, job.id)
                .limit(limit)
                .with_for_update(skip_locked=True)
            )
        )
        if ids:
            self.connection.execute(
                update(sys_export)
                .where(job.domain == self.domain, job.id.in_(ids))
                .values(status="failed", finished_at=now, error_message=error_message)
            )
        return len(ids)

    def claim(self, lease_seconds: int):
        job = sys_export.c
        record = one(
            self.connection,
            select(sys_export)
            .where(job.domain == self.domain, job.status == "pending")
            .order_by(job.id)
            .limit(1)
            .with_for_update(skip_locked=True),
        )
        if record is None:
            return None
        now = database_now(self.connection)
        owner = uuid4().hex
        self.connection.execute(
            update(sys_export)
            .where(job.domain == self.domain, job.id == record["id"])
            .values(
                status="running",
                locked_by=owner,
                lease_expire_at=now + timedelta(seconds=lease_seconds),
            )
        )
        return dict(record) | {"locked_by": owner}

    def finish(
        self,
        export_id: int,
        owner: str,
        *,
        file_id: str | None = None,
        size: int | None = None,
        error: str | None = None,
    ) -> bool:
        job = sys_export.c
        now = database_now(self.connection)
        result = self.connection.execute(
            update(sys_export)
            .where(
                job.domain == self.domain,
                job.id == export_id,
                job.status == "running",
                job.locked_by == owner,
                job.lease_expire_at > now,
            )
            .values(
                status="ready" if file_id else "failed",
                file_id=file_id,
                size_bytes=size,
                error_message=error,
                finished_at=now,
            )
        )
        return bool(result.rowcount)
