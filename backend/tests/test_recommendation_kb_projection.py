"""Drive both projections from a private in-memory KB and publication."""

import unittest
from datetime import date
from types import SimpleNamespace
from unittest.mock import patch

from sqlalchemy import create_engine, event

from app.schemas.recommendation.workspace import RecommendationProfileSummary
from app.schemas.talent.occupational_facts import OccupationalFacts
from app.services.knowledge.concepts import concept_expansions
from app.services.recommendation.kb_hints import job_hints, talent_hints
from app.services.recommendation.kb_projection import (
    catalog,
    normalize_job,
    normalize_occupations,
    normalize_people,
    title_hint,
    work_recall_hints,
)
from app.services.recommendation.occupational_index import posting_tokens, query_tokens
from app.services.recommendation.relevance import occupation_relevance
from app.services.recommendation.search_projection import approved_skill_refs
from app.services.talent.profile.facet_projection import PublishedMatchFacts
from app.services.talent.search import documents as es_talents


def published(**overrides):
    episode = {
        "source": {
            "resume_id": "55",
            "revision": 3,
            "source_type": "resume_work_experience",
            "record_id": "73",
        },
        "kind": "work",
        "historical": False,
        "position": "拓客专员",
        "industries": [
            {
                "relationship": "employer_industry",
                "name": "酒业",
                "origin": "resume_field",
                "evidence": "公司所在行业为酒业",
            }
        ],
        "skills": [],
        "responsibilities": "负责商超渠道开拓，负责啤酒销售，维护客情。",
    } | overrides
    return PublishedMatchFacts(
        feature_groups=[],
        occupational_facts=OccupationalFacts(
            experiences=[episode],
            industry_durations=[],
            credentials=[],
            job_intent_options=[],
        ),
        facet_version=1,
        lexicon_version=5,
        total_work_months=None,
        work_evidence=[],
    )


def target(label, field):
    return {
        "label": label,
        "concept_code": None,
        "evidence": {"field": field, "quote": label},
    }


class KBProjectionTests(unittest.TestCase):
    def setUp(self):
        engine = create_engine("sqlite://")
        self.addCleanup(engine.dispose)
        self.db = self.enterContext(engine.connect())
        run = self.db.exec_driver_sql
        for name in ("position", "industry", "skill"):
            run(
                f"CREATE TABLE kb_{name} (id INTEGER PRIMARY KEY, concept_code, "
                "concept_name, aliases, state DEFAULT 1, is_deleted DEFAULT 0, "
                "skill_kind DEFAULT 'SKILL', parent_code, industry_json"
                + (", related_json)" if name != "position" else ")")
            )
        run(
            """CREATE TABLE ops_kb_mapping_occurrence (id INTEGER PRIMARY KEY,subject_type,subject_id,reference,source_field,context,path DEFAULT 'mention.raw',catalog DEFAULT 'skill',is_active DEFAULT 1,status DEFAULT 'mapped',source_hash)"""
        )
        run("""INSERT INTO kb_position (concept_code,concept_name,aliases) VALUES
            ('P','业务代表','["拓客专员","销售顾问","经理"]'),
            ('P2','营销主管','["销售顾问","业务代表"]')""")
        run("""INSERT INTO kb_industry (concept_code,concept_name,aliases,state) VALUES
            ('I','酒类','["酒业","白酒行业"]',1),
            ('I2','饮料','["饮品"]',1),
            ('R','零售业','["零售"]',1),
            ('C','餐饮','[]',1),
            ('X','检测','[]',2)""")
        run("""INSERT INTO kb_skill (concept_code,concept_name,aliases,state,skill_kind) VALUES
            ('hint','客情维护','["维护客情"]',3,'SKILL'),
            ('old','渠道开拓','[]',3,'SKILL'),
            ('generic','沟通能力','[]',3,'SKILL'),
            ('disabled','渠道开拓','[]',2,'SKILL'),
            ('blocked','接受出差','[]',3,'CONDITION'),
            ('tool','客户管理系统','["CRM"]',1,'TOOL')""")
        run("""INSERT INTO ops_kb_mapping_occurrence(subject_type,subject_id,reference,source_field,context) VALUES
            ('job',7,'hint','job_duty.28.responsibilities','客情维护'),
            ('talent',1,'hint','resume_work_experience.73.responsibilities','维护客情'),
            ('talent',1,'old','resume_work_experience.72.responsibilities','渠道开拓'),
            ('talent',1,'disabled','resume_work_experience.73.responsibilities','渠道开拓'),
            ('talent',1,'blocked','resume_work_experience.73','接受出差'),
            ('talent',1,'generic','resume_work_experience.73','沟通能力')""")
        run(
            """UPDATE kb_position SET parent_code='P2', industry_json='["I"]' WHERE concept_code='P'"""
        )
        run("""UPDATE kb_industry SET parent_code='I2' WHERE concept_code='I'""")
        self.job = SimpleNamespace(
            title="销售岗",
            duty_id=28,
            content_id=None,
            content_items=None,
            responsibilities=["开发餐饮、便利店渠道客户", "临期酒回收", "客情维护"],
        )
        self.db.commit()

    def test_retrieval_hints_cannot_resolve_a_different_job_or_override_a_fact(self):
        def lookup(kind):
            return catalog(self.db, kind)

        self.assertEqual(title_hint(lookup, "拓客专员（营销主管）"), "P")
        self.assertEqual(title_hint(lookup, "业务代表-深圳", "深圳市"), "P")
        self.assertIsNone(title_hint(lookup, "业务代表-深圳", "上海市"))
        self.assertIsNone(title_hint(lookup, "销售顾问-深圳", "深圳"))
        self.assertIsNone(title_hint(lookup, "助理（业务代表）"))
        self.assertIsNone(title_hint(lookup, "业务代表（实习）"))
        self.assertIsNone(title_hint(lookup, "业务代表"))
        original = {
            "kind": "work",
            "position": "拓客专员（营销主管）",
            "company": "示例餐饮有限公司",
        }
        work = original.copy()
        work_recall_hints(work, lookup)
        self.assertEqual(
            work,
            original | {"position_hint_code": "P", "employer_industry_hint_code": "C"},
        )
        for extra in (
            {"kind": "project"},
            {"matching": {"historical": True}},
            {"position": "外包顾问"},
            {"department": "驻场业务"},
            {"company": "示例餐饮有限公司客户方"},
            {"employer_industry_codes": ["I"]},
            {
                "matching": {
                    "industries": [
                        {"relationship": "work_industry", "name": "未归一行业"}
                    ]
                }
            },
        ):
            unit = original | extra
            work_recall_hints(unit, lookup)
            self.assertNotIn("employer_industry_hint_code", unit, extra)
        occupied = original | {"position_code": "P2"}
        work_recall_hints(occupied, lookup)
        self.assertNotIn("position_hint_code", occupied)

    def test_catalog_only_graph_is_frozen_into_job_inputs(self):
        refs = [("industry", "I"), ("position", "P")]
        graph = concept_expansions(self.db, 5, refs)
        self.assertEqual(
            graph["industry", "I"],
            [("industry", "I2", "BROADER", False), ("position", "P", "RELATED", False)],
        )
        self.assertIn(("position", "P2", "BROADER", False), graph["position", "P"])
        self.assertNotIn(("position", "P2", "EQUIVALENT", True), graph["position", "P"])
        self.assertTrue(all(not gate for _, _, _, gate in graph["position", "P"]))
        self.db.exec_driver_sql(
            "UPDATE kb_position SET state=2 WHERE concept_code='P2'"
        )
        self.assertNotIn(
            ("position", "P2", "BROADER", False),
            concept_expansions(self.db, 6, refs).get(("position", "P"), []),
        )
        self.assertIn(("position", "P"), graph)

    def test_catalog_parent_does_not_grant_position_or_skill_qualification(self):
        self.db.exec_driver_sql(
            "INSERT INTO kb_skill (concept_code,concept_name,skill_kind,parent_code) "
            "VALUES ('sheet','电子表格工具','TOOL',NULL),('excel','Excel','TOOL','sheet')"
        )
        refs = [("position", "P2"), ("skill", "sheet"), ("skill", "excel")]
        graph = concept_expansions(self.db, 5, refs)
        self.assertIn(("position", "P", "NARROWER", False), graph["position", "P2"])
        self.assertIn(("skill", "excel", "NARROWER", False), graph["skill", "sheet"])
        self.assertIn(("skill", "sheet", "BROADER", False), graph["skill", "excel"])

    def test_institution_sector_is_sourced_only_from_a_named_employer(self):
        self.db.exec_driver_sql("""INSERT INTO kb_industry (concept_code,concept_name,aliases) VALUES
            ('BI','银行业','["银行"]'),('CF','消费金融公司服务','["消费金融"]')""")
        self.db.commit()
        for company, code in (
            ("花城银行股份有限公司信用卡中心", "BI"),
            ("花城银行", "BI"),
            ("花城消费金融有限公司", "CF"),
            ("校园银行", None),
            ("花城银行服务外包有限公司", None),
            ("驻场花城银行", None),
            ("花城物业有限公司", None),
        ):
            with self.subTest(company=company):
                facts = published(
                    company=company,
                    industries=[],
                    responsibilities="处理客户投诉，并对接贷款银行",
                )
                projected = normalize_occupations(self.db, facts)
                claims = projected.occupational_facts.experiences[0].industries
                self.assertEqual(
                    [i.concept_code for i in claims], [code] if code else []
                )
                if code:
                    self.assertEqual(claims[0].evidence, company)
                    self.assertEqual(claims[0].relationship, "employer_industry")
                self.assertIs(normalize_occupations(self.db, projected), projected)
                self.assertEqual(facts.occupational_facts.experiences[0].industries, [])
        old = published(company="花城银行", industries=[], historical=True)
        self.assertIs(normalize_occupations(self.db, old), old)

    def test_inquiry_is_not_consulting_and_a_script_cannot_mask_a_separate_duty(self):
        self.db.exec_driver_sql("""INSERT INTO kb_industry (concept_code,concept_name,aliases) VALUES
            ('MC','管理咨询','["咨询"]')""")
        self.db.commit()
        self.job.responsibilities = [
            "处理客户进线咨询，解答客户疑问",
            "承接客户投诉、异议安抚跟进",
            "严守合规话术规范，做好工单、数据记录并反馈业务问题",
        ]
        job = job_hints(self.db, 8, self.job, [], [])
        self.assertEqual(job["business_refs"], [])
        self.assertEqual(
            set(job["practice_refs"]),
            {"duty:客户咨询解答", "duty:客户投诉处理", "duty:工单记录"},
        )
        episode = published(responsibilities="解答客户疑问，并处理客户意见和\n投诉")
        hints = dict(talent_hints(self.db, {1: episode}))[1]
        self.assertIn("duty:客户投诉处理", hints["practice_refs"])

    def test_unique_names_and_released_neighbors_are_shared_and_cited(self):
        header = {
            "comparison_lexicon_version": 5,
            "occupational_target": {
                "positions": [target("拓客专员", "title")],
                "industries": [
                    target("酒业", "industry_name"),
                    target("检测", "industry_name"),
                ],
                "work_content": [],
            },
        }
        job = normalize_job(self.db, header)
        self.assertEqual(job["title_concept_code"], "P")
        self.assertEqual(job["position_family_codes"], {"P2"})
        self.assertEqual(job["industry_neighbors"], {"I": {"I2"}})
        self.assertIsNone(job["occupational_target"]["industries"][1]["concept_code"])
        self.assertIsNone(header["occupational_target"]["positions"][0]["concept_code"])
        original = published()
        person = normalize_people(self.db, {1: (original, None)})[1][0]
        experience = person.occupational_facts.experiences[0]
        self.assertEqual(experience.position_code, "P")
        self.assertEqual(experience.industries[0].concept_code, "I")
        self.assertEqual(experience.industries[0].evidence, "公司所在行业为酒业")
        self.assertIsNone(original.occupational_facts.experiences[0].position_code)
        for key in ("position", "industry"):
            self.assertTrue(query_tokens(job, [])[key] & posting_tokens(person)[key])
        self.assertTrue(occupation_relevance(job, person, []))

    def test_batches_resolve_once_and_another_transaction_sees_edits(self):
        reads = []
        event.listen(
            self.db, "before_cursor_execute", lambda *args: reads.append(args[2])
        )
        person = published()
        normalize_people(self.db, {k: (person, None) for k in range(50)})
        self.assertEqual(len(reads), 2)
        positions = catalog(self.db, "position")
        self.assertEqual(positions.resolve("业务代表"), "P")
        self.assertIsNone(positions.resolve("经理"))
        self.assertIsNone(positions.resolve("销售顾问"))
        self.assertIsNone(positions.resolve("拓客专员助理"))
        self.db.exec_driver_sql(
            "UPDATE kb_position SET is_deleted=1 WHERE concept_code='P'"
        )
        self.db.commit()
        self.assertIsNone(catalog(self.db, "position").resolve("拓客专员"))
        historical = published(historical=True)
        self.assertIs(normalize_occupations(self.db, historical), historical)

    def test_duty_channels_and_products_do_not_create_an_employer_industry(self):
        job = job_hints(self.db, 7, self.job, [], [])
        self.assertEqual(
            set(job["business_refs"]), {"channel:R", "channel:C", "product:I"}
        )
        person = published(industries=[])
        candidate = dict(talent_hints(self.db, {1: person}))[1]
        self.assertEqual(set(candidate["business_refs"]), {"channel:R", "product:I"})
        self.assertFalse(person.occupational_facts.experiences[0].industries)
        other = published(
            responsibilities="不负责啤酒销售。负责酒店采购。", industries=[]
        )
        self.assertEqual(
            dict(talent_hints(self.db, {1: other}))[1]["business_refs"], []
        )
        self.assertNotIn("responsibilities", candidate["kb_evidence"][0])
        self.assertEqual(
            candidate["kb_evidence"][0]["source_field"], "resume_work_experience.73"
        )

    def test_hints_require_a_live_source_on_each_side_and_respect_opt_out(self):
        self.assertEqual(
            job_hints(self.db, 7, self.job, [], [])["skill_hint_refs"], ["hint"]
        )
        for rule in ({"label": "维护客情"}, {"concept_ref": "hint", "label": "其他"}):
            self.assertEqual(
                job_hints(self.db, 7, self.job, [], [rule])["skill_hint_refs"], []
            )
        people = {
            1: published(responsibilities="渠道开拓，维护客情，沟通能力，接受出差。"),
            2: published(),
        }
        docs = dict(talent_hints(self.db, people))
        self.assertEqual(docs[1]["skill_hints"], ["hint"])
        self.assertEqual(docs[2]["skill_hints"], [])
        for candidate in (
            published(historical=True),
            published(responsibilities="没有维护客情。"),
            published(responsibilities="负责其他任务"),
        ):
            self.assertEqual(
                dict(talent_hints(self.db, {1: candidate}))[1]["skill_hints"], []
            )

    def test_source_bound_practice_is_independent_of_review_and_never_a_title(self):
        self.job.responsibilities = ["客户拓展", "客情维护", "客户开发"]
        self.job.content_id = 45
        self.job.content_items = ["开发新客户", "销售代表"]
        job = job_hints(self.db, 7, self.job, [], [])
        self.assertEqual(job["skill_hint_refs"], ["hint"])
        self.assertEqual(
            set(job["practice_refs"]), {"duty:客户开发", "duty:客户关系维护"}
        )
        self.assertFalse(any(x["kind"] == "skill" for x in job["kb_evidence"]))
        self.assertEqual(
            {
                (x["source_field"], x["clause"])
                for x in job["kb_evidence"]
                if x["ref"] == "duty:客户开发"
            },
            {("job_duty.28", 0), ("job_duty.28", 2), ("job_work_content.45", 0)},
        )
        people = {
            1: published(responsibilities="负责开发客户。维护客情。开发新客户。"),
            2: published(responsibilities="销售代表"),
            3: published(historical=True, responsibilities="负责开发客户"),
            4: published(
                responsibilities="协助客户开发。计划拜访客户。团队负责客户维护。开发客户管理系统。"
            ),
            5: published(
                responsibilities="客户拜访数据分析。未拜访客户。客户开发由经理负责。客户开发培训。"
            ),
            6: published(
                responsibilities="维护客户档案。销售目标达成率。整理客户拜访记录。"
            ),
        }
        projected = dict(talent_hints(self.db, people))
        self.assertEqual(projected[1]["practice_refs"], job["practice_refs"])
        self.assertEqual(
            [
                x["clause"]
                for x in projected[1]["kb_evidence"]
                if x["ref"] == "duty:客户开发"
            ],
            [0, 2],
        )
        for owner in range(2, 7):
            self.assertFalse(projected[owner]["practice_refs"], owner)
        off = {"kind": "responsibility_scope", "label": "客户拓展", "use_recall": False}
        self.assertEqual(
            job_hints(self.db, 7, self.job, [off], [])["practice_refs"],
            ["duty:客户关系维护"],
        )

    def test_active_skill_scan_checks_alias_collision_opt_out_and_token_boundaries(
        self,
    ):
        self.db.exec_driver_sql("""INSERT INTO kb_skill (concept_code,concept_name,aliases,state,skill_kind) VALUES
            ('abc','线索管理','["共享线索"]',1,'TOOL'),
            ('def','跟进管理','["共享线索"]',1,'TOOL'),
            ('java','Java','[]',1,'SKILL'),
            ('travel','出差','[]',1,'CONDITION')""")
        self.db.commit()
        self.job.responsibilities = [
            "使用ＣＲＭ",
            "使用 JavaScript",
            "使用共享线索",
            "出差",
        ]
        self.job.content_id = 34
        self.job.content_items = ["使用客户管理系统维护商机"]
        data = job_hints(self.db, 7, self.job, [], [])
        self.assertEqual(
            [
                (x["ref"], x["source_field"])
                for x in data["kb_evidence"]
                if x["kind"] == "skill"
            ],
            [("tool", "job_duty.28"), ("tool", "job_work_content.34")],
        )
        for row in (
            {"label": "客户管理系统"},
            {"label": "CRM"},
            {"label": "工具", "concept_ref": "tool"},
        ):
            doc = job_hints(self.db, 7, self.job, [], [row])
            self.assertFalse(any(x["kind"] == "skill" for x in doc["kb_evidence"]))
        people = {
            1: published(responsibilities="使用crm。使用Java开发服务。"),
            2: published(
                responsibilities="使用 XCRM。使用 CRM2。JavaScript。使用共享线索。出差。"
            ),
            3: published(responsibilities="未使用 CRM。团队使用 Java。协助使用 CRM。"),
        }
        docs = dict(talent_hints(self.db, people))
        for owner, expected in ((1, ["tool", "java"]), (2, []), (3, [])):
            self.assertEqual(
                [x["ref"] for x in docs[owner]["kb_evidence"] if x["kind"] == "skill"],
                expected,
            )

    def test_approved_name_in_cited_requirement_still_needs_recall_enabled(self):
        proof = {
            "source_table": "job_qualification",
            "source_id": 82,
            "field": "items",
            "quote": "熟练使用 CRM",
        }
        term = {
            "kind": "tool",
            "label": "客户管理系统",
            "catalog": "skill",
            "evidence": [proof],
        }
        for condition, expected in (
            (term, ["tool"]),
            (dict(term, label="熟练掌握CRM系统"), ["tool"]),
            (dict(term, enabled=False), []),
            (dict(term, use_recall=False), []),
            (dict(term, evidence=[]), []),
            (dict(term, evidence=[dict(proof, quote="不要求 CRM")]), []),
            (dict(term, evidence=[dict(proof, quote="使用其他工具")]), []),
        ):
            doc = job_hints(self.db, 7, self.job, [condition], [])
            self.assertEqual(
                [x["ref"] for x in doc["kb_evidence"] if x["kind"] == "skill"], expected
            )

    def test_review_sample_hidden_in_jd_needs_current_quote_and_enabled_term(self):
        self.db.exec_driver_sql("""INSERT INTO ops_kb_mapping_occurrence(subject_type,subject_id,reference,source_field,context) VALUES
            ('job',7,'tool','job_duty.28.responsibilities','CRM')""")
        self.db.commit()
        off = {"kind": "skill", "label": "掌握CRM系统", "use_recall": False}
        for line, requirements, expected in (
            ("掌握 CRM", [], ["tool"]),
            ("掌握 CRM", [off], []),
            ("掌握 CRM2", [], []),
            ("不要求 CRM", [], []),
            ("使用其他工具", [], []),
        ):
            self.job.responsibilities = ["岗位职责", "开发客户", "任职要求", line]
            job = job_hints(self.db, 7, self.job, requirements, [])
            self.assertEqual(
                [x["ref"] for x in job["kb_evidence"] if x["kind"] == "skill"], expected
            )

    def test_approval_moves_source_to_standard_recall_only(self):
        run = self.db.exec_driver_sql
        run("""CREATE TABLE talent_portrait_signal (id, profile_id, profile_version, concept_code,
            catalog_type, signal_type, publish_status, is_deleted, details_json)""")
        run("""CREATE TABLE talent_portrait_evidence (id, profile_id, profile_version,
            target_id, target_kind, redacted_snippet, is_deleted)""")
        run("""INSERT INTO talent_portrait_signal VALUES
            (1,6,9,NULL,'skill','facet_fact','published',0,'{"value":"CRM","relationship":"practiced_skill"}'),
            (2,6,9,'disabled','skill','facet_fact','published',0,'{"value":"渠道开拓","relationship":"practiced_skill"}')""")
        run("""INSERT INTO talent_portrait_evidence VALUES
            (1,6,9,1,'signal','使用 CRM',0), (2,6,9,2,'signal','渠道开拓',0)""")
        self.db.commit()
        facts = published()
        projections = {
            "candidate_rows": [
                {
                    "id": 1,
                    "version": 1,
                    "retention_until": None,
                    "next_recheck_on": None,
                }
            ],
            "current_publications": {
                1: {
                    "profile_id": 6,
                    "profile_version": 9,
                    "published_resume_id": 55,
                    "published_resume_revision": 3,
                    "source_manifest": {"sources": [{"resume_id": 55}]},
                }
            },
            "read_match_facts_batch": {(6, 9): facts},
            "read_published_demographics_batch": {},
            "_visible_profiles": {1: ("测试", RecommendationProfileSummary())},
            "published_labels_batch": {},
        }
        for name, result in projections.items():
            self.enterContext(patch.object(es_talents, name, return_value=result))
        before = es_talents.talent_documents(self.db, [1], date.today())[1]
        self.assertEqual(before["skill_hints"], ["hint"])
        self.assertEqual(before["skills"], ["tool"])
        self.assertFalse(approved_skill_refs(self.db, [], job_id=7))
        run("UPDATE kb_skill SET state=1 WHERE concept_code='hint'")
        self.db.commit()
        after = es_talents.talent_documents(self.db, [1], date.today())[1]
        self.assertEqual(after["skill_hints"], [])
        self.assertEqual(after["skills"], ["hint", "tool"])
        self.assertEqual(after["practiced_skills"], ["tool"])
        self.assertEqual(approved_skill_refs(self.db, [], job_id=7), ["hint"])
        self.assertEqual(after["facts"], before["facts"])
        job = job_hints(self.db, 7, self.job, [], [])
        self.assertFalse(job["skill_hint_refs"])
        self.assertEqual(
            [x["ref"] for x in job["kb_evidence"] if x["kind"] == "skill"], ["hint"]
        )
        self.assertEqual(before["practice_refs"], after["practice_refs"])
