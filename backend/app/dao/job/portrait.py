"""Lease-protected generation and calibration of the current job portrait."""

from copy import deepcopy
from datetime import datetime, timedelta
from uuid import uuid4

from sqlalchemy import exists, func, or_, select, update
from sqlalchemy.engine import Connection

from app.common.enums.job_enums import JobParseStatus, JobStatus
from app.common.facets import (
    FACET_VERSION,
    FACETS,
    QUALIFICATION,
    RANKING,
    facet_for_job_kind,
)
from app.common.util.database_util import actor_fields, database_now, inserted, one
from app.common.util.datetime_util import api_time
from app.common.util.portrait_version import newer_generator, supported_generator
from app.common.util.work_pattern_util import is_simple_travel_condition
from app.core.search.events import changed
from app.dao.job import scoring
from app.dao.job.archive import JobDAO
from app.dao.job.occupational_target import read_occupational_target
from app.dao.job.requirements import (
    insert_job_requirements,
    read_job_requirements_version,
    requirement_uses,
)
from app.dao.knowledge.catalog import current_lexicon_version
from app.dao.knowledge.fact_references import require_active, unavailable_requirements
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.models.job import (
    job,
    job_basic,
    job_parse_snapshot,
    job_portrait,
    job_primary_address,
)
from app.models.parsing import ParseBatchType
from app.models.system import sys_operation_log
from app.schemas.job.portrait import (
    PORTRAIT_DIMENSIONS,
    PORTRAIT_KIND_DIMENSIONS,
    JobPortraitAdjustment,
    JobPortraitState,
    JobPortraitTerm,
    canonical_portrait_tier,
)
from app.services.job.knowledge import JobRegions, resolve_job_industry_name
from app.services.job.portrait.basic_requirements import basic_requirements
from app.services.job.portrait.condition_rules import check_manual_rule, recall_methods
from app.services.job.portrait.facts import (
    MINIMUM_EDUCATION,
    PRODUCER_VERSION,
    PortraitInputs,
    PortraitOriginal,
    prepare_portrait_inputs,
    revalidate_publication,
)
from app.services.job.portrait.knowledge import (
    align_skill_requirements,
    refine_soft_requirement,
    resolve_portrait_terms,
    reviewed_job_terms,
    sync_job_portrait_occurrences,
)
from app.services.job.portrait.project_scope import scope_requirements
from app.services.job.portrait.rules import (
    OPPORTUNITY_FIELDS,
    SCOPED_KINDS,
    comparable_problem,
    compile_hard_requirement,
    condition_metadata,
    education_allowance,
    hard_dimension,
    is_explicit_exclusion,
    is_private_condition_text,
    is_relaxation,
    is_work_acceptance,
    merge_duration_repeats,
    opportunity_values,
    original_threshold,
    project_conditions,
    published_hard_requirement,
    risk_review_key,
    rule_data,
    selection_row,
    term_data,
    term_label,
    typed_problem,
)
from app.services.job.portrait.scoring import migration_review, score_policy
from app.services.knowledge.skill_candidates import (
    job_skill_observations,
    publish_skill_candidates,
)

_SOURCE_ONLY_CONDITIONS = {"candidate_stage", "risk", "work_schedule"}


_EXPOSED = (
    "id",
    "job_id",
    "change_token",
    "facet_version",
    "lexicon_version",
    "state",
    "model_version",
    "producer_version",
    "attempt_no",
    "failure_code",
    "failure_reason",
)
_PORTRAIT_DIMENSIONS_WITHOUT_OTHER = tuple(
    dimension.model_copy(
        update={"types": [item for item in dimension.types if item.kind != "other"]}
    )
    if dimension.key == "risk"
    else dimension
    for dimension in PORTRAIT_DIMENSIONS
)


def _conflict(message):
    return BusinessError(ErrorCode.VERSION_CONFLICT, message)


def _invalid(message):
    return BusinessError(ErrorCode.INVALID_REQUEST, message)


def _semantic(row):
    term = term_data(JobPortraitTerm.model_validate(term_data(row)).model_dump())
    if term["kind"] in {"education", "work_years", "salary"} and term["unit"]:
        term["label"] = None
    if term["kind"] == "work_years" and term["unit"] == "year":
        term["unit"] = "month"
        for key in ("min_value", "max_value"):
            if term[key] is not None:
                term[key] *= 12
    term.update(concept_code=None, certificate_id=None)
    rule = rule_data(row.get("rule"))
    if rule:
        rule["terms"] = [
            term_data(JobPortraitTerm.model_validate(item).model_dump())
            for item in rule["terms"]
        ]
    return term | {
        "tier": canonical_portrait_tier(row["tier"]) if row.get("tier") else None,
        "rule": rule,
        "experience_group": row.get("experience_group"),
        "rule_spec": row.get("rule_spec"),
    }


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
    if is_private_condition_text(row["label"]):
        raise _invalid("画像条件请使用可核对的职业信息。")
    if top and education_allowance(row):
        return
    if issue := typed_problem(row) or comparable_problem(row):
        raise _invalid(issue)
    if row["kind"] in OPPORTUNITY_FIELDS and (
        not top or not any(value is not None for value in opportunity_values(row))
    ):
        raise _invalid("请填写可与求职意向对照的岗位条件。")


def _check_facet(kind, label, requested):
    if requested and requested != facet_for_job_kind(
        kind, label, risk_key=risk_review_key(label) if kind == "risk" else None
    ):
        raise _invalid("条件类型与比较面不一致，请重新选择条件类型。")


def _can_convert_review(row):
    facet = FACETS.get(row["facet_code"])
    return bool(
        row["enabled"]
        and row["use"] == "review"
        and not education_allowance(row)
        and row["kind"] not in (_SOURCE_ONLY_CONDITIONS | OPPORTUNITY_FIELDS.keys())
        and facet
        and facet.pair_kind not in {"REVIEW_ONLY", "DISPLAY_ONLY"}
        and ({QUALIFICATION, RANKING} & set(facet.uses))
    )


def _validate_target_use(row, target):
    from app.services.recommendation.job_fit import catalog_criteria

    terms = row["rule"]["terms"] if row.get("rule") else (row,)
    for term in terms:
        _check_term(term, top=not row.get("rule"))
    gate, rank, recall = requirement_uses(row)
    valid = gate if target == "qualification" else rank
    proposed = row | {
        "facet_code": facet_for_job_kind(row["kind"], row["label"]),
        "use_gate": gate,
        "use_rank": rank,
        "use_recall": recall,
    }
    proposed.update(condition_metadata(proposed))

    def comparable(rule):
        if rule.options:
            return all(comparable(option) for option in rule.options)
        return rule.kind not in {"group", "review", "unresolved", "unrecognized"}

    clauses = list(
        catalog_criteria(
            {"portrait_token": "new"}, [proposed], enforce_published_hard=True
        )
    )
    if not valid or not clauses or not all(comparable(rule) for rule in clauses):
        raise _invalid("该条件缺少可匹配的字段或值。请调整条件类型或内容后保存。")


def _recruiting_job():
    recruiting = job_basic.c
    return (job.c.status == JobStatus.RECRUITING) & exists(
        select(recruiting.id).where(
            recruiting.job_id == job.c.id,
            recruiting.is_deleted == 0,
        )
    ).correlate(job)


class JobPortraitDAO:
    def __init__(self, connection: Connection):
        self.connection = connection

    def _head(self, job_id: int, *, lock=False, recruiting_only=False):
        j = job.c
        stmt = select(j.id, j.facts_token).where(
            j.id == job_id,
            j.is_deleted == 0,
            j.parse_snapshot_id.is_not(None),
            j.confirmed_at.is_not(None),
        )
        if recruiting_only:
            stmt = stmt.where(_recruiting_job())
        return one(self.connection, stmt.with_for_update() if lock else stmt)

    def _profile(self, job_id, *, lock=False):
        query = select(job_portrait).where(job_portrait.c.job_id == job_id)
        return one(self.connection, query.with_for_update() if lock else query)

    def _active_facts(self, *, recruiting_only=False):
        j, p = job.c, job_portrait.c
        query = select(j.id).where(
            j.id == p.job_id,
            j.is_deleted == 0,
            j.facts_token == p.facts_token,
            j.parse_snapshot_id.is_not(None),
            j.confirmed_at.is_not(None),
        )
        if recruiting_only:
            query = query.where(_recruiting_job())
        return query.correlate(job_portrait).exists()

    def _prepare(self, job_id: int) -> PortraitInputs | None:
        data = JobDAO(self.connection).read_current_fact(job_id)
        if data is None:
            return None
        fact = data["profile"]
        snapshot = job_parse_snapshot.c
        saved = one(
            self.connection,
            select(
                snapshot.id,
                snapshot.input_text,
                snapshot.raw_text,
                snapshot.parsed_json,
                snapshot.finished_at,
                snapshot.parser_version,
            ).where(
                snapshot.id == fact["parse_snapshot_id"],
                snapshot.job_id == job_id,
                snapshot.batch_type == ParseBatchType.JOB,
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
        missing_areas = any(
            not address.get("work_city") and address.get("location_text")
            for address in data["details"].get("job_work_address", ())
        )
        return prepare_portrait_inputs(
            fact,
            data["details"],
            regions=JobRegions(self.connection) if missing_areas else None,
            field_source_ids=data["field_source_ids"],
            original=original,
            qualification_edited=(
                self._qualification_edited(
                    job_id, fact.get("qualification_text"), saved
                )
                if saved is not None
                else None
            ),
            industry_name=resolve_job_industry_name(
                self.connection, fact.get("industry_concept_code")
            ),
        )

    def _qualification_edited(self, job_id: int, current: str | None, snapshot) -> bool:
        parsed = snapshot.parsed_json
        profile = parsed.get("profile") if isinstance(parsed, dict) else None
        if isinstance(profile, dict) and (
            "qualifications" in profile or "qualification_text" in profile
        ):
            baseline = profile.get("qualifications")
            if isinstance(baseline, list) and all(
                isinstance(item, str) for item in baseline
            ):
                baseline = "\n".join(item.strip() for item in baseline if item.strip())
            elif baseline is None:
                baseline = profile.get("qualification_text")
            if (snapshot.parser_version or "").startswith("job-manual-"):
                return True
            return not (
                (baseline is None or isinstance(baseline, str))
                and (baseline or "").strip() == (current or "").strip()
            )
        if snapshot.finished_at is None:
            return True
        # Legacy parsers stored individual qualifications, before the current
        # text column existed. Edits after parsing take precedence over that JD.
        activity = sys_operation_log.c
        return bool(
            self.connection.scalar(
                select(
                    exists().where(
                        activity.domain == "job",
                        activity.subject_id == job_id,
                        activity.action == "edit_profile",
                        activity.created_at >= snapshot.finished_at,
                    )
                )
            )
        )

    def enqueue(
        self, job_id: int, facts_token: int, model_version: str, actor: str
    ) -> dict:
        head = self._head(job_id, lock=True, recruiting_only=True)
        if head is None or head.facts_token != facts_token:
            raise _conflict("请先发布有效的岗位档案，再生成岗位画像。")
        profile = self._profile(job_id, lock=True)
        if profile is not None and (
            newer_generator(profile.producer_version, PRODUCER_VERSION)
            or newer_generator(profile.published_producer_version, PRODUCER_VERSION)
        ):
            return self._public(profile)
        same_facts = (
            profile is not None
            and profile.is_deleted == 0
            and profile.facts_token == facts_token
        )
        previous_version = bool(
            same_facts
            and profile.change_token
            and profile.published_producer_version
            and profile.published_producer_version != PRODUCER_VERSION
            and profile.model_version == model_version
        )
        if same_facts and profile.is_calibrated and not previous_version:
            return self._public(profile)
        prepared = self._prepare(job_id)
        if prepared is None:
            raise _conflict("当前岗位缺少可用于生成画像的档案。")
        digest = prepared.digest(model_version)
        if previous_version:
            previous = read_job_requirements_version(
                self.connection, profile.id, profile.change_token, provenance=True
            )
            # Derive project provenance from pinned evidence on read. Preserve
            # gates, signed edits and uses when publishing a policy-only revision.
            policy_only = (
                PRODUCER_VERSION == "job-portrait-v37"
                and profile.published_producer_version
                in {
                    "job-portrait-v28",
                    "job-portrait-v29",
                    "job-portrait-v30",
                    "job-portrait-v31",
                    "job-portrait-v32",
                    "job-portrait-v33",
                    "job-portrait-v34",
                    "job-portrait-v35",
                    "job-portrait-v36",
                }
            )
            locations_only = (
                PRODUCER_VERSION == "job-portrait-v37"
                and profile.published_producer_version
                in {"job-portrait-v26", "job-portrait-v27"}
            )
            conditions = (
                previous if policy_only else revalidate_publication(prepared, previous)
            )
            if policy_only:
                conditions = scope_requirements(
                    conditions, dict(prepared.excluded_roles), prepared.selected_roles
                )
            if locations_only:
                kinds = {"current_location", "expected_city", "work_city"}
                locations = project_conditions(
                    row for row in conditions if row["kind"] in kinds
                )
                self._resolve_terms(locations)
                conditions = [
                    row for row in previous if row["kind"] not in kinds
                ] + locations
            token = uuid4().hex
            versions = self._publish_conditions(
                profile.id,
                job_id,
                token,
                conditions,
                actor,
                resolve=not (locations_only or policy_only),
                source_changed=not (locations_only or policy_only),
                preserve_uses=locations_only or policy_only,
            )
            self.connection.execute(
                update(job_portrait)
                .where(job_portrait.c.id == profile.id)
                .values(
                    **versions,
                    input_digest=digest,
                    producer_version=PRODUCER_VERSION,
                    published_producer_version=PRODUCER_VERSION,
                    change_token=token,
                    state=JobPortraitState.READY,
                    locked_by=None,
                    lease_expire_at=None,
                    finished_at=database_now(self.connection),
                    failure_code=None,
                    failure_reason=None,
                    updated_by=actor,
                )
            )
            return self._public(self._profile(job_id))
        if same_facts and profile.input_digest == digest:
            return self._public(profile)
        pending = {
            "facts_token": facts_token,
            "input_digest": digest,
            "model_version": model_version,
            "producer_version": PRODUCER_VERSION,
            "state": JobPortraitState.QUEUED,
            "attempt_no": 0,
            "locked_by": None,
            "lease_expire_at": None,
            "started_at": None,
            "finished_at": None,
            "failure_code": None,
            "failure_reason": None,
        }
        if profile is None:
            inserted(
                self.connection,
                job_portrait,
                job_id=job_id,
                **pending,
                **actor_fields(actor),
            )
        else:
            if not same_facts:
                sync_job_portrait_occurrences(
                    self.connection, job_id, None, [], actor=actor
                )
                pending.update(
                    change_token=None,
                    facet_version=None,
                    lexicon_version=None,
                    published_producer_version=None,
                    is_calibrated=0,
                )
            self.connection.execute(
                update(job_portrait)
                .where(job_portrait.c.id == profile.id)
                .values(**pending, is_deleted=0, updated_by=actor)
            )
        return self._public(self._profile(job_id))

    def seed_current(self, model_version: str, actor: str, limit: int) -> int:
        """Queue published jobs whose current facts need a portrait."""
        j, p = job.c, job_portrait.c
        rows = self.connection.execute(
            select(j.id, j.facts_token)
            .select_from(
                job.outerjoin(job_portrait, (p.job_id == j.id) & (p.is_deleted == 0))
            )
            .where(
                supported_generator(p.producer_version, PRODUCER_VERSION),
                supported_generator(p.published_producer_version, PRODUCER_VERSION),
                j.is_deleted == 0,
                j.parse_snapshot_id.is_not(None),
                j.confirmed_at.is_not(None),
                _recruiting_job(),
                or_(j.valid_until.is_(None), j.valid_until > func.now(3)),
                or_(
                    p.facts_token.is_distinct_from(j.facts_token),
                    p.change_token.is_not(None)
                    & p.model_version.is_not_distinct_from(model_version)
                    & p.published_producer_version.is_not(None)
                    & p.published_producer_version.is_distinct_from(PRODUCER_VERSION),
                    (p.is_calibrated == 0)
                    & or_(
                        p.input_digest.is_(None),
                        p.model_version.is_distinct_from(model_version),
                        p.producer_version.is_distinct_from(PRODUCER_VERSION),
                    ),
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
        p = job_portrait.c
        query = select(job_portrait).where(
            p.job_id == job_id, p.is_deleted == 0, self._active_facts()
        )
        if ready_only:
            query = query.where(
                p.change_token.is_not(None),
                p.facet_version.is_not(None),
                p.lexicon_version.is_not(None),
            )
        else:
            query = query.where(p.state.is_not(None))
        row = one(self.connection, query)
        return self._public(row) if row is not None else None

    def _public(self, row):
        items = read_job_requirements_version(
            self.connection, row["id"], row["change_token"]
        )
        migration = migration_review(items, row["change_token"])
        policy = (
            score_policy(
                items,
                scoring.latest(self.connection, row["job_id"]),
                duties=scoring.duty_lines(self.connection, row["job_id"], items),
            )
            if row["change_token"]
            else None
        )
        if policy and policy["state"] == "pending" and policy["mode"] == "custom":
            policy["previous_allocations"] = scoring.previous_allocations(
                self.connection, row["job_id"]
            )
        items = [selection_row(item) for item in items]
        unavailable = set(unavailable_requirements(self.connection, items))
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
            item["required_for_recommendation"] = published_hard_requirement(item)
            item["education_allowance"] = education_allowance(item)
            item["can_convert"] = _can_convert_review(item)
            item["recall_methods"], item["coverage_status"] = recall_methods(item)
            if str(item["id"]) in unavailable:
                item["recall_methods"] = ["待核实"]
                item["coverage_status"] = (
                    "目录词条已停用，请重新绑定。当前不单独检索或给分。"
                )
        from app.services.recommendation.plan import describe_condition_budget

        notices = describe_condition_budget(items, unavailable, policy)
        return {key: row[key] for key in _EXPOSED} | {
            "score_policy": policy,
            "migration_review": migration,
            "calibration_notices": notices,
            "job_profile_id": row["id"],
            "finished_at": api_time(row["finished_at"]),
            "conditions": items,
            "basic_requirements": basic_requirements(
                items if row["change_token"] else None
            ),
            "occupational_target": read_occupational_target(
                self.connection,
                row["job_id"],
                row["facts_token"],
                items,
                notices=notices,
            ),
            "dimensions": PORTRAIT_DIMENSIONS
            if any(item["kind"] == "other" for item in items)
            else _PORTRAIT_DIMENSIONS_WITHOUT_OTHER,
            "coverage_complete": row["published_producer_version"] == PRODUCER_VERSION,
            "refresh_available": row["state"] == JobPortraitState.READY
            and not row["is_calibrated"]
            and row["published_producer_version"] != PRODUCER_VERSION,
            "refreshing": row["change_token"] is not None
            and row["state"] in (JobPortraitState.QUEUED, JobPortraitState.RUNNING),
        }

    def save_policy(self, job_id, body, actor):
        head = self._head(job_id, lock=True, recruiting_only=True)
        profile = self._profile(job_id, lock=True)
        if (
            not head
            or not profile
            or profile["facts_token"] != head["facts_token"]
            or profile["is_deleted"]
        ):
            raise _conflict("未找到当前已生效的招聘岗位画像。")
        saved = scoring.save(self.connection, job_id, profile, body, actor)
        return self._public(profile), saved

    def confirm_migration(self, job_id, body, actor):
        current = self._editable_publication(
            job_id, body.expected_change_token, confirming=True
        )
        review = current["migration_review"]
        if (
            not review
            or review["digest"] != body.migration_digest
            or current["score_policy"]["version"] != body.expected_policy_version
        ):
            raise _conflict("迁移差异或策略版本已变化，请刷新后重新确认。")
        proposed = {
            item["requirement_id"]: item["proposed_use"] for item in review["changes"]
        }
        token = uuid4().hex
        rows = read_job_requirements_version(
            self.connection, current["id"], body.expected_change_token
        )
        for item in rows:
            if use := proposed.get(str(item["id"])):
                # Keep every original proof and the parent expression in this revision.
                item.update(
                    tier="tag" if use == "review" else "preferred", use_gate=False
                )
                if use == "review":
                    item["rule_spec"] = {
                        **(item.get("rule_spec") or {}),
                        "version": 1,
                        "purpose": "review",
                        "allow_recall": False,
                    }
                item.update(
                    legacy_table="job_portrait_requirement", legacy_id=item["id"]
                )
        versions = self._publish_conditions(
            current["id"], job_id, token, rows, actor, resolve=False, confirming=True
        )
        self.connection.execute(
            update(job_portrait)
            .where(job_portrait.c.id == current["id"])
            .values(
                change_token=token,
                is_calibrated=1,
                updated_by=actor,
                finished_at=database_now(self.connection),
                state=JobPortraitState.READY,
                locked_by=None,
                lease_expire_at=None,
                **versions,
            )
        )
        return self._public(self._profile(job_id))

    def _editable_publication(self, job_id, expected_change_token, *, confirming=False):
        if self._head(job_id, lock=True, recruiting_only=True) is None:
            raise _conflict("岗位进入招聘中后才能校准画像。")
        current = self.current(job_id, ready_only=True)
        if current is None or current["change_token"] != expected_change_token:
            raise _conflict("岗位画像已更新，请重新读取后再保存。")
        if current.get("migration_review") and not confirming:
            raise _conflict("请先核对历史硬条件的用途变更。")
        return current

    def set_condition_enabled(
        self, job_id, condition_id, expected_change_token, *, enabled, actor
    ):
        """Publish a tombstone/restore in the new revision; leave prior facts intact."""
        current = self._editable_publication(job_id, expected_change_token)
        previous = next(
            (row for row in current["conditions"] if row["id"] == condition_id),
            None,
        )
        if previous is None:
            raise _conflict("该条件已变化，请重新读取岗位画像。")
        if bool(previous["enabled"]) == enabled:
            return current
        return self._publish_adjustment(
            job_id, current, previous, previous | {"enabled": enabled}, actor
        )

    def calibrate(self, job_id, body, actor):
        current = self._editable_publication(job_id, body.expected_change_token)
        rows = current["conditions"]
        edit = body.condition
        _check_facet(edit.kind, edit.label, edit.facet_code)
        previous = next(
            (row for row in rows if str(row["id"]) == edit.condition_id), None
        )
        if edit.condition_id is not None and previous is None:
            raise _conflict("该条件已变化，请重新读取岗位画像。")
        if {edit.kind, (previous or {}).get("kind")} & _SOURCE_ONLY_CONDITIONS and not (
            edit.kind == "work_schedule"
            and not edit.rule
            and is_simple_travel_condition(edit.label)
            and (
                not previous
                or is_work_acceptance(previous)
                and is_simple_travel_condition(previous["label"])
            )
        ):
            raise _invalid(
                "出差要求请填写接受出差或每月接受的天数（1 至 31 天）。"
                "其他工作安排、招录范围和风险说明请在岗位档案维护。"
            )
        if previous is None and not edit.enabled:
            raise _invalid("新增条件需要启用。")
        if (
            previous
            and previous["kind"] != edit.kind
            and {previous["kind"], edit.kind} & OPPORTUNITY_FIELDS.keys()
        ):
            raise _invalid("请在原维度内调整求职意向条件。")
        row = (
            (previous or {})
            | term_data(edit.model_dump())
            | {"tier": edit.tier, "priority": edit.priority, "enabled": edit.enabled}
        )
        row.update(
            rule_spec=(
                edit.rule_spec.model_dump(mode="json") if edit.rule_spec else None
            )
            if "rule_spec" in edit.model_fields_set
            or not previous
            or previous["kind"] != edit.kind
            else previous.get("rule_spec"),
            label=edit.label.strip(),
            dimension=PORTRAIT_KIND_DIMENSIONS[edit.kind],
            evidence=previous["evidence"] if previous else [],
            rule=rule_data(edit.rule.model_dump(mode="json")) if edit.rule else None,
            basis="explicit"
            if edit.tier == "hard"
            else (previous or {}).get("basis", "explicit"),
        )
        if row["rule_spec"]:
            check_manual_rule(row)
            if row["enabled"] and row["rule_spec"]["purpose"] != "review":
                require_active(self.connection, row["rule_spec"])
        if previous and previous["kind"] != edit.kind:
            row["experience_group"] = None
        if edit.kind == "work_schedule":
            # The signed edit is persisted by _publish_adjustment after validation.
            row.update(adjustment=True, basis="explicit")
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
        if previous and edit.kind == previous["kind"]:
            if "recency_months" not in edit.model_fields_set and keep_refs:
                row["recency_months"] = previous["recency_months"]
            if (
                "max_soft" not in edit.model_fields_set
                and edit.unit == previous["unit"]
                and edit.max_value == previous["max_value"]
            ):
                row["max_soft"] = previous["max_soft"]

        if edit.rule:
            if edit.kind in OPPORTUNITY_FIELDS or is_private_condition_text(
                row["label"]
            ):
                raise _invalid("条件组请选择职业类维度和名称。")
            if edit.rule.same_experience and any(
                term.kind not in SCOPED_KINDS for term in edit.rule.terms
            ):
                raise _invalid("同段经历仅适用于可在任职或项目中核对的条件。")
            row.update(
                min_value=None,
                max_value=None,
                max_soft=False,
                recency_months=None,
                unit=None,
                min_proficiency_code=None,
                concept_code=None,
                certificate_id=None,
            )
            previous_terms = {
                (term["kind"], term["label"]): term
                for term in (((previous or {}).get("rule") or {}).get("terms") or ())
            }
            for edit_term, term in zip(
                edit.rule.terms, row["rule"]["terms"], strict=True
            ):
                if edit_term.kind in _SOURCE_ONLY_CONDITIONS:
                    raise _invalid("请将出差安排和档案原文声明作为单独条件。")
                _check_facet(edit_term.kind, edit_term.label, edit_term.facet_code)
                prior = previous_terms.get(
                    (edit_term.kind, edit_term.label.strip()), {}
                )
                term.update(
                    concept_code=prior.get("concept_code"),
                    certificate_id=prior.get("certificate_id"),
                )
                if "recency_months" not in edit_term.model_fields_set:
                    term["recency_months"] = prior.get("recency_months")
                if (
                    "max_soft" not in edit_term.model_fields_set
                    and edit_term.max_value == prior.get("max_value")
                    and edit_term.unit == prior.get("unit")
                ):
                    term["max_soft"] = bool(prior.get("max_soft"))
        # A freshly entered literal can use the same list compiler as imports.
        # Never reinterpret previously calibrated text on a toggle or priority edit.
        if (
            not row.get("rule_spec")
            and not edit.rule
            and (not previous or not keep_refs)
        ):
            row = compile_hard_requirement(row, manual=True)
        self._resolve_terms([row])
        content_changed = previous is None or _semantic(previous) != _semantic(row)
        if row["enabled"] and (
            content_changed or previous is None or not previous["enabled"]
        ):
            if row.get("rule"):
                for term in row["rule"]["terms"]:
                    _check_term(term, top=False)
                    term["label"] = term_label(term)
            elif not row["rule_spec"] or edit.kind != "other":
                _check_term(row, top=True)
            if edit.kind in OPPORTUNITY_FIELDS:
                if edit.tier != "tag":
                    raise _invalid("机会适配条件用于核对求职意向。")
                if any(
                    item is not previous
                    and item["kind"] == edit.kind
                    and item["enabled"]
                    for item in rows
                ):
                    raise _invalid("已有同类型的机会条件，请校准原条件。")
        if row["enabled"] and row["tier"] == "hard" and not hard_dimension(row):
            raise _invalid(
                "硬性条件仅支持性别、学历、年龄、工作年限和期望城市或所在地。"
            )
        target_use = body.target_use
        if (
            target_use is None
            and row["enabled"]
            and not education_allowance(row)
            and previous
            and previous["use"] == "review"
            and (content_changed or not previous["enabled"])
        ):
            gate, rank, _ = requirement_uses(row)
            if previous["tier"] != row["tier"] or gate or rank:
                target_use = "qualification" if row["tier"] == "hard" else "ranking"
        if (
            content_changed
            and not row.get("rule")
            and not row.get("rule_spec")
            and row["enabled"]
        ):
            row["label"] = term_label(row | {"adjustment": True})
        if row["rule_spec"]:
            if target_use == "qualification":
                raise _invalid("补充条件不能作为硬性资格。")
        elif target_use is not None:
            if (
                previous
                and previous["use"] == "review"
                and not education_allowance(previous)
                and not _can_convert_review(previous | {"enabled": row["enabled"]})
            ):
                raise _invalid("该条说明没有可匹配的人才字段，不能作为筛选或排序条件。")
            _validate_target_use(row, target_use)
        if (
            previous
            and not content_changed
            and row["priority"] == previous["priority"]
            and row["enabled"] == previous["enabled"]
            and (
                target_use is None
                or previous["use_gate" if target_use == "qualification" else "use_rank"]
            )
        ):
            return current

        return self._publish_adjustment(job_id, current, previous, row, actor)

    def _publish_adjustment(self, job_id, current, previous, row, actor):
        rows = current["conditions"]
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
        if row["enabled"] and len(project_conditions(adjusted)) != len(adjusted):
            raise _invalid("已有相同的画像条件。")
        token = uuid4().hex
        versions = self._publish_conditions(
            current["id"], job_id, token, adjusted, actor, resolve=False
        )
        self.connection.execute(
            update(job_portrait)
            .where(job_portrait.c.id == current["id"])
            .values(
                change_token=token,
                is_calibrated=1,
                state=JobPortraitState.READY,
                locked_by=None,
                lease_expire_at=None,
                finished_at=now,
                failure_code=None,
                failure_reason=None,
                updated_by=actor,
                **versions,
            )
        )
        return self._public(self._profile(job_id))

    def recompile_requirements(self, job_id: int, actor: str, *, apply=False):
        """Recompile ambiguous hard clauses and soft terms under the owner/version lock.

        This is a local projection only. Old publications, evidence, explicit edits
        and reviewed vocabulary decisions remain intact.
        """
        head = self._head(job_id, lock=apply, recruiting_only=True)
        profile = self._profile(job_id, lock=apply) if head else None
        if (
            not profile
            or profile.is_deleted
            or profile.state != JobPortraitState.READY
            or (not profile.change_token or profile.facts_token != head.facts_token)
        ):
            return {"status": "skipped"}
        rows = read_job_requirements_version(
            self.connection, profile.id, profile.change_token, provenance=True
        )
        protected = reviewed_job_terms(self.connection, job_id)
        changed, blocked, updated = [], [], []
        merged = merge_duration_repeats(rows, protected)
        retained = {row["id"] for row in merged}
        for row in rows:
            if row["id"] not in retained:
                changed.append(
                    {
                        "requirement_id": str(row["id"]),
                        "kind": row["kind"],
                        "operator": "duplicate_duration",
                    }
                )
        rows = merged
        compiled = []
        for original in rows:
            refined = refine_soft_requirement(self.connection, original, protected)
            if refined is not original:
                changed.append(
                    {
                        "requirement_id": str(original["id"]),
                        "kind": original["kind"],
                        "operator": "employer_sector" if refined else "boilerplate",
                    }
                )
            if refined is not None:
                compiled.append(refined)
        rows = compiled
        for index, original in enumerate(rows):
            if (
                original["tier"] != "hard"
                or not original["enabled"]
                or original["basis"] != "explicit"
            ):
                continue
            preserve = original["adjustment"] or original.get("term_id") in protected
            row = original if preserve else compile_hard_requirement(original)
            negative = is_explicit_exclusion(row)
            if row is not original or (
                negative and not original["use_gate"] and not preserve
            ):
                gate, rank, recall = requirement_uses(row)
                if gate or rank:
                    row = row | {
                        "use_gate": gate,
                        "use_rank": rank,
                        "use_recall": recall,
                    }
                    rows[index] = row
                    changed.append(
                        {
                            "requirement_id": str(original["id"]),
                            "kind": original["kind"],
                            "operator": "exclude"
                            if negative
                            else (row.get("rule") or {}).get("operator", "single"),
                        }
                    )
                    if not negative:
                        updated.append(row)
            if (
                published_hard_requirement(row)
                and condition_metadata(row)["use"] == "review"
            ):
                blocked.append(
                    {
                        "requirement_id": str(original["id"]),
                        "kind": original["kind"],
                        "reason": condition_metadata(row)["review_reason"],
                    }
                )
        if apply and changed:
            self._resolve_terms(updated)
            token = uuid4().hex
            versions = self._publish_conditions(
                profile.id, job_id, token, rows, actor, resolve=False
            )
            self.connection.execute(
                update(job_portrait)
                .where(job_portrait.c.id == profile.id)
                .values(change_token=token, updated_by=actor, **versions)
            )
        return {
            "status": ("published" if apply else "planned") if changed else "unchanged",
            "changed": changed,
            "blocked": blocked,
        }

    def refresh_skills(self, job_id: int, actor: str) -> str:
        """Refresh the current publication inside the caller's transaction, without inference."""
        head = self._head(job_id, lock=True)
        profile = self._profile(job_id, lock=True) if head else None
        if (
            not profile
            or profile.is_deleted
            or profile.state != JobPortraitState.READY
            or not profile.change_token
            or profile.facts_token != head.facts_token
        ):
            return "skipped"
        rows = read_job_requirements_version(
            self.connection, profile.id, profile.change_token, provenance=True
        )
        previous = deepcopy(rows)
        terms = align_skill_requirements(
            rows, reviewed_job_terms(self.connection, job_id)
        )
        resolve_portrait_terms(self.connection, terms)
        if previous == rows:
            sync_job_portrait_occurrences(
                self.connection,
                job_id,
                profile.change_token,
                [
                    term
                    for row in rows
                    if row["enabled"]
                    for term in (row["rule"]["terms"] if row["rule"] else (row,))
                    if term.get("catalog")
                ],
                actor=actor,
                directions_only=True,
            )
            self._publish_skill_sources(
                job_id,
                [
                    term | {"evidence": row["evidence"]}
                    for row in rows
                    if row["enabled"]
                    for term in (row["rule"]["terms"] if row["rule"] else (row,))
                    if term.get("catalog")
                ],
                actor,
            )
            version = current_lexicon_version(self.connection)
            if profile.lexicon_version != version:
                self.connection.execute(
                    update(job_portrait)
                    .where(job_portrait.c.id == profile.id)
                    .values(lexicon_version=version, updated_by=actor)
                )
            changed(self.connection, "job", job_id)
            return "reused"
        token = uuid4().hex
        versions = self._publish_conditions(
            profile.id, job_id, token, rows, actor, resolve=False
        )
        self.connection.execute(
            update(job_portrait)
            .where(job_portrait.c.id == profile.id)
            .values(change_token=token, updated_by=actor, **versions)
        )
        return "published"

    def apply_mapping_review(self, job_id, expected_token, mapping_by_term_id, actor):
        """Publish approved bindings while preserving condition text and calibration."""
        head = self._head(job_id, lock=True)
        profile = self._profile(job_id, lock=True) if head else None
        if (
            profile is None
            or profile.is_deleted != 0
            or profile.facts_token != head.facts_token
            or not expected_token
            or profile.change_token != expected_token
        ):
            raise _conflict("岗位画像已更新，请刷新词条审核记录。")

        rows = read_job_requirements_version(
            self.connection, profile.id, expected_token, provenance=True
        )
        active = {
            term["term_id"]: term
            for row in rows
            if row["enabled"]
            for term in (row["rule"]["terms"] if row["rule"] else (row,))
            if term["catalog"]
        }
        # Direction-only occurrences belong to the portrait, but they have no
        # scoring term. Reissue their token without touching any calibration.
        directions = None in mapping_by_term_id
        changes = {
            str(term_id): (catalog, str(reference) if reference is not None else None)
            for term_id, (catalog, reference) in mapping_by_term_id.items()
            if term_id is not None
        }
        if any(
            term_id not in active or active[term_id]["catalog"] != catalog
            for term_id, (catalog, _) in changes.items()
        ):
            raise _conflict("岗位条件已更新，请刷新词条审核记录。")
        if not directions and all(
            active[term_id].get("concept_ref") == reference
            for term_id, (_, reference) in changes.items()
        ):
            return expected_token

        for term_id, (catalog, reference) in changes.items():
            term = active[term_id]
            if catalog == "certificate":
                term["certificate_id"] = reference
            else:
                term["concept_code"] = reference
            term["concept_ref"] = reference
        token = uuid4().hex
        versions = self._publish_conditions(
            profile.id,
            job_id,
            token,
            rows,
            actor,
            resolve=False,
            source_changed=False,
            preserve_uses=True,
        )
        self.connection.execute(
            update(job_portrait)
            .where(job_portrait.c.id == profile.id)
            .values(change_token=token, updated_by=actor, **versions)
        )
        return token

    def retry(self, job_id: int, profile_id: int, actor: str) -> dict:
        head = self._head(job_id, lock=True, recruiting_only=True)
        if head is None:
            raise _conflict("岗位原始档案已更新，请刷新后重试。")
        current = self.current(job_id)
        if (
            current is None
            or current["id"] != profile_id
            or current["state"] != JobPortraitState.FAILED
        ):
            raise _conflict("只能重试当前岗位档案对应的失败画像。")
        p = job_portrait.c
        result = self.connection.execute(
            update(job_portrait)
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
        return self._public(self._profile(job_id))

    def claim(
        self,
        owner: str,
        model_version: str,
        now: datetime,
        lease_seconds: int,
        *,
        job_id: int | None = None,
    ):
        p = job_portrait.c
        query = select(job_portrait).where(
            p.state == JobPortraitState.QUEUED,
            p.is_deleted == 0,
            p.model_version == model_version,
            p.producer_version == PRODUCER_VERSION,
            self._active_facts(recruiting_only=True),
        )
        if job_id is not None:
            query = query.where(p.job_id == job_id)
        row = one(
            self.connection,
            query.order_by(p.id).with_for_update(skip_locked=True).limit(1),
        )
        if row is None:
            return None
        expiry = now + timedelta(seconds=lease_seconds)
        self.connection.execute(
            update(job_portrait)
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
        p = job_portrait.c
        return (
            p.id == claimed["id"],
            p.state == JobPortraitState.RUNNING,
            p.is_deleted == 0,
            p.facts_token == claimed["facts_token"],
            p.input_digest == claimed["input_digest"],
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
        if head is None or head.facts_token != claimed["facts_token"]:
            return "superseded"
        now = database_now(self.connection)
        lease = self._lease(claimed, now)
        profile = one(
            self.connection, select(job_portrait).where(*lease).with_for_update()
        )
        if profile is None:
            return "deferred"
        owner = claimed["locked_by"]
        publication = {}
        if superseded:
            outcome = "superseded"
            state = JobPortraitState.READY if profile.change_token else None
            publication = {"input_digest": None}
        elif conditions is not None:
            outcome, state = "succeeded", JobPortraitState.READY
            token = uuid4().hex
            versions = self._publish_conditions(
                profile.id, profile.job_id, token, conditions, owner
            )
            publication = {
                "change_token": token,
                "published_producer_version": profile.producer_version,
                **versions,
            }
        else:
            outcome, state = "failed", JobPortraitState.FAILED
        self.connection.execute(
            update(job_portrait)
            .where(*lease)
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
                **publication,
            )
        )
        changed(self.connection, "job", profile.job_id)
        return outcome

    def _resolve_terms(self, conditions):
        resolve_portrait_terms(
            self.connection,
            [
                term
                for row in conditions
                for term in (row["rule"]["terms"] if row.get("rule") else [row])
            ],
        )

    def prepare_conditions(self, job_id, conditions):
        address = job_primary_address.c
        city = one(
            self.connection,
            select(address.work_city, address.city_code.label("work_city_code"))
            .where(address.job_id == job_id, address.is_deleted == 0)
            .order_by(address.sort_order, address.id)
            .limit(1),
        )
        conditions = project_conditions(conditions, **(dict(city) if city else {}))
        conditions = [
            term
            for row in conditions
            if (term := refine_soft_requirement(self.connection, row)) is not None
        ]
        conditions = [compile_hard_requirement(row) for row in conditions]
        align_skill_requirements(conditions)
        self._resolve_terms(conditions)
        return conditions

    def _publish_conditions(
        self,
        profile_id,
        job_id,
        portrait_token,
        conditions,
        actor,
        *,
        resolve=True,
        source_changed=True,
        preserve_uses=False,
        confirming=False,
        stage_legacy=False,
    ):
        profile = self._profile(job_id)
        if profile and profile["change_token"] and not confirming:
            old = read_job_requirements_version(
                self.connection, profile_id, profile["change_token"]
            )
            if migration_review(old, profile["change_token"]):
                raise _conflict("历史条件用途变更尚未确认，暂不发布新版本。")
        if resolve:
            conditions = self.prepare_conditions(job_id, conditions)
        versions = {
            "facet_version": FACET_VERSION,
            "lexicon_version": current_lexicon_version(self.connection),
        }
        occurrences = insert_job_requirements(
            self.connection,
            profile_id,
            portrait_token,
            conditions,
            actor,
            preserve_uses=preserve_uses,
            stage_legacy=stage_legacy,
        )
        if profile:
            scoring.rebind(
                self.connection,
                job_id,
                profile_id,
                portrait_token,
                profile["facts_token"],
                actor,
            )
        sync_job_portrait_occurrences(
            self.connection, job_id, portrait_token, occurrences, actor=actor
        )
        # Binding an unchanged occurrence changes its reference, not its source evidence.
        if source_changed:
            self._publish_skill_sources(job_id, occurrences, actor)
        changed(self.connection, "job", job_id)
        return versions

    def _publish_skill_sources(self, job_id, occurrences, actor):
        inputs = self._prepare(job_id)
        publish_skill_candidates(
            self.connection,
            "job",
            job_id,
            job_skill_observations(occurrences, inputs.segments if inputs else ()),
            actor,
        )

    def recover(self, limit: int, max_attempts: int, actor: str) -> dict[str, int]:
        now = database_now(self.connection)
        p = job_portrait.c
        rows = self.connection.execute(
            select(p.id, p.attempt_no)
            .where(
                p.state == JobPortraitState.RUNNING,
                p.lease_expire_at <= now,
                p.is_deleted == 0,
                self._active_facts(),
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
                update(job_portrait)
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
