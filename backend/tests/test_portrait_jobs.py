import unittest

from app.dao.portrait_jobs import (
    list_job_options,
    lock_current_job,
    read_current_fact,
    read_job_requirements,
)
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from sqlalchemy import create_engine, text


class PortraitJobReadTests(unittest.TestCase):
    def setUp(self):
        engine = create_engine("sqlite://")
        self.addCleanup(engine.dispose)
        self.db = self.enterContext(engine.begin())
        for ddl in (
            """CREATE TABLE job (id INTEGER PRIMARY KEY, tenant_id INTEGER DEFAULT 0,
                facts_token INTEGER DEFAULT 2, parse_snapshot_id INTEGER DEFAULT 1,
                confirmed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, valid_until TIMESTAMP, is_deleted INTEGER DEFAULT 0)""",
            """CREATE TABLE job_basic (id INTEGER PRIMARY KEY, job_id INTEGER UNIQUE,
                title TEXT, title_concept_code TEXT, company_id INTEGER, company_name TEXT,
                work_mode INTEGER, employment_type INTEGER, expected_start_date DATE,
                industry_concept_code TEXT, is_deleted INTEGER DEFAULT 0)""",
            """CREATE TABLE job_work_address (id INTEGER PRIMARY KEY, job_id INTEGER UNIQUE,
                work_city TEXT, work_city_code TEXT, is_deleted INTEGER DEFAULT 0)""",
            """CREATE TABLE job_compensation (id INTEGER PRIMARY KEY, job_id INTEGER UNIQUE,
                salary_min NUMERIC, salary_max NUMERIC, salary_currency TEXT, salary_period INTEGER,
                is_deleted INTEGER DEFAULT 0)""",
            """CREATE TABLE job_recruiting (id INTEGER PRIMARY KEY, job_id INTEGER UNIQUE,
                status INTEGER DEFAULT 2, is_deleted INTEGER DEFAULT 0)""",
            """CREATE TABLE job_profile (id INTEGER PRIMARY KEY, job_id INTEGER UNIQUE,
                current_build_id INTEGER, is_deleted INTEGER DEFAULT 0)""",
            """CREATE TABLE job_portrait_build (id INTEGER PRIMARY KEY, job_profile_id INTEGER,
                facts_token INTEGER DEFAULT 2, base_build_id INTEGER,
                state INTEGER DEFAULT 3, is_deleted INTEGER DEFAULT 0)""",
            """CREATE TABLE job_portrait_condition (id INTEGER PRIMARY KEY, job_profile_id INTEGER,
                job_portrait_build_id INTEGER,
                sort_order INTEGER, tier TEXT, dimension TEXT, kind TEXT, label TEXT, concept_code TEXT,
                certificate_id INTEGER, min_value NUMERIC, max_value NUMERIC, unit TEXT, min_proficiency_code INTEGER,
                experience_group TEXT, basis TEXT, evidence JSON, priority INTEGER DEFAULT 2,
                enabled INTEGER DEFAULT 1, rule JSON, adjustment JSON, is_deleted INTEGER DEFAULT 0,
                updated_at DATETIME, updated_by TEXT, created_at DATETIME, created_by TEXT)""",
        ):
            self.db.exec_driver_sql(ddl)

    def insert(self, table_name, **fields):
        columns = ", ".join(fields)
        params = ", ".join(":" + key for key in fields)
        self.db.execute(
            text(f"INSERT INTO {table_name} ({columns}) VALUES ({params})"), fields
        )

    def position(
        self,
        identity,
        *,
        title=None,
        company_name=None,
        status=2,
        profile=None,
        portrait=None,
        **job_fields,
    ):
        self.insert("job", id=identity, **job_fields)
        self.insert(
            "job_basic", job_id=identity, title=title, company_name=company_name
        )
        self.insert("job_recruiting", job_id=identity, status=status)
        self.insert(
            "job_profile",
            id=identity * 10,
            job_id=identity,
            current_build_id=identity * 100,
            **(profile or {}),
        )
        self.insert(
            "job_portrait_build",
            id=identity * 100,
            job_profile_id=identity * 10,
            **(portrait or {}),
        )

    def test_options_require_owned_current_confirmed_facts_and_ready_portrait(self):
        self.position(1, title="招聘中", company_name="甲企业")
        self.position(2, tenant_id=3)
        self.position(3, status=1)
        self.position(4, status=3)
        self.position(5, status=4)
        self.position(6, status=5)
        self.position(7, is_deleted=1)
        self.position(8, parse_snapshot_id=None)
        self.position(9, confirmed_at=None)
        self.position(10, valid_until="2001-01-01")
        self.position(11, portrait={"state": 2})
        self.position(12, portrait={"is_deleted": 1})
        self.position(13, profile={"is_deleted": 1})
        self.position(14, portrait={"facts_token": 1})
        self.position(15)
        self.db.exec_driver_sql(
            "UPDATE job_recruiting SET is_deleted=1 WHERE job_id=15"
        )
        self.position(16)
        self.db.exec_driver_sql("DELETE FROM job_recruiting WHERE job_id=16")
        self.assertEqual(
            list_job_options(self.db),
            [
                {
                    "id": "1",
                    "title": "招聘中",
                    "company": "甲企业",
                },
            ],
        )
        for job_id, token in [(1, 1), (404, 2), *((i, 2) for i in range(2, 17))]:
            with (
                self.subTest(job_id=job_id),
                self.assertRaises(BusinessError) as caught,
            ):
                read_job_requirements(self.db, job_id, expected_token=token)
            self.assertEqual(caught.exception.code, ErrorCode.VERSION_CONFLICT)
        lock_current_job(self.db, 1, 2)
        for hidden in (4, 15, 16):
            with self.assertRaises(BusinessError):
                lock_current_job(self.db, hidden, 2)

    def test_condition_read_pins_same_fact_portrait_and_ignores_unpublished_rows(self):
        self.position(1)
        self.position(2)
        self.insert(
            "job_compensation", job_id=1, salary_min=8000, salary_currency="CNY"
        )
        self.insert(
            "job_work_address", job_id=1, work_city="深圳市", work_city_code="440300"
        )
        self.insert("job_portrait_build", id=101, job_profile_id=10)
        self.insert(
            "job_portrait_build",
            id=102,
            job_profile_id=10,
            state=1,
        )
        for identity, portrait, tier in (
            (1, 100, "hard"),
            (2, 101, "preferred"),
            (3, 102, "bonus"),
        ):
            self.insert(
                "job_portrait_condition",
                id=identity,
                job_profile_id=10,
                job_portrait_build_id=portrait,
                tier=tier,
                kind="skill",
                label=f"条件 {identity}",
                basis="explicit",
            )
        self.db.exec_driver_sql(
            "UPDATE job_profile SET current_build_id=101 WHERE id=10"
        )
        self.insert(
            "job_portrait_condition",
            id=4,
            job_profile_id=20,
            job_portrait_build_id=101,
            tier="bonus",
        )
        current, conditions = read_job_requirements(self.db, 1)
        self.assertEqual((current["portrait_id"], current["facts_token"]), (101, 2))
        self.assertEqual(current["salary_min"], 8000)
        self.assertEqual(current["salary_currency"], "CNY")
        self.assertEqual(
            (current["work_city"], current["work_city_code"]), ("深圳市", "440300")
        )
        self.assertIsNone(read_current_fact(self.db, 2, 2)["salary_min"])
        self.assertIsNone(read_current_fact(self.db, 2, 2)["work_city"])
        self.assertEqual([row["tier"] for row in conditions], ["preferred"])
        previous, conditions = read_job_requirements(
            self.db, 1, expected_token=2, portrait_id=100
        )
        self.assertEqual(previous["portrait_id"], 100)
        self.assertEqual([row["tier"] for row in conditions], ["hard"])
        for portrait_id in (102, 200):
            with self.assertRaises(BusinessError):
                read_job_requirements(self.db, 1, portrait_id=portrait_id)

    def test_search_escapes_like_patterns_and_filters_before_limit(self):
        for number in range(1, 58):
            self.position(
                number,
                title="工程%_/" if number == 1 else "工程岗",
                confirmed_at="2025-01-01",
                company_name="华南实业" if number == 2 else None,
            )
        self.assertEqual(
            [row["id"] for row in list_job_options(self.db, "  %_/  ")], ["1"]
        )
        self.assertEqual(
            [row["id"] for row in list_job_options(self.db, "南实")], ["2"]
        )
        self.assertEqual(
            [row["id"] for row in list_job_options(self.db, "工程")],
            [str(i) for i in range(57, 7, -1)],
        )
