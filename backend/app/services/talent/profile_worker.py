"""XXL-JOB lifecycle for independently leased dimensions and atomic publication."""

from collections import Counter
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime
from decimal import ROUND_HALF_UP, Decimal

from sqlalchemy import Engine, and_, func, or_, select, update
from sqlalchemy.exc import DBAPIError

from app.common.enums.talent_enums import ProfileState
from app.common.util.database_util import database_lock, database_now, one
from app.dao import profile_work
from app.dao.talent_construction import lock_talents
from app.dao.talent_profile import freeze_inputs, input_digest, write_version
from app.models.talent import talent_profile as profile
from app.models.talent.profile_versioning import (
    DIMENSION_TABLES,
    talent_profile_outbox,
    talent_profile_version,
)
from app.models.talent.profile_versioning import (
    talent_profile_build as build,
)
from app.models.talent.profile_versioning import (
    talent_profile_dimension_task as task,
)
from app.services.talent.profile_dimensions import generate_dimension
from app.services.talent.profile_display import directory_preview
from app.services.talent.profile_findings import summarize
from app.services.talent.profile_projection import replace_current

GENERATOR_VERSION = "portrait-rules-6"
MAX_PROFILE_WORKERS = 20
_PENDING = (ProfileState.PENDING, ProfileState.UPDATE_PENDING)


def build_digest(inputs: dict, assessed_at: datetime) -> bytes:
    return input_digest(
        {
            "generator": GENERATOR_VERSION,
            "assessment_date": assessed_at.date().isoformat(),
            "inputs": inputs,
        }
    )


def _queued_state(row):
    return (
        ProfileState.UPDATE_PENDING if row["profile_version"] else ProfileState.PENDING
    )


def _same_edition(c, row, digest):
    if not row["profile_version"] or row["input_digest"] != digest:
        return False
    v = talent_profile_version.c
    return (
        c.scalar(
            select(v.input_digest).where(
                v.talent_id == row["talent_id"],
                v.profile_version == row["profile_version"],
                func.json_extract(v.summary, "$.risk_assessment").is_not(None),
            )
        )
        == digest
    )


def _work_years(inputs):
    values = inputs["facts"].get("resume_basic", [])
    months = next(
        (
            r.get("total_work_months")
            for r in values
            if r["resume_id"] == inputs["primary_resume_id"]
        ),
        None,
    )
    if months is None:
        return None
    years = (Decimal(months) / 12).quantize(Decimal("0.1"), rounding=ROUND_HALF_UP)
    # The immutable input retains all months even outside the DECIMAL(4,1) projection.
    return years if years <= Decimal("999.9") else None


def _recoverable(now):
    return or_(
        task.c.status == "failed",
        and_(task.c.status == "running", task.c.lease_until <= now),
    )


def _lock_profile(connection, owner):
    # Read candidates on a separate connection first. Lock the owner before the
    # first consistent read, so a waiter observes the preceding writer's commit.
    lock_talents(connection, [owner])
    return one(
        connection,
        select(profile)
        .where(profile.c.talent_id == owner, profile.c.is_deleted == 0)
        .with_for_update(),
    )


def _change_profile(connection, owner, actor, state, **values):
    connection.execute(
        update(profile)
        .where(profile.c.talent_id == owner, profile.c.is_deleted == 0)
        .values(
            state=state,
            updated_by=actor,
            failure_code=None,
            failure_reason=None,
            **values,
        )
    )


def _finish_build(connection, build_id, status):
    connection.execute(
        update(build)
        .where(build.c.id == build_id, build.c.status == "running")
        .values(status=status)
    )


class ProfileWorker:
    def __init__(self, engine: Engine, actor: str):
        self.engine = engine.execution_options(isolation_level="REPEATABLE READ")
        self.actor = actor

    def _prepare(self, owner, *, upgrade_version=None):
        with self.engine.begin() as c:
            row = _lock_profile(c, owner)
            if row is None:
                return "skipped"
            now = database_now(c)
            upgrade = (
                upgrade_version is not None
                and row["state"] == ProfileState.AVAILABLE
                and row["profile_version"] == upgrade_version
            )
            if row["state"] not in _PENDING and not upgrade:
                return "skipped"
            inputs = freeze_inputs(c, owner)
            old = one(
                c,
                select(build.c.id, build.c.input_digest)
                .where(build.c.talent_id == owner, build.c.status == "running")
                .with_for_update(),
            )
            if inputs is None:
                if old:
                    _finish_build(c, old["id"], "superseded")
                _change_profile(c, owner, self.actor, ProfileState.WITHDRAWN)
                return "withdrawn"
            digest = build_digest(inputs, now)
            if _same_edition(c, row, digest):
                if old:
                    _finish_build(c, old["id"], "superseded")
                _change_profile(c, owner, self.actor, ProfileState.AVAILABLE)
                return "reused"
            if old and old["input_digest"] == digest:
                _change_profile(c, owner, self.actor, ProfileState.RUNNING)
                return "reused"
            profile_work.create_build(c, owner, inputs, digest, GENERATOR_VERSION, now)
            _change_profile(c, owner, self.actor, ProfileState.RUNNING)
            return "prepared"

    def _run_dimension(self, claim):
        try:
            items = generate_dimension(claim.dimension, claim.inputs, claim.assessed_at)
        except Exception:  # noqa: BLE001 - a failed dimension remains independently retryable
            with self.engine.begin() as c:
                accepted = profile_work.finish_dimension(
                    c, claim, failure="结构化画像维度生成失败"
                )
            return "failed" if accepted else "skipped"
        with self.engine.begin() as c:
            accepted = profile_work.finish_dimension(c, claim, result=items)
        return "processed" if accepted else "skipped"

    def dispatch(self, limit: int, lease_seconds: int) -> dict[str, int]:
        counts = Counter(
            dict.fromkeys(
                (
                    "prepared",
                    "reused",
                    "withdrawn",
                    "claimed",
                    "processed",
                    "failed",
                    "skipped",
                ),
                0,
            )
        )
        # This lock serializes only the global capacity check and claims. The
        # parallel generators run after it is released and outside transactions.
        with database_lock(self.engine, "portrait-dispatch") as acquired:
            if not acquired:
                counts["skipped"] += 1
                return dict(counts)
            with self.engine.connect() as c:
                running = c.scalar(
                    select(func.count())
                    .select_from(task.join(build, build.c.id == task.c.build_id))
                    .where(
                        build.c.status == "running",
                        task.c.status == "running",
                        task.c.lease_until > database_now(c),
                    )
                )
                capacity = min(limit, max(0, MAX_PROFILE_WORKERS - running))
                pending = c.scalar(
                    select(func.count())
                    .select_from(task.join(build, build.c.id == task.c.build_id))
                    .where(build.c.status == "running", task.c.status == "pending")
                )
                prepare_limit = min(
                    limit,
                    (max(0, capacity - pending) + len(DIMENSION_TABLES) - 1)
                    // len(DIMENSION_TABLES),
                )
                owners = (
                    c.scalars(
                        select(profile.c.talent_id)
                        .where(profile.c.is_deleted == 0, profile.c.state.in_(_PENDING))
                        .order_by(profile.c.talent_id)
                        .limit(prepare_limit)
                    ).all()
                    if prepare_limit
                    else []
                )
                upgrades = []
                if len(owners) < prepare_limit:
                    v, p = talent_profile_version.c, profile.c
                    upgrades = c.execute(
                        select(p.talent_id, p.profile_version)
                        .join(
                            talent_profile_version,
                            and_(
                                v.talent_id == p.talent_id,
                                v.profile_version == p.profile_version,
                            ),
                        )
                        .where(
                            p.is_deleted == 0,
                            p.state == ProfileState.AVAILABLE,
                            func.json_extract(v.summary, "$.risk_assessment").is_(None),
                        )
                        .order_by(p.talent_id)
                        .limit(prepare_limit - len(owners))
                    ).all()
            for owner in owners:
                counts[self._prepare(owner)] += 1
            for owner, version in upgrades:
                counts[self._prepare(owner, upgrade_version=version)] += 1
            if not capacity:
                return dict(counts)
            with self.engine.begin() as c:
                claims = profile_work.claim_dimensions(c, capacity, lease_seconds)
        counts["claimed"] = len(claims)
        if claims:
            with ThreadPoolExecutor(
                max_workers=len(claims), thread_name_prefix="portrait-dimension"
            ) as pool:
                counts.update(pool.map(self._run_dimension, claims))
        return dict(counts)

    def _check_current(self, c, row, job, now):
        owner = job["talent_id"]
        inputs = freeze_inputs(c, owner)
        if inputs is None:
            _finish_build(c, job["id"], "superseded")
            _change_profile(c, owner, self.actor, ProfileState.WITHDRAWN)
            return "withdrawn"
        if (
            row["state"] != ProfileState.RUNNING
            or build_digest(inputs, now) != job["input_digest"]
        ):
            _finish_build(c, job["id"], "superseded")
            _change_profile(c, owner, self.actor, _queued_state(row))
            return "superseded"
        return None

    def _lock_work(self, c, owner, build_id):
        row = _lock_profile(c, owner)
        job = one(
            c,
            select(build)
            .where(build.c.id == build_id, build.c.talent_id == owner)
            .with_for_update(),
        )
        if job and row is None:
            _finish_build(c, build_id, "superseded")
        return row, job

    def recover(self, limit: int, max_attempts: int) -> dict[str, int]:
        counts = Counter(
            dict.fromkeys(
                ("requeued", "failed", "superseded", "withdrawn", "skipped"), 0
            )
        )
        with self.engine.connect() as c:
            candidates = c.execute(
                select(build.c.talent_id, task.c.build_id, task.c.dimension)
                .join(build, build.c.id == task.c.build_id)
                .where(build.c.status == "running", _recoverable(database_now(c)))
                .order_by(task.c.build_id, task.c.dimension)
                .limit(limit)
            ).all()
        for owner, build_id, dim in candidates:
            with self.engine.begin() as c:
                row, job = self._lock_work(c, owner, build_id)
                if row is None or job is None or job["status"] != "running":
                    counts["skipped"] += 1
                    continue
                now = database_now(c)
                if stale := self._check_current(c, row, job, now):
                    counts[stale] += 1
                    continue
                where = (
                    task.c.build_id == build_id,
                    task.c.dimension == dim,
                    _recoverable(now),
                )
                attempts = c.scalar(
                    select(task.c.attempts).where(*where).with_for_update()
                )
                if attempts is None:
                    counts["skipped"] += 1
                elif attempts >= max_attempts:
                    _finish_build(c, build_id, "failed")
                    c.execute(
                        update(task)
                        .where(*where)
                        .values(
                            status="failed",
                            lease_token=None,
                            lease_until=None,
                            failure_reason="已达到维度尝试上限",
                        )
                    )
                    c.execute(
                        update(profile)
                        .where(profile.c.talent_id == owner)
                        .values(
                            state=ProfileState.FAILED,
                            failure_code="DIMENSION_ATTEMPTS_EXHAUSTED",
                            failure_reason="维度重试次数已达上限",
                            updated_by=self.actor,
                        )
                    )
                    counts["failed"] += 1
                else:
                    c.execute(
                        update(task)
                        .where(*where)
                        .values(
                            status="pending",
                            result=None,
                            lease_token=None,
                            lease_until=None,
                            failure_reason=None,
                        )
                    )
                    counts["requeued"] += 1
        return dict(counts)

    def _publish(self, owner, build_id):
        with self.engine.begin() as c:
            row, job = self._lock_work(c, owner, build_id)
            if row is None or job is None or job["status"] != "running":
                return "skipped"
            now = database_now(c)
            if stale := self._check_current(c, row, job, now):
                return stale
            results = c.execute(
                select(task.c.dimension, task.c.status, task.c.result)
                .where(task.c.build_id == build_id)
                .order_by(task.c.dimension)
                .with_for_update()
            ).all()
            if any(entry.status != "succeeded" for entry in results):
                return "skipped"
            dimensions = {entry.dimension: entry.result for entry in results}
            if set(dimensions) != set(DIMENSION_TABLES) or any(
                not isinstance(items, list)
                or any(
                    not isinstance(item, dict)
                    or not isinstance(item.get("label"), str)
                    or not isinstance(item.get("detail"), str)
                    for item in items
                )
                for items in dimensions.values()
            ):
                return self._invalid_edition(c, owner, build_id)
            if _same_edition(c, row, job["input_digest"]):
                _finish_build(c, build_id, "superseded")
                _change_profile(c, owner, self.actor, ProfileState.AVAILABLE)
                return "reused"
            try:
                with c.begin_nested():
                    return self._commit_edition(c, row, job, dimensions, now)
            except (KeyError, ValueError, TypeError, AttributeError):
                # Invalid persisted JSON is permanent; roll back its partial writes
                # and let unrelated ready editions publish in the same sweep.
                return self._invalid_edition(c, owner, build_id)

    def _invalid_edition(self, c, owner, build_id):
        _finish_build(c, build_id, "failed")
        c.execute(
            update(profile)
            .where(profile.c.talent_id == owner)
            .values(
                state=ProfileState.FAILED,
                failure_code="INVALID_DIMENSIONS",
                failure_reason="画像构建结果或证据不完整",
                updated_by=self.actor,
            )
        )
        return "failed"

    def _commit_edition(self, c, row, job, dimensions, now):
        owner, build_id = job["talent_id"], job["id"]
        inputs = job["frozen_input"]
        summary = summarize(inputs, dimensions, job["assessed_at"])
        summary["directory"] = directory_preview(
            dimensions, summary.get("risk_assessment")
        )
        version = row["profile_version"] + 1
        write_version(
            c,
            profile_version=version,
            build_id=build_id,
            digest=job["input_digest"],
            assessed_at=job["assessed_at"],
            frozen=inputs,
            summary=summary,
            dimensions=dimensions,
        )
        replace_current(c, inputs, dimensions, summary, self.actor)
        _change_profile(
            c,
            owner,
            self.actor,
            ProfileState.AVAILABLE,
            profile_version=version,
            input_digest=job["input_digest"],
            generator_version=job["generator_version"],
            resume_primary_id=inputs["primary_resume_id"],
            generated_at=now,
            total_work_years=_work_years(inputs),
            summary_text=summary["summary_text"],
        )
        c.execute(
            talent_profile_outbox.insert().values(
                talent_id=owner, profile_version=version
            )
        )
        _finish_build(c, build_id, "published")
        return "published"

    def publish(self, limit: int) -> dict[str, int]:
        counts = Counter(
            dict.fromkeys(
                ("published", "reused", "superseded", "withdrawn", "failed", "skipped"),
                0,
            )
        )
        with self.engine.connect() as c:
            ready = profile_work.completed_build_ids(c, limit)
            candidates = (
                c.execute(
                    select(build.c.talent_id, build.c.id)
                    .where(build.c.id.in_(ready))
                    .order_by(build.c.id)
                ).all()
                if ready
                else []
            )
        for owner, build_id in candidates:
            try:
                counts[self._publish(owner, build_id)] += 1
            except DBAPIError:
                # All edition writes rolled back; a later sweep may retry this build.
                counts["errors"] += 1
        return dict(counts)
