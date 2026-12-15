from sqlalchemy import Column, Index, text
from sqlalchemy.dialects import mysql

from ._metadata import _ascii, _table

job_portrait_requirement_term = _table(
    "job_portrait_requirement_term",
    Column(
        "requirement_id", mysql.BIGINT(), nullable=False, comment="关联的岗位条件 ID"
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
        "catalog",
        _ascii(32),
        comment="标准词库：school 院校、major 专业、company 企业、position 职位、industry 行业、function 职能、skill 技能、language 语言、certificate 证书资质、ethnicity 民族、region 地区、NULL 未绑定词库",
    ),
    Column(
        "concept_ref",
        mysql.VARCHAR(64, collation="utf8mb4_bin"),
        comment="被引用的标准词条编码或主键",
    ),
    Column(
        "concept_code",
        mysql.VARCHAR(64, collation="utf8mb4_bin"),
        comment="引用的标准知识词条编码",
    ),
    Column("certificate_id", mysql.BIGINT(), comment="关联的标准证书 ID"),
    Column(
        "min_value", mysql.DECIMAL(10, 2), comment="可接受的比较下限，单位由 unit 指定"
    ),
    Column(
        "max_value", mysql.DECIMAL(10, 2), comment="可接受的比较上限，单位由 unit 指定"
    ),
    Column(
        "max_soft",
        mysql.TINYINT(unsigned=True),
        nullable=False,
        server_default=text("0"),
        comment="工作年限上限可放宽：0 否、1 是（上限仅作提示）",
    ),
    Column(
        "recency_months",
        mysql.SMALLINT(unsigned=True),
        comment="近期实践须覆盖的回看月数",
    ),
    Column(
        "unit",
        _ascii(16),
        comment="比较单位：degree 学历等级、year 年、month 月；薪资采用币种/计薪周期（如 CNY/month），历史记录可仅保留币种；NULL 无单位或未说明",
    ),
    Column(
        "min_proficiency_code",
        mysql.TINYINT(unsigned=True),
        comment="最低熟练度：0 无门槛、1 了解、2 掌握、3 熟练、4 精通、5 专家、NULL 未设门槛",
    ),
    comment="岗位条件的比较子项、标准词条引用与比较值",
)
Index(
    "uk_job_requirement_term_order",
    job_portrait_requirement_term.c.requirement_id,
    job_portrait_requirement_term.c.sort_order,
    unique=True,
)
Index(
    "idx_job_requirement_term_concept",
    job_portrait_requirement_term.c.facet_code,
    job_portrait_requirement_term.c.catalog,
    job_portrait_requirement_term.c.concept_ref,
)
