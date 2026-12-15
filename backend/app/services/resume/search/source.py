"""Read a consistent edition of a confirmed résumé, independently of portrait readiness."""

import re
from datetime import date, datetime
from decimal import Decimal

from sqlalchemy import and_, func, or_, select

from app.common.enums.resume_enums import ResumeStatus
from app.common.util.credential_privacy import mask_credential_identifiers
from app.common.util.datetime_util import api_time
from app.common.util.resume_contact_mask import ResumeContactMask
from app.common.util.resume_crypto_util import ResumeCrypto
from app.common.util.text_util import scrub
from app.common.util.value_util import fingerprint
from app.models import resume as tables
from app.models.talent import talent, talent_resume
from app.schemas.resume.profile import Contact

from .mapping import RESUME_MAPPING, SECTIONS

_FORMAT = fingerprint(RESUME_MAPPING)
_PRIVATE = re.compile(
    r"(?i)(?:https?://|www\.|mailto:|tel:)\S+|"
    r"(?:护照|身份证|证件|微信|微讯|wxid|wechat|QQ|钉钉)(?:号|号码|账号)?"
    r"\s*[:：#=]?\s*[a-z0-9._@+-]{3,}"
)


def _scalar(value):
    if isinstance(value, datetime):
        return api_time(value).isoformat()
    if isinstance(value, date):
        return value.isoformat()
    if isinstance(value, Decimal):
        return float(value)
    return value


def headers(connection, owners=None):
    """Capture ownership as well as revision. Rebinding need not change the résumé."""
    r, state = tables.resume.c, tables.resume_archive_state.c
    binding, owner = talent_resume.c, talent.c
    statement = (
        select(
            r.id.label("resume_id"),
            r.status,
            r.channel_code,
            r.platform_code,
            r.ingest_method,
            r.updated_at,
            state.revision,
            state.confirmed_at,
            state.profile_parse_task_id,
            # Automatic word binding can change detail rows without a new archive
            # revision. The same transaction refreshes this per-résumé snapshot.
            func.sha2(state.portrait_knowledge_snapshot, 256).label("snapshot_hash"),
            state.portrait_knowledge_snapshot["skill_refresh"][1]
            .as_integer()
            .label("lexicon_version"),
            binding.talent_id,
            binding.updated_at.label("bound_at"),
        )
        .select_from(
            tables.resume_archive_source.outerjoin(
                talent_resume, and_(binding.resume_id == r.id, binding.is_deleted == 0)
            ).outerjoin(talent, owner.id == binding.talent_id)
        )
        .where(
            r.is_deleted == 0,
            r.status == ResumeStatus.PARSED,
            state.confirmed_at.is_not(None),
            or_(
                binding.talent_id.is_(None),
                and_(
                    owner.tenant_id == 0,
                    owner.is_deleted == 0,
                    or_(
                        owner.retention_until.is_(None),
                        owner.retention_until >= func.current_date(),
                    ),
                ),
            ),
        )
        .order_by(r.id)
    )
    if owners is not None:
        statement = statement.where(r.id.in_(owners))
    result = {}
    for row in connection.execute(statement).mappings():
        data = dict(row, tenant_id=0, generation=row["revision"])
        data["source_key"] = fingerprint((_FORMAT, data))
        data.pop("profile_parse_task_id")
        data.pop("snapshot_hash")
        bound_at = data.pop("bound_at")
        data["updated_at"] = max(
            data["updated_at"], data["confirmed_at"], bound_at or data["updated_at"]
        )
        result[row["resume_id"]] = {k: _scalar(v) for k, v in data.items()}
    return result


def _mask(entries, crypto):
    # A contact can reappear in a free-text field without a label. Use known
    # values only in memory and fail closed if the local key cannot read them.
    return ResumeContactMask(
        [
            Contact.model_construct(
                contact_type=item["contact_type"],
                value=crypto.decrypt(
                    bytes.fromhex(item["value_cipher"]), b"contact:"
                ).decode(),
            )
            for item in entries or ()
        ]
    )


def _value(name, value, mask):
    if not isinstance(value, str):
        return _scalar(value)
    if name in ("current_city_code", "expected_city_code") and re.fullmatch(
        r"[0-9]{6}", value
    ):
        return value
    if name.endswith("concept_code") and re.fullmatch(
        r"[A-Za-z]{1,8}[0-9]{1,10}", value
    ):
        return value
    return mask_credential_identifiers(_PRIVATE.sub("****", scrub(mask.text(value))))


def _evidence(doc, snapshot, mask):
    """Only expose redacted quotations for rows present in this revision."""
    result = {}
    clips = (snapshot or {}).get("original_evidence") or {}
    for section in ("work_experiences", "project_experiences"):
        table, props = SECTIONS[section]
        for row in doc[section]:
            key = f"{doc['resume_id']}/{table.name}/{row['id']}"
            for clip in clips.get(key, ()):
                field = clip.get("field")
                if field not in props or not row.get(field) or not clip.get("quote"):
                    continue
                safe = {
                    name: _value(name, clip[name], mask)
                    for name in ("field", "quote", "location", "parse_snapshot_id")
                    if isinstance(clip.get(name), (str, int))
                }
                if isinstance(safe["quote"], str) and str(row[field]) in safe["quote"]:
                    result.setdefault(key, []).append(safe)
    return result


def documents(connection, rows, settings):
    """One SQL query per section per batch. Do not select raw files or parsing payloads."""
    if not rows:
        return {}
    docs = {key: dict(head) for key, head in rows.items()}
    crypto = ResumeCrypto(settings.resume_data_key)
    masks = {}
    for section, (table, properties) in SECTIONS.items():
        cols = table.c
        fields = [cols[name] for name in properties]
        if section == "basic":
            fields.append(cols.contact_entries)
        order = [cols.sort_no] if "sort_no" in cols else []
        query = (
            select(cols.resume_id, *fields)
            .where(cols.resume_id.in_(docs), cols.is_deleted == 0)
            .order_by(cols.resume_id, *order, cols.id)
        )
        for doc in docs.values():
            doc[section] = {} if section == "basic" else []
        for row in connection.execute(query).mappings():
            key = row["resume_id"]
            if section == "basic":
                masks[key] = _mask(row["contact_entries"], crypto)
            data = {
                name: _value(name, row[name], masks[key])
                for name in properties
                if row[name] is not None
            }
            if section == "basic":
                docs[key][section] = data
            else:
                docs[key][section].append(data)
        if section == "basic" and masks.keys() != docs.keys():
            raise RuntimeError("Confirmed résumé is missing its basic record")
    state = tables.resume_archive_state.c
    snapshots = dict(
        connection.execute(
            select(state.resume_id, state.portrait_knowledge_snapshot).where(
                state.resume_id.in_(docs)
            )
        ).all()
    )
    for key, doc in docs.items():
        doc["evidence"] = _evidence(doc, snapshots[key], masks[key])
        doc["source_hash"] = fingerprint(doc)
    return docs
