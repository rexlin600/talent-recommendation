"""Coordinate archive changes with retirement of derived portrait data."""

from collections.abc import Mapping, Sequence

from app.dao.job.archive import JobDAO
from app.services.job.portrait.knowledge import sync_job_portrait_occurrences


def _invalidate_portrait(dao: JobDAO, job_id: int, actor: str) -> None:
    if dao.invalidate_current_portrait(job_id, actor):
        sync_job_portrait_occurrences(dao.connection, job_id, None, [], actor=actor)


def materialize_current(
    dao: JobDAO,
    job_id: int,
    snapshot_id: int,
    actor: str,
    *,
    fields: Mapping,
    details: Mapping[str, Sequence[Mapping]] | None = None,
) -> bool:
    with dao.connection.begin_nested():
        changed = dao.materialize_current(
            job_id, snapshot_id, actor, fields=fields, details=details
        )
        if changed:
            _invalidate_portrait(dao, job_id, actor)
        return changed


def save_current(
    dao: JobDAO,
    job_id: int,
    edit_token: int,
    actor: str,
    *,
    fields: Mapping,
    details: Mapping[str, Sequence[Mapping]] | None = None,
) -> bool:
    with dao.connection.begin_nested():
        changed = dao.save_current(
            job_id, edit_token, actor, fields=fields, details=details
        )
        if changed:
            _invalidate_portrait(dao, job_id, actor)
        return changed
