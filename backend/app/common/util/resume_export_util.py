"""Formatting and safety helpers for resume export files."""

from openpyxl.cell import WriteOnlyCell
from openpyxl.styles import Font

from app.common.constants.resume_export_constants import INVALID_CELL_CHARS
from app.common.util.file_util import upload_name


def mask_contact(value: str, kind: int) -> str:
    if kind == 1 and len(value) >= 7:
        return value[:3] + "****" + value[-4:]
    if kind == 2 and "@" in value:
        return value[:1] + "***@" + value.rsplit("@", 1)[1]
    return "***"


def safe_excel_value(value):
    if not isinstance(value, str):
        return value
    value = INVALID_CELL_CHARS.sub("", value)
    if value.lstrip().startswith(("=", "+", "-", "@")):
        value = "'" + value
    return value[:32767]


def write_headers(sheet, names) -> None:
    sheet.freeze_panes = "C2"
    cells = []
    for name in names:
        item = WriteOnlyCell(sheet, value=name)
        item.font = Font(bold=True)
        cells.append(item)
    sheet.append(cells)


def zip_entry_name(ordinal: int, file_name: str | None) -> str:
    name = upload_name(file_name or "简历原件").strip(". ") or "简历原件"
    return f"{ordinal:03d}-{name}"
