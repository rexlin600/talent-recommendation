"""Audit mapping storage boundaries using aggregate-only, read-only checks."""

import json

from sqlalchemy import inspect, text

from app.core.config import Settings
from app.core.database.engine import database_engine

_OCCURRENCES = "audit_kb_mapping_occurrence"
_REVIEWS = "audit_kb_mapping_review"
_PROJECTION = "ops_kb_term_occurrence"
_OVERLAP = f"""
SELECT COUNT(*) AS occurrences,
       COALESCE(SUM(o.is_active),0) AS active_occurrences,
       COALESCE(SUM(p.id IS NULL),0) AS missing_projection,
       COALESCE(SUM(p.id IS NOT NULL AND NOT((p.is_deleted=0) <=> o.is_active)),0) AS active_mismatch,
       COALESCE(SUM(p.id IS NOT NULL AND NOT(p.status <=> CASE o.status
           WHEN 'pending' THEN 'pending_auto'
           WHEN 'manual' THEN 'pending_manual'
           WHEN 'deferred' THEN 'pending_manual'
           WHEN 'mapped' THEN 'resolved'
           ELSE o.status END)),0) AS status_mismatch,
       COALESCE(SUM(p.id IS NOT NULL AND NOT(p.target_ref <=> IF(o.status='mapped',o.reference,NULL))),0)
           AS target_mismatch,
       COALESCE(SUM(p.id IS NOT NULL AND NOT(
           (p.source_type,p.source_id,p.source_path,p.catalog) <=>
           (o.subject_type,o.subject_id,o.path,o.catalog))),0) AS source_locator_mismatch,
       COALESCE(SUM(p.id IS NOT NULL AND NOT(p.term_text_masked <=> o.original)),0) AS masked_term_mismatch,
       COALESCE(SUM(p.id IS NOT NULL AND NOT(p.source_text <=> o.context)),0) AS different_source_text,
       COALESCE(SUM(p.id IS NOT NULL AND NOT(p.term_text <=> o.original)),0) AS different_term_text,
       COUNT(p.target_name) AS retained_target_name_snapshots,
       COUNT(p.decided_at) AS retained_decision_time_snapshots,
       COALESCE(SUM(p.publish_alias),0) AS retained_alias_decisions,
       COALESCE(SUM(p.id IS NOT NULL AND NOT(
           p.status_reason <=> LEFT(COALESCE(r.reason,o.review_note),512)
       )),0) AS decision_reason_mismatch
FROM {_OCCURRENCES} o
LEFT JOIN {_PROJECTION} p ON p.id=o.id
LEFT JOIN {_REVIEWS} r ON r.id=o.review_id
"""


_CANONICAL = "ops_kb_mapping_occurrence"
_EVENTS = "ops_kb_mapping_review_event"
_ARCHIVE = "kb_mapping_projection_archive"


def _canonical_stats(c):
    stats = dict(
        c.execute(
            text(f"""
        SELECT COUNT(*) AS occurrences,
               COALESCE(SUM(o.is_active),0) AS active_occurrences,
               COUNT(o.effective_review_id) AS linked_effective_events,
               COALESCE(SUM(o.effective_review_id IS NOT NULL AND r.id IS NULL),0) AS missing_events,
               COUNT(o.target_name_snapshot) AS retained_target_name_snapshots,
               COUNT(o.decided_at) AS retained_decision_time_snapshots,
               COALESCE(SUM(o.publish_alias),0) AS retained_alias_decisions
        FROM {_CANONICAL} o LEFT JOIN {_EVENTS} r ON r.id=o.effective_review_id
    """)
        )
        .mappings()
        .one()
    )
    stats["review_event_types"] = dict(
        c.execute(
            text(f"""
        SELECT subject_type, COUNT(*) FROM {_EVENTS}
        GROUP BY subject_type ORDER BY subject_type
    """)
        )
        .tuples()
        .all()
    )
    stats["archive_present"] = inspect(c).has_table(_ARCHIVE)
    return stats


def main():
    engine = database_engine(Settings())
    try:
        with engine.connect() as connection:
            connection.exec_driver_sql(
                "START TRANSACTION WITH CONSISTENT SNAPSHOT, READ ONLY"
            )
            if inspect(connection).has_table(_CANONICAL):
                stats = _canonical_stats(connection)
            else:
                stats = dict(connection.execute(text(_OVERLAP)).mappings().one())
                stats["orphan_projection"] = connection.scalar(
                    text(f"""
                    SELECT COUNT(*) FROM {_PROJECTION} p
                    LEFT JOIN {_OCCURRENCES} o ON o.id=p.id WHERE o.id IS NULL
                """)
                )
                stats["review_event_types"] = {
                    category: count
                    for category, count in connection.execute(
                        text(f"""
                        SELECT subject_type, COUNT(*) FROM {_REVIEWS}
                        GROUP BY subject_type ORDER BY subject_type
                    """)
                    )
                }
            connection.rollback()
    finally:
        engine.dispose()
    print(json.dumps(stats, ensure_ascii=False, indent=2, default=int))


if __name__ == "__main__":
    main()
