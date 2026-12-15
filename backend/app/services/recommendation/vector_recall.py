"""Validation of public recall labels shared by ES and the domain publishers."""

import re

from app.common.util.credential_privacy import mask_credential_identifiers
from app.common.util.resume_contact_mask import ResumeContactMask

_MASK = ResumeContactMask([])
_PRIVATE = re.compile(
    r"https?://|(?:姓名|住址|身份证|出生日期|性别|民族|婚姻|手机号|联系方式)\s*[:：]",
    re.IGNORECASE,
)


def safe_recall_label(value, *, maximum=100):
    if not isinstance(value, str):
        return ""
    text = " ".join(value.split())
    if (
        not text
        or len(text) > maximum
        or _PRIVATE.search(text)
        or "****" in text
        or mask_credential_identifiers(_MASK.text(text)) != text
    ):
        return ""
    return text
