"""Read resume sources with bounded format detection and extraction."""

import codecs
import re
from dataclasses import dataclass, field
from email import policy
from email.parser import BytesParser
from io import BytesIO
from xml.etree.ElementTree import ParseError
from zipfile import BadZipFile, ZipFile

from charset_normalizer import from_bytes
from defusedxml import ElementTree as SafeXML
from defusedxml.common import DefusedXmlException
from lxml import etree, html
from PIL import Image, ImageOps
from pypdf import PdfReader
from pypdf.errors import PyPdfError

from app.common.constants import resume_parser_constants as constants
from app.common.util.resume_html_mapping import (
    HtmlObservation,
    collect_html_observations,
)
from app.exception.resume_errors import ParseFailure
from app.schemas.resume.parsing import ResumeFormat
from app.schemas.resume.response import EvidenceItem


@dataclass
class SourceText:
    value: str
    warnings: list[str] = field(default_factory=list)
    pages: list[tuple[int, int, int]] = field(default_factory=list)
    layout_lines: list[str] = field(default_factory=list)
    html_observations: tuple[HtmlObservation, ...] = ()
    visual_header: bool = False
    extraction_complete: bool = True
    pdf_layout_recovered: bool = False

    def evidence(self, key: str, quote: str, offset: int | None = None) -> EvidenceItem:
        position = self.value.find(quote) if offset is None else offset
        location = next(
            (
                f"第 {page} 页"
                for start, end, page in self.pages
                if start <= position < end
            ),
            None,
        )
        if location is None:
            location = f"第 {self.value.count(chr(10), 0, position) + 1} 行"
        return EvidenceItem(field=key, quote=quote, location=location)


def detect_format(blob: bytes, declared: str) -> ResumeFormat:
    if not blob:
        raise ParseFailure("TEXT_EMPTY")
    header = blob[:8192]
    if b"%PDF-" in header[:1024]:
        return ResumeFormat("pdf", "pdf")
    for signature, suffix in (
        (b"\xff\xd8\xff", "jpg"),
        (b"\x89PNG\r\n\x1a\n", "png"),
        (b"GIF87a", "gif"),
        (b"GIF89a", "gif"),
    ):
        if header.startswith(signature):
            return ResumeFormat("image", suffix)
    if header.startswith(b"BM") and header[14:18] in {
        b"\x0c\0\0\0",
        b"\x28\0\0\0",
        b"\x6c\0\0\0",
        b"\x7c\0\0\0",
    }:
        return ResumeFormat("image", "bmp")
    if header.startswith(constants.ARCHIVE):
        return _zip_format(blob, declared)
    if header.startswith(constants.OLE):
        if declared in constants.OLE_SUFFIXES:
            return ResumeFormat("document", declared)
        raise ParseFailure("UNSUPPORTED_FORMAT")
    if header.startswith(b"{\\rtf"):
        return ResumeFormat("document", "rtf")
    if constants.EMAIL_HINT.search(header):
        return ResumeFormat(
            "email", declared if declared in constants.EMAIL_SUFFIXES else "eml"
        )
    # UTF-16/32 declarations are visible only after decoding their byte order mark.
    if header.startswith((codecs.BOM_UTF32_LE, codecs.BOM_UTF32_BE)):
        signature = header.decode("utf-32", errors="ignore")
    elif header.startswith((codecs.BOM_UTF16_LE, codecs.BOM_UTF16_BE)):
        signature = header.decode("utf-16", errors="ignore")
    else:
        signature = header.decode("latin1")
    if constants.HTML_SIGNATURE.search(signature.replace("ï»¿", "", 1)):
        return ResumeFormat("html", "html")
    signature = signature.lstrip("\ufeffï»¿")
    if (
        declared == "xml" or signature.lstrip().startswith("<?xml")
    ) and constants.XML_SIGNATURE.match(signature):
        return ResumeFormat("xml", "xml")
    if declared in constants.LEGACY_SUFFIXES:
        return ResumeFormat("document", declared)
    if declared in constants.TEXT_SUFFIXES or not declared:
        return ResumeFormat("text", declared or "txt")
    if declared in (
        constants.HTML_SUFFIXES
        | constants.EMAIL_SUFFIXES
        | constants.OLE_SUFFIXES
        | constants.ZIP_SUFFIXES
        | {"pdf", "docx", "xml", "jpg", "jpeg", "png", "bmp", "gif", "rtf"}
    ):
        raise ParseFailure("FILE_DAMAGED")
    raise ParseFailure("UNSUPPORTED_FORMAT")


def format_differs(declared: str, detected: ResumeFormat) -> bool:
    expected = {
        "text": constants.TEXT_SUFFIXES,
        "html": constants.HTML_SUFFIXES,
        "email": constants.EMAIL_SUFFIXES,
        "xml": {"xml"},
        "pdf": {"pdf"},
        "docx": {"docx"},
        "image": {"jpg", "jpeg"} if detected.suffix == "jpg" else {detected.suffix},
        "document": {detected.suffix},
    }
    return bool(declared and declared not in expected[detected.kind])


def decode_text(blob: bytes, *, sniff: bool = False, charset: str | None = None) -> str:
    for marker, encoding in (
        (codecs.BOM_UTF32_LE, "utf-32"),
        (codecs.BOM_UTF32_BE, "utf-32"),
        (codecs.BOM_UTF16_LE, "utf-16"),
        (codecs.BOM_UTF16_BE, "utf-16"),
        (codecs.BOM_UTF8, "utf-8-sig"),
    ):
        if blob.startswith(marker):
            try:
                return blob.decode(encoding)
            except UnicodeError:
                raise ParseFailure("FILE_DAMAGED") from None
    if sniff and (match := constants.DECLARED_CHARSET.search(blob[:8192])):
        charset = match.group(1).decode("ascii")
    if b"\x00" in blob:
        raise ParseFailure("FILE_DAMAGED")
    # These codecs decode character data without interpreting an input format.
    safe_encodings = r"(?i)^(?:utf-?[8]|gbk|gb18030|gb2312|cp936|big5(?:hkscs)?|ascii|latin[_-]?1|iso[-_]?8859[-_]?1[0-6]?|(?:cp|windows[-_]?)12[0-9]{2}|shift[-_]?jis|euc[-_]?(?:jp|kr))$"
    encoding = charset if charset and re.fullmatch(safe_encodings, charset) else None
    for candidate in filter(None, (encoding, "utf-8")):
        try:
            return blob.decode(candidate)
        except (LookupError, UnicodeError):
            continue
    detected = from_bytes(blob[:65536]).best()
    if detected is not None and detected.chaos < 0.2:
        try:
            return blob.decode(detected.encoding)
        except (LookupError, UnicodeError):
            pass
    try:
        return blob.decode("gb18030")
    except UnicodeError:
        raise ParseFailure("FILE_DAMAGED") from None


def source_text(body: str, warnings: list[str] | None = None) -> SourceText:
    warnings = list(warnings or ())
    cleaned = constants.NO_MARKUP.sub(
        " ", body.replace("\r\n", "\n").replace("\r", "\n")
    ).strip()
    if len(cleaned) > constants.MAX_TEXT:
        cleaned = cleaned[: constants.MAX_TEXT]
        warnings.append("提取原文超过解析上限，仅保留开头内容。")
    return SourceText(cleaned, warnings)


def ensure_size(blob: bytes, maximum: int) -> None:
    if len(blob) > maximum:
        raise ParseFailure("FILE_LIMIT")


def _html_document(markup: str) -> html.HtmlElement | None:
    if not markup.strip():
        return None
    try:
        node = html.fromstring(
            markup.encode("utf-8"),
            parser=html.HTMLParser(encoding="utf-8", no_network=True, huge_tree=False),
        )
    except (ValueError, etree.LxmlError):
        raise ParseFailure("FILE_DAMAGED") from None
    for child in node.xpath(
        ".//head | .//script | .//style | .//noscript | .//template | .//iframe | .//object | .//svg | .//*[@hidden]"
    ):
        # Keep the row type, never the SVG subtree or its text. This export
        # uses the misspelt "shool" class on both school and date icons.
        if (
            child.tag == "svg"
            and child.getparent().tag == "li"
            and ("shool" in child.classes or "school" in child.classes)
            and "hidden" not in child.attrib
        ):
            child.getparent().classes.add("summary-school-row")
        child.drop_tree()
    return node


def _render_html(node: html.HtmlElement, include_root_tail: bool = False) -> str:
    parts = []
    for event, child in etree.iterwalk(node, events=("start", "end")):
        if not isinstance(child.tag, str):
            if event == "end" and child.tail:
                parts.append(child.tail)
            continue
        if event == "start":
            if child.tag in constants.BLOCKS:
                parts.append("\n")
            if child.text:
                parts.append(child.text)
        else:
            if child.tag in constants.BLOCKS:
                parts.append("\n")
            if child.tag in {"td", "th"}:
                parts.append("\t")
            if child.tail and (include_root_tail or child is not node):
                parts.append(child.tail)
    return re.sub(r"\n[ \t\n]*\n", "\n", "".join(parts))


def html_text(markup: str) -> str:
    node = _html_document(markup)
    return _render_html(node, include_root_tail=True) if node is not None else ""


def html_source(markup: str, warnings: list[str] | None = None) -> SourceText:
    node = _html_document(markup)
    if node is None:
        return source_text("", warnings)
    source = source_text(_render_html(node, include_root_tail=True), warnings)
    source.html_observations = collect_html_observations(node, _render_html)
    return source


def mail_text(blob: bytes) -> SourceText:
    ensure_size(blob, constants.MAX_MIME)
    try:
        msg = BytesParser(policy=policy.default).parsebytes(blob)
        body = msg.get_body(preferencelist=("html", "plain"))
        if body is None:
            # MHTML archives may label the start HTML segment inline in multipart/related.
            body = next(
                (
                    part
                    for part in msg.walk()
                    if part.get_content_type() in {"text/html", "text/plain"}
                    and not part.is_attachment()
                ),
                None,
            )
        if body is None:
            raise ParseFailure("TEXT_EMPTY")
        data = body.get_payload(decode=True)
        if not isinstance(data, bytes):
            raise ParseFailure("FILE_DAMAGED")
        warnings = (
            ["邮件正文超过解析上限，仅保留开头内容。"]
            if len(data) > constants.MAX_MARKUP
            else []
        )
        value = decode_text(
            data[: constants.MAX_MARKUP], sniff=True, charset=body.get_content_charset()
        )
        if body.get_content_type() == "text/html":
            return html_source(value, warnings)
        return source_text(value, warnings)
    except (ValueError, TypeError, RecursionError, UnicodeError):
        raise ParseFailure("FILE_DAMAGED") from None


def xml_text(blob: bytes) -> str:
    try:
        root = SafeXML.fromstring(blob, forbid_dtd=True)
    except (DefusedXmlException, ParseError, ValueError, LookupError):
        raise ParseFailure("FILE_DAMAGED") from None
    parts = []
    for node in root.iter():
        snippet = (node.text or "").strip()
        if snippet:
            key = node.tag.rsplit("}", 1)[-1]
            parts.append(
                f"{key}：{snippet}" if key.casefold() in constants.ALIAS else snippet
            )
        if node.tail and node.tail.strip():
            parts.append(node.tail.strip())
    return "\n".join(parts)


def _zip_format(blob: bytes, declared: str) -> ResumeFormat:
    try:
        with ZipFile(BytesIO(blob)) as archive:
            names = archive.namelist()
            if len(names) > 2048:
                raise ParseFailure("FILE_LIMIT")
            if "word/document.xml" in names:
                return ResumeFormat("docx", "docx")
            if "xl/workbook.xml" in names:
                return ResumeFormat("document", "xlsx")
            if "ppt/presentation.xml" in names:
                return ResumeFormat("document", "pptx")
            if (
                declared in constants.ZIP_SUFFIXES
                and "content.xml" in names
                and "mimetype" in names
            ):
                return ResumeFormat("document", declared)
    except (BadZipFile, OSError):
        raise ParseFailure("FILE_DAMAGED") from None
    raise ParseFailure("UNSUPPORTED_FORMAT")


def docx_text(blob: bytes) -> str:
    namespace = "{http://schemas.openxmlformats.org/wordprocessingml/2006/main}"
    paragraphs = []
    try:
        with ZipFile(BytesIO(blob)) as archive:
            selected = [
                entry
                for entry in archive.infolist()
                if entry.filename == "word/document.xml"
            ]
            if len(selected) != 1:
                raise ParseFailure("FILE_DAMAGED")
            entry = selected[0]
            if entry.flag_bits & 1:
                raise ParseFailure("FILE_ENCRYPTED")
            if entry.file_size > constants.MAX_MARKUP:
                raise ParseFailure("FILE_LIMIT")
            with archive.open(entry) as body:
                contents = body.read(constants.MAX_MARKUP + 1)
            ensure_size(contents, constants.MAX_MARKUP)
            root = SafeXML.fromstring(contents, forbid_dtd=True)
            for paragraph in root.iter(f"{namespace}p"):
                parts = []
                for node in paragraph.iter():
                    if node.tag == f"{namespace}t":
                        parts.append(node.text or "")
                    elif node.tag in {f"{namespace}tab", f"{namespace}br"}:
                        parts.append("\t" if node.tag.endswith("tab") else "\n")
                value = "".join(parts)
                if value:
                    paragraphs.append(value)
    except (
        BadZipFile,
        DefusedXmlException,
        OSError,
        ParseError,
        RuntimeError,
        ValueError,
    ):
        raise ParseFailure("FILE_DAMAGED") from None
    return "\n".join(paragraphs)


def validate_pdf(blob: bytes) -> None:
    try:
        pdf = PdfReader(BytesIO(blob), strict=False)
        if pdf.is_encrypted:
            raise ParseFailure("FILE_ENCRYPTED")
    except (PyPdfError, OSError, ValueError, RecursionError):
        raise ParseFailure("FILE_DAMAGED") from None


def vision_image(blob: bytes, *, encode: bool) -> bytes:
    try:
        with Image.open(BytesIO(blob), formats=("JPEG", "PNG", "BMP", "GIF")) as image:
            if image.width * image.height > constants.MAX_PIXELS:
                raise ParseFailure("FILE_LIMIT")
            if not encode:
                image.verify()
                return b""
            image = ImageOps.exif_transpose(image)
            image.thumbnail((4096, 4096))
            if image.mode in {"RGBA", "LA", "P"}:
                foreground = image.convert("RGBA")
                background = Image.new("RGBA", foreground.size, "white")
                background.alpha_composite(foreground)
                image = background.convert("RGB")
            elif image.mode != "RGB":
                image = image.convert("RGB")
            output = BytesIO()
            image.save(output, "JPEG", quality=90, optimize=True)
            value = output.getvalue()
            ensure_size(value, constants.MAX_VISION_IMAGE)
            return value
    except (OSError, ValueError, Image.DecompressionBombError):
        raise ParseFailure("FILE_DAMAGED") from None
