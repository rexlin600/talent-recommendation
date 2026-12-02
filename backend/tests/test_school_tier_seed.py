import os
import unittest
from pathlib import Path

from sqlalchemy import create_engine


@unittest.skipUnless(
    os.environ.get("RESUME_WORKFLOW_TEST_URL"), "Requires an isolated MySQL database"
)
class SchoolTierSeedTests(unittest.TestCase):
    def test_backfill_is_idempotent_and_matches_current_school_identity(self):
        seed = (
            Path(__file__).resolve().parents[2] / "docs/种子数据/14-院校985工程属性.sql"
        )
        sql = seed.read_text(encoding="utf-8")
        update = sql[sql.index("UPDATE kb_school") : sql.index("COMMIT;")].strip()
        engine = create_engine(os.environ["RESUME_WORKFLOW_TEST_URL"])
        self.addCleanup(engine.dispose)
        with engine.begin() as db:
            db.exec_driver_sql(
                "CREATE TEMPORARY TABLE kb_school (id INT PRIMARY KEY, school_code VARCHAR(64), "
                "school_name VARCHAR(64), state INT, is_deleted INT, country_code CHAR(2), is_985 INT)"
            )
            db.exec_driver_sql(
                """INSERT INTO kb_school VALUES
                (1, '4131010248','上海交通大学',1,0,'CN',NULL),
                (2, '4131010248','上海交通大学独立学院',1,0,'CN',NULL),
                (3, 'OTHER','上海交通大学',1,0,'CN',NULL),
                (4, '4131010248','上海交通大学',2,0,'CN',NULL),
                (5, '4131010248','上海交通大学',1,1,'CN',NULL),
                (6, '4131010248','上海交通大学',1,0,'CN',0),
                (7, '4131010248','上海交通大学',1,0,'US',NULL)"""
            )
            self.assertEqual(db.exec_driver_sql(update).rowcount, 1)
            self.assertEqual(db.exec_driver_sql(update).rowcount, 0)
            self.assertEqual(
                db.exec_driver_sql("SELECT is_985 FROM kb_school ORDER BY id")
                .scalars()
                .all(),
                [1, None, None, None, None, 0, None],
            )
