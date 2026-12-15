from sqlalchemy import Column, Index
from sqlalchemy.dialects import mysql

from ._metadata import _job_id, _table

job_contact = _table(
    "job_contact",
    _job_id(),
    Column(
        "sort_order", mysql.SMALLINT(unsigned=True), nullable=False, comment="展示顺序"
    ),
    Column(
        "interview_round_no",
        mysql.SMALLINT(unsigned=True),
        comment="面试专属联系人对应本岗位轮次，空值为岗位共用",
    ),
    Column(
        "contact_type",
        mysql.TINYINT(unsigned=True),
        comment="联系人类型 1 客户负责人、2 面试联系人、3 招聘对接、NULL 未记录或不能确认",
    ),
    Column("name", mysql.VARCHAR(128), nullable=False, comment="联系人名称"),
    Column("department", mysql.VARCHAR(128), comment="部门"),
    Column("role_name", mysql.VARCHAR(128), comment="招聘角色"),
    Column("phone_ciphertext", mysql.VARCHAR(512), comment="电话密文"),
    Column("wechat_ciphertext", mysql.VARCHAR(512), comment="微信密文"),
    Column("email_ciphertext", mysql.VARCHAR(512), comment="邮箱密文"),
    Column("notes", mysql.VARCHAR(500), comment="联系说明"),
    comment="岗位招聘流程共用联系人",
)
Index("uk_job_contact_job", job_contact.c.job_id, job_contact.c.sort_order, unique=True)
