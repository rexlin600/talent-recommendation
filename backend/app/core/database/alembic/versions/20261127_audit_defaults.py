"""Set default audit actors on business tables.

Revision ID: 20261127_audit_defaults
Revises:
Create Date: 2026-11-27
"""

from alembic import op

revision = "20261127_audit_defaults"
down_revision = None
branch_labels = None
depends_on = None

BUSINESS_TABLES = (
    "resume",
    "resume_parse_task",
    "resume_parse_snapshot",
    "resume_basic",
    "resume_contact",
    "resume_education",
    "resume_intent",
    "resume_work_experience",
    "resume_project_experience",
    "resume_certificate",
    "resume_award",
    "resume_language",
    "resume_skill",
    "resume_self_evaluation",
    "resume_link",
    "talent",
    "talent_resume",
    "talent_identity",
    "talent_match_candidate",
    "talent_profile",
    "talent_profile_capability",
    "talent_profile_qualification",
    "talent_profile_tag",
    "talent_profile_finding",
    "talent_profile_supplement",
    "talent_profile_evidence",
    "job",
    "job_source",
    "job_parse_task",
    "job_parse_snapshot",
    "job_profile",
    "job_requirement",
    "talent_job_match",
    "kb_skill",
    "kb_language",
    "kb_position",
    "kb_industry",
    "kb_function",
    "kb_company",
    "kb_school",
    "kb_major",
    "kb_certificate",
    "kb_concept_relation",
    "kb_source",
)


def upgrade() -> None:
    for table_name in BUSINESS_TABLES:
        op.execute(
            f"ALTER TABLE `{table_name}` "
            "ALTER COLUMN `created_by` SET DEFAULT '9527', "
            "ALTER COLUMN `updated_by` SET DEFAULT '9527'"
        )


def downgrade() -> None:
    for table_name in BUSINESS_TABLES:
        op.execute(
            f"ALTER TABLE `{table_name}` "
            "ALTER COLUMN `created_by` DROP DEFAULT, "
            "ALTER COLUMN `updated_by` DROP DEFAULT"
        )
