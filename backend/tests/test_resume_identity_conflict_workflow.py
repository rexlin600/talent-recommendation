"""Exercise source-level identity conflicts through the résumé and ownership APIs."""

import os
import unittest
from uuid import uuid4

from app.common.enums.resume_enums import ResumeStatus
from app.common.util.resume_file_util import SourceText
from app.schemas.resume.parsing import ParseOutcome
from app.schemas.resume.profile import ResumeProfile
from tests import test_talent_construction

LEGACY_WARNING = "基本信息出现不同的年龄、性别或出生年月，请核对原件。"


@unittest.skipUnless(
    os.environ.get("RESUME_WORKFLOW_TEST_URL"),
    "Set RESUME_WORKFLOW_TEST_URL to an isolated, migrated local MySQL schema.",
)
class ResumeIdentityConflictWorkflowTests(unittest.TestCase):
    fixture = test_talent_construction.TalentConstructionTests
    setUpClass = classmethod(fixture.setUpClass.__func__)
    delete_test_bucket = classmethod(fixture.delete_test_bucket.__func__)
    setUp = fixture.setUp
    envelope = fixture.envelope
    detail = fixture.detail
    upload_profile = fixture.upload_profile
    submit = fixture.submit
    complete_with_outcome = fixture.complete_with_outcome
    action = fixture.action
    confirm = fixture.confirm
    rows = fixture.rows
    active_identities = fixture.active_identities
    reparse = fixture.reparse
    facts = fixture.facts
    parse = fixture.parse
    wait_for = fixture.wait_for
    process = fixture.process
    rebind = fixture.rebind

    def archive_profile(self, embedded_birth, *, warnings=()):
        phone = f"139{uuid4().int % 10**8:08d}"
        profile = {
            "basic": {"name": "林样例"},
            "contacts": [{"contactType": 1, "value": phone}],
        }
        # The legacy mapper took the name from the body and the phone from
        # the header. Both have verbatim evidence even when the dates disagree.
        source = SourceText(
            f"林先生\n50岁 (1976年2月)\n手机号：{phone}\n工作经历\n"
            f"姓名：林样例　性别：男 出生年月：{embedded_birth}"
        )
        outcome = ParseOutcome(
            profile=ResumeProfile.model_validate(profile),
            raw_text=source.value,
            evidence=[
                source.evidence("basic.name", "姓名：林样例"),
                source.evidence("contacts.0.value", f"手机号：{phone}"),
            ],
            warnings=list(warnings),
        )
        return self.complete_with_outcome(profile, outcome), phone

    def list_record(self, phone, resume_id):
        page = self.envelope(
            self.client.get(test_talent_construction.RESUMES, params={"q": phone})
        )
        (record,) = page["list"]
        self.assertEqual(record["id"], resume_id)
        self.assertEqual(record["status"], ResumeStatus.PARSED)
        return record

    def assert_unassigned_conflict(self, record, phone):
        self.assertEqual(record["status"], ResumeStatus.PARSED)
        self.assertIsNone(record["talentId"])
        self.assertIsNone(record["talentConstructionPath"])
        self.assertFalse(self.active_identities(record["id"]))
        self.assertEqual(record["talentReviewReason"], "identity_conflict")
        self.assertTrue(record["identityReviewPending"])
        self.assertEqual(record["identityReviewHint"], "出生年月冲突")
        conflict = record["identityConflict"]
        self.assertEqual(conflict["parseTaskId"], record["latestTask"]["id"])
        self.assertEqual(conflict["label"], "出生年月冲突")
        self.assertIn("1976 年 2 月", conflict["detail"])
        self.assertIn("1981 年 6 月", conflict["detail"])
        self.assertNotIn(phone, conflict["detail"])

    def test_conflicting_source_blocks_auto_assignment_until_manual_confirmation(self):
        for warnings in ((LEGACY_WARNING,), ()):
            with self.subTest(warnings=warnings):
                draft, phone = self.archive_profile("1981.06", warnings=warnings)
                self.assert_unassigned_conflict(draft, phone)
                summary = self.list_record(phone, draft["id"])["identityConflict"]
                self.assertEqual(summary["label"], "出生年月冲突")
                self.assertIsNone(summary.get("detail"))

                rechecked = self.action(draft, "talent-recheck")
                self.assert_unassigned_conflict(rechecked, phone)
                confirmed = self.confirm(rechecked)
                self.assertIsNotNone(confirmed["talentId"])
                self.assertEqual(confirmed["talentConstructionPath"], "manual_review")
                self.assertEqual(confirmed["status"], ResumeStatus.PARSED)
                self.assertFalse(confirmed["identityReviewPending"])
                self.assertIsNone(confirmed["identityReviewHint"])
                self.assertIsNotNone(confirmed["identityConflict"])
                self.assertFalse(
                    self.list_record(phone, draft["id"])["identityReviewPending"]
                )

    def test_successful_reparse_supersedes_warning_without_changing_profile(self):
        draft, phone = self.archive_profile("1981.06")
        clean = self.reparse(
            draft,
            {
                "basic": {"name": "林样例"},
                "contacts": [{"contactType": 1, "value": phone}],
            },
        )
        self.assertEqual(clean["profileParseTaskId"], draft["profileParseTaskId"])
        self.assertIsNotNone(clean["talentId"])
        for record in (clean, self.list_record(phone, draft["id"])):
            self.assertIsNone(record["identityConflict"])
            self.assertFalse(record["identityReviewPending"])

    def test_review_status_counts_page_and_follow_current_binding(self):
        data = self.facts()
        bound = self.process(data)
        disabled = self.process(data, allowed=False)
        missing = self.process({**data, "contacts": []})
        invalid = self.process(data, allowed=False)
        self.action(invalid, "invalidate")

        def search(pending, page=1, **extra):
            return self.envelope(
                self.client.get(
                    test_talent_construction.RESUMES,
                    params={
                        "q": data["basic"]["name"],
                        "identityReviewPending": pending,
                        "pageNo": page,
                        "pageSize": 1,
                        **extra,
                    },
                )
            )

        pending = [search(True, page) for page in (1, 2)]
        linked = search(False, status=3)
        self.assertEqual(linked["total"], 1)
        self.assertEqual(linked["list"][0]["id"], bound["id"])
        self.assertEqual(linked["identityReviewPendingCount"], 2)
        for page in pending:
            self.assertEqual(page["total"], 2)
            self.assertEqual(page["statusCounts"], linked["statusCounts"])
            self.assertEqual(page["statusCounts"]["3"], 3)
            self.assertEqual(page["identityReviewPendingCount"], 2)
            self.assertTrue(page["list"][0]["identityReviewPending"])
        self.assertEqual(
            {p["list"][0]["id"]: p["list"][0]["identityReviewHint"] for p in pending},
            {missing["id"]: "缺少有效联系方式", disabled["id"]: "未开启身份比对"},
        )
        self.assertEqual(search(True, status=4)["total"], 0)
        self.assertEqual(
            search(True, talentLinked=True)["identityReviewPendingCount"], 0
        )
        self.rebind(disabled, bound["talentId"])
        self.assertEqual(search(True)["total"], 1)
        self.assertEqual(search(False, status=3)["total"], 2)
        self.assertFalse(self.detail(disabled["id"])["identityReviewPending"])

    def test_matching_birth_month_allows_automatic_creation(self):
        draft, phone = self.archive_profile("1976.02")
        self.assertEqual(draft["talentConstructionPath"], "auto_new")
        self.assertIsNotNone(draft["talentId"])
        self.assertTrue(self.active_identities(draft["id"]))
        self.assertIsNone(draft.get("identityConflict"))
        self.assertIsNone(self.list_record(phone, draft["id"]).get("identityConflict"))
