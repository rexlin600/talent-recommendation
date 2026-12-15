"""Encryption and keyed contact lookup for resume data."""

import base64
import binascii
import hmac
from functools import cached_property

from cryptography.fernet import Fernet, InvalidToken
from pydantic import SecretStr, TypeAdapter

from app.common.constants.resume_constants import MAX_PROFILE_BYTES
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError, MissingSetting
from app.schemas.resume.profile import ResumeProfile
from app.schemas.resume.response import EvidenceItem

_PARSE_EVIDENCE = TypeAdapter(list[EvidenceItem])


class ResumeCrypto:
    def __init__(self, key: SecretStr | None):
        self.key = key

    @cached_property
    def _key_material(self) -> tuple[bytes, bytes]:
        setting = self.key
        if setting is None:
            raise MissingSetting("RESUME_DATA_KEY")
        try:
            encoded = setting.get_secret_value().encode("ascii")
            decoded = base64.b64decode(encoded, altchars=b"-_", validate=True)
        except (ValueError, binascii.Error):
            raise MissingSetting("RESUME_DATA_KEY") from None
        if len(decoded) != 32:
            raise MissingSetting("RESUME_DATA_KEY")
        return encoded, decoded

    @cached_property
    def _cipher(self) -> Fernet:
        return Fernet(self._key_material[0])

    @cached_property
    def _search_key(self) -> bytes:
        return hmac.digest(self._key_material[1], b"resume-contact-search-v1", "sha256")

    @cached_property
    def _identity_key(self) -> bytes:
        return hmac.digest(
            self._key_material[1], b"talent-identity:tenant-0:v1", "sha256"
        )

    def identity_hash(self, key_type: str, variant: str, value: str) -> bytes:
        message = f"{key_type}:{variant}:{value}".encode()
        return hmac.digest(self._identity_key, message, "sha256")

    def contact_hash(self, contact_type: int, value: str) -> bytes:
        return hmac.digest(
            self._search_key, f"{contact_type}:{value}".encode(), "sha256"
        )

    def encrypt_profile(self, profile: ResumeProfile) -> bytes:
        payload = b"profile:" + profile.model_dump_json().encode()
        if len(payload) > MAX_PROFILE_BYTES:
            raise BusinessError(ErrorCode.RESOURCE_LIMIT, "档案字段总长度超过上限")
        return self._cipher.encrypt(payload)

    def decrypt(self, encrypted: bytes | str, context: bytes) -> bytes:
        try:
            plain = self._cipher.decrypt(encrypted)
        except InvalidToken:
            raise BusinessError(
                ErrorCode.DEPENDENCY_UNAVAILABLE, "档案解密失败"
            ) from None
        if not plain.startswith(context):
            raise BusinessError(ErrorCode.DEPENDENCY_UNAVAILABLE, "档案密文格式无效")
        return plain[len(context) :]

    def encrypt_contact(self, value: str, *, context: bytes = b"contact:") -> bytes:
        return self._cipher.encrypt(context + value.encode())

    def encrypt_parse_evidence(self, task_id: int, evidence: list[EvidenceItem]) -> str:
        context = f"parse-evidence:{task_id}:".encode()
        return self._cipher.encrypt(
            context + _PARSE_EVIDENCE.dump_json(evidence)
        ).decode("ascii")

    def decrypt_parse_evidence(
        self, task_id: int, ciphertext: str
    ) -> list[EvidenceItem]:
        context = f"parse-evidence:{task_id}:".encode()
        return _PARSE_EVIDENCE.validate_json(self.decrypt(ciphertext, context))


def structured_source_cipher(key: SecretStr | None) -> Fernet:
    if key is None:
        raise MissingSetting("RESUME_DATA_KEY")
    return Fernet(key.get_secret_value())
