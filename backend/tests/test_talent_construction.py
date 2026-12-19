"""Acceptance tests for talent construction using the real resume API and isolated MySQL."""

import json
import os
import unittest
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime
from threading import Barrier
from unittest.mock import patch
from uuid import uuid4

from cryptography.fernet import Fernet
from pydantic import SecretStr
from sqlalchemy import text

from app.common.constants.resume_parser_constants import REVIEW_PROOF
from app.common.enums.resume_enums import ResumeStatus
from app.common.enums.talent_enums import MatchStatus, ProfileState
from app.common.util.resume_crypto_util import ResumeCrypto
from app.common.util.resume_mapping_util import parse_structured_profile
from app.dao.resume.contacts import resume_contact_rows
from app.schemas.resume.parsing import ParseOutcome
from app.schemas.resume.profile import Contact, ResumeProfile
from app.services.talent.identity import contact_prints, month_bounds, profile_prints
from app.services.talent.profile.worker import ProfileWorker
from tests import test_resume_workflow

RESUMES = "/v1/resumes"
TALENTS = "/v1/talents"


class IdentityEvidenceTests(unittest.TestCase):
    def test_template_company_is_not_identity_evidence_even_with_dates(self):
        crypto = ResumeCrypto(SecretStr(Fernet.generate_key().decode()))
        work = {"startDate": "2020-01-01", "startPrecision": 1}
        observed = datetime(2026, 12, 2)
        for employer in ("未填写公司名称", " 未填写 公司名称 "):
            profile = ResumeProfile.model_validate(
                {"work": [work | {"companyName": employer}]}
            )
            self.assertFalse(profile_prints(crypto, profile, observed))
        profile = ResumeProfile.model_validate(
            {"work": [work | {"companyName": "甲科技有限公司"}]}
        )
        self.assertEqual(
            [mark.key_type for mark in profile_prints(crypto, profile, observed)],
            ["COMPANY_NAME"],
        )

    def test_contact_case_policy_and_hmac_use_separate_purposes(self):
        crypto = ResumeCrypto(SecretStr(Fernet.generate_key().decode()))

        def marks(value):
            return {
                item.key_variant: item.key_hash
                for item in contact_prints(crypto, Contact(contact_type=2, value=value))
            }

        exact = marks("QA@Example.Invalid")
        self.assertEqual(exact, marks("QA@example.invalid"))
        folded = marks("qa@example.invalid")
        self.assertNotEqual(exact["EXACT"], folded["EXACT"])
        self.assertEqual(exact["CASEFOLD"], folded["CASEFOLD"])
        self.assertNotEqual(
            exact["EXACT"], crypto.contact_hash(2, "QA@example.invalid")
        )
        other = ResumeCrypto(SecretStr(Fernet.generate_key().decode()))
        self.assertNotEqual(
            contact_prints(other, Contact(contact_type=2, value="QA@example.invalid"))[
                0
            ].key_hash,
            exact["EXACT"],
        )

    def test_month_precision_and_partial_periods(self):
        observed = datetime(2026, 12, 2)
        for start, end, ongoing, expected in [
            (202000, 202100, False, (202001, 202112)),
            (202001, None, True, (202001, 202612)),
            (None, 201807, False, (201807, 201807)),
            (202000, None, None, (202001, 202012)),
            (None, None, False, None),
            (202302, 202301, False, None),
        ]:
            with self.subTest(start=start, end=end, ongoing=ongoing):
                self.assertEqual(month_bounds(start, end, ongoing, observed), expected)


@unittest.skipUnless(
    os.environ.get("RESUME_WORKFLOW_TEST_URL"),
    "Set RESUME_WORKFLOW_TEST_URL to an isolated, migrated local MySQL schema.",
)
class TalentConstructionTests(unittest.TestCase):
    fixture = test_resume_workflow.ResumeWorkflowTests
    setUpClass = classmethod(fixture.setUpClass.__func__)
    delete_test_bucket = classmethod(fixture.delete_test_bucket.__func__)
    setUp = fixture.setUp
    envelope = fixture.envelope
    parse = fixture.parse
    wait_for = fixture.wait_for
    detail = fixture.detail
    confirm = fixture.confirm
    action = fixture.action
    save = fixture.save

    upload_profile = fixture.upload_profile

    def submit(self, profile, *, allowed=None, key=None):
        return self.upload_profile(
            key or str(uuid4()), profile, allowed=allowed is not False
        )

    def process(self, profile, *, allowed=None):
        receipt = self.submit(profile, allowed=allowed)
        (result,) = self.parse([receipt["resumeId"]])
        self.assertEqual(result["latestTask"]["status"], 3, result)
        return result

    def complete_with_outcome(self, profile, outcome, *, allowed=True):
        received = self.submit(profile, allowed=allowed)
        resume_id, task_id = int(received["resumeId"]), int(received["taskId"])
        claim = self.service.archive.claim(resume_id, task_id, "test-worker", 360)
        self.assertTrue(
            self.service.archive.finish(
                resume_id, task_id, "test-worker", claim["revision"], outcome
            )
        )
        return self.detail(received["resumeId"])

    def facts(self):
        token = uuid4().hex[:12]
        return {
            "basic": {"name": "人才验收" + token},
            "contacts": [{"contactType": 2, "value": f"Qa.{token}@example.invalid"}],
            "work": [
                {
                    "companyName": "人才测试企业" + token,
                    "startDate": "2020-01-01",
                    "startPrecision": 1,
                    "endDate": "2021-01-01",
                    "endPrecision": 1,
                }
            ],
        }

    def rows(self, sql, **params):
        with self.engine.connect() as connection:
            return connection.execute(text(sql), params).mappings().all()

    def profile_header(self, talent_id):
        (header,) = self.rows(
            "SELECT published_resume_id, published_resume_revision, state, "
            "profile_version, generated_at "
            "FROM talent_portrait WHERE talent_id=:id AND is_deleted=0",
            id=talent_id,
        )
        return header

    def active_identities(self, resume_id):
        return self.rows(
            "SELECT key_type, key_variant, key_hash, source_type, source_record_id, "
            "verification_state, period_start, period_end, talent_id FROM talent_identity "
            "WHERE source_resume_id=:id AND state=1 AND is_deleted=0",
            id=resume_id,
        )

    def projection(self, talent_id):
        (value,) = self.rows(
            "SELECT resume_primary_id, resume_contact_phone_id, "
            "resume_contact_email_id, resume_contact_wechat_id FROM talent WHERE id=:id",
            id=talent_id,
        )
        detail = self.envelope(self.client.get(f"{TALENTS}/{talent_id}"))
        return {
            "resume_primary_id": value["resume_primary_id"],
            "position": detail["position"],
            "resume_contact_phone_id": value["resume_contact_phone_id"],
            "resume_contact_email_id": value["resume_contact_email_id"],
            "resume_contact_wechat_id": value["resume_contact_wechat_id"],
        }

    def contact_ids(self, resume_id):
        with self.engine.connect() as connection:
            return {
                row["contact_type"]: row["id"]
                for row in resume_contact_rows(connection, int(resume_id))
            }

    def confirmed_pair(self):
        source = self.facts()
        source["work"][0]["positionTitle"] = "原主简历岗位"
        source["contacts"].append({"contactType": 3, "value": "qa_" + uuid4().hex[:12]})
        alternate = {
            **source,
            "work": [{**source["work"][0], "positionTitle": "回补简历岗位"}],
            "contacts": [
                {
                    **source["contacts"][0],
                    "value": source["contacts"][0]["value"].lower(),
                },
                {"contactType": 1, "value": f"139{uuid4().int % 10**8:08d}"},
            ],
        }
        first, second = self.process(source), self.process(alternate)
        self.assertEqual(
            (first["talentOutcome"], second["talentOutcome"]), ("new", "existing")
        )
        self.assertEqual(first["talentId"], second["talentId"])
        return first, second

    def set_permission(self, resume, *, allowed):
        return self.envelope(
            self.client.put(
                f"/v1/talents/resume-ownership/{resume['id']}/identity-match-permission",
                json={
                    "expectedRevision": resume["revision"],
                    "reason": "测试身份比对许可",
                    "allowed": allowed,
                },
            )
        )

    def rebind(self, resume, talent_id):
        return self.envelope(
            self.client.put(
                f"/v1/talents/resume-ownership/{resume['id']}/link",
                json={
                    "expectedRevision": resume["revision"],
                    "reason": "测试归属调整",
                    "talentId": talent_id,
                },
            )
        )

    def test_default_file_batch_creates_identities_and_publishes_portraits_once(self):
        metadata = json.dumps({"batchKey": str(uuid4())})
        suffix = f"{uuid4().int % 10**8:08d}"
        phone = f"139{suffix}"
        raw = f"姓名：上传甲\n手机号：138{suffix}\n公司：测试企业\n职位：工程师\n"
        html = f'<html><body><span class="resume-basic-new__name">上传乙</span><p>{phone}</p></body></html>'
        files = [
            ("files", ("first.txt", raw.encode(), "text/plain")),
            ("files", ("second.html", html.encode(), "text/html")),
        ]
        mapped = {
            "profile": {"contacts": [{"contactType": 1, "value": phone}]},
            "evidence": [{"field": "contacts.0.value", "quote": phone}],
        }

        def upload():
            return self.envelope(
                self.client.post(
                    "/v1/files/uploads/resume", data={"metadata": metadata}, files=files
                ),
                202,
            )["items"]

        with (
            patch.object(self.settings, "resume_parser_cloud_enabled", True),
            patch.object(
                self.service.parser.cloud,
                "mapping",
                return_value=(json.dumps(mapped), False),
            ) as mapping,
        ):
            documents = self.parse([item["resumeId"] for item in upload()])
        mapping.assert_called_once()
        self.assertEqual(
            [doc["profile"]["basic"]["name"] for doc in documents], ["上传甲", "上传乙"]
        )
        self.assertEqual(len({doc["talentId"] for doc in documents}), 2)
        worker = ProfileWorker(self.engine, "upload-test")
        for doc in documents:
            self.assertTrue(doc["identityMatchAllowed"])
            self.assertEqual(doc["talentConstructionPath"], "auto_new")
            owner = int(doc["talentId"])
            self.assertEqual(self.profile_header(owner)["state"], ProfileState.PENDING)
            state, staged = worker._stage(owner)
            self.assertEqual(state, "staged")
            self.assertEqual(
                worker._publish(staged, worker._generate(staged)), "published"
            )

        for doc, replay in zip(documents, upload(), strict=True):
            self.assertTrue(replay["replayed"])
            self.assertEqual(replay["resumeId"], doc["id"])
            self.assertEqual(replay["talentId"], doc["talentId"])
            identities = self.active_identities(doc["id"])
            self.assertEqual(
                [(r["key_type"], str(r["talent_id"])) for r in identities],
                [("PHONE", doc["talentId"])],
            )
            portrait = self.profile_header(doc["talentId"])
            self.assertEqual(portrait["state"], ProfileState.AVAILABLE)
            self.assertEqual(portrait["profile_version"], 1)
            self.assertEqual(portrait["published_resume_id"], int(doc["id"]))

    def test_first_confirmed_resume_indexes_all_traceable_facts_and_exposes_real_talent(
        self,
    ):
        source = self.facts()
        marker = uuid4().int
        source["contacts"] += [
            {"contactType": 1, "value": f"139{marker % 10**8:08d}"},
            {"contactType": 3, "value": "qa_" + uuid4().hex[:12]},
        ]
        source["education"] = [
            {
                "schoolName": "人才测试学校",
                "endDate": "2018-07-01",
                "endPrecision": 2,
            }
        ]
        source["projects"] = [
            {
                "projectName": "有日期的项目",
                "startDate": "2020-04-01",
                "startPrecision": 2,
            },
            {"projectName": "无日期的项目"},
        ]
        key = str(uuid4())
        receipt = self.submit(source, key=key)
        (result,) = self.parse([receipt["resumeId"]])
        resume_id = result["id"]
        talent_id = result["talentId"]
        self.assertEqual(result["status"], ResumeStatus.PARSED)
        self.assertIsNotNone(result["confirmedAt"])
        self.assertEqual(result["talentOutcome"], "new")
        self.assertEqual(result["talentConstructionPath"], "auto_new")
        self.assertEqual(self.submit(source, key=key)["resumeId"], resume_id)
        links = self.rows(
            "SELECT bind_method, talent_id FROM talent_resume WHERE resume_id=:id AND is_deleted=0",
            id=resume_id,
        )
        self.assertEqual(
            [(r["bind_method"], str(r["talent_id"])) for r in links], [(2, talent_id)]
        )
        identities = self.active_identities(resume_id)
        self.assertCountEqual(
            [(r["key_type"], r["key_variant"], r["source_type"]) for r in identities],
            [
                ("PHONE", "E164", "resume_contact"),
                ("EMAIL", "EXACT", "resume_contact"),
                ("EMAIL", "CASEFOLD", "resume_contact"),
                ("WECHAT", "EXACT", "resume_contact"),
                ("SCHOOL_NAME", "TEXT_EXACT", "resume_education"),
                ("COMPANY_NAME", "TEXT_EXACT", "resume_work_experience"),
                ("PROJECT_NAME", "TEXT_EXACT", "resume_project_experience"),
            ],
        )
        for r in identities:
            self.assertEqual(len(r["key_hash"]), 32)
            self.assertNotEqual(r["source_record_id"], 0)
            self.assertEqual(str(r["talent_id"]), talent_id)
        (work,) = [r for r in identities if r["key_type"] == "COMPANY_NAME"]
        self.assertEqual((work["period_start"], work["period_end"]), (202000, 202100))
        (school,) = [r for r in identities if r["key_type"] == "SCHOOL_NAME"]
        self.assertEqual((school["period_start"], school["period_end"]), (None, 201807))
        header = self.profile_header(talent_id)
        self.assertEqual(
            (header["state"], header["profile_version"], header["generated_at"]),
            (1, 0, None),
        )
        self.assertIsNone(header["published_resume_id"])
        detail = self.client.get(f"{TALENTS}/{talent_id}")
        self.assertIn("no-store", detail.headers["Cache-Control"])
        person = self.envelope(detail)
        self.assertEqual(person["name"], source["basic"]["name"])
        self.assertEqual(
            [
                (r["resumeId"], r["isPrimary"])
                for r in self.envelope(
                    self.client.get(f"{TALENTS}/{talent_id}/resumes")
                )
            ],
            [(resume_id, True)],
        )
        listing = self.envelope(
            self.client.get(TALENTS, params={"q": source["basic"]["name"]})
        )
        self.assertEqual([r["id"] for r in listing["list"]], [talent_id])
        self.assertEqual(listing["total"], 1)
        resumes = self.envelope(
            self.client.get(RESUMES, params={"q": source["basic"]["name"]})
        )
        self.assertEqual(
            [(row["id"], row["talentConstructionPath"]) for row in resumes["list"]],
            [(resume_id, "auto_new")],
        )
        for entry in source["contacts"]:
            self.assertNotIn(entry["value"], detail.text)

    def test_unified_talent_archive_update_does_not_embed_other_tabs(self):
        record = self.process(self.facts())
        doc = record["id"]
        owner = record["talentId"]
        path = f"{TALENTS}/{owner}"
        original = self.envelope(self.client.get(path))
        directory = self.envelope(
            self.client.patch(
                path,
                json={
                    "expectedVersion": original["version"],
                    "reason": "记录求职状态",
                    "jobSearchStatus": 2,
                },
            )
        )
        self.assertEqual(directory["jobSearchStatus"], 2)
        self.assertNotIn("sources", directory)
        resume = self.detail(doc)
        body = {
            "resumeId": doc,
            "expectedTalentVersion": directory["version"],
            "expectedRevision": resume["revision"],
            "reason": "通过人才档案修订主简历",
            "profile": {
                **resume["profile"],
                "evaluation": {
                    **resume["profile"]["evaluation"],
                    "summary": "验证一次原地修改",
                },
            },
        }
        result = self.envelope(self.client.patch(path, json=body))
        self.assertEqual(result["id"], owner)
        self.assertNotIn("sources", result)
        self.assertNotIn("profile", result)
        self.assertEqual(
            self.detail(doc)["profile"]["evaluation"]["summary"], "验证一次原地修改"
        )
        self.assertEqual(self.client.patch(path, json=body).status_code, 409)
        self.assertEqual(
            self.client.put(
                path + f"/primary-resume/{doc}/profile", json=body
            ).status_code,
            404,
        )

    def test_cleaned_field_warning_ignores_unproven_contact_for_matching_and_index(
        self,
    ):
        unproven_phone = f"139{uuid4().int % 10**8:08d}"
        other = self.facts()
        other["contacts"] = [{"contactType": 1, "value": unproven_phone}]
        prior = self.process(other)
        for initially_allowed in (True, False):
            with self.subTest(initially_allowed=initially_allowed):
                source = self.facts()
                outcome = parse_structured_profile(source)
                outcome.profile = outcome.profile.model_copy(
                    update={
                        "contacts": [
                            *outcome.profile.contacts,
                            Contact(contact_type=1, value=unproven_phone),
                        ]
                    }
                )
                outcome.warnings.append(REVIEW_PROOF)
                result = self.complete_with_outcome(
                    source, outcome, allowed=initially_allowed
                )
                if not initially_allowed:
                    self.assertIsNone(result["talentConstructionPath"])
                    granted = self.set_permission(result, allowed=True)
                    self.assertIsNone(granted["talentId"])
                    result = self.action(granted, "talent-recheck")

                self.assertEqual(
                    (
                        result["status"],
                        result["talentOutcome"],
                        result["talentConstructionPath"],
                    ),
                    (ResumeStatus.PARSED, "new", "auto_new"),
                )
                self.assertNotEqual(result["talentId"], prior["talentId"])
                self.assertEqual(result["matchCandidates"], [])
                self.assertCountEqual(
                    [
                        (row["key_type"], row["key_variant"])
                        for row in self.active_identities(result["id"])
                    ],
                    [
                        ("EMAIL", "EXACT"),
                        ("EMAIL", "CASEFOLD"),
                        ("COMPANY_NAME", "TEXT_EXACT"),
                    ],
                )

    def test_unique_match_needs_two_independent_checks_and_keeps_primary(self):
        source = self.facts()
        original = self.process(source)
        talent_id = original["talentId"]
        # Simulate a pre-existing published version to exercise the pending-update boundary.
        with self.engine.begin() as connection:
            connection.execute(
                text(
                    "UPDATE talent_portrait SET state=2, profile_version=7, "
                    "published_resume_id=:resume_id, published_resume_revision=:revision "
                    "WHERE talent_id=:id"
                ),
                {
                    "id": talent_id,
                    "resume_id": original["id"],
                    "revision": original["revision"],
                },
            )
        second = self.facts()
        second["contacts"][0]["value"] = source["contacts"][0]["value"].lower()
        second["basic"]["name"] = source["basic"]["name"]
        second["work"] = [
            {
                "companyName": source["work"][0]["companyName"],
                "startDate": "2021-10-01",
                "startPrecision": 2,
                "endDate": "2022-05-01",
                "endPrecision": 2,
            }
        ]
        outcome = parse_structured_profile(second)
        outcome.warnings.append(REVIEW_PROOF)
        linked = self.complete_with_outcome(second, outcome)
        self.assertEqual(
            (linked["talentId"], linked["talentOutcome"]), (talent_id, "existing")
        )
        self.assertEqual(linked["talentConstructionPath"], "secondary_confirmation")
        self.assertIsNotNone(linked["confirmedAt"])
        for item, expected_outcome in ((original, "new"), (linked, "existing")):
            (ledger,) = self.rows(
                "SELECT talent_id, status, bind_type, matched_evidence->>'$.binding.outcome' AS outcome "
                "FROM talent_match_candidate WHERE resume_id=:id AND is_deleted=0",
                id=item["id"],
            )
            self.assertEqual(str(ledger["talent_id"]), talent_id)
            self.assertEqual(
                (ledger["status"], ledger["bind_type"], ledger["outcome"]),
                (MatchStatus.BOUND, 1, expected_outcome),
            )
        header = self.profile_header(talent_id)
        self.assertEqual(
            (
                str(header["published_resume_id"]),
                header["state"],
                header["profile_version"],
            ),
            (original["id"], 6, 7),
        )
        self.assertTrue(self.active_identities(linked["id"]))
        self.assertCountEqual(
            [
                (r["resumeId"], r["isPrimary"])
                for r in self.envelope(
                    self.client.get(f"{TALENTS}/{talent_id}/resumes")
                )
            ],
            [(original["id"], True), (linked["id"], False)],
        )

    def test_distinct_people_or_insufficient_period_evidence_do_not_block_archiving(
        self,
    ):
        left, right = self.facts(), self.facts()
        first, other = self.process(left), self.process(right)
        disputed = self.process(
            {
                "basic": left["basic"],
                "contacts": left["contacts"] + right["contacts"],
                "work": left["work"],
            }
        )
        self.assertIsNone(disputed["talentId"])
        self.assertIsNotNone(disputed["confirmedAt"])
        self.assertEqual(disputed["status"], ResumeStatus.PARSED)
        self.assertIsNone(disputed["talentConstructionPath"])
        self.assertCountEqual(
            [c["talentId"] for c in disputed["matchCandidates"]],
            [first["talentId"], other["talentId"]],
        )
        self.assertFalse(self.active_identities(disputed["id"]))
        for c in disputed["matchCandidates"]:
            self.assertNotIn("@example.invalid", json.dumps(c))
        item = self.action(
            disputed,
            "confirm",
            talent={
                "mode": "existing",
                "talentId": first["talentId"],
                "fromCandidate": True,
            },
        )
        self.assertEqual(item["talentId"], first["talentId"])
        self.assertEqual(item["confirmedAt"], disputed["confirmedAt"])
        self.assertEqual(item["talentOutcome"], "existing")
        self.assertEqual(item["talentConstructionPath"], "manual_review")
        candidates = self.rows(
            "SELECT talent_id, status FROM talent_match_candidate WHERE resume_id=:id AND is_deleted=0",
            id=disputed["id"],
        )
        statuses = {str(row["talent_id"]): row["status"] for row in candidates}
        self.assertEqual(statuses[first["talentId"]], MatchStatus.BOUND)
        self.assertNotIn(other["talentId"], statuses)
        self.confirm(disputed, talent_id=other["talentId"], want=409)

        # Two variants of the same email do not contribute to the independent checks.
        # Same company with disjoint periods also cannot establish a match.
        period_source = self.facts()
        self.process(period_source)
        period_source["work"][0].update(startDate="2011-01-01", endDate="2012-01-01")
        draft = self.process(period_source)
        self.assertIsNotNone(draft["confirmedAt"])
        self.assertIsNone(draft["talentId"])
        self.assertEqual(len(draft["matchCandidates"]), 1)

    def test_review_candidate_only_labels_contacts_proven_by_its_source_snapshot(self):
        source = self.facts()
        phone = Contact(contact_type=1, value=f"139{uuid4().int % 10**8:08d}")
        owner = self.process(
            {
                **source,
                "contacts": [*source["contacts"], phone.model_dump(by_alias=True)],
            }
        )
        draft_source = {**source, "work": []}
        outcome = parse_structured_profile(draft_source)
        outcome.profile = outcome.profile.model_copy(
            update={"contacts": [*outcome.profile.contacts, phone]}
        )
        outcome.warnings.append(REVIEW_PROOF)
        draft = self.complete_with_outcome(draft_source, outcome)
        self.assertIsNone(draft["talentConstructionPath"])
        (candidate,) = draft["matchCandidates"]
        self.assertEqual(candidate["talentId"], owner["talentId"])
        self.assertEqual(candidate["contactTypes"], ["EMAIL"])

    def test_matching_contacts_and_experiences_cannot_override_a_name_conflict(self):
        original = self.facts()
        owner = self.process(original)
        changed = {**original, "basic": {"name": "冲突姓名"}}
        result = self.process(changed)
        self.assertIsNone(result["talentId"])
        (candidate,) = result["matchCandidates"]
        self.assertEqual(candidate["talentId"], owner["talentId"])
        self.assertTrue(candidate["conflicts"])

    def test_invalid_document_fails_with_reason_and_can_be_retried(self):
        for outcome, code in (
            (ParseOutcome(profile=ResumeProfile()), "NO_PROFILE"),
            (ParseOutcome(failure_code="NOT_RESUME"), "NOT_RESUME"),
        ):
            with self.subTest(code=code):
                data = self.facts()
                failed = self.complete_with_outcome(data, outcome)
                self.assertEqual(failed["status"], ResumeStatus.FAILED)
                self.assertEqual(failed["latestTask"]["failureCode"], code)
                self.assertIn("无效简历", failed["issue"])
                self.assertIsNone(failed["talentId"])
                self.assertIsNone(failed["confirmedAt"])
                self.assertFalse(self.active_identities(failed["id"]))
                queued = self.action(failed, "parse-tasks", want=202)
                self.assertEqual(queued["status"], ResumeStatus.PENDING)
                (archived,) = self.parse([failed["id"]])
                self.assertEqual(archived["status"], ResumeStatus.PARSED)
                self.assertIsNone(archived["issue"])

    def test_archiving_without_an_owner_produces_no_talent_source(self):
        owner = self.process(self.facts())
        unassigned = self.process(self.facts(), allowed=False)
        self.assertIsNotNone(unassigned["confirmedAt"])
        self.assertIsNone(unassigned["talentId"])
        self.assertFalse(self.active_identities(unassigned["id"]))
        self.assertEqual(
            self.rows(
                "SELECT id FROM talent_match_candidate WHERE resume_id=:id AND is_deleted=0",
                id=unassigned["id"],
            ),
            [],
        )
        self.assertEqual(
            self.rows(
                "SELECT id FROM talent_resume WHERE resume_id=:id AND is_deleted=0",
                id=unassigned["id"],
            ),
            [],
        )
        linked = self.rebind(unassigned, owner["talentId"])
        self.assertEqual(linked["status"], ResumeStatus.PARSED)
        self.assertEqual(linked["talentId"], owner["talentId"])
        self.assertEqual(linked["confirmedAt"], unassigned["confirmedAt"])

    def create_from_resume(self, resume, *, want=200, **extra):
        return self.envelope(
            self.client.put(
                f"/v1/talents/resume-ownership/{resume['id']}/link",
                json={
                    "expectedRevision": resume["revision"],
                    "mode": "new",
                    "reason": "从当前简历创建独立人才",
                    **extra,
                },
            ),
            want,
        )

    def test_ownership_filter_counts_and_pages_only_current_archived_links(self):
        data = self.facts()
        original = self.process(data)
        other = self.process(data, allowed=False)
        pending = self.process(data, allowed=False)
        invalid = self.process(data, allowed=False)
        self.action(invalid, "invalidate")

        def search(linked, page=1):
            return self.envelope(
                self.client.get(
                    RESUMES,
                    params={
                        "talentLinked": linked,
                        "q": data["basic"]["name"],
                        "pageNo": page,
                        "pageSize": 1,
                    },
                )
            )

        pages = [search(False, i) for i in (1, 2)]
        for page in pages:
            self.assertEqual(page["total"], 2)
            self.assertEqual(page["statusCounts"], {"1": 0, "2": 0, "3": 2, "4": 0})
        self.assertCountEqual(
            [page["list"][0]["id"] for page in pages], [other["id"], pending["id"]]
        )
        self.assertEqual(search(True)["list"][0]["id"], original["id"])
        self.rebind(other, original["talentId"])
        self.assertEqual(search(False)["total"], 1)
        self.assertEqual(search(True)["total"], 2)

    def test_manual_new_requires_explicit_choice_and_current_revision(self):
        unnamed = self.process({**self.facts(), "basic": {}}, allowed=False)
        self.create_from_resume(unnamed, want=422)
        self.assertIsNone(self.detail(unnamed["id"])["talentId"])
        unassigned = self.process(self.facts(), allowed=False)
        self.create_from_resume(unassigned, talentId="123", want=422)
        self.create_from_resume(unassigned, mode="existing", want=422)
        linked = self.create_from_resume(unassigned)
        self.assertEqual(linked["talentOutcome"], "new")
        self.assertEqual(linked["talentName"], unassigned["name"])
        self.assertEqual(linked["confirmedAt"], unassigned["confirmedAt"])
        self.assertEqual(linked["revision"], unassigned["revision"] + 1)
        self.assertFalse(linked["identityMatchAllowed"])
        self.assertFalse(self.active_identities(linked["id"]))
        self.create_from_resume(unassigned, want=409)
        self.assertEqual(self.detail(linked["id"])["talentId"], linked["talentId"])

    def test_manual_new_transfers_only_selected_resume_and_refreshes_both_people(self):
        first, remaining = self.confirmed_pair()
        moved = self.create_from_resume(first)
        self.assertNotEqual(first["talentId"], moved["talentId"])
        self.assertEqual(self.detail(remaining["id"])["talentId"], first["talentId"])
        for primary in (remaining, moved):
            self.assertEqual(
                self.projection(primary["talentId"])["resume_primary_id"],
                int(primary["id"]),
            )
            self.assertEqual(
                {str(r["talent_id"]) for r in self.active_identities(primary["id"])},
                {primary["talentId"]},
            )

    def test_saving_an_unassigned_resume_rematches_without_changing_archive_time(self):
        data = self.facts()
        owner = self.process(data)
        weak = self.process({**data, "work": []})
        self.assertIsNone(weak["talentId"])
        still_weak = self.save(weak["id"], weak["revision"], weak["profile"])
        self.assertIsNone(still_weak["talentId"])
        self.assertEqual(
            still_weak["matchCandidates"][0]["talentId"], owner["talentId"]
        )
        edited = self.save(weak["id"], still_weak["revision"], data)
        self.assertEqual(edited["talentId"], owner["talentId"])
        self.assertEqual(edited["talentOutcome"], "existing")
        self.assertEqual(edited["confirmedAt"], weak["confirmedAt"])
        self.assertEqual(edited["revision"], still_weak["revision"] + 1)
        self.assertEqual(edited["matchCandidates"], [])
        self.assertEqual(
            edited["profile"]["work"][0]["companyName"], data["work"][0]["companyName"]
        )

        original = self.process(self.facts(), allowed=False)
        granted = self.set_permission(original, allowed=True)
        created = self.save(granted["id"], granted["revision"], granted["profile"])
        self.assertEqual(created["talentConstructionPath"], "auto_new")
        self.assertEqual(created["confirmedAt"], original["confirmedAt"])

    def test_saving_an_unproven_contact_does_not_bind_or_lose_the_edit(self):
        data = self.facts()
        missing = self.process({**data, "contacts": []})
        edited = self.save(missing["id"], missing["revision"], data)
        self.assertIsNone(edited["talentId"])
        self.assertEqual(
            edited["profile"]["contacts"][0]["value"], data["contacts"][0]["value"]
        )
        self.assertFalse(self.active_identities(edited["id"]))

    def reparse(self, resume, data):
        queued = self.action(resume, "parse-tasks", want=202)
        resume_id, task_id = int(queued["id"]), int(queued["latestTask"]["id"])
        claim = self.service.archive.claim(resume_id, task_id, "test-worker", 360)
        self.assertTrue(
            self.service.archive.finish(
                resume_id,
                task_id,
                "test-worker",
                claim["revision"],
                parse_structured_profile(data),
            )
        )
        return self.detail(resume["id"])

    def test_reparse_uses_fresh_identity_proof_with_or_without_backfill(self):
        data = self.facts()
        owner = self.process(data)
        incomplete = self.process({**data, "contacts": []})
        matched = self.reparse(incomplete, data)
        self.assertEqual(matched["talentId"], owner["talentId"])
        self.assertEqual(matched["confirmedAt"], incomplete["confirmedAt"])
        self.assertEqual(matched["profileParseTaskId"], matched["latestTask"]["id"])

        anonymous = self.process({"work": data["work"]})
        identified = self.reparse(anonymous, data)
        self.assertEqual(identified["talentId"], owner["talentId"])
        self.assertEqual(identified["profile"]["basic"]["name"], data["basic"]["name"])

        data = self.facts()
        warned = parse_structured_profile(data)
        warned.warnings.append("转写内容疑似多人合件，请核对姓名与经历归属。")
        unassigned = self.complete_with_outcome(data, warned)
        self.assertIsNone(unassigned["talentId"])
        created = self.reparse(unassigned, data)
        self.assertEqual(created["talentConstructionPath"], "auto_new")
        self.assertEqual(
            created["profileParseTaskId"], unassigned["profileParseTaskId"]
        )
        self.assertEqual(created["confirmedAt"], unassigned["confirmedAt"])

    def test_reparse_without_permission_waits_for_a_permitted_save(self):
        data = self.facts()
        warned = parse_structured_profile(data)
        warned.warnings.append("转写内容疑似多人合件，请核对姓名与经历归属。")
        original = self.complete_with_outcome(data, warned, allowed=False)
        clean = self.reparse(original, data)
        self.assertIsNone(clean["talentId"])
        granted = self.set_permission(clean, allowed=True)
        saved = self.save(granted["id"], granted["revision"], data)
        self.assertEqual(saved["talentConstructionPath"], "auto_new")

    def test_reparse_refreshes_candidates_but_never_transfers_a_manual_owner(self):
        data = self.facts()
        owner = self.process(data)
        partial = {**data, "work": []}
        unassigned = self.process({**partial, "contacts": []})
        weak = self.reparse(unassigned, partial)
        self.assertIsNone(weak["talentId"])
        self.assertEqual(weak["matchCandidates"][0]["talentId"], owner["talentId"])
        selected = self.create_from_resume(weak)
        self.assertEqual(selected["matchCandidates"], [])
        self.assertNotEqual(selected["talentId"], owner["talentId"])
        saved = self.save(selected["id"], selected["revision"], data)
        reparsed = self.reparse(saved, data)
        self.assertEqual(reparsed["talentId"], selected["talentId"])
        self.assertEqual(reparsed["talentConstructionPath"], "manual_review")

    def test_permission_recheck_and_invalidated_sources(self):
        no_contact = self.facts()
        no_contact["contacts"] = []
        draft = self.process(no_contact)
        self.assertEqual(draft["status"], ResumeStatus.PARSED)
        self.assertIsNone(draft["talentId"])
        self.assertEqual(draft["matchCandidates"], [])
        source = self.facts()
        denied = self.process(source, allowed=False)
        self.assertFalse(denied["identityMatchAllowed"])
        self.assertIsNotNone(denied["confirmedAt"])
        self.assertEqual(denied["status"], ResumeStatus.PARSED)
        self.assertIsNone(denied["talentId"])
        allowed = self.set_permission(denied, allowed=True)
        self.assertTrue(allowed["identityMatchAllowed"])
        self.assertIsNone(allowed["talentId"])
        self.action(denied, "talent-recheck", want=409)
        admitted = self.action(allowed, "talent-recheck")
        self.assertIsNotNone(admitted["confirmedAt"])
        self.assertTrue(self.active_identities(admitted["id"]))
        self.action(admitted, "invalidate")
        self.assertFalse(self.active_identities(admitted["id"]))
        fresh = self.process(source)
        self.assertNotEqual(fresh["talentId"], admitted["talentId"])
        self.assertEqual(fresh["talentOutcome"], "new")

    def test_invalidating_primary_recovers_other_sources_and_withdraws_last_profile(
        self,
    ):
        first, other = self.confirmed_pair()
        talent_id = first["talentId"]
        first_contacts, other_contacts = (
            self.contact_ids(first["id"]),
            self.contact_ids(other["id"]),
        )
        self.assertEqual(
            tuple(self.projection(talent_id).values()),
            (
                int(first["id"]),
                "原主简历岗位",
                other_contacts[1],
                first_contacts[2],
                first_contacts[3],
            ),
        )
        invalidated = self.action(first, "invalidate")
        self.assertEqual(invalidated["status"], ResumeStatus.FAILED)
        self.assertIsNone(invalidated["talentId"])
        self.assertFalse(self.active_identities(first["id"]))
        self.assertEqual(
            tuple(self.projection(talent_id).values()),
            (
                int(other["id"]),
                "回补简历岗位",
                other_contacts[1],
                other_contacts[2],
                None,
            ),
        )
        active = self.envelope(self.client.get(f"{TALENTS}/{talent_id}"))
        self.assertEqual(active["primaryResumeId"], other["id"])
        self.assertEqual(
            [
                (source["resumeId"], source["isPrimary"])
                for source in self.envelope(
                    self.client.get(f"{TALENTS}/{talent_id}/resumes")
                )
            ],
            [(other["id"], True)],
        )
        header = self.profile_header(talent_id)
        self.assertEqual(
            (header["published_resume_id"], header["state"]),
            (None, ProfileState.PENDING),
        )

        self.action(other, "invalidate")
        self.assertEqual(tuple(self.projection(talent_id).values()), (None,) * 5)
        self.assertEqual(
            self.profile_header(talent_id)["state"], ProfileState.WITHDRAWN
        )
        empty = self.envelope(self.client.get(f"{TALENTS}/{talent_id}"))
        self.assertEqual(
            (
                empty["primaryResumeId"],
                self.envelope(self.client.get(f"{TALENTS}/{talent_id}/resumes")),
            ),
            (None, []),
        )

    def test_rebinding_primary_recovers_old_projection_and_moves_identity_source(self):
        first, remaining = self.confirmed_pair()
        old_owner = first["talentId"]
        new_primary = self.process(self.facts())
        new_owner = new_primary["talentId"]
        sources = self.contact_ids(remaining["id"])
        moved = self.rebind(first, new_owner)
        self.assertEqual(moved["talentId"], new_owner)
        self.assertEqual(
            (moved["name"], moved["talentName"]), (first["name"], new_primary["name"])
        )
        self.assertEqual(self.detail(first["id"])["talentName"], new_primary["name"])
        self.assertEqual(
            tuple(self.projection(old_owner).values()),
            (
                int(remaining["id"]),
                "回补简历岗位",
                sources[1],
                sources[2],
                None,
            ),
        )
        destination = self.projection(new_owner)
        self.assertEqual(destination["resume_primary_id"], int(new_primary["id"]))
        self.assertEqual(
            destination["resume_contact_email_id"],
            self.contact_ids(new_primary["id"])[2],
        )
        self.assertEqual(
            destination["resume_contact_wechat_id"], self.contact_ids(first["id"])[3]
        )
        self.assertEqual(
            {str(row["talent_id"]) for row in self.active_identities(first["id"])},
            {new_owner},
        )
        self.assertEqual(self.rebind(moved, new_owner)["revision"], moved["revision"])
        links = self.rows(
            "SELECT talent_id, is_deleted FROM talent_resume WHERE resume_id=:id ORDER BY id",
            id=first["id"],
        )
        self.assertEqual(
            [(str(row["talent_id"]), row["is_deleted"] == 0) for row in links],
            [(old_owner, False), (new_owner, True)],
        )

    def test_revoking_permission_keeps_confirmed_owner_and_withdraws_match_index(self):
        profile = self.facts()
        first = self.process(profile)
        talent_id = first["talentId"]
        self.assertTrue(self.active_identities(first["id"]))

        draft = self.process({**profile, "work": []})
        self.assertEqual(
            [row["talentId"] for row in draft["matchCandidates"]], [talent_id]
        )
        excluded = self.set_permission(draft, allowed=False)
        self.assertEqual(
            (excluded["status"], excluded["matchCandidates"]), (ResumeStatus.PARSED, [])
        )
        (former_candidate,) = self.rows(
            "SELECT status, is_deleted FROM talent_match_candidate WHERE resume_id=:id AND talent_id=:talent_id",
            id=draft["id"],
            talent_id=talent_id,
        )
        self.assertEqual(former_candidate["status"], MatchStatus.PENDING)
        self.assertGreater(former_candidate["is_deleted"], 0)

        revoked = self.set_permission(first, allowed=False)
        self.assertFalse(revoked["identityMatchAllowed"])
        self.assertEqual(
            (revoked["talentId"], revoked["confirmedAt"]),
            (talent_id, first["confirmedAt"]),
        )
        self.assertFalse(self.active_identities(first["id"]))
        self.assertEqual(
            [
                source["resumeId"]
                for source in self.envelope(
                    self.client.get(f"{TALENTS}/{talent_id}/resumes")
                )
            ],
            [first["id"]],
        )
        fresh = self.process(profile)
        self.assertEqual(fresh["talentOutcome"], "new")
        self.assertNotEqual(fresh["talentId"], talent_id)
        restored = self.set_permission(revoked, allowed=True)
        self.assertEqual(restored["talentId"], talent_id)
        self.assertTrue(self.active_identities(first["id"]))

    def test_confirmed_edits_sync_authorized_index_and_keep_legacy_index_disabled(self):
        for allowed in (True, False):
            with self.subTest(allowed=allowed):
                profile = self.facts()
                source = self.process(profile, allowed=allowed)
                if not allowed:
                    self.assertIsNone(source["talentId"])
                    source = self.confirm(source)
                old_marks = {
                    row["key_hash"]
                    for row in self.active_identities(source["id"])
                    if row["key_type"] == "EMAIL"
                }
                self.assertEqual(len(old_marks), 2 if allowed else 0)
                profile["contacts"] = [
                    {"contactType": 2, "value": f"{uuid4().hex}@example.invalid"}
                ]
                profile["work"][0]["positionTitle"] = "编辑后岗位"
                edited = self.save(source["id"], source["revision"], profile)
                self.assertEqual(
                    (edited["talentId"], edited["confirmedAt"]),
                    (source["talentId"], source["confirmedAt"]),
                )
                self.assertGreater(edited["revision"], source["revision"])
                self.assertEqual(
                    self.projection(edited["talentId"])["position"],
                    "编辑后岗位",
                )
                new_marks = {
                    row["key_hash"]
                    for row in self.active_identities(source["id"])
                    if row["key_type"] == "EMAIL"
                }
                self.assertEqual(len(new_marks), 2 if allowed else 0)
                self.assertTrue(old_marks.isdisjoint(new_marks))

    def test_missing_employer_cannot_return_through_save_identity_or_portrait(self):
        profile = self.facts()
        marker = "未填写公司名称"
        profile["work"][0].update(companyName=marker, positionTitle="仓管员")
        source = self.process(profile)
        resume_id, owner = source["id"], int(source["talentId"])
        self.assertIsNone(source["profile"]["work"][0].get("companyName"))
        edited = self.save(resume_id, source["revision"], profile)
        self.assertEqual(edited["talentId"], source["talentId"])
        (job,) = edited["profile"]["work"]
        self.assertIsNone(job.get("companyName"))
        self.assertEqual(job["positionTitle"], "仓管员")
        self.assertEqual(job["startDate"], "2020-01-01")
        self.assertEqual(
            {row["key_type"] for row in self.active_identities(resume_id)}, {"EMAIL"}
        )
        worker = ProfileWorker(self.engine, "employer-test")
        state, staged = worker._stage(owner)
        self.assertEqual(state, "staged")
        self.assertEqual(worker._publish(staged, worker._generate(staged)), "published")
        portrait = self.envelope(self.client.get(f"/v1/talent-portraits/{owner}"))
        self.assertEqual(portrait["state"], ProfileState.AVAILABLE)
        self.assertNotIn(marker, str(portrait))
        self.assertEqual(
            self.profile_header(owner)["published_resume_revision"], edited["revision"]
        )

    def test_correcting_only_phone_preserves_owner_and_refreshes_portrait(self):
        worker = ProfileWorker(self.engine, "contact-correction-test")

        def publish(owner):
            state, staged = worker._stage(owner)
            self.assertEqual(state, "staged")
            self.assertEqual(
                worker._publish(staged, worker._generate(staged)), "published"
            )
            return self.profile_header(owner)

        for is_wechat in (True, False):
            with self.subTest(is_wechat=is_wechat):
                profile = self.facts()
                number = f"139{uuid4().int % 10**8:08d}"
                profile["contacts"] = [{"contactType": 1, "value": number}]
                source = self.process(profile)
                self.assertEqual(source["talentConstructionPath"], "auto_new")
                resume_id, owner = source["id"], int(source["talentId"])
                phone_id = self.contact_ids(resume_id)[1]
                self.assertEqual(
                    self.projection(owner)["resume_contact_phone_id"], phone_id
                )
                original = publish(owner)

                # The number was either a WeChat ID or a temporary relay number.
                profile["contacts"] = (
                    [{"contactType": 3, "value": number}] if is_wechat else []
                )
                edited = self.save(resume_id, source["revision"], profile)
                self.assertEqual(edited["talentId"], source["talentId"])
                self.assertEqual(edited["confirmedAt"], source["confirmedAt"])
                self.assertGreater(edited["revision"], source["revision"])
                (previous,) = self.rows(
                    "SELECT state FROM talent_identity WHERE source_resume_id=:id "
                    "AND talent_id=:owner AND source_record_id=:phone "
                    "AND key_type='PHONE' AND is_deleted=0",
                    id=resume_id,
                    owner=owner,
                    phone=phone_id,
                )
                self.assertEqual(previous["state"], 2)
                contacts = self.contact_ids(resume_id)
                self.assertEqual(set(contacts), {3} if is_wechat else set())
                expected = []
                if is_wechat:
                    digest = self.service.archive.crypto.identity_hash(
                        "WECHAT", "EXACT", number
                    )
                    expected.append(("WECHAT", digest, contacts[3], owner))
                self.assertEqual(
                    [
                        (
                            r["key_type"],
                            r["key_hash"],
                            r["source_record_id"],
                            r["talent_id"],
                        )
                        for r in self.active_identities(resume_id)
                        if r["source_type"] == "resume_contact"
                    ],
                    expected,
                )
                projection = self.projection(owner)
                self.assertEqual(projection["resume_primary_id"], int(resume_id))
                self.assertIsNone(projection["resume_contact_phone_id"])
                self.assertEqual(
                    projection["resume_contact_wechat_id"], contacts.get(3)
                )
                self.assertEqual(
                    self.profile_header(owner)["state"], ProfileState.UPDATE_PENDING
                )
                refreshed = publish(owner)
                self.assertEqual(refreshed["state"], ProfileState.AVAILABLE)
                self.assertEqual(
                    refreshed["profile_version"], original["profile_version"] + 1
                )
                self.assertEqual(refreshed["published_resume_id"], int(resume_id))
                self.assertEqual(
                    refreshed["published_resume_revision"], edited["revision"]
                )

    def test_recheck_does_not_automatically_bind_a_rejected_candidate_after_edit(self):
        exact = self.facts()
        owner = self.process(exact)
        draft = self.process({**exact, "work": []})
        (candidate,) = draft["matchCandidates"]
        self.assertEqual(candidate["talentId"], owner["talentId"])
        # Historical record created by an older release; the public reject action no longer exists.
        with self.engine.begin() as connection:
            connection.execute(
                text(
                    "UPDATE talent_match_candidate SET status=:rejected, bind_type=0 "
                    "WHERE resume_id=:resume AND talent_id=:owner AND is_deleted=0"
                ),
                {
                    "rejected": MatchStatus.REJECTED,
                    "resume": draft["id"],
                    "owner": owner["talentId"],
                },
            )
        revised = self.save(draft["id"], draft["revision"], exact)
        result = self.action(revised, "talent-recheck")
        self.assertEqual(
            (result["status"], result["talentId"], result["confirmedAt"]),
            (ResumeStatus.PARSED, None, draft["confirmedAt"]),
        )
        self.assertEqual(result["matchCandidates"], [])
        history = self.rows(
            "SELECT status, talent_id FROM talent_match_candidate WHERE resume_id=:id AND is_deleted=0",
            id=draft["id"],
        )
        self.assertCountEqual(
            [(row["status"], row["talent_id"]) for row in history],
            [
                (MatchStatus.REJECTED, int(owner["talentId"])),
            ],
        )

    def test_warning_keeps_archived_resume_unassigned_after_recheck(self):
        profile = self.facts()
        outcome = parse_structured_profile(profile)
        outcome.warnings.extend(
            [REVIEW_PROOF, "转写内容疑似多人合件，请核对姓名与经历归属。"]
        )
        draft = self.complete_with_outcome(profile, outcome)
        self.assertEqual(
            (draft["status"], draft["talentId"]), (ResumeStatus.PARSED, None)
        )
        self.assertIsNone(draft["talentConstructionPath"])
        rechecked = self.action(draft, "talent-recheck")
        self.assertEqual(
            (rechecked["status"], rechecked["talentId"], rechecked["matchCandidates"]),
            (
                ResumeStatus.PARSED,
                None,
                [],
            ),
        )
        approved = self.confirm(rechecked)
        self.assertEqual(
            (approved["status"], approved["talentOutcome"]),
            (ResumeStatus.PARSED, "new"),
        )
        self.assertEqual(approved["talentConstructionPath"], "manual_review")
        self.assertIsNotNone(approved["talentId"])

    def test_recheck_cannot_automatically_bind_using_contact_absent_from_parse_evidence(
        self,
    ):
        profile = self.facts()
        parsed = self.process(profile, allowed=False)
        profile["contacts"] = [
            {"contactType": 2, "value": f"updated-{uuid4().hex}@example.invalid"}
        ]
        edited = self.save(parsed["id"], parsed["revision"], profile)
        allowed = self.set_permission(edited, allowed=True)
        rechecked = self.action(allowed, "talent-recheck")
        self.assertEqual(
            (rechecked["status"], rechecked["talentId"], rechecked["confirmedAt"]),
            (ResumeStatus.PARSED, None, parsed["confirmedAt"]),
        )
        self.assertFalse(self.active_identities(parsed["id"]))

    def test_confirmed_reparse_keeps_owner_without_indexing_an_unproven_contact(self):
        profile = self.facts()
        first = self.process(profile)
        queued = self.action(first, "parse-tasks", want=202)
        resume_id, task_id = int(queued["id"]), int(queued["latestTask"]["id"])
        claim = self.service.archive.claim(resume_id, task_id, "test-worker", 360)
        outcome = parse_structured_profile(profile)
        outcome.profile = outcome.profile.model_copy(
            update={
                "contacts": [
                    *outcome.profile.contacts,
                    Contact(contact_type=1, value=f"139{uuid4().int % 10**8:08d}"),
                ]
            }
        )
        self.assertTrue(
            self.service.archive.finish(
                resume_id, task_id, "test-worker", claim["revision"], outcome
            )
        )
        finished = self.detail(first["id"])
        self.assertEqual(
            (finished["status"], finished["talentId"]),
            (ResumeStatus.PARSED, first["talentId"]),
        )
        self.assertEqual(
            {mark["key_type"] for mark in self.active_identities(first["id"])},
            {"EMAIL", "COMPANY_NAME"},
        )

    def test_revoking_during_confirmed_reparse_prevents_worker_from_restoring_identity(
        self,
    ):
        profile = self.facts()
        first = self.process(profile)
        queued = self.action(first, "parse-tasks", want=202)
        resume_id, task_id = int(queued["id"]), int(queued["latestTask"]["id"])
        claim = self.service.archive.claim(resume_id, task_id, "test-worker", 360)
        running = self.detail(first["id"])
        self.assertEqual(running["status"], ResumeStatus.PARSING)
        revoked = self.set_permission(running, allowed=False)
        self.assertEqual(
            (revoked["status"], revoked["talentId"], revoked["identityMatchAllowed"]),
            (
                ResumeStatus.PARSING,
                first["talentId"],
                False,
            ),
        )
        self.assertFalse(self.active_identities(first["id"]))
        self.assertTrue(
            self.service.archive.finish(
                resume_id,
                task_id,
                "test-worker",
                claim["revision"],
                parse_structured_profile(profile),
            )
        )
        finished = self.detail(first["id"])
        self.assertEqual(
            (
                finished["status"],
                finished["talentId"],
                finished["identityMatchAllowed"],
            ),
            (
                ResumeStatus.PARSED,
                first["talentId"],
                False,
            ),
        )
        self.assertEqual(finished["confirmedAt"], first["confirmedAt"])
        self.assertFalse(self.active_identities(first["id"]))

    def test_concurrent_parse_completion_serializes_first_seen_contact(self):
        source = self.facts()
        # Independent documents acquired in parallel, with the same contact and corroborating facts.
        receipts = []
        for location in ("青岛", "上海"):
            profile = dict(
                source, basic={**source["basic"], "currentLocation": location}
            )
            receipt = self.submit(profile)
            resume_id, task_id = int(receipt["resumeId"]), int(receipt["taskId"])
            claim = self.service.archive.claim(resume_id, task_id, "talent-test", 360)
            receipts.append(
                (
                    resume_id,
                    task_id,
                    claim["revision"],
                    parse_structured_profile(profile),
                )
            )
        barrier = Barrier(2)

        def complete(args):
            resume_id, task_id, revision, outcome = args
            barrier.wait(timeout=10)
            return self.service.archive.finish(
                resume_id, task_id, "talent-test", revision, outcome
            )

        with ThreadPoolExecutor(max_workers=2) as pool:
            self.assertEqual(list(pool.map(complete, receipts)), [True, True])
        records = [self.detail(str(args[0])) for args in receipts]
        self.assertCountEqual(
            [r["talentOutcome"] for r in records], ["new", "existing"]
        )
        self.assertEqual(records[0]["talentId"], records[1]["talentId"])

    def test_batch_receipt_survives_replay_and_distinguishes_new_from_existing(self):
        source = self.facts()
        phone = f"139{uuid4().int % 10**8:08d}"
        known = self.process(source)
        contents = [
            f"姓名：合成建档测试\n手机号：{phone}\n",
            f"姓名：{source['basic']['name']}\n邮箱：{source['contacts'][0]['value']}\n",
        ]
        files = [
            ("files", (f"qa-{i}.txt", body.encode(), "text/plain"))
            for i, body in enumerate(contents)
        ]
        metadata = json.dumps({"batchKey": str(uuid4())})

        def upload():
            return self.envelope(
                self.client.post(
                    "/v1/files/uploads/resume", data={"metadata": metadata}, files=files
                ),
                202,
            )

        batch = upload()
        first, second = self.parse([r["resumeId"] for r in batch["items"]])
        self.assertEqual(first["talentOutcome"], "new")
        self.assertIsNone(second["talentId"])
        self.confirm(second, talent_id=known["talentId"])
        detail = self.envelope(
            self.client.get(f"/v1/parsing/batches/resume/{batch['id']}")
        )
        self.assertEqual(
            [(r["talentOutcome"], r["talentId"]) for r in detail["items"]],
            [("new", first["talentId"]), ("existing", known["talentId"])],
        )
        self.assertEqual(
            [row["talentConstructionPath"] for row in detail["items"]],
            ["auto_new", "manual_review"],
        )
        target = self.process(self.facts())
        moved = self.rebind(first, target["talentId"])
        replay = upload()
        self.assertEqual(replay["id"], batch["id"])
        self.assertEqual(
            (replay["items"][0]["talentOutcome"], replay["items"][0]["talentId"]),
            ("existing", target["talentId"]),
        )
        self.action(moved, "invalidate")
        detail = self.envelope(
            self.client.get(f"/v1/parsing/batches/resume/{batch['id']}")
        )
        invalid = detail["items"][0]
        self.assertEqual(
            (
                invalid["resumeId"],
                invalid["status"],
                invalid["talentId"],
                invalid["talentOutcome"],
            ),
            (
                first["id"],
                ResumeStatus.FAILED,
                None,
                None,
            ),
        )
