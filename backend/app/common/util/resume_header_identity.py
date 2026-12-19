"""Recover identity from the candidate's own headed section of an original document."""

import re
from dataclasses import replace
from itertools import pairwise
from pathlib import PurePath

from app.common.constants.resume_parser_constants import (
    BIRTH_CONFLICT,
    EDUCATION,
    PDF_WATERMARK,
    REVIEW_HEADER,
    WECHAT,
)
from app.common.constants.validation_constants import EMAIL_RE
from app.common.util.resume_demographics import MAX_HEADER_LINES
from app.common.util.resume_file_util import SourceText
from app.common.util.resume_identity_conflict import birth_conflict
from app.common.util.resume_layout_mapping import (
    candidate_header_name,
    enrich_document_identity,
)
from app.common.util.resume_profile_util import (
    contact_number_evidence,
    is_salutation,
    mobile_matches,
    normalize_contact_value,
    supported_number_type,
)
from app.common.util.resume_text_util import resume_compact_key
from app.common.util.text_util import normalize_phone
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
        for kind, matches in ((1, mobile_matches(line)), (2, EMAIL_RE.finditer(line))):
            for match in matches:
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
    if not _SHORT_NAME.fullmatch(candidate) or "简历" in candidate:
        return False
    if is_salutation(candidate):
        # A matching form of address is not a competing full name.
        return not name.startswith(candidate[:-2])
    return candidate != name and (candidate[0] == name[0] or candidate != stem)


def scoped_biography(source: SourceText) -> SourceText:
    """Map a conflicting document without adopting the embedded biography."""
    conflict = birth_conflict(source.value)
    if not conflict:
        return source
    lines = source.value.splitlines(keepends=True)
    start = sum(map(len, lines[: conflict.name_line - 1]))
    end = len(source.value)
    observations = tuple(
        item
        for item in source.html_observations
        if item.section == "basic" and item.quote in source.value[:start]
    )
    # Keep separate, bounded template rows after a nested biography. Without
    # the original DOM, the end is unknown, so only use the preceding text.
    for item in source.html_observations:
        if item.field != "workContent" or not item.row_quote or not item.quote:
            continue
        offset = source.value.find(item.quote)
        if not (0 <= offset <= start < offset + len(item.quote)):
            continue
        if source.value.count(item.quote) != 1 or item.quote not in item.row_quote:
            continue
        start, end = offset, offset + len(item.quote)
        prefix = item.row_quote.partition(item.quote)[0].rstrip()
        observations = tuple(
            replace(other, row_quote=prefix, print_quote=None)
            if other.row_quote == item.row_quote
            else other
            for other in source.html_observations
            if other is not item
        )
        break
    # Keep character positions and line numbers in the unchanged original.
    masked = re.sub(r"[^\r\n]", " ", source.value[start:end])
    return replace(
        source,
        warnings=list(dict.fromkeys([*source.warnings, BIRTH_CONFLICT])),
        value=source.value[:start] + masked + source.value[end:],
        html_observations=observations,
        layout_lines=[],
    )


def _contact_window(source: SourceText, anchor: int) -> list[str]:
    preceding = source.value[:anchor].rstrip().splitlines()[-2:]
    if any(_THIRD_PARTY.search(line) for line in preceding):
        return []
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
    return window


def _html_header_name(
    source: SourceText, contacts: list[Contact], *, allow_salutation: bool = False
) -> str | None:
    """Use only the candidate name field of a recognized, unambiguous template."""
    names = {
        item.quote
        for item in source.html_observations
        if item.section == "basic" and item.field == "name" and item.quote == item.value
    }
    if len(names) != 1:
        return None
    name = names.pop()
    start = source.value.find(name)
    if (
        start < 0
        or source.value.count("\n", 0, start) >= MAX_HEADER_LINES
        or candidate_header_name(name) != name
        or name in {"匿名", "保密", "未知", "未填写", "求职者", "候选人"}
        or name.endswith("某")
        or (is_salutation(name) and (not allow_salutation or len(name) <= 2))
    ):
        return None
    # A contact quoted elsewhere in the document may belong to a referee.
    # Require the same header, or an exchange card explicitly naming the owner.
    anchor = source.value.rfind("\n", 0, start) + 1
    window = _contact_window(source, anchor)
    if not window:
        return None
    found = _header_contacts(window)
    for contact in contacts:
        if contact.contact_type == 3:
            value = re.escape(contact.value.strip())
            if not (
                re.search(rf"(?m)^\s*微信号?\s*[:：]\s*{value}\s*$", "\n".join(window))
                or re.search(
                    rf"(?m)^\s*{re.escape(name)}的微信号\s*[:：]\s*{value}\s*$",
                    source.value,
                )
            ):
                return None
        elif set(found.get(contact.contact_type, ())) != {
            normalize_contact_value(contact)
        }:
            return None
    return name


def _retain_contacts(profile, evidence, keep):
    """Remove discarded contacts and move their surviving peers' proofs together."""
    indexes = {str(old): new for new, old in enumerate(keep)}
    profile.contacts = [profile.contacts[index] for index in keep]
    retained = []
    for item in evidence:
        if item.field.startswith("contacts."):
            index, dot, field = item.field.removeprefix("contacts.").partition(".")
            if index not in indexes:
                continue
            item = item.model_copy(
                update={"field": f"contacts.{indexes[index]}{dot}{field}"}
            )
        retained.append(item)
    evidence[:] = retained


def reconcile_html_contacts(
    profile: ResumeProfile, evidence: list[EvidenceItem], source: SourceText
) -> None:
    """Exclude virtual lines and chat-only values, then verify an exchange card."""
    chats = [o.quote for o in source.html_observations if o.field == "chat"]
    body = source.value
    if not chats and not re.search("虚拟|微信|wechat", body, re.IGNORECASE):
        return
    for chat in chats:
        body = body.replace(chat, "\n")
    phones, wechat = contact_number_evidence(body)
    keep = [
        i
        for i, contact in enumerate(profile.contacts)
        if supported_number_type(contact, phones, wechat)
        and (not chats or contact.contact_type == 1 or contact.value in body)
    ]
    if len(keep) != len(profile.contacts):
        _retain_contacts(profile, evidence, keep)

    card = next((o for o in source.html_observations if o.field == "exchange"), None)
    if not card or card.quote not in source.value or len(profile.contacts) >= 30:
        return
    # An exchange card can verify the account even when the header only
    # contains a salutation. Never use that salutation to supply a missing name.
    name = _html_header_name(
        source, [] if profile.basic.name else profile.contacts, allow_salutation=True
    )
    if not name or name not in body or profile.basic.name not in (None, name):
        return
    label = re.fullmatch(
        rf"{re.escape(name)}的(微信号|手机号)[:：]\s*(\S+)", card.quote
    )
    if not label or label[2] != card.value:
        return
    if label[1] == "微信号" and WECHAT.fullmatch(card.value):
        contact = Contact(contact_type=3, value=card.value)
    elif label[1] == "手机号" and (phone := normalize_phone(card.value)):
        if phone not in contact_number_evidence(source.value)[0]:
            return
        contact = Contact(contact_type=1, value=phone)
    else:
        return
    if not profile.basic.name and not is_salutation(name):
        profile.basic.name = name
        evidence.append(source.evidence("basic.name", name))
    if not any(c.contact_type == contact.contact_type for c in profile.contacts):
        evidence.append(
            source.evidence(f"contacts.{len(profile.contacts)}.value", card.quote)
        )
        profile.contacts.append(contact)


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
        elif name := _html_header_name(source, profile.contacts):
            profile.basic.name = name
            evidence.append(source.evidence("basic.name", name))
        elif warnings is not None and (name := _isolated_header_name(source)):
            profile.basic.name = name
            evidence.append(source.evidence("basic.name", name))
            warnings.append(REVIEW_HEADER)
    if profile.basic.name and not profile.contacts:
        _recover_header_contacts(profile, evidence, source)
    reconcile_html_contacts(profile, evidence, source)


def _recover_header_contacts(profile, evidence, source):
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
        for kind, values in _header_contacts(_contact_window(source, anchor)).items():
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
