"""Independent, lease-protected publication of inferred job portraits."""

from datetime import datetime, timedelta

from sqlalchemy import exists, insert, literal, select, update
from sqlalchemy.engine import Connection

from app.common.enums.job_enums import JobParseStatus
from app.common.util.database_util import actor_fields, database_now, inserted, one
from app.common.util.datetime_util import api_time
from app.dao.job import JobDAO
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.models.job import job, job_parse_snapshot
from app.models.job_portrait import (
    job_portrait_build,
    job_portrait_condition,
    job_profile,
)
from app.schemas.job_portrait import PORTRAIT_DIMENSIONS, JobPortraitState
from app.services.job.knowledge import resolve_job_fields, resolve_job_industry_name
from app.services.job.portrait_facts import (
    MINIMUM_EDUCATION,
    PRODUCER_VERSION,
    PortraitInputs,
    PortraitOriginal,
    prepare_portrait_inputs,
)

_CONDITIONS = (
    "tier",
    "dimension",
    "kind",
    "label",
    "basis",
    "concept_code",
    "certificate_id",
    "min_value",
    "max_value",
    "unit",
    "min_proficiency_code",
    "experience_group",
    "evidence",
)
_EXPOSED = (
    "id",
    "job_id",
    "job_profile_id",
    "state",
    "model_version",
    "producer_version",
    "attempt_no",
    "failure_code",
    "failure_reason",
)
_CATALOG_KINDS = {
    "skill": 1,
    "tool": 2,
    "method": 3,
    "language": 4,
    "certificate": 5,
    "industry": 6,
    "role": 7,
    "experience": 8,
    "major": 9,
    "function": 7,
}
_PORTRAIT_DIMENSIONS_WITHOUT_OTHER = tuple(
    dimension.model_copy(
        update={"types": [item for item in dimension.types if item.kind != "other"]}
    )
    if dimension.key == "occupation"
    else dimension
    for dimension in PORTRAIT_DIMENSIONS
)


def _conflict(message):
    return BusinessError(ErrorCode.VERSION_CONFLICT, message)


class JobPortraitDAO:
    def __init__(self, connection: Connection, tenant_id: int = 0):
        self.connection = connection
        self.tenant_id = tenant_id

    def _head(self, job_id: int, *, lock=False):
        j = job.c
        stmt = select(j.id, j.facts_token).where(
            j.id == job_id,
            j.tenant_id == self.tenant_id,
            j.is_deleted == 0,
            j.parse_snapshot_id.is_not(None),
            j.confirmed_at.is_not(None),
        )
        return one(self.connection, stmt.with_for_update() if lock else stmt)

    def _ensure_profile(self, job_id: int, actor: str) -> int:
        q = job_profile.c
        identity = self.connection.scalar(
            select(q.id).where(q.job_id == job_id).with_for_update()
        )
        if identity is None:
            return inserted(
                self.connection, job_profile, job_id=job_id, **actor_fields(actor)
            )
        self.connection.execute(
            update(job_profile)
            .where(q.id == identity, q.is_deleted != 0)
            .values(current_build_id=None, is_deleted=0, updated_by=actor)
        )
        return identity

    def _owned_profile(self, build):
        j, q = job.c, job_profile.c
        return (
            select(q.job_id)
            .select_from(job_profile.join(job, j.id == q.job_id))
            .where(
                q.id == build.job_profile_id,
                q.is_deleted == 0,
                j.tenant_id == self.tenant_id,
                j.is_deleted == 0,
            )
        )

    def _prepare(self, job_id: int) -> PortraitInputs | None:
        data = JobDAO(self.connection, self.tenant_id).read_current_fact(job_id)
        if data is None:
            return None
        fact = data["profile"]
        snapshot = job_parse_snapshot.c
        saved = one(
            self.connection,
            select(snapshot.id, snapshot.input_text, snapshot.raw_text).where(
                snapshot.id == fact["parse_snapshot_id"],
                snapshot.job_id == job_id,
                snapshot.is_deleted == 0,
                snapshot.status == JobParseStatus.SUCCEEDED,
            ),
        )
        original = None
        if saved is not None:
            if saved.input_text and saved.input_text.strip():
                original = PortraitOriginal(saved.id, "input_text", saved.input_text)
            elif saved.raw_text and saved.raw_text.strip():
                original = PortraitOriginal(saved.id, "raw_text", saved.raw_text)
        return prepare_portrait_inputs(
            fact,
            data["details"],
            field_source_ids=data["field_source_ids"],
            original=original,
            industry_name=resolve_job_industry_name(
                self.connection, fact.get("industry_concept_code")
            ),
        )

    def enqueue(
        self, job_id: int, facts_token: int, model_version: str, actor: str
    ) -> dict:
        head = self._head(job_id, lock=True)
        if head is None or head.facts_token != facts_token:
            raise _conflict("岗位原始档案已更新，请刷新后重新生成画像。")
        prepared = self._prepare(job_id)
        if prepared is None:
            raise _conflict("请先确认岗位原始档案。")
        digest = prepared.digest(model_version)
        profile_id = self._ensure_profile(job_id, actor)
        q, p = job_profile.c, job_portrait_build.c
        self.connection.execute(
            update(job_profile)
            .where(
                q.id == profile_id,
                q.current_build_id.is_not(None),
                ~exists(
                    select(p.id).where(
                        p.id == q.current_build_id,
                        p.job_profile_id == q.id,
                        p.facts_token == facts_token,
                        p.state == JobPortraitState.READY,
                        p.is_deleted == 0,
                    )
                ),
            )
            .values(current_build_id=None, updated_by=actor)
        )
        existing = one(
            self.connection,
            select(job_portrait_build, literal(job_id).label("job_id")).where(
                p.job_profile_id == profile_id,
                p.facts_token == facts_token,
                p.input_digest == digest,
                p.is_deleted == 0,
            ),
        )
        if existing is not None:
            return self._public(existing)
        identity = inserted(
            self.connection,
            job_portrait_build,
            job_profile_id=profile_id,
            facts_token=facts_token,
            input_digest=digest,
            model_version=model_version,
            producer_version=PRODUCER_VERSION,
            state=JobPortraitState.QUEUED,
            **actor_fields(actor),
        )
        row = self._by_id(identity, job_id)
        return self._public(row)

    def seed_current(self, model_version: str, actor: str, limit: int) -> int:
        """Queue current confirmed facts from before the portrait feature existed."""
        j, q, p = job.c, job_profile.c, job_portrait_build.c
        rows = self.connection.execute(
            select(j.id, j.facts_token)
            .select_from(
                job.outerjoin(job_profile, (q.job_id == j.id) & (q.is_deleted == 0))
            )
            .where(
                j.tenant_id == self.tenant_id,
                j.is_deleted == 0,
                j.parse_snapshot_id.is_not(None),
                j.confirmed_at.is_not(None),
                ~exists(
                    select(p.id).where(
                        p.job_profile_id == q.id,
                        p.facts_token == j.facts_token,
                        p.model_version == model_version,
                        p.producer_version == PRODUCER_VERSION,
                        p.is_deleted == 0,
                    )
                ),
            )
            .order_by(j.id)
            .limit(limit)
        ).all()
        queued = 0
        for row in rows:
            try:
                self.enqueue(row.id, row.facts_token, model_version, actor)
            except BusinessError as error:
                if error.code != ErrorCode.VERSION_CONFLICT:
                    raise
            else:
                queued += 1
        return queued

    def current(self, job_id: int, *, ready_only=False) -> dict | None:
        j, q, p = job.c, job_profile.c, job_portrait_build.c
        query = (
            select(job_portrait_build, j.id.label("job_id"))
            .select_from(
                job_portrait_build.join(job_profile, q.id == p.job_profile_id).join(
                    job, j.id == q.job_id
                )
            )
            .where(
                j.id == job_id,
                j.tenant_id == self.tenant_id,
                j.is_deleted == 0,
                j.parse_snapshot_id.is_not(None),
                j.confirmed_at.is_not(None),
                q.is_deleted == 0,
                p.facts_token == j.facts_token,
                p.is_deleted == 0,
                p.state != JobPortraitState.SUPERSEDED,
            )
            .order_by(p.id.desc())
            .limit(1)
        )
        published = query.where(
            p.id == q.current_build_id, p.state == JobPortraitState.READY
        )
        row = one(self.connection, published if ready_only else query)
        if (
            not ready_only
            and row is not None
            and row.producer_version == PRODUCER_VERSION
            and row.state in (JobPortraitState.QUEUED, JobPortraitState.RUNNING)
            and (previous := one(self.connection, published)) is not None
        ):
            return self._public(previous) | {
                "refresh_available": False,
                "refreshing": True,
            }
        return self._public(row) if row is not None else None

    def _by_id(self, build_id, job_id):
        p = job_portrait_build.c
        return one(
            self.connection,
            select(job_portrait_build, literal(job_id).label("job_id")).where(
                p.id == build_id,
                self._owned_profile(p).where(job.c.id == job_id).exists(),
            ),
        )

    def _public(self, row):
        c = job_portrait_condition.c
        conditions = []
        if row["state"] == JobPortraitState.READY:
            conditions = (
                self.connection.execute(
                    select(c.id, c.sort_order, *(c[key] for key in _CONDITIONS))
                    .where(
                        c.job_profile_id == row["job_profile_id"],
                        c.job_portrait_build_id == row["id"],
                        c.is_deleted == 0,
                    )
                    .order_by(c.sort_order)
                )
                .mappings()
                .all()
            )
        items = [dict(item) for item in conditions]
        for item in items:
            if (
                item["tier"] == "hard"
                and item["kind"] == "education"
                and item["unit"] == "degree"
                and item["min_value"] == 1
            ):
                item["label"] = f"{MINIMUM_EDUCATION[1]}及以上"
        return {key: row[key] for key in _EXPOSED} | {
            "finished_at": api_time(row["finished_at"]),
            "conditions": items,
            "dimensions": PORTRAIT_DIMENSIONS
            if any(item["kind"] == "other" for item in items)
            else _PORTRAIT_DIMENSIONS_WITHOUT_OTHER,
            "coverage_complete": (
                row["state"] == JobPortraitState.READY
                and row["producer_version"] == PRODUCER_VERSION
            ),
            "refresh_available": row["producer_version"] != PRODUCER_VERSION,
            "refreshing": False,
        }

    def retry(self, job_id: int, build_id: int, actor: str) -> dict:
        head = self._head(job_id, lock=True)
        if head is None:
            raise _conflict("岗位原始档案已更新，请刷新后重试。")
        current = self.current(job_id)
        if (
            current is None
            or current["id"] != build_id
            or current["state"] != JobPortraitState.FAILED
        ):
            raise _conflict("只能重试当前岗位档案对应的失败画像。")
        p = job_portrait_build.c
        result = self.connection.execute(
            update(job_portrait_build)
            .where(
                p.id == current["id"],
                p.state == JobPortraitState.FAILED,
                p.is_deleted == 0,
            )
            .values(
                state=JobPortraitState.QUEUED,
                locked_by=None,
                lease_expire_at=None,
                finished_at=None,
                failure_code=None,
                failure_reason=None,
                updated_by=actor,
            )
        )
        if not result.rowcount:
            raise _conflict("岗位画像状态已变化，请刷新后重试。")
        row = self._by_id(current["id"], job_id)
        return self._public(row)

    def claim(
        self,
        owner: str,
        model_version: str,
        now: datetime,
        lease_seconds: int,
        *,
        job_id: int | None = None,
    ):
        p = job_portrait_build.c
        owned = self._owned_profile(p)
        query = select(
            job_portrait_build, owned.scalar_subquery().label("job_id")
        ).where(
            p.state == JobPortraitState.QUEUED,
            p.is_deleted == 0,
            p.model_version == model_version,
            p.producer_version == PRODUCER_VERSION,
            owned.exists()
            if job_id is None
            else owned.where(job.c.id == job_id).exists(),
        )
        if job_id is not None:
            query = query.order_by(p.id.desc())
        else:
            query = query.order_by(p.id)
        row = one(self.connection, query.with_for_update(skip_locked=True).limit(1))
        if row is None:
            return None
        expiry = now + timedelta(seconds=lease_seconds)
        self.connection.execute(
            update(job_portrait_build)
            .where(p.id == row.id)
            .values(
                state=JobPortraitState.RUNNING,
                attempt_no=p.attempt_no + 1,
                locked_by=owner,
                lease_expire_at=expiry,
                started_at=now,
                finished_at=None,
                updated_by=owner,
            )
        )
        return dict(row) | {
            "locked_by": owner,
            "lease_expire_at": expiry,
            "attempt_no": row.attempt_no + 1,
        }

    def inputs(self, claimed) -> PortraitInputs | None:
        head = self._head(claimed["job_id"])
        if head is None or head.facts_token != claimed["facts_token"]:
            return None
        prepared = self._prepare(claimed["job_id"])
        if prepared is None or (
            prepared.digest(claimed["model_version"]) != claimed["input_digest"]
        ):
            return None
        return prepared

    def _lease(self, claimed, now):
        p = job_portrait_build.c
        return (
            p.id == claimed["id"],
            p.state == JobPortraitState.RUNNING,
            p.is_deleted == 0,
            p.locked_by == claimed["locked_by"],
            p.attempt_no == claimed["attempt_no"],
            p.lease_expire_at > now,
        )

    def finish(
        self,
        claimed,
        *,
        conditions=None,
        failure_code=None,
        failure_reason=None,
        superseded=False,
    ) -> str:
        head = self._head(claimed["job_id"], lock=True)
        p = job_portrait_build.c
        now = database_now(self.connection)
        if superseded or head is None or head.facts_token != claimed["facts_token"]:
            outcome, state = "superseded", JobPortraitState.SUPERSEDED
        elif conditions is not None:
            outcome, state = "succeeded", JobPortraitState.READY
        else:
            outcome, state = "failed", JobPortraitState.FAILED
        owner = claimed["locked_by"]
        if (
            self.connection.scalar(
                select(p.id).where(*self._lease(claimed, now)).with_for_update()
            )
            is None
        ):
            return "deferred"
        if state == JobPortraitState.READY and conditions:
            self._publish_conditions(claimed, conditions, owner)
        self.connection.execute(
            update(job_portrait_build)
            .where(*self._lease(claimed, now))
            .values(
                state=state,
                finished_at=now,
                locked_by=None,
                lease_expire_at=None,
                failure_code=failure_code if state == JobPortraitState.FAILED else None,
                failure_reason=failure_reason
                if state == JobPortraitState.FAILED
                else None,
                updated_by=owner,
            )
        )
        if state == JobPortraitState.READY:
            self._advance_publication(claimed, owner)
        return outcome

    def _advance_publication(self, build, actor):
        q, p = job_profile.c, job_portrait_build.c
        published_id = self.connection.scalar(
            select(p.id)
            .select_from(
                job_profile.join(job_portrait_build, q.current_build_id == p.id)
            )
            .where(
                q.id == build["job_profile_id"],
                q.is_deleted == 0,
                p.job_profile_id == q.id,
                p.facts_token == build["facts_token"],
                p.state == JobPortraitState.READY,
                p.is_deleted == 0,
            )
        )
        if published_id is None or build["id"] > published_id:
            self.connection.execute(
                update(job_profile)
                .where(q.id == build["job_profile_id"], q.is_deleted == 0)
                .values(current_build_id=build["id"], updated_by=actor)
            )

    def _publish_conditions(self, build, conditions, actor):
        pairs = [
            (
                row,
                {
                    "requirement_type": _CATALOG_KINDS[row["kind"]],
                    "requirement_name": row["label"],
                    "concept_code": row.get("concept_code"),
                    "certificate_id": row.get("certificate_id"),
                },
            )
            for row in conditions
            if row["kind"] in _CATALOG_KINDS
        ]
        if pairs:
            resolve_job_fields(
                self.connection,
                {},
                {"job_requirement": [source for _, source in pairs]},
            )
            for condition, result in pairs:
                condition.update(
                    concept_code=result.get("concept_code"),
                    certificate_id=result.get("certificate_id"),
                )
        self.connection.execute(
            insert(job_portrait_condition),
            [
                {key: row.get(key) for key in _CONDITIONS}
                | {
                    "job_profile_id": build["job_profile_id"],
                    "job_portrait_build_id": build["id"],
                    "sort_order": position,
                    **actor_fields(actor),
                }
                for position, row in enumerate(conditions, 1)
            ],
        )

    def recover(self, limit: int, max_attempts: int, actor: str) -> dict[str, int]:
        now = database_now(self.connection)
        p = job_portrait_build.c
        rows = self.connection.execute(
            select(p.id, p.attempt_no)
            .where(
                p.state == JobPortraitState.RUNNING,
                p.lease_expire_at <= now,
                p.is_deleted == 0,
                self._owned_profile(p).exists(),
            )
            .order_by(p.lease_expire_at, p.id)
            .with_for_update(skip_locked=True)
            .limit(limit)
        ).all()
        counts = {"retried": 0, "failed": 0}
        for row in rows:
            eligible = row.attempt_no < max_attempts
            state = JobPortraitState.QUEUED if eligible else JobPortraitState.FAILED
            self.connection.execute(
                update(job_portrait_build)
                .where(p.id == row.id)
                .values(
                    state=state,
                    locked_by=None,
                    lease_expire_at=None,
                    finished_at=None if eligible else now,
                    failure_code=None if eligible else "LEASE_EXPIRED",
                    failure_reason=None
                    if eligible
                    else "画像任务多次执行超时，请重试。",
                    updated_by=actor,
                )
            )
            counts["retried" if eligible else "failed"] += 1
        return counts
