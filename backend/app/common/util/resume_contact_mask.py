"""Hide contact values while keeping surrounding source text intact."""

import re
import unicodedata
from collections.abc import Sequence

from app.common.util.resume_demographics import HTML_GENDER_ICON_LOCATION
from app.schemas.resume.profile import Contact
from app.schemas.resume.response import SourceEvidence

MASKED_CONTACT = "****"
_PHONE_GAP = r"[ \t\u00a0\u202f()·.\-–—−]{0,4}"
_MOBILE = re.compile(
    rf"(?<![0-9])(?:\+?86{_PHONE_GAP})?\(?1[3-9][0-9](?:{_PHONE_GAP}[0-9]){{8}}(?![0-9])"
)
_EMAIL = re.compile(r"[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}")
_SEPARATOR = r"(?:[ \t]*[:=][ \t]*(?:\n[ \t]*)?|[ \t]+|\n[ \t]*)"
_MESSAGE_LABEL = re.compile(
    r"(?<![A-Za-z0-9_])(?:微信(?:号|账号|\s*id)?|wechat(?:\s*id)?|wxid|qq(?:号)?|钉钉(?:号|账号)?)"
    + _SEPARATOR
    + r"(?P<value>[\w.@+\-]{2,64})",
    re.IGNORECASE,
)
_PHONE_LABEL = re.compile(
    r"(?<![A-Za-z0-9_])(?:手机号(?:码)?|手机|联系电话|固定电话|座机|电话|移动电话|phone|mobile|tel\.?)"
    + _SEPARATOR
    + r"(?P<value>\+?\(?[0-9][0-9 \t().\-–—−]{3,32}[0-9])",
    re.IGNORECASE,
)
_EMAIL_LABEL = re.compile(
    r"(?<![A-Za-z0-9_])(?:电子邮箱|邮箱(?:地址)?|邮件地址|e-?mail)"
    + _SEPARATOR
    + r"(?P<value>[\w.+-]+@[\w.-]+\.[\w-]+)",
    re.IGNORECASE,
)
_CONTACT_FIELD = re.compile(r"contacts\.\d+\.value")
_CONTACT_TOKEN = re.compile(r"[\w.@+\-]{2,128}")


def _comparable_text(text: str) -> str:
    """Fold character variants without shifting the positions of source characters."""

    def one_character(character: str) -> str:
        folded = unicodedata.normalize("NFKC", character)
        return folded if len(folded) == 1 else character

    return "".join(map(one_character, text))


class ResumeContactMask:
    def __init__(
        self, contacts: list[Contact], evidence: Sequence[SourceEvidence] = ()
    ):
        values = {
            _comparable_text(item.value.strip())
            for item in contacts
            if item.value.strip()
        }
        for item in evidence:
            if item.quote and _CONTACT_FIELD.fullmatch(item.field):
                value = _comparable_text(item.quote.strip().strip('"'))
                if _CONTACT_TOKEN.fullmatch(value):
                    values.add(value)
        self.known = (
            re.compile(
                r"(?<![A-Za-z0-9_.-])(?:"
                + "|".join(
                    re.escape(value) for value in sorted(values, key=len, reverse=True)
                )
                + r")(?![A-Za-z0-9_.-])",
                re.IGNORECASE,
            )
            if values
            else None
        )

    def text(self, value: str | None) -> str | None:
        if not value:
            return value
        comparable = _comparable_text(value)
        spans = [
            match.span()
            for pattern in (_MOBILE, _EMAIL)
            for match in pattern.finditer(comparable)
        ]
        if self.known:
            spans.extend(match.span() for match in self.known.finditer(comparable))
        spans.extend(
            match.span("value")
            for pattern in (_MESSAGE_LABEL, _EMAIL_LABEL)
            for match in pattern.finditer(comparable)
        )
        spans.extend(
            match.span("value")
            for match in _PHONE_LABEL.finditer(comparable)
            if not _MOBILE.search(match["value"])
        )
        if not spans:
            return value
        pieces = []
        spans.sort()
        start, end = spans[0]
        cursor = 0
        for left, right in spans[1:]:
            if left < end:
                end = max(end, right)
            else:
                pieces.extend((value[cursor:start], MASKED_CONTACT))
                cursor, start, end = end, left, right
        pieces.extend((value[cursor:start], MASKED_CONTACT, value[end:]))
        return "".join(pieces)

    def evidence(self, item: SourceEvidence) -> SourceEvidence:
        if (
            item.field == "basic.genderCode"
            and item.location == HTML_GENDER_ICON_LOCATION
        ):
            return item
        quote = self.text(item.quote)
        if quote and quote == item.quote and _CONTACT_FIELD.fullmatch(item.field):
            quote = MASKED_CONTACT
        return item.model_copy(
            update={"quote": quote, "location": self.text(item.location)}
        )
