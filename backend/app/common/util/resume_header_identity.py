"""Recover identity from the candidate's own headed section of an original document."""

import re
from itertools import pairwise
from pathlib import PurePath

from app.common.constants.resume_parser_constants import (
    EDUCATION,
    PDF_WATERMARK,
    REVIEW_HEADER,
)
from app.common.constants.validation_constants import EMAIL_RE, MOBILE_RE
from app.common.util.resume_demographics import MAX_HEADER_LINES
from app.common.util.resume_file_util import SourceText
from app.common.util.resume_layout_mapping import enrich_document_identity
from app.common.util.resume_profile_util import normalize_contact_value
from app.common.util.resume_text_util import resume_compact_key
from app.schemas.resume.profile import Contact, ResumeProfile
from app.schemas.resume.response import EvidenceItem

_THIRD_PARTY = re.compile(
    r"推荐人|介绍人|证明人|紧急联系|招聘方|招聘人员|招聘顾问|猎头|人事联系|公司电话|"
    r"客户(?:联系|电话|邮箱)|推荐机构|模板示例|recruiter|reference contact|emergency contact|"
    r"紧急联络|联系人姓名|家属|同事电话|导师电话|学校电话",
    re.IGNORECASE,
)
_NEXT_SECTION = re.compile(
    r"^\s*(?:工作经历|教育经历|教育背景|项目经历|自我评价|社会实践|工作经验|实习经历|项目经验)(?:\s*[:：]|\s*$)"
)
_CONTACT_LABEL = {
    1: re.compile(
        r"(?:^|[\s|，,；;])(?:(?:联系|移动)?(?:手机|电话)(?:号码?)?|mobile|phone|tel)\s*[:：]?\s*$",
        re.IGNORECASE,
    ),
    2: re.compile(r"(?:邮\s*箱|电子邮件|e-?mail)\s*[:：]?\s*$", re.IGNORECASE),
}
_SHORT_NAME = re.compile(r"[\u3400-\u9fff]{2,4}")
_CONTACT_WINDOW = 11


def _header_contacts(lines: list[str]) -> dict[int, dict[str, str]]:
    candidates: dict[int, dict[str, str]] = {}
    for line in lines:
        for kind, pattern in ((1, MOBILE_RE), (2, EMAIL_RE)):
            for match in pattern.finditer(line):
                quote = match.group()
                if len(quote) > 320 or (
                    line.strip() != quote
                    and not _CONTACT_LABEL[kind].search(line[: match.start()])
                ):
                    continue
                contact = Contact(contact_type=kind, value=quote)
                if value := normalize_contact_value(contact):
                    candidates.setdefault(kind, {})[value] = quote
    return candidates


def name_differs_from_filename(name: str | None, filename: str | None) -> bool:
    """Use a plausible name in a filename only to flag discrepancies."""
    if not filename or not name or not _SHORT_NAME.fullmatch(name):
        return False
    stem = PurePath(filename).stem.strip()
    candidate = re.sub(r"[\s_-]+(?:个人)?简历$", "", stem)
    return bool(
        _SHORT_NAME.fullmatch(candidate)
        and "简历" not in candidate
        and candidate != name
        and (candidate[0] == name[0] or candidate != stem)
    )


def _isolated_header_name(source: SourceText) -> str | None:
    """A standalone heading is a review hint only when two contacts corroborate it."""
    if not (source.pages or source.visual_header):
        return None
    end = source.pages[0][1] if source.pages else len(source.value)
    lines = []
    for line in source.value[:end].splitlines()[:MAX_HEADER_LINES]:
        line = line.strip()
        if _NEXT_SECTION.match(line):
            break
        if _THIRD_PARTY.search(line) or re.search(r"姓\s*名\s*[:：]", line):
            return None
        if (
            not line
            or PDF_WATERMARK.fullmatch(line)
            or re.fullmatch(r"[\ue000-\uf8ff]+|个人简历|个人信息|基本信息|简历", line)
        ):
            continue
        lines.append(line)
    if len(lines) < 4 or not _SHORT_NAME.fullmatch(lines[0]):
        return None
    name = lines[0]
    if (
        name in EDUCATION
        or "简历" in name
        or "求职" in name
        or source.value.count(name) != 1
    ):
        return None
    romanized = re.fullmatch(r"[A-Z]{3,24}", lines[1])
    demographics = any(
        a in {"男", "女"} and re.fullmatch(r"\d{1,3}岁", b)
        for a, b in pairwise(lines[1:6])
    )
    if not (romanized or demographics):
        return None
    contacts = _header_contacts(lines[1:_CONTACT_WINDOW])
    return name if all(len(contacts.get(kind, {})) == 1 for kind in (1, 2)) else None


def recover_header_identity(
    profile: ResumeProfile,
    evidence: list[EvidenceItem],
    source: SourceText,
    *,
    warnings: list[str] | None = None,
) -> None:
    """Supply missing fields only when their original lines can be checked together."""
    if not profile.basic.name:
        fields = {}
        proofs = []
        enrich_document_identity(fields, source, proofs)
        if name := fields.get("basic", {}).get("name"):
            profile.basic.name = name
            evidence.extend(item for item in proofs if item.field == "basic.name")
        elif warnings is not None and (name := _isolated_header_name(source)):
            profile.basic.name = name
            evidence.append(source.evidence("basic.name", name))
            warnings.append(REVIEW_HEADER)
    if not profile.basic.name or profile.contacts:
        return
    name = resume_compact_key(profile.basic.name)
    proven = [
        item
        for item in evidence
        if item.field == "basic.name" and item.quote in source.value
    ]
    # An unlabelled name in a body paragraph or referee block is not a contact anchor.
    for item in proven:
        start = source.value.index(item.quote)
        before = source.value[:start].rsplit("\n", 1)[-1]
        header = (before + source.value[start:].split("\n", 1)[0]).strip()
        if len(header) > 128 or _THIRD_PARTY.search(header):
            continue
        if not (
            resume_compact_key(header) == name
            or re.search(r"姓\s*名|求职意向|意向岗位|性别|岁", header)
        ):
            continue
        anchor = start - len(before)
        preceding = source.value[:anchor].rstrip().splitlines()[-2:]
        if any(_THIRD_PARTY.search(line) for line in preceding):
            continue
        window = []
        end = next(
            (stop for start, stop, _ in source.pages if start <= anchor < stop),
            len(source.value),
        )
        for line in source.value[anchor:end].splitlines()[:MAX_HEADER_LINES]:
            if (
                len(window) >= _CONTACT_WINDOW
                or _NEXT_SECTION.match(line)
                or _THIRD_PARTY.search(line)
            ):
                break
            if line.strip():
                window.append(line)
        for kind, values in _header_contacts(window).items():
            if len(values) == 1:
                value, quote = next(iter(values.items()))
                position = source.value.find(quote, anchor)
                evidence.append(
                    source.evidence(
                        f"contacts.{len(profile.contacts)}.value", quote, position
                    )
                )
                profile.contacts.append(Contact(contact_type=kind, value=value))
        if profile.contacts:
            return
