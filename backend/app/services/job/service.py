"""Workflows for managing jobs, their original inputs, and current typed archive."""

from collections import defaultdict
from concurrent.futures import ThreadPoolExecutor
from logging import getLogger

from sqlalchemy.exc import SQLAlchemyError

from app.common.enums.job_enums import (
    JobStatus,
)
from app.common.util.datetime_util import api_time, database_time
from app.common.util.resume_crypto_util import ResumeCrypto
from app.common.util.value_util import idstr
from app.core.recommendation_access import permitted, require_permission
from app.core.search.events import search_transaction
from app.dao.job.archive import JobDAO, allowed_transitions, publication_blocker
from app.dao.job.portrait import JobPortraitDAO
from app.dao.system.operations import list_operation_logs, write_operation_log
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.schemas.job.archive import (
    JOB_DETAIL_TABLES,
    EditJob,
    JobActivity,
    JobAttempt,
    JobDetail,
    JobPage,
    JobProfile,
    JobProfileSections,
    JobPublishResult,
    JobSearch,
    JobSnapshot,
    JobSource,
    JobSummary,
    PublishJobs,
    UpdateRecruiting,
)
from app.schemas.job.portrait import (
    JobPortraitState,
    JobPortraitView,
    UpdateJobPortrait,
)
from app.schemas.job.scoring import ConfirmMigration, UpdateScorePolicy
from app.services.job.archive_write import save_current
from app.services.job.intake import JobIntake
from app.services.job.knowledge import (
    job_standard_label,
    resolve_job_fields,
    validate_job_standard_fields,
)
from app.services.job.parsing import work_schedule_times

SECTIONS = JOB_DETAIL_TABLES
CONTACT_CHANNELS = {
    "phone": "phone_ciphertext",
    "wechat": "wechat_ciphertext",
    "email": "email_ciphertext",
}
ROW_METADATA = {
    "id",
    "job_id",
    "created_by",
    "created_at",
    "updated_by",
    "updated_at",
    "is_deleted",
}
logger = getLogger(__name__)


def _portrait_view(result):
    # Render the actual gate after publication, including legacy rows whose
    # declared use and executable predicate can differ.
    from app.services.job.portrait.diagnostics import blocked_notices
    from app.services.recommendation.rule_policy import policy_for
    from app.services.recommendation.rules import recommendation_criteria

    policies = {
        r.requirement_id: policy_for(r)
        for r in recommendation_criteria(result["conditions"])
        if r.required
    }
    for row in result["conditions"]:
        row["policy"] = policies.get(str(row["id"]))
        row.pop("school_degree", None)
    notices = [
        *blocked_notices(result["conditions"]),
        *result.get("calibration_notices", ()),
    ]
    return JobPortraitView.model_validate({**result, "calibration_notices": notices})


class JobService:
    def __init__(self, engine, settings, intake=None):
        self.engine = engine
        # Parent-row locks serialize writes. READ COMMITTED avoids unrelated job gap locks.
        self.write_engine = engine.execution_options(isolation_level="READ COMMITTED")
        self.settings = settings
        self.actor = settings.resume_actor
        self.crypto = ResumeCrypto(settings.resume_data_key)
        self.intake = intake if intake is not None else JobIntake(engine, settings)

    def search(self, params: JobSearch) -> JobPage:
        with self.engine.connect() as conn:
            dao = JobDAO(conn)
            rows, counts = dao.search(params)
        statuses = params.filtered_statuses
        return JobPage(
            items=[_summary(row) for row in rows],
            total=sum(counts[s] for s in statuses)
            if statuses
            else sum(counts.values()),
            page_no=params.page_no,
            page_size=params.page_size,
            status_counts=counts,
            parse_status_counts={
                1: counts[JobStatus.PENDING],
                2: counts[JobStatus.PARSING],
            },
        )

    def detail(self, job_id: int) -> JobDetail:
        with self.engine.connect() as conn:
            return _detail(JobDAO(conn), job_id)

    def activity(self, job_id: int) -> list[JobActivity]:
        with self.engine.connect() as conn:
            _job(JobDAO(conn), job_id)
            return [
                JobActivity(
                    id=str(row.id),
                    action=row.action,
                    reason=row.reason,
                    created_by=row.created_by,
                    created_at=api_time(row.created_at),
                )
                for row in list_operation_logs(
                    conn, "job", job_id, limit=200, excluded_actions=("fork_profile",)
                )
            ]

    def _detail_fields(self, job_id, body, *, base=None):
        data = {
            key: [row.model_dump() for row in getattr(body.details, key)]
            for key in body.details.model_fields_set
            if key != "contacts"
        }
        if "contacts" in body.details.model_fields_set:
            contacts = (
                {
                    (row["sort_order"], row["name"]): row
                    for row in base["details"]["job_contact"]
                }
                if base is not None
                else {}
            )
            current_by_id = {str(row["id"]): row for row in contacts.values()}
            used_ids = set()
            rows = []
            for input_row in body.details.contacts:
                item = input_row.model_dump(exclude={*CONTACT_CHANNELS, "contact_id"})
                if input_row.contact_id is not None:
                    if input_row.contact_id not in current_by_id:
                        raise BusinessError(
                            ErrorCode.INVALID_REQUEST,
                            "联系人不属于当前岗位档案，请重新读取。",
                        )
                    saved = current_by_id[input_row.contact_id]
                else:
                    saved = contacts.get((input_row.sort_order, input_row.name))
                if saved is not None:
                    if saved["id"] in used_ids:
                        raise BusinessError(
                            ErrorCode.INVALID_REQUEST,
                            "同一联系人不能同时保存为两条记录。",
                        )
                    used_ids.add(saved["id"])
                    item["preserve_contact_id"] = saved["id"]
                if (
                    saved is not None
                    and "contact_type" not in input_row.model_fields_set
                ):
                    item["contact_type"] = saved["contact_type"]
                for key, column in CONTACT_CHANNELS.items():
                    if key not in input_row.model_fields_set:
                        if saved is not None:
                            item[column] = saved.get(column)
                        continue
                    secret = getattr(input_row, key)
                    item[column] = (
                        self.crypto.encrypt_contact(
                            secret.get_secret_value(),
                            context=f"job-contact:v1:{job_id}:{key}:".encode(),
                        ).decode("ascii")
                        if secret is not None
                        else None
                    )
                rows.append(item)
            data["contacts"] = rows
        return {SECTIONS[key]: value for key, value in data.items()}

    def _archive_values(self, dao, job_id, body, *, base):
        fields = body.profile.model_dump(exclude_unset=True)
        validate_job_standard_fields(dao.connection, fields)
        if "valid_until" in fields:
            fields["valid_until"] = database_time(api_time(fields["valid_until"]))
        details = self._detail_fields(job_id, body, base=base)
        # Normalize legacy single-city input before joining it with inherited facts.
        fields, details = dao.normalize_profile_sections(
            fields,
            details,
            previous_profile=base["profile"] if base else None,
            load_details=lambda table: base["details"][table.name] if base else [],
        )
        previous_addresses = {
            row["sort_order"]: row
            for row in (base["details"]["job_work_address"] if base else ())
        }
        for row in details.get("job_work_address", ()):
            previous_address = previous_addresses.get(row.get("sort_order"), {})
            if (
                any(
                    key in row and row[key] != previous_address.get(key)
                    for key in ("province_name", "city_name", "district_name")
                )
                and previous_address
            ):
                # A changed name must not carry a redundant old code back into
                # recall. Preserve codes explicitly replaced by the caller.
                for key in ("province_code", "city_code", "district_code"):
                    if row.get(key) == previous_address.get(key):
                        row[key] = None
                if row.get("work_city") == previous_address.get("work_city"):
                    row["work_city"] = None
            if not row.get("location_text"):
                row["location_text"] = row.get("work_city") or row.get("address_detail")
        for row in details.get("job_work_time", ()):
            start, end = work_schedule_times(
                row.get("schedule_text"), row.get("start_time"), row.get("end_time")
            )
            if row.get("start_time") is None and start is not None:
                row["start_time"] = start
            if row.get("end_time") is None and end is not None:
                row["end_time"] = end
        context = {}
        if base:
            for name in (
                "title",
                "title_concept_code",
                "company_name",
                "industry_concept_code",
                "industry_name",
            ):
                context[name] = base["profile"].get(name)
        context.update(fields)
        if "title" in fields and "title_concept_code" not in fields:
            context.pop("title_concept_code", None)
        if (
            {"title", "company_name", "industry_name"} & fields.keys()
        ) and "industry_concept_code" not in fields:
            context.pop("industry_concept_code", None)
        resolve_job_fields(dao.connection, context, details)
        if "title" in fields:
            fields.setdefault("title_concept_code", context.get("title_concept_code"))
        if {"title", "company_name", "industry_name"} & fields.keys():
            fields.setdefault(
                "industry_concept_code", context.get("industry_concept_code")
            )
        return fields, details

    def edit(self, job_id: int, body: EditJob) -> tuple[JobDetail, bool]:
        """Save facts and recruiting changes atomically under one starting token."""
        with search_transaction(self.write_engine) as conn:
            dao = JobDAO(conn)
            current = _job(dao, job_id, lock=True)
            dao._check_edit_token(current, body.edit_token)
            recruiting = body.recruiting
            has_facts = bool(
                body.profile.model_fields_set or body.details.model_fields_set
            )
            if (
                has_facts
                and recruiting is not None
                and current.status == JobStatus.RECRUITING
                and recruiting.status != JobStatus.RECRUITING
            ):
                self._update_recruiting(
                    dao,
                    current,
                    UpdateRecruiting(
                        edit_token=current.change_token,
                        **recruiting.model_dump(exclude_unset=True),
                    ),
                )
                recruiting = None
                current = _job(dao, job_id, lock=True)
            if has_facts or body.recruiting is None:
                base = dao.read_current_fact(job_id, include_recruiting_contacts=True)
                fields, details = self._archive_values(dao, job_id, body, base=base)
                if save_current(
                    dao,
                    job_id,
                    current.change_token,
                    self.actor,
                    fields=fields,
                    details=details,
                ):
                    self._record(dao, job_id, "edit_profile")
                    current = _job(dao, job_id, lock=True)
            if recruiting is not None:
                return self._update_recruiting(
                    dao,
                    current,
                    UpdateRecruiting(
                        edit_token=current.change_token,
                        **recruiting.model_dump(exclude_unset=True),
                    ),
                )
            return _detail(dao, job_id), False

    def _portrait(self, result):
        from dataclasses import asdict

        from app.common.fact_definitions import DEFINITIONS

        result["fact_definitions"] = [asdict(d) for d in DEFINITIONS.values()]
        if result.get("score_policy"):
            result["score_policy"]["can_edit"] = permitted(
                self.actor, self.settings.recommendation_score_actors
            )
        return _portrait_view(result)

    def save_score_policy(
        self, job_id: int, body: UpdateScorePolicy
    ) -> JobPortraitView:
        require_permission(self.actor, self.settings.recommendation_score_actors)
        with search_transaction(self.write_engine) as conn:
            result, saved = JobPortraitDAO(conn).save_policy(job_id, body, self.actor)
            if saved:
                self._record(JobDAO(conn), job_id, "update_score_policy")
            return self._portrait(result)

    def portrait(self, job_id: int) -> JobPortraitView | None:
        with self.engine.connect() as conn:
            _job(JobDAO(conn), job_id)
            result = JobPortraitDAO(conn).current(job_id, ready_only=False)
            if result is None:
                return None
            result["refresh_available"] = (
                result["refresh_available"]
                and self.settings.job_portrait_model_enabled
                and self.settings.dashscope_api_key is not None
            )
            return self._portrait(result)

    def request_portrait(self, job_id: int) -> JobPortraitView:
        if (
            not self.settings.job_portrait_model_enabled
            or self.settings.dashscope_api_key is None
        ):
            raise BusinessError(
                ErrorCode.DEPENDENCY_UNAVAILABLE, "岗位画像的模型服务尚未启用。"
            )
        with search_transaction(self.write_engine) as conn:
            job = _job(JobDAO(conn), job_id, lock=True)
            if job.status != JobStatus.RECRUITING or job.confirmed_at is None:
                raise BusinessError(
                    ErrorCode.VERSION_CONFLICT, "请先发布岗位，再生成画像。"
                )
            portraits = JobPortraitDAO(conn)
            latest = portraits.enqueue(
                job_id,
                job.facts_token,
                self.settings.job_portrait_model,
                self.actor,
            )
            if latest["state"] == JobPortraitState.FAILED:
                latest = portraits.retry(job_id, int(latest["id"]), self.actor)
            return self._portrait(latest)

    def calibrate_portrait(
        self, job_id: int, body: UpdateJobPortrait | ConfirmMigration
    ) -> JobPortraitView:
        with search_transaction(self.write_engine) as conn:
            dao = JobDAO(conn)
            _job(dao, job_id, lock=True)
            if isinstance(body, ConfirmMigration):
                require_permission(
                    self.actor, self.settings.recommendation_score_actors
                )
                result = JobPortraitDAO(conn).confirm_migration(
                    job_id, body, self.actor
                )
                self._record(dao, job_id, "confirm_condition_migration")
                return self._portrait(result)
            result = JobPortraitDAO(conn).calibrate(job_id, body, self.actor)
            if result["change_token"] != body.expected_change_token:
                self._record(dao, job_id, "calibrate_portrait")
            return self._portrait(result)

    def set_portrait_condition_enabled(
        self,
        job_id: int,
        condition_id: int,
        expected_change_token: str,
        *,
        enabled: bool,
    ) -> JobPortraitView:
        with search_transaction(self.write_engine) as conn:
            dao = JobDAO(conn)
            _job(dao, job_id, lock=True)
            result = JobPortraitDAO(conn).set_condition_enabled(
                job_id,
                condition_id,
                expected_change_token,
                enabled=enabled,
                actor=self.actor,
            )
            if result["change_token"] != expected_change_token:
                self._record(
                    dao,
                    job_id,
                    "restore_portrait_condition"
                    if enabled
                    else "delete_portrait_condition",
                )
            return self._portrait(result)

    def deliver_portrait(self, job_id: int) -> None:
        """Publish the committed job promptly. Stream delivery still repairs a busy alias."""
        if (
            not self.settings.elasticsearch_url
            or not self.settings.recommendation_es_prefix
        ):
            return
        from app.services.search.es_sync import sync

        try:
            sync(
                self.engine,
                self.settings,
                domain="job",
                owners=[job_id],
                allow_bootstrap=False,
            )
        except Exception as exc:  # noqa: BLE001 - this transaction has already committed
            logger.warning("Job portrait delivery deferred (%s)", type(exc).__name__)

    def dispatch_portraits(self, job_id: int) -> None:
        from app.services.job.portrait.service import JobPortraitWorker

        JobPortraitWorker(self.engine, self.settings).dispatch(limit=1, job_id=job_id)

    def dispatch_published_portraits(self, job_ids: list[int]) -> None:
        with ThreadPoolExecutor(max_workers=min(4, len(job_ids))) as pool:
            list(pool.map(self.dispatch_portraits, job_ids))

    def publish(self, job_id: int, edit_token: int) -> tuple[JobDetail, bool]:
        with search_transaction(self.write_engine) as conn:
            dao = JobDAO(conn)
            row = _job(dao, job_id, lock=True)
            if row.status != JobStatus.DRAFT:
                raise BusinessError(
                    ErrorCode.VERSION_CONFLICT, "只有解析成功的草稿可以发布。"
                )
            return self._update_recruiting(
                dao,
                row,
                UpdateRecruiting(edit_token=edit_token, status=JobStatus.RECRUITING),
            )

    def publish_many(
        self, body: PublishJobs
    ) -> tuple[list[JobPublishResult], list[int]]:
        results, queued = [], []
        for item in body.jobs:
            job_id = int(item.job_id)
            try:
                _, dispatch = self.publish(job_id, item.edit_token)
            except BusinessError as error:
                results.append(
                    JobPublishResult(
                        job_id=item.job_id, published=False, message=str(error)
                    )
                )
            except SQLAlchemyError as error:
                logger.warning(
                    "Job publication failed job_id=%d error_type=%s",
                    job_id,
                    type(error).__name__,
                )
                results.append(
                    JobPublishResult(
                        job_id=item.job_id,
                        published=False,
                        message="岗位发布失败，请稍后重试。",
                    )
                )
            else:
                results.append(JobPublishResult(job_id=item.job_id, published=True))
                if dispatch:
                    queued.append(job_id)
        return results, queued

    def _update_recruiting(
        self, dao, row, body: UpdateRecruiting
    ) -> tuple[JobDetail, bool]:
        headcount = (
            body.open_headcount
            if "open_headcount" in body.model_fields_set
            else row.open_headcount
        )
        note = (
            body.headcount_change_note
            if "headcount_change_note" in body.model_fields_set
            else row.headcount_change_note
        )
        publishing = (
            row.status != JobStatus.RECRUITING and body.status == JobStatus.RECRUITING
        )
        dao.update_recruiting(
            row.id,
            body.edit_token,
            self.actor,
            status=body.status,
            open_headcount=headcount,
            headcount_change_note=note,
            **{
                key: getattr(body, key)
                for key in ("recruiting_started_on", "recruiting_ends_on")
                if key in body.model_fields_set
            },
        )
        queued = False
        if publishing and self.settings.job_portrait_model_enabled:
            portrait = JobPortraitDAO(dao.connection).enqueue(
                row.id, row.facts_token, self.settings.job_portrait_model, self.actor
            )
            queued = portrait["state"] == JobPortraitState.QUEUED
        action = "update_recruiting"
        if publishing:
            action = "publish_job" if row.status == JobStatus.DRAFT else "reopen_job"
        self._record(dao, row.id, action)
        return _detail(dao, row.id), queued

    def parse_snapshot(self, job_id: int, task_id: int) -> JobSnapshot:
        with self.engine.connect() as conn:
            row = JobDAO(conn).snapshot(task_id, job_id=job_id)
            if row is None:
                raise BusinessError(ErrorCode.NOT_FOUND, "该岗位的解析结果不存在。")
            return JobSnapshot(
                id=str(row.id),
                raw_text=row.raw_text,
                parsed_json=row.parsed_json,
                field_confidence=row.field_confidence,
                quality_status=row.quality_status,
                quality_findings=row.quality_findings,
            )

    def sources(self, job_id: int, *, sources_only: bool = False) -> list[JobSource]:
        with self.engine.connect() as conn:
            dao = JobDAO(conn)
            parent = _job(dao, job_id)
            attempts = defaultdict(list)
            snapshot_text = {}
            if sources_only:
                for row in dao.source_snapshot_texts(job_id):
                    snapshot_text.setdefault(row.input_id, row.raw_text)
            for row in () if sources_only else dao.source_attempts(job_id):
                snapshot = None
                if row.snapshot_id is not None:
                    snapshot = JobSnapshot(
                        id=str(row.snapshot_id),
                        raw_text=row.snapshot_raw_text,
                        parsed_json=row.snapshot_parsed_json,
                        field_confidence=row.snapshot_field_confidence,
                        quality_status=row.snapshot_quality_status,
                        quality_findings=row.snapshot_quality_findings,
                    )
                    if row.snapshot_raw_text is not None:
                        snapshot_text.setdefault(row.input_id, row.snapshot_raw_text)
                attempts[row.input_id].append(
                    JobAttempt(
                        id=str(row.id),
                        attempt_no=row.attempt_no,
                        status=row.status,
                        quality_status=row.snapshot_quality_status,
                        parser_version=row.parser_version,
                        started_at=api_time(row.started_at),
                        finished_at=api_time(row.finished_at),
                        failure_code=row.failure_code,
                        failure_reason=row.failure_reason,
                        review_pending=(
                            row.input_id == parent.current_input_id
                            and not attempts[row.input_id]
                            and isinstance(row.snapshot_parsed_json, dict)
                            and row.snapshot_parsed_json.get("archive_review")
                            == "pending"
                        ),
                        snapshot=snapshot,
                    )
                )
            sources = []
            for row in dao.sources(job_id):
                metadata = (
                    row.structured_content
                    if row.file_id and isinstance(row.structured_content, dict)
                    else {}
                )
                locator = metadata.get("locator") or {}
                method = (
                    locator.get("extraction_method")
                    if isinstance(locator, dict)
                    else None
                )
                warnings = metadata.get("warnings")
                sources.append(
                    JobSource(
                        id=str(row.id),
                        source_system=parent.source_system,
                        source_job_key=parent.source_job_key,
                        source_version=row.source_version,
                        source_sequence=idstr(row.source_sequence),
                        source_url=row.source_url,
                        source_locator=row.source_locator,
                        source_updated_at=api_time(row.source_updated_at),
                        received_at=api_time(row.received_at),
                        ingest_method=row.ingest_method,
                        jd_text=(
                            row.jd_text
                            if row.jd_text is not None
                            else metadata.get("raw_text") or snapshot_text.get(row.id)
                        ),
                        extraction_method=method
                        if method in ("native", "vision", "cloud-document")
                        else None,
                        extraction_complete=metadata.get("extraction_complete"),
                        extraction_warnings=[
                            item for item in warnings if isinstance(item, str)
                        ]
                        if isinstance(warnings, list)
                        else [],
                        file_name=row.file_name,
                        mime_type=row.mime_type,
                        file_extension=row.file_extension,
                        size_bytes=idstr(row.size_bytes),
                        selected=row.id == parent.current_input_id,
                        original_url=f"/v1/files/originals/job/{job_id}?sourceId={row.id}"
                        if row.file_id or row.jd_text
                        else None,
                        attempts=attempts[row.id],
                    )
                )
            return sources

    def _record(self, dao: JobDAO, job_id: int, action: str):
        write_operation_log(
            dao.connection,
            "job",
            job_id,
            action=action,
            actor=self.actor,
        )


def _job(dao, job_id, *, lock=False):
    row = dao.get(job_id, lock=lock)
    if row is None:
        raise BusinessError(ErrorCode.NOT_FOUND, "岗位不存在。")
    return row


def _summary(row):
    fields = {name: row[name] for name in JobSummary.model_fields if name in row}
    fields.update(
        id=str(row.id),
        publish_blocker=publication_blocker(row),
        allowed_transitions=allowed_transitions(row),
        created_at=api_time(row.created_at),
        updated_at=api_time(row.updated_at),
        benefits=row.benefits or [],
    )
    fields["start_time"], fields["end_time"] = work_schedule_times(
        row.schedule_text, row.start_time, row.end_time
    )
    return JobSummary(**fields)


def _profile_view(row, *, schedule_text, connection):
    fields = {key: row[key] for key in JobProfile.model_fields if key in row}
    fields.update(
        parse_snapshot_id=str(row["parse_snapshot_id"]),
        confirmed_at=api_time(row["confirmed_at"]),
        valid_until=api_time(row["valid_until"]),
        schedule_text=schedule_text,
        standard_title=job_standard_label(
            connection, "position", row.get("title_concept_code")
        ),
        standard_industry=job_standard_label(
            connection, "industry", row.get("industry_concept_code")
        ),
    )
    return JobProfile(**fields)


def _detail(dao, job_id):
    row = dao.summary(job_id)
    if row is None:
        raise BusinessError(ErrorCode.NOT_FOUND, "岗位不存在。")
    data = dao.read_current_fact(job_id, include_recruiting_contacts=True)
    profile = None
    details = JobProfileSections()
    if data is not None:
        fields = {}
        for key, table in SECTIONS.items():
            items = []
            for child in data["details"][table]:
                values = {
                    name: value
                    for name, value in child.items()
                    if name not in ROW_METADATA
                    and name not in CONTACT_CHANNELS.values()
                }
                if key == "interview":
                    values["contact_id"] = idstr(child["contact_id"])
                if key == "contacts":
                    values["contact_id"] = str(child["id"])
                    values.update(
                        {
                            f"has_{channel}": bool(child[column])
                            for channel, column in CONTACT_CHANNELS.items()
                        }
                    )
                items.append(values)
            fields[key] = items
        details = JobProfileSections(**fields)
        schedule_text = (
            details.work_time[0].schedule_text if details.work_time else None
        )
        profile = _profile_view(
            data["profile"], schedule_text=schedule_text, connection=dao.connection
        )
    return JobDetail(
        job=_summary(row),
        profile=profile,
        details=details,
        selected_source_id=idstr(row.current_input_id),
    )
