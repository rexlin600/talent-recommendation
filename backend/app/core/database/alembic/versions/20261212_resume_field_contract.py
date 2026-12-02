"""Normalize résumé fields, retain source text, and enforce storage defaults."""

from datetime import date

from alembic import op
from sqlalchemy import (
    DDL,
    JSON,
    Column,
    MetaData,
    String,
    Table,
    column,
    func,
    inspect,
    select,
    table,
    text,
)
from sqlalchemy.dialects import mysql

revision = "20261212_resume_field_contract"
down_revision = "20261211_resume_work_and_city"
branch_labels = None
depends_on = None

# GB/T 3304-1991; see appendix A of https://zfsg.gd.gov.cn/attachment/0/527/527670/4228806.pdf#page=81.
_ETHNICITIES = (
    ("HA", "汉族"),
    ("MG", "蒙古族"),
    ("HU", "回族"),
    ("ZA", "藏族"),
    ("UG", "维吾尔族"),
    ("MH", "苗族"),
    ("YI", "彝族"),
    ("ZH", "壮族"),
    ("BY", "布依族"),
    ("CS", "朝鲜族"),
    ("MA", "满族"),
    ("DO", "侗族"),
    ("YA", "瑶族"),
    ("BA", "白族"),
    ("TJ", "土家族"),
    ("HN", "哈尼族"),
    ("KZ", "哈萨克族"),
    ("DA", "傣族"),
    ("LI", "黎族"),
    ("LS", "傈僳族"),
    ("VA", "佤族"),
    ("SH", "畲族"),
    ("GS", "高山族"),
    ("LH", "拉祜族"),
    ("SU", "水族"),
    ("DX", "东乡族"),
    ("NX", "纳西族"),
    ("JP", "景颇族"),
    ("KG", "柯尔克孜族"),
    ("TU", "土族"),
    ("DU", "达斡尔族"),
    ("ML", "仫佬族"),
    ("QI", "羌族"),
    ("BL", "布朗族"),
    ("SL", "撒拉族"),
    ("MN", "毛南族"),
    ("GL", "仡佬族"),
    ("XB", "锡伯族"),
    ("AC", "阿昌族"),
    ("PM", "普米族"),
    ("TA", "塔吉克族"),
    ("NU", "怒族"),
    ("UZ", "乌孜别克族"),
    ("RS", "俄罗斯族"),
    ("EW", "鄂温克族"),
    ("DE", "德昂族"),
    ("BN", "保安族"),
    ("YG", "裕固族"),
    ("GI", "京族"),
    ("TT", "塔塔尔族"),
    ("DR", "独龙族"),
    ("OR", "鄂伦春族"),
    ("HZ", "赫哲族"),
    ("MB", "门巴族"),
    ("LB", "珞巴族"),
    ("JN", "基诺族"),
)

_CREATE_ETHNICITY = DDL(
    """CREATE TABLE IF NOT EXISTS kb_ethnicity (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  ethnicity_code CHAR(2) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '民族代码',
  ethnicity_name VARCHAR(192) NOT NULL COMMENT '民族标准名称',
  aliases JSON NULL COMMENT '别名',
  origin TINYINT UNSIGNED NOT NULL DEFAULT 4 COMMENT '词条来源 1 公开标准、2 模型生成、3 数据抽取、4 人工',
  state TINYINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '状态 1 启用、2 停用',
  created_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '创建人',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_by VARCHAR(64) NOT NULL DEFAULT '9527' COMMENT '更新人',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  is_deleted BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '删除标记 0 未删除、正整数 已删除',
  PRIMARY KEY (id),
  UNIQUE KEY uk_kb_ethnicity_code (ethnicity_code),
  UNIQUE KEY uk_kb_ethnicity_name (ethnicity_name, is_deleted),
  CONSTRAINT ck_kb_ethnicity_code_format CHECK (REGEXP_LIKE(ethnicity_code, '^[A-Z]{2}$', 'c'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='民族知识库'"""
)

_FLAGS = (
    ("resume_basic", "gender_code", 3, "性别 1 男、2 女、3 未知", "1, 2, 3"),
    (
        "resume_education",
        "is_ongoing",
        2,
        "就读状态 0 已结束、1 至今、2 未知",
        "0, 1, 2",
    ),
    ("resume_education", "is_full_time", 2, "是否全日制 0 否、1 是、2 未知", "0, 1, 2"),
)


def _seed_ethnicities(connection):
    op.execute(_CREATE_ETHNICITY)
    catalog = table(
        "kb_ethnicity",
        column("ethnicity_code", String),
        column("ethnicity_name", String),
        column("aliases", JSON),
        column("origin"),
    )
    existing = connection.execute(
        select(catalog.c.ethnicity_code, catalog.c.ethnicity_name)
    ).all()
    codes = {code for code, _ in existing}
    names = {name for _, name in existing}
    rows = [
        {
            "ethnicity_code": code,
            "ethnicity_name": name,
            "aliases": [name.removesuffix("族"), code.lower()],
            "origin": 1,
        }
        for code, name in _ETHNICITIES
        if code not in codes and name not in names
    ]
    if rows:
        connection.execute(catalog.insert(), rows)


def _batches(connection, statement, id_column):
    last_id = 0
    while (
        rows := connection.execute(
            statement.where(id_column > last_id).order_by(id_column).limit(500)
        )
        .mappings()
        .all()
    ):
        yield from rows
        last_id = rows[-1]["id"]


def _normalize_existing(connection):
    from app.common.util.resume_profile_util import derive_resume_work_duration
    from app.schemas.resume.profile import Basic, Intent, ResumeProfile, Work
    from app.services.resume.dictionary import normalize_resume_demographic_locations

    metadata = MetaData()
    basic = Table("resume_basic", metadata, autoload_with=connection)
    work = Table("resume_work_experience", metadata, autoload_with=connection)
    intent = Table("resume_intent", metadata, autoload_with=connection)
    today = connection.scalar(select(func.current_date()))
    first_work_date = (
        select(func.min(work.c.start_date))
        .where(
            work.c.resume_id == basic.c.resume_id,
            work.c.is_deleted == 0,
            basic.c.is_deleted == 0,
            work.c.start_date.between(date(1900, 1, 1), today),
        )
        .correlate(basic)
        .scalar_subquery()
    )
    basic_fields = (
        "ethnicity",
        "ethnicity_raw",
        "current_location",
        "current_location_raw",
        "current_city_code",
    )
    for row in _batches(
        connection, select(basic, first_work_date.label("first_work_date")), basic.c.id
    ):
        first = row["first_work_date"]
        year = row["work_start_year"]
        year = year if year is not None and 1900 <= year <= today.year else None
        month = row["work_start_month"] if year is not None else None
        inferred = row["work_start_year_inferred"]
        archived = row["is_deleted"] != 0
        profile = ResumeProfile(
            basic=Basic(
                **{key: row[key] for key in basic_fields if key != "current_city_code"},
                work_start_year=year,
                work_start_month=month,
                work_start_year_inferred=bool(inferred) and not archived,
            ),
            work=[Work(start_date=first, start_precision=3)] if first else [],
        )
        values = normalize_resume_demographic_locations(connection, profile).basic
        dates = derive_resume_work_duration(profile, today).basic
        connection.execute(
            basic.update()
            .where(basic.c.id == row["id"])
            .values(
                **{key: getattr(values, key) for key in basic_fields},
                work_start_year=dates.work_start_year,
                work_start_month=dates.work_start_month,
                work_start_year_inferred=inferred
                if archived
                else dates.work_start_year_inferred,
                updated_at=basic.c.updated_at,
            )
        )
    city_fields = ("expected_city", "expected_city_raw", "expected_city_code")
    for row in _batches(connection, select(intent), intent.c.id):
        source = ResumeProfile(
            intents=[
                Intent(
                    expected_city=row["expected_city"],
                    expected_city_raw=row["expected_city_raw"],
                )
            ]
        )
        city = normalize_resume_demographic_locations(connection, source).intents[0]
        connection.execute(
            intent.update()
            .where(intent.c.id == row["id"])
            .values(
                **{key: getattr(city, key) for key in city_fields},
                updated_at=intent.c.updated_at,
            )
        )


def upgrade() -> None:
    connection = op.get_bind()
    _seed_ethnicities(connection)
    additions = (
        (
            "resume_basic",
            Column(
                "work_start_month", mysql.TINYINT(unsigned=True), comment="首次工作月份"
            ),
        ),
        (
            "resume_basic",
            Column("ethnicity_raw", mysql.VARCHAR(64), comment="民族原文"),
        ),
        (
            "resume_basic",
            Column(
                "current_location_raw", mysql.VARCHAR(128), comment="当前所在地原文"
            ),
        ),
        (
            "resume_intent",
            Column("expected_city_raw", mysql.VARCHAR(128), comment="期望城市原文"),
        ),
    )
    for table_name, field in additions:
        if field.name not in {
            item["name"] for item in inspect(connection).get_columns(table_name)
        }:
            op.add_column(table_name, field)
    op.execute(
        text(
            """UPDATE resume SET
          platform_code = CASE
            WHEN channel_code = 100 OR ingest_method = 1 THEN 500
            WHEN platform_code IS NOT NULL THEN platform_code
            WHEN channel_code BETWEEN 201 AND 208 OR channel_code BETWEEN 300 AND 305 THEN channel_code
            WHEN channel_code = 401 THEN 201 WHEN channel_code = 402 THEN 203
            WHEN channel_code = 403 THEN 202 ELSE 500 END,
          fetched_at = CASE WHEN channel_code = 100 OR ingest_method = 1
            THEN created_at ELSE COALESCE(fetched_at, created_at) END,
          updated_at = updated_at
        WHERE platform_code IS NULL OR fetched_at IS NULL OR channel_code = 100 OR ingest_method = 1"""
        )
    )
    _normalize_existing(connection)
    for table_name, field, default, comment, allowed in _FLAGS:
        op.execute(
            text(
                f"UPDATE {table_name} SET {field} = {default}, updated_at = updated_at "
                f"WHERE {field} IS NULL OR {field} NOT IN ({allowed})"
            )
        )
        op.alter_column(
            table_name,
            field,
            existing_type=mysql.TINYINT(unsigned=True),
            nullable=False,
            server_default=text(str(default)),
            comment=comment,
        )
        check = f"ck_{table_name}_{field}"
        if check not in {
            item["name"]
            for item in inspect(connection).get_check_constraints(table_name)
        }:
            op.create_check_constraint(check, table_name, f"{field} IN ({allowed})")
    op.alter_column(
        "resume",
        "platform_code",
        existing_type=mysql.SMALLINT(unsigned=True),
        nullable=False,
        server_default=text("500"),
        comment="来源平台代码 500 其他（含手动导入）",
    )
    op.alter_column(
        "resume",
        "fetched_at",
        existing_type=mysql.DATETIME(fsp=3),
        nullable=False,
        comment="从渠道取得内容的时间 手动导入取登记时间 UTC+08:00",
    )


def downgrade() -> None:
    op.alter_column(
        "resume", "fetched_at", existing_type=mysql.DATETIME(fsp=3), nullable=True
    )
    op.alter_column(
        "resume",
        "platform_code",
        existing_type=mysql.SMALLINT(unsigned=True),
        nullable=True,
        server_default=None,
    )
    for table_name, field, default, _, _ in _FLAGS:
        op.drop_constraint(f"ck_{table_name}_{field}", table_name, type_="check")
        op.alter_column(
            table_name,
            field,
            existing_type=mysql.TINYINT(unsigned=True),
            nullable=True,
            server_default=None,
        )
        if default == 2:
            op.execute(
                text(
                    f"UPDATE {table_name} SET {field} = NULL, updated_at = updated_at WHERE {field} = 2"
                )
            )
    for table_name, field in (
        ("resume_intent", "expected_city"),
        ("resume_basic", "current_location"),
        ("resume_basic", "ethnicity"),
    ):
        op.execute(
            text(
                f"UPDATE {table_name} SET {field} = COALESCE({field}_raw, {field}), updated_at = updated_at"
            )
        )
        op.drop_column(table_name, f"{field}_raw")
    op.drop_column("resume_basic", "work_start_month")
