from sqlalchemy import Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.common.enums.talent_enums import MatchStatus
from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import metadata

talent_match_candidate = Table(
    "talent_match_candidate",
    metadata,
    primary_id(),
    Column("resume_id", mysql.BIGINT(), nullable=False),
    Column("talent_id", mysql.BIGINT(), nullable=False),
    Column("score", mysql.DECIMAL(5, 2), nullable=False),
    Column("matched_evidence", mysql.JSON(none_as_null=True), nullable=False),
    Column("rule_version", mysql.VARCHAR(32), nullable=False),
    Column(
        "status",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
        comment=MatchStatus.__doc__,
    ),
    Column("reviewed_by", mysql.VARCHAR(64)),
    Column("reviewed_at", mysql.DATETIME(fsp=3)),
    *audit_columns(),
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "uk_talent_match_pair",
    talent_match_candidate.c.resume_id,
    talent_match_candidate.c.talent_id,
    talent_match_candidate.c.is_deleted,
    unique=True,
)
Index(
    "idx_talent_match_review",
    talent_match_candidate.c.status,
    talent_match_candidate.c.is_deleted,
    talent_match_candidate.c.score,
    talent_match_candidate.c.id,
)
Index(
    "idx_talent_match_talent",
    talent_match_candidate.c.talent_id,
    talent_match_candidate.c.is_deleted,
    talent_match_candidate.c.status,
)
