from sqlalchemy import Column, ForeignKeyConstraint, Index, MetaData, Table, text
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import metadata
from .parse_task import parse_task


def _ascii(length):
    return mysql.VARCHAR(length, charset="ascii", collation="ascii_bin")


def _snapshot_table(md, instance_key="instance_id"):
    t = Table(
        "parse_snapshot",
        md,
        primary_id(),
        Column(
            "batch_type",
            mysql.TINYINT(unsigned=True),
            nullable=False,
            comment="批次类型 1 简历、2 岗位，与所属批次一致",
        ),
        Column("parse_task_id", mysql.BIGINT(), nullable=False, comment="解析批次 ID"),
        Column(
            "instance_id",
            mysql.BIGINT(),
            key=instance_key,
            nullable=False,
            comment="实例 ID：简历或岗位 ID，由批次类型区分",
        ),
        Column(
            "input_id", mysql.BIGINT(), nullable=False, comment="同一份输入的稳定编号"
        ),
        Column(
            "source_version",
            mysql.VARCHAR(128, collation="utf8mb4_bin"),
            comment="岗位输入版本；简历可为空",
        ),
        Column("source_sequence", mysql.BIGINT(unsigned=True), comment="来源序号"),
        Column(
            "ingest_method",
            mysql.TINYINT(unsigned=True),
            nullable=False,
            comment="接入方式：简历 1 手动上传、2 平台下载、3 自动化抓取、4 新媒体线索、5 其他；岗位 1 手工录入、2 上传文件、3 外部拉取、4 API 推送、5 批量导入",
        ),
        Column("source_url", mysql.VARCHAR(1024), comment="来源链接"),
        Column("source_locator", mysql.JSON(none_as_null=True), comment="来源定位"),
        Column("source_updated_at", mysql.DATETIME(fsp=3), comment="来源更新时间"),
        Column(
            "received_at",
            mysql.DATETIME(fsp=3),
            nullable=False,
            server_default=text("CURRENT_TIMESTAMP(3)"),
            comment="原输入接收时间",
        ),
        Column(
            "input_text", mysql.MEDIUMTEXT(), comment="历史输入原文或完整提取检查点"
        ),
        Column(
            "file_id",
            mysql.VARCHAR(128, collation="utf8mb4_bin"),
            comment="该输入的文件 ID",
        ),
        Column("file_name", mysql.VARCHAR(256), comment="原始文件名称"),
        Column("mime_type", mysql.VARCHAR(128), comment="原件 MIME 类型"),
        Column("file_extension", mysql.VARCHAR(32), comment="文件后缀"),
        Column("size_bytes", mysql.BIGINT(unsigned=True), comment="原件字节数"),
        Column(
            "structured_content",
            mysql.JSON(none_as_null=True),
            comment="手工结构化输入或提取检查点元数据",
        ),
        Column(
            "sha256",
            mysql.CHAR(64, charset="ascii", collation="ascii_bin"),
            nullable=False,
            comment="输入的 SHA-256 摘要",
        ),
        Column(
            "attempt_no",
            mysql.INTEGER(unsigned=True),
            nullable=False,
            server_default=text("1"),
            comment="来源内尝试序号",
        ),
        Column(
            "status",
            mysql.TINYINT(unsigned=True),
            nullable=False,
            server_default=text("1"),
            comment="执行状态 1 待执行、2 执行中、3 成功、4 失败、5 已取消",
        ),
        Column(
            "parser_version",
            mysql.VARCHAR(64),
            comment="原文抽取或映射规则版本，未选定可为空",
        ),
        Column("model_version", mysql.VARCHAR(64), comment="映射模型版本"),
        Column("locked_by", mysql.VARCHAR(64), comment="租约持有者"),
        Column("lease_expire_at", mysql.DATETIME(fsp=3), comment="租约到期时间"),
        Column("retry_at", mysql.DATETIME(fsp=3), comment="最早重试时间"),
        Column(
            "target_revision",
            mysql.INTEGER(unsigned=True),
            comment="重试目标简历档案修订号",
        ),
        Column("started_at", mysql.DATETIME(fsp=3), comment="开始时间"),
        Column("finished_at", mysql.DATETIME(fsp=3), comment="结束时间"),
        Column("failure_code", _ascii(64), comment="失败原因编码"),
        Column("failure_reason", mysql.VARCHAR(1000), comment="失败说明"),
        Column(
            "raw_text",
            mysql.MEDIUMTEXT(),
            comment="本次解析结果留存的正文，保留历史输出原貌",
        ),
        Column(
            "parsed_json",
            mysql.JSON(none_as_null=True),
            comment="该次解析结果，未完成时可为空",
        ),
        Column("field_confidence", mysql.JSON(none_as_null=True), comment="字段置信度"),
        Column(
            "quality_status",
            mysql.TINYINT(unsigned=True),
            comment="质量状态 1 通过、2 待复核、3 阻断、NULL 未记录或不能确认",
        ),
        Column("quality_findings", mysql.JSON(none_as_null=True), comment="质量问题"),
        Column(
            "evidence_context_id",
            mysql.BIGINT(),
            comment="旧简历证据的加密上下文编号；新记录为空并使用当前快照主键",
        ),
        Column(
            "has_result",
            mysql.TINYINT(unsigned=True),
            nullable=False,
            server_default=text("0"),
            comment="简历检查点或结果已保存 0 否、1 是；岗位结果由执行状态决定",
        ),
        *audit_columns(),
        Column(
            "parse_started_at",
            mysql.DATETIME(fsp=3),
            comment="简历解析阶段开始时间，NULL 未执行或未采集",
        ),
        Column(
            "parse_finished_at",
            mysql.DATETIME(fsp=3),
            comment="简历解析阶段结束时间，含失败结束",
        ),
        Column(
            "mapping_started_at",
            mysql.DATETIME(fsp=3),
            comment="简历映射阶段开始时间，NULL 未执行或未采集",
        ),
        Column(
            "mapping_finished_at",
            mysql.DATETIME(fsp=3),
            comment="简历映射阶段结束时间，含失败结束",
        ),
        Column(
            "parse_token_usage",
            mysql.JSON(none_as_null=True),
            comment="简历解析阶段输入、输出和总 Token，0 无消耗，null 未知",
        ),
        Column(
            "mapping_token_usage",
            mysql.JSON(none_as_null=True),
            comment="简历映射阶段输入、输出和总 Token，含映射修复，0 无消耗，null 未知",
        ),
        ForeignKeyConstraint(
            ["batch_type", "parse_task_id"],
            ["parse_task.batch_type", "parse_task.id"],
            name="fk_parse_snapshot_batch",
        ),
        **MYSQL_TABLE_OPTIONS,
        comment="简历与岗位共用的解析快照、结果和执行详情",
    )
    Index(
        "uk_parse_snapshot_attempt",
        t.c.batch_type,
        t.c[instance_key],
        t.c.input_id,
        t.c.attempt_no,
        unique=True,
    )
    Index(
        "idx_parse_snapshot_task",
        t.c.batch_type,
        t.c.parse_task_id,
        t.c.is_deleted,
        t.c.input_id,
        t.c.attempt_no,
    )
    Index(
        "idx_parse_snapshot_pick",
        t.c.batch_type,
        t.c.status,
        t.c.is_deleted,
        t.c.lease_expire_at,
        t.c.id,
    )
    Index(
        "idx_parse_snapshot_input_version",
        t.c.batch_type,
        t.c[instance_key],
        t.c.source_version,
        t.c.attempt_no,
    )
    Index(
        "idx_parse_snapshot_input",
        t.c.batch_type,
        t.c.input_id,
        t.c.is_deleted,
        t.c.attempt_no,
    )
    return t


parse_snapshot = _snapshot_table(metadata)


def domain_snapshot(instance_key):
    """Use domain API names for the shared instance_id; rows are scoped at DAO boundaries."""
    md = MetaData()
    parse_task.to_metadata(md)
    return _snapshot_table(md, instance_key)
