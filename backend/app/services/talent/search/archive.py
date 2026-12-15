"""Read a batch of authorized archives and their exact released portrait editions."""

from collections import defaultdict

from sqlalchemy import and_, select, tuple_

from app.common.enums.talent_enums import ContactConsent, ProfileState, TalentState
from app.common.util.search_document import clean_text, plain
from app.dao.talent.contact_preferences import consent_status
from app.dao.talent.profile import _FACT_COLUMNS, _fact_fields, source_content_hash
from app.dao.talent.sources import primary_resume_source
from app.models.resume import resume, resume_archive_state, resume_basic
from app.models.talent import (
    talent,
    talent_portrait,
    talent_portrait_evidence,
    talent_portrait_finding,
    talent_portrait_signal,
    talent_portrait_supplement,
)

_METRICS = (
    "summary_text",
    "summary_method",
    "seniority_level",
    "total_work_months",
    "total_work_basis",
    "management_months",
    "avg_tenure_months",
    "job_change_count",
    "generated_at",
    "assessed_at",
    "next_recheck_on",
    "generator_version",
)
_BASIC = (
    "current_city_code",
    "current_location",
    "work_start_year",
    "work_start_month",
    "total_work_months",
    "work_duration_years",
    "birth_year",
    "birth_month",
    "birth_day",
    "gender_code",
)
_SOURCES = {
    "resume_education",
    "resume_work_experience",
    "resume_project_experience",
    "resume_skill",
    "resume_language",
    "resume_certificate",
    "resume_award",
    "resume_intent",
}


def _editions(conn, docs):
    t, p, b = talent.c, talent_portrait.c, resume_basic.c
    query = (
        select(
            t.id,
            t.tenant_id,
            t.version,
            t.updated_at,
            t.state,
            t.job_search_status,
            t.last_active_at,
            t.do_not_contact,
            t.retention_until,
            consent_status().label("consent_status"),
            resume.c.id.label("primary_id"),
            resume_archive_state.c.revision,
            b.name,
            *(b[key].label("basic_" + key) for key in _BASIC),
            p.id.label("profile_id"),
            p.profile_version,
            p.state.label("profile_state"),
            p.source_manifest["sources"].label("sources"),
            p.source_manifest["supplement_ids"].label("supplement_ids"),
            p.source_manifest["coverage_scores"].label("coverage_scores"),
            p.source_manifest["knowledge"]["company"].label("companies"),
            p.source_manifest["knowledge"]["work_employer_ids"].label("employers"),
            *(p[key] for key in _METRICS),
        )
        .select_from(
            primary_resume_source().outerjoin(
                talent_portrait, and_(p.talent_id == t.id, p.is_deleted == 0)
            )
        )
        .where(t.id.in_(docs.keys()), t.is_deleted == 0)
    )
    for row in conn.execute(query).mappings():
        owner = row["id"]
        doc = docs[owner]
        if row["tenant_id"] != doc["tenant_id"]:
            raise ValueError("人才租户与检索资料不符")
        ready = doc.get("profile_version") is not None
        if ready and (
            row["state"] != TalentState.ACTIVE
            or row["profile_state"] != ProfileState.AVAILABLE
            or row["consent_status"] == ContactConsent.REVOKED
            or row["do_not_contact"]
            or (row["profile_id"], row["profile_version"])
            != (doc["profile_id"], doc["profile_version"])
            or (row["primary_id"], row["revision"])
            != (doc["resume_id"], doc["resume_revision"])
        ):
            raise ValueError("人才画像与检索资料版本不符")
        sources = (
            row["sources"]
            if ready
            else (
                [{"resume_id": row["primary_id"], "revision": row["revision"]}]
                if row["primary_id"]
                else []
            )
        )
        yield (
            owner,
            {
                "updated_at": plain(row["updated_at"]),
                "status": {
                    "state": row["state"],
                    "profile_state": row["profile_state"],
                    "archive_version": row["version"],
                    "can_recommend": ready,
                    "job_search_status": row["job_search_status"],
                    "consent_status": row["consent_status"],
                    "do_not_contact": bool(row["do_not_contact"]),
                    "last_active_at": plain(row["last_active_at"]),
                    "retention_until": plain(row["retention_until"]),
                },
                "basic": {k: plain(row["basic_" + k]) for k in _BASIC},
                "name": row["name"],
                "metrics": plain({key: row[key] for key in _METRICS}) if ready else {},
                "sources": {
                    int(s["resume_id"]): int(s["revision"]) for s in sources or []
                },
                "primary_id": row["primary_id"],
                "supplement_ids": set(row["supplement_ids"] or []) if ready else set(),
                "companies": row["companies"] or {} if ready else {},
                "employers": row["employers"] or {} if ready else {},
                "coverage_scores": row["coverage_scores"] or [] if ready else [],
                "archive": defaultdict(list),
                "evidence": [],
                "findings": [],
                "facts": [],
            },
        )


def _details(conn, materials):
    owners = {
        rid: owner for owner, data in materials.items() for rid in data["sources"]
    }
    if not owners:
        return
    accepted = {}
    supplement_ids = {
        sid for data in materials.values() for sid in data["supplement_ids"]
    }
    if supplement_ids:
        s = talent_portrait_supplement.c
        for row in conn.execute(
            select(
                s.id,
                s.talent_id,
                s.source_resume_id,
                s.source_type,
                s.source_record_id,
                s.source_content_hash,
            ).where(s.id.in_(supplement_ids), s.revoked_at.is_(None), s.is_deleted == 0)
        ).mappings():
            if (
                owners.get(row["source_resume_id"]) == row["talent_id"]
                and row["id"] in materials[row["talent_id"]]["supplement_ids"]
            ):
                accepted.setdefault(
                    (
                        row["source_resume_id"],
                        row["source_type"],
                        row["source_record_id"],
                    ),
                    [],
                ).append(row)
    for table, names in _FACT_COLUMNS.items():
        if table.name not in _SOURCES:
            continue
        c = table.c
        query = (
            select(c.id, c.resume_id, *_fact_fields(table, names))
            .where(c.resume_id.in_(owners.keys()), c.is_deleted == 0)
            .order_by(c.resume_id, c.sort_no, c.id)
        )
        for row in conn.execute(query).mappings():
            rid = row["resume_id"]
            data = materials[owners[rid]]
            item = dict(row)
            if data["primary_id"] != rid:
                approvals = accepted.get((rid, table.name, row["id"]))
                if not approvals:
                    continue
                digest = source_content_hash(table.name, item)
                keys = sorted(
                    a["id"] for a in approvals if a["source_content_hash"] == digest
                )
                if not keys:
                    raise ValueError("补充经历版本已变化")
                item["supplement_ids"] = keys
            item["source_revision"] = data["sources"][rid]
            data["archive"][table.name].append(plain(item))


def _published(conn, docs, materials):
    editions = {
        (doc["profile_id"], doc["profile_version"]): materials[owner]
        for owner, doc in docs.items()
        if doc.get("profile_version") is not None
    }
    if not editions:
        return
    for table, key, fields in (
        (
            talent_portrait_finding,
            "findings",
            "id finding_type finding_code title finding_text verdict severity review_status facet_code",
        ),
        (
            talent_portrait_evidence,
            "evidence",
            (
                "id target_kind target_id target_key source_resume_id source_revision source_type source_record_id "
                "source_field source_locator source_content_hash supplement_id redacted_snippet evidence_role"
            ),
        ),
        (
            talent_portrait_signal,
            "facts",
            "id signal_type scope_key facet_code catalog_type concept_code relation_type publish_status details_json",
        ),
    ):
        c = table.c
        query = (
            select(
                c.profile_id, c.profile_version, *(c[name] for name in fields.split())
            )
            .where(
                tuple_(c.profile_id, c.profile_version).in_(list(editions)),
                c.is_deleted == 0,
            )
            .order_by(c.profile_id, c.id)
        )
        if table is talent_portrait_signal:
            query = query.where(c.signal_type != "match_input")
        for row in conn.execute(query).mappings():
            data = editions[row["profile_id"], row["profile_version"]]
            item = {
                k: v
                for k, v in row.items()
                if k not in {"profile_id", "profile_version"}
            }
            if key == "evidence":
                if (
                    data["sources"].get(item["source_resume_id"])
                    != item["source_revision"]
                ):
                    raise ValueError("画像证据的来源修订与画像版本不一致")
                if item["redacted_snippet"]:
                    item["redacted_snippet"] = clean_text(item["redacted_snippet"])
            data[key].append(plain(item))


def load(conn, docs):
    materials = dict(_editions(conn, docs))
    if set(materials) != set(docs):
        raise ValueError("待同步人才未找到当前档案")
    _details(conn, materials)
    _published(conn, docs, materials)
    return materials
