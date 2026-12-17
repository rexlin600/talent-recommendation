"""One in-memory decision per catalog and spelling. Only business results persist."""

import json
from collections import defaultdict
from dataclasses import dataclass
from hashlib import sha256

from sqlalchemy import select, text

from app.common.util.resume_text_util import resume_lookup_key as key
from app.dao.knowledge.catalog import catalog_table
from app.models.talent import talent
from app.services.knowledge.skill_review import current_skill_sources
from app.services.knowledge.source_review_routing import has_manual_edit_protection

ACTOR = "kb-judge"


@dataclass(frozen=True)
class Evidence:
    id: int
    owner: int
    source: str
    origin: int
    path: str
    hash: str
    version: str
    qualifiers: tuple[str, ...]
    relation: str
    context: str
    status: str
    draft: str | None = None

    @property
    def independent(self):
        return ("job" if self.source == "job" else "resume", self.origin)


@dataclass(frozen=True)
class Term:
    catalog: str
    label: str
    rows: tuple[Evidence, ...]

    @property
    def word(self):
        return key(self.label)

    @property
    def fingerprint(self):
        return sha256(repr(self).encode()).hexdigest()


OCCURRENCES = """
SELECT o.id,o.status,o.term_key,o.subject_type,o.subject_id,o.source_resume_id,o.source_hash,o.source_field,o.path,
o.context,o.original,o.catalog,o.qualifiers,o.job_portrait_token,a.revision,
p.profile_version,coalesce(r.id,o.subject_id) as source_owner,r.status as resume_status,
a.confirmed_at,a.manual_profile_protection,jr.use_gate,jr.adjustment,jr.enabled
FROM ops_kb_mapping_occurrence o
LEFT JOIN resume r ON o.subject_type<>'job' AND r.id=coalesce(o.source_resume_id,o.subject_id) AND r.is_deleted=0
LEFT JOIN resume_archive_state a ON a.resume_id=r.id
LEFT JOIN talent_portrait p ON o.subject_type='talent' AND p.talent_id=o.subject_id AND p.is_deleted=0 AND p.state=2
LEFT JOIN talent t ON t.id=p.talent_id AND t.state=1 AND t.is_deleted=0
LEFT JOIN talent_resume tr ON tr.talent_id=t.id AND tr.resume_id=r.id AND tr.is_deleted=0
LEFT JOIN job j ON o.subject_type='job' AND j.id=o.subject_id AND j.is_deleted=0 AND j.status=2
LEFT JOIN job_basic jb ON jb.job_id=j.id AND jb.is_deleted=0
LEFT JOIN job_portrait jp ON jp.job_id=j.id AND jp.facts_token=j.facts_token AND jp.state=3
 AND jp.is_deleted=0 AND jp.change_token=o.job_portrait_token
LEFT JOIN job_portrait_requirement jr ON jr.id=o.job_requirement_id AND jr.portrait_token=jp.change_token AND jr.is_deleted=0
WHERE o.catalog <> 'ethnicity' AND o.path NOT LIKE 'mention.%' AND o.is_active=1 AND o.review_id IS NULL AND o.status IN ('pending','manual') AND o.source_hash IS NOT NULL
AND ((o.subject_type='job' AND jr.enabled=1 AND jb.job_id IS NOT NULL AND jr.adjustment IS NULL)
OR (o.subject_type IN ('resume','talent') AND r.status=3 AND a.confirmed_at IS NOT NULL
AND (o.subject_type='resume' OR tr.id IS NOT NULL)))
"""


def _business(c, ids=None, lock=False):
    sql = OCCURRENCES
    args = {}
    if ids is not None:
        if not ids:
            return
        sql += " AND o.id IN :ids"
        args["ids"] = tuple(ids)
    if lock:
        sql += " FOR UPDATE"
    for r in c.execute(text(sql), args).mappings():
        subject = r["subject_type"]
        if subject != "job" and has_manual_edit_protection(r["manual_profile_protection"]):
            continue
        relation = (
            ("hard" if r["use_gate"] else "requirement")
            if subject == "job"
            else "semantic"
            if r["path"].startswith("semantic.")
            else "portrait"
            if subject == "talent"
            else "archive"
        )
        version = r["job_portrait_token"] or (
            f"{r['profile_version']}/{r['revision']}"
            if subject == "talent"
            else str(r["revision"])
        )
        yield (
            r["catalog"],
            r["original"],
            Evidence(
                r["id"],
                r["subject_id"],
                subject,
                r["source_owner"],
                r["path"],
                r["source_hash"],
                version,
                tuple(sorted(json.loads(r["qualifiers"]))),
                relation,
                r["context"] or "",
                r["status"],
            ),
        )


def _candidates(c):
    _, kb, _ = catalog_table("skill")
    visible = current_skill_sources(c)
    src = visible.c
    drafts = c.execute(
        select(visible, kb.c.concept_name, kb.c.skill_kind, talent.c.resume_primary_id)
        .select_from(visible)
        .outerjoin(
            talent, (src.subject_type == "talent") & (talent.c.id == src.subject_id)
        )
        .join(kb, kb.c.concept_code == src.concept_code)
        .where(
            kb.c.state == 3, kb.c.is_deleted == 0, src.status.in_(("pending", "manual"))
        )
    )
    for row in drafts:
        yield (
            "skill",
            row.concept_name,
            Evidence(
                row.occurrence_id,
                row.subject_id,
                row.subject_type,
                row.resume_primary_id or row.subject_id,
                "mention." + row.concept_code,
                row.source_hash,
                row.portrait_version,
                (row.skill_kind,),
                "mention",
                row.excerpt,
                row.status,
                row.concept_code,
            ),
        )


def discover(c, *, include_manual=False, catalog=None, terms=()):
    groups = defaultdict(list)
    labels = {}
    wanted = {key(w) for w in terms}

    def collect(source):
        for cat, label, row in source:
            word = key(label)
            if (
                not word
                or (catalog and catalog != cat)
                or (wanted and word not in wanted)
            ):
                continue
            groups[cat, word].append(row)
            labels.setdefault((cat, word), label)

    collect(_business(c))
    if catalog in (None, "skill"):
        collect(_candidates(c))
    result = [
        Term(cat, labels[cat, word], tuple(sorted(rows, key=lambda r: r.id)))
        for (cat, word), rows in groups.items()
        if include_manual or any(r.status == "pending" for r in rows)
    ]
    return sorted(result, key=lambda t: (-len(t.rows), t.catalog, t.word))
