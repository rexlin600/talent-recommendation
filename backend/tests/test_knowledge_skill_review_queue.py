"""Candidate vocabulary can be reviewed without granting a stale source visibility."""

import json
from unittest import TestCase
from unittest.mock import patch

from fastapi import FastAPI
from fastapi.testclient import TestClient
from sqlalchemy import create_engine, event, literal, select
from sqlalchemy.pool import StaticPool

from app.apps.web.api.dependencies import get_knowledge_service
from app.apps.web.api.knowledge.management.routes import router as management_router
from app.schemas.knowledge.skill_candidates import SkillCandidateQuery
from app.services.knowledge.service import KnowledgeService
from app.services.knowledge.skill_review import skill_candidates


class SkillReviewQueueTests(TestCase):
    def test_include_unlinked_retains_published_source_checks(self):
        engine = create_engine("sqlite://")
        self.addCleanup(engine.dispose)
        with engine.begin() as connection:
            connection.exec_driver_sql(
                "CREATE TABLE kb_skill (id, concept_code, concept_name, skill_kind, "
                "state, is_deleted)"
            )
            connection.exec_driver_sql(
                "INSERT INTO kb_skill VALUES "
                "(1, 'known', '有待人工来源', 'TOOL', 3, 0),"
                "(2, 'orphan', '无画像来源', 'METHOD', 3, 0),"
                "(3, 'active', '已启用', 'TOOL', 1, 0),"
                "(4, 'deleted', '已删除', 'METHOD', 3, 1)"
            )
            visible = select(
                literal("known").label("concept_code"),
                literal("manual").label("status"),
                literal("job").label("subject_type"),
                literal(123).label("subject_id"),
                literal("duty").label("source_field"),
                literal("token").label("portrait_version"),
                literal("合成证据").label("excerpt"),
            ).subquery()
            with patch(
                "app.services.knowledge.skill_review.current_skill_sources",
                return_value=visible,
            ):
                plain = skill_candidates(connection, SkillCandidateQuery())
                self.assertEqual([r.code for r in plain.items], ["known"])
                expanded = skill_candidates(
                    connection, SkillCandidateQuery(includeUnlinked=True)
                )
                self.assertEqual(expanded.total, 2)
                self.assertEqual([r.code for r in expanded.items], ["known", "orphan"])
                self.assertEqual(expanded.items[0].sources[0].excerpt, "合成证据")
                self.assertEqual(expanded.items[1].sources, [])
                self.assertEqual(expanded.items[1].job_count, 0)
                filtered = skill_candidates(
                    connection,
                    SkillCandidateQuery(includeUnlinked=True, manualOnly=True),
                )
                self.assertEqual([r.code for r in filtered.items], ["known"])
                specific = skill_candidates(
                    connection, SkillCandidateQuery(includeUnlinked=True, code="orphan")
                )
                self.assertEqual([r.code for r in specific.items], ["orphan"])


class SkillTargetSearchTests(TestCase):
    def setUp(self):
        engine = create_engine(
            "sqlite://",
            poolclass=StaticPool,
            connect_args={"check_same_thread": False},
        )
        self.addCleanup(engine.dispose)

        @event.listens_for(engine, "connect")
        def sqlite_json_search(dbapi, _):
            def search(value, _mode, term, _escape, _path):
                aliases = json.loads(value) if value else []
                return (
                    "$[0]"
                    if any(term.strip("%") in alias for alias in aliases)
                    else None
                )

            dbapi.create_function("json_search", 5, search)

        with engine.begin() as c:
            c.exec_driver_sql(
                "CREATE TABLE kb_skill (id,concept_code,concept_name,aliases,"
                "description,skill_kind,state,is_deleted)"
            )
            c.exec_driver_sql(
                "INSERT INTO kb_skill VALUES "
                "(1,'SK0000000001','A-技能','[]',NULL,'SKILL',1,0),"
                "(2,'SK0000000002','B-方法','[]',NULL,'METHOD',1,0),"
                "(3,'SK0000000003','C-工具','[\"柜台应用\"]',NULL,'TOOL',1,0),"
                "(4,'SK0000000004','D-停用工具','[]',NULL,'TOOL',2,0),"
                "(5,'SK0000000005','E-工具','[]',NULL,'TOOL',1,0),"
                "(6,'SK0000000006','F-待确认工具','[]',NULL,'TOOL',3,0),"
                "(7,'SK0000000007','G-已删工具','[]',NULL,'TOOL',1,1)"
            )
        app = FastAPI()
        app.include_router(management_router, prefix="/v1")
        app.dependency_overrides[get_knowledge_service] = lambda: KnowledgeService(
            engine, None, None
        )
        self.client = self.enterContext(TestClient(app))

    def page(self, **params):
        result = self.client.get(
            "/v1/knowledge/management/terms",
            params={"catalog": "skill", "pageSize": 1, **params},
        )
        self.assertEqual(result.status_code, 200, result.text)
        return result.json()["data"]

    def test_rare_subtype_counts_and_paginates_eligible_active_terms(self):
        first = self.page(skillKind="TOOL")
        second = self.page(skillKind="TOOL", pageNo=2)
        self.assertEqual(first["total"], 2)
        self.assertEqual(
            [item["reference"] for item in first["list"]], ["SK0000000003"]
        )
        self.assertEqual(second["total"], 2)
        self.assertEqual(
            [item["reference"] for item in second["list"]], ["SK0000000005"]
        )
        self.assertEqual(self.page(skillKind="TOOL", pageNo=3)["list"], [])
        self.assertEqual(self.page()["total"], 4)
        self.assertEqual(self.page()["list"][0]["reference"], "SK0000000001")

    def test_kind_composes_with_name_code_and_alias_search(self):
        for value in ("C-工具", "0000000003", "柜台应用"):
            with self.subTest(value=value):
                page = self.page(skillKind="TOOL", q=value)
                self.assertEqual(page["total"], 1)
                self.assertEqual(page["list"][0]["reference"], "SK0000000003")
                self.assertEqual(self.page(skillKind="METHOD", q=value)["total"], 0)

    def test_kind_rejects_wrong_catalog_and_unknown_enum(self):
        for params in (
            {"catalog": "position", "skillKind": "TOOL"},
            {"catalog": "skill", "skillKind": "ROLE"},
        ):
            with self.subTest(params=params):
                response = self.client.get(
                    "/v1/knowledge/management/terms", params=params
                )
                self.assertEqual(response.status_code, 422)
