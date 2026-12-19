"""Adopt, replay and retire independently confirmed facts with their portrait."""

from sqlalchemy import select, tuple_, update

from app.common.enums.talent_enums import ContactConsent
from app.common.util.database_util import actor_fields, database_now, inserted
from app.common.util.search_document import Redactor, plain
from app.dao.knowledge.fact_references import inactive, unavailable
from app.dao.talent.contact_preferences import consent_status
from app.dao.talent.profile import input_digest, source_content_hash
from app.models.resume import resume_basic
from app.models.talent import (
    talent,
    talent_portrait_evidence,
    talent_portrait_signal,
)
from app.models.talent import (
    talent_fact_review as reviews,
)

r = reviews.c
ACTIVE = ("approved", "published")


def submitted_references(conn, keys):
    """Probe only the unique owner/key pairs from this bounded submission."""
    if not keys:
        return {}
    return {
        (owner, key): (state, refs)
        for owner, key, state, refs in conn.execute(
            select(r.talent_id, r.candidate_key, r.state, r.evidence_refs).where(
                tuple_(r.talent_id, r.candidate_key).in_(list(keys))
            )
        )
    }


def _adopted(conn, frozen):
    """Resolve the same field allowlist at freeze time as at ES publication."""
    from app.services.talent.search import _private_names
    from app.services.talent.search.passages import passages
    from app.services.talent.search.source import load_sources

    owner = frozen["talent_id"]
    sources = {item["resume_id"]: item["revision"] for item in frozen["sources"]}
    data = {
        "archive": {
            k: [
                plain(row) | {"source_revision": sources[row["resume_id"]]}
                for row in rows
            ]
            for k, rows in frozen["facts"].items()
        },
        "companies": frozen.get("knowledge", {}).get("company", {}),
        "name": conn.scalar(
            select(resume_basic.c.name).where(
                resume_basic.c.resume_id == frozen["primary_resume_id"],
                resume_basic.c.is_deleted == 0,
            )
        ),
    }
    load_sources(conn, {owner: {"active": True}}, {owner: data})
    excerpts, _ = passages(data["archive"], Redactor(_private_names(data, [])))
    return {p["passage_id"]: p for p in excerpts}


def applicable(row, excerpts):
    for ref in row["evidence_refs"]:
        p = excerpts.get(ref["passage_id"])
        if (
            p
            and all(p.get(k) == v for k, v in ref.items())
            and p["scope_key"] == row["scope_key"]
        ):
            return p
    return None


def freeze(conn, frozen):
    """Keep only active facts. Review status and edit dates are not model inputs."""
    from app.services.talent.search.passages import current_value

    owner = frozen["talent_id"]
    rows = (
        conn.execute(
            select(reviews)
            .where(r.talent_id == owner, r.is_deleted == 0, r.state.in_(ACTIVE))
            .order_by(r.id)
        )
        .mappings()
        .all()
    )
    if not rows:
        return
    authorized = conn.scalar(
        select(talent.c.id).where(
            talent.c.id == owner,
            talent.c.do_not_contact == 0,
            talent.c.job_search_status != 3,
            consent_status() != ContactConsent.REVOKED,
        )
    )
    excerpts = _adopted(conn, frozen) if authorized else {}
    today = database_now(conn).date()
    keys = inactive(conn, (row["candidate_json"] for row in rows))
    for row in rows:
        value = row["candidate_json"]
        if unavailable(value, keys):
            continue
        p = applicable(row, excerpts)
        if not p or not current_value(
            row["facet_code"],
            row["definition_version"],
            row["scope_type"],
            value,
            today,
        ):
            continue
        rid, table, record, field = p["source_ref"].split("/")
        raw = next(
            i
            for i in frozen["facts"][table]
            if str(i["id"]) == record and str(i["resume_id"]) == rid
        )
        frozen.setdefault("reviewed_facts", []).append(
            {
                "review_id": row["id"],
                "code": row["facet_code"],
                "version": row["definition_version"],
                "value": value,
                "scope_type": p["section"],
                "scope_key": p["scope_key"],
                "source_resume_id": int(rid),
                "source_record_id": int(record),
                "source_type": table,
                "source_field": field,
                "source_revision": p["revision"],
                "source_locator": p["passage_id"],
                "redacted_snippet": p["text"],
                "source_content_hash": source_content_hash(table, raw).hex(),
                "supplement_id": raw.get("supplement_id"),
            }
        )


def replay(conn, frozen, actor, *, profile_id, profile_version, lexicon_version):
    """Run inside the locked portrait transaction. Confirmation follows ES delivery."""
    edition = {
        "profile_id": profile_id,
        "profile_version": profile_version,
        **actor_fields(actor),
    }
    kept = []
    for fact in frozen.get("reviewed_facts", ()):
        review_id = fact["review_id"]
        key = input_digest(fact)
        data = fact["value"]
        signal = inserted(
            conn,
            talent_portrait_signal,
            **edition,
            facet_code=fact["code"],
            facet_version=fact["version"],
            lexicon_version=lexicon_version,
            signal_key=key,
            signal_type="reviewed_fact",
            scope_type=fact["scope_type"],
            scope_key=fact["scope_key"],
            relation_type="facet_value",
            value_code=data.get("value_code"),
            value_num=data.get("value_num"),
            unit=data.get("unit"),
            details_json={"review_id": review_id, "value": data},
            method="RULE",
            producer_key="talent_fact_review",
            publish_status="published",
        )
        inserted(
            conn,
            talent_portrait_evidence,
            **edition,
            target_kind="signal",
            target_id=signal,
            evidence_origin=2 if fact["supplement_id"] else 1,
            evidence_role="support",
            evidence_key=key,
            source_content_hash=bytes.fromhex(fact["source_content_hash"]),
            **{
                k: fact[k]
                for k in (
                    "supplement_id",
                    "source_resume_id",
                    "source_record_id",
                    "source_type",
                    "source_revision",
                    "source_field",
                    "source_locator",
                    "redacted_snippet",
                )
            },
        )
        result = conn.execute(
            update(reviews)
            .where(
                r.id == review_id,
                r.talent_id == frozen["talent_id"],
                r.profile_id == profile_id,
                r.state.in_(ACTIVE),
                r.is_deleted == 0,
            )
            .values(
                state="approved",
                published_profile_version=profile_version,
                published_signal_id=signal,
                updated_by=actor,
                row_version=r.row_version + 1,
            )
        )
        if not result.rowcount:
            raise ValueError("事实核准已变更，须使用最新资料重新发布。")
        kept.append(review_id)
    conn.execute(
        update(reviews)
        .where(
            r.talent_id == frozen["talent_id"],
            r.is_deleted == 0,
            r.state.in_(ACTIVE),
            r.id.not_in(kept),
        )
        .values(
            state="invalid",
            reason="来源、授权、定义或有效期已变化，已停止复用。",
            updated_by=actor,
            revoked_at=database_now(conn),
            row_version=r.row_version + 1,
        )
    )


def acknowledge(engine, store, *, owners=None):
    """Advance the audit record only after the exact released signal is searchable."""
    from app.core.search.indices import document_id

    cursor = 0
    while True:
        with engine.connect() as conn:
            rows = (
                conn.execute(
                    select(reviews)
                    .where(
                        r.id > cursor,
                        r.state == "approved",
                        r.is_deleted == 0,
                        r.published_signal_id.is_not(None),
                        r.talent_id.in_(owners) if owners is not None else True,
                    )
                    .order_by(r.id)
                    .limit(100)
                )
                .mappings()
                .all()
            )
        if not rows:
            break
        cursor = rows[-1]["id"]
        ids = {document_id(row["talent_id"]) for row in rows}
        hits = store.client.search(
            index=store.talents,
            query={"ids": {"values": sorted(ids)}},
            size=len(ids),
            source=[
                "talent_id",
                "active",
                "profile_id",
                "profile_version",
                "match_scopes",
            ],
        )["hits"]["hits"]
        docs = {i["_source"]["talent_id"]: i["_source"] for i in hits}
        confirmed = []
        for row in rows:
            doc = docs.get(row["talent_id"], {})
            if (
                not doc.get("active")
                or doc["profile_id"] != row["profile_id"]
                or doc["profile_version"] != row["published_profile_version"]
            ):
                continue
            refs = {e["passage_id"] for e in row["evidence_refs"]}
            if any(
                v["evidence_ref"] in refs
                and v["code"] == row["facet_code"]
                and v["part"] == row["candidate_json"]["part"]
                and v["definition_version"] == row["definition_version"]
                for scope in doc.get("match_scopes", [])
                if scope["scope_key"] == row["scope_key"]
                for v in scope["values"]
            ):
                confirmed.append(row)
        if confirmed:
            with engine.begin() as conn:
                for row in confirmed:
                    conn.execute(
                        update(reviews)
                        .where(
                            r.id == row["id"],
                            r.state == "approved",
                            r.row_version == row["row_version"],
                            r.published_signal_id == row["published_signal_id"],
                        )
                        .values(state="published", row_version=r.row_version + 1)
                    )
        if len(rows) < 100:
            break
