"""实体映射，证书主数据。"""

from sqlalchemy import Column, Index, Table
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import (
    aliases_column,
    catalog_revision_column,
    concept_code_check,
    metadata,
    origin_column,
    state_column,
)

kb_certificate = Table(
    "kb_certificate",
    metadata,
    primary_id(comment="主键"),
    Column(
        "concept_code",
        mysql.CHAR(12, collation="utf8mb4_bin"),
        nullable=False,
        comment="标准证书编码",
    ),
    Column(
        "certificate_name", mysql.VARCHAR(192), nullable=False, comment="证书标准名称"
    ),
    aliases_column(),
    origin_column(),
    Column(
        "certificate_type",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        comment="证书类型 1 职业资格、2 专业认证、3 其他证书",
    ),
    Column(
        "issuer_name", mysql.VARCHAR(192), nullable=False, comment="颁发机构标准名称"
    ),
    Column(
        "validity_months",
        mysql.SMALLINT(unsigned=True),
        comment="标准有效期月数 0 长期有效、NULL 未知或因发证批次而异",
    ),
    Column("validity_days", mysql.SMALLINT(unsigned=True), comment="不足整月或按天计的有效期"),
    Column(
        "usage_scope",
        mysql.TINYINT(unsigned=True),
        comment="适用范围 1 通用、2 特定行业、NULL 待核",
    ),
    Column("industry_json", mysql.JSON(none_as_null=True), comment="适用行业编码"),
    state_column(),
    concept_code_check("certificate"),
    *audit_columns(),
    catalog_revision_column(),
    comment="证书主数据",
    **MYSQL_TABLE_OPTIONS,
)
Index("uk_kb_certificate_code", kb_certificate.c.concept_code, unique=True)
Index("idx_kb_certificate_revision", kb_certificate.c.catalog_revision)
Index(
    "idx_kb_certificate_name",
    kb_certificate.c.certificate_name,
    kb_certificate.c.is_deleted,
    kb_certificate.c.issuer_name,
)
