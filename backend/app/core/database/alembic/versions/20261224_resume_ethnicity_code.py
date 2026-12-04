"""Persist the canonical reference for a disclosed résumé ethnicity."""

from alembic import op
from sqlalchemy import Column, text
from sqlalchemy.dialects.mysql import CHAR

revision = "20261224_resume_ethnicity"
down_revision = "20261223_resume_knowledge"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.add_column(
        "resume_basic",
        Column(
            "ethnicity_code",
            CHAR(2, charset="ascii", collation="ascii_bin"),
            comment="民族知识库标准编码",
        ),
    )
    # Only bind previously normalized, exactly named legacy values. Ambiguous
    # spellings remain available to the résumé mapping backfill for review.
    op.execute(
        text("""
            UPDATE resume_basic AS basic
            JOIN kb_ethnicity AS term
              ON basic.ethnicity = term.ethnicity_name
             AND BINARY basic.ethnicity = BINARY term.ethnicity_name
             AND term.state = 1 AND term.is_deleted = 0
            SET basic.ethnicity_code = term.ethnicity_code,
                basic.updated_at = basic.updated_at
            WHERE basic.is_deleted = 0 AND basic.ethnicity_code IS NULL
        """)
    )
    # If a legacy portrait reviewer already decided the exact still-current
    # résumé disclosure, keep that decision in the authoritative archive queue.
    op.execute(
        text("""
            INSERT INTO kb_mapping_occurrence (
                subject_type, subject_id, path, source_field, parse_task_id,
                catalog, original, term_key, qualifiers, context, status,
                reference, candidate_name, review_id
            )
            WITH decisions AS (
                SELECT prior.*, source.profile_parse_task_id,
                       COUNT(*) OVER (PARTITION BY source.id) AS decision_count
                FROM kb_mapping_occurrence AS prior
                JOIN resume AS source ON source.id = prior.source_resume_id
                JOIN resume_basic AS basic ON basic.resume_id = source.id
                LEFT JOIN kb_ethnicity AS term
                  ON term.ethnicity_code = prior.reference AND term.state = 1
                 AND term.is_deleted = 0
                WHERE prior.subject_type = 'talent' AND prior.catalog = 'ethnicity'
                  AND prior.is_active = 1 AND prior.review_id IS NOT NULL
                  AND (prior.status IN ('ignored', 'deferred')
                       OR (prior.status = 'mapped' AND term.id IS NOT NULL))
                  AND source.is_deleted = 0 AND basic.is_deleted = 0
                  AND prior.source_field = CONCAT('resume_basic.', basic.id)
                  AND CAST(prior.original AS BINARY)
                      = CAST(COALESCE(basic.ethnicity_raw, basic.ethnicity) AS BINARY)
                  AND NOT EXISTS (
                    SELECT 1 FROM kb_mapping_occurrence AS direct
                    WHERE direct.subject_type = 'resume' AND direct.subject_id = source.id
                      AND direct.path = 'basic.ethnicityCode' AND direct.is_active = 1
                  )
            )
            SELECT 'resume', source_resume_id, 'basic.ethnicityCode', 'basic.ethnicity',
                   profile_parse_task_id, 'ethnicity', original, term_key,
                   JSON_ARRAY(), '', status, reference, candidate_name, review_id
            FROM decisions WHERE decision_count = 1
        """)
    )
    op.execute(
        text("""
            UPDATE resume_basic AS basic
            JOIN kb_mapping_occurrence AS direct
              ON direct.subject_type = 'resume' AND direct.subject_id = basic.resume_id
             AND direct.path = 'basic.ethnicityCode' AND direct.is_active = 1
            JOIN kb_mapping_occurrence AS prior
              ON prior.subject_type = 'talent' AND prior.source_resume_id = basic.resume_id
             AND prior.review_id = direct.review_id AND prior.catalog = 'ethnicity'
             AND prior.source_field = CONCAT('resume_basic.', basic.id)
            LEFT JOIN kb_ethnicity AS term ON term.ethnicity_code = direct.reference
            SET basic.ethnicity_raw = COALESCE(basic.ethnicity_raw, basic.ethnicity),
                basic.ethnicity = term.ethnicity_name,
                basic.ethnicity_code = term.ethnicity_code,
                basic.updated_at = basic.updated_at,
                prior.is_active = 0
            WHERE basic.is_deleted = 0 AND prior.is_active = 1
        """)
    )


def downgrade() -> None:
    op.drop_column("resume_basic", "ethnicity_code")
