from pathlib import PurePosixPath


def upload_name(value):
    name = PurePosixPath((value or "").replace("\\", "/")).name
    return (
        "".join(char for char in name if char.isprintable()).strip()[:256]
        or "未命名文件"
    )


def original_key(file_id: str, prefix: str) -> str:
    # Older records may already store a provider object key. New IDs never contain separators.
    return file_id if "/" in file_id else f"{prefix}/originals/{file_id}"
