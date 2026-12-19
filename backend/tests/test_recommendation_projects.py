"""Exercise the recruiting sidebar via the real FastAPI routes and a synthetic DB."""

import unittest
from unittest.mock import Mock, patch

from fastapi.testclient import TestClient
from sqlalchemy import create_engine, event, text
from sqlalchemy.pool import StaticPool

from tests.recommendation_reference import reference_app


class RecommendationProjectAPITests(unittest.TestCase):
    base = "/v1/recommendations/projects"

    def setUp(self):
        # Dedicated in-memory DB shared solely by this test's setup and ASGI thread.
        self.engine = create_engine(
            "sqlite://",
            poolclass=StaticPool,
            connect_args={"check_same_thread": False},
        )
        self.addCleanup(self.engine.dispose)
        with self.engine.begin() as db:
            for ddl in (
                "CREATE TABLE job_duty (id INTEGER PRIMARY KEY, job_id INTEGER, responsibilities JSON, summary_text TEXT, is_deleted INTEGER DEFAULT 0)",
                "CREATE TABLE job_work_content (id INTEGER PRIMARY KEY, job_id INTEGER, content_items JSON, content_summary TEXT, is_deleted INTEGER DEFAULT 0)",
                "CREATE TABLE parse_snapshot (id INTEGER PRIMARY KEY, instance_id INTEGER, batch_type INTEGER, status INTEGER, input_text TEXT, raw_text TEXT, is_deleted INTEGER DEFAULT 0)",
                """CREATE TABLE job (id INTEGER PRIMARY KEY, status INTEGER DEFAULT 2,
                    facts_token INTEGER DEFAULT 2, parse_snapshot_id INTEGER DEFAULT 1,
                    confirmed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, valid_until TIMESTAMP,
                    is_deleted INTEGER DEFAULT 0)""",
                """CREATE TABLE job_basic (id INTEGER PRIMARY KEY, job_id INTEGER UNIQUE, title TEXT,
                    title_concept_code TEXT, industry_name TEXT, industry_concept_code TEXT,
                    company_name TEXT, planned_headcount INTEGER, open_headcount INTEGER,
                    is_deleted INTEGER DEFAULT 0)""",
                """CREATE TABLE job_portrait (id INTEGER PRIMARY KEY, job_id INTEGER UNIQUE,
                    facts_token INTEGER DEFAULT 2, change_token TEXT, facet_version INTEGER,
                    lexicon_version INTEGER, is_deleted INTEGER DEFAULT 0)""",
                """CREATE TABLE recommend_window (id INTEGER PRIMARY KEY, job_id INTEGER,
                    job_facts_token INTEGER, replacement_window_id INTEGER, is_deleted INTEGER DEFAULT 0)""",
            ):
                db.exec_driver_sql(ddl)
        self.read_requirements = self.enterContext(
            patch(
                "app.dao.job.published.read_job_requirements_version", return_value=[]
            )
        )
        self.client = self.enterContext(
            TestClient(reference_app(Mock(engine=self.engine)))
        )

    def add_job(self, db, identity, *, title="演示岗位", company="样例企业"):
        db.execute(text("INSERT INTO job (id) VALUES (:id)"), {"id": identity})
        db.execute(
            text(
                "INSERT INTO job_basic (job_id,title,company_name,planned_headcount,open_headcount) VALUES (:id,:title,:company,3,0)"
            ),
            {"id": identity, "title": title, "company": company},
        )
        db.execute(
            text(
                "INSERT INTO job_portrait (job_id,change_token,facet_version,lexicon_version) VALUES (:id,'active',1,1)"
            ),
            {"id": identity},
        )

    def basic_requirements(self, **entries):
        return [
            {"kind": kind, "entries": entries.get(kind, [])}
            for kind in (
                "gender",
                "age",
                "education",
                "work_years",
                "expected_city",
                "current_location",
            )
        ]

    def title_target(self, title):
        return {
            "positions": [
                {
                    "label": title,
                    "conceptCode": None,
                    "evidence": {
                        "sourceTable": "job_basic",
                        "sourceId": "1",
                        "field": "title",
                        "quote": title,
                        "lineNo": None,
                    },
                }
            ],
            "industries": [],
            "workContent": [],
        }

    def data(self, path="", **params):
        response = self.client.get(self.base + path, params=params)
        self.assertEqual(response.status_code, 200, response.text)
        self.assertEqual(response.headers["Cache-Control"], "no-store")
        return response.json()["data"]

    def test_projects_include_not_ready_but_never_hidden_jobs(self):
        with self.engine.begin() as db:
            for i in range(1, 18):
                self.add_job(db, i)
            for statement in (
                "UPDATE job SET is_deleted=1 WHERE id=2",
                "UPDATE job SET status=1 WHERE id=3",
                "UPDATE job SET status=3 WHERE id=4",
                "UPDATE job SET status=4 WHERE id=5",
                "UPDATE job SET status=5 WHERE id=6",
                "UPDATE job SET is_deleted=1 WHERE id=7",
                "UPDATE job SET valid_until='2000-01-01' WHERE id=8",
                "UPDATE job_basic SET is_deleted=1 WHERE job_id=9",
                "DELETE FROM job_basic WHERE job_id=10",
                "UPDATE job SET parse_snapshot_id=NULL WHERE id=11",
                "UPDATE job SET confirmed_at=NULL WHERE id=12",
                "UPDATE job_portrait SET facts_token=1 WHERE job_id=13",
                "UPDATE job_portrait SET is_deleted=1 WHERE job_id=14",
                "UPDATE job_portrait SET lexicon_version=NULL WHERE job_id=15",
                "UPDATE job_portrait SET change_token=NULL WHERE job_id=16",
                "DELETE FROM job_portrait WHERE job_id=17",
                "INSERT INTO recommend_window (id,job_id,job_facts_token) VALUES (701,17,2)",
            ):
                db.exec_driver_sql(statement)
        results = self.data()
        self.assertEqual(results["total"], 8)
        self.assertEqual(
            [(row["id"], row["ready"]) for row in results["list"]],
            [(str(i), False) for i in range(17, 10, -1)] + [("1", True)],
        )
        self.assertTrue(all(row["latestWindowId"] is None for row in results["list"]))
        for identity in [*range(2, 11), 1000]:
            with self.subTest(identity=identity):
                self.assertEqual(
                    self.client.get(f"{self.base}/{identity}").status_code, 404
                )
        self.assertEqual(
            self.data("/1"),
            results["list"][-1]
            | {
                "criteria": {
                    "hard": [],
                    "preferred": [],
                    "bonus": [],
                    "rules": [],
                    "basicRequirements": self.basic_requirements(),
                    "occupationalTarget": self.title_target("演示岗位"),
                }
            },
        )
        self.assertEqual(self.data("/17"), results["list"][0] | {"criteria": None})

    def test_latest_window_is_current_scoped_and_read_only(self):
        large = 9007199254740993
        with self.engine.begin() as db:
            self.add_job(db, large, title="门店运营", company="演示客户")
            self.add_job(db, 2)
            db.execute(
                text(
                    "UPDATE job_basic SET planned_headcount=NULL, open_headcount=NULL WHERE job_id=2"
                )
            )
            # Older facts, replacements, deleted windows and other jobs must not win.
            db.execute(
                text(
                    "INSERT INTO recommend_window VALUES (:id,:job,:token,:replacement,:deleted)"
                ),
                [
                    {"id": i, "job": j, "token": t, "replacement": r, "deleted": d}
                    for i, j, t, r, d in (
                        (1, large, 2, 3, 0),
                        (3, large, 2, None, 0),
                        (4, large, 2, None, 0),
                        (5, large, 2, None, 1),
                        (6, large, 1, None, 0),
                        (7, 2, 2, None, 0),
                        (8, large, 2, 7, 0),
                    )
                ],
            )
        statements = []
        event.listen(
            self.engine,
            "before_cursor_execute",
            lambda conn, cursor, sql, *args: statements.append(sql),
        )
        result = self.data()["list"]
        self.assertEqual(
            result[0],
            {
                "id": str(large),
                "title": "门店运营",
                "company": "演示客户",
                "plannedHeadcount": 3,
                "openHeadcount": 0,
                "status": 2,
                "ready": True,
                "latestWindowId": "4",
                "contentRev": None,
                "hasNew": False,
                "recommendedCount": None,
                "recommendationCountAt": None,
                "recommendationCountPartial": False,
            },
        )
        self.assertEqual(result[1]["latestWindowId"], "7")
        self.assertIsNone(result[1]["plannedHeadcount"])
        self.assertIsNone(result[1]["openHeadcount"])
        self.assertEqual(
            len(statements), 2
        )  # count and page, not one query per project
        self.assertEqual(
            self.data(f"/{large}"),
            result[0]
            | {
                "criteria": {
                    "hard": [],
                    "preferred": [],
                    "bonus": [],
                    "rules": [],
                    "basicRequirements": self.basic_requirements(),
                    "occupationalTarget": self.title_target("门店运营"),
                }
            },
        )
        self.assertTrue(
            all(sql.lstrip().upper().startswith("SELECT") for sql in statements)
        )

    def test_project_detail_shows_effective_conditions_before_window_generation(self):
        with self.engine.begin() as db:
            self.add_job(db, 1)
        hard = {
            "id": 101,
            "kind": "education",
            "tier": "hard",
            "basis": "explicit",
            "label": "高中",
            "unit": "degree",
            "min_value": 1,
            "use_gate": True,
        }
        preferred = {
            "id": 102,
            "kind": "role",
            "tier": "preferred",
            "basis": "explicit",
            "label": "门店销售",
            "use_rank": True,
        }
        bonus = preferred | {"id": 103, "kind": "tool", "tier": "tag", "label": "CRM"}
        self.read_requirements.return_value = [
            hard,
            preferred,
            bonus,
            preferred
            | {
                "tier": "tag",
                "label": "演示岗位",
                "evidence": [
                    {"source_table": "job_basic", "field": "title", "quote": "演示岗位"}
                ],
            },
            bonus | {"kind": "business_domain", "label": "有"},
            hard | {"label": "已经停用", "enabled": False},
            bonus | {"label": "只用于召回", "use_rank": False, "use_recall": True},
        ]
        self.assertNotIn("criteria", self.data()["list"][0])
        self.read_requirements.assert_not_called()

        detail = self.data("/1")
        self.assertIsNone(detail["latestWindowId"])
        self.assertEqual(
            detail["criteria"],
            {
                "hard": ["高中及以上"],
                "preferred": ["门店销售"],
                "bonus": ["CRM"],
                "rules": [
                    {
                        "requirementId": "101",
                        "text": "高中及以上",
                        "tier": "hard",
                        "projectRequirement": False,
                        "reviewReason": None,
                        "policy": {
                            "operator": "range",
                            "verification": "automatic",
                            "guidance": None,
                            "unknownPolicy": "require_proof",
                            "evidenceScope": "history",
                            "matchMode": "exact",
                            "executable": True,
                        },
                    },
                    {
                        "requirementId": "102",
                        "text": "门店销售",
                        "tier": "preferred",
                        "policy": None,
                        "projectRequirement": False,
                        "reviewReason": None,
                    },
                    {
                        "requirementId": "103",
                        "text": "CRM",
                        "tier": "tag",
                        "policy": None,
                        "projectRequirement": False,
                        "reviewReason": None,
                    },
                ],
                "occupationalTarget": self.title_target("演示岗位"),
                "basicRequirements": self.basic_requirements(
                    education=[
                        {
                            "label": "高中及以上",
                            "tier": "hard",
                            "use": "qualification",
                            "requirementId": "101",
                            "adjusted": False,
                            "evidence": [],
                        }
                    ]
                ),
            },
        )
        self.read_requirements.assert_called_once()
        self.assertEqual(self.read_requirements.call_args.args[1:], (1, "active"))

    def test_search_page_boundaries_and_literal_wildcards(self):
        with self.engine.begin() as db:
            for i in range(1, 57):
                self.add_job(
                    db,
                    i,
                    title="测试_100%" if i in (2, 3) else "常规岗位",
                    company="样例零售" if i < 3 else "样例服务",
                )
        first = self.data(pageNo=1, pageSize=50)
        second = self.data(pageNo=2, pageSize=50)
        self.assertEqual(first["total"], 56)
        self.assertEqual(
            [row["id"] for row in first["list"] + second["list"]],
            list(map(str, range(56, 0, -1))),
        )
        self.assertEqual(self.data(pageNo=3, pageSize=50)["list"], [])
        self.assertEqual(self.data(search=" 零售 ")["total"], 2)
        self.assertEqual(self.data(search=" _100% ")["total"], 2)
        self.assertEqual(self.data(search="无结果")["total"], 0)
        for bad in ({"pageNo": 0}, {"pageSize": 101}, {"search": "x" * 129}):
            self.assertEqual(self.client.get(self.base, params=bad).status_code, 422)
