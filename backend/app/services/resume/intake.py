from collections.abc import Sequence
from contextlib import contextmanager
from datetime import UTC, datetime, timedelta
from hashlib import sha256
from html import escape
from io import BytesIO
from itertools import islice
from logging import getLogger
from mimetypes import guess_type
from pathlib import PurePath
from re import fullmatch
from uuid import UUID

from fastapi import UploadFile
from fastapi.responses import HTMLResponse, PlainTextResponse, Response
from sqlalchemy import Engine, func, select
from sqlalchemy.exc import SQLAlchemyError

from app.common.constants.resume_constants import (
    RESUME_DOMAIN,
    RESUME_INTAKE_LOCK,
    UPLOAD_MAX_FILES,
)
from app.common.constants.resume_parser_constants import (
    EMAIL_SUFFIXES,
    HTML_SUFFIXES,
    LOCAL_VERSION,
    MAX_MARKUP,
    MAX_MIME,
    TEXT_SUFFIXES,
)
from app.common.constants.storage_constants import OBJECT_STORAGE_ERRORS
from app.common.enums.resume_enums import IngestMethod, ResumeChannel, ResumeStatus
from app.common.util.database_util import database_lock, database_now
from app.common.util.datetime_util import api_time, database_time
from app.common.util.download_util import attachment, open_stored_file
from app.common.util.file_util import original_key
from app.common.util.resume_crypto_util import structured_source_cipher
from app.common.util.resume_file_util import decode_text, docx_text, mail_text
from app.common.util.resume_response_util import (
    talent_construction_path,
    talent_outcome,
)
from app.common.util.resume_source_util import raw_parse_snapshot
from app.common.util.resume_upload_util import (
    UPLOAD_OBJECT_ID_PREFIX,
    IncomingFile,
    describe_upload,
    intake_file_id,
    upload_has_changed,
)
from app.common.util.value_util import canonical, fingerprint
from app.core.config import Settings
from app.core.task.job_logging import log_job_step
from app.dao.resume.archive import ResumeDAO
from app.dao.system.operations import write_operation_log
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.exception.resume_errors import ParseFailure
from app.models.parsing import ParseBatchType
from app.models.resume import (
    resume,
    resume_archive_source,
    resume_archive_state,
    resume_parse_task,
)
from app.models.talent import talent_resume
from app.schemas.common.request import PageRequest
from app.schemas.common.response import Page
from app.schemas.resume.request import (
    IntakeMetadata,
    PastedResume,
    StructuredIntake,
)
from app.schemas.resume.response import (
    BatchDetail,
    BatchItem,
    BatchSummary,
    IntakeReceipt,
)

logger = getLogger(__name__)

NATIVE_PREVIEW_TYPES = {
    **dict.fromkeys(HTML_SUFFIXES, "text/html"),
    "pdf": "application/pdf",
    "jpg": "image/jpeg",
    "jpeg": "image/jpeg",
    "png": "image/png",
    "gif": "image/gif",
    "bmp": "image/bmp",
}
DOCUMENT_TEXT_PREVIEW_SUFFIXES = EMAIL_SUFFIXES | {"docx"}
TEXT_PREVIEW_SUFFIXES = TEXT_SUFFIXES | DOCUMENT_TEXT_PREVIEW_SUFFIXES | {"xml"}
PREVIEW_HEADERS = {
    "Cache-Control": "no-store",
    "Referrer-Policy": "no-referrer",
    "X-Content-Type-Options": "nosniff",
}
# These versioned exports reference public layout and icon assets separately.
HTML_PREVIEW_STYLES = (
    "https://yilie.oss-cn-beijing.aliyuncs.com/zpzs_crx_mv3/zpinResumeDetail.css "
    "https://yilie.oss-cn-beijing.aliyuncs.com/zpzs_crx_mv3/zpinResumeDetailV241114.css"
)
HTML_PREVIEW_ICONS = " ".join(
    f"https://fecdn{host}.zhaopin.cn/rd6_zhaopin_com/assets/" for host in range(1, 6)
)
HTML_PREVIEW_AVATARS = (
    "https://mypics.zhaopin.cn/avatar/ https://storage-public.zhaopin.cn/user/"
)
HTML_PREVIEW_POLICY = (
    f"sandbox; default-src 'none'; img-src data: {HTML_PREVIEW_ICONS} {HTML_PREVIEW_AVATARS}; "
    "font-src data:; "
    f"style-src 'unsafe-inline' {HTML_PREVIEW_STYLES}; base-uri 'none'; "
    "form-action 'none'; frame-ancestors 'self'; upgrade-insecure-requests"
)


def _generated_preview(content: str) -> HTMLResponse:
    return HTMLResponse(
        '<!doctype html><html lang="zh-CN"><head><meta charset="utf-8">'
        '<meta name="viewport" content="width=device-width,initial-scale=1">'
        "<title>简历原件预览</title>"
        "<style>"
        "body{margin:0 auto;max-width:64rem;padding:clamp(1rem,3vw,2rem);"
        "color:#243d39;background:#fff;font:1rem/1.6 system-ui,sans-serif;"
        "overflow-wrap:anywhere}"
        "h1{margin:0;font-size:1.25rem;line-height:1.35}"
        "a{color:#096d61}"
        "aside{padding:.5rem .75rem;border:1px solid #cfdfd7;border-radius:.375rem;"
        "background:#f3f7f5;color:#526963;font-size:.875rem}"
        "pre{white-space:pre-wrap;overflow-wrap:anywhere;font:inherit}"
        "</style></head>"
        f"<body><main>{content}</main></body></html>",
        headers=PREVIEW_HEADERS,
    )


BATCH_DOCUMENT_COLUMNS = (
    resume.c.id,
    resume.c.channel_code,
    resume.c.ingest_method,
    resume.c.source_key,
    resume.c.file_name,
    resume.c.size_bytes,
    resume.c.sha256,
    resume.c.credentials,
    resume.c.status,
    resume.c.is_deleted,
    resume.c.created_at,
    resume_archive_state.c.confirmed_at,
)


def _batch_receipt_query():
    return select(
        *BATCH_DOCUMENT_COLUMNS,
        talent_resume.c.talent_id,
        talent_resume.c.bind_method,
        talent_resume.c.bind_reason,
    ).select_from(
        resume_archive_source.outerjoin(
            talent_resume,
            (talent_resume.c.resume_id == resume.c.id)
            & (talent_resume.c.is_deleted == 0),
        )
    )


class IntakeService:
    def __init__(self, engine: Engine, settings: Settings, store):
        self.engine = engine
        self.settings = settings
        self.store = store
        self.actor = settings.resume_actor
        self._recovery_cursor: str | None = None

    def _register_document(
        self, connection, *, batch_key=None, batch_label=None, **values
    ) -> IntakeReceipt:
        dao = ResumeDAO(connection)
        record = dao.insert_document(actor=self.actor, **values)
        task = resume_parse_task.c
        task_id = connection.scalar(
            select(task.id)
            .where(
                task.resume_id == record["id"],
                task.is_deleted == 0,
                task.batch_type == ParseBatchType.RESUME,
            )
            .order_by(task.attempt_no)
            .limit(1)
            .with_for_update()
        )
        if record["is_deleted"]:
            return IntakeReceipt(
                resume_id=str(record["id"]), status=ResumeStatus.INVALID, replayed=True
            )
        replayed = task_id is not None or record["status"] != ResumeStatus.PENDING
        if not replayed:
            task_id = dao.next_attempt(
                record["id"], self.actor, batch_key=batch_key, batch_label=batch_label
            )
            write_operation_log(
                connection,
                RESUME_DOMAIN,
                record["id"],
                action="接入简历",
                actor=self.actor,
            )
        return IntakeReceipt(
            resume_id=str(record["id"]),
            task_id=str(task_id) if task_id else None,
            status=record["status"],
            replayed=replayed,
        )

    @contextmanager
    def admit_upload(self):
        with database_lock(self.engine, RESUME_INTAKE_LOCK) as acquired:
            if not acquired:
                raise BusinessError(ErrorCode.RESUME_UPLOAD_BUSY, retryable=True)
            yield

    def upload_batch(
        self, params: IntakeMetadata, files: Sequence[UploadFile]
    ) -> BatchDetail:
        if not 1 <= len(files) <= UPLOAD_MAX_FILES:
            raise BusinessError(ErrorCode.INVALID_REQUEST)
        incoming = [describe_upload(index, file) for index, file in enumerate(files, 1)]
        key = str(params.batch_key)
        manifest = fingerprint(
            [(file.name, file.size, file.digest) for file in incoming]
        )
        with self.engine.connect() as connection:
            previous = self._uploaded_documents(connection, key)
            created_at = (
                previous[0]["created_at"] if previous else database_now(connection)
            )

        if previous and "identity_match_allowed" not in params.model_fields_set:
            # A retry with omitted settings uses the original batch's matching policy.
            credentials = previous[0]["credentials"] or {}
            params = params.model_copy(
                update={
                    "identity_match_allowed": credentials.get(
                        "identityMatchAllowed", False
                    )
                }
            )

        previous_items = {self._ordinal(row): row for row in previous}
        for ordinal, row in previous_items.items():
            credentials = row["credentials"] or {}
            old_manifest = credentials.get("batchManifestSha256")
            if (
                row["channel_code"] != params.channel_code
                or row["ingest_method"] != params.ingest_method
                or credentials.get("sourceLabel") != params.source_label
                or credentials.get("identityMatchAllowed", False)
                != params.identity_match_allowed
                or (old_manifest is not None and old_manifest != manifest)
                or ordinal > len(incoming)
                or upload_has_changed(incoming[ordinal - 1], row)
            ):
                raise BusinessError(ErrorCode.RESUME_BATCH_CONFLICT)

        items = []
        accepted_ids = [row["id"] for row in previous]
        for file in incoming:
            if (before := previous_items.get(file.ordinal)) is not None:
                items.append(self._registered_item(before, replayed=True))
            elif file.error is not None:
                items.append(self._error_item(file, *file.error))
            else:
                item = self._accept_file(params, file, len(incoming), manifest)
                items.append(item)
                if item.resume_id is not None:
                    accepted_ids.append(int(item.resume_id))
        return BatchDetail(
            id=str(min(accepted_ids)) if accepted_ids else None,
            batch_key=params.batch_key,
            channel_code=params.channel_code,
            source_label=params.source_label,
            state="complete",
            file_count=len(incoming),
            accepted_count=sum(item.resume_id is not None for item in items),
            rejected_count=sum(item.error_code is not None for item in items),
            created_at=api_time(created_at),
            items=items,
        )

    @staticmethod
    def _error_item(file: IncomingFile, code: str, message: str) -> BatchItem:
        return BatchItem(
            ordinal=file.ordinal,
            file_name=file.name,
            error_code=code,
            error_message=message,
        )

    def _accept_file(
        self, params: IntakeMetadata, file: IncomingFile, count: int, manifest: str
    ) -> BatchItem:
        file_id = intake_file_id(str(params.batch_key), file)
        key = original_key(file_id, self.settings.resume_object_prefix)
        committed = False
        try:
            try:
                file.file.file.seek(0)
                self.store.put(key, file.file.file, file.size)
            except OBJECT_STORAGE_ERRORS:
                return self._error_item(
                    file, "STORAGE_UNAVAILABLE", "原件保存失败，可重试同一批次"
                )
            try:
                with self.engine.begin() as connection:
                    result = self._register_document(
                        connection,
                        channel_code=params.channel_code,
                        source_key=f"upload:{params.batch_key}:{file.ordinal}",
                        batch_key=f"upload:{params.batch_key}",
                        batch_label=params.source_label,
                        sha256=file.digest,
                        ingest_method=params.ingest_method,
                        file_id=file_id,
                        file_name=file.name,
                        mime_type=guess_type(file.name)[0]
                        or "application/octet-stream",
                        file_extension=PurePath(file.name)
                        .suffix.lower()
                        .removeprefix(".")[:32]
                        or None,
                        size_bytes=file.size,
                        identity_match_allowed=params.identity_match_allowed,
                        credentials={
                            "batchFileCount": count,
                            "batchManifestSha256": manifest,
                            "sourceLabel": params.source_label,
                            "identityMatchAllowed": params.identity_match_allowed,
                        },
                    )
                committed = True
            except SQLAlchemyError:
                logger.warning("简历上传登记失败，等待客户端重试")
                return self._error_item(
                    file, "UPLOAD_INTERRUPTED", "简历登记中断，可重试同一批次"
                )
            return BatchItem(
                ordinal=file.ordinal,
                file_name=file.name,
                resume_id=result.resume_id,
                status=result.status,
                replayed=result.replayed,
            )
        finally:
            if not committed:
                self._remove_unregistered(file_id)

    def _remove_unregistered(self, file_id: str) -> None:
        # A disconnect during COMMIT can report failure even after the row was saved.
        try:
            with self.engine.begin() as connection:
                registered = connection.scalar(
                    select(resume.c.id)
                    .where(resume.c.file_id == file_id)
                    .limit(1)
                    .with_for_update()
                )
            if registered is None:
                self.store.delete(
                    original_key(file_id, self.settings.resume_object_prefix)
                )
        except (*OBJECT_STORAGE_ERRORS, SQLAlchemyError):
            logger.warning("暂未清理未登记的简历原件，等待定时清理")

    def ingest_structured(self, body: StructuredIntake) -> IntakeReceipt:
        derived = {
            "basic": {"total_work_months", "work_start_year_inferred"},
            "intents": {"__all__": {"expected_city_code"}},
        }
        identity = body.profile.model_dump(mode="json", by_alias=True, exclude=derived)
        source = body.profile.model_dump(
            mode="json", by_alias=True, exclude=derived, exclude_unset=True
        )
        # Keep the structured source text under its original evidence keys.
        for document in (identity, source):
            basic = document.get("basic", {})
            for field in ("ethnicity", "currentLocation"):
                if (raw := basic.pop(f"{field}Raw", None)) is not None:
                    basic[field] = raw
            for intent in document.get("intents", []):
                if (raw := intent.pop("expectedCityRaw", None)) is not None:
                    intent["expectedCity"] = raw
        # Preserve replay for structured archives from before these optional fields existed.
        additions = {
            "basic": (
                "birthDay",
                "nativePlace",
                "politicalStatus",
                "sourceLocationNote",
                "workStartMonth",
            ),
            "education": ("coursework", "activityDescription", "isUnifiedAdmission"),
            "intents": (
                "workArrangement",
                "preferenceNote",
                "availableOn",
                "reportedOn",
                "nightShiftAcceptance",
                "rotatingShiftAcceptance",
                "travelAcceptance",
                "onSiteAssignmentAcceptance",
                "maxTravelDaysPerMonth",
            ),
            "certificates": ("credentialScope", "validityNote"),
            "languages": ("abilityName",),
            "awards": ("validUntil",),
            "evaluation": ("summary",),
        }
        for group, fields in additions.items():
            rows = (
                identity[group]
                if isinstance(identity[group], list)
                else [identity[group]]
            )
            for row in rows:
                for field in fields:
                    if row[field] is None:
                        del row[field]
        cipher = structured_source_cipher(self.settings.resume_data_key)
        encrypted = cipher.encrypt(canonical(source)).decode("ascii")
        with self.engine.begin() as connection:
            return self._register_document(
                connection,
                channel_code=body.channel_code,
                ingest_method=body.ingest_method,
                fetched_at=database_time(body.fetched_at),
                source_key=body.source_key,
                source_url=body.source_url,
                sha256=sha256(canonical(identity)).hexdigest(),
                structured_content={"encryptedProfile": encrypted},
                identity_match_allowed=body.identity_match_allowed,
            )

    def paste(self, body: PastedResume) -> IntakeReceipt:
        blob = body.text.encode("utf-8")
        digest = sha256(blob).hexdigest()
        source_key = f"paste:{body.request_key}"
        file_id = UPLOAD_OBJECT_ID_PREFIX + fingerprint([source_key, digest])
        metadata = {
            "channel_code": ResumeChannel.MANUAL,
            "source_key": source_key,
            "sha256": digest,
            "ingest_method": IngestMethod.UPLOAD,
            "file_id": file_id,
            "file_name": "粘贴简历.txt",
            "mime_type": "text/plain",
            "file_extension": "txt",
            "size_bytes": len(blob),
            "credentials": {"inputKind": "paste"},
            "identity_match_allowed": True,
        }
        key = original_key(file_id, self.settings.resume_object_prefix)
        with self.admit_upload():
            with self.engine.begin() as connection:
                accepted_digest = connection.scalar(
                    select(resume.c.sha256)
                    .where(
                        resume.c.channel_code == ResumeChannel.MANUAL,
                        resume.c.source_key == source_key,
                    )
                    .limit(1)
                )
                if accepted_digest is not None:
                    if accepted_digest != digest:
                        raise BusinessError(
                            ErrorCode.VERSION_CONFLICT, "这次粘贴请求已保存其他简历内容"
                        )
                    return self._register_document(connection, **metadata)
            committed = False
            try:
                try:
                    self.store.put(key, BytesIO(blob), len(blob))
                except OBJECT_STORAGE_ERRORS:
                    raise BusinessError(
                        ErrorCode.DEPENDENCY_RETRY,
                        "简历原文保存失败，可重试同一请求",
                        retryable=True,
                    ) from None
                with self.engine.begin() as connection:
                    result = self._register_document(connection, **metadata)
                    if not result.replayed and result.task_id is not None:
                        ResumeDAO(connection).add_snapshot(
                            int(result.task_id),
                            self.actor,
                            parser_version=LOCAL_VERSION,
                            raw_text=body.text,
                            parsed_json=raw_parse_snapshot(body.text, []),
                        )
                committed = True
                return result
            finally:
                if not committed:
                    self._remove_unregistered(file_id)

    @staticmethod
    def _batch_rows():
        # Only file intake sets both an original ID and this generated source key.
        return resume.c.file_id.is_not(None) & resume.c.source_key.like(
            "upload:" + "_" * 36 + ":%"
        )

    @classmethod
    def _uploaded_documents(cls, connection, key: str):
        return (
            connection.execute(
                _batch_receipt_query()
                .where(
                    cls._batch_rows(), resume.c.source_key.startswith(f"upload:{key}:")
                )
                .order_by(resume.c.id)
            )
            .mappings()
            .all()
        )

    @staticmethod
    def _ordinal(row) -> int:
        return int(row["source_key"].rsplit(":", 1)[1])

    @classmethod
    def _registered_item(cls, row, *, replayed: bool = False) -> BatchItem:
        deleted = row["is_deleted"]
        bound = (
            not deleted
            and row["status"] != ResumeStatus.INVALID
            and row.get("talent_id")
        )
        status = ResumeStatus.INVALID if deleted else row["status"]
        return BatchItem(
            ordinal=cls._ordinal(row),
            file_name=row["file_name"],
            resume_id=None if deleted else str(row["id"]),
            status=status,
            talent_id=str(row["talent_id"]) if bound else None,
            talent_outcome=talent_outcome(row.get("bind_reason")) if bound else None,
            talent_construction_path=talent_construction_path(
                status,
                row["confirmed_at"] is not None,
                row.get("bind_method"),
                row.get("bind_reason"),
            ),
            replayed=replayed,
        )

    @classmethod
    def _batch_detail(cls, key: str, rows) -> BatchDetail:
        first = rows[0]
        credentials = first["credentials"] or {}
        items = sorted(
            (cls._registered_item(row) for row in rows), key=lambda item: item.ordinal
        )
        count = credentials.get("batchFileCount") or len(items)
        return BatchDetail(
            id=str(first["id"]),
            batch_key=UUID(key),
            channel_code=first["channel_code"],
            source_label=credentials.get("sourceLabel"),
            state="complete",
            file_count=count,
            accepted_count=sum(item.resume_id is not None for item in items),
            rejected_count=max(0, count - len(items)),
            created_at=api_time(first["created_at"]),
            items=items,
        )

    def batches(self, page: PageRequest) -> Page[BatchSummary]:
        batch_key = func.substr(resume.c.source_key, 8, 36)
        grouped = (
            select(
                batch_key.label("batch_key"), func.min(resume.c.id).label("batch_id")
            )
            .where(self._batch_rows())
            .group_by(batch_key)
            .subquery()
        )
        with self.engine.connect() as connection:
            keys = list(
                connection.scalars(
                    select(grouped.c.batch_key)
                    .order_by(grouped.c.batch_id.desc())
                    .offset(page.offset)
                    .limit(page.page_size)
                )
            )
            total = connection.scalar(select(func.count()).select_from(grouped))
            documents = {key: [] for key in keys}
            if keys:
                rows = connection.execute(
                    select(*BATCH_DOCUMENT_COLUMNS)
                    .select_from(resume_archive_source)
                    .where(self._batch_rows(), batch_key.in_(keys))
                    .order_by(resume.c.id)
                ).mappings()
                for row in rows:
                    documents[row["source_key"].split(":")[1]].append(row)
        return Page[BatchSummary].from_request(
            page,
            [
                BatchSummary.model_validate(
                    self._batch_detail(key, rows).model_dump(exclude={"items"})
                )
                for key, rows in documents.items()
            ],
            total,
        )

    def batch(self, batch_id: str) -> BatchDetail:
        with self.engine.connect() as connection:
            source_key = connection.scalar(
                select(resume.c.source_key).where(
                    resume.c.id == int(batch_id), self._batch_rows()
                )
            )
            if source_key is None:
                raise BusinessError(ErrorCode.NOT_FOUND)
            key = source_key.split(":")[1]
            rows = self._uploaded_documents(connection, key)
            if not rows or str(rows[0]["id"]) != batch_id:
                raise BusinessError(ErrorCode.NOT_FOUND)
            return self._batch_detail(key, rows)

    def original(self, resume_id: str, *, preview: bool = False) -> Response:
        with self.engine.connect() as connection:
            record = ResumeDAO(connection).get(int(resume_id))
        if record is None or not record["file_id"]:
            raise BusinessError(ErrorCode.NOT_FOUND, "这份简历没有可下载的原件")
        key = original_key(record["file_id"], self.settings.resume_object_prefix)
        name = record["file_name"] or "简历原件"
        if preview:
            extension = record["file_extension"] or PurePath(name).suffix
            return self._preview_original(
                key, name, extension.lstrip(".").casefold(), record["size_bytes"]
            )
        return attachment(self.store, key, name, size=record["size_bytes"])

    def _preview_original(
        self, key: str, name: str, extension: str, size: int | None
    ) -> Response:
        if media_type := NATIVE_PREVIEW_TYPES.get(extension):
            response = attachment(
                self.store, key, name, media_type=media_type, size=size, inline=True
            )
            response.headers.update(PREVIEW_HEADERS)
            if media_type == "text/html":
                # Preserve charset detection from the attachment's original bytes.
                response.headers["Content-Type"] = media_type
                response.headers["Content-Security-Policy"] = HTML_PREVIEW_POLICY
            return response

        limit = MAX_MIME if extension in EMAIL_SUFFIXES else MAX_MARKUP
        if extension in TEXT_PREVIEW_SUFFIXES and (size is None or size <= limit):
            text = self._read_preview_text(key, extension, limit)
            if text.strip():
                if extension in DOCUMENT_TEXT_PREVIEW_SUFFIXES:
                    return _generated_preview(
                        "<aside>以下为文本预览。可下载原件查看版式和图片。</aside>"
                        f"<pre>{escape(text)}</pre>"
                    )
                return PlainTextResponse(text, headers=PREVIEW_HEADERS)
        else:
            # Check availability even when the format cannot be rendered.
            with open_stored_file(self.store, key):
                pass

        return _generated_preview(
            "<h1>暂时无法预览此原件</h1>"
            f'<p>{escape(name)}</p><p><a href="original">下载原件</a></p>'
        )

    def _read_preview_text(self, key: str, extension: str, limit: int) -> str:
        with open_stored_file(self.store, key) as body:
            blob = body.read(limit + 1)
        if len(blob) > limit:
            return ""
        try:
            if extension == "docx":
                return docx_text(blob)
            if extension in EMAIL_SUFFIXES:
                return mail_text(blob).value
            return decode_text(blob, sniff=extension == "xml")
        except ParseFailure:
            return ""

    def recover_intake(self, limit: int, stale_seconds: int) -> dict[str, int]:
        counts = {"cleaned": 0, "errors": 0}
        with database_lock(self.engine, RESUME_INTAKE_LOCK) as acquired:
            if not acquired:
                log_job_step("Original file cleanup skipped: intake lock is busy")
                return counts
            prefix = original_key(
                UPLOAD_OBJECT_ID_PREFIX, self.settings.resume_object_prefix
            )
            cutoff = datetime.now(UTC) - timedelta(seconds=stale_seconds)
            scan_limit = limit * 20
            log_job_step(
                "Original file cleanup scanning limit=%d stale_seconds=%d scan_limit=%d",
                limit,
                stale_seconds,
                scan_limit,
            )
            try:
                objects = list(
                    islice(
                        self.store.list_resume_objects(
                            prefix, after=self._recovery_cursor
                        ),
                        scan_limit,
                    )
                )
            except OBJECT_STORAGE_ERRORS:
                log_job_step("Original file cleanup could not list stored files")
                return {"cleaned": 0, "errors": 1}
            self._recovery_cursor = (
                objects[-1][0] if len(objects) == scan_limit else None
            )
            old_objects = {}
            for key, modified in objects:
                file_id = key.rsplit("/", 1)[-1]
                if (
                    modified is not None
                    and modified.replace(tzinfo=modified.tzinfo or UTC) <= cutoff
                    and fullmatch(rf"{UPLOAD_OBJECT_ID_PREFIX}[0-9a-f]{{64}}", file_id)
                ):
                    old_objects[file_id] = key
            log_job_step(
                "Original file cleanup filtered objects scanned=%d "
                "matching_age_and_format=%d",
                len(objects),
                len(old_objects),
            )
            if not old_objects:
                return counts
            with self.engine.connect() as connection:
                registered = set(
                    connection.scalars(
                        select(resume.c.file_id).where(
                            resume.c.file_id.in_(old_objects)
                        )
                    )
                )
            unregistered = len(old_objects) - len(registered)
            log_job_step(
                "Original file cleanup checked registration registered=%d unregistered=%d",
                len(registered),
                unregistered,
            )
            previous_key = None
            for file_id, key in old_objects.items():
                if file_id in registered:
                    continue
                if counts["cleaned"] + counts["errors"] >= limit:
                    # Resume at this entry next time rather than skipping unprocessed objects.
                    self._recovery_cursor = previous_key
                    log_job_step(
                        "Original file cleanup reached the delete limit remaining=%d",
                        unregistered - counts["cleaned"] - counts["errors"],
                    )
                    break
                try:
                    self.store.delete(key)
                except OBJECT_STORAGE_ERRORS:
                    counts["errors"] += 1
                else:
                    counts["cleaned"] += 1
                previous_key = key
        return counts
