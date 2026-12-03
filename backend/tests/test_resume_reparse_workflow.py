"""Confirmed archive backfill through the web, parse worker and portrait worker."""

import os
import unittest
from copy import deepcopy
from uuid import uuid4

from app.common.constants.resume_parser_constants import REVIEW_PROOF
from app.common.enums.resume_enums import ParseStatus, ResumeStatus
from app.schemas.resume.parsing import ParseOutcome
from app.schemas.resume.profile import ResumeProfile
from app.schemas.resume.response import EvidenceItem
from app.services.talent.profile_worker import ProfileWorker
from tests import test_resume_workflow


@unittest.skipUnless(
    os.getenv("RESUME_WORKFLOW_TEST_URL"), "Requires an isolated MySQL and MinIO"
)
class ConfirmedReparseTests(unittest.TestCase):
    fixture = test_resume_workflow.ResumeWorkflowTests
    setUpClass = classmethod(fixture.setUpClass.__func__)
    delete_test_bucket = classmethod(fixture.delete_test_bucket.__func__)
    setUp = fixture.setUp
    envelope = fixture.envelope
    upload = fixture.upload
    detail = fixture.detail
    action = fixture.action
    save = fixture.save
    confirm = fixture.confirm

    def original(self):
        self.email = f"{uuid4().hex}@example.invalid"
        self.raw = "\n".join(
            [
                "姓名：任职回归",
                f"邮箱：{self.email}",
                "示范大学 信息管理",
                "华北样例公司 渠道专员 苏州",
                "派驻杭州",
                "整理渠道日报",
                "维护经销商台账",
                "华南样例公司 门店经理",
            ]
        )
        batch = self.upload([("履历.txt", self.raw.encode(), "text/plain")])
        doc = self.detail(batch["items"][0]["resumeId"])
        outcome = self.outcome(
            {
                "work": [
                    {
                        "positionTitle": "渠道专员",
                        "workCity": "苏州",
                        "responsibilities": "整理渠道日报",
                    }
                ]
            },
            {
                "work.0.positionTitle": "渠道专员",
                "work.0.workCity": "苏州",
                "work.0.responsibilities": "整理渠道日报",
            },
        )
        return self.confirm(self.finish(doc, outcome))

    def outcome(self, groups, evidence):
        profile = ResumeProfile.model_validate(
            {
                "basic": {"name": "任职回归"},
                "contacts": [{"contactType": 2, "value": self.email}],
                **groups,
            }
        )
        quotes = {"basic.name": "任职回归", "contacts.0.value": self.email, **evidence}
        return ParseOutcome(
            profile=profile,
            raw_text=self.raw,
            evidence=[EvidenceItem(field=path, quote=q) for path, q in quotes.items()],
        )

    def fuller_outcome(self):
        result = self.outcome(
            {
                "education": [{"schoolName": "示范大学", "majorName": "信息管理"}],
                "work": [
                    {
                        "companyName": "华北样例公司",
                        "positionTitle": "渠道专员",
                        "workCity": "苏州",
                        "responsibilities": "维护经销商台账",
                        "departmentName": "未证实的部门",
                    },
                    {"companyName": "华南样例公司", "positionTitle": "门店经理"},
                ],
            },
            {
                "education.0.schoolName": "示范大学",
                "education.0.majorName": "信息管理",
                "work.0.companyName": "华北样例公司",
                "work.0.positionTitle": "渠道专员",
                "work.0.workCity": "苏州",
                "work.0.responsibilities": "维护经销商台账",
                "work.1.companyName": "华南样例公司",
                "work.1.positionTitle": "门店经理",
            },
        )
        result.warnings.append(REVIEW_PROOF)
        return result

    def finish(self, doc, outcome):
        task = int(doc["latestTask"]["id"])
        archive = self.service.archive
        claim = archive.claim(int(doc["id"]), task, "backfill-worker", 360)
        self.assertIsNotNone(claim)
        self.assertTrue(
            archive.finish(
                int(doc["id"]), task, "backfill-worker", claim["revision"], outcome
            )
        )
        return self.detail(doc["id"])

    def retained_source(self, resume_id, task_id):
        return self.envelope(
            self.client.get(f"/v1/resumes/{resume_id}/parse-tasks/{task_id}/source")
        )

    def published(self, doc):
        worker = ProfileWorker(self.engine, "backfill-profile-test")
        for _ in range(30):
            worker.dispatch(30, 120)
            worker.publish(30)
            data = self.envelope(
                self.client.get(f"/v1/talents/{doc['talentId']}/profile")
            )
            if data["state"] == 2:
                return data
        self.fail("The confirmed résumé revision was not published")

    def test_partial_reparse_fills_grounded_history_preserves_edits_and_rebuilds_portrait(
        self,
    ):
        first = self.original()
        prior_source = self.retained_source(first["id"], first["profileParseTaskId"])
        updated = deepcopy(first["profile"])
        updated["work"][0]["responsibilities"] = "人工核实职责"
        updated["work"][0]["workCity"] = None
        saved = self.save(first["id"], first["revision"], updated)
        before = self.published(saved)

        queued = self.action(saved, "parse-tasks", want=202)
        filled = self.finish(queued, self.fuller_outcome())
        profile = filled["profile"]
        self.assertEqual(filled["talentId"], first["talentId"])
        self.assertEqual(filled["confirmedAt"], first["confirmedAt"])
        self.assertEqual(profile["contacts"], first["profile"]["contacts"])
        self.assertEqual(
            [(row["schoolName"], row["majorName"]) for row in profile["education"]],
            [("示范大学", "信息管理")],
        )
        self.assertEqual(
            [(row["companyName"], row["positionTitle"]) for row in profile["work"]],
            [("华北样例公司", "渠道专员"), ("华南样例公司", "门店经理")],
        )
        self.assertEqual(profile["work"][0]["responsibilities"], "人工核实职责")
        self.assertIsNone(profile["work"][0]["workCity"])
        self.assertIsNone(profile["work"][0]["departmentName"])
        source = self.retained_source(first["id"], queued["latestTask"]["id"])
        self.assertEqual(filled["status"], ResumeStatus.REVIEW)
        self.assertEqual(filled["profileParseTaskId"], queued["latestTask"]["id"])
        applied = source["backfill"]
        self.assertIn("education.0.schoolName", applied["filled"])
        self.assertIn("work.0.companyName", applied["filled"])
        self.assertIn("work.0.responsibilities", applied["conflicts"])
        self.assertNotIn("work.0.departmentName", applied["filled"])
        self.assertEqual(applied["paths"]["work.0.companyName"], "work.0.companyName")
        proof = {entry["field"]: entry["quote"] for entry in source["evidence"]}
        self.assertEqual(proof["education.0.schoolName"], "示范大学")
        self.assertEqual(proof["work.0.responsibilities"], "维护经销商台账")
        self.assertEqual(
            self.retained_source(first["id"], first["profileParseTaskId"]), prior_source
        )

        after = self.published(filled)
        self.assertGreater(after["profileVersion"], before["profileVersion"])
        education = next(
            group for group in after["featureGroups"] if group["key"] == "education"
        )
        self.assertTrue(
            any(
                ref["resumeId"] == first["id"] and ref["revision"] == filled["revision"]
                for item in education["items"]
                for ref in item["evidence"]
            )
        )
        repeated = self.finish(
            self.action(filled, "parse-tasks", want=202), self.fuller_outcome()
        )
        self.assertEqual(repeated["profile"], profile)
        self.assertEqual(repeated["talentId"], first["talentId"])
        self.assertEqual(repeated["profileParseTaskId"], filled["profileParseTaskId"])
        repeat_source = self.retained_source(first["id"], repeated["latestTask"]["id"])
        self.assertFalse(repeat_source["backfill"]["filled"])
        self.assertIn("work.0.responsibilities", repeat_source["backfill"]["conflicts"])

        ordinary = self.save(first["id"], repeated["revision"], repeated["profile"])
        self.assertEqual(ordinary["status"], ResumeStatus.REVIEW)
        review = {
            "expectedRevision": ordinary["revision"],
            "profile": ordinary["profile"],
            "reason": "已核对该次原文，保留人工确认的职责",
            "reviewedParseTaskId": repeated["latestTask"]["id"],
        }
        url = f"/v1/resumes/{first['id']}/profile"
        self.envelope(
            self.client.put(
                url, json={**review, "expectedRevision": saved["revision"]}
            ),
            409,
        )
        self.envelope(
            self.client.put(
                url, json={**review, "reviewedParseTaskId": first["profileParseTaskId"]}
            ),
            409,
        )
        reviewed = self.envelope(self.client.put(url, json=review))
        self.assertEqual(reviewed["status"], ResumeStatus.PARSED)
        self.assertEqual(reviewed["profile"], ordinary["profile"])
        self.assertEqual(reviewed["talentId"], first["talentId"])

    def test_clean_reparse_respects_a_deleted_experience_and_keeps_other_grounded_additions(
        self,
    ):
        first = self.original()
        updated = deepcopy(first["profile"])
        updated["work"] = []
        saved = self.save(first["id"], first["revision"], updated)
        queued = self.action(saved, "parse-tasks", want=202)
        outcome = self.fuller_outcome()
        outcome.warnings.clear()
        outcome.profile.work[0].department_name = None
        filled = self.finish(queued, outcome)
        self.assertEqual(filled["talentId"], first["talentId"])
        self.assertEqual(filled["confirmedAt"], first["confirmedAt"])
        self.assertEqual(
            [row["positionTitle"] for row in filled["profile"]["work"]], ["门店经理"]
        )
        self.assertEqual(
            [row["schoolName"] for row in filled["profile"]["education"]], ["示范大学"]
        )
        source = self.retained_source(first["id"], queued["latestTask"]["id"])
        self.assertEqual(
            source["backfill"]["paths"]["work.1.positionTitle"], "work.0.positionTitle"
        )

    def test_new_attempt_without_the_disputed_field_does_not_silently_clear_pending_review(
        self,
    ):
        first = self.original()
        queued = self.action(first, "parse-tasks", want=202)
        disputed = self.outcome(
            {
                "work": [
                    {"positionTitle": "渠道专员", "responsibilities": "维护经销商台账"}
                ]
            },
            {
                "work.0.positionTitle": "渠道专员",
                "work.0.responsibilities": "维护经销商台账",
            },
        )
        pending = self.finish(queued, disputed)
        self.assertEqual(pending["status"], ResumeStatus.REVIEW)
        self.assertEqual(pending["profileParseTaskId"], first["profileParseTaskId"])

        consistent = self.outcome(
            {"work": [{"positionTitle": "渠道专员"}]},
            {"work.0.positionTitle": "渠道专员"},
        )
        unchanged = self.finish(
            self.action(pending, "parse-tasks", want=202), consistent
        )
        self.assertEqual(unchanged["status"], ResumeStatus.REVIEW)
        self.assertEqual(unchanged["profile"], first["profile"])
        reviewed = self.envelope(
            self.client.put(
                f"/v1/resumes/{first['id']}/profile",
                json={
                    "profile": unchanged["profile"],
                    "expectedRevision": unchanged["revision"],
                    "reviewedParseTaskId": queued["latestTask"]["id"],
                    "reason": "已回看原先有冲突的任务，保留确认结果",
                },
            )
        )
        self.assertEqual(reviewed["status"], ResumeStatus.PARSED)
        self.assertEqual(reviewed["talentId"], first["talentId"])

    def test_fresh_evidence_for_the_now_matching_field_resolves_its_prior_conflict(
        self,
    ):
        first = self.original()
        corrected = "维护经销商台账"
        evidence = {
            "work.0.positionTitle": "渠道专员",
            "work.0.responsibilities": corrected,
        }
        groups = {
            "work": [{"positionTitle": "渠道专员", "responsibilities": corrected}]
        }
        pending = self.finish(
            self.action(first, "parse-tasks", want=202), self.outcome(groups, evidence)
        )
        pending_task = pending["latestTask"]["id"]
        self.assertEqual(pending["status"], ResumeStatus.REVIEW)
        self.assertEqual(pending["backfillReviewTaskId"], pending_task)

        revised = deepcopy(pending["profile"])
        revised["work"][0]["responsibilities"] = corrected
        saved = self.save(first["id"], pending["revision"], revised)
        self.assertEqual(saved["status"], ResumeStatus.REVIEW)
        self.assertEqual(saved["backfillReviewTaskId"], pending_task)

        complete = self.finish(
            self.action(saved, "parse-tasks", want=202), self.outcome(groups, evidence)
        )
        latest = self.retained_source(first["id"], complete["latestTask"]["id"])
        self.assertTrue(
            any(
                item["field"] == "work.0.responsibilities"
                and item["quote"] == corrected
                for item in latest["evidence"]
            )
        )
        self.assertEqual(complete["status"], ResumeStatus.PARSED)
        self.assertIsNone(complete["backfillReviewTaskId"])
        self.assertEqual(complete["profile"], saved["profile"])
        self.assertEqual(complete["talentId"], first["talentId"])
        self.assertEqual(complete["confirmedAt"], first["confirmedAt"])

    def test_reviewing_newer_city_conflict_reopens_earlier_responsibility_conflict(
        self,
    ):
        first = self.original()
        doc = first
        tasks = []
        for key, value in (
            ("responsibilities", "维护经销商台账"),
            ("workCity", "杭州"),
        ):
            queued = self.action(doc, "parse-tasks", want=202)
            task = queued["latestTask"]["id"]
            outcome = self.outcome(
                {"work": [{"positionTitle": "渠道专员", key: value}]},
                {"work.0.positionTitle": "渠道专员", f"work.0.{key}": value},
            )
            doc = self.finish(queued, outcome)
            self.assertEqual(doc["status"], ResumeStatus.REVIEW)
            self.assertEqual(doc["backfillReviewTaskId"], task)
            self.assertEqual(doc["profile"], first["profile"])
            source = self.retained_source(first["id"], task)
            self.assertEqual(source["backfill"]["conflicts"], [f"work.0.{key}"])
            tasks.append(task)

        def review(current, task, want=200):
            return self.envelope(
                self.client.put(
                    f"/v1/resumes/{first['id']}/profile",
                    json={
                        "expectedRevision": current["revision"],
                        "profile": current["profile"],
                        "reviewedParseTaskId": task,
                        "reason": "该项已与来源核对，保留已确认字段",
                    },
                ),
                want,
            )

        earlier, newer = tasks
        review(doc, earlier, want=409)
        after_newer = review(doc, newer)
        self.assertEqual(after_newer["status"], ResumeStatus.REVIEW)
        self.assertEqual(after_newer["backfillReviewTaskId"], earlier)
        self.assertEqual(self.detail(first["id"])["backfillReviewTaskId"], earlier)
        final = review(after_newer, earlier)
        self.assertEqual(final["status"], ResumeStatus.PARSED)
        self.assertIsNone(final["backfillReviewTaskId"])
        self.assertEqual(final["talentId"], first["talentId"])
        self.assertEqual(final["profile"], first["profile"])
        self.assertEqual(final["confirmedAt"], first["confirmedAt"])

    def test_confirmed_revision_edited_after_claim_rejects_stale_backfill(self):
        first = self.original()
        queued = self.action(first, "parse-tasks", want=202)
        task = int(queued["latestTask"]["id"])
        archive = self.service.archive
        claim = archive.claim(int(first["id"]), task, "late-backfill", 360)
        live = self.detail(first["id"])
        updated = deepcopy(live["profile"])
        updated["work"][0]["responsibilities"] = "解析期间人工确认的职责"
        saved = self.save(first["id"], live["revision"], updated)
        self.assertTrue(
            archive.finish(
                int(first["id"]),
                task,
                "late-backfill",
                claim["revision"],
                self.fuller_outcome(),
            )
        )
        final = self.detail(first["id"])
        self.assertEqual(final["profile"], saved["profile"])
        self.assertEqual(final["talentId"], saved["talentId"])
        self.assertEqual(final["profileParseTaskId"], saved["profileParseTaskId"])
        self.assertEqual(final["latestTask"]["status"], ParseStatus.SUCCEEDED)
        self.assertIn("示范大学", self.retained_source(first["id"], task)["rawText"])
