"""A separate human decision, never an automatic promotion of a job verdict."""

import logging
import re
from dataclasses import asdict

from sqlalchemy import select, update

from app.common.evidence_checks import (
    disclosed_values,
    driving,
    has_class,
    travel_intent,
)
from app.common.fact_definitions import DEFINITIONS
from app.common.util.database_util import actor_fields, database_now, one
from app.common.util.search_document import Redactor, text_key
from app.core.recommendation_access import require_permission
from app.core.search import withdrawals
from app.core.search.events import search_transaction
from app.dao.knowledge.fact_references import inactive, require_active, unavailable
from app.dao.talent.construction import lock_talents, mark_profile_pending
from app.dao.talent.profile import input_digest
from app.dao.talent.reviewed_facts import (
    ACTIVE,
    applicable,
    r,
    reviews,
    submitted_references,
)
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.schemas.talent.fact_review import FactReviewItem, FactReviewPage
from app.services.talent.search import project_many
from app.services.talent.search.documents import _FACTS, talent_documents
from app.services.talent.search.passages import current_value

logger = logging.getLogger(__name__)
_REJECT = re.compile(
    r"岗位要求|该岗位|符合要求|推荐|评分|匹配度|客户要求|加分项|更适合|判断为|[0-9]+分$|候选人|应聘|优先考虑"
)
_SAFE = Redactor([])


def _source(conn, ids):
    """Re-resolve permission, ownership, adoption and version on every human read."""
    docs = talent_documents(conn, list(ids), database_now(conn).date())
    if not docs:
        return {}
    projections = project_many(conn, docs)
    return {
        owner: (docs[owner], {p["passage_id"]: p for p in item["evidence_passages"]})
        for owner, item in projections.items()
    }


def _reference(p):
    return {k: p[k] for k in ("passage_id", "source_ref", "source_hash", "revision")}


def _candidate_key(p, text):
    return input_digest([p["scope_key"], p["revision"], text_key(text)])


def _already_submitted(conn, offers):
    # Hints from the retrieval projection can save a read. They can never
    # authorize a write. A new source for a pending fact still needs checking.
    refs = {}
    for batch_index, (doc, proposals) in enumerate(offers):
        owner = int(doc["talent_id"])
        for index, proposal in enumerate(proposals[:8]):
            if not all(
                k in proposal
                for k in (
                    "scope_key",
                    "revision",
                    "source_ref",
                    "source_hash",
                    "passage_id",
                )
            ):
                continue
            key = _candidate_key(proposal, (proposal.get("description") or "").strip())
            refs.setdefault((owner, key), []).append(
                ((batch_index, index), _reference(proposal))
            )
    seen = set()
    for key, (state, recorded) in submitted_references(conn, refs).items():
        for index, ref in refs[key]:
            if state != "pending" or ref in recorded or len(recorded) >= 8:
                seen.add(index)
    return seen


def propose_many(conn, offers, *, actor, run_id, producer):
    """Reload the authoritative sources once for a bounded set of locked owners."""
    owners = lock_talents(
        conn, [int(doc["talent_id"]) for doc, items in offers if items]
    )
    if not owners:
        return 0
    submitted = _already_submitted(conn, offers)
    pending = []
    for batch_index, (doc, proposals) in enumerate(offers):
        owner = int(doc["talent_id"])
        if owner not in owners:
            continue
        remaining = [
            p
            for index, p in enumerate(proposals[:8])
            if (batch_index, index) not in submitted
        ]
        if remaining:
            pending.append((owner, doc, remaining))
    if not pending:
        return 0
    source = _source(conn, sorted({owner for owner, _, _ in pending}))
    return sum(
        _queue(conn, owner, doc, items, source[owner], actor, run_id, producer)
        for owner, doc, items in pending
        if owner in source
    )


def propose(conn, doc, proposals, *, actor, run_id, producer):
    return propose_many(
        conn, [(doc, proposals)], actor=actor, run_id=run_id, producer=producer
    )


def _queue(conn, owner, doc, proposals, source, actor, run_id, producer):
    current, evidence = source
    if any(
        current.get(k) != doc.get(k)
        for k in ("profile_id", "profile_version", "resume_id", "resume_revision")
    ):
        return 0
    count = 0
    for proposal in proposals[:8]:
        p = evidence.get(proposal.get("passage_id"))
        text = (proposal.get("description") or "").strip()
        if (
            not p
            or not 4 <= len(text) <= 200
            or text not in p["text"]
            or _REJECT.search(text)
            or _SAFE.scrub(text) != text
            or "****" in text
        ):
            continue
        # Free statements are proposals. They acquire a typed definition only on review.
        key = _candidate_key(p, text)
        ref = _reference(p)
        entry = one(
            conn,
            select(reviews)
            .where(r.talent_id == owner, r.candidate_key == key)
            .with_for_update(),
        )
        if entry:
            if (
                entry["state"] == "pending"
                and ref not in entry["evidence_refs"]
                and len(entry["evidence_refs"]) < 8
            ):
                refs = [*entry["evidence_refs"], ref]
                conn.execute(
                    update(reviews)
                    .where(r.id == entry["id"])
                    .values(
                        evidence_refs=refs,
                        source_digest=input_digest(refs),
                        row_version=r.row_version + 1,
                        updated_by=actor,
                    )
                )
            continue
        conn.execute(
            reviews.insert().values(
                talent_id=owner,
                profile_id=current["profile_id"],
                profile_version=current["profile_version"],
                scope_type=p["section"],
                scope_key=p["scope_key"],
                candidate_json={"description": text},
                evidence_refs=[ref],
                source_digest=input_digest([ref]),
                candidate_key=key,
                producer_version=producer[:64],
                run_id=run_id,
                state="pending",
                actions=[],
                **actor_fields(actor),
            )
        )
        count += 1
    return count


def _view(row, current, retired, today):
    _, evidence = current.get(row["talent_id"], ({}, {}))
    p = applicable(row, evidence)
    state = row["state"]
    val = row["candidate_json"]
    code, version = row["facet_code"], row["definition_version"]
    if state in ACTIVE and (
        unavailable(val, retired)
        or not current_value(code, version, row["scope_type"], val, today)
    ):
        state = "invalid"
    if state in ("invalid", "revoked", "rejected"):
        p = None
    # A re-publication temporarily hides the source of an approved row.
    if not p and state in ("published", "pending"):
        state = "invalid"
    return FactReviewItem(
        id=str(row["id"]),
        talent_id=str(row["talent_id"]),
        state=state,
        row_version=row["row_version"],
        section=row["scope_type"],
        description=val["description"] if p else None,
        evidence=p["text"] if p else None,
        revision=row["evidence_refs"][0]["revision"],
        evidence_digest=row["source_digest"].hex(),
        reason=row["reason"] if p or state == "approved" else None,
        value={
            "code": code,
            "version": version,
            **{k: v for k, v in val.items() if k != "description"},
        }
        if code and p
        else None,
        profile_version=row["published_profile_version"],
    )


def list_reviews(service, *, state, talent_id, cursor, size):
    require_permission(
        service.actor, service.resumes.settings.talent_fact_review_actors
    )
    query = select(reviews).where(r.is_deleted == 0)
    if state:
        query = query.where(r.state == state)
    if talent_id:
        query = query.where(r.talent_id == int(talent_id))
    if cursor:
        query = query.where(r.id < int(cursor))
    with service.engine.connect() as conn:
        rows = (
            conn.execute(query.order_by(r.id.desc()).limit(size + 1)).mappings().all()
        )
        current = (
            _source(conn, {row["talent_id"] for row in rows[:size]}) if rows else {}
        )
        retired = inactive(conn, (row["candidate_json"] for row in rows[:size]))
        today = database_now(conn).date()
        return FactReviewPage(
            items=[_view(row, current, retired, today) for row in rows[:size]],
            definitions=[asdict(d) for d in DEFINITIONS.values()],
            next_cursor=str(rows[size - 1]["id"]) if len(rows) > size else None,
        )


def _bind_credential(doc, proof, candidate, day):
    # Never borrow validity or an identifier from another credential.
    for item in _FACTS.validate_python(doc["facts"]).occupational_facts.credentials:
        src = item.source
        if (
            src.source_type != "resume_certificate"
            or f"{src.resume_id}/{src.source_type}/{src.record_id}"
            != proof["scope_key"]
            or src.revision != proof["revision"]
            or item.possession_status != "reported"
            or item.validity_status != "valid"
        ):
            continue
        start = max((d for d in (item.issued_on, item.valid_from) if d), default=None)
        end = item.valid_until
        part = candidate["part"]
        if (
            start
            and start > day
            or end
            and end < day
            or part == "certificate_id"
            and item.certificate_id
            and str(item.certificate_id) != candidate["value_code"]
            or part == "valid_until"
            and (not end or end.isoformat() != candidate["value_date"])
            or part == "license_class"
            and (
                item.family != "driver_license"
                or not has_class(proof["text"], candidate["value_code"])
            )
        ):
            continue
        if start:
            candidate["valid_from"] = max(
                candidate.get("valid_from", ""), start.isoformat()
            )
        if end:
            candidate["valid_to"] = min(
                candidate.get("valid_to", "9999-12-31"), end.isoformat()
            )
        return
    raise BusinessError(
        ErrorCode.INVALID_REQUEST, "须核对同一条当前有效的证照、准驾车型和有效期。"
    )


def _confirm(conn, row, body, current):
    value = body.value
    if not value:
        raise BusinessError(ErrorCode.INVALID_REQUEST, "核准前请绑定有效的标准属性。")
    candidate = value.model_dump(
        mode="json", exclude={"code", "version"}, exclude_none=True
    )
    day = database_now(conn).date()
    if not current_value(value.code, value.version, row["scope_type"], candidate, day):
        raise BusinessError(
            ErrorCode.INVALID_REQUEST, "证据来源、适用日期或定义版本不符。"
        )
    doc, passages = current.get(row["talent_id"], ({}, {}))
    proof = applicable(row, passages)
    if (
        not proof
        or doc["profile_id"] != row["profile_id"]
        or row["candidate_json"]["description"] not in proof["text"]
    ):
        raise BusinessError(
            ErrorCode.VERSION_CONFLICT, "证据已不可用，请核对当前资料。"
        )
    require_active(conn, candidate)
    if value.code == "CRED.CERTIFICATE":
        _bind_credential(doc, proof, candidate, day)
    if (
        value.part in {"direct_stores", "max_days"}
        and value.value_num != value.value_num.to_integral_value()
    ):
        raise BusinessError(ErrorCode.INVALID_REQUEST, "门店数量与天数须使用整数。")
    if value.part == "max_days" and value.value_num > 31:
        raise BusinessError(ErrorCode.INVALID_REQUEST, "每月出差天数不能超过 31 天。")
    if value.part in {"direct_stores", "max_days"} and disclosed_values(
        value.part, proof["text"]
    ) != {value.value_num}:
        raise BusinessError(
            ErrorCode.INVALID_REQUEST,
            "缺少本人同期直管门店数或每月可出差天数的明确原文，请核对数值与单位。",
        )
    if value.part == "driving" and driving(proof["text"]) != {True}:
        raise BusinessError(
            ErrorCode.INVALID_REQUEST,
            "需有本人实际驾驶的经历，持证或管理车辆不能代替。",
        )
    if value.part == "accepted" and travel_intent(proof["text"]) != {
        value.value_code == "true"
    }:
        raise BusinessError(
            ErrorCode.INVALID_REQUEST, "当前意向缺少一致且明确的出差声明。"
        )
    for prior in conn.execute(
        select(reviews).where(
            r.talent_id == row["talent_id"],
            r.scope_key == row["scope_key"],
            r.state.in_(ACTIVE),
            r.is_deleted == 0,
            r.facet_code == value.code,
        )
    ).mappings():
        other = prior["candidate_json"]
        if other.get("part") != value.part or value.part == "activity":
            continue
        if (candidate.get("valid_to") or "9999") < (other.get("valid_from") or "") or (
            other.get("valid_to") or "9999"
        ) < (candidate.get("valid_from") or ""):
            continue
        if value.part in {"skill_code", "license_class"} and candidate.get(
            "value_code"
        ) != other.get("value_code"):
            continue
        raise BusinessError(
            ErrorCode.VERSION_CONFLICT, "同一资料已有相同或冲突的生效值，请核对原事实。"
        )
    return {
        "facet_code": value.code,
        "definition_version": value.version,
        "candidate_json": {**row["candidate_json"], **candidate},
    }


def decide(conn, review_id, body, actor):
    owner = conn.scalar(select(r.talent_id).where(r.id == review_id, r.is_deleted == 0))
    if not owner:
        raise BusinessError(ErrorCode.NOT_FOUND)
    lock_talents(conn, [owner])
    row = one(
        conn,
        select(reviews).where(r.id == review_id, r.is_deleted == 0).with_for_update(),
    )
    if not row or row["talent_id"] != owner:
        raise BusinessError(ErrorCode.VERSION_CONFLICT)
    digest = input_digest(body.model_dump(mode="json")).hex()
    for action in row["actions"]:
        if action["request_id"] == body.request_id:
            if action["digest"] != digest or action["actor"] != actor:
                raise BusinessError(
                    ErrorCode.VERSION_CONFLICT, "该请求已用于另一项审核。"
                )
            return row, False
    targets = {"approve": "approved", "reject": "rejected", "revoke": "revoked"}
    if (
        row["row_version"] != body.expected_version
        or row["source_digest"].hex() != body.evidence_digest
        or (
            row["state"] not in ACTIVE
            if body.action == "revoke"
            else row["state"] != "pending"
        )
    ):
        raise BusinessError(
            ErrorCode.VERSION_CONFLICT, "证据或审核状态已变化，请刷新。"
        )
    if (
        body.action != "approve"
        and body.value
        or len(body.reason.strip()) < 2
        or _SAFE.scrub(body.reason) != body.reason.strip()
    ):
        raise BusinessError(
            ErrorCode.INVALID_REQUEST, "请填写不含个人敏感信息的审核说明。"
        )
    values = (
        _confirm(conn, row, body, _source(conn, [owner]))
        if body.action == "approve"
        else {}
    )
    now = database_now(conn)
    audit = {
        "actor": actor,
        "at": now.isoformat(),
        "action": body.action,
        "request_id": body.request_id,
        "reason": body.reason,
        "digest": digest,
    }
    conn.execute(
        update(reviews)
        .where(r.id == review_id)
        .values(
            **values,
            updated_by=actor,
            state=targets[body.action],
            reason=body.reason,
            reviewed_by=actor,
            reviewed_at=now,
            revoked_at=now if body.action == "revoke" else None,
            actions=[*row["actions"], audit],
            row_version=r.row_version + 1,
        )
    )
    publish = body.action != "reject"
    if publish:
        mark_profile_pending(conn, owner, actor)
    return one(conn, select(reviews).where(r.id == review_id)), publish


def act(service, review_id, body):
    settings = service.resumes.settings
    require_permission(service.actor, settings.talent_fact_review_actors)
    if body.action == "approve" and not settings.talent_fact_publication_enabled:
        raise BusinessError(
            ErrorCode.VERSION_CONFLICT, "当前已暂停核准和发布新事实，仍可驳回或撤回。"
        )
    with search_transaction(
        service.engine.execution_options(isolation_level="READ COMMITTED")
    ) as conn:
        row, publish = decide(conn, review_id, body, service.actor)
        if publish and body.action == "revoke":
            withdrawals.block(settings, row)
    if publish and settings.elasticsearch_url:
        from app.services.search.es_sync import sync

        try:
            sync(
                service.engine,
                settings,
                domain="talent",
                owners=[row["talent_id"]],
                allow_bootstrap=False,
            )
        except Exception as exc:  # noqa: BLE001 - leave the committed revision for reconciliation
            # The committed state is still reconciled by the regular publisher.
            logger.warning("Fact delivery deferred (%s)", type(exc).__name__)
    with service.engine.connect() as conn:
        return _view(
            row,
            _source(conn, [row["talent_id"]]),
            inactive(conn, [row["candidate_json"]]),
            database_now(conn).date(),
        )
