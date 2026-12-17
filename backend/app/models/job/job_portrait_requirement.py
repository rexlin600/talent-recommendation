from sqlalchemy import Column, Index
from sqlalchemy.dialects import mysql

from ._metadata import _ascii, _table

job_portrait_requirement = _table(
    "job_portrait_requirement",
    Column("job_profile_id", mysql.BIGINT(), nullable=False, comment="所属岗位画像 ID"),
    Column(
        "portrait_token",
        _ascii(32),
        nullable=False,
        comment="条件发布时的岗位画像版本令牌",
    ),
    Column(
        "sort_order",
        mysql.SMALLINT(unsigned=True),
        nullable=False,
        comment="同一父记录下的稳定排序序号",
    ),
    Column("facet_code", _ascii(48), nullable=False, comment="对应的画像字段编码"),
    Column(
        "kind",
        _ascii(24),
        nullable=False,
        comment="条件类型：education 学历、education_mode 学习或招生方式、school_tier 院校属性、current_location 当前所在地、candidate_stage 候选人阶段、work_years 工作年限、major 专业、skill 技能、tool 工具、method 方法、language 语言、certificate 证书、industry 雇主行业、company 任职企业、business_domain 业务与产品、client_sector 客户行业、role 任职岗位、function 职能、responsibility_scope 责任范围、experience 任职经历、project 项目经历、achievement 个人成果、work_city 工作地点、work_mode 办公方式、work_schedule 排班、availability 到岗时间、employment_type 用工类型、salary 薪资、risk 风险说明、other 其他",
    ),
    Column(
        "label",
        mysql.VARCHAR(192),
        nullable=False,
        comment="岗位条件或子项的原始业务表述",
    ),
    Column(
        "tier",
        _ascii(16),
        nullable=False,
        comment="条件层级：hard 硬性、preferred 优先、tag 加分或标签",
    ),
    Column(
        "strength",
        _ascii(8),
        comment="条件强度：MUST 必须满足、SHOULD 优先满足、NULL 不标记强度（tag）",
    ),
    Column(
        "basis",
        _ascii(16),
        nullable=False,
        comment="条件来源依据：explicit 明确声明、inferred 推断",
    ),
    Column(
        "priority",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        comment="条件排序优先级：1 补充、2 常规、3 高",
    ),
    Column(
        "enabled",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        comment="当前记录启用标记：0 停用、1 启用",
    ),
    Column(
        "use_gate",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        comment="用于硬性资格核验：0 否、1 是",
    ),
    Column(
        "use_rank",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        comment="参与优先及加分排序：0 否、1 是",
    ),
    Column(
        "use_recall",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        comment="用于召回候选人：0 否、1 是",
    ),
    Column(
        "experience_group", _ascii(64), comment="要求在同一段经历中匹配的条件组标识"
    ),
    Column(
        "group_operator",
        _ascii(3),
        comment="条件组运算：all 全部满足、any 任一满足、NULL 非组合条件",
    ),
    Column(
        "same_experience",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        comment="子项必须在同一段经历成立：0 否、1 是",
    ),
    Column(
        "adjustment",
        mysql.JSON(none_as_null=True),
        comment="人工校准的变更前内容及操作审计",
    ),
    Column(
        "rule_spec",
        mysql.JSON(none_as_null=True),
        comment="带版本的条件用途、受控比较式、范围与证据要求",
    ),
    Column("legacy_table", _ascii(32), comment="迁移前条件所在的历史表名"),
    Column("legacy_id", mysql.BIGINT(), comment="迁移前条件的历史记录 ID"),
    comment="按岗位画像版本发布的岗位条件及启用用途",
)
Index(
    "uk_job_requirement_version_order",
    job_portrait_requirement.c.job_profile_id,
    job_portrait_requirement.c.portrait_token,
    job_portrait_requirement.c.sort_order,
    unique=True,
)
