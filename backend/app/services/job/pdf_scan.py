"""Find visually complete single-image scans for bounded page transcription."""

from io import BytesIO

from pypdf import PdfReader
from pypdf.errors import PyPdfError

from app.common.constants.resume_parser_constants import MAX_PIXELS, MAX_VISION_IMAGE
from app.common.util.resume_file_util import vision_image
from app.exception.resume_errors import ParseFailure
from app.services.job.document import NativePDF

MAX_PDF_VISION_PAGES = 8


def _full_page_image(page) -> bytes | None:
    if page.rotation:
        return None
    box = page.cropbox
    width, height = float(box.width), float(box.height)
    resources = page.get("/Resources")
    if min(width, height) <= 0 or not resources:
        return None
    xobjects = resources.get_object().get("/XObject")
    if not xobjects:
        return None
    images = xobjects.get_object()
    painted = []

    def collect(operator, args, matrix, _text_matrix):
        if operator == b"Do" and len(args) == 1:
            painted.append((args[0], tuple(matrix)))

    page.extract_text(visitor_operand_before=collect)
    if len(painted) != 1:
        return None
    name, (a, b, c, d, x, y) = painted[0]
    if (
        name not in images
        or abs(b) > 0.01
        or abs(c) > 0.01
        or not width * 0.90 <= a <= width * 1.05
        or not height * 0.90 <= d <= height * 1.05
        or abs(x - float(box.left)) > width * 0.05
        or abs(y - float(box.bottom)) > height * 0.05
        or abs(x + a - float(box.right)) > width * 0.05
        or abs(y + d - float(box.top)) > height * 0.05
    ):
        return None
    item = images[name].get_object()
    if (
        item.get("/Subtype") != "/Image"
        or not 0 < item.get("/Width", 0) * item.get("/Height", 0) <= MAX_PIXELS
    ):
        return None
    image = page.images[name]
    if (
        image.data.startswith(b"\xff\xd8")
        and len(image.data) <= MAX_VISION_IMAGE
        and max(image.image.size) <= 4096
    ):
        # Keep an existing JPEG sharp, as in the resume image path.
        vision_image(image.data, encode=False)
        return image.data
    return vision_image(image.data, encode=True)


def scan_page_images(blob: bytes, probe: NativePDF) -> dict[int, bytes] | None:
    """Return images when every page without reliable native text can be handled."""
    scan_pages = set(probe.unread_image_pages)
    if not scan_pages or len(scan_pages) > MAX_PDF_VISION_PAGES:
        return None
    native_pages = (
        {number for _, _, number in probe.document.pages} if probe.document else set()
    )
    visuals = {}
    try:
        pdf = PdfReader(BytesIO(blob), strict=False)
        for number, page in enumerate(pdf.pages, 1):
            if number in scan_pages:
                image = _full_page_image(page)
                if image is None:
                    return None
                visuals[number] = image
            elif number not in native_pages:
                contents = page.get_contents()
                if contents is not None and contents.get_data().strip():
                    return None
    except (
        ParseFailure,
        PyPdfError,
        OSError,
        ValueError,
        TypeError,
        IndexError,
        KeyError,
        RecursionError,
    ):
        return None
    return visuals
