"""Recover identity from the candidate's own headed section of an original document."""

import re

from app.common.constants.validation_constants import EMAIL_RE, MOBILE_RE
from app.common.util.resume_file_util import SourceText
from app.common.util.resume_layout_mapping import enrich_document_identity
from app.common.util.resume_profile_util import normalize_contact_value
from app.common.util.resume_text_util import resume_compact_key
from app.schemas.resume.profile import Contact, ResumeProfile
from app.schemas.resume.response import EvidenceItem

_THIRD_PARTY = re.compile(
    r"推荐人|介绍人|证明人|紧急联系|招聘方|招聘人员|招聘顾问|猎头|人事联系|公司电话|"
    r"客户(?:联系|电话|邮箱)|推荐机构|模板示例|recruiter|reference contact|emergency contact",
    re.IGNORECASE,
)
_NEXT_SECTION = re.compile(
    r"^\s*(?:工作经历|教育经历|教育背景|项目经历|自我评价|社会实践|工作经验)(?:\s*[:：]|\s*$)"
)
_CONTACT_LABEL = {
    1: re.compile(
        r"(?:手机(?:号码?)?|电话|mobile|phone|tel)\s*[:：]?\s*$", re.IGNORECASE
    ),
    2: re.compile(r"(?:邮\s*箱|电子邮件|e-?mail)\s*[:：]?\s*$", re.IGNORECASE),
}


def recover_header_identity(
    profile: ResumeProfile, evidence: list[EvidenceItem], source: SourceText
) -> None:
    """Supply missing fields only when their original lines can be checked together."""
    if not profile.basic.name:
        fields = {}
        proofs = []
        enrich_document_identity(fields, source, proofs)
        if name := fields.get("basic", {}).get("name"):
            profile.basic.name = name
            evidence.extend(item for item in proofs if item.field == "basic.name")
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
        for line in source.value[anchor:].splitlines()[:10]:
            if _NEXT_SECTION.fullmatch(line) or _THIRD_PARTY.search(line):
                break
            window.append(line)
        candidates = {}
        for line in window:
            for kind, pattern in ((1, MOBILE_RE), (2, EMAIL_RE)):
                for match in pattern.finditer(line):
                    quote = match.group()
                    if line.strip() != quote and not _CONTACT_LABEL[kind].search(
                        line[: match.start()]
                    ):
                        continue
                    contact = Contact(contact_type=kind, value=quote)
                    if value := normalize_contact_value(contact):
                        candidates.setdefault(kind, {})[value] = quote
        for kind, values in candidates.items():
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
