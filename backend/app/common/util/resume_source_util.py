"""Reconstruct only attributable original quotes from older parse snapshots."""

import re
from collections.abc import Iterator

from app.common.constants.resume_constants import MAX_PREVIEW_LENGTH
from app.common.constants.validation_constants import EMAIL_RE, MOBILE_RE, PRIVATE_RE
from app.common.util.resume_contact_mask import ResumeContactMask
from app.common.util.resume_demographics import HTML_GENDER_ICON_LOCATION
from app.common.util.resume_file_util import SourceText
from app.common.util.resume_mapping_util import map_local_profile
from app.common.util.resume_profile_util import (
    _contact_evidence,
    contact_number_evidence,
    redact_resume_text,
)
from app.exception.resume_errors import ParseFailure
from app.schemas.resume.profile import Contact
from app.schemas.resume.response import EvidenceItem, SourceEvidence

_MASK = re.compile(r"\[(?:联系方式|电话|邮箱)\]")
_LINE_NUMBER = re.compile(r"第 (\d{1,7}) 行")
_CONTACT_PATH = re.compile(r"contacts\.(\d{1,3})\.value")
_LOCAL_PARSER = re.compile(r"resume-local-v\d+")
_TRUNCATION_WARNINGS = frozenset(
    {
        "文本超过解析上限，仅保留开头内容。",
        "网页超过解析上限，仅保留开头内容。",
        "邮件正文超过解析上限，仅保留开头内容。",
        "提取原文超过解析上限，仅保留开头内容。",
        "PDF 超过解析页数或原文长度上限，请核对其余内容。",
        "模型转写已截断，请对照原件核对。",
    }
)


def source_text_truncated(warnings: list[str]) -> bool:
    return bool(_TRUNCATION_WARNINGS.intersection(warnings))


def raw_parse_snapshot(
    raw: str, warnings: list[str], *, extraction_complete: bool = True
) -> dict:
    preview = redact_resume_text(ResumeContactMask([]).text(raw)) or ""
    return {
        "raw_only": True,
        "extraction_complete": extraction_complete,
        "warnings": [redact_resume_text(warning) for warning in warnings],
        "redacted_text": preview[:MAX_PREVIEW_LENGTH],
        "text_truncated": len(preview) > MAX_PREVIEW_LENGTH,
        "source_text_truncated": source_text_truncated(warnings),
    }


def needs_quote_recovery(evidence: list[EvidenceItem]) -> bool:
    return any(_MASK.search(item.quote) for item in evidence)


def needs_original_attributes(evidence: list[SourceEvidence]) -> bool:
    return any(
        item.quote is None
        and item.field == "basic.genderCode"
        and item.location == HTML_GENDER_ICON_LOCATION
        for item in evidence
    )


def recover_original_attributes(
    evidence: list[SourceEvidence], masked: list[EvidenceItem], original: SourceText
) -> list[SourceEvidence]:
    contenders = {
        item.quote
        for item in original.html_observations
        if item.section == "basic"
        and item.field == "genderCode"
        and item.location == HTML_GENDER_ICON_LOCATION
    }
    if len(contenders) != 1:
        return evidence
    quote = next(iter(contenders))
    return [
        item.model_copy(update={"quote": quote})
        if item.quote is None
        and item.field == "basic.genderCode"
        and item.location == HTML_GENDER_ICON_LOCATION
        and redact_resume_text(quote) == old.quote
        else item
        for item, old in zip(evidence, masked, strict=True)
    ]


def _redaction_passes(secrets: tuple[str, ...]):
    for secret in sorted(set(secrets), key=len, reverse=True):
        if secret:
            yield re.compile(re.escape(secret), re.IGNORECASE), "[联系方式]"
    yield MOBILE_RE, "[电话]"
    yield EMAIL_RE, "[邮箱]"
    yield PRIVATE_RE, "[联系方式]"


def _project_redactions(raw: str, secrets: tuple[str, ...]):
    text = raw
    boundaries: list[int | None] = list(range(len(raw) + 1))
    for pattern, marker in _redaction_passes(secrets):
        parts = []
        offsets = []
        cursor = 0
        for match in pattern.finditer(text):
            start, end = match.span()
            parts.extend((text[cursor:start], marker))
            offsets.extend(boundaries[cursor : start + 1])
            offsets.extend([None] * (len(marker) - 1))
            cursor = end
        if parts:
            text = "".join([*parts, text[cursor:]])
            boundaries = offsets + boundaries[cursor:]
    return text, boundaries


def _original_fragments(raw, projected, boundaries, item, secrets) -> Iterator[str]:
    line = _LINE_NUMBER.fullmatch(item.location or "")
    start = projected.find(item.quote)
    while start != -1:
        first, last = boundaries[start], boundaries[start + len(item.quote)]
        if (
            first is not None
            and last is not None
            and (line is None or raw.count("\n", 0, first) + 1 == int(line[1]))
        ):
            fragment = raw[first:last]
            # A trailing label mask can swallow additional text on the same
            # line. Without a closing anchor its original end is uncertain.
            if item.quote.endswith("[联系方式]") and PRIVATE_RE.search(fragment):
                start = projected.find(item.quote, start + 1)
                continue
            if redact_resume_text(fragment, secrets) == item.quote:
                yield fragment
        start = projected.find(item.quote, start + 1)


def _replay_contacts(raw: str, parser_version: str | None) -> dict[str, EvidenceItem]:
    if not _LOCAL_PARSER.fullmatch(parser_version or ""):
        return {}
    try:
        _, proof, _ = map_local_profile(SourceText(raw))
    except ParseFailure:
        return {}
    return {item.field: item for item in proof if _CONTACT_PATH.fullmatch(item.field)}


def _recover_contact_quote(
    item: EvidenceItem,
    index: str,
    raw: str,
    candidate: EvidenceItem | None,
    fragments: Iterator[str],
    contacts: list[Contact],
    secrets: tuple[str, ...],
    numbers: tuple[set[str], set[str]],
) -> str | None:
    if (
        candidate
        and candidate.quote in raw
        and (
            not _LINE_NUMBER.fullmatch(item.location or "")
            or item.location == candidate.location
        )
        and redact_resume_text(candidate.quote, secrets) == item.quote
        and _contact_evidence(contacts, [index], candidate.quote, numbers)
    ):
        return candidate.quote
    return _unique_fragment(
        fragment
        for fragment in fragments
        if _contact_evidence(contacts, [index], fragment, numbers)
        and sum(
            _contact_evidence(contacts, [str(other)], fragment, numbers)
            for other in range(len(contacts))
        )
        == 1
    )


def recover_source_quotes(
    evidence: list[EvidenceItem],
    raw: str | None,
    parser_version: str | None,
    contacts: list[Contact],
) -> list[SourceEvidence]:
    if not raw or not needs_quote_recovery(evidence):
        return [
            SourceEvidence(
                field=item.field,
                quote=None if _MASK.search(item.quote) else item.quote,
                location=item.location,
            )
            for item in evidence
        ]

    secrets = tuple(contact.value for contact in contacts)
    projected, boundaries = _project_redactions(raw, secrets)
    replayed = (
        _replay_contacts(raw, parser_version)
        if contacts
        and any(
            _MASK.search(item.quote) and _CONTACT_PATH.fullmatch(item.field)
            for item in evidence
        )
        else {}
    )
    numbers = contact_number_evidence(raw) if contacts else (set(), set())
    result = []
    for item in evidence:
        quote = item.quote
        if _MASK.search(quote):
            fragments = _original_fragments(raw, projected, boundaries, item, secrets)
            if contact_path := _CONTACT_PATH.fullmatch(item.field):
                quote = _recover_contact_quote(
                    item,
                    contact_path[1],
                    raw,
                    replayed.get(item.field),
                    fragments,
                    contacts,
                    secrets,
                    numbers,
                )
            else:
                quote = _unique_fragment(fragments)
        result.append(
            SourceEvidence(field=item.field, quote=quote, location=item.location)
        )
    return result


def _unique_fragment(fragments: Iterator[str]) -> str | None:
    first = next(fragments, None)
    return first if all(fragment == first for fragment in fragments) else None
