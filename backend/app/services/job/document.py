"""Read bounded, local job documents and identify individual spreadsheet rows."""

import csv
import re
from dataclasses import dataclass, field, replace
from datetime import date, datetime
from io import BytesIO, StringIO
from pathlib import PurePath
from unicodedata import normalize
from zipfile import BadZipFile, ZipFile

from defusedxml.common import DefusedXmlException
from openpyxl import load_workbook
from openpyxl.utils.exceptions import InvalidFileException
from pypdf import PdfReader
from pypdf.errors import PyPdfError

from app.common.constants.job_constants import (
    MAX_EXTRACTED_JOB_TEXT_BYTES,
    MAX_JOB_TEXT,
)
from app.common.constants.resume_parser_constants import MAX_MARKUP
from app.common.util.resume_file_util import (
    decode_text,
    detect_format,
    docx_text,
    ensure_size,
    html_text,
    mail_text,
    xml_text,
)
from app.common.util.resume_pdf import page_has_unread_image
from app.exception.resume_errors import ParseFailure

MAX_JOB_FILE_BYTES = 16 * 1024 * 1024
MAX_TABULAR_JOBS = 500
_MAX_SHEET_ROWS = 2_000
_MAX_SHEET_COLUMNS = 64
_MAX_SHEETS = 16
_MAX_UNZIPPED_BYTES = 32 * 1024 * 1024
_TITLE_LABELS = frozenset(
    {
        "职位名称",
        "岗位名称",
        "职位标题",
        "岗位标题",
        "招聘岗位",
        "招聘职位",
        "职位",
        "岗位",
        "title",
        "jobtitle",
        "position",
    }
)
_FORM_ID_LABELS = {"职位编号", "岗位编号", "职位id", "岗位id", "jobid", "positionid"}
_FORM_DETAIL_LABELS = {"岗位职责", "工作时间", "最低学历", "薪资区间", "薪资范围"}
_FORM_SECTION = re.compile(r"^[一二三四五六七八九十]+、")
_FORM_INTERVIEW = re.compile(r"^第\s*([1-9][0-9]{0,2})\s*轮(?:\s*[·：:]\s*(.*))?$")
_FORM_ADDRESS_HEADERS = ("省份", "城市", "区县", "详细地址")
_FORM_PLACEHOLDERS = {"", "—", "-", "--"}
_CONTACT_COLUMNS = {
    "姓名": "姓名",
    "联系人姓名": "姓名",
    "需求部门": "需求部门",
    "部门": "需求部门",
    "岗位角色": "岗位角色",
    "角色": "岗位角色",
    "备注": "备注",
    "联系说明": "备注",
}

_ERRORS = {
    "DIGEST_MISMATCH": "岗位原件摘要与接入记录不一致。",
    "FILE_LIMIT": "岗位文件超过大小或行列上限。",
    "EXTRACTED_TEXT_LIMIT": "岗位文件的可提取正文超过存储上限，请下载原件查看完整内容。",
    "EXTRACTION_TRUNCATED": "已保留部分岗位转写，云端结果被截断，请重试或拆分文件。",
    "FILE_DAMAGED": "岗位文件无法读取，请检查文件格式。",
    "FILE_ENCRYPTED": "岗位文件已加密，请先解密后上传。",
    "TEXT_EMPTY": "岗位文件不含可读取的文字。",
    "UNSUPPORTED_FORMAT": "岗位文件格式暂不支持。",
    "CLOUD_REQUIRED": "当前文件需要云端转写，请启用岗位云解析，或换用可读文本文件。",
    "TABLE_HEADER_MISSING": "请在表头指定「岗位名称」列，每行填写一个岗位。",
    "PDF_TEXT_REQUIRED": "PDF 未找到可提取的文字，请使用文字版 PDF 或导出为其他支持的格式。",
    "PDF_SCAN_UNREADABLE": "PDF 扫描页转写不完整，请重试，或上传文字版 PDF 或清晰图片。",
}


class JobParseError(ValueError):
    def __init__(self, code: str):
        super().__init__(_ERRORS[code])
        self.code = code


@dataclass(frozen=True)
class JobDocument:
    raw_text: str
    fields: dict[str, str] = field(default_factory=dict)
    locator: dict = field(default_factory=dict)
    warnings: list[str] = field(default_factory=list)
    pages: tuple[tuple[int, int, int], ...] = ()
    extraction_complete: bool = True

    def extraction_metadata(self) -> dict:
        return {
            "locator": {"extraction_method": "native", **self.locator},
            "fields": self.fields,
            "warnings": self.warnings,
            "pages": self.pages,
            "extraction_complete": self.extraction_complete,
        }

    @classmethod
    def from_checkpoint(cls, raw_text, metadata, locator):
        if not isinstance(metadata, dict) or "fields" not in metadata:
            return None
        if raw_text is None:
            raw_text = metadata.get("raw_text")
        if raw_text is None:
            return None
        return cls(
            raw_text,
            metadata["fields"],
            {**(locator or {}), **metadata.get("locator", {})},
            metadata.get("warnings", []),
            tuple(tuple(span) for span in metadata.get("pages", ())),
            metadata.get("extraction_complete", True),
        )

    def evidence_location(self, line_no: int) -> dict:
        if self.locator.get("layout") == "detail-form" and line_no:
            return {**self.locator, "row": line_no}
        if self.fields or not self.pages:
            return {**self.locator, **({"line": line_no} if line_no else {})}
        for first_line, last_line, page in self.pages:
            if first_line <= line_no <= last_line:
                return {**self.locator, "page": page, "line": line_no - first_line + 1}
        return {**self.locator, "line": line_no}


def normalized_label(value: str) -> str:
    return re.sub(r"[\s_\-()（）:/：]+", "", normalize("NFKC", value).casefold())


def _clean_text(value: str) -> str:
    value = value.replace("\r\n", "\n").replace("\r", "\n")
    return re.sub(r"[\x00-\x08\x0b-\x1f\x7f]", " ", value).strip()


def _raw_document(value: str, suffix: str) -> JobDocument:
    text = _clean_text(value)
    if not text:
        raise JobParseError("TEXT_EMPTY")
    if len(text.encode("utf-8")) > MAX_EXTRACTED_JOB_TEXT_BYTES:
        raise JobParseError("EXTRACTED_TEXT_LIMIT")
    return JobDocument(text, locator={"format": suffix})


@dataclass(frozen=True)
class NativePDF:
    document: JobDocument | None
    page_count: int
    unread_image_pages: tuple[int, ...]


def read_native_pdf(blob: bytes, *, assess_images: bool = False) -> NativePDF:
    try:
        pdf = PdfReader(BytesIO(blob), strict=False)
        if pdf.is_encrypted:
            raise JobParseError("FILE_ENCRYPTED")
        page_count = len(pdf.pages)
        if page_count > 80:
            raise JobParseError("FILE_LIMIT")
        texts = []
        spans = []
        line = 1
        size = 0
        unreadable_pages = []
        image_pages = []
        for page, entry in enumerate(pdf.pages, 1):
            text = _clean_text(entry.extract_text() or "")
            if assess_images and page_has_unread_image(entry, text):
                image_pages.append(page)
            if not text:
                unreadable_pages.append(page)
                continue
            size += len(text.encode("utf-8")) + bool(texts)
            if size > MAX_EXTRACTED_JOB_TEXT_BYTES:
                raise JobParseError("EXTRACTED_TEXT_LIMIT")
            texts.append(text)
            count = text.count("\n") + 1
            spans.append((line, line + count - 1, page))
            line += count
    except (PyPdfError, OSError, TypeError, IndexError, KeyError, RecursionError):
        raise JobParseError("FILE_DAMAGED") from None
    except ValueError as exc:
        if isinstance(exc, JobParseError):
            raise
        raise JobParseError("FILE_DAMAGED") from None
    if not texts:
        return NativePDF(None, page_count, tuple(image_pages))
    warnings = []
    if unreadable_pages:
        pages = "、".join(map(str, unreadable_pages))
        warnings.append(f"PDF 第 {pages} 页没有可提取的文字，请核对原件。")
    if image_pages:
        pages = "、".join(map(str, image_pages))
        warnings.append(f"PDF 第 {pages} 页的本地文字层不足，待补充转写。")
    document = JobDocument(
        "\n".join(texts),
        locator={"format": "pdf"},
        warnings=warnings,
        pages=tuple(spans),
        extraction_complete=not image_pages,
    )
    return NativePDF(document, page_count, tuple(image_pages))


def _cell_text(value) -> str:
    if isinstance(value, datetime) and value.time() == datetime.min.time():
        return value.date().isoformat()
    if isinstance(value, (datetime, date)):
        return value.isoformat()
    return _clean_text(str(value)) if value is not None else ""


def _table_rows(rows, locator: dict) -> list[JobDocument]:
    docs = []
    headers = []
    for row_number, raw_row in enumerate(rows, 1):
        if row_number > _MAX_SHEET_ROWS or len(raw_row) > _MAX_SHEET_COLUMNS:
            raise JobParseError("FILE_LIMIT")
        cells = [_cell_text(cell) for cell in raw_row]
        if not any(cells):
            continue
        if not headers:
            if row_number > 30:
                break
            if any(normalized_label(cell) in _TITLE_LABELS for cell in cells):
                headers = cells
                while headers and not headers[-1]:
                    headers.pop()
            continue
        fields = {}
        for index, cell in enumerate(cells):
            if not cell:
                continue
            label = (
                headers[index] if index < len(headers) else ""
            ) or f"列 {index + 1}"
            if label in fields:
                label = f"{label} [第 {index + 1} 列]"
            fields[label] = cell
        text = "\n".join(f"{label}：{cell}" for label, cell in fields.items())
        if len(text) > MAX_JOB_TEXT:
            raise JobParseError("FILE_LIMIT")
        docs.append(JobDocument(text, fields, {**locator, "row": row_number}))
        if len(docs) > MAX_TABULAR_JOBS:
            raise JobParseError("FILE_LIMIT")
    return docs


def _form_column(rows: list[tuple[str, ...]]) -> tuple[int, int] | None:
    """Recognize a labeled vertical vacancy form separately from row-oriented data."""
    labels: dict[int, dict[str, list[int]]] = {}
    for number, row in enumerate(rows, 1):
        if number > 60:
            break
        column = next((index for index, value in enumerate(row) if value), None)
        if column is None:
            continue
        key = normalized_label(row[column])
        labels.setdefault(column, {}).setdefault(key, []).append(number)
    for column, keys in labels.items():
        titles = [number for key in _TITLE_LABELS for number in keys.get(key, ())]
        if (
            titles
            and keys.keys() & _FORM_ID_LABELS
            and len(keys.keys() & _FORM_DETAIL_LABELS) >= 2
        ):
            return column, min(titles)
    return None


def _form_document(rows: list[tuple[str, ...]], locator: dict) -> JobDocument | None:
    placement = _form_column(rows)
    if placement is None:
        return None
    column, title_row = placement
    fields = {}
    raw = []
    section = ""
    addresses = False
    contacts = False
    contact_columns: dict[int, str] = {}
    interview_round = None

    def record(label: str, value: str, number: int) -> None:
        fields[f"{label} [第 {number} 行]"] = value

    for number, row in enumerate(rows, 1):
        if not any(row):
            addresses = False
            contacts = False
            contact_columns = {}
            continue
        raw.append("\t".join(row).rstrip("\t").lstrip("\t"))
        label = row[column]
        if _FORM_SECTION.match(label):
            section = _FORM_SECTION.sub("", label)
            addresses = False
            contacts = False
            contact_columns = {}
            interview_round = None
            continue
        if label in {"客户负责人", "职位客户负责人", "岗位客户负责人"}:
            contacts = True
            contact_columns = {}
            continue
        if contacts:
            if not contact_columns:
                headers = {
                    index: name
                    for index, cell in enumerate(row)
                    if (name := _CONTACT_COLUMNS.get(normalized_label(cell)))
                }
                if len(headers) >= 2 and "姓名" in headers.values():
                    contact_columns = headers
            else:
                for index, name in contact_columns.items():
                    if index < len(row) and row[index] not in _FORM_PLACEHOLDERS:
                        record(f"客户负责人/{name}", row[index], number)
            continue
        if tuple(row[column : column + 4]) == _FORM_ADDRESS_HEADERS:
            addresses = True
            continue
        if addresses:
            components = row[column : column + 4]
            value = "\t".join(
                component if component not in _FORM_PLACEHOLDERS else ""
                for component in components
            )
            if value.strip():
                record("地址明细", value, number)
            continue
        if match := _FORM_INTERVIEW.fullmatch(label):
            interview_round = int(match[1])
            if match[2]:
                record(f"第{interview_round}轮面试/面试形式", match[2], number)
            continue
        value = "\t".join(row[column + 1 :]).rstrip("\t").lstrip("\t")
        if not label or value in _FORM_PLACEHOLDERS:
            continue
        if interview_round:
            label = f"第{interview_round}轮面试/{label}"
        elif section == "项目信息" and label in {"客户", "集团标签", "项目名称"}:
            label = "上级项目/" + label
        elif section == "岗位职责与工作内容" and label == "备注":
            label = "工作安排备注"
        record(label, value, number)

    text = "\n".join(raw)
    if len(text) > MAX_JOB_TEXT:
        raise JobParseError("FILE_LIMIT")
    return JobDocument(
        text, fields, {**locator, "layout": "detail-form", "row": title_row}
    )


def _csv_documents(blob: bytes) -> list[JobDocument]:
    text = decode_text(blob)
    try:
        sample = text[:8192]
        try:
            delimiter = csv.Sniffer().sniff(sample, delimiters=",;\t").delimiter
        except csv.Error:
            delimiter = ","
        return _table_rows(
            csv.reader(StringIO(text, newline=""), delimiter=delimiter, strict=True),
            {"format": "csv"},
        )
    except csv.Error:
        raise JobParseError("FILE_DAMAGED") from None


def _xlsx_documents(blob: bytes) -> list[JobDocument]:
    try:
        with ZipFile(BytesIO(blob)) as archive:
            entries = archive.infolist()
            if (
                len(entries) > 2048
                or sum(entry.file_size for entry in entries) > _MAX_UNZIPPED_BYTES
            ):
                raise JobParseError("FILE_LIMIT")
            if any(entry.flag_bits & 1 for entry in entries):
                raise JobParseError("FILE_ENCRYPTED")
        workbook = load_workbook(
            BytesIO(blob), read_only=True, data_only=True, keep_links=False
        )
        try:
            if len(workbook.worksheets) > _MAX_SHEETS:
                raise JobParseError("FILE_LIMIT")
            docs = []
            for sheet in workbook.worksheets:
                if sheet.sheet_state != "visible":
                    continue
                if (sheet.max_column or 0) > _MAX_SHEET_COLUMNS or (
                    sheet.max_row or 0
                ) > _MAX_SHEET_ROWS:
                    raise JobParseError("FILE_LIMIT")
                rows = []
                for number, cells in enumerate(sheet.iter_rows(values_only=True), 1):
                    if number > _MAX_SHEET_ROWS or len(cells) > _MAX_SHEET_COLUMNS:
                        raise JobParseError("FILE_LIMIT")
                    rows.append(tuple(map(_cell_text, cells)))
                locator = {"format": "xlsx", "sheet": sheet.title}
                form = _form_document(rows, locator)
                docs.extend([form] if form else _table_rows(rows, locator))
                if len(docs) > MAX_TABULAR_JOBS:
                    raise JobParseError("FILE_LIMIT")
            return docs
        finally:
            workbook.close()
    except (
        BadZipFile,
        DefusedXmlException,
        InvalidFileException,
        KeyError,
        OSError,
        SyntaxError,
    ):
        raise JobParseError("FILE_DAMAGED") from None
    except ValueError as exc:
        if isinstance(exc, JobParseError):
            raise
        raise JobParseError("FILE_DAMAGED") from None


def extract_job_documents(blob: bytes, filename: str) -> list[JobDocument]:
    """Read each vacancy from a document, vertical XLSX form or tabular file."""
    if len(blob) > MAX_JOB_FILE_BYTES:
        raise JobParseError("FILE_LIMIT")
    suffix = PurePath(filename).suffix.casefold().lstrip(".")
    try:
        if suffix == "csv":
            docs = _csv_documents(blob)
        else:
            detected = detect_format(blob, suffix)
            if detected.suffix == "xlsx":
                docs = _xlsx_documents(blob)
            elif detected.kind == "docx":
                return [_raw_document(docx_text(blob), "docx")]
            elif detected.kind == "pdf":
                document = read_native_pdf(blob).document
                if document is None:
                    raise JobParseError("PDF_TEXT_REQUIRED")
                return [document]
            elif detected.kind == "html":
                return [_raw_document(html_text(decode_text(blob, sniff=True)), "html")]
            elif detected.kind == "email":
                source = mail_text(blob)
                document = _raw_document(source.value, detected.suffix)
                return [replace(document, warnings=source.warnings)]
            elif detected.kind == "xml":
                ensure_size(blob, MAX_MARKUP)
                return [_raw_document(xml_text(blob), "xml")]
            elif detected.kind == "text":
                return [_raw_document(decode_text(blob), "txt")]
            else:
                raise JobParseError("UNSUPPORTED_FORMAT")
        if not docs:
            raise JobParseError("TABLE_HEADER_MISSING")
        return docs
    except ParseFailure as error:
        raise JobParseError(
            error.code if error.code in _ERRORS else "FILE_DAMAGED"
        ) from None
