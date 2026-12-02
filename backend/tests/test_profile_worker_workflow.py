"""Follow a real structured intake through pyxxl worker services and the public web reads."""

import os
import unittest
from datetime import datetime
from uuid import uuid4

from app.models.resume import resume
from app.models.talent import (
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

    def intake(self):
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
                        "work": [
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
