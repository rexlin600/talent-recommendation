"""Region picker searches both Unicode labels and ASCII codes independently."""

import json
from unittest import TestCase

from fastapi import FastAPI
from fastapi.testclient import TestClient
from sqlalchemy import create_engine, event
from sqlalchemy.pool import StaticPool

from app.apps.web.api.dependencies import get_knowledge_service
from app.apps.web.api.knowledge.management.routes import router
from app.services.knowledge.service import KnowledgeService


class RegionSearchTests(TestCase):
    def setUp(self):
        engine = create_engine(
            "sqlite://",
            poolclass=StaticPool,
            connect_args={"check_same_thread": False},
        )
        self.addCleanup(engine.dispose)
        self.statements = []

        @event.listens_for(engine, "connect")
        def configure_sqlite(dbapi, _):
            dbapi.set_trace_callback(self.statements.append)

            def json_search(value, _mode, term, _escape, _path):
                return (
                    "$[0]"
                    if any(
                        term.strip("%") in alias for alias in json.loads(value or "[]")
                    )
                    else None
                )

            dbapi.create_function("json_search", 5, json_search)

        with engine.begin() as c:
            c.exec_driver_sql(
                "CREATE TABLE kb_region (id INTEGER PRIMARY KEY, region_code TEXT, "
                "region_name TEXT, aliases JSON, parent_code TEXT, level_no INTEGER, "
                "state INTEGER, is_deleted INTEGER)"
            )
            c.exec_driver_sql(
                "INSERT INTO kb_region VALUES "
                "(1,'110000','北京市','[\"北京\"]',NULL,1,1,0),"
                "(2,'110101','东城区','[\"东城\"]','110000',3,1,0),"
                "(3,'120000','天津市','[\"津门\"]',NULL,1,1,0),"
                "(4,'110102','旧城区','[]','110000',3,2,0),"
                "(5,'110103','已删除','[]','110000',3,1,1)"
            )
        app = FastAPI()
        app.include_router(router, prefix="/v1")
        app.dependency_overrides[get_knowledge_service] = lambda: KnowledgeService(
            engine, None, None
        )
        self.client = self.enterContext(TestClient(app))

    def search(self, q):
        self.statements.clear()
        result = self.client.get(
            "/v1/knowledge/management/terms",
            params={"catalog": "region", "q": q, "pageSize": 5},
        )
        self.assertEqual(result.status_code, 200, result.text)
        return result.json()["data"]

    def test_unicode_queries_do_not_touch_ascii_code_predicate(self):
        for value, code, label in (
            ("北京", "110000", "北京市"),
            ("东城区", "110101", "北京市/东城区"),
            ("津门", "120000", "天津市"),
        ):
            with self.subTest(value=value):
                result = self.search(value)
                self.assertEqual(result["total"], 1)
                self.assertEqual(result["list"][0]["reference"], code)
                self.assertEqual(result["list"][0]["label"], label)
                self.assertFalse(
                    any(
                        "lower(kb_region.region_code)" in sql for sql in self.statements
                    )
                )

    def test_code_queries_keep_exact_partial_and_normalized_digit_support(self):
        self.assertEqual(self.search("110101")["list"][0]["label"], "北京市/东城区")
        self.assertEqual(self.search("１１０１０１")["total"], 1)
        self.assertEqual(self.search("110")["total"], 2)
        for bad in ("-110101", "110 101", "110101.0", "1101010", "12万", "%", "١١٠١٠١"):
            with self.subTest(bad=bad):
                self.assertEqual(self.search(bad)["total"], 0)
                self.assertFalse(
                    any(
                        "lower(kb_region.region_code)" in sql for sql in self.statements
                    )
                )

    def test_dedicated_region_options_retain_tree_and_exclude_inactive_rows(self):
        result = self.client.get("/v1/knowledge/management/regions")
        self.assertEqual(result.status_code, 200, result.text)
        options = {row["code"]: row for row in result.json()["data"]}
        self.assertEqual(set(options), {"110000", "110101", "120000"})
        self.assertEqual(options["110101"]["parentCode"], "110000")
        self.assertEqual(options["110101"]["aliases"], ["东城"])
