"""Persistence for one frozen input and its independently leased dimensions."""

from dataclasses import dataclass
from datetime import datetime, timedelta
from uuid import uuid4

from sqlalchemy import select, update

from app.common.util.database_util import database_now, inserted
from app.models.talent.profile_versioning import (
    DIMENSION_TABLES,
)
from app.models.talent.profile_versioning import (
    talent_profile_build as build,
)
from app.models.talent.profile_versioning import (
    talent_profile_dimension_task as task,
)


@dataclass(frozen=True)
class DimensionClaim:
    build_id: int
    dimension: str
    token: str
    inputs: dict
    assessed_at: datetime


def create_build(connection, talent_id, inputs, digest, generator, now):
    """Caller holds the current profile lock until this transaction commits."""
    connection.execute(
        update(build)
        .where(build.c.talent_id == talent_id, build.c.status == "running")
        .values(status="superseded")
    )
    build_id = inserted(
        connection,
        build,
        talent_id=talent_id,
        input_digest=digest,
        frozen_input=inputs,
        status="running",
        assessed_at=now,
        generator_version=generator,
    )
    connection.execute(
        task.insert(),
        [
            {"build_id": build_id, "dimension": key, "status": "pending"}
            for key in DIMENSION_TABLES
        ],
    )
    return build_id


def claim_dimensions(connection, limit, lease_seconds):
    now = database_now(connection)
    query = (
        select(
            task.c.build_id, task.c.dimension, build.c.frozen_input, build.c.assessed_at
        )
        .join(build, build.c.id == task.c.build_id)
        .where(task.c.status == "pending", build.c.status == "running")
        .order_by(task.c.build_id, task.c.dimension)
        .limit(limit)
        .with_for_update(skip_locked=True)
    )
    claims = []
    for row in connection.execute(query).all():
        token = uuid4().hex
        connection.execute(
            update(task)
            .where(task.c.build_id == row.build_id, task.c.dimension == row.dimension)
            .values(
                status="running",
                attempts=task.c.attempts + 1,
                lease_token=token,
                lease_until=now + timedelta(seconds=lease_seconds),
                failure_reason=None,
            )
        )
        claims.append(
            DimensionClaim(
                row.build_id, row.dimension, token, row.frozen_input, row.assessed_at
            )
        )
    return claims


def finish_dimension(connection, claim, *, result=None, failure=None):
    if (result is None) == (failure is None):
        raise ValueError("维度任务须有结果或失败原因")
    active = select(build.c.id).where(
        build.c.id == claim.build_id, build.c.status == "running"
    )
    return bool(
        connection.execute(
            update(task)
            .where(
                task.c.build_id == claim.build_id,
                task.c.dimension == claim.dimension,
                task.c.build_id.in_(active),
                task.c.status == "running",
                task.c.lease_token == claim.token,
                task.c.lease_until > database_now(connection),
            )
            .values(
                status="succeeded" if failure is None else "failed",
                result=result,
                failure_reason=failure,
                lease_token=None,
                lease_until=None,
            )
        ).rowcount
    )


def completed_build_ids(connection, limit):
    unfinished = (
        select(task.c.dimension)
        .where(task.c.build_id == build.c.id, task.c.status != "succeeded")
        .exists()
    )
    return connection.scalars(
        select(build.c.id)
        .where(build.c.status == "running", ~unfinished)
        .order_by(build.c.id)
        .limit(limit)
    ).all()
