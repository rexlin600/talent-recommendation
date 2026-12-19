"""Follow a real file intake through the build worker and the public web reads."""

import json
import os
import unittest
from datetime import datetime
from unittest.mock import patch
from uuid import uuid4

import httpx
from pydantic import SecretStr
from sqlalchemy import delete, func, select, text, update

from app.common.enums.talent_enums import ProfileState
from app.common.util.resume_mapping_util import parse_structured_profile
from app.models.talent import (
    talent_portrait,
    talent_portrait_evidence,
    talent_portrait_finding,
    talent_portrait_signal,
    talent_portrait_supplement,
)
from app.services.talent.profile.risk import (
    CAREER_OVERLAP_KEY,
    EDUCATION_OVERLAP_KEY,
    RISK_CHECKS,
    RULE_VERSION,
    TIMELINE_RISK_PRODUCERS,
)
from tests import test_resume_workflow


@unittest.skipUnless(
    os.getenv("RESUME_WORKFLOW_TEST_URL"), "Requires isolated MySQL and MinIO"
)
class ProfileLifecycleTests(unittest.TestCase):
    fixture = test_resume_workflow.ResumeWorkflowTests
    setUpClass = classmethod(fixture.setUpClass.__func__)
    delete_test_bucket = classmethod(fixture.delete_test_bucket.__func__)
    setUp = fixture.setUp
    envelope = fixture.envelope
    parse = fixture.parse
    wait_for = fixture.wait_for
    detail = fixture.detail

    def delete_catalog_fixtures(self, positions, industries, skills=()):
        # This suite shares an isolated database across runs. Remove only
        # the rows inserted by the individual test after its transaction commits.
        with self.engine.begin() as conn:
            for table, codes in (
                ("kb_position", positions),
                ("kb_industry", industries),
                ("kb_skill", skills),
            ):
                if codes:
                    conn.execute(
                        text(f"DELETE FROM {table} WHERE concept_code = :code"),
                        [{"code": code} for code in codes],
                    )

    def test_intake_stores_facts_and_talent_build_interprets_vocational_evidence(
        self,
    ):
        from app.common.constants.resume_constants import SEMANTIC_OCCURRENCE_PREFIX
        from app.common.util.resume_mapping_util import mapping_instruction
        from app.models.knowledge import ops_kb_mapping_occurrence
        from app.models.resume import resume_archive_state, resume_parse_snapshot
        from app.prompts.talent import read_prompt as portrait_prompt
        from app.services.resume.cloud import CloudResume
        from app.services.resume.parsing import Parser
        from app.services.talent.profile.assistance import ProfileAssistanceService
        from app.services.talent.profile.worker import ProfileWorker

        terms = {
            "智慧仓储试验": ("HY0000987641", "direct_business", 0.88),
            "智慧诊疗试验": ("HY0000987642", "customer_industry", 0.78),
            "特种农艺机器人": (None, "project_context", 0.87),
        }
        with self.engine.begin() as conn:
            conn.execute(
                text(
                    "INSERT INTO kb_industry (concept_code, concept_name) VALUES (:code, :name)"
                ),
                [
                    {"code": values[0], "name": name}
                    for name, values in terms.items()
                    if values[0]
                ],
            )
            conn.execute(
                text(
                    "INSERT INTO kb_position "
                    "(concept_code, concept_name, industry_json, parent_code, level_no) VALUES "
                    "('ZW0000987640', '智能仓储岗位', JSON_ARRAY('HY0000987641'), NULL, 1), "
                    "('ZW0000987641', '仓储试验专员', JSON_ARRAY('HY0000987641'), 'ZW0000987640', 2)"
                ),
            )
            conn.execute(
                text(
                    "INSERT INTO kb_skill (concept_code, concept_name, skill_kind) "
                    "VALUES ('SKDELIVERY01', '验收核对台', 'TOOL')"
                ),
            )
        self.addCleanup(
            self.delete_catalog_fixtures,
            ("ZW0000987641", "ZW0000987640"),
            ("HY0000987641", "HY0000987642"),
            ("SKDELIVERY01",),
        )
        settings = self.settings.model_copy(
            update={
                "dashscope_api_key": SecretStr("mock-dashscope"),
                "resume_parser_cloud_enabled": True,
            }
        )
        mapping_calls, portrait_calls = [], []
        company, title = "画像验收企业", "项目专员"
        work = (
            "负责智慧仓储试验。服务智慧诊疗试验客户。参与特种农艺机器人项目联调。"
            "我用验收核对台核对出库单。"
        )
        email = f"{uuid4().hex}@example.invalid"
        source = (
            f"姓名：画像验收\n电子邮箱：{email}\n工作经历\n{company}｜{title}\n{work}"
        )

        def response(reply):
            return httpx.Response(
                200,
                json={"choices": [{"message": {"content": json.dumps(reply)}}]},
            )

        def request_message(request):
            system, user = json.loads(request.content)["messages"]
            return system["content"], json.loads(user["content"])

        def mapping_provider(request):
            prompt, payload = request_message(request)
            self.assertEqual(prompt, mapping_instruction())
            self.assertEqual(payload["sourceText"].strip(), source)
            mapping_calls.append("struct_mapping")
            return response(
                {
                    "profile": {
                        "basic": {"name": "画像验收"},
                        "contacts": [{"contactType": 2, "value": email}],
                        "work": [
                            {
                                "companyName": company,
                                "positionTitle": title,
                                "workContent": work,
                            }
                        ],
                    },
                    "evidence": [
                        {"field": "basic.name", "quote": "姓名：画像验收"},
                        {
                            "field": "contacts.0.contactType",
                            "quote": f"电子邮箱：{email}",
                        },
                        {"field": "contacts.0.value", "quote": f"电子邮箱：{email}"},
                        {"field": "work.0.companyName", "quote": company},
                        {"field": "work.0.positionTitle", "quote": title},
                        {"field": "work.0.workContent", "quote": work},
                    ],
                    "multiplePeople": False,
                    "notResume": False,
                }
            )

        parser = Parser(settings, self.engine)
        parser.cloud = CloudResume(
            settings, self.engine, transport=httpx.MockTransport(mapping_provider)
        )
        with patch.object(self.service, "parser", parser):
            (item,) = self.fixture.upload(
                self, [("fact-intake.txt", source.encode(), "text/plain")]
            )["items"]
            (doc,) = self.parse([item["resumeId"]])
            if doc["talentId"] is None:
                doc = self.fixture.confirm(self, doc)
        resume_id, owner = int(doc["id"]), int(doc["talentId"])
        self.assertEqual(mapping_calls, ["struct_mapping"])
        self.assertEqual(portrait_calls, [])
        with self.engine.connect() as conn:
            snapshot, snapshot_id = conn.execute(
                select(
                    resume_archive_state.c.portrait_knowledge_snapshot,
                    resume_archive_state.c.profile_parse_task_id,
                ).where(resume_archive_state.c.resume_id == resume_id)
            ).one()
            parsed = conn.scalar(
                select(resume_parse_snapshot.c.parsed_json).where(
                    resume_parse_snapshot.c.id == snapshot_id
                )
            )
            occurrence = ops_kb_mapping_occurrence.c
            pending = conn.execute(
                select(
                    occurrence.original, occurrence.status, occurrence.source_field
                ).where(
                    occurrence.subject_type == "resume",
                    occurrence.subject_id == resume_id,
                    occurrence.path.startswith(SEMANTIC_OCCURRENCE_PREFIX),
                    occurrence.is_active == 1,
                )
            ).all()
        self.assertEqual(pending, [])
        self.assertNotIn("semantic", snapshot)
        self.assertNotIn("experience_classification", snapshot["knowledge"])
        self.assertTrue(
            all(
                "practice_skill_codes" not in fields
                for fields in snapshot["catalog_fields"][
                    "resume_work_experience"
                ].values()
            )
        )
        self.assertNotIn("semanticCandidates", parsed)
        self.assertEqual(parsed["profile"]["work"][0]["position_title"], title)
        self.assertEqual(parsed["profile"]["work"][0]["work_content"], work)

        def portrait_provider(request):
            prompt, payload = request_message(request)
            if prompt == portrait_prompt("experience"):
                portrait_calls.append("experience")
                (episode,) = payload["experiences"]
                self.assertNotIn(email, json.dumps(payload))
                original = next(
                    item
                    for item in episode["evidence"]
                    if item.get("origin") == "original"
                    and "智慧仓储试验" in item["quote"]
                )
                return response(
                    {
                        "experiences": [
                            {
                                "experienceRef": episode["experienceRef"],
                                "candidates": [
                                    *[
                                        {
                                            "catalog": "industry",
                                            "rawTerm": name,
                                            "lookupTerm": name,
                                            "relation": term[1],
                                            "evidenceIds": [original["id"]],
                                            "basis": "本段原文保留了本人业务、服务客户及项目场景。",
                                            "confidence": 0.99,
                                        }
                                        for name, term in terms.items()
                                    ],
                                    {
                                        "catalog": "position",
                                        "lookupTerm": "仓储试验专员",
                                        "relation": "owned_role",
                                        "evidenceIds": [original["id"]],
                                        "basis": "职责包含本人负责仓储试验。",
                                        "confidence": 0.99,
                                    },
                                    {
                                        "catalog": "skill",
                                        "rawTerm": "验收核对台",
                                        "lookupTerm": "验收核对台",
                                        "relation": "practiced_skill",
                                        "evidenceIds": [original["id"]],
                                        "basis": "本人使用工具核对出库单。",
                                        "relevance": 0.96,
                                        "confidence": 0.99,
                                        "skillKind": "TOOL",
                                        "usage": "resume_performed",
                                        "polarity": "positive",
                                    },
                                ],
                            }
                        ]
                    }
                )
            if payload.get("task") in {"business", "skills"}:
                return response(
                    {
                        "episodes": [
                            {"episodeRef": e["episodeRef"], "items": []}
                            for e in payload["episodes"]
                        ]
                    }
                )
            self.fail(f"不应调用本案例之外的模型提示词：{prompt[:30]}")

        assistance = ProfileAssistanceService(
            settings, transport=httpx.MockTransport(portrait_provider)
        )
        worker = ProfileWorker(self.engine, "test", assistance=assistance)
        self.publish_owner(worker, owner)
        portrait_url = f"/v1/talent-portraits/{owner}"
        portrait = self.envelope(self.client.get(portrait_url))
        self.assertEqual(portrait["state"], ProfileState.AVAILABLE)
        self.assertEqual(portrait_calls, ["experience"])
        self.assertIsNone(portrait["modelAssistance"])
        evidence = self.envelope(self.client.get(f"/v1/talents/{owner}/evidence"))
        (review,) = evidence["modelAssistance"]["items"]
        self.assertEqual(review["category"], "catalog_mapping")
        self.assertIn("特种农艺机器人", review["title"])
        self.assertEqual(review["evidence"][0]["resumeId"], str(resume_id))
        self.assertIn("特种农艺机器人", review["evidence"][0]["snippet"])
        (published,) = portrait["occupationalFacts"]["experiences"]
        self.assertEqual(published["position"], "项目专员")
        (position,) = published["positionCandidates"]
        self.assertIsNone(position["conceptCode"])
        self.assertEqual(position["name"], title)
        self.assertEqual(position["evidence"][0]["basis"], "unclassified")
        self.assertEqual(
            {
                (
                    item["conceptCode"],
                    item["relationship"],
                    item["confidence"],
                )
                for item in published["industryCandidates"]
                if item["conceptCode"] in {"HY0000987641", "HY0000987642"}
            },
            {values for values in terms.values() if values[0]},
        )
        for lane in ("industryCandidates", "positionCandidates"):
            for item in published[lane]:
                self.assertNotIn("relevance", item)
                self.assertNotIn("weight", item)
        self.assertEqual(
            {
                item["conceptCode"]: item["evidence"][0]["confidence"]
                for item in portrait["tags"]
                if item.get("conceptCode") in {"HY0000987641", "HY0000987642"}
            },
            {"HY0000987641": 0.88, "HY0000987642": 0.78},
        )
        with self.engine.connect() as conn:
            self.assertEqual(
                conn.scalar(
                    select(resume_archive_state.c.portrait_knowledge_snapshot).where(
                        resume_archive_state.c.resume_id == resume_id
                    )
                ),
                snapshot,
            )
            signal, profile = talent_portrait_signal.c, talent_portrait.c
            stored = {
                code: (relevance, float(confidence))
                for code, relevance, confidence in conn.execute(
                    select(signal.concept_code, signal.relevance, signal.confidence)
                    .join(talent_portrait, signal.profile_id == profile.id)
                    .where(
                        profile.talent_id == owner,
                        signal.catalog_type == "industry",
                        signal.method == "LLM",
                    )
                )
            }
            capabilities = set(
                conn.scalars(
                    select(signal.concept_code)
                    .join(talent_portrait, signal.profile_id == profile.id)
                    .where(profile.talent_id == owner, signal.catalog_type == "skill")
                )
            )
        self.assertEqual(
            stored, {"HY0000987641": (None, 0.88), "HY0000987642": (None, 0.78)}
        )
        self.assertIn("SKDELIVERY01", capabilities)

        with self.engine.connect() as conn:
            profile_columns = conn.execute(
                select(
                    talent_portrait.c.source_manifest, talent_portrait.c.build_meta
                ).where(talent_portrait.c.talent_id == owner)
            ).one()
        self.assertNotIn("talent_semantics", profile_columns.source_manifest)
        self.assertNotIn("特种农艺机器人", stored)
        self.assertTrue(profile_columns.build_meta["model_catalog_digest"])

    def test_date_sensitive_risks_are_rechecked_without_editing_sources(self):
        from app.services.talent.profile.worker import ProfileWorker

        _, owner = self.intake(
            work=[
                {
                    "companyName": "未来任职测试公司",
                    "positionTitle": "设备工程师",
                    "startDate": "2026-12-04",
                    "startPrecision": 3,
                    "isOngoing": True,
                }
            ],
            certificates=[
                {"certificateName": "测试职业资格", "validUntil": "2026-12-03"}
            ],
        )
        _, control = self.intake(certificates=[])
        worker = ProfileWorker(self.engine, "test")

        def get(owner_id):
            return self.envelope(self.client.get(f"/v1/talent-portraits/{owner_id}"))

        def checks(profile):
            return {
                rule["key"]: rule["status"]
                for rule in profile["riskAssessment"]["checks"]
            }

        clock = "app.services.talent.profile.worker.database_now"
        with patch(clock, return_value=datetime(2026, 12, 3, 12)):
            worker.build(200)
        before, control_version = get(owner), get(control)["profileVersion"]
        self.assertEqual(checks(before)["ongoing_date_conflict"], "triggered")
        self.assertEqual(checks(before)["certificate_expired"], "not_triggered")

        with patch(clock, return_value=datetime(2026, 12, 4, 12)):
            worker.build(200)
            after = get(owner)
            worker.build(200)
        self.assertEqual(after["profileVersion"], before["profileVersion"] + 1)
        self.assertEqual(get(owner)["profileVersion"], after["profileVersion"])
        self.assertEqual(get(control)["profileVersion"], control_version)
        self.assertEqual(checks(after)["ongoing_date_conflict"], "not_triggered")
        self.assertEqual(checks(after)["certificate_expired"], "triggered")

    def test_rules_publish_when_conditional_model_response_is_malformed(self):
        from app.services.talent.profile.assistance import ProfileAssistanceService
        from app.services.talent.profile.worker import ProfileWorker

        account = "wxCandidate_17"
        original = f"使用SQL核对交易流水，联络渠道{account}。"
        resume_id, owner = self.intake(
            work=[
                {
                    "companyName": "合成公司",
                    "positionTitle": "数据库工程师",
                    "responsibilities": original,
                }
            ],
            contacts=[
                {"contactType": 2, "value": f"{uuid4().hex}@example.invalid"},
                {"contactType": 3, "value": account},
            ],
        )
        requests = []

        def provider(request):
            requests.append(request.content)
            return httpx.Response(200, json={"choices": [{"message": None}]})

        settings = self.settings.model_copy(
            update={"dashscope_api_key": SecretStr("test")}
        )
        assistance = ProfileAssistanceService(
            settings, transport=httpx.MockTransport(provider)
        )
        worker = ProfileWorker(self.engine, "test", assistance=assistance)
        self.publish_owner(worker, owner)
        path = f"/v1/talent-portraits/{owner}"
        result = self.envelope(self.client.get(path))
        self.assertEqual(result["state"], ProfileState.AVAILABLE)
        self.assertEqual(
            self.detail(str(resume_id))["profile"]["work"][0]["responsibilities"],
            original,
        )
        self.assertEqual(len(requests), 1)
        self.assertTrue(all(account.encode() not in payload for payload in requests))
        evidence = self.envelope(self.client.get(f"/v1/talents/{owner}/evidence"))
        suggestions = evidence["modelAssistance"]
        statuses = {run["task"]: run["status"] for run in suggestions["runs"]}
        self.assertEqual(
            statuses,
            {"experience": "unavailable", "conflicts": "insufficient"},
        )
        self.assertEqual(suggestions["items"], [])
        self.assertTrue(result["strengths"])
        with self.engine.connect() as conn:
            meta = conn.scalar(
                select(talent_portrait.c.build_meta).where(
                    talent_portrait.c.talent_id == owner
                )
            )
        self.assertEqual(meta["model_signature"], worker.model_signature)
        self.assertNotIn("items", meta["model_assistance"])

    def test_rule_ranked_strengths_are_published_in_the_same_order_in_both_reads(
        self,
    ):
        from app.services.talent.profile.assistance import ProfileAssistanceService
        from app.services.talent.profile.worker import ProfileWorker

        _, owner = self.intake(
            work=[
                {
                    "companyName": "合成公司",
                    "responsibilities": "核对交易流水。维护退款台账。编制月度回款表。",
                }
            ]
        )

        def provider(request):
            messages = json.loads(request.content)["messages"]
            payload = json.loads(messages[1]["content"])
            (episode,) = payload["experiences"]
            reply = {
                "experiences": [
                    {"experienceRef": episode["experienceRef"], "candidates": []}
                ]
            }
            return httpx.Response(
                200, json={"choices": [{"message": {"content": json.dumps(reply)}}]}
            )

        path = f"/v1/talent-portraits/{owner}"
        self.publish_owner(ProfileWorker(self.engine, "test"), owner)
        previous = self.envelope(self.client.get(path))
        self.assertEqual(previous["strengths"][0]["title"], "具备核对交易流水经验")
        settings = self.settings.model_copy(
            update={"dashscope_api_key": SecretStr("test")}
        )
        assistance = ProfileAssistanceService(
            settings, transport=httpx.MockTransport(provider)
        )
        self.publish_owner(
            ProfileWorker(self.engine, "test", assistance=assistance), owner
        )
        result = self.envelope(self.client.get(path))
        self.assertEqual(result["strengths"], previous["strengths"])
        listed = self.envelope(self.client.get(f"/v1/talents?q={owner}"))["list"][0]
        self.assertEqual(
            listed["profileHighlights"],
            [item["title"] for item in result["strengths"][:2]],
        )

    def publish_owner(self, worker, owner):
        state, staged = worker._stage(owner)
        self.assertEqual(state, "staged")
        self.assertEqual(worker._publish(staged, worker._generate(staged)), "published")

    def intake(self, work=None, **additional_profile):
        marker = uuid4().hex
        profile = {
            "basic": {"name": "画像验收"},
            "contacts": [{"contactType": 2, "value": f"{marker}@example.invalid"}],
            "skills": [{"skillType": 1, "skillName": "SQL", "proficiencyCode": 3}],
            "work": work
            or [
                {
                    "companyName": "合成公司",
                    "positionTitle": "数据库工程师",
                    "responsibilities": "使用SQL核对交易流水。",
                    "workAchievements": "对账由两天缩短为三小时。",
                }
            ],
            "certificates": [
                {
                    "certificateName": "合成测试资格",
                    "validUntil": "2020-01-01",
                }
            ],
        } | additional_profile
        outcome = parse_structured_profile(profile)
        (item,) = self.fixture.upload(
            self,
            [("talent-profile-fixture.txt", outcome.raw_text.encode(), "text/plain")],
        )["items"]
        # Exercise supported intake and the real archive worker while keeping
        # extraction/mapping deterministic for these portrait tests.
        with patch.object(self.service.parser, "parse", return_value=outcome):
            (doc,) = self.parse([item["resumeId"]])
        if doc["talentId"] is None:
            doc = self.fixture.confirm(self, doc)
        self.assertIsNotNone(doc["talentId"])
        return int(doc["id"]), int(doc["talentId"])

    def test_occupational_facts_publish_with_the_current_resume_revision(self):
        from app.services.talent.profile.worker import ProfileWorker

        doc, owner = self.intake(
            work=[
                {
                    "companyName": "示例设备公司",
                    "positionTitle": "设备工程师",
                    "industryName": "新能源",
                    "employmentType": 1,
                    "startDate": "2024-01-01",
                    "endDate": "2024-12-31",
                    "startPrecision": 3,
                    "endPrecision": 3,
                    "workContent": "面向医疗行业客户",
                }
            ],
            certificates=[
                {
                    "certificateName": "机动车驾驶证",
                    "credentialScope": "准驾车型 C1",
                    "validityNote": "长期有效",
                }
            ],
            intents=[
                {
                    "expectedTitle": "设备技术员",
                    "isPrimary": True,
                    "workArrangement": "远程可协商",
                    "preferenceNote": "只考虑白班",
                    "availableOn": "2027-01-10",
                    "reportedOn": "2026-12-01",
                },
                {"expectedTitle": "设备销售"},
            ],
        )
        worker = ProfileWorker(self.engine, "test")
        path = f"/v1/talent-portraits/{owner}"

        def publish():
            worker.build(200)
            return self.envelope(self.client.get(path))["occupationalFacts"]

        facts = publish()
        experience = facts["experiences"][0]
        self.assertEqual(experience["source"]["resumeId"], str(doc))
        self.assertEqual(
            experience["source"]["revision"], self.detail(str(doc))["revision"]
        )
        self.assertEqual(
            {industry["relationship"] for industry in experience["industries"]},
            {"work_industry", "customer_industry"},
        )
        self.assertEqual(facts["industryDurations"][0]["minMonths"], 12)
        self.assertEqual(len(facts["industryDurations"]), 1)
        credential = facts["credentials"][0]
        self.assertEqual(credential["licenseClasses"], ["C1"])
        self.assertEqual(credential["verificationStatus"], "unverified")
        intent, alternative = facts["jobIntentOptions"]
        self.assertEqual(intent["preferenceNote"], "只考虑白班")
        self.assertEqual(intent["availableOn"], "2027-01-10")
        self.assertEqual(intent["reportedOn"], "2026-12-01")
        self.assertIsNone(alternative["isPrimary"])
        self.assertIsNone(alternative["workArrangement"])
        with self.engine.connect() as connection:
            p = talent_portrait.c
            manifest, revision, resume_id = connection.execute(
                select(
                    p.source_manifest,
                    p.published_resume_revision,
                    p.published_resume_id,
                ).where(p.talent_id == owner)
            ).one()
        self.assertEqual(
            (resume_id, revision),
            (doc, experience["source"]["revision"]),
        )
        self.assertIn({"resume_id": doc, "revision": revision}, manifest["sources"])
        self.assertNotIn("occupational_facts", manifest)

        before = self.detail(str(doc))
        before["profile"]["certificates"][0]["validityNote"] = "已吊销"
        self.fixture.save(self, str(doc), before["revision"], before["profile"])
        self.assertIsNone(self.envelope(self.client.get(path))["occupationalFacts"])
        updated = publish()["credentials"][0]
        self.assertEqual(updated["validityStatus"], "revoked")
        self.assertGreater(
            updated["source"]["revision"], experience["source"]["revision"]
        )

    def test_project_industry_does_not_assign_industry_to_its_parent_work(self):
        from app.services.talent.profile.worker import ProfileWorker

        with self.engine.begin() as connection:
            connection.execute(
                text("""
                INSERT INTO kb_industry (concept_code, concept_name, source, aliases, state)
                VALUES ('HY0000903900', '微雾设备制造', 10, JSON_ARRAY('微雾制造'), 1)
            """)
            )
            connection.execute(
                text("""
                INSERT INTO kb_position (concept_code, concept_name, aliases, industry_json, parent_code, level_no)
                VALUES
                    ('ZW0000903902', '微雾设备岗位', JSON_ARRAY(), JSON_ARRAY('HY0000903900'), NULL, 1),
                    ('ZW0000903901', '微雾设备工程师', JSON_ARRAY('微雾设施调试员'), JSON_ARRAY('HY0000903900'), 'ZW0000903902', 2)
            """)
            )
        self.addCleanup(
            self.delete_catalog_fixtures,
            ("ZW0000903901", "ZW0000903902"),
            ("HY0000903900",),
        )
        doc, owner = self.intake(
            work=[
                {
                    "companyName": "示例设备企业",
                    "positionTitle": "微雾设施调试员",
                    "startDate": "2024-01-01",
                    "endDate": "2024-12-31",
                    "startPrecision": 3,
                    "endPrecision": 3,
                }
            ],
            projects=[
                {
                    "workIndex": 0,
                    "projectName": "微雾产线改造",
                    "roleName": "微雾设施调试员",
                    "projectContent": "项目领域：微雾设备制造。负责设备调试。",
                }
            ],
        )
        worker = ProfileWorker(self.engine, "test")
        worker.build(200)
        portrait = self.envelope(self.client.get(f"/v1/talent-portraits/{owner}"))
        facts = portrait["occupationalFacts"]
        work, project = facts["experiences"]
        for experience in (work, project):
            self.assertEqual(experience["source"]["resumeId"], str(doc))
            self.assertEqual(
                experience["positionCandidates"][0]["conceptCode"], "ZW0000903901"
            )
        (work_industry,) = work["industryCandidates"]
        self.assertIsNone(work_industry["conceptCode"])
        self.assertEqual(work_industry["name"], "待确认行业")
        self.assertEqual(
            project["industryCandidates"][0]["conceptCode"], "HY0000903900"
        )
        self.assertEqual(project["parentWork"]["recordId"], work["source"]["recordId"])
        self.assertEqual(facts["industryDurations"], [])
        with self.engine.connect() as connection:
            s, p = talent_portrait_signal.c, talent_portrait.c
            codes = connection.scalars(
                select(s.concept_code)
                .join(talent_portrait, p.id == s.profile_id)
                .where(
                    p.talent_id == owner,
                    s.scope_key
                    == (
                        f"{doc}/resume_project_experience/{project['source']['recordId']}"
                    ),
                )
            ).all()
        self.assertIn("HY0000903900", codes)

    def test_risk_evidence_and_directory_follow_source_edit_and_rebuild(self):
        from app.services.talent.profile.worker import ProfileWorker

        work = [
            {
                "companyName": "甲公司",
                "positionTitle": "工程师",
                "startDate": "2022-01-01",
                "endDate": "2022-06-01",
                "startPrecision": 2,
                "endPrecision": 2,
            },
            {
                "companyName": "乙公司",
                "positionTitle": "工程师",
                "startDate": "2023-01-01",
                "endDate": "2024-02-01",
                "startPrecision": 2,
                "endPrecision": 2,
            },
        ]
        doc, owner = self.intake(work)
        worker = ProfileWorker(self.engine, "test")
        path = f"/v1/talents/{owner}"

        def directory():
            return self.envelope(self.client.get(f"/v1/talents?q={owner}"))["list"][0]

        def publish():
            for _ in range(12):
                worker.build(20)
                data = self.envelope(self.client.get(f"/v1/talent-portraits/{owner}"))
                if data["state"] == 2 and data["riskAssessment"]:
                    return data
            self.fail("Eight-dimensional profile did not publish")

        def gap(data):
            return next(
                check
                for check in data["riskAssessment"]["checks"]
                if check["key"] == "employment_gap"
            )

        first = publish()
        self.assertEqual(gap(first)["status"], "triggered")
        self.assertEqual(len(gap(first)["items"][0]["evidence"]), 2)
        listing = directory()
        self.assertEqual(len(listing["profileFacets"]), 7)
        self.assertIn(gap(first)["label"], listing["profileRiskSummary"]["labels"])
        self.assertEqual(len(first["riskAssessment"]["checks"]), len(RISK_CHECKS))
        first_expiry = next(
            check
            for check in first["riskAssessment"]["checks"]
            if check["key"] == "certificate_expired"
        )
        self.assertEqual(first_expiry["status"], "triggered")
        self.assertIn(first_expiry["label"], listing["profileRiskSummary"]["labels"])
        with self.engine.connect() as connection:
            f, p = talent_portrait_finding.c, talent_portrait.c
            verdict = connection.scalar(
                select(f.verdict)
                .join(talent_portrait, p.id == f.profile_id)
                .where(
                    p.talent_id == owner,
                    f.finding_type == 3,
                    f.finding_code == "certificate_expired",
                )
            )
        self.assertEqual(verdict, "triggered")
        self.assertIsNone(self.envelope(self.client.get(path))["profileRiskSummary"])
        evidence = self.envelope(self.client.get(f"{path}/evidence"))
        self.assertEqual(evidence["riskAssessment"], first["riskAssessment"])
        self.assertNotIn("occupationalFacts", evidence)

        # Rebuilding with the same sources keeps the version and the same verdicts.
        before = self.detail(str(doc))
        self.assertEqual(first["profileVersion"], 1)
        self.assertEqual(before["profile"]["work"][1]["startDate"], "2023-01-01")
        updated = before["profile"]
        updated["work"][1]["startDate"] = "2022-12-01"
        updated["certificates"][0]["validUntil"] = "2099-12-31"
        self.fixture.save(self, str(doc), before["revision"], updated)
        latest = publish()
        self.assertEqual(latest["profileVersion"], 2)
        self.assertEqual(gap(latest)["status"], "not_triggered")
        self.assertNotIn(
            gap(latest)["label"], directory()["profileRiskSummary"]["labels"]
        )
        self.assertNotIn(
            first_expiry["label"], directory()["profileRiskSummary"]["labels"]
        )

    def test_timeline_overlap_persists_both_evidence_rows_and_reads_legacy_publications(
        self,
    ):
        from app.services.talent.profile.worker import ProfileWorker

        def period(start, end):
            return {
                "startDate": start,
                "endDate": end,
                "startPrecision": 2,
                "endPrecision": 2,
            }

        _, owner = self.intake(
            [
                {
                    "companyName": "合成实习单位",
                    "positionTitle": "助理",
                    "employmentType": 3,
                    **period("2020-01-01", "2020-06-01"),
                },
                {
                    "companyName": "合成全职甲",
                    "positionTitle": "工程师",
                    "employmentType": 1,
                    **period("2023-03-01", "2024-05-01"),
                },
                {
                    "companyName": "合成全职乙",
                    "positionTitle": "工程师",
                    "employmentType": 1,
                    **period("2023-08-01", "2024-03-01"),
                },
            ],
            education=[
                {"schoolName": "合成院校甲", **period("2019-09-01", "2022-06-01")},
                {"schoolName": "合成院校乙", **period("2019-09-01", "2022-07-01")},
            ],
        )
        self.publish_owner(ProfileWorker(self.engine, "test"), owner)
        profile = self.envelope(self.client.get(f"/v1/talent-portraits/{owner}"))
        listed = self.envelope(self.client.get(f"/v1/talents?q={owner}"))["list"][0]
        checks = {item["key"]: item for item in profile["riskAssessment"]["checks"]}
        for key, expected in ((EDUCATION_OVERLAP_KEY, 1), (CAREER_OVERLAP_KEY, 2)):
            self.assertEqual(
                (checks[key]["status"], len(checks[key]["items"])),
                ("triggered", expected),
            )
            self.assertIn(checks[key]["label"], listed["profileRiskSummary"]["labels"])
        self.assertTrue(
            any(
                item["code"] == "OVERLAPPING_FULL_TIME"
                for item in checks["date_conflict"]["items"]
            )
        )
        f, e = talent_portrait_finding.c, talent_portrait_evidence.c
        p = talent_portrait.c
        with self.engine.begin() as c:
            profile_id = c.scalar(select(p.id).where(p.talent_id == owner))
            stored = c.execute(
                select(f.id, f.verdict, func.count(e.id))
                .join(
                    talent_portrait_evidence,
                    (e.target_id == f.id)
                    & (e.target_kind == "finding")
                    & (e.profile_version == f.profile_version),
                )
                .where(
                    f.profile_id == profile_id,
                    f.finding_type == 2,
                    f.verdict.in_(TIMELINE_RISK_PRODUCERS),
                )
                .group_by(f.id, f.verdict)
            ).all()
            self.assertCountEqual(
                [(row.verdict, row[2]) for row in stored],
                [
                    (EDUCATION_OVERLAP_KEY, 2),
                    (CAREER_OVERLAP_KEY, 2),
                    (CAREER_OVERLAP_KEY, 2),
                ],
            )
            new_findings = select(f.id).where(
                f.profile_id == profile_id,
                f.producer_key.in_(TIMELINE_RISK_PRODUCERS.values()),
            )
            c.execute(
                delete(talent_portrait_evidence).where(
                    e.profile_id == profile_id,
                    e.target_kind == "finding",
                    e.target_id.in_(new_findings),
                )
            )
            c.execute(
                delete(talent_portrait_finding).where(
                    f.profile_id == profile_id,
                    f.producer_key.in_(TIMELINE_RISK_PRODUCERS.values()),
                )
            )
        legacy = self.envelope(self.client.get(f"/v1/talent-portraits/{owner}"))
        legacy_listed = self.envelope(self.client.get(f"/v1/talents?q={owner}"))[
            "list"
        ][0]
        self.assertEqual(legacy["profileVersion"], profile["profileVersion"])
        self.assertEqual(legacy["riskAssessment"], profile["riskAssessment"])
        self.assertEqual(
            legacy_listed["profileRiskSummary"], listed["profileRiskSummary"]
        )
        with self.engine.connect() as c:
            self.assertIsNone(
                c.scalar(
                    select(f.id).where(
                        f.profile_id == profile_id,
                        f.producer_key.in_(TIMELINE_RISK_PRODUCERS.values()),
                    )
                )
            )

    def test_retired_risk_verdict_is_hidden_in_list_and_details_until_rebuild(self):
        from app.services.talent.profile.worker import ProfileWorker

        _, owner = self.intake()
        worker = ProfileWorker(self.engine, "test")
        worker.build(100)
        p = talent_portrait.c
        with self.engine.begin() as connection:
            profile_id, meta = connection.execute(
                select(p.id, p.build_meta).where(p.talent_id == owner)
            ).one()
            connection.execute(
                update(talent_portrait)
                .where(p.talent_id == owner)
                .values(
                    generator_version="portrait-rules-8",
                    input_digest=None,
                    build_meta=meta | {"rule_versions": {"risk": "career-risk-1"}},
                )
            )
            f = talent_portrait_finding.c
            connection.execute(
                update(talent_portrait_finding)
                .where(f.profile_id == profile_id, f.finding_type == 3)
                .values(producer_key="career-risk-1")
            )
        path = f"/v1/talent-portraits/{owner}"
        before = self.envelope(self.client.get(path))
        listed = self.envelope(self.client.get(f"/v1/talents?q={owner}"))["list"][0]
        self.assertIsNone(before["riskAssessment"])
        self.assertIsNone(listed["profileRiskSummary"])
        self.assertTrue(before["dimensions"])

        worker.build(100)
        after = self.envelope(self.client.get(path))
        listed = self.envelope(self.client.get(f"/v1/talents?q={owner}"))["list"][0]
        self.assertEqual(after["riskAssessment"]["ruleVersion"], RULE_VERSION)
        self.assertNotIn("频繁跳槽", listed["profileRiskSummary"]["labels"])

    def test_unapplied_reparse_queues_revised_source_without_manual_rebuild(self):
        from app.services.talent.profile.worker import ProfileWorker

        doc, owner = self.intake()
        before = self.detail(str(doc))
        worker = ProfileWorker(self.engine, "test")

        def current_version():
            for _ in range(10):
                worker.build(20)
                data = self.envelope(self.client.get(f"/v1/talent-portraits/{owner}"))
                if data["state"] == 2:
                    return data
            self.fail("The source revision did not trigger an automatic publication")

        def stored_state():
            with self.engine.connect() as connection:
                return connection.scalar(
                    select(talent_portrait.c.state).where(
                        talent_portrait.c.talent_id == owner
                    )
                )

        self.assertEqual(current_version()["profileVersion"], 1)
        queued = self.envelope(
            self.client.post(
                f"/v1/parsing/records/{doc}/retry",
                json={
                    "purpose": "resume",
                    "expectedRevision": before["revision"],
                    "reason": "验证保留已确认档案时的画像更新",
                },
            ),
            202,
        )
        self.assertEqual(stored_state(), 6)
        # A schedule may publish between the retry and completion transactions.
        self.assertEqual(current_version()["profileVersion"], 2)
        task_id = int(queued["latestTask"]["id"])
        archive = self.service.archive
        lease = archive.claim(doc, task_id, "reparse-without-skills", 120)
        outcome = parse_structured_profile({"basic": {"name": "保留旧档案"}})
        outcome.warnings.append("本次解析缺少原先确认的技能")
        self.assertTrue(
            archive.finish(
                doc, task_id, "reparse-without-skills", lease["revision"], outcome
            )
        )
        after = self.detail(str(doc))
        self.assertEqual(after["profileParseTaskId"], before["profileParseTaskId"])
        self.assertEqual(after["profile"]["skills"], before["profile"]["skills"])
        self.assertGreater(after["revision"], queued["revision"])
        self.assertEqual(stored_state(), 6)
        newest = current_version()
        self.assertEqual(newest["profileVersion"], 3)
        skill = next(
            group for group in newest["featureGroups"] if group["key"] == "skill"
        )["items"][0]
        self.assertEqual(skill["evidence"][0]["revision"], after["revision"])

    def test_repair_partial_labels_reuses_evidence_and_checks_version(self):
        from app.services.talent.profile.assistance import ProfileAssistanceService
        from app.services.talent.profile.worker import ProfileWorker
        from tools.portrait_label_rollout import plan

        doc, owner = self.intake(
            work=[
                {
                    "companyName": "甲示例公司",
                    "positionTitle": "质检员",
                    "responsibilities": "负责仓库盘点。",
                },
                {
                    "companyName": "乙示例公司",
                    "positionTitle": "校验员",
                    "responsibilities": "负责设备校准。",
                },
            ]
        )
        settings = self.settings.model_copy(
            update={
                "talent_profile_model_enabled": True,
                "talent_profile_labels_model_enabled": True,
            }
        )
        service = ProfileAssistanceService(settings)
        worker = ProfileWorker(
            self.engine, self.settings.resume_actor, assistance=service
        )
        repairing = False
        calls = []

        def request(task, payload, max_tokens):
            if task != "labels":
                self.assertFalse(
                    repairing, "a targeted repair reran another model task"
                )
                return '{"experiences":[],"conflicts":[]}'
            rows = []
            for episode in payload["episodes"]:
                items = []
                for evidence in episode["evidence"]:
                    if (
                        payload["task"] == "skills"
                        and evidence["field"] == "responsibilities"
                    ):
                        name = evidence["text"].removeprefix("负责")
                        if name == "设备校准" and not repairing:
                            break
                        items.append([evidence["id"], "skill", name, "positive"])
                else:
                    rows.append({"episodeRef": episode["episodeRef"], "items": items})
            calls.append(
                (payload["task"], [e["episodeRef"] for e in payload["episodes"]])
            )
            return json.dumps({"episodes": rows})

        def read_edition():
            with self.engine.connect() as conn:
                p = (
                    conn.execute(
                        select(talent_portrait).where(
                            talent_portrait.c.talent_id == owner
                        )
                    )
                    .mappings()
                    .one()
                )
                signals = talent_portrait_signal.c
                names = {
                    d["name"]
                    for d in conn.scalars(
                        select(signals.details_json).where(
                            signals.profile_id == p["id"],
                            signals.profile_version == p["profile_version"],
                            signals.signal_type == "profile_label",
                            signals.is_deleted == 0,
                        )
                    )
                }
                return p, names

        with patch.object(service, "_request", side_effect=request):
            self.publish_owner(worker, owner)
            p, original = read_edition()
            version = p["profile_version"]
            self.assertIn("仓库盘点", original)
            self.assertNotIn("设备校准", original)
            old = p["build_meta"]["labels"]
            (missing,) = old["tasks"]["skills"]["missing"]
            # An existing v3 edition records r-IDs but does not yet retain
            # a layout digest or individual failed evidence ordinals.
            legacy = old | {
                "version": "experience-labels-3",
                "prompt": "7e1b0074a7eb8abe",
                "tasks": {
                    k: {"status": v["status"], "missing": v["missing"]}
                    for k, v in old["tasks"].items()
                },
            }
            del legacy["layout"]
            with self.engine.begin() as c:
                c.execute(
                    update(talent_portrait)
                    .where(talent_portrait.c.talent_id == owner)
                    .values(build_meta=p["build_meta"] | {"labels": legacy})
                )
            self.assertEqual(plan(self.engine, [doc])["items"][0]["action"], "rebuild")
            with self.engine.begin() as c:
                c.execute(
                    update(talent_portrait)
                    .where(talent_portrait.c.talent_id == owner)
                    .values(build_meta=p["build_meta"] | {"labels": old})
                )
            preview = plan(self.engine, [doc])
            self.assertEqual(preview["items"][0]["action"], "repair")
            self.assertEqual(preview["items"][0]["missing"], {"skills": 1})
            calls.clear()
            repairing = True
            self.assertEqual(
                worker.repair_labels(owner, version + 1)["status"], "changed"
            )
            self.assertFalse(calls)

            # A concurrent change while the provider is working must win.
            def concurrent_edit(*args, **kwargs):
                with self.engine.begin() as c:
                    c.execute(
                        update(talent_portrait)
                        .where(talent_portrait.c.talent_id == owner)
                        .values(state=ProfileState.UPDATE_PENDING)
                    )
                return request(*args, **kwargs)

            with patch.object(service, "_request", side_effect=concurrent_edit):
                self.assertEqual(
                    worker.repair_labels(owner, version)["status"], "changed"
                )
            same, names = read_edition()
            self.assertEqual((same["profile_version"], names), (version, original))
            self.assertEqual(same["state"], ProfileState.UPDATE_PENDING)
            with self.engine.begin() as c:
                c.execute(
                    update(talent_portrait)
                    .where(talent_portrait.c.talent_id == owner)
                    .values(state=ProfileState.AVAILABLE)
                )
            calls.clear()
            outcome = worker.repair_labels(owner, version)
            self.assertEqual(outcome["status"], "published", outcome)
            self.assertEqual(calls, [("skills", [missing])])
            current, names = read_edition()
            self.assertEqual(current["profile_version"], version + 1)
            self.assertTrue(original.issubset(names))
            self.assertIn("设备校准", names)
            meta = current["build_meta"]
            self.assertEqual(
                meta["model_assistance"], p["build_meta"]["model_assistance"]
            )
            self.assertEqual(meta["labels"]["repair"]["fromVersion"], version)
            self.assertEqual(meta["labels"]["repair"]["fromPrompt"], old["prompt"])
            self.assertEqual(
                meta["labels"]["tasks"]["skills"]["prompt"], service.label_signature()
            )
            self.assertEqual(meta["labels"]["tasks"]["skills"]["missing"], [])
            self.assertEqual(meta["labels"]["layout"], old["layout"])
            self.assertEqual(
                current["published_resume_revision"], p["published_resume_revision"]
            )
            self.assertEqual(worker.repair_labels(owner, version)["status"], "changed")
            self.assertEqual(
                worker.repair_labels(owner, version + 1)["status"], "current"
            )
            self.assertEqual(len(calls), 1)
            after = plan(self.engine, [doc])
            self.assertEqual(after["items"][0]["action"], "current")
            self.assertNotEqual(after["token"], preview["token"])

    def test_rebuild_clears_stale_facts_and_republishes_the_same_version(self):
        from app.services.talent.profile.worker import ProfileWorker

        worker = ProfileWorker(self.engine, "test")
        _doc, owner = self.intake()
        path = f"/v1/talent-portraits/{owner}"

        def portrait():
            return self.envelope(self.client.get(path))

        def rebuild():
            data = portrait()
            return self.envelope(
                self.client.post(
                    path + "/rebuild",
                    json={
                        "expectedTalentVersion": data["talentVersion"],
                        "expectedProfileVersion": data["profileVersion"],
                        "reason": "合成数据复测",
                    },
                )
            )

        def publish_first():
            for _ in range(30):
                worker.build(20)
                data = portrait()
                if data["state"] == 2:
                    return data
            self.fail("eligible profile did not publish")

        data = publish_first()
        self.assertEqual((data["profileVersion"], len(data["dimensions"])), (1, 7))
        self.assertTrue(
            any(item["code"] == "CERTIFICATE_EXPIRED" for item in data["risks"])
        )
        self.assertTrue(
            any(item["code"] == "DOCUMENTED_OUTCOME" for item in data["strengths"])
        )
        self.assertNotIn("@example.invalid", str(data))
        with self.engine.connect() as c:
            profile_id = c.scalar(
                select(talent_portrait.c.id).where(talent_portrait.c.talent_id == owner)
            )
            counts = {}
            for model in (
                talent_portrait_signal,
                talent_portrait_evidence,
                talent_portrait_finding,
            ):
                counts[model] = c.scalar(
                    select(func.count())
                    .select_from(model)
                    .where(model.c.profile_id == profile_id)
                )
                self.assertGreater(counts[model], 0)
        # A repeat build with unchanged sources is idempotent.
        self.assertEqual(rebuild()["state"], 6)
        published = publish_first()
        self.assertEqual(published["profileVersion"], 1)
        with self.engine.connect() as c:
            for model, count in counts.items():
                self.assertEqual(
                    c.scalar(
                        select(func.count())
                        .select_from(model)
                        .where(model.c.profile_id == profile_id)
                    ),
                    count,
                )

    def test_practice_term_enters_review_and_is_reused_in_later_portrait(self):
        from app.services.talent.profile.worker import ProfileWorker

        raw = "Tool" + uuid4().hex[:10]
        work = [
            {
                "companyName": "测试研发公司",
                "positionTitle": "高级工程师",
                "responsibilities": f"使用{raw}核对数据。",
            }
        ]
        doc, owner = self.intake(work)
        worker = ProfileWorker(self.engine, "test")
        self.assertFalse(worker.build(100)["errors"])
        path = "/v1/knowledge/operations/mappings"
        rows = self.envelope(
            self.client.get(
                path + "/occurrences",
                params={
                    "catalog": "skill",
                    "q": raw,
                    "resumeId": doc,
                },
            )
        )["list"]
        term = next(row for row in rows if row["talentId"] == str(owner))
        self.assertEqual((term["original"], term["status"]), (raw, "pending"))
        receipt = self.envelope(
            self.client.post(
                path + "/decisions",
                json={
                    "requestKey": str(uuid4()),
                    "action": "create",
                    "catalog": "skill",
                    "items": [{"id": term["id"], "revision": term["revision"]}],
                    "newTerm": {"label": raw, "qualifier": "TOOL"},
                    "reason": "合成用例核实工具",
                },
            )
        )
        self.assertEqual(receipt["applied"], 1)
        _, second = self.intake(work)
        worker.build(100)
        for talent_id in (owner, second):
            portrait = self.envelope(
                self.client.get(f"/v1/talent-portraits/{talent_id}")
            )
            group = next(
                d for d in portrait["dimensions"] if d["key"] == "skill_method"
            )
            item = next(row for row in group["items"] if row["label"] == raw)
            self.assertEqual(item["conceptCode"], receipt["reference"])
            self.assertTrue(
                any(
                    t["name"] == raw and t["conceptCode"] == receipt["reference"]
                    for t in portrait["tags"]
                )
            )

    def test_secondary_adoption_becomes_evidence_and_revocation_retires_it(self):
        from app.services.talent.profile.facet_projection import (
            read_published_match_facts,
        )
        from app.services.talent.profile.worker import ProfileWorker

        primary, owner = self.intake()
        secondary, _ = self.intake()
        detail = self.detail(str(secondary))
        self.envelope(
            self.client.put(
                f"/v1/talents/resume-ownership/{secondary}/link",
                json={
                    "talentId": str(owner),
                    "expectedRevision": detail["revision"],
                    "reason": "合并合成候选人的简历",
                },
            )
        )
        path = f"/v1/talent-portraits/{owner}/supplements"
        choices = self.envelope(self.client.get(path, params={"resumeId": secondary}))
        self.assertTrue(choices)
        self.assertEqual({row["resumeId"] for row in choices}, {str(secondary)})
        self.assertEqual(
            self.envelope(self.client.get(path, params={"resumeId": primary})), []
        )
        self.assertEqual(
            self.envelope(
                self.client.get(path, params={"resumeId": 9223372036854775806})
            ),
            [],
        )
        source = next(
            row for row in choices if row["sourceType"] == "resume_certificate"
        )
        decision = {
            key: source[key]
            for key in (
                "sourceType",
                "resumeId",
                "recordId",
                "revision",
                "contentHash",
                "supplementId",
            )
        }
        request = decision | {"reason": "核对了证书信息", "adopt": True}
        adopted = self.envelope(self.client.post(path, json=request))
        self.assertIsNotNone(adopted["supplementId"])
        self.assertEqual(self.client.post(path, json=request).status_code, 409)
        worker = ProfileWorker(self.engine, "test")
        worker.build(100)
        e, p = talent_portrait_evidence.c, talent_portrait.c
        evidence = (
            select(e.source_revision)
            .join(talent_portrait, p.id == e.profile_id)
            .where(
                p.talent_id == owner, e.supplement_id == int(adopted["supplementId"])
            )
        )
        current_version = evidence.where(e.profile_version == p.profile_version)

        def includes_supplement(payload):
            if isinstance(payload, dict):
                return payload.get("supplementId") == adopted["supplementId"] or any(
                    includes_supplement(value) for value in payload.values()
                )
            return isinstance(payload, list) and any(
                includes_supplement(value) for value in payload
            )

        active_path = f"/v1/talent-portraits/{owner}"
        adopted_edition = self.envelope(self.client.get(active_path))
        with self.engine.connect() as connection:
            self.assertIn(source["revision"], connection.scalars(current_version).all())
        self.envelope(
            self.client.post(
                path,
                json=request
                | {
                    "adopt": False,
                    "supplementId": adopted["supplementId"],
                    "reason": "撤销合成补充",
                },
            )
        )
        self.assertFalse(
            includes_supplement(self.envelope(self.client.get(active_path)))
        )
        worker.build(100)
        renewed = self.envelope(self.client.get(active_path))
        self.assertGreater(renewed["profileVersion"], adopted_edition["profileVersion"])
        self.assertFalse(includes_supplement(renewed))
        with self.engine.connect() as connection:
            self.assertEqual(connection.scalars(current_version).all(), [])
            self.assertIn(source["revision"], connection.scalars(evidence).all())
            profile_id = connection.scalar(select(p.id).where(p.talent_id == owner))
            snapshot = read_published_match_facts(
                connection, profile_id, renewed["profileVersion"]
            )
            self.assertIsNotNone(snapshot)
            self.assertFalse(
                includes_supplement(
                    [
                        snapshot.occupational_facts.model_dump(
                            mode="json", by_alias=True
                        ),
                        *[
                            group.model_dump(mode="json", by_alias=True)
                            for group in snapshot.feature_groups
                        ],
                    ]
                )
            )

        # Editing a re-adopted source invalidates the old decision even if its text is restored later.
        second = self.envelope(self.client.post(path, json=request))
        current = self.detail(str(secondary))
        updated = current["profile"]
        updated["certificates"][0]["certificateName"] = "已更正的合成测试证书"
        self.fixture.save(self, str(secondary), current["revision"], updated)
        refreshed = self.envelope(self.client.get(path))
        self.assertTrue(
            all(row["supplementId"] != second["supplementId"] for row in refreshed)
        )
        with self.engine.connect() as connection:
            revoked = connection.scalar(
                select(talent_portrait_supplement.c.revoked_at).where(
                    talent_portrait_supplement.c.id == int(second["supplementId"])
                )
            )
            self.assertIsNotNone(revoked)
