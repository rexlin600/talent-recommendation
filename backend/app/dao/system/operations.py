"""Persistence for shared operation logs."""

from sqlalchemy import Connection, insert, select

from app.models.system import sys_operation_log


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
