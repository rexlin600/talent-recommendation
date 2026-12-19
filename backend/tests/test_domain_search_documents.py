"""In-memory contract tests only. No business database or embedding provider is used."""

import json
import unittest
from datetime import date
from types import SimpleNamespace

from sqlalchemy import create_engine

from app.common.util.search_document import Redactor
from app.core.vector.schema import VectorError, field_names, prepare_row
from app.models import job as job_models
from app.models import resume as resume_models
from app.models import talent as talent_models
from app.models.parsing import parse_snapshot
from app.services.job import search as jobs
from app.services.recommendation.es_gates import GATE_VERSION
from app.services.search.vector_inputs import (
    job_conditions,
    talent_conditions,
    vector_inputs,
)
from app.services.talent import search as talents
from tests.test_job_basic_requirements import published

_SETTINGS = SimpleNamespace(
    dashscope_embedding_model="test", vector_embedding_version="v1"
)
_COMMON = {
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
        from app.models.knowledge import CATALOGS, ops_kb_mapping_occurrence

        self._tables(
            [CATALOGS[k].table for k in ("position", "industry", "skill")]
            + [ops_kb_mapping_occurrence]
        )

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
        self.assertNotIn("content", main)
        for unit in main.get("experiences", []):
            self.assertNotIn("content", unit)
        vectors = list(vector_inputs(domain, doc | main))
        rows = [prepare_row(_SETTINGS, domain, v) for v in vectors]
        self.assertEqual(len(rows), len({r["id"] for r in rows}))
        for v in vectors:
            self.assertEqual(set(v), set(field_names(domain)) - {"id"})
        return vectors

    def _talent(self):
        self._tables([parse_snapshot])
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
                    "talent_fact_review",
                    "talent_portrait_signal",
                    "talent_portrait_finding",
                    "talent_portrait_evidence",
                )
            ]
        )
        self._insert("talent", id=1, state=1, resume_primary_id=2, do_not_contact=0)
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

    def test_talent_source_and_input_must_match_es(self):
        doc = self._talent()
        main = talents.project(self.conn, doc)
        inputs = list(vector_inputs("talent", doc | main))
        self.assertEqual(
            [(r["resume_id"], r["experience_id"]) for r in inputs], [(2, 6), (2, 7)]
        )
        for change in (
            {"kind": "project"},
            {"input_hash": "0" * 64},
            {"scope_id": "invalid"},
            {"source_content": "来自另一段经历的引文"},
        ):
            with self.assertRaises(VectorError):
                list(
                    vector_inputs(
                        "talent",
                        doc | {"experiences": [main["experiences"][0] | change]},
                    )
                )

    def test_originals_follow_scopes_after_reordering_and_skip_uncited_text(self):
        doc = self._talent()
        work = doc["facts"]["occupational_facts"]["experiences"][0]
        second = work | {"source": work["source"] | {"record_id": "8"}}
        doc["facts"]["occupational_facts"]["experiences"].append(second)
        self.conn.exec_driver_sql(
            "UPDATE resume_work_experience SET responsibilities='接待顾客，整理货架'"
        )
        self._insert(
            "resume_work_experience",
            id=8,
            resume_id=2,
            position_title="讲师",
            responsibilities="编写培训手册",
        )
        first_quote = "职责：接待顾客，\n整理货架"
        second_quote = "1. 编写培训手册"
        project_quote = "交付：测试项目甲上线与迭代"
        text = (
            f"测试姓名甲\n{second_quote}\n其他未采纳的任职\n测试公司乙 销售\n"
            f"手机：13800000000\n{first_quote}\n{project_quote}"
        )
        parsed = {
            "profile": {
                "work": [
                    {"position_title": "讲师", "responsibilities": "编写培训手册"},
                    {
                        "company_name": "测试公司乙",
                        "position_title": "销售",
                        "responsibilities": "接待顾客，\n整理货架",
                    },
                ]
            },
            "evidence": [
                {"field": "work.0.responsibilities", "quote": second_quote},
                # Even a citation that includes the next project must not
                # append that project's text to this work record.
                {
                    "field": "work.1.responsibilities",
                    "quote": first_quote + "\n" + project_quote,
                },
                {"field": "work.1.positionTitle", "quote": "测试公司乙 销售"},
            ],
        }
        frozen = {
            "original_evidence": {
                "2/resume_project_experience/7": [
                    {
                        "parse_snapshot_id": 30,
                        "field": "project_content",
                        "quote": project_quote,
                    },
                ]
            }
        }
        self._insert(
            "parse_snapshot",
            id=30,
            instance_id=2,
            batch_type=1,
            has_result=1,
            status=3,
            raw_text=text,
            parsed_json=json.dumps(parsed),
        )
        self.conn.exec_driver_sql(
            "UPDATE resume_archive_state SET profile_parse_task_id=30,portrait_knowledge_snapshot=?",
            (json.dumps(frozen),),
        )

        def originals():
            rows = self._assert_contract("talent", doc, talents.project(self.conn, doc))
            return {r["experience_id"]: r["source_content"] for r in rows}

        self.assertEqual(
            originals(),
            {
                6: "**** 销售\n" + first_quote,
                7: "交付：****上线与迭代",
                8: second_quote,
            },
        )
        self.conn.exec_driver_sql(
            "UPDATE parse_snapshot SET raw_text=?", (text + "\n" + second_quote,)
        )
        self.assertEqual(originals()[8], "")
        self.conn.exec_driver_sql("UPDATE parse_snapshot SET instance_id=3")
        self.assertEqual(originals(), {6: "", 7: "", 8: ""})

    def test_archive_wording_takes_priority_over_inferred_portrait_fields(self):
        doc = self._talent()
        work, project = doc["facts"]["occupational_facts"]["experiences"]
        work.update(
            position="词库标准职位",
            activity="画像推断的工作",
            achievements="推断的成果",
        )
        project.update(role="推断项目角色", tech_stack="画像推断的技术")
        self.conn.exec_driver_sql(
            "UPDATE resume_project_experience SET tech_stack=?,role_name=?",
            ("PostgreSQL、Rust", "底层研发"),
        )
        main = talents.project(self.conn, doc)
        actual, detail = self._assert_contract("talent", doc, main)
        self.assertTrue(actual["content"].startswith("销售\n"))
        self.assertIn("底层研发", detail["content"])
        self.assertIn("PostgreSQL", detail["content"])
        self.assertIn("Rust", detail["content"])
        for row in (actual, detail):
            for label in ("词库标准职位", "推断", "商超渠道", "零售"):
                self.assertNotIn(label, row["content"])
        # A different projection for retrieval must not rewrite the facts
        # that exact matching restores.
        restored = talents.restore_episode(main["experiences"][0])
        self.assertEqual(restored["position"], work["position"])
        self.assertEqual(restored["activity"], work["activity"])

    def test_a_profile_cannot_synthesize_a_missing_activity(self):
        doc = self._talent()
        episode = doc["facts"]["occupational_facts"]["experiences"][0]
        episode["responsibilities"] = "开发和维护客户系统"
        self.conn.exec_driver_sql(
            "UPDATE resume_work_experience SET responsibilities=NULL"
        )
        main = talents.project(self.conn, doc)
        self.assertEqual(main["experiences"][0]["input_state"], "insufficient")
        (row,) = self._assert_contract("talent", doc, main)
        self.assertEqual(row["scope_type"], "project")

    def test_demographics_project_only_valid_birth_and_required_bounds(self):
        from app.services.search.es_sync import _add_birth_bounds

        rules = [
            published("age_declaration", "年龄要求 18–35岁", id=1),
            published("gender_declaration", "性别要求 女", id=2),
            published("gender_declaration", "性别要求 男", enabled=False, id=3),
        ]
        fields = job_conditions({"requirements": rules})
        self.assertEqual(
            (fields["min_age"], fields["max_age"], fields["gender_code"]), (18, 35, 2)
        )
        for birth, expected in [
            ((1990, 5, 4), (1990, 5)),
            ((1990, None, None), (1990, None)),
            ((1990, 2, 30), (None, None)),
            ((2030, 1, None), (None, None)),
        ]:
            doc = dict(
                zip(("birth_year", "birth_month", "birth_day"), birth, strict=True)
            )
            _add_birth_bounds(doc, date(2026, 6, 15))
            actual = talent_conditions(doc | {"gender_code": 2})
            self.assertEqual((actual["birth_year"], actual["birth_month"]), expected)
            self.assertEqual(actual["gender_code"], 2)
            self.assertNotIn("age", actual)

    def test_city_requires_complete_intent_and_residence_and_matches_job_options(self):
        doc = {
            "gate_version": GATE_VERSION,
            "gate_regions": ["440000", "440300", "440305"],
            "gate_intent_regions": ["310000"],
            "gate_city_complete": True,
        }
        self.assertEqual(talent_conditions(doc)["current_city_codes"], [440300])
        self.assertEqual(talent_conditions(doc)["expected_city_codes"], [310000])
        self.assertTrue(talent_conditions(doc)["city_complete"])
        for change in (
            {"gate_version": 0},
            {"gate_city_complete": False},
            {"gate_regions": None},
        ):
            self.assertFalse(talent_conditions(doc | change)["city_complete"])
        city = published("current_location", "上海市", id=3, concept_code="310000")
        degree = published("education", "本科", id=1)
        months = published(
            "work_years", "工作经验", id=2, min_value="1.5", max_value="4", unit="year"
        )
        rules = [
            degree,
            months,
            city,
            published("education", "硕士", tier="preferred", id=4),
        ]
        self.assertEqual(
            job_conditions({"requirements": rules}),
            {
                "min_age": None,
                "max_age": None,
                "gender_code": None,
                "min_education_level": 3,
                "min_work_months": 18,
                "max_work_months": 48,
                "city_codes": [310000],
            },
        )
        soft = job_conditions(
            {
                "requirements": [
                    degree | {"enabled": False},
                    months | {"max_soft": True},
                    city | {"concept_code": "310101"},
                ]
            }
        )
        self.assertEqual(
            soft,
            {
                "min_age": None,
                "max_age": None,
                "gender_code": None,
                "min_education_level": None,
                "min_work_months": 18,
                "max_work_months": None,
                "city_codes": [],
            },
        )

    def test_unpublished_talent_has_only_an_archive(self):
        self._talent()
        main = talents.project(self.conn, {"talent_id": 1})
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
        self._tables([job_models.job, job_models.job_contact, parse_snapshot])
        self._insert(
            "job",
            id=1,
            facts_token=5,
            current_input_id=13,
            parse_snapshot_id=8,
            jd_text="新输入尚未确认",
        )
        self._insert(
            "parse_snapshot",
            id=8,
            instance_id=1,
            batch_type=2,
            input_id=10,
            status=3,
            input_text="岗位：销售\n职责：维护库存，联系供货商。\n福利：双休",
        )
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
            "evidence": [
                {
                    "quote": "有使用 ERP 参与仓配库存系统项目的经验",
                    "source_table": "job_qualification",
                    "source_id": "17",
                    "field": "qualification_text",
                }
            ],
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
        self.assertEqual(vector["job_id"], 1)
        self.assertEqual(vector["content"].count("库存系统项目"), 1)
        self.assertEqual(
            vector["content"].splitlines(),
            [
                "销售",
                "维护库存",
                "联系供货商",
                "有使用 ERP 参与仓配库存系统项目的经验",
                "零售",
            ],
        )
        self.assertEqual(
            vector["source_content"],
            "岗位：销售\n职责：维护库存，联系供货商。\n福利：双休",
        )
        self.assertNotIn("新输入尚未确认", vector["source_content"])
        self.assertNotIn("双休", vector["content"])
        condition = main["requirements"][0]
        self.assertTrue(condition["same_experience"])
        self.assertEqual(condition["experience_group"], "group")
        self.assertEqual(condition["group_operator"], "all")
        self.assertEqual(condition["terms"][1]["min_proficiency_code"], 3)
        self.assertEqual(
            condition["source_refs"][0]["quote"],
            "有使用 ERP 参与仓配库存系统项目的经验",
        )
        self.assertFalse(main["requirements"][1]["enabled"])
        self.assertFalse(main["requirements"][2]["use_recall"])

    def test_jd_is_bound_to_adopted_input_and_only_source_is_replaced(self):
        doc = self._job()
        self._insert("job_contact", id=91, job_id=1, name="张三")

        def project():
            main = jobs.project(self.conn, doc)
            (row,) = self._assert_contract("job", doc, main)
            return prepare_row(_SETTINGS, "job", row)

        before = project()
        raw = "销售  \n福利：双休。\n联系张三，电话：13800001111\n邮箱：hr@example.com"
        self.conn.exec_driver_sql(
            "UPDATE parse_snapshot SET input_text=NULL,raw_text=?", (raw,)
        )
        updated = project()
        self.assertEqual(
            updated,
            before
            | {
                "source_content": "销售  \n福利：双休。\n联系****，电话：****\n邮箱：****"
            },
        )
        self.conn.exec_driver_sql("UPDATE parse_snapshot SET raw_text=NULL")
        self.assertEqual(project()["source_content"], "")
        self.conn.exec_driver_sql("UPDATE job SET current_input_id=10")
        self.assertEqual(project()["source_content"], "新输入尚未确认")
        self.conn.exec_driver_sql("UPDATE parse_snapshot SET batch_type=1")
        self.assertEqual(project()["source_content"], "")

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
        self.assertNotIn("电商直播", text)
        self.assertEqual(text.count("库存"), 1)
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
        self.assertNotIn("零售", jobs.render(jobs.project(self.conn, doc)))
