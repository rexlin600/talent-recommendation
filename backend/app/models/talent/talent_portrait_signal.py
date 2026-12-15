from sqlalchemy import Column, Index, Table, UniqueConstraint
from sqlalchemy.dialects import mysql

from app.models.table_columns import MYSQL_TABLE_OPTIONS, audit_columns, primary_id

from ._metadata import metadata

talent_portrait_signal = Table(
    "talent_portrait_signal",
    metadata,
    primary_id(),
    Column("profile_id", mysql.BIGINT(), nullable=False, comment="所属人才画像 ID"),
    Column(
        "profile_version",
        mysql.INTEGER(unsigned=True),
        nullable=False,
        comment="该记录绑定的人才画像版本",
    ),
    Column(
        "facet_code",
        mysql.VARCHAR(48, charset="ascii", collation="ascii_bin"),
        comment="对应的画像字段编码",
    ),
    Column(
        "facet_version",
        mysql.INTEGER(unsigned=True),
        comment="生成或匹配时使用的字段字典版本",
    ),
    Column(
        "lexicon_version",
        mysql.INTEGER(unsigned=True),
        comment="生成或匹配时使用的知识词库版本",
    ),
    Column(
        "signal_key",
        mysql.BINARY(32),
        nullable=False,
        comment="版本内唯一的画像信号摘要键",
    ),
    Column(
        "signal_type",
        mysql.VARCHAR(32, charset="ascii", collation="ascii_bin"),
        nullable=False,
        comment="信号类型：occupational_relation 职业事实关系、industry_duration 行业累计经历、credential_validity 证照有效性、recall_label 召回标签、facet_fact 字段事实、facet_coverage 字段覆盖度、match_input 发布的匹配输入",
    ),
    Column(
        "scope_type",
        mysql.VARCHAR(16, charset="ascii", collation="ascii_bin"),
        nullable=False,
        comment="作用范围：talent 人才整体、experience 任职或项目经历、education 教育经历、intent 求职意向、credential 证照或资质",
    ),
    Column(
        "scope_key",
        mysql.VARCHAR(192, collation="utf8mb4_bin"),
        nullable=False,
        comment="所属经历、意向或整个人才的范围标识",
    ),
    Column(
        "catalog_type",
        mysql.VARCHAR(32, charset="ascii", collation="ascii_bin"),
        comment="关联词库类型：school 院校、major 专业、company 企业、industry 行业、position 职位、function 职能、skill 技能、language 语言、region 地区、certificate 证书、experience 经历标签、NULL 不关联词库",
    ),
    Column(
        "concept_code",
        mysql.VARCHAR(64, collation="utf8mb4_bin"),
        comment="引用的标准知识词条编码",
    ),
    Column(
        "relation_type",
        mysql.VARCHAR(40, charset="ascii", collation="ascii_bin"),
        nullable=False,
        comment="关系编码按信号类型解释：facet_value 字段值、coverage 覆盖度、published_match_input 匹配输入、source_label 来源标签、disclosed_credential 披露的证照、possible_context 可能的场景；职业关系包括 work_industry 任职行业、direct_business 本人业务、employer_industry 雇主行业、customer_industry 客户行业、project_context 项目场景、stated_role 所述岗位、owned_role 主责岗位、assisted_role 协助角色、practiced_skill 实际应用技能、team_environment 团队环境、self_reported_skill 自述技能",
    ),
    Column(
        "value_code",
        mysql.VARCHAR(64, collation="utf8mb4_bin"),
        comment="结构化事实的枚举值或编码",
    ),
    Column("value_num", mysql.DECIMAL(10, 2), comment="结构化事实的数值"),
    Column(
        "unit",
        mysql.VARCHAR(16, charset="ascii", collation="ascii_bin"),
        comment="人才画像信号数值的单位",
    ),
    Column(
        "details_json",
        mysql.JSON(none_as_null=True),
        comment="信号的结构化详情与派生依据",
    ),
    Column(
        "method",
        mysql.VARCHAR(16, charset="ascii", collation="ascii_bin"),
        nullable=False,
        comment="信号产出方式：DIRECT 直接取值、RULE 规则推导、LLM 模型提取、RULE_LLM 规则与模型结合",
    ),
    Column(
        "producer_key",
        mysql.VARCHAR(64, charset="ascii", collation="ascii_bin"),
        nullable=False,
        comment="产出该记录的规则、生成器或处理模块标识",
    ),
    Column(
        "publish_status",
        mysql.VARCHAR(16, charset="ascii", collation="ascii_bin"),
        nullable=False,
        comment="信号发布状态 published 已发布、context 上下文",
    ),
    Column("relevance", mysql.DECIMAL(4, 3), comment="信号与所属经历或职能的相关度"),
    Column("confidence", mysql.DECIMAL(4, 3), comment="信号判断的可信度"),
    *audit_columns(),
    UniqueConstraint(
        "profile_id", "profile_version", "signal_key", name="uk_profile_signal_key"
    ),
    comment="画像发布版本的职业信号与计算结果",
    **MYSQL_TABLE_OPTIONS,
)
Index(
    "idx_profile_signal_owner",
    talent_portrait_signal.c.profile_id,
    talent_portrait_signal.c.profile_version,
    talent_portrait_signal.c.signal_type,
    talent_portrait_signal.c.id,
)
Index(
    "idx_profile_signal_recall",
    talent_portrait_signal.c.catalog_type,
    talent_portrait_signal.c.concept_code,
    talent_portrait_signal.c.relation_type,
    talent_portrait_signal.c.publish_status,
    talent_portrait_signal.c.profile_id,
    talent_portrait_signal.c.profile_version,
)
Index(
    "idx_profile_signal_facet",
    talent_portrait_signal.c.facet_code,
    talent_portrait_signal.c.catalog_type,
    talent_portrait_signal.c.concept_code,
    talent_portrait_signal.c.publish_status,
    talent_portrait_signal.c.profile_id,
    talent_portrait_signal.c.profile_version,
)
