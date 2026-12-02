"""Inspect uploads and derive stable identifiers for retrying a batch."""

from dataclasses import dataclass
from hashlib import sha256

from fastapi import UploadFile

from app.common.constants.resume_constants import UPLOAD_MAX_BYTES
from app.common.util.file_util import upload_name

UPLOAD_OBJECT_ID_PREFIX = "upload-"


@dataclass(frozen=True)
class IncomingFile:
    ordinal: int
    name: str
    size: int
    digest: str
    file: UploadFile

    @property
    def error(self) -> tuple[str, str] | None:
        if self.size == 0:
            return "EMPTY_FILE", "文件为空，请更换原件"
        if self.size > UPLOAD_MAX_BYTES:
            return "FILE_TOO_LARGE", "单份文件不得超过 50 MiB"
        return None


def describe_upload(index: int, file: UploadFile) -> IncomingFile:
    size = getattr(file, "resume_source_size", None)
    digest = getattr(file, "resume_sha256", None)
    if size is None or digest is None:
        file.file.seek(0)
        hash_digest = sha256()
        size = 0
        while chunk := file.file.read(256 * 1024):
            size += len(chunk)
            hash_digest.update(chunk)
        digest = hash_digest.hexdigest()
    file.file.seek(0)
    return IncomingFile(index, upload_name(file.filename), size, digest, file)


def upload_has_changed(file: IncomingFile, before) -> bool:
    return before is None or (file.name, file.size, file.digest) != (
        before["file_name"],
        before["size_bytes"],
        before["sha256"],
    )


def intake_file_id(key: str, file: IncomingFile) -> str:
    return (
        UPLOAD_OBJECT_ID_PREFIX
        + sha256(f"{key}/{file.ordinal}/{file.digest}".encode()).hexdigest()
    )
