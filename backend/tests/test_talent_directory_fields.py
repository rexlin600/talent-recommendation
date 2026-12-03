import unittest

from sqlalchemy import create_engine

from app.services.talent.directory import _resume_directory_fields
from app.services.talent.profile_display import item_fields


class TalentDirectoryFieldsTests(unittest.TestCase):
    def setUp(self):
        engine = create_engine("sqlite+pysqlite:///:memory:")
        self.addCleanup(engine.dispose)
        self.connection = self.enterContext(engine.connect())
        for statement in (
            """CREATE TABLE resume_basic (
                resume_id INTEGER, current_city_code TEXT, is_deleted INTEGER DEFAULT 0
            )""",
            """CREATE TABLE resume_intent (
                id INTEGER PRIMARY KEY, resume_id INTEGER, sort_no INTEGER,
                is_primary INTEGER, expected_title TEXT, expected_city TEXT,
                expected_city_code TEXT, expected_city_raw TEXT, salary_text TEXT,
                salary_min INTEGER, salary_max INTEGER, salary_currency TEXT,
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

    def test_page_uses_resolved_regions_and_one_ordered_intent_per_resume(self):
        self.connection.exec_driver_sql("""INSERT INTO resume_basic VALUES
            (10, '440305', 0), (20, '110105', 0), (30, '440300', 0),
            (40, '440000', 0), (50, '429001', 0), (50, '110105', 1)""")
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
        enriched = _resume_directory_fields(
            self.connection,
            [
                {"primary_resume_id": resume_id}
                for resume_id in (10, 20, 30, 40, 50, None)
            ],
        )
        first = enriched[10]
        self.assertEqual(first["current_location"], "广东省/深圳市/南山区")
        self.assertEqual(first["expected_title"], "销售助理")
        self.assertEqual(first["expected_city"], "北京市/朝阳区")
        self.assertEqual(first["salary_text"], "8千-1.5万/月")
        self.assertEqual(first["notice_period_days"], 0)
        self.assertEqual(enriched[20]["current_location"], "北京市/朝阳区")
        self.assertEqual(enriched[20]["expected_title"], "主意向")
        self.assertEqual(enriched[20]["expected_city"], "异地")
        self.assertEqual(enriched[30], {"current_location": "广东省/深圳市"})
        self.assertEqual(enriched[40], {"current_location": "广东省"})
        self.assertEqual(enriched[50], {})
        self.assertNotIn(None, enriched)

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
