"""Close unmodified extraction drafts without converting a local answer into an alias."""

from collections import Counter
from itertools import batched

from sqlalchemy import text

from app.common.util.knowledge_code import concept_code
from app.common.util.resume_text_util import resume_lookup_key
from app.services.knowledge.management import receipt
from app.services.knowledge.mapping_catalog import catalog_transaction
from app.services.knowledge.skill_candidates import CLOSED_DRAFT
from app.services.knowledge.term_groups import ACTOR


def _candidates(c, codes=None, *, include_unlinked=False):
    clauses = (
        " AND concept_code IN :codes ORDER BY id FOR UPDATE"
        if codes
        else " ORDER BY id"
    )
    rows = c.execute(
        text(
            """
        SELECT id, concept_code, concept_name FROM kb_skill
        WHERE state=3 AND is_deleted=0 AND origin=3 AND updated_by=created_by
        AND catalog_revision=0 AND parent_code IS NULL AND description IS NULL
        AND COALESCE(JSON_LENGTH(aliases),0)=0 AND COALESCE(JSON_LENGTH(related_json),0)=0
        AND COALESCE(JSON_LENGTH(implies_json),0)=0
    """
            + clauses
        ),
        {"codes": tuple(codes)} if codes else {},
    )
    found = {
        r.concept_code: r.id
        for r in rows
        if concept_code("skill", resume_lookup_key(r.concept_name)) == r.concept_code
    }
    if not found:
        return {}
    # Never close a target of a source, curated decision or a fact. The
    # repeated read under the draft lock protects against concurrent extracts.
    args = {"codes": tuple(found)}
    for statement in (
        "SELECT concept_code FROM resume_skill WHERE concept_code IN :codes",
        "SELECT concept_code FROM talent_portrait_signal WHERE concept_code IN :codes",
        "SELECT concept_code FROM job_portrait_requirement_term WHERE concept_code IN :codes",
        "SELECT concept_ref FROM job_portrait_requirement_term WHERE concept_ref IN :codes",
        "SELECT reference FROM ops_kb_mapping_occurrence WHERE catalog='skill' AND reference IN :codes",
        "SELECT target_reference FROM ops_kb_mapping_review_event WHERE catalog='skill' AND target_reference IN :codes AND action<>'close_draft'",
    ):
        for code in c.scalars(text(statement), args):
            found.pop(code, None)
    if not found:
        return {}
    linked = set()
    for row in c.execute(
        text(
            """
        SELECT SUBSTR(o.path,9) AS code, o.status, o.is_active, o.mapping_method,
          o.review_id, o.decision_source, o.auto_revision, k.id AS target
        FROM ops_kb_mapping_occurrence o LEFT JOIN kb_skill k
          ON o.reference=k.concept_code AND k.is_deleted=0 AND k.state=1
        WHERE o.catalog='skill' AND o.path IN :paths
        """
            + (" FOR UPDATE" if codes else "")
        ),
        {"paths": tuple("mention." + ref for ref in found)},
    ):
        if (
            row.review_id
            or row.mapping_method == "manual"
            or row.decision_source == "manual"
        ):
            found.pop(row.code, None)
        elif row.is_active:
            if row.status != "mapped" or not row.auto_revision or not row.target:
                found.pop(row.code, None)
            else:
                linked.add(row.code)
    return {
        code: ("bound" if code in linked else "unlinked")
        for code in found
        if code in linked or include_unlinked
    }


def retire_drafts(engine, *, apply=False, include_unlinked=False, limit=None):
    """Explicit maintenance only. A subsequent new witness can reopen a closed draft."""
    with engine.connect() as c:
        candidates = _candidates(c, include_unlinked=include_unlinked)
    chosen = list(candidates)[:limit]
    stats = Counter(candidates[code] for code in chosen)
    if apply:
        for part in batched(chosen, 200):
            with engine.connect() as c, catalog_transaction(c, "skill"):
                current = _candidates(c, part, include_unlinked=include_unlinked)
                stats["changed"] += len(part) - len(current)
                if not current:
                    continue
                stats["closed"] += c.execute(
                    text("""
                    UPDATE kb_skill SET state=2,updated_by=:actor
                    WHERE concept_code IN :codes AND state=3 AND is_deleted=0 AND origin=3
                      AND updated_by=created_by AND catalog_revision=0
                """),
                    {"actor": CLOSED_DRAFT, "codes": tuple(current)},
                ).rowcount
                receipt(
                    c,
                    catalog="skill",
                    action="close_draft",
                    target=None,
                    source="rule",
                    scope="catalog",
                    actor=ACTOR,
                    reason="自动草稿已完成逐来源归一或没有有效来源",
                    result={"drafts": current},
                )
    return dict(stats, selected=len(chosen), shadow=int(not apply))
