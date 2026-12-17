"""Claim job parse attempts and publish their current archive atomically."""

import logging
from datetime import timedelta
from uuid import uuid4

from sqlalchemy import select
from sqlalchemy.exc import SQLAlchemyError

from app.common.constants.storage_constants import OBJECT_STORAGE_ERRORS
from app.common.enums.job_enums import (
    JobParseStatus,
    JobQualityStatus,
    JobStatus,
)
from app.common.util.database_util import database_now
from app.core.search.events import search_transaction
from app.dao.job.archive import JobDAO
from app.dao.system.operations import write_operation_log
from app.exception.errors import BusinessError, MissingSetting
from app.exception.resume_errors import CloudError
from app.models.job import (
    job,
    job_parse_snapshot,
    job_parse_task,
)
from app.models.parsing import ParseBatchType
from app.services.job.archive_write import materialize_current
from app.services.job.document import JobDocument, JobParseError
from app.services.job.extraction import JobCloud, extract_job_document
from app.services.job.knowledge import resolve_job_fields
from app.services.job.mapping import JobMappingError, map_job_document
from app.services.job.parsing import parse_job_document
from app.services.job.parsing.values import snapshot_value

logger = logging.getLogger(__name__)


class JobWorker:
    def __init__(self, intake):
        self.intake = intake
        self.engine = intake.engine
        self.cloud = (
            JobCloud(intake.settings, self.engine)
            if intake.settings.job_parser_cloud_active
            else None
        )

    def dispatch(
        self, limit: int, lease_seconds: int, *, batch_id=None, task_id=None
    ) -> dict[str, int]:
        owner = f"job-{uuid4().hex}"
        counters = {"claimed": 0, "succeeded": 0, "failed": 0, "deferred": 0}
        for _ in range(limit):
            attempt = self._claim(owner, lease_seconds, batch_id, task_id)
            if attempt is None:
                break
            counters["claimed"] += 1
            result = self._parse(attempt, owner)
            counters[result] += 1
        return counters

    def _claim(self, owner, lease_seconds, batch_id, task_id):
        t, j, batch = job_parse_snapshot.c, job.c, job_parse_task.c
        batches = select(batch.id).where(
            batch.batch_type == ParseBatchType.JOB,
            batch.is_deleted == 0,
        )
        query = (
            select(t.id, t.input_id, t.job_id, j.facts_token)
            .select_from(job_parse_snapshot)
            .join(job, j.id == t.job_id)
            .where(
                t.is_deleted == 0,
                t.batch_type == ParseBatchType.JOB,
                t.status == JobParseStatus.PENDING,
                t.parse_task_id.in_(batches),
                j.is_deleted == 0,
            )
            .order_by(t.id)
            .limit(1)
            # Lock the job first, as in cancel, retry and completion. claim_task
            # then conditionally locks and updates the pending attempt.
            .with_for_update(of=job, skip_locked=True)
        )
        if batch_id is not None:
            query = query.where(t.parse_task_id == batch_id)
        if task_id is not None:
            query = query.where(t.id == task_id)
        with search_transaction(self.intake.write_engine) as conn:
            row = conn.execute(query).one_or_none()
            if row is None:
                return None
            now = database_now(conn)
            dao = JobDAO(conn)
            return (
                row
                if dao.claim_task(
                    row.id,
                    owner,
                    now,
                    now + timedelta(seconds=lease_seconds),
                    parser_version=self.intake.parser_version,
                    model_version=(
                        self.intake.settings.resume_mapping_model
                        if self.cloud is not None
                        else None
                    ),
                )
                else None
            )

    def _document(self, source, attempt, owner):
        locator = source.source_locator or {}
        if source.file_id:
            return extract_job_document(
                self.intake.read_original(source),
                source.file_name,
                locator,
                attempt.id,
                self.cloud,
                on_incomplete=lambda partial: self._checkpoint(attempt, owner, partial),
            )
        if source.jd_text:
            return JobDocument(source.jd_text, locator=locator or {"format": "text"})
        raise JobParseError("TEXT_EMPTY")

    def _checkpoint(self, attempt, owner, document) -> bool:
        with self.intake.write_engine.begin() as conn:
            return JobDAO(conn).checkpoint_extraction(
                attempt.job_id,
                attempt.input_id,
                attempt.id,
                owner,
                document.raw_text,
                document.extraction_metadata(),
            )

    def _parse(self, attempt, owner):
        extracted = False
        try:
            with self.engine.connect() as conn:
                source = JobDAO(conn).read_attempt_input(attempt.id)
            if source is None:
                return "deferred"
            document = None
            if source.file_id:
                document = JobDocument.from_checkpoint(
                    source.jd_text, source.structured_content, source.source_locator
                )
            if document is None or not document.extraction_complete:
                document = self._document(source, attempt, owner)
                if source.file_id and not self._checkpoint(attempt, owner, document):
                    return "deferred"
            extracted = True
            if self.cloud is None:
                result = parse_job_document(document)
            else:
                result = map_job_document(
                    document,
                    lambda instruction, payload: self.cloud.mapping(
                        attempt.id, instruction, payload
                    ),
                )
                mapping = result.snapshot["parsed_json"]["mapping"]
                mapping["version"] = self.intake.parser_version
                if mapping["strategy"] == "spreadsheet_fields":
                    mapping.update(
                        provider="local",
                        attemptedProvider="bailian",
                        attemptedModel=self.intake.settings.resume_mapping_model,
                    )
                else:
                    mapping.update(
                        provider="bailian",
                        model=self.intake.settings.resume_mapping_model,
                    )
            finished = self._finish(attempt, owner, result)
        except CloudError as error:
            if error.code == "CLOUD_LEASE_ENDED":
                return "deferred"
            if error.code == "CLOUD_CONFIGURATION":
                reason = "百炼岗位解析未配置。"
            elif extracted:
                reason = "已保留岗位原文，百炼字段映射未完成，可稍后重试。"
            else:
                reason = "百炼未能完成岗位原文转写，可查看原件并重试。"
            return self._fail(attempt, owner, error.code, reason)
        except JobMappingError:
            return self._fail(
                attempt,
                owner,
                "STRUCTURE_INVALID",
                "已保留岗位原文，岗位映射结果未通过校验，可重试解析。",
            )
        except JobParseError as error:
            return self._fail(attempt, owner, error.code, str(error))
        except (MissingSetting, *OBJECT_STORAGE_ERRORS):
            return self._fail(
                attempt,
                owner,
                "SOURCE_UNAVAILABLE",
                "暂时无法读取岗位原件，可稍后重试。",
            )
        except (BusinessError, SQLAlchemyError) as error:
            logger.warning(
                "Job attempt %d deferred error_type=%s",
                attempt.id,
                type(error).__name__,
            )
            return "deferred"
        except Exception as error:  # noqa: BLE001 - Record unexpected worker failures without logging source data.
            logger.error(
                "Job attempt %d failed after_extraction=%s error_type=%s",
                attempt.id,
                extracted,
                type(error).__name__,
            )
            return self._fail(
                attempt,
                owner,
                "STRUCTURE_FAILED" if extracted else "EXTRACTION_FAILED",
                "已保留岗位原文，结构化解析未完成，可重试解析。"
                if extracted
                else "未能提取岗位原文，请核对文件后重试。",
            )
        return "succeeded" if finished else "deferred"

    def _fail(self, attempt, owner, code, reason):
        with search_transaction(self.intake.write_engine) as conn:
            dao = JobDAO(conn)
            if dao.get(attempt.job_id, lock=True) is None:
                return "deferred"
            written = dao.finish_task(
                attempt.id,
                owner,
                database_now(conn),
                failure_code=code,
                failure_reason=reason,
            )
        return "failed" if written else "deferred"

    def _finish(self, attempt, owner, result) -> bool:
        with search_transaction(self.intake.write_engine) as conn:
            dao = JobDAO(conn)
            head = dao.get(attempt.job_id, lock=True)
            if head is None:
                return False
            publish = (
                head.current_input_id == attempt.input_id
                and head.facts_token == attempt.facts_token
                and head.status == JobStatus.PARSING
                and result.snapshot["quality_status"] != JobQualityStatus.BLOCKED
            )
            if result.snapshot["quality_status"] != JobQualityStatus.BLOCKED:
                parsed = result.snapshot["parsed_json"]
                resolve_job_fields(
                    conn,
                    result.profile,
                    result.details,
                    industry_names=tuple(
                        item.get("value") or item["quote"]
                        for item in parsed["evidence"].get("industry_name", ())
                    ),
                )
                parsed["profile"] = snapshot_value(result.profile)
                parsed["details"] = snapshot_value(result.details)
            if (
                head.parse_snapshot_id is not None
                and head.current_input_id == attempt.input_id
                and result.snapshot["quality_status"] != JobQualityStatus.BLOCKED
            ):
                previous = dao.snapshot(head.parse_snapshot_id, job_id=head.id)
                if previous is not None and previous.input_id == attempt.input_id:
                    result.snapshot["parsed_json"]["archive_review"] = "pending"
                    publish = False
            if not dao.finish_task(
                attempt.id, owner, database_now(conn), **result.snapshot
            ):
                return False
            if publish:
                if head.parse_snapshot_id is None and result.recruiting:
                    dao.update_recruiting(
                        head.id,
                        dao.get(head.id).change_token,
                        owner,
                        status=JobStatus.DRAFT,
                        open_headcount=result.recruiting.get("open_headcount"),
                        headcount_change_note=result.recruiting.get(
                            "headcount_change_note"
                        ),
                    )
                    write_operation_log(
                        conn,
                        "job",
                        head.id,
                        action="initialize_recruiting",
                        reason="从首次接入的原文初始化当前缺口信息",
                        actor=owner,
                    )
                materialize_current(
                    dao,
                    head.id,
                    attempt.id,
                    owner,
                    fields=result.profile,
                    details=result.details,
                )
            return True

    def recover(self, limit: int, max_attempts: int) -> dict[str, int]:
        with self.engine.connect() as conn:
            expired = JobDAO(conn).expired_tasks(database_now(conn), limit)
        counters = {"expired": 0, "retried": 0}
        t = job_parse_snapshot.c
        for attempt in expired:
            with search_transaction(self.intake.write_engine) as conn:
                dao = JobDAO(conn)
                if dao.get(attempt.job_id, lock=True) is None:
                    continue
                if not dao.expire_task(
                    attempt.id, database_now(conn), self.intake.actor
                ):
                    continue
                counters["expired"] += 1
                latest = conn.scalar(
                    select(t.id)
                    .where(
                        t.job_id == attempt.job_id,
                        t.batch_type == ParseBatchType.JOB,
                        t.input_id == attempt.input_id,
                        t.is_deleted == 0,
                    )
                    .order_by(t.attempt_no.desc())
                    .limit(1)
                    .with_for_update()
                )
                if attempt.attempt_no < max_attempts and latest == attempt.id:
                    dao.retry_parse(
                        attempt.input_id,
                        self.intake.parser_version,
                        self.intake.actor,
                    )
                    counters["retried"] += 1
        return counters

    def cleanup_cloud(self, limit: int) -> dict[str, int]:
        if self.cloud is None:
            return {"deleted": 0, "deferred": 0}
        return self.cloud.cleanup(limit)
