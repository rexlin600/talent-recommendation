"""Reproject current archive facts without overwriting edited text, levels or versions."""

from collections import Counter

from sqlalchemy import text, update

from app.common.enums.resume_enums import ResumeStatus
from app.common.util.resume_crypto_util import ResumeCrypto
from app.common.util.resume_text_util import resume_lookup_key
from app.core.search.events import search_transaction
from app.dao.knowledge.catalog import current_lexicon_version
from app.dao.resume.archive import ResumeDAO
from app.dao.resume.profile import _COLLECTION_TABLES, read_profile
from app.dao.talent.profile import refresh_resume_portrait_knowledge
from app.models.resume import resume_archive_state, resume_skill
from app.services.knowledge.fragments import EXTRACTOR_VERSION
from app.services.knowledge.occupational_terms import same_skill_spelling
from app.services.knowledge.term_groups import ACTOR
from app.services.recommendation.kb_projection import catalog
from app.services.resume.dictionary import _links
from app.services.resume.mapping_index import _active_occurrences, sync_resume_mappings


def bind_archive_skills(c, dao, row, profile, record_ids):
    """Only generated references change. Never rewrite raw labels or either proficiency scale."""
    if not profile.skills or row["manual_profile_protection"]:
        return 0
    occ = _active_occurrences(c, row["id"], lock=True)
    skills = catalog(c, "skill")
    changed = 0
    for link in _links(profile):
        if link.catalog != "skill" or link.item.concept_code:
            continue
        prior = occ.get(link.path)
        if (
            not prior
            or prior["review_id"]
            or prior["status"] != "pending"
            or prior["term_key"] != resume_lookup_key(link.original)
        ):
            continue
        code = skills.resolve(link.original)
        if not code or (
            skills.kinds[code] not in link.qualifier
            and not same_skill_spelling(
                link.original, skills.labels[code], skills.kinds[code], link.qualifier
            )
        ):
            continue
        index = int(link.path.split(".")[1])
        target = record_ids["skills"][index]
        s = resume_skill.c
        result = c.execute(
            update(resume_skill)
            .where(
                s.resume_id == row["id"],
                s.id == int(target),
                s.is_deleted == 0,
                s.concept_code.is_(None),
                s.skill_name == link.original,
            )
            .values(concept_code=code, updated_by=ACTOR)
        )
        if result.rowcount != 1:
            raise ValueError("Skill record changed during publication")
        link.item.concept_code = code
        changed += 1
    return changed


def refresh_resume(engine, owner, crypto: ResumeCrypto, *, force=False, settings=None):
    from app.services.knowledge.work_tags import capture

    tag_keys = capture(engine, settings, owner)
    with engine.begin() as c:
        dao = ResumeDAO(c)
        row = dao.get(owner, lock=True)
        if (
            not row
            or row["status"] != ResumeStatus.PARSED
            or not row["portrait_knowledge_snapshot"]
        ):
            return Counter(skipped=1)
        version = current_lexicon_version(c)
        stamp = [EXTRACTOR_VERSION, version, row["revision"]]
        old = row["portrait_knowledge_snapshot"]
        if not force and old.get("skill_refresh") == stamp:
            return Counter(reused=1)
        record_ids = {}
        profile = read_profile(dao, row, crypto, record_ids=record_ids)
        if profile is None:
            return Counter(skipped=1)
        # Unconfirmed documents can carry draft extracts, never a new binding.
        bindings = 0
        if row["status"] == ResumeStatus.PARSED and row["confirmed_at"] is not None:
            bindings = bind_archive_skills(c, dao, row, profile, record_ids)
        sync_resume_mappings(c, owner, profile)
        snapshot = refresh_resume_portrait_knowledge(
            c, owner, contacts=profile.contacts, candidate_name=profile.basic.name
        )
        if old.get("semantic") and old["semantic"] != snapshot.get("semantic"):
            raise ValueError("Refusing to replace historical semantic evidence")
        snapshot["skill_refresh"] = stamp
        if (
            tag_keys
            and tag_keys["sha256"] == row["sha256"]
            and not row["manual_profile_protection"]
        ):
            snapshot["work_tag_keys"] = tag_keys
        c.execute(
            update(resume_archive_state)
            .where(resume_archive_state.c.resume_id == owner)
            .values(portrait_knowledge_snapshot=snapshot)
        )
        counts = Counter(
            published=1, skill_codes=bindings, fields=len(snapshot["skill_fragments"])
        )
        for entry in snapshot["skill_fragments"].values():
            for span in entry["spans"]:
                counts[span["relation"]] += 1
                if span["proficiency_code"]:
                    counts["level_spans"] += 1
        return counts


# The source version is the acknowledgement. A failed write remains different
# from the current release. Older revisions run first to avoid starvation.
def process_changes(engine, settings, limit):
    import logging

    from app.common.util.database_util import database_lock
    from app.dao.job.portrait import JobPortraitDAO
    from app.dao.talent.construction import mark_profile_pending
    from app.services.talent.profile.worker import ProfileWorker

    if (
        not settings.knowledge_refresh_enabled
        or settings.knowledge_governance_mode != "live"
    ):
        return {"disabled": 1}
    stats = Counter()
    with database_lock(engine, "kb-refresh") as acquired:
        if not acquired:
            return {"busy": 1}
        with engine.connect() as c:
            version = current_lexicon_version(c)
            stamp = """NOT (JSON_EXTRACT(a.portrait_knowledge_snapshot,'$.skill_refresh')
                    <=> JSON_ARRAY(:extractor,:version,a.revision))"""
            # A partial archive may have details without a basic row. Only
            # entirely empty parse drafts lack a profile that can be projected.
            readable = " OR ".join(
                f"EXISTS (SELECT 1 FROM {name} b WHERE b.resume_id=r.id AND b.is_deleted=0)"
                for name in sorted(
                    {
                        "resume_basic",
                        *(table.name for table in _COLLECTION_TABLES.values()),
                    }
                )
            )
            valid = f"""r.is_deleted=0 AND r.status IN (3,5) AND a.portrait_knowledge_snapshot IS NOT NULL AND ({readable})"""
            queries = {
                "resume": f"""SELECT r.id FROM resume r JOIN resume_archive_state a ON a.resume_id=r.id
                    WHERE {valid} AND {stamp} ORDER BY COALESCE(JSON_EXTRACT(a.portrait_knowledge_snapshot,'$.skill_refresh[1]'),0),r.id""",
                "job": """SELECT p.job_id FROM job_portrait p JOIN job j ON p.job_id=j.id
                    WHERE p.state=3 AND j.is_deleted=0 AND p.is_deleted=0 AND p.facts_token=j.facts_token
                    AND p.change_token IS NOT NULL AND NOT (p.lexicon_version <=> :version)
                    ORDER BY p.lexicon_version,p.job_id""",
                "talent": f"""SELECT p.talent_id FROM talent_portrait p JOIN talent t ON t.id=p.talent_id
                    WHERE p.state=2 AND p.is_deleted=0 AND t.is_deleted=0 AND t.state=1
                    AND NOT (p.lexicon_version <=> :version) AND NOT EXISTS (
                      SELECT 1 FROM talent_resume tr JOIN resume r ON r.id=tr.resume_id JOIN resume_archive_state a ON a.resume_id=r.id
                      WHERE tr.talent_id=t.id AND tr.is_deleted=0 AND {valid} AND {stamp})
                    ORDER BY p.lexicon_version,p.talent_id""",
            }
            pending = {
                k: c.scalars(
                    text(q), {"version": version, "extractor": EXTRACTOR_VERSION}
                ).all()
                for k, q in queries.items()
            }
        worker = ProfileWorker(engine, ACTOR)
        crypto = ResumeCrypto(settings.resume_data_key)
        for domain, ids in pending.items():
            stats[domain + "_due"] = len(ids)
            completed = 0
            for owner in ids:
                if completed >= limit:
                    break
                try:
                    if domain == "resume":
                        state = next(
                            iter(
                                refresh_resume(engine, owner, crypto, settings=settings)
                            )
                        )
                    elif domain == "job":
                        with search_transaction(engine) as c:
                            state = JobPortraitDAO(c).refresh_skills(owner, ACTOR)
                    else:
                        state = worker.refresh_skills(owner)
                        if state == "skipped":
                            with search_transaction(engine) as c:
                                active = c.scalar(
                                    text(
                                        "select state from talent_portrait where talent_id=:id and is_deleted=0 for update"
                                    ),
                                    {"id": owner},
                                )
                                if active == 2:
                                    mark_profile_pending(c, owner, ACTOR)
                                    state = "scheduled"
                    stats[domain + "_" + state] += 1
                    completed += state != "skipped"
                except Exception as exc:
                    logging.getLogger(__name__).exception(
                        "kb_refresh_failed domain=%s type=%s",
                        domain,
                        type(exc).__name__,
                        exc_info=False,
                    )
                    stats["failed"] += 1
        return dict(stats)
