import unittest

from app.dao.portrait_jobs import list_job_options, read_job_requirements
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
                current_profile_version INTEGER DEFAULT 2, status INTEGER DEFAULT 2, is_deleted INTEGER DEFAULT 0)""",
            """CREATE TABLE job_profile (id INTEGER PRIMARY KEY, job_id INTEGER,
                profile_version INTEGER DEFAULT 2, state INTEGER DEFAULT 2,
                title TEXT, title_concept_code TEXT, company_id INTEGER, company_name TEXT,
                work_city TEXT, work_city_code TEXT, salary_min NUMERIC, salary_max NUMERIC,
                salary_currency TEXT, salary_period INTEGER, education_level_min INTEGER,
                work_years_min NUMERIC, work_years_max NUMERIC, industry_concept_code TEXT,
                confirmed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, valid_until TIMESTAMP, is_deleted INTEGER DEFAULT 0)""",
            """CREATE TABLE job_requirement (id INTEGER PRIMARY KEY, job_profile_id INTEGER,
                requirement_type INTEGER, concept_code TEXT, certificate_id INTEGER, requirement_name TEXT,
                evidence_origin INTEGER, evidence_text TEXT, evidence_locator JSON, experience_group TEXT, is_must_have INTEGER,
                min_proficiency_code INTEGER, min_years NUMERIC, weight INTEGER, is_deleted INTEGER DEFAULT 0)""",
        ):
            self.db.exec_driver_sql(ddl)

    def insert(self, table_name, **fields):
        columns = ", ".join(fields)
        params = ", ".join(":" + key for key in fields)
        self.db.execute(
            text(f"INSERT INTO {table_name} ({columns}) VALUES ({params})"), fields
        )

    def test_recruiting_only_current_confirmed_revision_owned_by_the_job(self):
        self.insert("job", id=1)
        self.insert("job_profile", id=11, job_id=1, profile_version=1, title="旧版")
        self.insert(
            "job_profile", id=12, job_id=1, title="招聘中", company_name="甲企业"
        )
        for number, overrides in enumerate(
            (
                {"tenant_id": 3},
                {"status": 1},
                {"status": 3},
                {"status": 4},
                {"status": 5},
                {"is_deleted": 1},
                {"current_profile_version": None},
                {"current_profile_version": 7},
            ),
            start=2,
        ):
            self.insert("job", id=number, **overrides)
            self.insert("job_profile", id=number * 10, job_id=number)
        for number, overrides in enumerate(
            (
                {"state": 1},
                {"state": 3},
                {"is_deleted": 1},
                {"valid_until": "2001-01-01 00:00:00"},
            ),
            start=20,
        ):
            self.insert("job", id=number)
            self.insert("job_profile", id=number * 10, job_id=number, **overrides)
        self.insert("job", id=30)
        self.insert("job_profile", id=300, job_id=30)
        self.db.exec_driver_sql(
            "UPDATE job_profile SET valid_until=CURRENT_TIMESTAMP WHERE id=300"
        )
        self.assertEqual(
            list_job_options(self.db),
            [{"id": "1", "version": 2, "title": "招聘中", "company": "甲企业"}],
        )
        for job_id, version in [
            (1, 1),
            (1, 9),
            (404, 2),
            (30, 2),
            *((i, 2) for i in [*range(2, 10), *range(20, 24)]),
        ]:
            with (
                self.subTest(job_id=job_id, version=version),
                self.assertRaises(BusinessError) as caught,
            ):
                read_job_requirements(self.db, job_id, version)
            self.assertEqual(
                (caught.exception.code, caught.exception.status_code),
                (ErrorCode.VERSION_CONFLICT, 409),
            )

    def test_thresholds_sources_and_requirements_come_from_the_selected_revision(self):
        self.insert("job", id=1)
        self.insert("job_profile", id=11, job_id=1, profile_version=1)
        self.insert(
            "job_profile",
            id=12,
            job_id=1,
            title="工程",
            education_level_min=3,
            work_years_min=1.5,
            work_years_max=4,
            valid_until="2099-01-01",
        )
        self.insert("job", id=2)
        self.insert("job_profile", id=20, job_id=2)
        for rid, parent, origin, hard, deleted in (
            (1, 11, 1, 1, 0),
            (2, 12, 1, 1, 0),
            (3, 12, 2, 0, 0),
            (4, 12, 3, 1, 0),
            (5, 12, 2, 1, 0),
            (6, 12, 1, 1, 1),
        ):
            self.insert(
                "job_requirement",
                id=rid,
                job_profile_id=parent,
                evidence_origin=origin,
                is_must_have=hard,
                is_deleted=deleted,
                requirement_type=2,
                concept_code="TOOL001",
                requirement_name="Excel",
                min_years=2.5,
                min_proficiency_code=3,
                evidence_text="熟练使用",
                evidence_locator='{"page":1}',
                weight=2,
            )
        header, requirements = read_job_requirements(self.db, 1, 2)
        self.assertEqual(
            (
                header["id"],
                header["job_id"],
                header["profile_version"],
                header["title"],
            ),
            (12, 1, 2, "工程"),
        )
        self.assertEqual(
            (
                header["education_level_min"],
                header["work_years_min"],
                header["work_years_max"],
            ),
            (3, 1.5, 4),
        )
        self.assertEqual([r["id"] for r in requirements], [2, 3, 4, 5])
        self.assertEqual(
            [r["effective_must_have"] for r in requirements], [True, False, False, True]
        )
        self.assertEqual(
            (requirements[2]["is_must_have"], requirements[2]["evidence_origin"]),
            (1, 3),
        )
        self.assertEqual(
            (
                requirements[0]["min_years"],
                requirements[0]["min_proficiency_code"],
                requirements[0]["evidence_locator"],
            ),
            (2.5, 3, {"page": 1}),
        )
        self.assertEqual(read_job_requirements(self.db, 2, 2)[1], [])

    def test_search_escapes_like_patterns_filters_before_limit_and_has_stable_order(
        self,
    ):
        for number in range(1, 58):
            self.insert("job", id=number)
            self.insert(
                "job_profile",
                id=number,
                job_id=number,
                title="工程%_/" if number == 1 else "工程岗",
                company_name="华南实业" if number == 2 else None,
                confirmed_at="2025-01-01",
            )
        self.assertEqual([x["id"] for x in list_job_options(self.db, "  %_/  ")], ["1"])
        self.assertEqual([x["id"] for x in list_job_options(self.db, "南实")], ["2"])
        self.assertEqual(
            [x["id"] for x in list_job_options(self.db, "工程")],
            [str(i) for i in range(57, 7, -1)],
        )
        self.db.exec_driver_sql("UPDATE job_profile SET title=NULL WHERE id=57")
        self.assertEqual(
            list_job_options(self.db)[0],
            {"id": "57", "version": 2, "title": "岗位 #57", "company": None},
        )
