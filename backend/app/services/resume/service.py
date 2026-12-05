import json
import logging
from concurrent.futures import FIRST_COMPLETED, Future, ThreadPoolExecutor, wait
from contextvars import copy_context
from hashlib import sha256
from pathlib import PurePath
from threading import Event, Lock
from uuid import uuid4

from cryptography.fernet import InvalidToken
from sqlalchemy import Engine
from sqlalchemy.exc import SQLAlchemyError

from app.cli.object_storage_cli import ObjectStore
from app.common.constants.resume_constants import MAX_PARSE_WORKERS, UPLOAD_MAX_BYTES
from app.common.constants.resume_parser_constants import HTML_SUFFIXES, MAX_MARKUP
from app.common.constants.storage_constants import OBJECT_STORAGE_ERRORS
from app.common.util.database_util import database_lock
from app.common.util.file_util import original_key
from app.common.util.resume_crypto_util import structured_source_cipher
from app.common.util.resume_file_util import (
    SourceText,
    decode_text,
    detect_format,
    html_source,
    mail_text,
)
from app.core.config import Settings
from app.core.task.job_logging import log_job_step
from app.dao.resume import ResumeDAO
from app.exception.errors import MissingSetting
from app.exception.resume_errors import ParseFailure
from app.schemas.resume.parsing import ParseOutcome
from app.schemas.resume.response import ParseSource
from app.services.resume.archive import ArchiveService
from app.services.resume.export import ExportService
from app.services.resume.intake import IntakeService
from app.services.resume.parsing import Parser

logger = logging.getLogger(__name__)
PARSE_QUEUE_POLL_SECONDS = 1


class ResumeService:
    """Web operations and the shared parse pool used by the task executor."""

    def __init__(self, engine: Engine, settings: Settings, store=None):
        self.engine = engine
        self.settings = settings
        self._store = store if store is not None else ObjectStore(settings)
        self.archive = ArchiveService(engine, settings, settings.resume_actor)
        self.intake = IntakeService(engine, settings, self._store)
        self.export_service = ExportService(engine, settings, self._store, self.archive)
        self.parser = Parser(settings, engine)
        self._pool = ThreadPoolExecutor(
            max_workers=MAX_PARSE_WORKERS, thread_name_prefix="resume-parse"
        )
        self._dispatcher = ThreadPoolExecutor(
            max_workers=1, thread_name_prefix="resume-dispatch"
        )
        self._dispatch: Future[dict[str, int]] | None = None
        self._dispatch_lock = Lock()
        self._closing = Event()

    def __getattr__(self, name: str):
        if name in {
            "search",
            "detail",
            "attempts",
            "evidence",
            "save_profile",
            "confirm",
            "set_identity_match_permission",
            "recheck_talent",
            "reject_match_candidate",
            "retain_review",
            "invalidate",
            "link_talent",
            "talent_options",
            "retry",
            "cancel",
        }:
            return getattr(self.archive, name)
        if name in {
            "admit_upload",
            "upload_batch",
            "batches",
            "batch",
            "paste",
            "ingest_structured",
            "original",
            "recover_intake",
        }:
            return getattr(self.intake, name)
        if name in {
            "create_export",
            "exports",
            "export",
            "retry_export",
            "download_export",
            "dispatch_exports",
        }:
            return getattr(self.export_service, name)
        raise AttributeError(name)

    def parse_source(
        self,
        resume_id: str,
        task_id: str,
        *,
        mask_contacts: bool = False,
    ) -> ParseSource:
        return self.archive.parse_source(
            resume_id,
            task_id,
            mask_contacts=mask_contacts,
            original_source=self._html_source_attachment,
        )

    def _html_source_attachment(
        self, record, *, read_limit=MAX_MARKUP
    ) -> SourceText | None:
        extension = (
            (
                record.get("file_extension")
                or PurePath(record.get("file_name") or "").suffix
            )
            .lower()
            .lstrip(".")
        )
        if (
            not record["file_id"]
            or extension not in HTML_SUFFIXES | {"mht", "mhtml"}
            or (record.get("size_bytes") or 0) > read_limit
        ):
            return None
        key = original_key(record["file_id"], self.settings.resume_object_prefix)
        try:
            blob = self._store.read(key, read_limit + 1)
            if len(blob) > read_limit or sha256(blob).hexdigest() != record.get(
                "sha256"
            ):
                return None
            detected = detect_format(blob, extension)
            if detected.kind == "html":
                return html_source(decode_text(blob[:MAX_MARKUP], sniff=True))
            if detected.kind == "email" and detected.suffix in {"mht", "mhtml"}:
                return mail_text(blob)
            return None
        except (*OBJECT_STORAGE_ERRORS, MissingSetting, ParseFailure):
            return None

    def close(self) -> None:
        with self._dispatch_lock:
            self._closing.set()
        self._dispatcher.shutdown(wait=True)
        self._pool.shutdown(wait=True)
        self.engine.dispose()

    def schedule_parse_dispatch(self, limit: int, lease_seconds: int) -> dict[str, int]:
        with self._dispatch_lock:
            if self._closing.is_set():
                log_job_step("Resume parse dispatch skipped reason=executor_stopping")
                return {"started": 0}
            if self._dispatch is not None and not self._dispatch.done():
                log_job_step(
                    "Resume parse dispatch skipped reason=dispatch_already_running"
                )
                return {"started": 0}
            dispatch_context = copy_context()
            self._dispatch = self._dispatcher.submit(
                dispatch_context.run, self.dispatch_parse, limit, lease_seconds
            )
            dispatch = self._dispatch
        dispatch.add_done_callback(
            lambda finished: dispatch_context.run(self._log_parse_dispatch, finished)
        )
        return {"started": 1}

    @staticmethod
    def _log_parse_dispatch(dispatch: Future[dict[str, int]]) -> None:
        try:
            counts = dispatch.result()
        except Exception:  # noqa: BLE001 — never log résumé contents or SQL arguments
            log_job_step("Resume parse dispatch background work failed")
            logger.error("Resume parse dispatch did not complete.")
            return
        message = "Resume parse dispatch claimed=%d completed=%d failed_writebacks=%d"
        values = counts["claimed"], counts["completed"], counts["failed_writebacks"]
        log_job_step(message, *values)
        if counts["claimed"]:
            logger.info(message, *values)

    def dispatch_parse(self, limit: int, lease_seconds: int) -> dict[str, int]:
        counts = {"claimed": 0, "completed": 0, "failed_writebacks": 0}
        capacity = min(limit, MAX_PARSE_WORKERS)
        log_job_step(
            "Resume parse dispatch background work started capacity=%d lease_seconds=%d",
            capacity,
            lease_seconds,
        )
        if capacity < 1 or self._closing.is_set():
            log_job_step(
                "Resume parse dispatch skipped reason=no_capacity_or_executor_stopping"
            )
            return counts
        active: dict[Future[bool], int] = {}
        with database_lock(self.engine, "resume-parse-dispatch") as acquired:
            if not acquired:
                log_job_step(
                    "Resume parse dispatch skipped reason=dispatcher_lock_busy"
                )
                return counts
            try:
                while True:
                    if not self._closing.is_set() and len(active) < capacity:
                        with self.engine.connect() as connection:
                            dao = ResumeDAO(connection)
                            # Attempts left by a stopped executor keep their slots
                            # until recovery. Our futures reserve their own slots.
                            occupied = len(active) + dao.running_task_count(
                                tuple(active.values())
                            )
                            candidates = (
                                dao.pending_tasks(capacity - occupied)
                                if occupied < capacity
                                else ()
                            )
                        for task in candidates:
                            if self._closing.is_set():
                                break
                            owner = uuid4().hex
                            record = self.archive.claim(
                                task["resume_id"], task["id"], owner, lease_seconds
                            )
                            if record is not None:
                                future = self._pool.submit(
                                    copy_context().run,
                                    self._parse_one,
                                    record,
                                    task["id"],
                                    owner,
                                )
                                active[future] = task["id"]
                                counts["claimed"] += 1
                    if not active:
                        break
                    # Check for new uploads or due retries when slots are idle.
                    poll = (
                        PARSE_QUEUE_POLL_SECONDS
                        if len(active) < capacity and not self._closing.is_set()
                        else None
                    )
                    done, _ = wait(active, timeout=poll, return_when=FIRST_COMPLETED)
                    for future in done:
                        active.pop(future)
                        key = "completed" if future.result() else "failed_writebacks"
                        counts[key] += 1
            finally:
                # A cancelled attempt may still have a live worker.
                wait(active)
        return counts

    def _parse_one(self, record, task_id: int, owner: str) -> bool:
        log_job_step("Resume parse attempt started task_id=%d", task_id)

        def checkpoint(source: SourceText, version: str) -> bool:
            if (record.get("credentials") or {}).get("inputKind") == "paste" and (
                raw := record.get("reusable_raw_text")
            ):
                source = SourceText(raw, source.warnings)
            return self.archive.checkpoint_source(
                record["id"], task_id, owner, source, version
            )

        try:
            outcome = self._parse_record(record, task_id, on_extracted=checkpoint)
            return self._finish_parse_attempt(record, task_id, owner, outcome)
        except SQLAlchemyError:
            log_job_step(
                "Resume parse attempt writeback unavailable task_id=%d", task_id
            )
            logger.warning(
                "Resume parse DB writeback unavailable; lease recovery will check it."
            )
            return False
        except Exception:  # noqa: BLE001 — do not emit uploaded content or exception arguments
            log_job_step(
                "Resume parse attempt failed task_id=%d reason=internal", task_id
            )
            logger.error(
                "Resume parse worker encountered an unexpected internal failure."
            )
            try:
                return self._finish_parse_attempt(
                    record,
                    task_id,
                    owner,
                    ParseOutcome(
                        failure_code="INTERNAL",
                        failure_reason="解析暂时不可用，可重试",
                        transient=True,
                    ),
                )
            except SQLAlchemyError:
                log_job_step(
                    "Resume parse attempt writeback unavailable task_id=%d", task_id
                )
                return False

    def _finish_parse_attempt(
        self, record, task_id: int, owner: str, outcome: ParseOutcome
    ) -> bool:
        written = self.archive.finish(
            record["id"], task_id, owner, record["revision"], outcome
        )
        log_job_step(
            "Resume parse attempt result task_id=%d parsed=%d written=%d",
            task_id,
            not outcome.failure_code and outcome.profile is not None,
            written,
        )
        return written

    def _parse_record(self, record, task_id: int, *, on_extracted=None) -> ParseOutcome:
        blob = None
        callbacks = {"on_extracted": on_extracted} if on_extracted is not None else {}
        if record.get("reusable_raw_text") and record["structured_content"] is None:
            original = self._html_source_attachment(record, read_limit=UPLOAD_MAX_BYTES)
            if original and original.html_observations:
                return self.parser.parse(
                    record, task_id, None, restored_html=original, **callbacks
                )
        if record["file_id"] and not record.get("reusable_raw_text"):
            key = original_key(record["file_id"], self.settings.resume_object_prefix)
            try:
                blob = self._store.read(key, UPLOAD_MAX_BYTES + 1)
            except FileNotFoundError:
                return ParseOutcome(
                    failure_code="ORIGINAL_MISSING",
                    failure_reason="原件已不存在，请重新接入",
                )
            except (*OBJECT_STORAGE_ERRORS, MissingSetting):
                return ParseOutcome(
                    failure_code="STORAGE",
                    failure_reason="原件暂时无法读取，可重试",
                    transient=True,
                )
            if len(blob) > UPLOAD_MAX_BYTES:
                return ParseOutcome(
                    failure_code="FILE_TOO_LARGE", failure_reason="原件超过 50 MiB"
                )
        content = record["structured_content"]
        if isinstance(content, dict) and "encryptedProfile" in content:
            try:
                cipher = structured_source_cipher(self.settings.resume_data_key)
                record = dict(record) | {
                    "structured_content": json.loads(
                        cipher.decrypt(content["encryptedProfile"].encode("ascii"))
                    )
                }
            except (ValueError, InvalidToken, MissingSetting):
                return ParseOutcome(
                    failure_code="SOURCE_UNREADABLE",
                    failure_reason="结构化原文无法解密",
                )
        return self.parser.parse(record, task_id, blob, **callbacks)

    def recover_parse(self, limit: int, max_attempts: int) -> dict[str, int]:
        counts = self.archive.recover(limit, max_attempts)
        from app.services.resume.archive_semantics_review import (
            recover_archive_semantic_reviews,
        )

        recover_archive_semantic_reviews(
            self.engine, self.settings.resume_actor, limit=min(3, limit)
        )
        return counts

    def cleanup_cloud(self, limit: int) -> dict[str, int]:
        return self.parser.cleanup(limit)
