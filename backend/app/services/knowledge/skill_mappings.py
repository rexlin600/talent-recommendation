"""Live business occurrences shared by portrait review and search. No separate index."""

from sqlalchemy import func, select, update

from app.models.knowledge import audit_kb_mapping_occurrence as occurrence

o = occurrence.c
# The stable path locates the originating draft. A merge changes the
# resolved reference, without rewriting the text or its original locator.
all_mentions = select(
    o.id.label("occurrence_id"),
    o.subject_type,
    o.subject_id,
    func.coalesce(o.reference, func.substr(o.path, 9)).label("concept_code"),
    o.source_field,
    o.context.label("excerpt"),
    o.source_hash,
    o.status,
).where(
    o.catalog == "skill",
    o.path.like("mention.%"),
    o.is_active.is_(True),
)
skill_mentions = all_mentions.where(o.status != "ignored").subquery("skill_mentions")


def resolve_mentions(connection, code, target, note, revision=None):
    return connection.execute(
        update(occurrence)
        .where(
            o.is_active.is_(True),
            o.catalog == "skill",
            o.path == "mention." + code,
            o.review_id.is_(None),
            o.status.in_(("pending", "manual", "deferred")),
        )
        .values(
            reference=target,
            status="mapped" if target else "ignored",
            review_note=note,
            mapping_method="manual" if revision is None else "rule",
            issue_type=None,
            sense_key=None,
            suggestion_json=None,
            auto_revision=revision,
        )
    ).rowcount
