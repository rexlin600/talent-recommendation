from sqlalchemy import Column, Index, Table, text
from sqlalchemy.dialects import mysql

from app.common.enums.talent_enums import ProfileState
from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import metadata

talent_portrait = Table(
    "talent_portrait",
    metadata,
    primary_id(),
    Column("talent_id", mysql.BIGINT(), nullable=False, comment="人才 ID"),
    Column("published_resume_id", mysql.BIGINT(), comment="已发布画像采用的主简历 ID"),
    Column(
        "published_resume_revision",
        mysql.INTEGER(unsigned=True),
        comment="已发布画像采用的主简历修订号",
    ),
    Column(
        "profile_version",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        server_default=text("0"),
        comment="画像版本",
    ),
    Column("input_digest", mysql.BINARY(32), comment="画像输入摘要"),
    Column("generator_version", mysql.VARCHAR(64), comment="生成器版本"),
    Column(
        "facet_version", mysql.INTEGER(unsigned=True), comment="发布采用的 facet 版本"
    ),
    Column(
        "lexicon_version", mysql.INTEGER(unsigned=True), comment="发布采用的词库版本"
    ),
    Column(
        "state",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("1"),
        comment=ProfileState.__doc__,
    ),
    Column("generated_at", mysql.DATETIME(fsp=3), comment="最近成功生成时间"),
    Column(
        "failure_code",
        mysql.VARCHAR(64, charset="ascii", collation="ascii_bin"),
        comment="失败原因编码",
    ),
    Column("failure_reason", mysql.VARCHAR(500), comment="失败说明"),
    Column("summary_text", mysql.TEXT(), comment="画像摘要"),
    Column(
        "summary_method",
        mysql.VARCHAR(16, charset="ascii", collation="ascii_bin"),
        comment="摘要生成方式：RULE 规则生成、RULE_LLM 规则结合模型生成、NULL 尚无已发布摘要方式",
    ),
    Column(
        "seniority_level",
        mysql.TINYINT(unsigned=True),
        comment="资历层级 1 初级、2 中级、3 高级、4 专家、5 管理、NULL 未记录或不能确认",
    ),
    Column(
        "total_work_months",
        mysql.INTEGER(unsigned=True),
        comment="截至工作经历确认日的累计工作整月数，重叠任职区间去重",
    ),
    Column(
        "total_work_basis",
        mysql.VARCHAR(32, charset="ascii", collation="ascii_bin"),
        comment="累计工龄的计算依据：MERGED_PERIODS 合并任职区间、RESUME_ARCHIVE 采用简历档案工龄、NULL 依据不足",
    ),
    Column(
        "management_months",
        mysql.INTEGER(unsigned=True),
        comment="有依据的直接管理经历累计月数",
    ),
    Column("avg_tenure_months", mysql.DECIMAL(5, 1), comment="平均单段任职月数"),
    Column("job_change_count", mysql.SMALLINT(unsigned=True), comment="换工作次数"),
    Column("assessed_at", mysql.DATETIME(fsp=3), comment="画像评估时点，全部维度共用"),
    Column("next_recheck_on", mysql.DATE(), comment="下一次需要复查画像或索引的日期"),
    Column(
        "source_manifest",
        mysql.JSON(none_as_null=True),
        comment="发布采用的主简历、修订与补充采纳清单",
    ),
    Column(
        "build_meta",
        mysql.JSON(none_as_null=True),
        comment="画像构建任务及生成规则的版本信息",
    ),
    *audit_columns(),
    **MYSQL_TABLE_OPTIONS,
    comment="人才当前画像发布版与规则指标",
)
Index(
    "uk_talent_profile_talent",
    talent_portrait.c.talent_id,
    unique=True,
)
Index(
    "idx_talent_profile_state",
    talent_portrait.c.is_deleted,
    talent_portrait.c.state,
    talent_portrait.c.talent_id,
)
Index(
    "idx_talent_profile_filter",
    talent_portrait.c.is_deleted,
    talent_portrait.c.state,
    talent_portrait.c.total_work_months,
    talent_portrait.c.seniority_level,
)
