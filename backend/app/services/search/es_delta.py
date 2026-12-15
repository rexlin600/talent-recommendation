"""Lightweight source fingerprints for the background recommendation projector."""

import json
from collections import defaultdict
from hashlib import sha256
from itertools import batched

from sqlalchemy import and_, column, func, or_, select, table, union

from app.common.enums.recommendation_enums import MATCH_MODEL_VERSION
from app.common.enums.talent_enums import ContactConsent, TalentState
from app.dao.job.published import _published_portrait_join
from app.dao.knowledge.catalog import current_lexicon_version
from app.dao.talent.contact_preferences import consent_status
from app.dao.talent.sources import primary_resume_source
from app.models.job import (
    job,
    job_basic,
    job_portrait,
    job_portrait_requirement,
    job_portrait_requirement_term,
)
from app.models.resume import resume, resume_archive_state
from app.models.system import sys_talent_search_refresh
from app.models.talent import talent, talent_portrait
from app.services.knowledge.skill_mappings import skill_mentions
from app.services.recommendation.occupational_index import OCCUPATIONAL_INDEX_VERSION
from app.services.recommendation.search_projection import can_recommend
from app.services.talent.profile.visibility import current_publications


def _digest(*parts):
    payload = json.dumps(
        [OCCUPATIONAL_INDEX_VERSION, *parts],
        default=str,
        sort_keys=True,
        separators=(",", ":"),
    )
    return sha256(payload.encode()).hexdigest()


def _job_skill_versions(connection, ids=None):
    """Include skills cited by requirements and skills observed in duty text."""
    s = skill_mentions.c
    p, r, t = (
        job_portrait.c,
        job_portrait_requirement.c,
        job_portrait_requirement_term.c,
    )
    observed = select(s.subject_id.label("job_id"), s.concept_code.label("code")).where(
        s.subject_type == "job"
    )
    required = (
        select(p.job_id, func.coalesce(t.concept_ref, t.concept_code))
        .select_from(
            job_portrait.join(
                job_portrait_requirement,
                and_(r.job_profile_id == p.id, r.portrait_token == p.change_token),
            ).join(job_portrait_requirement_term, t.requirement_id == r.id)
        )
        .where(
            p.is_deleted == 0,
            r.is_deleted == 0,
            t.is_deleted == 0,
            or_(t.catalog == "skill", t.kind.in_(("skill", "method", "tool"))),
        )
    )
    if ids is not None:
        observed = observed.where(s.subject_id.in_(ids))
        required = required.where(p.job_id.in_(ids))
    refs = union(observed, required).subquery()
    skill = table(
        "kb_skill",
        column("concept_code"),
        column("state"),
        column("updated_at"),
        column("is_deleted"),
    )
    k = skill.c
    rows = connection.execute(
        select(refs.c.job_id, refs.c.code, k.updated_at)
        .select_from(refs.join(skill, refs.c.code == k.concept_code))
        .where(k.state == 1, k.is_deleted == 0)
        .order_by(refs.c.job_id, refs.c.code)
    )
    versions = defaultdict(list)
    for owner, code, updated_at in rows:
        versions[owner].append((code, updated_at))
    return versions


def _job_keys(connection, ids=None, *, live=None):
    if ids is not None and not ids:
        return {}
    version = current_lexicon_version(connection)
    skills = _job_skill_versions(connection, ids)
    j, b, p = job.c, job_basic.c, job_portrait.c
    # Retain closed and unconfirmed projects so archived seats remain readable.
    rows = connection.execute(
        select(
            j.id,
            j.facts_token,
            j.change_token,
            j.parse_snapshot_id,
            j.confirmed_at,
            j.valid_until,
            (j.valid_until > func.now()).label("within_deadline"),
            b.status,
            b.updated_at,
            b.planned_headcount,
            b.open_headcount,
            p.change_token.label("portrait_token"),
            p.updated_at.label("portrait_updated_at"),
            p.facet_version,
            p.lexicon_version,
        )
        .select_from(
            job.outerjoin(
                job_basic, and_(b.job_id == j.id, b.is_deleted == 0)
            ).outerjoin(job_portrait, _published_portrait_join())
        )
        .where(j.tenant_id == 0, j.is_deleted == 0)
        .where(j.id.in_(ids) if ids is not None else True)
        .order_by(j.id)
    )
    keys = {}
    for r in rows:
        keys[r.id] = _digest(tuple(r), version, skills.get(r.id))
        if live is not None:
            live["job", r.id] = {
                "facts_token": r.facts_token,
                "portrait_token": r.portrait_token,
                "status": r.status,
            }
    return keys


def _talent_keys(connection, today, ids=None, *, live=None):
    if ids is not None and not ids:
        return {}
    t, p, q = talent.c, talent_portrait.c, sys_talent_search_refresh.c
    rows = connection.execute(
        select(
            t.id,
            t.version,
            t.updated_at,
            t.job_search_status,
            t.state,
            t.retention_until,
            t.resume_primary_id.label("primary_resume_id"),
            p.id.label("profile_id"),
            p.state.label("profile_state"),
            p.profile_version,
            p.next_recheck_on,
            q.generation,
        )
        .select_from(
            talent.join(talent_portrait, p.talent_id == t.id).outerjoin(
                sys_talent_search_refresh, q.talent_id == t.id
            )
        )
        .where(can_recommend(today))
        .where(t.id.in_(ids) if ids is not None else True)
        .order_by(t.id)
    ).mappings()
    keys = {}
    for batch in batched(rows, 500):
        # Verify the live primary revision and every adopted source even when
        # a withdrawal did not enqueue an event. No MATCH_INPUT is read here.
        publications = current_publications(
            connection, batch, for_directory=True, sources_only=True
        )
        for row in batch:
            if pub := publications.get(row["id"]):
                if live is not None:
                    live["talent", row["id"]] = {
                        "profile_version": row["profile_version"],
                        "source_generation": row["generation"] or 0,
                        "active": True,
                        "resume_id": row["primary_resume_id"],
                    }
                keys[row["id"]] = _digest(
                    dict(row),
                    pub["facet_version"],
                    pub["lexicon_version"],
                    pub["source_manifest"],
                )
    # The management roster may contain a confirmed archive waiting for a
    # portrait, or a person who no longer wishes to receive opportunities.
    # An unconfirmed source, retention expiry or revoked consent removes it.
    pending = (
        select(
            t.id,
            t.version,
            t.updated_at,
            t.state,
            t.do_not_contact,
            t.job_search_status,
            t.resume_primary_id,
            resume_archive_state.c.revision,
            q.generation,
            p.state.label("profile_state"),
            p.profile_version,
        )
        .select_from(
            primary_resume_source()
            .outerjoin(talent_portrait, and_(p.talent_id == t.id, p.is_deleted == 0))
            .outerjoin(sys_talent_search_refresh, q.talent_id == t.id)
        )
        .where(
            t.tenant_id == 0,
            t.is_deleted == 0,
            t.state != TalentState.MERGED,
            consent_status() != ContactConsent.REVOKED,
            or_(t.retention_until.is_(None), t.retention_until >= today),
            resume.c.id.is_not(None),
            t.id.in_(ids) if ids is not None else True,
        )
    )
    for row in connection.execute(pending):
        keys.setdefault(row.id, _digest("management", tuple(row)))
    return keys


def projection_format(settings):
    """Both sides consume the same released KB and embedding space."""
    # A change of embedding space changes both sides even without any edits
    # to a résumé or vacancy. Keep credentials out of the version signature.
    space = None
    if settings.vector_index_enabled:
        space = _digest(
            settings.dashscope_embedding_model,
            settings.dashscope_embedding_dimension,
            settings.vector_embedding_version,
            settings.milvus_database,
            settings.milvus_job_collection,
            settings.milvus_talent_collection,
        )

    # Re-evaluate both sides after a change to the gate, rank or KB projection
    # even if the profile versions and publication timestamps stayed the same.
    return _digest(
        "domain-aggregates-whole-v2",
        MATCH_MODEL_VERSION,
        space,
    )


def projection_epoch(connection, settings):
    return _digest(projection_format(settings), current_lexicon_version(connection))


def _skill_inputs(connection, domain, ids):
    """A review, merge or changed excerpt may not change the portrait token."""
    src = skill_mentions.c
    skill = table(
        "kb_skill",
        *(
            column(k)
            for k in (
                "concept_code",
                "concept_name",
                "aliases",
                "skill_kind",
                "state",
                "updated_at",
                "is_deleted",
            )
        ),
    )
    k = skill.c
    versions = defaultdict(list)
    for batch in batched(ids, 1000):
        rows = connection.execute(
            select(
                src.subject_id,
                src.concept_code,
                src.source_field,
                src.excerpt,
                k.concept_name,
                k.aliases,
                k.skill_kind,
                k.state,
                k.updated_at,
                k.is_deleted,
            )
            .select_from(
                skill_mentions.outerjoin(skill, src.concept_code == k.concept_code)
            )
            .where(src.subject_type == domain, src.subject_id.in_(batch))
            .order_by(src.subject_id, src.concept_code)
        )
        for row in rows:
            versions[row.subject_id].append(tuple(row)[1:])
    return versions


def source_keys(
    connection, today, settings, *, job_ids=None, talent_ids=None, live=None
):
    """Only an absent ID within the requested page constitutes a withdrawal."""
    epoch = projection_epoch(connection, settings)

    def versions(domain, keys):
        skills = _skill_inputs(connection, domain, keys)
        return {i: _digest(value, epoch, skills.get(i)) for i, value in keys.items()}

    return (
        versions("job", _job_keys(connection, job_ids, live=live)),
        versions("talent", _talent_keys(connection, today, talent_ids, live=live)),
    )
