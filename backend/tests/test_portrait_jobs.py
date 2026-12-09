import json
import unittest
from decimal import Decimal
from unittest.mock import patch

from sqlalchemy import create_engine, select, text

from app.cli.backfill_job_requirements import _legacy_row
from app.dao.job_portrait import JobPortraitDAO
from app.dao.job_requirements import (
    insert_job_requirements,
    read_job_requirements_version,
)
from app.dao.portrait_jobs import (
    list_job_options,
    lock_current_job,
    read_current_fact,
    read_job_requirements,
)
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.models.job_portrait import PORTRAIT_CONDITION_TABLES, portrait_conditions
from app.services.job.portrait_rules import (
    condition_metadata,
    original_threshold,
    project_conditions,
)
from app.services.talent.job_fit import catalog_criteria
from app.services.talent.recommendation import _search_input


class PortraitRecallDimensionTests(unittest.TestCase):
    def test_legacy_and_current_keys_share_a_recall_dimension(self):
        terms, _, vector = _search_input(
            [
                {
                    "tier": "preferred",
                    "kind": "tool",
                    "dimension": "capability",
                    "label": "PLC",
                },
                {
                    "tier": "preferred",
                    "kind": "skill",
                    "dimension": "skill_method",
                    "label": "设备调试",
                },
                {
                    "tier": "preferred",
                    "kind": "major",
                    "dimension": "basic",
                    "label": "电气自动化",
                },
            ]
        )

        self.assertEqual(terms, ["PLC", "设备调试", "电气自动化"])
        self.assertEqual(vector, ["PLC", "电气自动化", "设备调试"])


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
                title TEXT, title_concept_code TEXT, company_name TEXT, status INTEGER DEFAULT 2,
                work_mode INTEGER, employment_type INTEGER, expected_start_date DATE,
                industry_concept_code TEXT, is_deleted INTEGER DEFAULT 0)""",
            """CREATE TABLE job_work_address (id INTEGER PRIMARY KEY, job_id INTEGER, sort_order INTEGER DEFAULT 1,
                work_city TEXT, city_code TEXT, province_code TEXT, is_deleted INTEGER DEFAULT 0)""",
            """CREATE TABLE job_compensation (id INTEGER PRIMARY KEY, job_id INTEGER UNIQUE,
                salary_min NUMERIC, salary_max NUMERIC, salary_currency TEXT, salary_period INTEGER,
                is_deleted INTEGER DEFAULT 0)""",
            """CREATE TABLE job_portrait (id INTEGER PRIMARY KEY, job_id INTEGER UNIQUE,
                facts_token INTEGER DEFAULT 2, change_token TEXT, facet_version INTEGER DEFAULT 1,
                lexicon_version INTEGER DEFAULT 1, published_producer_version TEXT, is_calibrated INTEGER DEFAULT 0,
                input_digest BLOB, model_version TEXT, producer_version TEXT, attempt_no INTEGER,
                locked_by TEXT, lease_expire_at TIMESTAMP, started_at TIMESTAMP, finished_at TIMESTAMP,
                failure_code TEXT, failure_reason TEXT, updated_at DATETIME, updated_by TEXT,
                created_at DATETIME, created_by TEXT,
                state INTEGER DEFAULT 3, is_deleted INTEGER DEFAULT 0)""",
            """CREATE TABLE job_portrait_requirement (id INTEGER PRIMARY KEY, job_profile_id INTEGER,
                portrait_token TEXT, sort_order INTEGER, facet_code TEXT, kind TEXT, label TEXT,
                tier TEXT, strength TEXT, basis TEXT, priority INTEGER, enabled INTEGER,
                use_gate INTEGER, use_rank INTEGER, use_recall INTEGER, experience_group TEXT,
                group_operator TEXT, same_experience INTEGER, adjustment JSON, legacy_table TEXT,
                legacy_id INTEGER, updated_at DATETIME, updated_by TEXT, created_at DATETIME,
                created_by TEXT, is_deleted INTEGER DEFAULT 0)""",
            """CREATE TABLE job_portrait_requirement_term (id INTEGER PRIMARY KEY, requirement_id INTEGER,
                sort_order INTEGER, facet_code TEXT, kind TEXT, label TEXT, catalog TEXT,
                concept_ref TEXT, concept_code TEXT, certificate_id INTEGER, min_value NUMERIC,
                max_value NUMERIC, max_soft INTEGER DEFAULT 0, recency_months INTEGER,
                unit TEXT, min_proficiency_code INTEGER, updated_at DATETIME,
                updated_by TEXT, created_at DATETIME, created_by TEXT, is_deleted INTEGER DEFAULT 0)""",
            """CREATE TABLE job_portrait_requirement_evidence (id INTEGER PRIMARY KEY, requirement_id INTEGER,
                sort_order INTEGER, source_table TEXT, source_id INTEGER, source_field TEXT, line_no INTEGER,
                quote TEXT, source_hash BLOB, updated_at DATETIME, updated_by TEXT, created_at DATETIME,
                created_by TEXT, is_deleted INTEGER DEFAULT 0)""",
            *(
                f"""CREATE TABLE {table.name} (id INTEGER PRIMARY KEY, job_profile_id INTEGER,
                sort_order INTEGER, tier TEXT, dimension TEXT, kind TEXT, label TEXT, concept_code TEXT,
                certificate_id INTEGER, min_value NUMERIC, max_value NUMERIC, unit TEXT, min_proficiency_code INTEGER,
                experience_group TEXT, basis TEXT, evidence JSON, priority INTEGER DEFAULT 2,
                enabled INTEGER DEFAULT 1, rule JSON, adjustment JSON, is_deleted INTEGER DEFAULT 0,
                updated_at DATETIME, updated_by TEXT, created_at DATETIME, created_by TEXT)"""
                for table in dict.fromkeys(PORTRAIT_CONDITION_TABLES.values())
            ),
        ):
            self.db.exec_driver_sql(ddl)

    def insert(self, table_name, **fields):
        columns = ", ".join(fields)
        params = ", ".join(":" + key for key in fields)
        self.db.execute(
            text(f"INSERT INTO {table_name} ({columns}) VALUES ({params})"), fields
        )

    def backfill(self, profile, token=None):
        conditions = portrait_conditions(
            lambda c: c.job_profile_id == profile,
            lambda c: c.is_deleted == 0,
        ).c
        rows = self.db.execute(
            select(conditions).order_by(conditions.sort_order)
        ).mappings()
        insert_job_requirements(
            self.db,
            profile,
            token or f"{profile // 10:032x}",
            project_conditions(_legacy_row(row) for row in rows),
            "fixture",
        )

    def test_legacy_condition_rows_are_read_with_current_layers_and_dimensions(self):
        self.position(1)
        for order, (tier, kind, legacy, label) in enumerate(
            (
                ("bonus", "major", "education", "电气自动化"),
                ("required", "role", "position_function", "项目经理"),
                ("requirement", "certificate", "credential_language", "高压电工证"),
                ("preferred", "language", "credential_language", "英语"),
            ),
            1,
        ):
            self.insert(
                PORTRAIT_CONDITION_TABLES[tier].name,
                job_profile_id=10,
                sort_order=order,
                tier=tier,
                dimension=legacy,
                kind=kind,
                label=label,
                basis="explicit",
            )

        self.backfill(10)
        _, conditions = read_job_requirements(self.db, 1)

        self.assertEqual(
            [(row["tier"], row["kind"], row["dimension"]) for row in conditions],
            [
                ("preferred", "major", "basic"),
                ("hard", "role", "industry_role"),
                ("tag", "certificate", "certificate"),
                ("preferred", "language", "language"),
            ],
        )

    def position(
        self,
        identity,
        *,
        title=None,
        company_name=None,
        status=2,
        profile=None,
        **job_fields,
    ):
        self.insert("job", id=identity, **job_fields)
        self.insert(
            "job_basic",
            job_id=identity,
            title=title,
            company_name=company_name,
            status=status,
        )
        self.insert(
            "job_portrait",
            id=identity * 10,
            job_id=identity,
            **({"change_token": f"{identity:032x}"} | (profile or {})),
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
        self.position(11, profile={"state": 2, "change_token": None})
        self.position(12)
        self.db.exec_driver_sql("DELETE FROM job_portrait WHERE job_id=12")
        self.position(13, profile={"is_deleted": 1})
        self.position(14, profile={"facts_token": 1})
        self.position(15)
        self.db.exec_driver_sql("UPDATE job_basic SET is_deleted=1 WHERE job_id=15")
        self.position(16)
        self.db.exec_driver_sql("DELETE FROM job_basic WHERE job_id=16")
        self.assertEqual(
            list_job_options(self.db),
            [
                {
                    "id": "1",
                    "title": "招聘中",
                    "company": "甲企业",
                    "change_token": f"{1:032x}",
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

    def test_condition_read_requires_current_token_and_scopes_rows_to_profile(self):
        self.position(1)
        self.position(2)
        self.insert(
            "job_compensation", job_id=1, salary_min=8000, salary_currency="CNY"
        )
        self.insert(
            "job_work_address", job_id=1, work_city="深圳市", city_code="440300"
        )
        for identity, profile, tier, deleted in (
            (1, 10, "preferred", 0),
            (2, 10, "hard", 2),
            (3, 20, "bonus", 0),
        ):
            self.insert(
                PORTRAIT_CONDITION_TABLES[tier].name,
                id=identity,
                sort_order=identity,
                job_profile_id=profile,
                is_deleted=deleted,
                tier=tier,
                kind="skill",
                label=f"条件 {identity}",
                basis="explicit",
            )
        self.db.exec_driver_sql(
            "UPDATE job_portrait SET change_token='current', state=2 WHERE id=10"
        )
        self.backfill(10, "current")
        self.backfill(20)
        insert_job_requirements(
            self.db,
            10,
            f"{1:032x}",
            [
                {
                    "tier": "hard",
                    "kind": "skill",
                    "label": "旧发布版",
                    "basis": "explicit",
                }
            ],
            "fixture",
        )
        current, conditions = read_job_requirements(self.db, 1)
        self.assertEqual(
            (current["portrait_token"], current["facts_token"]), ("current", 2)
        )
        self.assertEqual(current["salary_min"], 8000)
        self.assertEqual(current["salary_currency"], "CNY")
        self.assertEqual(
            (current["work_city"], current["work_city_code"]), ("深圳市", "440300")
        )
        self.assertIsNone(read_current_fact(self.db, 2, 2)["salary_min"])
        self.assertIsNone(read_current_fact(self.db, 2, 2)["work_city"])
        self.assertEqual([row["tier"] for row in conditions], ["preferred"])
        for stale_token in (f"{1:032x}", f"{2:032x}"):
            with self.assertRaises(BusinessError):
                read_job_requirements(self.db, 1, expected_portrait_token=stale_token)

    def test_declared_stage_restrictions_are_visible_facts_not_match_gates(self):
        self.position(1)
        for index, (label, field, quote) in enumerate(
            (
                ("不接受实习生", "accepts_interns", "0"),
                ("不接受应届生", "qualification_text", "不接受应届毕业生"),
                ("不接受在校生", "qualification_text", "在校生或应届生均可"),
            ),
            1,
        ):
            self.insert(
                PORTRAIT_CONDITION_TABLES["requirement"].name,
                sort_order=index,
                job_profile_id=10,
                tier="requirement",
                dimension="basic",
                kind="candidate_stage",
                label=label,
                basis="inferred",
                evidence=json.dumps(
                    [
                        {
                            "source_table": "job_parse_snapshot",
                            "source_id": "1",
                            "field": field,
                            "quote": quote,
                        }
                    ]
                ),
            )
        self.backfill(10)
        header, conditions = read_job_requirements(self.db, 1)
        self.assertEqual(
            [(row["label"], row["tier"], row["basis"]) for row in conditions],
            [
                ("不接受实习生", "hard", "explicit"),
                ("不接受应届生", "hard", "explicit"),
                ("不接受在校生", "tag", "inferred"),
            ],
        )
        self.assertEqual(
            [condition_metadata(row)["use"] for row in conditions], ["review"] * 3
        )
        # An unsupported declaration must not eliminate a candidate or
        # silently remove an alternative from an automatic condition group.
        mixed_rule = conditions[0] | {
            "kind": "certificate",
            "rule": {
                "operator": "any",
                "terms": [
                    {"kind": "certificate", "label": "电工证"},
                    {"kind": "candidate_stage", "label": "不接受实习生"},
                ],
            },
        }
        criteria = list(catalog_criteria(header, [*conditions, mixed_rule]))
        self.assertEqual(len(criteria), 3)
        self.assertTrue(
            all(row.kind == "review" and not row.required for row in criteria)
        )

    def test_approved_binding_republishes_without_modifying_the_previous_version(self):
        self.position(1)
        token = f"{1:032x}"
        proof = {
            "source_table": "job_parse_snapshot",
            "source_id": "1",
            "field": "qualification_text",
            "quote": "熟悉 PLC 或使用组态软件",
            "line_no": 4,
        }
        insert_job_requirements(
            self.db,
            10,
            token,
            [
                {
                    "tier": "hard",
                    "kind": "tool",
                    "label": "PLC 或组态软件",
                    "basis": "explicit",
                    "priority": 3,
                    "evidence": [proof],
                    "adjustment": {"operation": "calibrated"},
                    "rule": {
                        "operator": "any",
                        "terms": [
                            {"kind": "tool", "label": "PLC"},
                            {
                                "kind": "tool",
                                "label": "组态软件",
                                "concept_code": "tool-config",
                            },
                        ],
                    },
                }
            ],
            "fixture",
        )
        _, (original,) = read_job_requirements(self.db, 1)
        original_term = original["rule"]["terms"][0]["term_id"]
        dao = JobPortraitDAO(self.db)
        with (
            patch("app.dao.job_portrait.current_lexicon_version", return_value=8),
            patch(
                "app.dao.job_portrait.sync_job_portrait_occurrences"
            ) as occurrence_sync,
        ):
            with self.assertRaises(BusinessError):
                dao.apply_mapping_review(
                    1, token, {original_term: ("industry", "wrong")}, "reviewer"
                )
            new_token = dao.apply_mapping_review(
                1, token, {original_term: ("skill", "tool-plc")}, "reviewer"
            )

        header, (current,) = read_job_requirements(self.db, 1)
        self.assertNotEqual(token, new_token)
        self.assertNotEqual(current["id"], original["id"])
        self.assertEqual(
            (header["portrait_token"], header["lexicon_version"]), (new_token, 8)
        )
        self.assertEqual(current["rule"]["operator"], "any")
        self.assertEqual(
            [term["concept_ref"] for term in current["rule"]["terms"]],
            ["tool-plc", "tool-config"],
        )
        for field in ("adjustment", "evidence", "priority", "label"):
            self.assertEqual(current[field], original[field])
        archived = read_job_requirements_version(self.db, 10, token)
        self.assertIsNone(archived[0]["rule"]["terms"][0]["concept_ref"])
        occurrence_sync.assert_called_once()
        self.assertEqual(occurrence_sync.call_args.args[3][0]["evidence"], [proof])
        with self.assertRaises(BusinessError):
            dao.apply_mapping_review(
                1, token, {original_term: ("skill", "tool-plc")}, "reviewer"
            )

    def test_historical_priority_only_reclassifies_the_named_unadjusted_clause(self):
        self.position(1)
        for index, (label, kind, quote, adjustment) in enumerate(
            (
                ("电气自动化", "major", "优先：电气自动化", None),
                ("电工", "major", "必须有电工经历，电工证优先", None),
                (
                    "新能源相关专业",
                    "major",
                    "具备新能源相关专业优先",
                    {"operation": "calibrated"},
                ),
                (
                    "有新能源相关业务经验（如光伏储能、综合能源管理等）可适当放宽面试要求",
                    "experience",
                    "有新能源相关业务经验（如光伏储能、综合能源管理等）可适当放宽面试要求",
                    None,
                ),
            ),
            1,
        ):
            self.insert(
                PORTRAIT_CONDITION_TABLES["required"].name,
                sort_order=index,
                job_profile_id=10,
                tier="required",
                dimension="basic",
                kind=kind,
                label=label,
                basis="explicit",
                evidence=json.dumps(
                    [
                        {
                            "source_table": "job_parse_snapshot",
                            "source_id": "1",
                            "field": "qualification_text",
                            "quote": quote,
                        }
                    ]
                ),
                adjustment=json.dumps(adjustment),
            )
        self.backfill(10)
        header, rows = read_job_requirements(self.db, 1)
        self.assertEqual(
            [row["tier"] for row in rows],
            ["preferred", "hard", "hard", "preferred"],
        )
        self.assertEqual(rows[-1]["label"], "新能源相关业务经验（可放宽面试要求）")
        criteria = list(catalog_criteria(header, rows))
        self.assertEqual([row.required for row in criteria], [False, True, True, False])
        self.assertEqual(criteria[-1].subject, "新能源相关业务经验")

    def test_work_experience_threshold_accepts_migrated_qualification_formats(self):
        for quote in ("工作年限至少 1.0 年", "工作年限要求\t1年以上"):
            with self.subTest(quote=quote):
                self.assertEqual(
                    original_threshold("work_years", quote),
                    {"min_value": Decimal(1), "max_value": None, "unit": "year"},
                )

    def test_backfilled_qualifiers_require_specific_evidence(self):
        self.position(1)
        cases = (
            (
                "work_years",
                "3–5 年工作经验",
                "工作经验 3–5 年（上限可放宽）",
                True,
                None,
            ),
            ("work_years", "3–5 年工作经验", "工作经验 3–5 年", False, None),
            ("tool", "过去 2 年内使用 PLC", "过去 2 年内使用 PLC", False, 24),
        )
        for order, (kind, label, quote, _, _) in enumerate(cases, 1):
            self.insert(
                PORTRAIT_CONDITION_TABLES["required"].name,
                job_profile_id=10,
                sort_order=order,
                tier="required",
                kind=kind,
                label=label if order != 2 else "至少 3 年且至多 5 年工作经验",
                basis="explicit",
                evidence=json.dumps(
                    [
                        {
                            "source_table": "job_parse_snapshot",
                            "source_id": "1",
                            "field": "qualification_text",
                            "quote": quote,
                        }
                    ]
                ),
                **(
                    {"min_value": 3, "max_value": 5, "unit": "year"}
                    if kind == "work_years"
                    else {}
                ),
            )
        self.backfill(10)
        _, rows = read_job_requirements(self.db, 1)
        self.assertEqual(
            [(row["max_soft"], row["recency_months"]) for row in rows],
            [(soft, months) for _, _, _, soft, months in cases],
        )
        self.assertEqual(rows[-1]["label"], cases[-1][1])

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
