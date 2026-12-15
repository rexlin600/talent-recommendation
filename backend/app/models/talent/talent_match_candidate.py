from sqlalchemy import CheckConstraint, Column, Computed, Index, Table, text
from sqlalchemy.dialects import mysql

from app.common.enums.talent_enums import CandidateBindType, MatchStatus
from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import metadata

talent_match_candidate = Table(
    "talent_match_candidate",
    metadata,
    primary_id(),
    Column("resume_id", mysql.BIGINT(), nullable=False, comment="简历 ID"),
    Column("talent_id", mysql.BIGINT(), comment="人才 ID，NULL 表示尚未选定人才"),
    Column(
        "target_slot",
        mysql.BIGINT(),
        Computed("COALESCE(talent_id, 0)", persisted=True),
        comment="唯一性索引内部键，未选定人才时为 0",
    ),
    Column("score", mysql.DECIMAL(5, 2), nullable=False, comment="匹配得分"),
    Column(
        "matched_evidence",
        mysql.JSON(none_as_null=True),
        nullable=False,
        comment="匹配证据",
    ),
    Column("rule_version", mysql.VARCHAR(32), nullable=False, comment="匹配规则版本"),
    Column(
        "status",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
        comment=MatchStatus.__doc__,
    ),
    Column(
        "bind_type",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
        comment=CandidateBindType.__doc__,
    ),
    Column("reviewed_by", mysql.VARCHAR(64), comment="复核人"),
    Column("reviewed_at", mysql.DATETIME(fsp=3), comment="复核时间"),
    *audit_columns(),
    CheckConstraint(
        "status IN (0, 1, 3) AND bind_type IN (0, 1)",
        name="ck_talent_match_codes",
    ),
    CheckConstraint(
        "talent_id IS NOT NULL OR (status = 0 AND bind_type = 0)",
        name="ck_talent_match_unassigned",
    ),
    **MYSQL_TABLE_OPTIONS,
    comment="简历与人才绑定审核及自动、手动绑定记录",
)
Index(
    "uk_talent_match_pair",
    talent_match_candidate.c.resume_id,
    talent_match_candidate.c.target_slot,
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
