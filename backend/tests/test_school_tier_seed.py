import os
import unittest
from pathlib import Path

from sqlalchemy import create_engine


@unittest.skipUnless(
    os.environ.get("RESUME_WORKFLOW_TEST_URL"), "Requires an isolated MySQL database"
)
class SchoolTierSeedTests(unittest.TestCase):
    def test_initial_school_seed_has_historical_tier_flags(self):
        seed = (
            Path(__file__).resolve().parents[2]
            / "docs/种子数据/08-院校名录_kb_school.sql"
        )
        sql = seed.read_text(encoding="utf-8")
        prefix = "INSERT INTO `kb_school`"
        start = sql.index(prefix)
        insert = sql[start : sql.index(";", start)].replace(
            prefix, "INSERT INTO `seed_school`", 1
        )
        start = sql.index("UPDATE kb_school SET qs_year")
        update = sql[start : sql.index(";", start)].replace(
            "kb_school", "seed_school", 1
        )
        engine = create_engine(os.environ["RESUME_WORKFLOW_TEST_URL"])
        self.addCleanup(engine.dispose)
        with engine.begin() as db:
            db.exec_driver_sql("CREATE TEMPORARY TABLE seed_school LIKE kb_school")
            db.exec_driver_sql(
                "INSERT INTO seed_school (school_code, school_name, country_code, qs_rank) "
                "VALUES ('OLD', '已有院校', 'CN', '10')"
            )
            db.exec_driver_sql(insert)
            db.exec_driver_sql(update)
            self.assertEqual(
                db.exec_driver_sql(
                    "SELECT COUNT(*) FROM seed_school WHERE qs_rank IS NOT NULL AND qs_year=2027"
                ).scalar_one(),
                51,
            )
            self.assertIsNone(
                db.exec_driver_sql(
                    "SELECT qs_year FROM seed_school WHERE school_code='OLD'"
                ).scalar_one()
            )
            counts = db.exec_driver_sql(
                "SELECT COUNT(IF(is_985 = 1, 1, NULL)), COUNT(IF(is_211 = 1, 1, NULL)) "
                "FROM seed_school"
            ).one()
            self.assertEqual(tuple(counts), (39, 115))
            rows = db.exec_driver_sql(
                "SELECT school_name, is_985, is_211 FROM seed_school "
                "WHERE school_code IN ('4131010248', '4132010290', '4111011413') "
                "OR school_name = '中国矿业大学徐海学院'"
            ).all()
            self.assertEqual(
                {name: (is_985, is_211) for name, is_985, is_211 in rows},
                {
                    "上海交通大学": (1, 1),
                    "中国矿业大学": (None, 1),
                    "中国矿业大学（北京）": (None, 1),
                    "中国矿业大学徐海学院": (None, None),
                },
            )
