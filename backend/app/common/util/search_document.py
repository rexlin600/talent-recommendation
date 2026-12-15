"""Shared field shapes and the single text boundary for ES and vector projection."""

import re
from collections.abc import Mapping
from datetime import date, time, timedelta
from decimal import Decimal
from hashlib import sha256
from unicodedata import normalize

from app.common.util.credential_privacy import mask_credential_identifiers
from app.common.util.resume_contact_mask import ResumeContactMask

KEY = {"type": "keyword", "ignore_above": 1024}
TEXT = {"type": "text", "analyzer": "smartcn"}
LABEL = {**TEXT, "fields": {"keyword": KEY}}
LONG = {"type": "long"}
NUMBER = {"type": "integer"}
DATE = {"type": "date"}
BOOL = {"type": "boolean"}
MONEY = {"type": "scaled_float", "scaling_factor": 100}
STORED = {"type": "object", "enabled": False}


def nested(**fields):
    return {"type": "nested", "dynamic": "strict", "properties": fields}


def obj(**fields):
    return {"type": "object", "dynamic": "strict", "properties": fields}


_CONTACT = ResumeContactMask([])
# Unknown organizations, contact or identity disclosures must stay out of model
# input, even when the source happens to be a free-text work description.
_PRIVATE = re.compile(
    r"姓名|联[络系]人|联系人|先生|女士|身份证|证件号|联系方式|(?:联系|固定)?电话(?=\s*[:：0-9*])|手机号码?|微信号?|"
    r"住址|家庭地址|户籍|出生日期|性别|婚姻|婚育|邮箱|电子邮件|简历编号|"
    r"有限公司|股份公司|集团公司|[\u3400-\u9fffA-Za-z]{2,}公司|"
    r"(?:https?://|www\.|@|\b(?:corp|inc|ltd|llc|wechat|wxid|email)\b)|\d{6}",
    re.IGNORECASE,
)
_MASK_SPLIT = re.compile(r"[。；;\r\n]+")
_GENERIC = {
    "等",
    "等等",
    "无内容",
    "略",
    "未提及",
    "保密",
    "未知",
    "不限",
    "其他",
    "暂无",
    "无",
    "不详",
    "无要求",
    "不适用",
}


def clean_text(text):
    return mask_credential_identifiers(_CONTACT.text(text or ""))


def plain(value):
    """JSON-safe archive values. Never mask identifiers such as city codes."""
    if isinstance(value, Mapping):
        return {k: plain(v) for k, v in value.items()}
    if isinstance(value, (list, tuple)):
        return [plain(v) for v in value]
    if isinstance(value, (date, time)):
        return value.isoformat()
    if isinstance(value, (Decimal, timedelta)):
        return str(value)
    if isinstance(value, bytes):
        return value.hex()
    if isinstance(value, str):
        return _CONTACT.text(value)
    return value


def text_key(value):
    """Compare formatting only. Do not discard negations, plus signs or qualifiers."""
    return " ".join(normalize("NFKC", value).casefold().split()).strip("。; ")


class Redactor:
    def __init__(self, private_names):
        names = sorted(
            {
                name
                for v in private_names
                if v and v.strip()
                for name in (v.strip(), normalize("NFKC", v).strip())
            },
            key=lambda v: (-len(v), v),
        )
        self.private = (
            re.compile("|".join(map(re.escape, names)), re.IGNORECASE)
            if names
            else None
        )

    def scrub(self, value):
        masked = clean_text(value)
        if self.private:
            masked = self.private.sub("****", masked)
            # Mask mixed-width spellings without normalizing unrelated text.
            normalized = normalize("NFKC", masked)
            if normalized != masked and self.private.search(normalized):
                masked = self.private.sub("****", normalized)
        pieces = [
            item.strip()
            for item in _MASK_SPLIT.split(masked)
            if item.strip() and not _PRIVATE.search(normalize("NFKC", item))
        ]
        result = " ".join("；".join(pieces).split())
        bare = result.replace("****", "").strip(" :：,，;；-")
        return result if bare not in _GENERIC and any(c.isalpha() for c in bare) else ""


def semantic_state(unit, text, enabled):
    """Never truncate a whole scope. Bound input conservatively without a remote tokenizer."""
    from app.core.vector.schema import MAX_TEXT_BYTES

    raw = text.encode("utf-8")
    state = "insufficient"
    if enabled and text:
        # Upper bound for a byte-level tokenizer. Reject uncertain inputs before
        # sending a batch, so a long outlier cannot strand unrelated publications.
        state = "eligible" if len(raw) <= min(MAX_TEXT_BYTES, 8192) else "too_long"
    unit.update(
        input_state=state,
        input_hash=sha256(raw).hexdigest() if state == "eligible" else None,
    )


def vector_inputs(domain, doc):
    """Reassemble the model input from the same ES edition during delivery and audit."""
    if domain == "job":
        from app.services.job.search import render

        units = [doc]
        version = ("job_id", "facts_token", "portrait_token")
    else:
        from app.services.talent.search import render

        units = doc.get("experiences", ())
        version = ("talent_id", "profile_version")
    for unit in units:
        if unit["input_state"] != "eligible":
            continue
        row = {k: doc[k] for k in ("tenant_id", "generation", *version)}
        if domain == "talent":
            row["scope_type"] = unit["kind"]
        yield dict(
            row,
            scope_id=unit["scope_id"],
            input_hash=unit["input_hash"],
            embedding_text=render(unit),
        )
