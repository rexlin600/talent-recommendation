"""Read PDF text with page locators; recover a missing identity from a painted header."""

import re
from collections.abc import Callable
from contextlib import closing
from io import BytesIO
from threading import Lock

import pypdfium2 as pdfium
from pypdf import PdfReader
from pypdf.errors import PyPdfError

from app.common.constants.resume_parser_constants import (
    MAX_PIXELS,
    MAX_TEXT,
    MAX_VISION_IMAGE,
    PDF_WATERMARK,
)
from app.common.constants.validation_constants import EMAIL_RE, MOBILE_RE
from app.common.util.resume_file_util import SourceText, source_text, vision_image
from app.common.util.resume_layout_mapping import enrich_document_identity
from app.common.util.resume_pdf_order import (
    PageCoordinates,
    order_conflict,
    verified_document_pages,
    visual_page,
)
from app.exception.resume_errors import CloudError, ParseFailure

TranscribeImage = Callable[[bytes], tuple[str, bool]]
_MAX_SCAN_PAGES = 8
_RENDER_LOCK = Lock()  # PDFium is not thread-safe. Never lock during a model call.
_THIRD_PARTY = re.compile(
    r"推荐人|介绍人|证明人|紧急联系人|招聘顾问|猎头顾问|简历模板|示例简历|模板作者|recruiter|reference contact|emergency contact",
    re.IGNORECASE,
)
_APPLICANT = re.compile(
    r"求职意向|意向岗位|应聘|出生|籍贯|个人简历|个人信息|出生年月|应聘者|候选人|个人履历|个人资料|姓\s*名"
)


def _page_source(pages: list[str], warnings: list[str]) -> SourceText:
    parts = []
    spans = []
    offset = 0
    for number, page in enumerate(pages, 1):
        if not page:
            continue
        start = offset + int(bool(parts))
        parts.append(page)
        offset = start + len(page)
        spans.append((start, offset, number))
    result = source_text("\n".join(parts), warnings)
    result.pages = [
        (start, min(end, len(result.value)), number)
        for start, end, number in spans
        if start < len(result.value)
    ]
    return result


def _header_name(source: SourceText) -> str | None:
    data = {}
    enrich_document_identity(data, source, [])
    return data.get("basic", {}).get("name")


def _contacts(value):
    return {
        kind: {match.group() for match in pattern.finditer(value)}
        for kind, pattern in (("phone", MOBILE_RE), ("email", EMAIL_RE))
    }


def _header_object(first, paints):
    """Select only a wide image actually painted across the top of the first page."""
    if first.rotation:
        return None
    box = first.cropbox
    page_width, page_height = float(box.width), float(box.height)
    if min(page_width, page_height) <= 0:
        return None
    resources = first.get("/Resources")
    if not resources:
        return None
    objects = resources.get_object().get("/XObject")
    if not objects:
        return None
    objects = objects.get_object()
    candidates = []
    for name, (a, b, c, d, x, y) in paints:
        if name not in objects or abs(b) > 0.01 or abs(c) > 0.01:
            continue
        image = objects[name].get_object()
        width, height = abs(a), abs(d)
        top = max(y, y + d)
        left = min(x, x + a)
        if (
            image.get("/Subtype") == "/Image"
            and page_width * 0.4 <= width <= page_width * 1.02
            and page_height * 0.055 <= height <= page_height * 0.42
            and width >= 1.65 * height
            and float(box.top) - page_height * 0.27 <= top <= float(box.top) + 1
            and left >= float(box.left) - 1
            and left + width <= float(box.right) + 1
            and 0 < image.get("/Width", 0) * image.get("/Height", 0) <= MAX_PIXELS
        ):
            candidates.append((top, width, name))
    return max(candidates)[2] if candidates else None


def _join_name_label(header):
    # Widely spaced 姓　名 is sometimes transcribed as two cells, separated by
    # another row's tiny icon. Rejoin only the literal label and its adjacent value.
    lines = header.splitlines()
    for index, line in enumerate(lines[:5]):
        if not re.fullmatch(r".{0,4}姓\s*", line.strip()):
            continue
        for following in range(index + 1, min(index + 4, len(lines))):
            part = lines[following].strip()
            if re.fullmatch(r"名\s*[:：]\s*[\u3400-\u9fff·•\s]{2,16}", part):
                lines[index] = "姓" + part
                del lines[following]
                return "\n".join(lines)
            if len(part) > 1:
                break
    return header


def _merge_header(native, header):
    # Keep the actual transcript. Only accept applicant-context evidence with a new
    # identity field. Conflicting existing values cannot be superseded by an image.
    if not header or len(header) > 3000 or _THIRD_PARTY.search(header):
        return native
    header = _join_name_label(header)
    contact = _contacts(header)
    explicit = re.search(r"(?:姓\s*名|候选人)\s*[:：]", header)
    if not _APPLICANT.search(header) or not (any(contact.values()) or explicit):
        return native
    native_source = _page_source([native], [])
    own_name = _header_name(native_source)
    visual_name = _header_name(_page_source([header], []))
    native_contacts = _contacts(native)
    if own_name and visual_name and own_name != visual_name:
        return native
    if any(
        native_contacts[kind] and contact[kind] - native_contacts[kind]
        for kind in contact
    ):
        return native
    if len(contact["phone"]) > 1 or len(contact["email"]) > 1:
        return native
    if not (
        (not own_name and (visual_name or explicit or any(contact.values())))
        or any(contact[key] - native_contacts[key] for key in contact)
    ):
        return native
    return header + "\n" + native


def page_has_unread_image(page, text: str) -> bool:
    """Spot weak text layers hiding a likely image-only page."""
    visible = "\n".join(
        line for line in text.splitlines() if not PDF_WATERMARK.fullmatch(line.strip())
    )
    if len(re.sub(r"\W", "", visible)) >= 12:
        return False
    resources = page.get("/Resources")
    return bool(resources and resources.get_object().get("/XObject"))


def empty_pdf_transcript(text: str) -> bool:
    """A transcription provider can echo its no-text instruction verbatim."""
    return text.strip().rstrip("。.") in {
        "",
        "[[NO_TEXT]]",
        "文档无可读文字",
        "无可辨认文字",
    }


def _render_scan(blob: bytes, count: int) -> list[bytes]:
    # Render the visible pages, including tiles and outlined text. Reading just
    # the first embedded image can lose columns or pick up an unrelated image.
    images = []
    with _RENDER_LOCK, pdfium.PdfDocument(blob) as document:
        if len(document) != count:
            return []
        for index in range(count):
            with closing(document[index]) as page:
                width, height = page.get_size()
                if min(width, height) <= 0:
                    return []
                scale = min(3, 3000 / max(width, height))
                with (
                    closing(page.render(scale=scale)) as bitmap,
                    bitmap.to_pil() as image,
                    BytesIO() as output,
                ):
                    image.convert("RGB").save(output, "JPEG", quality=90, optimize=True)
                    if output.tell() > MAX_VISION_IMAGE:
                        return []
                    images.append(output.getvalue())
    return images


def _transcribe_scan(
    blob: bytes, count: int, transcribe_image: TranscribeImage
) -> SourceText | None:
    if count > _MAX_SCAN_PAGES:
        return None
    try:
        images = _render_scan(blob, count)
    except (pdfium.PdfiumError, OSError, ValueError, OverflowError):
        return None
    if not images:
        return None
    pages, warnings = [], []
    for image in images:
        transcript, truncated = transcribe_image(image)
        if empty_pdf_transcript(transcript):
            # Do not auto-confirm from a partial set of pages.
            return None
        pages.append(source_text(transcript).value)
        if truncated:
            warnings.append("模型转写已截断，请对照原件核对。")
    return _page_source(pages, warnings)


def check_pdf_order(native: SourceText, transcribe=None) -> SourceText:
    """Only ask for document assistance on a residual section conflict."""
    if not order_conflict(native.value):
        return native
    if transcribe is not None:
        try:
            text, truncated = transcribe()
        except CloudError as error:
            if error.code == "CLOUD_LEASE_ENDED":
                raise
        else:
            if not truncated and (pages := verified_document_pages(native, text)):
                repaired = _page_source(pages, native.warnings)
                repaired.pdf_layout_recovered = True
                return repaired
    native.warnings.append("PDF 中的教育与任职栏目顺序存在冲突，请对照原件核对。")
    return native


def pdf_source(
    blob: bytes, transcribe_image: TranscribeImage | None = None
) -> SourceText | None:
    """Return usable native text, or None for the full-document extraction path."""
    try:
        pdf = PdfReader(BytesIO(blob), strict=False)
        if pdf.is_encrypted:
            raise ParseFailure("FILE_ENCRYPTED")
    except (PyPdfError, OSError, ValueError, RecursionError):
        raise ParseFailure("FILE_DAMAGED") from None

    try:
        if not pdf.pages or len(pdf.pages) > 80:
            return None
        first = pdf.pages[0]
        paints = []

        def painted(operator, args, matrix, _text_matrix):
            if operator == b"Do" and len(args) == 1:
                paints.append((args[0], tuple(matrix)))

        pages = []
        unread = 0
        layout_recovered = False
        length = 0
        for number, page in enumerate(pdf.pages):
            coordinates = PageCoordinates()
            raw = page.extract_text(
                visitor_operand_before=painted if number == 0 else None,
                visitor_text=coordinates.observe,
            )
            text = source_text(raw or "").value
            if page_has_unread_image(page, text):
                unread += 1
            ordered = visual_page(page, text, coordinates)
            layout_recovered |= ordered != text
            pages.append(ordered)
            length += len(ordered) + 1
            if length >= MAX_TEXT:
                break
        if not unread and len(re.findall(r"\w", "\n".join(pages))) < 40:
            return None
    except (
        PyPdfError,
        OSError,
        ValueError,
        TypeError,
        IndexError,
        KeyError,
        RecursionError,
    ):
        return None

    if unread:
        if transcribe_image and unread == len(pdf.pages):
            return _transcribe_scan(blob, unread, transcribe_image)
        # Mixed PDFs still need full-document extraction.
        return None

    first_text = pages[0]
    enough_identity = _header_name(_page_source([first_text], [])) and any(
        _contacts(first_text).values()
    )
    warnings = []
    if transcribe_image and paints and not enough_identity:
        try:
            object_name = _header_object(first, paints)
            if object_name:
                original = first.images[object_name]
                if (
                    original.data.startswith(b"\xff\xd8")
                    and len(original.data) <= MAX_VISION_IMAGE
                    and max(original.image.size) <= 4096
                ):
                    # Avoid a second lossy JPEG pass over fine strokes in names and numbers.
                    vision_image(original.data, encode=False)
                    image = original.data
                else:
                    image = vision_image(original.data, encode=True)
                header, truncated = transcribe_image(image)
                if not truncated:
                    pages[0] = _merge_header(first_text, source_text(header).value)
        except CloudError as exc:
            if exc.code == "CLOUD_LEASE_ENDED":
                raise
            warnings.append("PDF 首页图片文字暂未读取，可对照首页原件核对身份。")
        except (
            PyPdfError,
            OSError,
            ValueError,
            TypeError,
            IndexError,
            KeyError,
            ParseFailure,
        ):
            warnings.append("PDF 首页图片文字暂未读取，可对照首页原件核对身份。")
    if len(pages) < len(pdf.pages):
        warnings.append("提取原文超过解析上限，仅保留开头内容。")
    source = _page_source(pages, warnings)
    source.pdf_layout_recovered = layout_recovered
    return source
