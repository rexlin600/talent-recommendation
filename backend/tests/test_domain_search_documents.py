"""In-memory contract tests only. No business database or embedding provider is used."""

import json
import unittest
from hashlib import sha256
from types import SimpleNamespace

from sqlalchemy import create_engine

from app.common.util.search_document import Redactor
from app.core.vector.schema import prepare_row
from app.models import resume as resume_models
from app.models import talent as talent_models
from app.services.job import search as jobs
from app.services.search.vector_inputs import vector_inputs
from app.services.talent import search as talents

_SETTINGS = SimpleNamespace(
    dashscope_embedding_model="test", vector_embedding_version="v1"
)
_COMMON = {
    "tenant_id": 0,
    "generation": 3,
    "source_key": "a" * 64,
    "proof_key": "b" * 64,
    "lexicon_version": 5,
}


class DomainProjectionTests(unittest.TestCase):
    def setUp(self):
        engine = create_engine("sqlite://")
        self.addCleanup(engine.dispose)
        self.conn = self.enterContext(engine.begin())

    def _tables(self, tables):
        for table in tables:
            names = ",".join(f'"{col.name}"' for col in table.c)
            self.conn.exec_driver_sql(f'CREATE TABLE "{table.name}" ({names})')

    def _insert(self, table_name, **data):
        values = {"is_deleted": 0, **data}
        self.conn.exec_driver_sql(
            f"INSERT INTO {table_name} ({','.join(values)}) VALUES ({','.join('?' for _ in values)})",
            tuple(values.values()),
        )

    def _assert_mapping(self, data, fields):
        self.assertLessEqual(data.keys(), fields.keys())
        for k, v in data.items():
            spec = fields[k]
            if v is None or not spec.get("enabled", True):
                continue
            for value in v if isinstance(v, list) else [v]:
                if spec["type"] in {"nested", "object"}:
                    self._assert_mapping(value, spec["properties"])
                elif spec["type"] == "boolean":
                    self.assertIs(type(value), bool)
                elif spec["type"] in {"integer", "long"}:
                    int(value)
                elif spec["type"] == "text":
                    self.assertIsInstance(value, str)

    def _assert_contract(self, domain, doc, result):
        service = jobs if domain == "job" else talents
        main = json.loads(json.dumps(result, allow_nan=False))
        self._assert_mapping(main, service.MAIN_PROPERTIES)
        self.assertNotIn("semantic_segments", str(main))
        self.assertNotIn("embedding_text", str(main))
        vectors = list(vector_inputs(domain, doc | main))
        self.assertEqual(len(vectors), len({v["scope_id"] for v in vectors}))
        for v in vectors:
            self.assertEqual(
                v["input_hash"], sha256(v["embedding_text"].encode()).hexdigest()
            )
            self.assertEqual(len(prepare_row(_SETTINGS, domain, v)), 11)
        return vectors

    def _talent(self):
        self._tables(
            [
                getattr(resume_models, k)
                for k in (
                    "resume",
                    "resume_basic",
                    "resume_archive_state",
                    "resume_intent",
                    "resume_work_experience",
                    "resume_project_experience",
                    "resume_education",
                    "resume_skill",
                    "resume_award",
                    "resume_language",
                )
            ]
            + [
                getattr(talent_models, k)
                for k in (
                    "talent",
                    "talent_contact_preference",
                    "talent_resume",
                    "talent_portrait",
                    "talent_portrait_signal",
                    "talent_portrait_finding",
                    "talent_portrait_evidence",
                )
            ]
        )
        self._insert(
            "talent", id=1, tenant_id=0, state=1, resume_primary_id=2, do_not_contact=0
        )
        self._insert("resume", id=2, status=3)
        self._insert("talent_resume", id=1, talent_id=1, resume_id=2)
        self.conn.exec_driver_sql(
            "INSERT INTO resume_archive_state (resume_id,revision,confirmed_at) VALUES (2,7,'2026-01-01')"
        )
        self._insert(
            "resume_basic",
            id=3,
            resume_id=2,
            name="测试姓名甲",
            current_city_code="310000",
        )
        manifest = {"sources": [{"resume_id": 2, "revision": 7}]}
        self._insert(
            "talent_portrait",
            id=4,
            talent_id=1,
            profile_version=2,
            state=2,
            source_manifest=json.dumps(manifest),
        )
        self._insert(
            "resume_work_experience",
            id=6,
            resume_id=2,
            company_name="测试公司乙",
            position_title="销售",
            responsibilities="测试姓名甲为测试公司乙设计系统；维护业务后台",
        )
        self._insert(
            "resume_project_experience",
            id=7,
            resume_id=2,
            project_name="测试项目甲",
            project_content="测试项目甲上线与迭代",
        )
        source = {
            "source_type": "resume_work_experience",
            "record_id": "6",
            "resume_id": "2",
            "revision": 7,
        }
        work = {
            "kind": "work",
            "source": source,
            "position": "销售",
            "industries": [
                {
                    "name": "零售",
                    "relationship": "employer_industry",
                    "origin": "resume_field",
                },
                {
                    "name": "商超渠道",
                    "relationship": "direct_business",
                    "origin": "resume_statement",
                },
            ],
            "skills": [{"name": "ERP", "evidence": "通过 ERP 完成出库"}],
        }
        project = {
            "kind": "project",
            "source": dict(
                source, source_type="resume_project_experience", record_id="7"
            ),
            "parent_work": source,
            "project": "测试项目甲",
        }
        occupation = {
            "experiences": [work, project],
            "job_intent_options": [
                {"location": {"code": "310000"}, "travel_acceptance": False},
                {"location": {"code": "440300"}, "travel_acceptance": True},
            ],
        }
        return _COMMON | {
            "active": True,
            "talent_id": 1,
            "profile_id": 4,
            "profile_version": 2,
            "resume_id": 2,
            "resume_revision": 7,
            "facts": {"occupational_facts": occupation},
        }

    def test_talent_contract_and_source_privacy(self):
        doc = self._talent()
        result = talents.project(self.conn, doc)
        vectors = self._assert_contract("talent", doc, result)
        self.assertEqual([v["scope_type"] for v in vectors], ["work", "project"])
        main, details = result, result["experiences"]
        self.assertEqual(
            [r["travel_acceptance"] for r in main["job_intents"]], [False, True]
        )
        self.assertEqual(main["basic"]["current_city_code"], "310000")
        self.assertEqual(details[1]["parent_scope_id"], details[0]["scope_id"])
        for name in ("测试姓名甲", "测试公司乙", "测试项目甲"):
            self.assertNotIn(name, json.dumps(vectors, ensure_ascii=False))
        self.assertNotIn("contact_entries", main["basic"])
        self.assertEqual(talents.project_many(self.conn, {1: doc})[1], main)

    def test_unpublished_talent_has_only_an_archive(self):
        self._talent()
        main = talents.project(self.conn, {"tenant_id": 0, "talent_id": 1})
        self.assertNotIn("resume_archive", main)
        self.assertEqual(main["primary_resume_id"], 2)
        self.assertFalse(main["experiences"])

    def test_superseded_or_unapproved_resume_cannot_supply_vectors(self):
        doc = self._talent()
        with self.assertRaises(ValueError):
            talents.project(self.conn, doc | {"resume_revision": 8})
        doc["facts"]["occupational_facts"]["experiences"][0]["source"]["resume_id"] = (
            "3"
        )
        with self.assertRaises(ValueError):
            talents.project(self.conn, doc)

    def _job(self):
        self._tables([model for model, _, _ in jobs.archive._CHAPTERS])
        self._insert("job_basic", id=10, job_id=1, title="销售", industry_name="零售")
        self._insert(
            "job_duty",
            id=11,
            job_id=1,
            responsibilities=json.dumps(["维护库存", "联系供货商"]),
        )
        self._insert(
            "job_portrait",
            id=12,
            job_id=1,
            facts_token=5,
            change_token="v1",
            lexicon_version=5,
        )
        self._insert("job_work_address", id=15, job_id=1, city_code="310000")
        terms = [
            {"kind": "business_domain", "term_id": "30", "label": "仓配"},
            {
                "kind": "skill",
                "term_id": "31",
                "label": "ERP",
                "min_proficiency_code": 3,
            },
            {"kind": "project", "term_id": "32", "label": "库存系统项目"},
        ]
        condition = {
            "id": 13,
            "tier": "hard",
            "label": "仓配系统",
            "kind": "experience",
            "enabled": True,
            "use_recall": True,
            "experience_group": "group",
            "rule": {"operator": "all", "same_experience": True, "terms": terms},
            "evidence": [{"quote": "原文要求"}],
        }
        return _COMMON | {
            "job_id": 1,
            "facts_token": 5,
            "portrait_token": "v1",
            "ready": True,
            "header": {"job_profile_id": 12},
            "requirements": [
                condition,
                dict(condition, id=14, enabled=False),
                dict(condition, id=15, use_recall=False),
            ],
        }

    def test_job_preserves_group_and_one_vector_for_the_entire_vacancy(self):
        doc = self._job()
        main = jobs.project(self.conn, doc)
        (vector,) = self._assert_contract("job", doc, main)
        self.assertEqual(main["addresses"][0]["city_code"], "310000")
        self.assertEqual(len(main["duties"]), 2)
        self.assertEqual(vector["scope_id"], "job/1")
        self.assertEqual(vector["embedding_text"].count("库存系统项目"), 1)
        self.assertIn("行业：零售", vector["embedding_text"])
        self.assertIn("维护库存；联系供货商", vector["embedding_text"])
        condition = main["requirements"][0]
        self.assertTrue(condition["same_experience"])
        self.assertEqual(condition["experience_group"], "group")
        self.assertEqual(condition["group_operator"], "all")
        self.assertEqual(condition["terms"][1]["min_proficiency_code"], 3)
        self.assertEqual(condition["source_refs"][0]["quote"], "原文要求")
        self.assertFalse(main["requirements"][1]["enabled"])
        self.assertFalse(main["requirements"][2]["use_recall"])

    def test_title_reference_threshold_and_duty_provenance(self):
        doc = self._job()
        doc["requirements"] = [
            {
                "id": 7,
                "label": "销售",
                "kind": "role",
                "enabled": True,
                "use_recall": True,
                "evidence": [{"quote": "销售"}],
            },
            {
                "id": 9,
                "label": "电商直播",
                "kind": "experience",
                "min_value": "0.5",
                "unit": "year",
                "enabled": True,
                "use_recall": True,
                "use_gate": True,
                "evidence": [{"quote": "库存"}],
            },
        ]
        main = jobs.project(self.conn, doc)
        role, experience = main["requirements"]
        self.assertNotIn("label", role)
        self.assertEqual(role["value_ref"], "title")
        self.assertEqual(experience["min_months"], 6)
        self.assertEqual(experience["min_value"], "0.5")
        self.assertIn("duty_id", experience["source_refs"][0])
        restored = jobs.restore_requirement(
            experience, "销售", {d["duty_id"]: d["text"] for d in main["duties"]}
        )
        self.assertEqual(restored["evidence"], [{"quote": "库存"}])
        text = jobs.render(main)
        self.assertEqual(text.count("销售"), 1)
        self.assertIn("电商直播", text)
        self.assertNotIn("0.5", text)

    def test_one_experience_multiple_sources_and_separate_practice(self):
        doc = self._talent()
        self.conn.exec_driver_sql(
            "UPDATE resume_work_experience SET responsibilities=?,work_content=?",
            ("电话客服\n跟进工单", "跟进工单"),
        )
        self.conn.exec_driver_sql(
            "UPDATE resume_project_experience SET tech_stack=?", ("C、R、等",)
        )
        main = talents.project(self.conn, doc)
        work, project = main["experiences"]
        self.assertEqual(work["activities"], ["跟进工单"])
        self.assertEqual(
            next(
                r["fields"] for r in work["source_refs"] if r["path"] == "activities[0]"
            ),
            ["responsibilities", "work_content"],
        )
        self.assertIn("电话客服", talents.render(work))
        self.assertEqual(project["environment"], ["C", "R"])
        self.assertEqual(project["practiced_skills"], [])
        self.assertEqual(work["business"], ["商超渠道"])
        self.assertEqual(work["employer_industries"], ["零售"])

    def test_stopped_job_keeps_records_but_no_queries(self):
        doc = self._job()
        with self.assertRaises(ValueError):
            jobs.project(self.conn, doc | {"portrait_token": "v2"})
        main = jobs.build(doc | {"ready": False}, {"basic": {"id": 1, "title": "销售"}})
        self.assertTrue(main["requirements"])
        self.assertFalse(list(vector_inputs("job", main)))

    def test_title_and_stack_alone_and_oversize_go_to_es_only(self):
        doc = self._talent()
        self.conn.exec_driver_sql(
            "UPDATE resume_work_experience SET responsibilities=NULL"
        )
        self.conn.exec_driver_sql(
            "UPDATE resume_project_experience SET tech_stack=?,project_content=?",
            ("SQL", "维护报表" * 4000),
        )
        main = talents.project(self.conn, doc)
        work, project = main["experiences"]
        self.assertEqual(work["input_state"], "insufficient")
        self.assertEqual(project["input_state"], "too_long")
        self.assertEqual(project["activities"], ["维护报表" * 4000])
        self.assertFalse(list(vector_inputs("talent", main)))

    def test_repeated_environment_does_not_prove_individual_practice(self):
        doc = self._talent()
        self.conn.exec_driver_sql(
            "UPDATE resume_project_experience SET tech_stack=?,project_content=?",
            ("C、SQL", "C，SQL"),
        )
        work, project = talents.project(self.conn, doc)["experiences"]
        self.assertFalse(project["activities"])
        self.assertEqual(project["input_state"], "insufficient")
        self.assertFalse(work["practiced_skills"])
        self.conn.exec_driver_sql(
            "UPDATE resume_work_experience SET responsibilities=?",
            ("通过 ERP 完成出库",),
        )
        work = talents.project(self.conn, doc)["experiences"][0]
        (skill,) = work["practiced_skills"]
        self.assertEqual(skill["evidence_refs"][0]["fields"], ["responsibilities"])

    def test_width_variants_are_redacted_without_hiding_professional_terms(self):
        redact = Redactor(["ＡＢＣ"]).scrub
        self.assertEqual(redact("ABC负责电话客服"), "****负责电话客服")
        self.assertEqual(redact("ＡＢＣ负责电话客服"), "****负责电话客服")
        self.assertEqual(redact("AＢC负责电话客服"), "****负责电话客服")

    def test_project_wrap_preserves_an_action_and_separates_its_context(self):
        doc = self._talent()
        self.conn.exec_driver_sql(
            "UPDATE resume_project_experience SET project_content=?",
            ("测试公司乙，公益活动等对象，编制活动宣传\n材料\n\n整理反馈",),
        )
        project = talents.project(self.conn, doc)["experiences"][1]
        self.assertEqual(project["context"], ["公益活动等"])
        self.assertEqual(project["activities"], ["编制活动宣传材料", "整理反馈"])
        self.assertNotIn("测试公司乙", talents.render(project))
        self.assertEqual(
            next(
                r["fields"] for r in project["source_refs"] if r["path"] == "context[0]"
            ),
            ["project_content"],
        )

    def test_explicit_industry_rule_can_opt_out_of_semantic_recall(self):
        doc = self._job()
        doc["requirements"].append(
            {
                "id": 16,
                "kind": "industry",
                "label": "零售",
                "enabled": True,
                "use_recall": False,
            }
        )
        self.assertNotIn("行业：", jobs.render(jobs.project(self.conn, doc)))
