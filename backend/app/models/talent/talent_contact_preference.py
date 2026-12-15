from sqlalchemy import Column, Table
from sqlalchemy.dialects import mysql

from app.common.enums.talent_enums import ContactConsent
from app.models.table_columns import MYSQL_TABLE_OPTIONS

from ._metadata import metadata

talent_contact_preference = Table(
    "talent_contact_preference",
    metadata,
    Column(
        "talent_id",
        mysql.BIGINT(),
        primary_key=True,
        autoincrement=False,
        comment="人才 ID",
    ),
    Column(
        "consent_status",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        comment=ContactConsent.__doc__,
    ),
    Column("consent_at", mysql.DATETIME(fsp=3), comment="联系授权或撤回时间"),
    **MYSQL_TABLE_OPTIONS,
    comment="人才联系授权与撤回记录",
)
