"""Independent, lease-protected publication of inferred job portraits."""

from datetime import datetime, timedelta
from hashlib import sha256
from uuid import uuid4

from sqlalchemy import exists, func, insert, literal, or_, select, update
from sqlalchemy.engine import Connection

from app.common.enums.job_enums import JobParseStatus, JobStatus
from app.common.util.database_util import actor_fields, database_now, inserted, one
from app.common.util.datetime_util import api_time
from app.dao.job import JobDAO
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.models.job import job, job_parse_snapshot, job_recruiting, job_work_address
from app.models.job_portrait import (
    job_portrait_build,
    job_portrait_condition,
    job_profile,
)
from app.schemas.job_portrait import (
    PORTRAIT_DIMENSIONS,
    PORTRAIT_KIND_DIMENSIONS,
    JobPortraitAdjustment,
    JobPortraitState,
    JobPortraitTerm,
)
from app.services.job.knowledge import resolve_job_fields, resolve_job_industry_name
from app.services.job.portrait_facts import (
    MINIMUM_EDUCATION,
    PRODUCER_VERSION,
    PortraitInputs,
    PortraitOriginal,
    _private,
    prepare_portrait_inputs,
)
from app.services.job.portrait_rules import (
    OPPORTUNITY_FIELDS,
    QUALIFICATION_TIERS,
    SCOPED_KINDS,
    comparable_problem,
    condition_metadata,
    is_relaxation,
    opportunity_values,
    original_threshold,
    project_conditions,
    term_data,
    term_label,
    typed_problem,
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
    "priority",
    "enabled",
    "rule",
    "adjustment",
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
    "base_build_id",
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


def _invalid(message):
    return BusinessError(ErrorCode.INVALID_REQUEST, message)


def _semantic(row):
    term = JobPortraitTerm.model_validate(term_data(row)).model_dump()
    if term["kind"] in {"education", "work_years", "salary"} and term["unit"]:
        term["label"] = None
    if term["kind"] == "work_years" and term["unit"] == "year":
        term["unit"] = "month"
        for key in ("min_value", "max_value"):
            if term[key] is not None:
                term[key] *= 12
    term.update(concept_code=None, certificate_id=None)
    return term | {key: row.get(key) for key in ("tier", "rule", "experience_group")}


def _differs_from_source(row, baseline):
    if baseline is None or not row["enabled"]:
        return True
    ground = []
    if baseline.get("rule") is None and baseline.get("unit") in {
        "year",
        "month",
        "degree",
    }:
        for proof in row["evidence"]:
            if (
                proof.get("source_table", proof.get("sourceTable"))
                != "job_parse_snapshot"
            ):
                continue
            if threshold := original_threshold(baseline["kind"], proof["quote"]):
                ground.append(_semantic(baseline | threshold))
    original = (
        ground[0]
        if ground and all(value == ground[0] for value in ground)
        else _semantic(baseline)
    )
    return original != _semantic(row)


def _check_term(row, *, top):
    if _private(row["label"]):
        raise _invalid("画像条件请使用可核对的职业信息。")
    if issue := typed_problem(row) or comparable_problem(row):
        raise _invalid(issue)
    if row["kind"] in OPPORTUNITY_FIELDS and (
        not top or not any(value is not None for value in opportunity_values(row))
    ):
        raise _invalid("请填写可与求职意向对照的岗位条件。")


def _recruiting_job():
    recruiting = job_recruiting.c
    return exists(
        select(recruiting.id).where(
            recruiting.job_id == job.c.id,
            recruiting.status == JobStatus.RECRUITING,
            recruiting.is_deleted == 0,
        )
    ).correlate(job)


class JobPortraitDAO:
    def __init__(self, connection: Connection, tenant_id: int = 0):
        self.connection = connection
        self.tenant_id = tenant_id

    def _head(self, job_id: int, *, lock=False, recruiting_only=False):
        j = job.c
        stmt = select(j.id, j.facts_token).where(
            j.id == job_id,
            j.tenant_id == self.tenant_id,
            j.is_deleted == 0,
            j.parse_snapshot_id.is_not(None),
            j.confirmed_at.is_not(None),
        )
        if recruiting_only:
            stmt = stmt.where(_recruiting_job())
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
        head = self._head(job_id, lock=True, recruiting_only=True)
        if head is None or head.facts_token != facts_token:
            raise _conflict("请先发布有效的岗位档案，再生成岗位画像。")
        prepared = self._prepare(job_id)
        if prepared is None:
            raise _conflict("当前岗位缺少可用于生成画像的档案。")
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
        """Backfill missing builds for published jobs only."""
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
                _recruiting_job(),
                or_(j.valid_until.is_(None), j.valid_until > func.now(3)),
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
        previous = one(self.connection, published)
        if ready_only or previous is not None and previous.base_build_id is not None:
            return self._public(previous) if previous is not None else None
        row = one(self.connection, query)
        if (
            not ready_only
            and row is not None
            and row.producer_version == PRODUCER_VERSION
            and row.state in (JobPortraitState.QUEUED, JobPortraitState.RUNNING)
            and previous is not None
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
        city = None
        if any(
            item["kind"] == "work_city" and not item["adjustment"]
            for item in conditions
        ):
            address = job_work_address.c
            city = one(
                self.connection,
                select(address.work_city, address.work_city_code).where(
                    address.job_id == row["job_id"],
                    address.is_deleted == 0,
                ),
            )
        items = project_conditions(conditions, **(dict(city) if city else {}))
        for item in items:
            if (
                not item["adjustment"]
                and item["tier"] == "hard"
                and item["kind"] == "education"
                and item["unit"] == "degree"
                and item["min_value"] == 1
            ):
                item["label"] = f"{MINIMUM_EDUCATION[1]}及以上"
            item.update(condition_metadata(item))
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
            "refresh_available": row["base_build_id"] is None
            and row["producer_version"] != PRODUCER_VERSION,
            "refreshing": False,
        }

    def calibrate(self, job_id, body, actor):
        head = self._head(job_id, lock=True, recruiting_only=True)
        if head is None:
            raise _conflict("岗位进入招聘中后才能校准画像。")
        current = self.current(job_id, ready_only=True)
        if current is None or str(current["id"]) != body.expected_portrait_id:
            raise _conflict("岗位画像已更新，请重新读取后再保存。")
        rows = current["conditions"]
        edit = body.condition
        previous = next(
            (row for row in rows if str(row["id"]) == edit.condition_id), None
        )
        if edit.condition_id is not None and previous is None:
            raise _conflict("该条件已变化，请重新读取岗位画像。")
        if previous is None and not edit.enabled:
            raise _invalid("新增条件需要启用。")
        if (
            previous
            and previous["kind"] != edit.kind
            and {previous["kind"], edit.kind} & OPPORTUNITY_FIELDS.keys()
        ):
            raise _invalid("请在原维度内调整求职意向条件。")
        row = (previous or {}) | edit.model_dump(exclude={"condition_id"})
        row.update(
            label=edit.label.strip(),
            dimension=PORTRAIT_KIND_DIMENSIONS[edit.kind],
            evidence=previous["evidence"] if previous else [],
            rule=edit.rule.model_dump(mode="json") if edit.rule else None,
            basis="explicit"
            if edit.tier in QUALIFICATION_TIERS
            else (previous or {}).get("basis", "explicit"),
        )
        if previous and previous["kind"] != edit.kind:
            row["experience_group"] = None
        if edit.rule:
            row["experience_group"] = None
        keep_refs = previous and (previous["kind"], previous["label"]) == (
            edit.kind,
            edit.label.strip(),
        )
        row.update(
            concept_code=previous["concept_code"] if keep_refs else None,
            certificate_id=previous["certificate_id"] if keep_refs else None,
        )

        if edit.rule:
            if edit.kind in OPPORTUNITY_FIELDS or _private(row["label"]):
                raise _invalid("条件组请选择职业类维度和名称。")
            if edit.rule.same_experience and any(
                term.kind not in SCOPED_KINDS for term in edit.rule.terms
            ):
                raise _invalid("同段经历仅适用于可在任职或项目中核对的条件。")
            row.update(
                min_value=None,
                max_value=None,
                unit=None,
                min_proficiency_code=None,
                concept_code=None,
                certificate_id=None,
            )
            for term in row["rule"]["terms"]:
                term.update(concept_code=None, certificate_id=None)
        self._resolve_terms([row])
        content_changed = previous is None or _semantic(previous) != _semantic(row)
        if row["enabled"] and (
            content_changed or previous is None or not previous["enabled"]
        ):
            if edit.rule:
                for term in row["rule"]["terms"]:
                    _check_term(term, top=False)
                    term["label"] = term_label(term)
            else:
                _check_term(row, top=True)
            if edit.kind in OPPORTUNITY_FIELDS:
                if edit.tier != "requirement":
                    raise _invalid("机会适配条件用于核对求职意向。")
                if any(
                    item is not previous
                    and item["kind"] == edit.kind
                    and item["enabled"]
                    for item in rows
                ):
                    raise _invalid("已有同类型的机会条件，请校准原条件。")
        if (
            previous
            and not content_changed
            and row["priority"] == previous["priority"]
            and row["enabled"] == previous["enabled"]
        ):
            return current

        now = database_now(self.connection)
        old_edit = previous.get("adjustment") if previous else None
        origin = (
            old_edit["baseline"]
            | {
                "rule": old_edit["baseline_rule"],
                "tier": old_edit["baseline_tier"],
                "priority": old_edit["baseline_priority"],
            }
            if old_edit and old_edit["baseline"] is not None
            else None
            if old_edit
            else previous
        )
        if not row["enabled"]:
            operation = "disabled"
        elif origin is None:
            operation = "added"
        elif is_relaxation(origin, row):
            operation = "relaxed"
        else:
            operation = "calibrated"
        if content_changed and not edit.rule and row["enabled"]:
            row["label"] = term_label(row | {"adjustment": True})
        row["adjustment"] = JobPortraitAdjustment(
            operation=operation,
            editor=actor,
            edited_at=api_time(now),
            baseline=JobPortraitTerm.model_validate(term_data(origin))
            if origin
            else None,
            baseline_rule=origin.get("rule") if origin else None,
            baseline_tier=origin["tier"] if origin else None,
            baseline_priority=origin["priority"] if origin else None,
            original_differs=_differs_from_source(row, origin),
        ).model_dump(mode="json")
        adjusted = (
            [row if item is previous else item for item in rows]
            if previous
            else [*rows, row]
        )
        if len(project_conditions(adjusted)) != len(adjusted):
            raise _invalid("已有相同的画像条件。")
        build_id = inserted(
            self.connection,
            job_portrait_build,
            job_profile_id=current["job_profile_id"],
            facts_token=head.facts_token,
            base_build_id=current["base_build_id"] or current["id"],
            input_digest=sha256(uuid4().bytes).digest(),
            model_version=current["model_version"],
            producer_version=current["producer_version"],
            state=JobPortraitState.READY,
            finished_at=now,
            **actor_fields(actor),
        )
        self._publish_conditions(
            {"job_profile_id": current["job_profile_id"], "id": build_id},
            adjusted,
            actor,
            resolve=False,
        )
        self.connection.execute(
            update(job_profile)
            .where(job_profile.c.id == current["job_profile_id"])
            .values(current_build_id=build_id, updated_by=actor)
        )
        return self._public(self._by_id(build_id, job_id))

    def retry(self, job_id: int, build_id: int, actor: str) -> dict:
        head = self._head(job_id, lock=True, recruiting_only=True)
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
        owned = self._owned_profile(p).where(_recruiting_job())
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
        published = one(
            self.connection,
            select(p.id, p.base_build_id)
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
            ),
        )
        if (
            published is None
            or published.base_build_id is None
            and build["id"] > published.id
        ):
            self.connection.execute(
                update(job_profile)
                .where(q.id == build["job_profile_id"], q.is_deleted == 0)
                .values(current_build_id=build["id"], updated_by=actor)
            )

    def _resolve_terms(self, conditions):
        terms = [
            term
            for row in conditions
            for term in (row["rule"]["terms"] if row.get("rule") else [row])
        ]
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
            for row in terms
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
                    certificate_id=str(result["certificate_id"])
                    if result.get("certificate_id")
                    else None,
                )
        for term in terms:
            if term["kind"] == "work_city" and not term.get("concept_code"):
                profile = {"work_city": term["label"]}
                resolve_job_fields(self.connection, profile, {})
                term["concept_code"] = profile.get("work_city_code")

    def _publish_conditions(self, build, conditions, actor, *, resolve=True):
        conditions = project_conditions(conditions) if resolve else conditions
        if not conditions:
            return
        if resolve:
            self._resolve_terms(conditions)
        defaults = {"priority": 2, "enabled": True}
        self.connection.execute(
            insert(job_portrait_condition),
            [
                {key: row.get(key, defaults.get(key)) for key in _CONDITIONS}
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
