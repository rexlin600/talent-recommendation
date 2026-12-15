import unittest
from unittest.mock import patch

from sqlalchemy import create_engine

from app.schemas.talent.directory import TalentDirectorySearch
from app.services.talent.directory import get_talent, get_talent_resumes, list_talents
from app.services.talent.profile.display import item_fields


class TalentDirectoryFieldsTests(unittest.TestCase):
    def setUp(self):
        self.engine = create_engine("sqlite+pysqlite:///:memory:")
        self.addCleanup(self.engine.dispose)
        self.enterContext(
            patch("app.services.talent.directory.published_previews", return_value={})
        )
        self.connection = self.enterContext(self.engine.connect())
        for statement in (
            """CREATE TABLE talent (
                id INTEGER PRIMARY KEY, resume_primary_id INTEGER, tenant_id INTEGER DEFAULT 0,
                state INTEGER DEFAULT 1, retention_until DATE, is_deleted INTEGER DEFAULT 0,
                job_search_status INTEGER DEFAULT 0, version INTEGER DEFAULT 1,
                job_search_status_source INTEGER, job_search_status_at DATETIME,
                do_not_contact INTEGER NOT NULL DEFAULT 0,
                updated_at DATETIME, created_at DATETIME, last_active_at DATETIME
            )""",
            """CREATE TABLE talent_contact_preference (
                talent_id INTEGER PRIMARY KEY, consent_status INTEGER, consent_at DATETIME
            )""",
            """CREATE TABLE talent_portrait (
                id INTEGER PRIMARY KEY, talent_id INTEGER, state INTEGER, profile_version INTEGER,
                facet_version INTEGER, published_resume_id INTEGER, published_resume_revision INTEGER,
                total_work_months INTEGER, is_deleted INTEGER DEFAULT 0
            )""",
            """CREATE TABLE talent_portrait_signal (
                id INTEGER PRIMARY KEY, profile_id INTEGER, profile_version INTEGER,
                facet_version INTEGER, scope_type TEXT, scope_key TEXT, facet_code TEXT,
                signal_type TEXT, publish_status TEXT, value_num INTEGER, value_code TEXT,
                details_json JSON, is_deleted INTEGER DEFAULT 0
            )""",
            """CREATE TABLE talent_resume (
                id INTEGER PRIMARY KEY, talent_id INTEGER, resume_id INTEGER, is_deleted INTEGER DEFAULT 0
            )""",
            """CREATE TABLE resume (
                id INTEGER PRIMARY KEY, status INTEGER DEFAULT 3,
                is_deleted INTEGER DEFAULT 0, file_name TEXT, file_id TEXT,
                file_extension TEXT, size_bytes INTEGER, sha256 TEXT NOT NULL DEFAULT (hex(zeroblob(32))),
                channel_code INTEGER DEFAULT 100,
                ingest_method INTEGER DEFAULT 1, updated_by TEXT DEFAULT 'operator',
                updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
            )""",
            """CREATE TABLE resume_archive_state (
                resume_id INTEGER PRIMARY KEY, portrait_knowledge_snapshot JSON,
                confirmed_at DATETIME DEFAULT CURRENT_TIMESTAMP, revision INTEGER DEFAULT 1
            )""",
            """CREATE TABLE resume_basic (
                resume_id INTEGER, name TEXT, gender_code INTEGER, birth_year INTEGER,
                birth_month INTEGER, work_start_year INTEGER, current_city_code TEXT,
                is_deleted INTEGER DEFAULT 0, current_location TEXT, current_location_raw TEXT
            )""",
            """CREATE TABLE resume_education (
                id INTEGER PRIMARY KEY, resume_id INTEGER, sort_no INTEGER DEFAULT 0,
                school_name TEXT, degree_name TEXT, education_level INTEGER,
                start_date DATE, end_date DATE, is_ongoing INTEGER, is_deleted INTEGER DEFAULT 0
            )""",
            """CREATE TABLE resume_work_experience (
                id INTEGER PRIMARY KEY, resume_id INTEGER, sort_no INTEGER DEFAULT 0,
                company_name TEXT, position_title TEXT, industry_name TEXT, is_ongoing INTEGER,
                start_date DATE, start_precision INTEGER, end_date DATE, end_precision INTEGER,
                is_deleted INTEGER DEFAULT 0
            )""",
            """CREATE TABLE resume_intent (
                id INTEGER PRIMARY KEY, resume_id INTEGER, sort_no INTEGER,
                is_primary INTEGER, expected_title TEXT, expected_city TEXT,
                expected_city_code TEXT, expected_city_raw TEXT, expected_position_concept_code TEXT,
                salary_text TEXT, salary_min INTEGER, salary_max INTEGER, salary_currency TEXT,
                salary_period INTEGER, notice_period_days INTEGER, is_deleted INTEGER DEFAULT 0
            )""",
            """CREATE TABLE kb_region (
                region_code TEXT, region_name TEXT, parent_code TEXT,
                level_no INTEGER, state INTEGER DEFAULT 1, is_deleted INTEGER DEFAULT 0
            )""",
            """INSERT INTO kb_region (region_code, region_name, parent_code, level_no) VALUES
                ('110000', '北京市', NULL, 1), ('110105', '朝阳区', '110000', 3),
                ('440000', '广东省', NULL, 1), ('440300', '深圳市', '440000', 2),
                ('440305', '南山区', '440300', 3), ('429001', '未识别区', '429000', 3)""",
        ):
            self.connection.exec_driver_sql(statement)
        self.connection.commit()

    def seed_directory(self):
        self.connection.exec_driver_sql("""INSERT INTO talent (id, resume_primary_id, state) VALUES
            (10, 10, 1), (20, 20, 1), (30, 30, 1), (40, 40, 2), (50, 50, 1), (60, 10, 1)""")
        self.connection.exec_driver_sql("""INSERT INTO resume (id) VALUES
            (10), (20), (30), (40), (50), (70)""")
        self.connection.exec_driver_sql(
            "INSERT INTO resume_archive_state (resume_id) SELECT id FROM resume"
        )
        self.connection.exec_driver_sql("""INSERT INTO talent_resume (talent_id, resume_id) VALUES
            (10, 10), (20, 20), (30, 30), (40, 40), (50, 50), (10, 70)""")
        self.connection.exec_driver_sql("""INSERT INTO resume_basic
            (resume_id, name, current_city_code, is_deleted) VALUES
            (10, '原候选人', '440305', 0), (20, '另一候选人', '110105', 0),
            (30, '深圳市人才', '440300', 0), (40, '归档人才', '440000', 0),
            (50, '未识别区人才', '429001', 0), (50, '已删除姓名', '110105', 1),
            (70, '次简历姓名', '110105', 0)""")
        self.connection.exec_driver_sql("""INSERT INTO resume_intent (
            id, resume_id, sort_no, is_primary, expected_title, expected_city,
            expected_city_code, expected_city_raw, salary_text, notice_period_days, is_deleted
        ) VALUES
            (1, 10, 0, 1, '', NULL, NULL, NULL, NULL, NULL, 0),
            (2, 10, 1, 0, '销售助理', '朝阳区', '110105', NULL, '8千-1.5万/月', 0, 0),
            (3, 10, 1, 0, '同序号后项', '南山区', '440305', NULL, NULL, NULL, 0),
            (4, 10, 2, 0, '另一项', '深圳市', '440300', NULL, NULL, NULL, 0),
            (5, 20, 0, 0, '第一项', NULL, NULL, NULL, NULL, NULL, 0),
            (6, 20, 1, 1, '已删除', NULL, NULL, NULL, NULL, NULL, 1),
            (7, 20, 2, 1, '主意向', NULL, NULL, '异地', NULL, NULL, 0)""")
        self.connection.exec_driver_sql("""INSERT INTO resume_education
            (resume_id, school_name, degree_name, education_level, start_date, end_date, sort_no) VALUES
            (10, '专科院校', '专科', 2, '2015-09-01', '2018-06-01', 0),
            (10, '硕士院校', '硕士', 4, '2019-09-01', '2022-06-01', 1),
            (10, '第二硕士院校', '硕士', 4, '2019-09-01', '2021-06-01', 2),
            (70, '次简历院校', '博士', 5, '2025-01-01', NULL, 0)""")
        self.connection.exec_driver_sql("""INSERT INTO resume_work_experience
            (resume_id, company_name, position_title, industry_name, start_date, is_ongoing, sort_no) VALUES
            (10, '现-公司', '现-职位', '零售业', '2020-01-01', 1, 0),
            (10, '之前-公司', '之前-职位', '制造业', '2021-01-01', 0, 1),
            (70, '次简历公司', '次简历职位', '建筑业', '2022-01-01', 1, 0)""")
        self.connection.commit()

    def test_page_uses_primary_facts_and_one_ordered_intent_per_talent(self):
        self.seed_directory()
        page = list_talents(self.engine, TalentDirectorySearch())
        rows = {item.id: item for item in page.items}
        first = rows["10"]
        self.assertEqual(first.current_location, "广东省/深圳市/南山区")
        self.assertEqual(first.expected_title, "销售助理")
        self.assertEqual(first.expected_city, "北京市/朝阳区")
        self.assertEqual(first.salary_text, "8千-1.5万/月")
        self.assertEqual(first.notice_period_days, 0)
        self.assertEqual((first.school, first.degree), ("硕士院校", "硕士"))
        self.assertEqual((first.company, first.position), ("现-公司", "现-职位"))
        self.assertEqual(first.industries, ["零售业"])
        self.assertEqual(first.positions, ["现-职位"])
        self.assertEqual(first.profile_role_tags, [])
        self.assertEqual(rows["20"].current_location, "北京市/朝阳区")
        self.assertEqual(rows["20"].expected_title, "主意向")
        self.assertEqual(rows["20"].expected_city, "异地")
        self.assertEqual(rows["30"].current_location, "广东省/深圳市")
        self.assertEqual(rows["40"].current_location, "广东省")
        self.assertIsNone(rows["50"].current_location)
        self.assertIsNone(rows["60"].name)
        self.assertIsNone(rows["60"].primary_resume_id)

    def test_directory_filters_employer_attributes_from_legacy_industry_previews(self):
        self.seed_directory()
        with patch(
            "app.services.talent.directory.published_previews",
            return_value={
                10: {"industries": ["发债企业", "制造业", "高新技术企业"]},
                20: {"industries": ["发债企业", "高新技术企业"]},
            },
        ):
            page = list_talents(self.engine, TalentDirectorySearch())
        rows = {item.id: item for item in page.items}
        self.assertEqual(rows["10"].industries, ["制造业"])
        self.assertEqual(rows["20"].industries, [])

    def test_filters_and_counts_use_displayed_primary_rows_before_pagination(self):
        self.seed_directory()
        page = list_talents(
            self.engine,
            TalentDirectorySearch(city="广东省", state=1, pageNo=2, pageSize=1),
        )
        self.assertEqual([item.id for item in page.items], ["10"])
        self.assertEqual(page.total, 2)
        self.assertEqual(page.state_counts, {"1": 2, "2": 1, "3": 0, "4": 0})
        candidates = list_talents(
            self.engine,
            TalentDirectorySearch(
                expectedCity="北京市",
                school="硕士",
                company="现-公司",
                educationLevel=4,
            ),
        )
        self.assertEqual([item.id for item in candidates.items], ["10"])
        secondary = list_talents(self.engine, TalentDirectorySearch(q="次简历"))
        self.assertEqual(secondary.total, 0)

    def test_filters_read_only_the_current_facet_edition_and_scope(self):
        self.seed_directory()
        self.connection.exec_driver_sql("""INSERT INTO talent_portrait
            (id, talent_id, state, profile_version, facet_version, published_resume_id, published_resume_revision)
            VALUES (1, 10, 2, 4, 1, 10, 1)""")
        self.connection.exec_driver_sql("""INSERT INTO talent_portrait_signal
            (profile_id, profile_version, facet_version, scope_type, scope_key, facet_code,
             signal_type, publish_status, details_json) VALUES
            (1, 4, 1, 'talent', '10/resume_basic/10', 'BASIC.LOCATION',
             'facet_fact', 'published', '{"value":"发布城市"}'),
            (1, 3, 1, 'talent', '10/resume_basic/10', 'BASIC.LOCATION',
             'facet_fact', 'published', '{"value":"历史城市"}'),
            (1, 4, 1, 'intent', '10/resume_intent/2', 'INTENT.CITY',
             'facet_fact', 'published', '{"value":{"name":"发布意向"}}'),
            (1, 4, 1, 'intent', '10/resume_intent/3', 'INTENT.CITY',
             'facet_fact', 'published', '{"value":{"name":"次要意向"}}')""")
        self.connection.commit()
        page = list_talents(
            self.engine, TalentDirectorySearch(city="发布城市", expectedCity="发布意向")
        )
        self.assertEqual([item.id for item in page.items], ["10"])
        self.assertEqual(page.total, 1)
        self.assertEqual(
            list_talents(self.engine, TalentDirectorySearch(city="历史城市")).total, 0
        )
        self.assertEqual(
            list_talents(
                self.engine, TalentDirectorySearch(expectedCity="次要意向")
            ).total,
            0,
        )

    def test_latest_education_is_one_live_primary_record_even_without_degree(self):
        self.seed_directory()
        self.connection.exec_driver_sql("""INSERT INTO resume_education
            (resume_id, school_name, sort_no, start_date, end_date, is_ongoing, is_deleted) VALUES
            (10, '只知结束日期', 4, NULL, '2023-06-01', 0, 0),
            (10, '在读院校', 5, NULL, NULL, 1, 0),
            (10, '同序在读院校', 5, NULL, NULL, 1, 0),
            (10, '已删除院校', 0, '2026-09-01', NULL, 1, 1),
            (70, '其他简历在读院校', 0, '2026-09-01', NULL, 1, 0)""")
        self.connection.commit()
        detail = get_talent(self.engine, 10)
        page = list_talents(self.engine, TalentDirectorySearch(q="10"))
        for item in (detail, page.items[0]):
            self.assertEqual(
                (item.school, item.degree, item.education_level),
                ("在读院校", None, None),
            )
        self.connection.exec_driver_sql(
            "UPDATE resume_education SET is_deleted = id WHERE resume_id = 10 AND is_ongoing = 1"
        )
        self.connection.commit()
        detail = get_talent(self.engine, 10)
        self.assertEqual(
            (detail.school, detail.degree, detail.education_level),
            ("只知结束日期", None, None),
        )

    def test_published_location_uses_snapshot_without_live_substitution(self):
        self.seed_directory()
        self.connection.exec_driver_sql("""UPDATE resume_archive_state SET portrait_knowledge_snapshot =
            '{"knowledge":{"region_paths":{"440305":"已冻结的深圳/南山"},
              "position":{"ZW000001":{"label":"旧版职位","standard_code":"ZW000002"},
              "ZW000002":{"label":"标准职位"}}}}' WHERE resume_id = 10""")
        self.connection.exec_driver_sql("""UPDATE resume_archive_state SET portrait_knowledge_snapshot =
            '{"knowledge":{"region_paths":{}}}' WHERE resume_id = 20""")
        self.connection.exec_driver_sql("""UPDATE resume_basic SET current_location_raw = '北京朝阳'
            WHERE resume_id = 20""")
        self.connection.exec_driver_sql("""UPDATE resume_intent SET expected_position_concept_code =
            'ZW000001' WHERE id IN (2, 7)""")
        self.connection.commit()
        page = list_talents(self.engine, TalentDirectorySearch(city="已冻结的深圳"))
        self.assertEqual([item.id for item in page.items], ["10"])
        first, second = get_talent(self.engine, 10), get_talent(self.engine, 20)
        self.assertEqual(first.current_location, "已冻结的深圳/南山")
        self.assertEqual(second.current_location, "北京朝阳")
        self.assertEqual(first.expected_title, "标准职位")
        self.assertEqual(second.expected_title, "主意向")
        self.assertEqual(
            [
                (row.resume_id, row.is_primary)
                for row in get_talent_resumes(self.engine, 10)
            ],
            [
                ("10", True),
                ("70", False),
            ],
        )

    def test_portrait_intent_uses_resolved_city_for_display_only(self):
        item = {
            "kind": "intent",
            "facts": {"expected_city": "朝阳区", "expected_city_code": "110105"},
        }
        fields = item_fields(item, region_paths={"110105": "北京市/朝阳区"})
        self.assertEqual(
            next(field for field in fields if field["key"] == "expected_city")["value"],
            "北京市/朝阳区",
        )
        self.assertEqual(item["facts"]["expected_city"], "朝阳区")
