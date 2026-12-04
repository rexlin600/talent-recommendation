"""Redact personal document identifiers from qualification disclosures."""

import re
from unicodedata import normalize

_DOCUMENT_LABEL = (
    r"公民身份号码|身份证(?:号(?:码)?|编号)?|身份号码|"
    r"(?:机动车驾驶证|驾驶证|驾照|驾驶执照|许可证|执业证|证件|证书|证照|档案)"
    r"(?:号(?:码)?|编号)|证号"
)
_LABELLED = re.compile(
    rf"(?P<label>{_DOCUMENT_LABEL})[ \t]*[:：#]?[ \t]*"
    r"(?P<identifier>[A-Za-z0-9*]+(?:[-· ][A-Za-z0-9*]+)*)",
    re.IGNORECASE,
)
_BARE_NUMBER = re.compile(r"\d(?:[ \t·-]*\d){5,}(?:[ \t]*[Xx])?")
_DATE = re.compile(r"\d{4}[- ]\d{1,2}(?:[- ]\d{1,2})?")
_MASKED_SUFFIX = re.compile(
    rf"[\s,;:()，；：（）]*(?:(?:{_DOCUMENT_LABEL})[\s:：#]*)?\*{{4}}[\s)）]*$"
)


def _single_width(character):
    folded = normalize("NFKC", character)
    return folded if len(folded) == 1 else character


def mask_credential_identifiers(value: str, *, mask_bare: bool = True) -> str:
    """Mask labelled identifiers and long bare numbers, preserving date literals."""
    comparable = "".join(map(_single_width, value))
    spans = [
        match.span("identifier")
        for match in _LABELLED.finditer(comparable)
        if any(character.isdecimal() for character in match["identifier"])
    ]
    if mask_bare:
        spans.extend(
            match.span()
            for match in _BARE_NUMBER.finditer(comparable)
            if not _DATE.fullmatch(match.group())
        )
    if not spans:
        return value
    output = []
    cursor = 0
    for start, end in sorted(spans):
        if start >= cursor:
            output.extend((value[cursor:start], "****"))
        cursor = max(cursor, end)
    output.append(value[cursor:])
    return "".join(output)


def credential_text_for_matching(value: str) -> str:
    """Keep the preceding disclosure usable when trailing identifiers are redacted."""
    return _MASKED_SUFFIX.sub("", mask_credential_identifiers(value)).strip()
