from shutil import copyfileobj
from tempfile import TemporaryFile
from zipfile import ZIP_DEFLATED, ZipFile

from openpyxl import Workbook
from sqlalchemy import Engine, func, select
from sqlalchemy.exc import SQLAlchemyError

from app.common.constants.resume_constants import RESUME_DOMAIN
from app.common.constants.resume_export_constants import (
    EXPORT_ZIP_COMPRESSION_LEVEL,
    RESUME_WORKSHEETS,
    XLSX_MEDIA_TYPE,
)
from app.common.constants.storage_constants import (
    DOWNLOAD_CHUNK_SIZE,
    OBJECT_STORAGE_ERRORS,
)
from app.common.enums.resume_enums import ResumeStatus
from app.common.util.download_util import attachment
from app.common.util.file_util import original_key
from app.common.util.resume_export_util import (
    mask_contact,
    safe_excel_value,
    write_headers,
    zip_entry_name,
)
from app.common.util.resume_response_util import export_receipt_response
from app.core.config import Settings
from app.core.task.job_logging import log_job_step
from app.dao.resume import ResumeDAO
from app.dao.system import ExportDAO
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.models.resume import resume
from app.models.system import sys_export_item
from app.schemas.common.request import PageRequest
from app.schemas.common.response import Page
from app.schemas.resume.profile import ResumeProfile
from app.schemas.resume.request import CreateExport
from app.schemas.resume.response import ExportReceipt


class ExportService:
    def __init__(self, engine: Engine, settings: Settings, store, archive):
        self.engine = engine
        self.settings = settings
        self.store = store
        self.archive = archive
        self.actor = settings.resume_actor

    def create_export(self, body: CreateExport) -> ExportReceipt:
        ids = [int(resume_id) for resume_id in body.resume_ids]
        if body.kind == "zip":
            self._check_originals(ids)
        with self.engine.begin() as connection:
            dao = ResumeDAO(connection)
            exports = ExportDAO(connection, RESUME_DOMAIN)
            export_id = exports.create(
                kind=body.kind, item_count=len(ids), actor=self.actor
            )
            ordinals = {resume_id: ordinal for ordinal, resume_id in enumerate(ids, 1)}
            for resume_id in sorted(ids):
                record = dao.get(resume_id, lock=True)
                if not record or record["status"] == ResumeStatus.INVALID:
                    raise BusinessError(ErrorCode.RESUME_EXPORT_INELIGIBLE)
                profile, file_id = self.archive.freeze_for_export(connection, resume_id)
                if profile is None or (body.kind == "zip" and not file_id):
                    raise BusinessError(ErrorCode.RESUME_EXPORT_INELIGIBLE)
                exports.add_item(
                    export_id,
                    ordinal=ordinals[resume_id],
                    subject_id=resume_id,
                    payload_cipher=self.archive.crypto.encrypt_profile(profile)
                    if body.kind == "xlsx"
                    else None,
                    file_id=file_id,
                    file_name=record["file_name"],
                )
            return export_receipt_response(self._export(exports, export_id))

    def _check_originals(self, ids: list[int]) -> None:
        with self.engine.connect() as connection:
            files = list(
                connection.execute(
                    select(resume.c.file_id).where(
                        resume.c.id.in_(ids),
                        resume.c.is_deleted == 0,
                        resume.c.status != ResumeStatus.INVALID,
                    )
                ).scalars()
            )
        if len(files) != len(ids) or any(file_id is None for file_id in files):
            raise BusinessError(ErrorCode.RESUME_EXPORT_INELIGIBLE)
        try:
            for file_id in files:
                if not self.store.exists(
                    original_key(file_id, self.settings.resume_object_prefix)
                ):
                    raise BusinessError(
                        ErrorCode.RESUME_EXPORT_INELIGIBLE, "清单包含原件已不存在的简历"
                    )
        except OBJECT_STORAGE_ERRORS:
            raise BusinessError(
                ErrorCode.DEPENDENCY_RETRY, "原件暂时无法核验", retryable=True
            ) from None

    def retry_export(self, export_id: str) -> ExportReceipt:
        with self.engine.begin() as connection:
            exports = ExportDAO(connection, RESUME_DOMAIN)
            failed = self._export(exports, int(export_id), lock=True)
            if failed["status"] != "failed":
                raise BusinessError(
                    ErrorCode.RESUME_STATE_CONFLICT, "仅失败的导出可重试"
                )
            retry_id = exports.create(
                kind=failed["kind"],
                retry_of=failed["id"],
                item_count=failed["item_count"],
                actor=self.actor,
            )
            exports.copy_items(failed["id"], retry_id)
            return export_receipt_response(self._export(exports, retry_id))

    def exports(self, page: PageRequest) -> Page[ExportReceipt]:
        with self.engine.connect() as connection:
            exports = ExportDAO(connection, RESUME_DOMAIN)
            total = exports.count()
            records = exports.list(page.offset, page.page_size)
            return Page[ExportReceipt].from_request(
                page, [export_receipt_response(row) for row in records], total
            )

    def export(self, export_id: str) -> ExportReceipt:
        with self.engine.connect() as connection:
            exports = ExportDAO(connection, RESUME_DOMAIN)
            receipt = export_receipt_response(self._export(exports, int(export_id)))
            if receipt.status == "ready":
                try:
                    self._check_active(connection, int(export_id))
                except BusinessError as exc:
                    receipt.download_issue = str(exc)
            return receipt

    def download_export(self, export_id: str):
        with self.engine.connect() as connection:
            exports = ExportDAO(connection, RESUME_DOMAIN)
            record = self._export(exports, int(export_id))
            if record["status"] != "ready" or not record["file_id"]:
                raise BusinessError(ErrorCode.RESUME_STATE_CONFLICT, "导出文件尚未生成")
            self._check_active(connection, record["id"])
        kind = record["kind"]
        return attachment(
            self.store,
            record["file_id"],
            f"简历导出-{export_id}.{kind}",
            media_type=XLSX_MEDIA_TYPE if kind == "xlsx" else "application/zip",
            size=record["size_bytes"],
        )

    @staticmethod
    def _export(dao: ExportDAO, export_id: int, *, lock: bool = False):
        record = dao.get(export_id, lock=lock)
        if record is None:
            raise BusinessError(ErrorCode.NOT_FOUND, "导出记录不存在")
        return record

    @staticmethod
    def _check_active(connection, export_id: int) -> None:
        count = connection.scalar(
            select(func.count())
            .select_from(
                sys_export_item.outerjoin(
                    resume, resume.c.id == sys_export_item.c.subject_id
                )
            )
            .where(
                sys_export_item.c.export_id == export_id,
                (
                    resume.c.id.is_(None)
                    | (resume.c.is_deleted != 0)
                    | (resume.c.status == ResumeStatus.INVALID)
                ),
            )
        )
        if count:
            raise BusinessError(
                ErrorCode.RESUME_EXPORT_INELIGIBLE,
                "清单包含已无效的简历，请重新选择后导出",
            )

    def dispatch_exports(self, limit: int, lease_seconds: int) -> dict[str, int]:
        log_job_step(
            "Export dispatch checking expired leases limit=%d lease_seconds=%d",
            limit,
            lease_seconds,
        )
        counts = {"expired": self._expire(limit), "ready": 0, "failed": 0}
        log_job_step(
            "Export dispatch claiming and building pending jobs expired=%d",
            counts["expired"],
        )
        for _ in range(limit):
            job = self._claim(lease_seconds)
            if job is None:
                log_job_step(
                    "Export dispatch found no claimable job processed=%d",
                    counts["ready"] + counts["failed"],
                )
                break
            counts["ready" if self._build(job) else "failed"] += 1
        return counts

    def _expire(self, limit: int) -> int:
        with self.engine.begin() as connection:
            return ExportDAO(connection, RESUME_DOMAIN).expire(
                limit, "导出租约已过期，可按原清单重试"
            )

    def _claim(self, lease_seconds: int):
        with self.engine.begin() as connection:
            return ExportDAO(connection, RESUME_DOMAIN).claim(lease_seconds)

    def _build(self, job) -> bool:
        export_id = job["id"]
        owner = job["locked_by"]
        key = f"{self.settings.resume_object_prefix}/exports/{export_id}-{owner}.{job['kind']}"
        try:
            with TemporaryFile(mode="w+b") as output:
                with self.engine.connect() as connection:
                    self._check_active(connection, export_id)
                    exports = ExportDAO(connection, RESUME_DOMAIN)
                    if job["kind"] == "xlsx":
                        with exports.stream_payloads(export_id) as items:
                            self._xlsx(output, items)
                    else:
                        items = list(exports.list_items(export_id))
                if job["kind"] != "xlsx":
                    self._zip(output, items)
                output.seek(0, 2)
                size = output.tell()
                output.seek(0)
                put_stream = getattr(self.store, "put_stream", self.store.put)
                put_stream(key, output, size)
        except BusinessError as exc:
            self._finish(export_id, owner, error=str(exc))
            return False
        except FileNotFoundError:
            self._finish(export_id, owner, error="清单中的原件已不存在，可核对后重试")
            return False
        except (*OBJECT_STORAGE_ERRORS, SQLAlchemyError, ValueError):
            self._finish(export_id, owner, error="生成导出文件失败，可按原清单重试")
            return False

        published = self._finish(export_id, owner, key=key, size=size)
        if not published:
            try:
                self.store.delete(key)
            except OBJECT_STORAGE_ERRORS:
                return False
        return published

    def _finish(
        self, job_id: int, owner: str, *, key=None, size=None, error=None
    ) -> bool:
        with self.engine.begin() as connection:
            return ExportDAO(connection, RESUME_DOMAIN).finish(
                job_id, owner, file_id=key, size=size, error=error
            )

    def _zip(self, output, items) -> None:
        with ZipFile(
            output,
            "w",
            compression=ZIP_DEFLATED,
            compresslevel=EXPORT_ZIP_COMPRESSION_LEVEL,
        ) as archive:
            for item in items:
                key = original_key(item["file_id"], self.settings.resume_object_prefix)
                name = zip_entry_name(item["ordinal"], item["file_name"])
                with (
                    self.store.open(key) as original,
                    archive.open(name, "w", force_zip64=True) as entry,
                ):
                    copyfileobj(original, entry, DOWNLOAD_CHUNK_SIZE)

    def _xlsx(self, output, items) -> None:
        workbook = Workbook(write_only=True)
        sample = ResumeProfile.model_json_schema()["$defs"]
        summary = workbook.create_sheet("导出清单")
        write_headers(summary, ("简历 ID", "原件名称"))
        sheets = {}
        for key, (name, schema_name) in RESUME_WORKSHEETS.items():
            sheet = workbook.create_sheet(name)
            columns = list(sample[schema_name]["properties"])
            write_headers(sheet, ("简历 ID", *columns))
            sheets[key] = (sheet, columns)
        for item in items:
            if not item["payload_cipher"]:
                raise BusinessError(ErrorCode.RESUME_EXPORT_INELIGIBLE)
            profile = ResumeProfile.model_validate_json(
                self.archive.crypto.decrypt(item["payload_cipher"], b"profile:")
            )
            resume_id = str(item["subject_id"])
            summary.append((resume_id, safe_excel_value(item["file_name"])))
            for key, data in profile.model_dump(mode="json", by_alias=True).items():
                sheet, columns = sheets[key]
                for row in data if isinstance(data, list) else [data]:
                    if key == "contacts":
                        row["value"] = mask_contact(row["value"], row["contactType"])
                    sheet.append(
                        (
                            resume_id,
                            *(safe_excel_value(row.get(name)) for name in columns),
                        )
                    )
        workbook.save(output)
