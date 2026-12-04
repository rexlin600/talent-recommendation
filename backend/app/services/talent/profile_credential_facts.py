"""Build evidence-backed qualification facts from a frozen portrait input."""

import re
from datetime import date, datetime
from unicodedata import normalize

from app.common.util.credential_privacy import (
    credential_text_for_matching,
    mask_credential_identifiers,
)
from app.common.util.resume_contact_mask import ResumeContactMask
from app.common.util.resume_text_util import resume_lookup_key

_CERTIFICATE = "resume_certificate"
_SELF_EVALUATION = "resume_self_evaluation"
_HOLDER_FIELDS = {
    _SELF_EVALUATION: ("strengths", "specialties", "summary"),
    "resume_work_experience": ("responsibilities", "work_content", "work_achievements"),
    "resume_project_experience": (
        "responsibilities",
        "project_content",
        "project_achievements",
    ),
}
_MASK = ResumeContactMask([])
_CLASS = r"(?:A[1-3]|B[12]|C[1-6]|[DEFMNP])"
_CLASSES = rf"{_CLASS}(?:\s*(?:[、/+和与及,]\s*)?{_CLASS})*"
_CLASS_CODES = re.compile(_CLASS, re.IGNORECASE)
_LICENSE_NAME = (
    r"(?:(?:中华人民共和国)?(?:机动车|(?:小型)?汽车|摩托车)?(?:驾驶执照|驾驶证|驾照)"
    r"|driv(?:er(?:['’]s)?|ing)\s+licen[cs]e)"
)
_CLASS_FIELD = r"(?:准驾车型|驾照类型|驾驶证类型|驾驶证类别|准驾类别)\s*:?\s*"
_VEHICLE_CLASS = r"(?:小型(?:自动挡)?汽车|小型载客汽车)\s*[·:]\s*"
_LICENSE = re.compile(
    rf"(?:(?P<before>{_CLASSES})\s*(?:类|型|级)?\s*{_LICENSE_NAME}|"
    rf"{_LICENSE_NAME}(?:\s*[:(]?\s*(?:{_CLASS_FIELD}|{_VEHICLE_CLASS})?"
    rf"(?P<after>{_CLASSES})\s*\)?)?)",
    re.IGNORECASE,
)
_SCOPE_CLASSES = re.compile(
    rf"(?:{_CLASS_FIELD})?(?P<classes>{_CLASSES})", re.IGNORECASE
)
_EXPLICIT_SCOPE_CLASSES = re.compile(
    rf"{_CLASS_FIELD}(?P<classes>{_CLASSES})", re.IGNORECASE
)
_DECLARATION = re.compile(
    r"(?P<subject>本人|我)?\s*(?P<past>原已|原先|之前|曾经|曾)?"
    r"(?:现已|目前已?|现在已?|已经|已|现)?\s*"
    r"(?:持有|持|拥有|有|具备|取得|获取|获得|考取|领取|领有)\s*(?P<name>.+)"
)
_LICENSE_FIELD = re.compile(rf"{_LICENSE_NAME}\s*:\s*(?P<value>.+)", re.IGNORECASE)
_BULLET = re.compile(r"^\s*(?:[-•●◆]|\d{1,2}[、.\)])\s*")
_SENTENCE = re.compile(r"[。！？；;\n]+")
_CLAUSE = re.compile(r"[,，]")
_REQUIREMENT = re.compile(
    r"岗位要求|职位要求|任职资格|任职要求|招聘要求|应聘者|候选人需|录用条件"
)
_UNSUBSTANTIATED = re.compile(
    r"尚未|未持|未取得|未获得|未考取|没有|无驾照|无驾驶证|不持有|不具备|"
    r"报考|备考|培训|学习|报名|模拟|考试|考取中|办理中|计划|有意|希望|准备|"
    r"打算|需要|期待|优先|须持|需持"
)
_BARE_CLASS = re.compile(_CLASSES, re.IGNORECASE)
_VALIDITY_NOTES = {
    "已过期": "expired",
    "已到期": "expired",
    "过期": "expired",
    "已失效": "expired",
    "已注销": "revoked",
    "已吊销": "revoked",
    "已撤销": "revoked",
    "注销": "revoked",
    "吊销": "revoked",
    "撤销": "revoked",
    "暂扣": "suspended",
    "已暂扣": "suspended",
    "吊扣": "suspended",
    "已吊扣": "suspended",
    "有效期长期": "valid",
    "有效期为长期": "valid",
    "长期有效": "valid",
    "永久有效": "valid",
}
_INLINE_NOTE = re.compile(rf"\s*\((?P<note>{'|'.join(_VALIDITY_NOTES)})\)\s*$")


def _normalized(value):
    return normalize("NFKC", value.strip())


def _text(value):
    if not value or not value.strip():
        return None
    return _MASK.text(mask_credential_identifiers(value.strip()))


def _class_codes(value):
    return list(dict.fromkeys(x.group().upper() for x in _CLASS_CODES.finditer(value)))


def _license_classes(name, scope=None):
    """Return None for a different credential, [] for an undisclosed class."""
    match = _LICENSE.fullmatch(name)
    if not match:
        return None
    stated = match["before"] or match["after"]
    scoped = _scope_classes(scope) if scope else []
    by_name = _class_codes(stated) if stated else []
    if by_name and scoped and set(by_name) != set(scoped):
        # The frozen original descriptions remain available for review.
        return []
    return by_name or scoped


def _scope_classes(value):
    normalized = _normalized(credential_text_for_matching(value))
    if match := _SCOPE_CLASSES.fullmatch(normalized):
        return _class_codes(match["classes"])
    # A scope may include jurisdiction or other details outside the class label.
    categories = []
    for part in re.split(r"[;,。()]", normalized):
        if match := _EXPLICIT_SCOPE_CLASSES.fullmatch(part.strip()):
            categories.extend(_class_codes(match["classes"]))
    return list(dict.fromkeys(categories))


def _date(value):
    if isinstance(value, datetime):
        return value.date()
    if isinstance(value, date):
        return value
    try:
        return date.fromisoformat(value) if value else None
    except ValueError:
        return None


def _validity(issued, start, expiry, note, today, historical):
    note_key = (
        re.sub(r"[\s:。]", "", _normalized(credential_text_for_matching(note)))
        if note
        else ""
    )
    reported = _VALIDITY_NOTES.get(note_key)
    if reported in {"revoked", "suspended"}:
        return reported
    if expiry and any(value and value > expiry for value in (issued, start)):
        return "unknown"
    if any(value and value > today for value in (issued, start)):
        return "unknown" if reported == "expired" else "not_yet_valid"
    if expiry and expiry < today:
        return "expired"
    if reported == "expired":
        return reported if expiry is None else "unknown"
    if expiry or reported == "valid" and not historical:
        return "valid"
    return "unknown"


def _source(table, row, revisions, snippet):
    result = {
        "resumeId": str(row["resume_id"]),
        "revision": revisions.get(row["resume_id"]),
        "sourceType": table,
        "recordId": str(row["id"]),
        "snippet": _text(snippet)[:500],
    }
    if row.get("supplement_id") is not None:
        result["supplementId"] = str(row["supplement_id"])
    return result


def _fact(name, classes, row, source, today, past=False):
    issued, start, expiry = (
        _date(row.get(key)) for key in ("issued_on", "valid_from", "valid_until")
    )
    note = _text(row.get("validity_note"))
    return {
        "family": "driver_license" if classes is not None else "other",
        "licenseClasses": classes or [],
        "name": _text(name),
        "certificateId": str(row["certificate_id"])
        if row.get("certificate_id")
        else None,
        "issuerName": _text(row.get("issuer_name")),
        "credentialScope": _text(row.get("credential_scope")),
        "issuedOn": issued.isoformat() if issued else None,
        "validFrom": start.isoformat() if start else None,
        "validUntil": expiry.isoformat() if expiry else None,
        "validityNote": note,
        "possessionStatus": "historical" if past else "reported",
        "validityStatus": _validity(issued, start, expiry, note, today, past),
        "verificationStatus": "unverified",
        "source": source,
    }


def _bare_class_with_issuer(name, row, term):
    # Some catalogues list bare class codes as aliases. They are also language
    # grades, so the identifier alone supplies no evidence for a driver's licence.
    issuer, catalog_issuer = row.get("issuer_name"), term.get("qualifier")
    if not issuer or not catalog_issuer:
        return None
    if resume_lookup_key(issuer) != resume_lookup_key(catalog_issuer):
        return None
    classes = _license_classes(_normalized(term.get("label") or ""))
    stated = _class_codes(name)
    return stated if classes and set(classes) == set(stated) else None


def _structured(row, term):
    name = (row.get("certificate_name") or "").strip()
    if not name:
        return None
    normalized = _normalized(credential_text_for_matching(name))
    if _BARE_CLASS.fullmatch(normalized):
        classes = _bare_class_with_issuer(normalized, row, term)
        return (name, classes, False, None) if classes else None
    if re.search(_LICENSE_NAME, normalized, re.IGNORECASE) and _UNSUBSTANTIATED.search(
        normalized
    ):
        return None
    past = False
    declaration = _DECLARATION.fullmatch(normalized)
    if declaration and _LICENSE.search(declaration["name"]):
        normalized = declaration["name"]
        past = bool(declaration["past"])
    note = _INLINE_NOTE.search(normalized)
    if note:
        normalized = normalized[: note.start()]
    classes = _license_classes(normalized, row.get("credential_scope"))
    return name, classes, past, note["note"] if note else None


def _holder_claims(table, row):
    seen = set()
    for field in _HOLDER_FIELDS[table]:
        for sentence in _SENTENCE.split(row.get(field) or ""):
            if _REQUIREMENT.search(sentence):
                continue
            for original in _CLAUSE.split(sentence):
                quote = _BULLET.sub("", original).strip()
                if not quote or quote in seen:
                    continue
                seen.add(quote)
                normalized = _normalized(quote)
                mention = _DECLARATION.fullmatch(normalized)
                if mention:
                    if not mention["subject"] and table != _SELF_EVALUATION:
                        continue
                    name, past = mention["name"], bool(mention["past"])
                elif table == _SELF_EVALUATION and (
                    field_match := _LICENSE_FIELD.fullmatch(normalized)
                ):
                    value = field_match["value"]
                    if value in {"有", "持有", "已取得", "已考取"}:
                        name = "机动车驾驶证"
                    elif _BARE_CLASS.fullmatch(value):
                        name = f"机动车驾驶证({value})"
                    else:
                        continue
                    past = False
                else:
                    continue
                note = _INLINE_NOTE.search(name)
                if note:
                    name = name[: note.start()]
                if (classes := _license_classes(name)) is not None:
                    yield quote, classes, past, note["note"] if note else None


def credential_facts(frozen: dict, assessed_at: date | datetime) -> list[dict]:
    """Emit one JSON-safe qualification fact for each attributable source claim."""
    today = assessed_at.date() if isinstance(assessed_at, datetime) else assessed_at
    revisions = {row["resume_id"]: row["revision"] for row in frozen.get("sources", ())}
    primary = frozen["primary_resume_id"]
    certificates = frozen.get("knowledge", {}).get("certificate", {})
    facts = []
    for table in (_CERTIFICATE, *_HOLDER_FIELDS):
        for row in frozen["facts"].get(table, ()):
            historical = row["resume_id"] != primary
            if historical and not row.get("supplement_id"):
                continue
            if table == _CERTIFICATE:
                term = certificates.get(str(row.get("certificate_id")), {})
                if certificate := _structured(row, term):
                    name, classes, past, note = certificate
                    details = row | {"validity_note": row.get("validity_note") or note}
                    source = _source(table, row, revisions, name)
                    facts.append(
                        _fact(
                            name,
                            classes,
                            details,
                            source,
                            today,
                            past=past or historical,
                        )
                    )
            else:
                for quote, classes, past, note in _holder_claims(table, row):
                    source = _source(table, row, revisions, quote)
                    facts.append(
                        _fact(
                            "机动车驾驶证",
                            classes,
                            {"validity_note": note},
                            source,
                            today,
                            past=past or historical,
                        )
                    )
    return facts
