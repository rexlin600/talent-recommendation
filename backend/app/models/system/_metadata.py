"""Shared metadata for system tables."""

from sqlalchemy import MetaData

metadata = MetaData()
_DOMAIN_COMMENT = "业务域 resume 简历，预留 job 职位、talent 人才"
