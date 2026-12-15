from sqlalchemy import Column, Index, text
from sqlalchemy.dialects import mysql

from app.common.enums.job_enums import JobPortraitState

from ._metadata import _ascii, _table

job_portrait = _table(
    "job_portrait",
    Column("job_id", mysql.BIGINT(), nullable=False, comment="岗位 ID，每岗一条"),
    Column(
        "facts_token",
        mysql.INTEGER(unsigned=True),
        comment="画像对应的岗位事实变更令牌",
    ),
    Column("change_token", _ascii(32), comment="当前生效画像的并发校验令牌"),
    Column(
        "facet_version",
        mysql.INTEGER(unsigned=True),
        comment="已发布条件使用的比较面版本",
    ),
    Column(
        "lexicon_version",
        mysql.INTEGER(unsigned=True),
        comment="已发布条件使用的词库版本",
    ),
    Column(
        "published_producer_version",
        mysql.VARCHAR(64),
        comment="生效画像的提示词及校验版本",
    ),
    Column(
        "is_calibrated",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
        comment="是否已人工校准生效画像：0 否、1 是",
    ),
    Column("input_digest", mysql.BINARY(32), comment="本次推理输入 SHA-256 摘要"),
    Column("model_version", mysql.VARCHAR(96), comment="本次推理模型版本"),
    Column("producer_version", mysql.VARCHAR(64), comment="本次推理的提示词及校验版本"),
    Column(
        "state",
        mysql.TINYINT(unsigned=True),
        comment=JobPortraitState.__doc__,
    ),
    Column(
        "attempt_no",
        mysql.SMALLINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
        comment="推理尝试次数",
    ),
    Column("locked_by", mysql.VARCHAR(64), comment="推理租约持有者"),
    Column("lease_expire_at", mysql.DATETIME(fsp=3), comment="推理租约到期时间"),
    Column("started_at", mysql.DATETIME(fsp=3), comment="推理开始时间"),
    Column("finished_at", mysql.DATETIME(fsp=3), comment="推理结束时间"),
    Column("failure_code", _ascii(64), comment="推理失败编码"),
    Column("failure_reason", mysql.VARCHAR(512), comment="推理失败说明"),
    comment="一岗一条的当前画像及生成状态",
)
Index("uk_job_profile_job", job_portrait.c.job_id, unique=True)
Index(
    "idx_job_profile_pick",
    job_portrait.c.state,
    job_portrait.c.is_deleted,
    job_portrait.c.lease_expire_at,
    job_portrait.c.id,
)
