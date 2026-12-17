"""Progress counters for shared parse batches.

Only the most recent live attempt for each input contributes to the batch.
Attempt claims/finalization update counters in the caller's transaction.
"""

from collections import Counter

from sqlalchemy import select, update
from sqlalchemy.dialects.mysql import insert

from app.common.util.database_util import actor_fields, database_now, one
from app.models.parsing import ParseBatchType, parse_snapshot, parse_task

_PENDING, _RUNNING, _SUCCESS, _FAILED, _CANCELLED = range(1, 6)


def resume_batch(connection, batch_key, actor, *, label=None):
    t = parse_task.c
    fields = dict(
        batch_type=ParseBatchType.RESUME,
        batch_key=batch_key,
        batch_label=label,
        submitted_at=database_now(connection),
        **actor_fields(actor),
    )
    stmt = insert(parse_task).values(**fields)
    # Unique key and InnoDB serialize racing uploads without allocating duplicate batches.
    connection.execute(stmt.on_duplicate_key_update(id=t.id))
    return connection.scalar(
        select(t.id)
        .where(
            t.batch_type == ParseBatchType.RESUME,
            t.batch_key == batch_key,
            t.is_deleted == 0,
        )
        .with_for_update()
    )


def add_progress(connection, snapshot_id, *, old=None, new=None):
    """Return the counted attempt's identity, or None for a superseded attempt."""
    s = parse_snapshot.c
    record = one(
        connection,
        select(
            s.parse_task_id, s.batch_type, s.instance_id, s.input_id, s.attempt_no
        ).where(s.id == snapshot_id),
    )
    if record is None:
        raise ValueError("Parse progress requires a saved attempt")
    if (
        connection.scalar(
            select(s.id)
            .where(
                s.batch_type == record.batch_type,
                s.parse_task_id == record.parse_task_id,
                s.instance_id == record.instance_id,
                s.input_id == record.input_id,
                s.is_deleted == 0,
                s.attempt_no > record.attempt_no,
            )
            .limit(1)
        )
        is not None
    ):
        return
    t = parse_task.c
    parent = one(
        connection,
        select(parse_task)
        .where(
            t.id == record.parse_task_id,
            t.batch_type == record.batch_type,
        )
        .with_for_update(),
    )
    counts = Counter(
        {
            _SUCCESS: parent.succeeded_count,
            _FAILED: parent.failed_count,
            _CANCELLED: parent.cancelled_count,
            _RUNNING: parent.running_count,
            _PENDING: parent.total_count
            - parent.succeeded_count
            - parent.failed_count
            - parent.cancelled_count
            - parent.running_count,
        }
    )
    if old is not None:
        counts[old] -= 1
    if new is not None:
        counts[new] += 1
    if any(value < 0 for value in counts.values()):
        raise ValueError(
            "Parse progress conflict: active attempts do not match batch counters"
        )
    total = sum(counts.values())
    if not total or counts[_PENDING] == total:
        status = 1
    elif counts[_RUNNING] or counts[_PENDING]:
        status = 2
    elif counts[_SUCCESS] == total:
        status = 3
    elif counts[_FAILED] == total:
        status = 4
    elif counts[_CANCELLED] == total:
        status = 6
    else:
        status = 5
    connection.execute(
        update(parse_task)
        .where(t.id == parent.id)
        .values(
            batch_status=status,
            total_count=total,
            succeeded_count=counts[_SUCCESS],
            failed_count=counts[_FAILED],
            running_count=counts[_RUNNING],
            cancelled_count=counts[_CANCELLED],
        )
    )
    return record
