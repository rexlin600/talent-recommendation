"""Keep original job files and register each import unit before parsing."""

import logging
import mimetypes
from contextlib import contextmanager
from dataclasses import dataclass, replace
from hashlib import sha256
from pathlib import PurePosixPath
from typing import BinaryIO
from uuid import uuid4

from sqlalchemy import func, select, text
from sqlalchemy.exc import SQLAlchemyError

from app.cli.object_storage_cli import ObjectStore
from app.common.constants.job_constants import (
    JOB_CLOUD_PARSER_VERSION,
    JOB_PARSE_LEASE_SECONDS,
)
from app.common.constants.resume_parser_constants import IMAGE_SUFFIXES
from app.common.constants.storage_constants import OBJECT_STORAGE_ERRORS
from app.common.enums.job_enums import JobIngestMethod, JobParseStatus
from app.common.util.database_util import database_now
from app.core.search.events import search_transaction
from app.dao.job.archive import JobDAO
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError, MissingSetting
from app.models.job import (
    job,
    job_parse_snapshot,
)
from app.models.parsing import ParseBatchType
from app.services.job.document import MAX_JOB_FILE_BYTES
from app.services.job.extraction import CLOUD_DOCUMENT_SUFFIXES
from app.services.job.parsing import (
    PARSER_VERSION,
    JobDocument,
    JobParseError,
    extract_job_documents,
)

logger = logging.getLogger(__name__)

MAX_BATCH_BYTES = 64 * 1024 * 1024
MAX_BATCH_FILES = 10
MAX_BATCH_ITEMS = 500
SPREADSHEETS = {".csv", ".xlsx"}
EXTENSIONS = (
    SPREADSHEETS
    | {f".{suffix}" for suffix in IMAGE_SUFFIXES | CLOUD_DOCUMENT_SUFFIXES}
    | {
        ".txt",
        ".md",
        ".markdown",
        ".pdf",
        ".docx",
        ".htm",
        ".html",
        ".xml",
        ".eml",
        ".mht",
        ".mhtml",
    }
)


@dataclass(frozen=True)
class _Upload:
    stream: BinaryIO
    name: str
    extension: str
    digest: str
    size: int
    units: list[JobDocument | None]


def _uploads(files):
    if not 1 <= len(files) <= MAX_BATCH_FILES:
        raise BusinessError(ErrorCode.RESOURCE_LIMIT, "每批可上传 1 至 10 个岗位文件。")
    total_bytes = total_items = 0
    prepared = []
    for file in files:
        name = PurePosixPath((file.filename or "").replace("\\", "/")).name
        extension = PurePosixPath(name).suffix.lower()
        if extension not in EXTENSIONS or len(name) > 256:
            raise BusinessError(
                ErrorCode.INVALID_REQUEST,
                "请选择支持的岗位文档、表格、网页、邮件或图片，文件名最多 256 个字符。",
            )
        file.file.seek(0)
        content = file.file.read(MAX_JOB_FILE_BYTES + 1)
        size = len(content)
        total_bytes += size
        if size > MAX_JOB_FILE_BYTES or total_bytes > MAX_BATCH_BYTES:
            raise BusinessError(
                ErrorCode.RESOURCE_LIMIT, "每个文件最多 16 MiB，每批最多 64 MiB。"
            )
        units = [None]
        if extension in SPREADSHEETS:
            try:
                units = extract_job_documents(content, name)
            except JobParseError:
                # Keep the original and let the worker record the extraction error on its item.
                pass
        total_items += len(units)
        if total_items > MAX_BATCH_ITEMS:
            raise BusinessError(ErrorCode.RESOURCE_LIMIT, "每批最多导入 500 条岗位。")
        file.file.seek(0)
        prepared.append(
            _Upload(
                file.file, name, extension, sha256(content).hexdigest(), size, units
            )
        )
    return prepared


class JobIntake:
    def __init__(self, engine, settings, store=None):
        self.engine = engine
        # Parent-row locks serialize writes. READ COMMITTED avoids unrelated job gap locks.
        self.write_engine = engine.execution_options(isolation_level="READ COMMITTED")
        self.settings = settings
        self.store = store if store is not None else ObjectStore(settings)
        self.actor = settings.resume_actor

    @property
    def parser_version(self) -> str:
        if self.settings.job_parser_cloud_active:
            return JOB_CLOUD_PARSER_VERSION
        return PARSER_VERSION

    def paste(self, request_key: str, text: str) -> dict[str, str]:
        with search_transaction(self.write_engine) as conn:
            receipt = JobDAO(conn).ingest(
                "text-paste",
                request_key,
                "1",
                sha256(text.encode()).hexdigest(),
                JobIngestMethod.MANUAL,
                self.parser_version,
                self.actor,
                jd_text=text,
                source_locator={"format": "paste"},
            )
        return {key: str(value) for key, value in receipt.items()}

    @contextmanager
    def _serialize_import(self, batch_key: str):
        # The batch key uses a PAD SPACE collation. Match it when naming the advisory lock.
        key = f"{self.engine.url.database}\0{batch_key.rstrip(' ')}"
        name = "job-import:" + sha256(key.encode()).hexdigest()[:52]
        with self.write_engine.connect() as conn:
            acquired = False
            try:
                with search_transaction(conn):
                    acquired = (
                        conn.scalar(text("SELECT GET_LOCK(:name, 3)"), {"name": name})
                        == 1
                    )
                    if not acquired:
                        raise BusinessError(
                            ErrorCode.VERSION_CONFLICT,
                            "此导入批次正在登记，请稍后重试。",
                            retryable=True,
                        )
                    yield conn
            finally:
                if acquired and not conn.invalidated:
                    try:
                        released = conn.scalar(
                            text("SELECT RELEASE_LOCK(:name)"), {"name": name}
                        )
                        if released != 1:
                            conn.invalidate()
                    except SQLAlchemyError:
                        conn.invalidate()

    def upload_batch(self, batch_key: str, files) -> dict:
        if not batch_key.strip():
            raise BusinessError(ErrorCode.INVALID_REQUEST, "导入批次键不能为空。")
        uploads = _uploads(files)
        stored = []
        complete = False
        try:
            with self._serialize_import(batch_key) as conn:
                dao = JobDAO(conn)
                existing = dao.import_batch_by_key(batch_key)
                if existing is not None:
                    batch_id = existing.id
                    previous = self._batch_items(conn, batch_id, first_attempt=True)
                    expected = [
                        (number, unit, file.name, file.digest)
                        for number, file in enumerate(uploads, 1)
                        for unit in range(1, len(file.units) + 1)
                    ]
                    found = [
                        (
                            (r.source_locator or {}).get("file_ordinal"),
                            (r.source_locator or {}).get("unit_ordinal"),
                            r.file_name,
                            r.sha256,
                        )
                        for r in previous
                    ]
                    if expected != found:
                        raise BusinessError(
                            ErrorCode.VERSION_CONFLICT,
                            "批次键已绑定一组不同的岗位文件。",
                        )
                else:
                    submitted_at = database_now(conn)
                    batch_id = dao.create_import_batch(
                        batch_key, submitted_at, self.actor
                    )
                    for ordinal, file in enumerate(uploads, 1):
                        self._register_file(
                            dao, batch_id, batch_key, ordinal, file, stored
                        )
                complete = True
        except (
            BusinessError,
            SQLAlchemyError,
            MissingSetting,
            *OBJECT_STORAGE_ERRORS,
        ) as error:
            # Once commit is attempted, a lost acknowledgement cannot prove rollback.
            if not complete:
                for key in stored:
                    try:
                        self.store.delete(key)
                    except (MissingSetting, *OBJECT_STORAGE_ERRORS):
                        logger.warning("Unable to remove a job upload after rollback")
            if isinstance(error, (MissingSetting, *OBJECT_STORAGE_ERRORS)):
                raise BusinessError(
                    ErrorCode.DEPENDENCY_UNAVAILABLE,
                    "岗位原件存储暂不可用。",
                    retryable=True,
                ) from None
            raise
        return self.batch(batch_id)

    def _register_file(self, dao, batch_id, batch_key, ordinal, file, stored):
        key = f"jobs/originals/{uuid4().hex}{file.extension}"
        stored.append(key)
        self.store.put(key, file.stream, file.size)
        for unit, document in enumerate(file.units, 1):
            locator = {"file_ordinal": ordinal, "unit_ordinal": unit}
            if document is not None:
                locator.update({"extraction_method": "native", **document.locator})
                document = replace(document, locator=locator)
            dao.ingest(
                "file-upload",
                f"import:{batch_key}:{ordinal}:{unit}",
                "1",
                file.digest,
                JobIngestMethod.FILE,
                self.parser_version,
                self.actor,
                batch_id=batch_id,
                source_locator=locator,
                file_id=key,
                file_name=file.name,
                mime_type=mimetypes.guess_type(file.name)[0]
                or "application/octet-stream",
                file_extension=file.extension[1:],
                size_bytes=file.size,
                jd_text=document.raw_text if document is not None else None,
                structured_content=(
                    document.extraction_metadata() if document is not None else None
                ),
            )

    @staticmethod
    def _batch_items(conn, batch_id, *, first_attempt=False):
        t, j = job_parse_snapshot.c, job.c
        selected = select(
            t.job_id.label("job_id"),
            t.input_id,
            func.max(t.attempt_no).label("attempt_no"),
        ).where(
            t.parse_task_id == batch_id,
            t.batch_type == ParseBatchType.JOB,
            t.is_deleted == 0,
        )
        if first_attempt:
            selected = selected.where(t.attempt_no == 1)
        selected = selected.group_by(t.job_id, t.input_id).subquery()
        query = (
            select(
                t.id,
                j.id.label("job_id"),
                t.input_id.label("source_id"),
                t.attempt_no,
                t.status,
                t.failure_code,
                t.failure_reason,
                t.file_name,
                t.source_locator,
                t.sha256,
                t.quality_status,
            )
            .select_from(job_parse_snapshot)
            .join(
                selected,
                (selected.c.job_id == t.job_id)
                & (selected.c.input_id == t.input_id)
                & (selected.c.attempt_no == t.attempt_no),
            )
            .join(job, j.id == t.job_id)
            .where(
                t.batch_type == ParseBatchType.JOB,
                t.parse_task_id == batch_id,
                t.is_deleted == 0,
                j.tenant_id == 0,
                j.is_deleted == 0,
            )
            .order_by(t.input_id)
        )
        return list(conn.execute(query).mappings())

    @staticmethod
    def _summary(row, items):
        counts = dict.fromkeys((status.name.lower() for status in JobParseStatus), 0)
        for item in items:
            counts[JobParseStatus(item.status).name.lower()] += 1
        return {
            "id": str(row.id),
            "batch_key": row.batch_key,
            "label": row.label,
            "created_at": row.created_at,
            "counts": counts,
        }

    def batch(self, batch_id: int) -> dict:
        with self.engine.connect() as conn:
            row = JobDAO(conn).import_batch(batch_id)
            if row is None:
                raise BusinessError(ErrorCode.NOT_FOUND, "找不到岗位导入批次。")
            items = self._batch_items(conn, batch_id)
            return self._summary(row, items) | {
                "items": [
                    {
                        "id": str(item.id),
                        "job_id": str(item.job_id),
                        "source_id": str(item.source_id),
                        "file_name": item.file_name,
                        "attempt_no": item.attempt_no,
                        "status": item.status,
                        "failure_code": item.failure_code,
                        "failure_reason": item.failure_reason,
                        "snapshot_id": str(item.id)
                        if item.status == JobParseStatus.SUCCEEDED
                        else None,
                        "quality_status": item.quality_status,
                    }
                    for item in items
                ],
            }

    def list_batches(self, page_no: int, page_size: int) -> dict:
        with self.engine.connect() as conn:
            rows, total = JobDAO(conn).list_import_batches(
                (page_no - 1) * page_size, page_size
            )
            return {
                "items": [
                    self._summary(row, self._batch_items(conn, row.id)) for row in rows
                ],
                "total": total,
                "page_no": page_no,
                "page_size": page_size,
            }

    @staticmethod
    def _source(dao, job_id, source_id):
        source = dao.read_source(source_id)
        if source is None or source.job_id != job_id:
            raise BusinessError(ErrorCode.NOT_FOUND, "找不到该岗位的来源。")
        return source

    def retry(self, job_id: int, source_id: int) -> dict:
        with search_transaction(self.write_engine) as conn:
            dao = JobDAO(conn)
            if dao.get(job_id, lock=True) is None:
                raise BusinessError(ErrorCode.NOT_FOUND, "找不到岗位。")
            dao.require_archive_editable(job_id)
            source = self._source(dao, job_id, source_id)
            if source.file_id is None and not source.jd_text:
                raise BusinessError(
                    ErrorCode.INVALID_REQUEST, "此来源没有可重新解析的岗位正文或文件。"
                )
            task_id = dao.retry_parse(source_id, self.parser_version, self.actor)
            batch_id = dao.batch_for_snapshot(task_id)
        return {
            "task_id": str(task_id),
            "source_id": str(source_id),
            "job_id": str(job_id),
            "batch_id": str(batch_id) if batch_id is not None else None,
        }

    def original(self, job_id: int, source_id: int) -> tuple[bytes, str]:
        with self.engine.connect() as conn:
            source = self._source(JobDAO(conn), job_id, source_id)
        if source.file_id is None:
            if not source.jd_text:
                raise BusinessError(ErrorCode.NOT_FOUND, "此来源没有可下载的岗位原件。")
            return source.jd_text.encode(), "岗位描述.txt"
        try:
            return self.read_original(source), source.file_name or "岗位原件"
        except FileNotFoundError:
            raise BusinessError(ErrorCode.NOT_FOUND, "岗位原件已不可用。") from None
        except JobParseError as error:
            raise BusinessError(ErrorCode.DEPENDENCY_UNAVAILABLE, str(error)) from None
        except (MissingSetting, *OBJECT_STORAGE_ERRORS):
            raise BusinessError(
                ErrorCode.DEPENDENCY_UNAVAILABLE, "岗位原件暂不可用。", retryable=True
            ) from None

    def read_original(self, source) -> bytes:
        content = self.store.read(source.file_id, MAX_JOB_FILE_BYTES + 1)
        if len(content) > MAX_JOB_FILE_BYTES:
            raise JobParseError("FILE_LIMIT")
        if sha256(content).hexdigest() != source.sha256:
            raise JobParseError("DIGEST_MISMATCH")
        return content

    def kick(self, *, batch_id=None, task_id=None):
        from app.services.job.worker import JobWorker

        limit = 1 if task_id is not None else MAX_BATCH_ITEMS
        try:
            JobWorker(self).dispatch(
                limit, JOB_PARSE_LEASE_SECONDS, batch_id=batch_id, task_id=task_id
            )
        except SQLAlchemyError as error:
            logger.warning(
                "Job import remains queued error_type=%s", type(error).__name__
            )
