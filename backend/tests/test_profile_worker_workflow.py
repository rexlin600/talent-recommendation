"""Follow a real structured intake through the build worker and the public web reads."""

import os
import unittest
from uuid import uuid4

from sqlalchemy import func, select, update

from app.common.util.resume_mapping_util import parse_structured_profile
from app.models.talent import (
    talent_profile,
    talent_profile_capability,
    talent_profile_evidence,
    talent_profile_finding,
    talent_profile_supplement,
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

    def intake(self, work=None):
        marker = uuid4().hex
        receipt = self.envelope(
            self.client.post(
                "/v1/resumes/structured",
                json={
                    "sourceKey": marker,
                    "channelCode": 201,
                    "ingestMethod": 2,
                    "authorized": True,
                    "identityMatchAllowed": True,
                    "profile": {
                        "basic": {"name": "画像验收"},
                        "contacts": [
                            {"contactType": 2, "value": f"{marker}@example.invalid"}
                        ],
                        "skills": [
                            {"skillType": 1, "skillName": "SQL", "proficiencyCode": 3}
                        ],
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
                    },
                },
            ),
            202,
        )
        (doc,) = self.parse([receipt["resumeId"]])
        self.assertIsNotNone(doc["talentId"])
        return int(doc["id"]), int(doc["talentId"])

    def test_risk_evidence_and_directory_follow_source_edit_and_rebuild(self):
        from app.services.talent.profile_worker import ProfileWorker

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
                data = self.envelope(self.client.get(path + "/profile"))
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
        self.assertEqual(
            self.envelope(self.client.get(path))["profileRiskSummary"],
            listing["profileRiskSummary"],
        )

        # Rebuilding with the same sources keeps the version and the same verdicts.
        before = self.detail(str(doc))
        self.assertEqual(first["profileVersion"], 1)
        self.assertEqual(before["profile"]["work"][1]["startDate"], "2023-01-01")
        updated = before["profile"]
        updated["work"][1]["startDate"] = "2022-12-01"
        self.fixture.save(self, str(doc), before["revision"], updated)
        latest = publish()
        self.assertEqual(latest["profileVersion"], 2)
        self.assertEqual(gap(latest)["status"], "not_triggered")
        self.assertNotIn(
            gap(latest)["label"], directory()["profileRiskSummary"]["labels"]
        )

    def test_retired_risk_verdict_is_hidden_in_list_and_details_until_rebuild(self):
        from app.services.talent.profile_worker import ProfileWorker

        _, owner = self.intake()
        worker = ProfileWorker(self.engine, "test")
        worker.build(100)
        p = talent_profile.c
        with self.engine.begin() as connection:
            connection.execute(
                update(talent_profile)
                .where(p.talent_id == owner)
                .values(
                    generator_version="portrait-rules-8",
                    input_digest=None,
                    risk_rule_version="career-risk-1",
                    risk_frequent_moves=1,
                )
            )
        path = f"/v1/talents/{owner}/profile"
        before = self.envelope(self.client.get(path))
        listed = self.envelope(self.client.get(f"/v1/talents?q={owner}"))["list"][0]
        self.assertIsNone(before["riskAssessment"])
        self.assertIsNone(listed["profileRiskSummary"])
        self.assertTrue(before["dimensions"])

        worker.build(100)
        after = self.envelope(self.client.get(path))
        listed = self.envelope(self.client.get(f"/v1/talents?q={owner}"))["list"][0]
        self.assertEqual(after["riskAssessment"]["ruleVersion"], "career-risk-2")
        self.assertNotIn("频繁跳槽", listed["profileRiskSummary"]["labels"])

    def test_unapplied_reparse_queues_revised_source_without_manual_rebuild(self):
        from app.services.talent.profile_worker import ProfileWorker

        doc, owner = self.intake()
        before = self.detail(str(doc))
        worker = ProfileWorker(self.engine, "test")

        def current_version():
            for _ in range(10):
                worker.build(20)
                data = self.envelope(self.client.get(f"/v1/talents/{owner}/profile"))
                if data["state"] == 2:
                    return data
            self.fail("The source revision did not trigger an automatic publication")

        def stored_state():
            with self.engine.connect() as connection:
                return connection.scalar(
                    select(talent_profile.c.state).where(
                        talent_profile.c.talent_id == owner
                    )
                )

        self.assertEqual(current_version()["profileVersion"], 1)
        queued = self.envelope(
            self.client.post(
                f"/v1/resumes/{doc}/parse-tasks",
                json={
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

    def test_rebuild_clears_stale_facts_and_republishes_the_same_version(self):
        from app.services.talent.profile_worker import ProfileWorker

        worker = ProfileWorker(self.engine, "test")
        _doc, owner = self.intake()
        path = f"/v1/talents/{owner}/profile"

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
            for model in (
                talent_profile_capability,
                talent_profile_evidence,
                talent_profile_finding,
            ):
                self.assertGreater(
                    c.scalar(
                        select(func.count())
                        .select_from(model)
                        .where(model.c.talent_id == owner)
                    ),
                    0,
                )
        # A repeat build with unchanged sources is idempotent.
        self.assertEqual(rebuild()["state"], 6)
        published = publish_first()
        self.assertEqual(published["profileVersion"], 1)
        with self.engine.connect() as c:
            self.assertEqual(
                c.scalar(
                    select(func.count())
                    .select_from(talent_profile_capability)
                    .where(talent_profile_capability.c.talent_id == owner)
                ),
                c.scalar(
                    select(func.count())
                    .select_from(talent_profile_capability)
                    .where(talent_profile_capability.c.talent_id == owner)
                ),
            )

    def test_practice_term_enters_review_and_is_reused_in_later_portrait(self):
        from app.services.talent.profile_worker import ProfileWorker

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
        path = "/v1/knowledge/mappings"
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
                self.client.get(f"/v1/talents/{talent_id}/profile")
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
        from app.services.talent.profile_worker import ProfileWorker

        _, owner = self.intake()
        secondary, _ = self.intake()
        detail = self.detail(str(secondary))
        self.envelope(
            self.client.put(
                f"/v1/resumes/{secondary}/talent",
                json={
                    "talentId": str(owner),
                    "expectedRevision": detail["revision"],
                    "reason": "合并合成候选人的简历",
                },
            )
        )
        path = f"/v1/talents/{owner}/profile/supplements"
        choices = self.envelope(self.client.get(path))
        source = next(
            row for row in choices if row["sourceType"] == "resume_certificate"
        )
        decision = {k: v for k, v in source.items() if k not in {"label", "detail"}}
        request = decision | {"reason": "核对了证书信息", "adopt": True}
        adopted = self.envelope(self.client.post(path, json=request))
        self.assertIsNotNone(adopted["supplementId"])
        self.assertEqual(self.client.post(path, json=request).status_code, 409)
        worker = ProfileWorker(self.engine, "test")
        worker.build(100)
        e = talent_profile_evidence.c
        evidence = select(e.confidence).where(
            e.talent_id == owner, e.supplement_id == int(adopted["supplementId"])
        )
        with self.engine.connect() as connection:
            self.assertIn(1, connection.scalars(evidence).all())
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
        worker.build(100)
        with self.engine.connect() as connection:
            self.assertEqual(connection.scalars(evidence).all(), [])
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
                select(talent_profile_supplement.c.revoked_at).where(
                    talent_profile_supplement.c.id == int(second["supplementId"])
                )
            )
            self.assertIsNotNone(revoked)
