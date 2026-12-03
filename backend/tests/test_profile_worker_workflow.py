"""Follow a real structured intake through pyxxl worker services and the public web reads."""

import os
import unittest
from datetime import datetime
from uuid import uuid4

from app.common.util.resume_mapping_util import parse_structured_profile
from app.models.resume import resume
from app.models.talent import (
    talent_profile,
    talent_profile_capability,
    talent_profile_evidence,
)
from app.models.talent.profile_versioning import (
    talent_profile_build as build,
)
from app.models.talent.profile_versioning import (
    talent_profile_dimension_task as task,
)
from app.models.talent.profile_versioning import (
    talent_profile_outbox as outbox,
)
from app.models.talent.profile_versioning import talent_profile_version as edition
from sqlalchemy import func, select, update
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

    def test_risk_evidence_and_directory_follow_source_edit_and_legacy_upgrade(self):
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
                worker.dispatch(20, 120)
                worker.publish(10)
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

        # Model a legacy version. Its original item tables and identity remain intact.
        version = edition.c
        with self.engine.begin() as c:
            c.execute(
                update(edition)
                .where(version.talent_id == owner, version.profile_version == 1)
                .values(
                    summary=func.json_remove(
                        version.summary, "$.risk_assessment", "$.directory"
                    )
                )
            )
        older = directory()
        self.assertEqual(older["profileFacets"], listing["profileFacets"])
        self.assertIsNone(older["profileRiskSummary"])
        self.assertIsNone(
            self.envelope(self.client.get(path + "/profile"))["riskAssessment"]
        )
        self.assertEqual(publish()["profileVersion"], 2)

        before = self.detail(str(doc))
        updated = before["profile"]
        updated["work"][1]["startDate"] = "2022-12-01"
        self.fixture.save(self, str(doc), before["revision"], updated)
        self.assertIsNone(directory()["profileRiskSummary"])
        latest = publish()
        self.assertEqual(latest["profileVersion"], 3)
        self.assertEqual(gap(latest)["status"], "not_triggered")
        self.assertNotIn(
            gap(latest)["label"], directory()["profileRiskSummary"]["labels"]
        )

    def test_unapplied_reparse_queues_revised_source_without_manual_rebuild(self):
        from app.services.talent.profile_worker import ProfileWorker

        doc, owner = self.intake()
        before = self.detail(str(doc))
        worker = ProfileWorker(self.engine, "test")

        def current_version():
            for _ in range(10):
                worker.dispatch(20, 120)
                worker.publish(10)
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

    def test_publication_recovery_rebuild_and_stale_source(self):
        from app.services.talent.profile_worker import ProfileWorker

        worker = ProfileWorker(self.engine, "test")
        doc, owner = self.intake()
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
                worker.dispatch(20, 120)
                worker.publish(10)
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
            for model in (talent_profile_capability, talent_profile_evidence, outbox):
                self.assertGreater(
                    c.scalar(
                        select(func.count())
                        .select_from(model)
                        .where(model.c.talent_id == owner)
                    ),
                    0,
                )

        self.assertEqual(rebuild()["state"], 6)
        self.assertEqual(publish_first()["profileVersion"], 1)
        with self.engine.begin() as c:
            c.execute(
                update(resume)
                .where(resume.c.id == doc)
                .values(revision=resume.c.revision + 1)
            )
        self.assertFalse(portrait()["strengths"])
        rebuild()
        worker.dispatch(20, 120)
        with self.engine.begin() as c:
            work = c.scalar(
                select(build.c.id).where(
                    build.c.talent_id == owner, build.c.status == "running"
                )
            )
            self.assertIsNotNone(work)
            # Simulate a crashed lease holder while the other six results stay complete.
            c.execute(
                update(task)
                .where(task.c.build_id == work, task.c.dimension == "experience")
                .values(
                    status="running",
                    lease_until=datetime(2000, 1, 1),
                    result=None,
                    attempts=1,
                    lease_token="x" * 32,
                )
            )
        worker.publish(10)
        self.assertEqual(portrait()["profileVersion"], 1)
        worker.recover(50, 3)
        self.assertEqual(publish_first()["profileVersion"], 2)
        with self.engine.connect() as c:
            self.assertEqual(
                c.scalar(
                    select(func.count())
                    .select_from(outbox)
                    .where(outbox.c.talent_id == owner)
                ),
                2,
            )
            self.assertEqual(
                c.scalar(
                    select(task.c.attempts).where(
                        task.c.build_id == work, task.c.dimension == "experience"
                    )
                ),
                2,
            )
