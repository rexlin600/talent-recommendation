"""Publish versioned portrait signals, and read candidate facts from the source résumé."""

from pathlib import Path

from alembic import op
from sqlalchemy import inspect, text

revision = "20261225_talent_profile_signals"
down_revision = "20261224_resume_ethnicity"
branch_labels = None
depends_on = None

_TALENT_COLUMNS = (
    "name",
    "gender_code",
    "birth_year",
    "birth_month",
    "current_location",
    "phone_cipher",
    "email_cipher",
    "wechat_cipher",
    "graduated_school_id",
    "graduated_school_name",
    "highest_degree_name",
    "highest_education_level",
    "work_start_year",
    "latest_company_id",
    "latest_company_name",
    "latest_position_title",
    "latest_job_start_date",
    "latest_job_start_precision",
    "latest_job_end_date",
    "latest_job_end_precision",
    "latest_job_is_ongoing",
    "expected_title",
    "expected_city",
    "salary_text",
    "salary_min",
    "salary_max",
    "salary_currency",
    "salary_period",
    "current_salary_monthly",
    "notice_period_days",
)
_TALENT_INDEXES = (
    "idx_talent_name",
    "idx_talent_location",
    "idx_talent_expected_city_title",
    "idx_talent_work_start",
    "idx_talent_graduated_school",
    "idx_talent_latest_company",
)
_PROFILE_COLUMNS = (
    "total_work_years",
    "management_years",
    "embedding_ref",
    "risk_rule_version",
    "risk_assessed_on",
    "risk_employment_gap",
    "risk_date_conflict",
    "risk_industry_change",
    "risk_frequent_moves",
)


def _columns(table):
    return {column["name"] for column in inspect(op.get_bind()).get_columns(table)}


def _drop_columns(table, columns, indexes=()):
    present_columns = _columns(table)
    present_indexes = {
        index["name"] for index in inspect(op.get_bind()).get_indexes(table)
    }
    changes = [f"DROP INDEX {name}" for name in indexes if name in present_indexes]
    changes.extend(f"DROP COLUMN {name}" for name in columns if name in present_columns)
    if changes:
        op.execute(f"ALTER TABLE {table} " + ", ".join(changes))


def _replace_published_details():
    if "item_type" not in _columns("talent_profile_evidence"):
        return

    # MySQL commits DDL independently. Stage replacements under new names and
    # swap both together only after the previously reviewed rows are copied.
    statements = Path(__file__).with_suffix(".sql").read_text(encoding="utf-8")
    for statement in statements.split(";"):
        if statement.strip():
            op.execute(statement)
    connection = op.get_bind()
    connection.execute(
        text("""
        INSERT INTO talent_profile_finding_next (
            id, profile_id, profile_version, finding_key, method, producer_key,
            finding_type, finding_code, severity, review_status, reviewed_by,
            reviewed_at, title, finding_text, created_by, created_at, updated_by,
            updated_at, is_deleted
        )
        SELECT legacy.id, profile.id, profile.profile_version,
               UNHEX(SHA2(CONCAT('legacy-finding:', legacy.id), 256)),
               'RULE', 'legacy', legacy.finding_type, legacy.finding_code,
               legacy.severity, legacy.review_status, legacy.reviewed_by,
               legacy.reviewed_at, legacy.title, legacy.finding_text,
               legacy.created_by, legacy.created_at, legacy.updated_by,
               legacy.updated_at, legacy.is_deleted
          FROM talent_profile_finding AS legacy
          JOIN talent_profile AS profile ON profile.talent_id = legacy.talent_id
         WHERE (legacy.review_status <> 0 OR legacy.reviewed_at IS NOT NULL)
           AND NOT EXISTS (SELECT 1 FROM talent_profile_finding_next AS copied
                           WHERE copied.id = legacy.id)
    """)
    )
    connection.execute(
        text("""
        INSERT INTO talent_profile_evidence_next (
            id, profile_id, profile_version, target_kind, target_id, evidence_origin,
            supplement_id, source_type, source_record_id, source_resume_id,
            source_revision, redacted_snippet, source_content_hash, evidence_role,
            evidence_key, created_by, created_at, updated_by, updated_at, is_deleted
        )
        SELECT legacy.id, finding.profile_id, finding.profile_version,
               'finding', finding.id, legacy.evidence_origin, legacy.supplement_id,
               legacy.source_type, legacy.source_record_id, legacy.source_resume_id,
               source.revision, legacy.evidence_snippet,
               UNHEX(SHA2(COALESCE(legacy.evidence_snippet, ''), 256)), 'legacy',
               UNHEX(SHA2(CONCAT('legacy-evidence:', legacy.id), 256)),
               legacy.created_by, legacy.created_at, legacy.updated_by,
               legacy.updated_at, legacy.is_deleted
          FROM talent_profile_evidence AS legacy
          JOIN talent_profile_finding_next AS finding ON finding.id = legacy.item_id
          JOIN talent_profile AS profile ON profile.id = finding.profile_id
          JOIN JSON_TABLE(profile.source_manifest, '$.sources[*]' COLUMNS (
              resume_id BIGINT PATH '$.resume_id', revision INT PATH '$.revision'
          )) AS source ON source.resume_id = legacy.source_resume_id
         WHERE legacy.item_type = 'talent_profile_finding' AND source.revision IS NOT NULL
           AND NOT EXISTS (SELECT 1 FROM talent_profile_evidence_next AS copied
                           WHERE copied.id = legacy.id)
    """)
    )
    op.execute("""
        RENAME TABLE talent_profile_finding TO talent_profile_finding_legacy,
                     talent_profile_evidence TO talent_profile_evidence_legacy,
                     talent_profile_finding_next TO talent_profile_finding,
                     talent_profile_evidence_next TO talent_profile_evidence
    """)


def upgrade() -> None:
    connection = op.get_bind()
    if "current_salary_monthly" in _columns("talent") and connection.scalar(
        text(
            "SELECT EXISTS (SELECT 1 FROM talent WHERE current_salary_monthly IS NOT NULL)"
        )
    ):
        raise RuntimeError("人才库有独立维护的当前月薪，请先归档该列现存数据再升级。")

    _replace_published_details()
    columns = _columns("talent_profile")
    if "resume_primary_id" in columns:
        op.execute(
            "ALTER TABLE talent_profile RENAME COLUMN resume_primary_id TO published_resume_id"
        )
    additions = {
        "published_resume_revision": "INT UNSIGNED NULL",
        "total_work_months": "INT UNSIGNED NULL",
        "total_work_basis": "VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin NULL",
        "management_months": "INT UNSIGNED NULL",
        "next_recheck_on": "DATE NULL",
        "build_meta": "JSON NULL",
        "summary_method": "VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NULL",
    }
    missing = [
        f"ADD COLUMN {name} {ddl}"
        for name, ddl in additions.items()
        if name not in columns
    ]
    if missing:
        op.execute("ALTER TABLE talent_profile " + ", ".join(missing))
    if "total_work_years" in columns:
        # Legacy summaries include rounded years and duplicated source facts.
        # Keep the monotonically increasing version and rebuild from evidence.
        op.execute("""
            UPDATE talent_profile AS profile JOIN talent ON talent.id = profile.talent_id
               SET profile.state = CASE
                   WHEN talent.resume_primary_id IS NULL OR talent.is_deleted <> 0
                        OR talent.state <> 1 THEN 3
                   WHEN profile.profile_version > 0 THEN 6 ELSE 1 END,
                   profile.published_resume_id = NULL, profile.input_digest = NULL,
                   profile.assessed_at = NULL, profile.source_manifest = NULL,
                   profile.summary_text = NULL, profile.seniority_level = NULL,
                   profile.avg_tenure_months = NULL, profile.job_change_count = NULL
        """)
        _drop_columns(
            "talent_profile", _PROFILE_COLUMNS, ("idx_talent_profile_filter",)
        )
    if "idx_talent_profile_filter" not in {
        index["name"] for index in inspect(connection).get_indexes("talent_profile")
    }:
        op.create_index(
            "idx_talent_profile_filter",
            "talent_profile",
            ["is_deleted", "state", "total_work_months", "seniority_level"],
        )
    _drop_columns("talent", _TALENT_COLUMNS, _TALENT_INDEXES)
    for table in (
        "talent_profile_evidence_legacy",
        "talent_profile_finding_legacy",
        "talent_profile_capability",
        "talent_profile_qualification",
        "talent_profile_tag",
    ):
        op.execute(f"DROP TABLE IF EXISTS {table}")


def downgrade() -> None:
    raise RuntimeError("此迁移移除了旧的画像物化副本，回退请从升级前的备份恢复。")
