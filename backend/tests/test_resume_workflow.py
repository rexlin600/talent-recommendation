import asyncio
import io
import json
import os
import unittest
from datetime import datetime, timedelta
from pathlib import Path
from tempfile import SpooledTemporaryFile
from time import monotonic, sleep
from unittest.mock import patch
from urllib.parse import urlsplit
from uuid import NAMESPACE_URL, uuid4, uuid5
from zipfile import ZipFile

from cryptography.fernet import Fernet
from fastapi.testclient import TestClient
from httpx import ASGITransport, AsyncClient
from sqlalchemy import select, text, update

from app.apps.web.main import create_app
from app.cli.object_storage_cli import ObjectStore
from app.common.enums.resume_enums import ParseStatus, ResumeStatus
from app.common.util.database_util import database_lock
from app.common.util.resume_mapping_util import parse_structured_profile
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.dao.parsing.batches import add_progress
from app.dao.resume.archive import ResumeDAO
from app.dao.resume.contacts import resume_contact_rows
from app.dao.resume.skill_levels import skill_archive_code
from app.dao.system.operations import write_operation_log
from app.exception.error_codes import ErrorCode
from app.exception.resume_errors import CloudError
from app.models.resume import (
    resume,
    resume_archive_state,
    resume_award,
    resume_basic,
    resume_education,
    resume_intent,
    resume_language,
    resume_link,
    resume_parse_snapshot,
    resume_parse_task,
    resume_project_experience,
    resume_skill,
    resume_work_experience,
)
from app.schemas.resume.parsing import ParseOutcome, ParseStageConsumption
from app.schemas.resume.profile import ResumeProfile
from app.schemas.resume.request import ResumeAction
from app.schemas.resume.response import EvidenceItem
from tests.test_resume_pdf import native_pdf

BASE = "/v1/resumes"
PHONE = "13800138000"
SYNTHETIC_TEXT = (
    "姓名：上传测试候选人\n手机号：13800138000\n公司：测试企业\n职位：工程师\n"
).encode()


@unittest.skipUnless(
    os.environ.get("RESUME_WORKFLOW_TEST_URL"),
    "Set RESUME_WORKFLOW_TEST_URL to an isolated, migrated Docker MySQL schema.",
)
class ResumeWorkflowTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        from app.services.resume.service import ResumeService

        local_settings = Settings()
        local_url = local_settings.require_database_url()
        cls.settings = Settings(
            database_url=os.environ["RESUME_WORKFLOW_TEST_URL"],
            recommendation_es_prefix=None,
            dashscope_api_key=None,
            resume_parser_cloud_enabled=False,
            resume_data_key=Fernet.generate_key().decode(),
            object_store_bucket=f"resume-workflow-{uuid4().hex}",
        )
        test_url = cls.settings.require_database_url()
        if test_url.database == local_url.database or test_url.host not in {
            "127.0.0.1",
            "localhost",
            "::1",
        }:
            raise ValueError("Workflow tests require a separate local MySQL schema.")
        host = urlsplit(cls.settings.object_store_endpoint or "").hostname
        if (
            host not in {"127.0.0.1", "localhost", "::1"}
            or cls.settings.object_store_provider != "s3"
        ):
            raise ValueError("Workflow tests require local MinIO.")

        cls.store = ObjectStore(cls.settings)
        cls.store.client.create_bucket(Bucket=cls.store.bucket)
        cls.addClassCleanup(cls.delete_test_bucket)
        cls.engine = database_engine(cls.settings)
        cls.addClassCleanup(cls.engine.dispose)
        cls.service = ResumeService(cls.engine, cls.settings, store=cls.store)
        if close := getattr(cls.service, "close", None):
            cls.addClassCleanup(close)
        cls.app = create_app(cls.service)

    @classmethod
    def delete_test_bucket(cls):
        for key, _ in cls.store.list_resume_objects(""):
            cls.store.delete(key)
        cls.store.client.delete_bucket(Bucket=cls.store.bucket)

    def setUp(self):
        self.client = self.enterContext(TestClient(self.app))

    def envelope(self, response, want=200):
        self.assertEqual(response.status_code, want)
        body = response.json()
        self.assertEqual(body["requestId"], response.headers["X-Request-ID"])
        self.assertEqual(body["status"], "ok" if want < 400 else "error")
        return body["data"] if want < 400 else body

    def upload(self, files, *, batch_key=None, want=202, allowed=False):
        key = batch_key or str(uuid4())
        response = self.client.post(
            "/v1/files/uploads/resume",
            data={
                "metadata": json.dumps(
                    {"batchKey": key, "identityMatchAllowed": allowed}
                )
            },
            files=[("files", (name, body, media)) for name, body, media in files],
        )
        return self.envelope(response, want)

    def profile(self, name, *, phone=PHONE):
        return {
            "basic": {"name": name, "currentLocation": "测试市", "workStartYear": 2020},
            "contacts": [{"contactType": 1, "value": phone}],
            "work": [{"companyName": "=1+2", "positionTitle": "测试工程师"}],
            "projects": [{"workIndex": 0, "projectName": "测试项目"}],
        }

    def upload_profile(self, source_key, profile, *, allowed=False):
        """Upload real bytes and substitute only deterministic fixture parsing."""
        outcome = parse_structured_profile(profile)
        blob = outcome.raw_text.encode()
        if not hasattr(self, "_fixture_parse_outcomes"):
            self._fixture_parse_outcomes = {}
            real_parse = self.service.parser.parse

            def parse_fixture(record, task_id, data, **kwargs):
                raw = record.get("reusable_raw_text")
                key = data if data is not None else raw.encode() if raw else None
                if key in self._fixture_parse_outcomes:
                    result = self._fixture_parse_outcomes[key]
                    now = datetime.now()
                    result.parsing = ParseStageConsumption(
                        started_at=now, finished_at=now
                    )
                    return result
                return real_parse(record, task_id, data, **kwargs)

            self.enterContext(
                patch.object(self.service.parser, "parse", side_effect=parse_fixture)
            )
        self._fixture_parse_outcomes[blob] = outcome
        result = self.envelope(
            self.client.post(
                "/v1/files/uploads/resume",
                data={
                    "metadata": json.dumps(
                        {
                            "batchKey": str(uuid5(NAMESPACE_URL, source_key)),
                            "channelCode": 201,
                            "ingestMethod": 2,
                            "identityMatchAllowed": allowed,
                        }
                    )
                },
                files={"files": ("fixture-profile.txt", blob, "text/plain")},
            ),
            202,
        )["items"][0]
        return result | {"taskId": self.detail(result["resumeId"])["latestTask"]["id"]}

    def detail(self, resume_id):
        response = self.client.get(f"{BASE}/{resume_id}")
        self.assertIn("no-store", response.headers["Cache-Control"])
        return self.envelope(response)

    def save(self, resume_id, revision, profile, *, want=200):
        return self.envelope(
            self.client.put(
                f"{BASE}/{resume_id}/profile",
                json={
                    "expectedRevision": revision,
                    "reason": "测试修订",
                    "profile": profile,
                },
            ),
            want,
        )

    def confirm(self, data, *, talent_id=None, want=200):
        target = (
            {"mode": "existing", "talentId": talent_id}
            if talent_id
            else {"mode": "new"}
        )
        return self.envelope(
            self.client.put(
                f"{BASE}/{data['id']}/profile",
                json={
                    "expectedRevision": data["revision"],
                    "decision": "confirm",
                    "talent": target,
                    "reason": "测试复核",
                },
            ),
            want,
        )

    def action(self, data, action, *, want=200, **extra):
        review = {
            "confirm": "confirm",
            "retain-review": "retain",
            "invalidate": "invalidate",
        }
        if action in review:
            extra = {**extra, "decision": review[action]}
            action = "profile"
        root = (
            "/v1/parsing/records/resume"
            if action in {"parse-tasks", "cancel-parse", "reparse-review"}
            else BASE
        )
        route_action = "cancel" if action == "cancel-parse" else action
        path = f"{root}/{data['id']}/{route_action}"
        if action == "talent-recheck":
            path = f"/v1/talents/resume-ownership/{data['id']}/recheck"
        if action == "parse-tasks":
            path = f"/v1/parsing/records/{data['id']}/retry"
            extra = {**extra, "purpose": "resume"}
        return self.envelope(
            self.client.request(
                "PUT" if action == "profile" else "POST",
                path,
                json={
                    "expectedRevision": data["revision"],
                    "reason": "测试处理",
                    **extra,
                },
            ),
            want,
        )

    def attempts(self, resume_id):
        return self.envelope(
            self.client.get(f"/v1/parsing/records/resume/{resume_id}/history")
        )

    def wait_for(self, fetch, condition):
        deadline = monotonic() + 12
        while monotonic() < deadline:
            data = fetch()
            if condition(data):
                return data
            sleep(0.05)
        self.fail("Worker state failed to reach the expected terminal outcome.")

    def parse(self, resume_ids):
        self.service.dispatch_parse(limit=10, lease_seconds=360)
        return [
            self.wait_for(
                lambda resume_id=resume_id: self.detail(resume_id),
                lambda row: (
                    row["status"]
                    in {
                        ResumeStatus.PARSED,
                        ResumeStatus.FAILED,
                    }
                ),
            )
            for resume_id in resume_ids
        ]

    def expire_lease(self, resume_id, task_id):
        with self.engine.begin() as connection:
            connection.execute(
                update(resume)
                .where(resume.c.id == int(resume_id))
                .values(status=ResumeStatus.PARSING),
            )
            previous = connection.scalar(
                select(resume_parse_task.c.status).where(
                    resume_parse_task.c.id == int(task_id)
                )
            )
            connection.execute(
                update(resume_parse_task)
                .where(resume_parse_task.c.id == int(task_id))
                .values(
                    status=ParseStatus.RUNNING,
                    locked_by="expired-worker",
                    started_at=datetime(2000, 1, 1),
                    lease_expire_at=datetime(2000, 1, 1, 0, 1),
                ),
            )
            add_progress(
                connection, int(task_id), old=previous, new=ParseStatus.RUNNING
            )

    def make_retry_due(self, task_id):
        with self.engine.begin() as connection:
            connection.execute(
                update(resume_parse_task)
                .where(resume_parse_task.c.id == task_id)
                .values(retry_at=datetime(2000, 1, 1))
            )

    def test_batch_replay_item_failure_original_storage_and_worker_evidence(self):
        key = str(uuid4())
        files = [
            ("original.txt", SYNTHETIC_TEXT, "text/plain"),
            ("empty.txt", b"", "text/plain"),
        ]
        first = self.upload(files, batch_key=key)
        self.assertEqual((first["acceptedCount"], first["rejectedCount"]), (1, 1))
        original, rejected = first["items"]
        self.assertIsNone(rejected["resumeId"])
        self.assertTrue(rejected["errorCode"])
        resume_id = original["resumeId"]
        repeated = self.upload(files, batch_key=key)
        self.assertEqual(repeated["id"], first["id"])
        self.assertEqual(repeated["items"][0]["resumeId"], resume_id)
        self.assertTrue(repeated["items"][0]["replayed"])
        self.upload(
            [("original.txt", b"changed", "text/plain")], batch_key=key, want=409
        )
        listed = self.envelope(
            self.client.get(f"/v1/parsing/batches/resume/{first['id']}")
        )
        self.assertEqual(listed["items"][0]["resumeId"], resume_id)

        original_response = self.client.get(f"/v1/files/originals/resume/{resume_id}")
        self.assertEqual(original_response.status_code, 200)
        self.assertEqual(original_response.content, SYNTHETIC_TEXT)
        self.assertIn("original.txt", original_response.headers["Content-Disposition"])
        self.assertIn("no-store", original_response.headers["Cache-Control"])
        (parsed,) = self.parse([resume_id])
        self.assertEqual(parsed["status"], ResumeStatus.PARSED)
        attempts = self.attempts(resume_id)
        self.assertEqual([row["status"] for row in attempts], [ParseStatus.SUCCEEDED])
        evidence = self.client.get(
            f"/v1/parsing/records/resume/{resume_id}/attempts/{attempts[0]['id']}/evidence"
        )
        self.assertIn("no-store", evidence.headers["Cache-Control"])
        self.envelope(evidence)
        self.assertNotIn(PHONE, evidence.text)

    def test_optional_field_errors_preserve_warnings_and_allow_automatic_assignment(
        self,
    ):
        phone = f"139{uuid4().int % 10**8:08d}"
        source = f"姓名：林样例\n电话号码：{phone}\n出生日期：6.15\n主页：www.example.invalid\n公司：示例公司"
        payload = {
            "profile": {
                "basic": {"name": "林样例", "birthMonth": 6, "birthDay": 15},
                "contacts": [{"contactType": 1, "value": phone}],
                "work": [{"companyName": "示例公司"}],
                "links": [{"linkType": 1, "url": "www.example.invalid"}],
            },
            "evidence": [
                {"field": "basic.name", "quote": "林样例"},
                {"field": "contacts.0.value", "quote": phone},
                {"field": "work.0.companyName", "quote": "公司：示例公司"},
                {"field": "links.0.url", "quote": "www.example.invalid"},
            ],
        }
        batch = self.envelope(
            self.client.post(
                "/v1/files/uploads/resume",
                data={
                    "metadata": json.dumps(
                        {"batchKey": str(uuid4()), "identityMatchAllowed": True}
                    )
                },
                files=[("files", ("sample.txt", source.encode(), "text/plain"))],
            ),
            202,
        )
        resume_id = batch["items"][0]["resumeId"]
        with (
            patch.object(self.settings, "resume_parser_cloud_enabled", True),
            patch.object(
                self.service.parser.cloud,
                "mapping",
                return_value=(json.dumps(payload), False),
            ) as mapping,
        ):
            (draft,) = self.parse([resume_id])
        mapping.assert_called_once()
        self.assertEqual(draft["latestTask"]["status"], ParseStatus.SUCCEEDED)
        self.assertEqual(draft["status"], ResumeStatus.PARSED)
        self.assertIsNotNone(draft["talentId"])
        self.assertEqual(draft["talentOutcome"], "new")
        self.assertIsNone(draft["profile"]["basic"]["birthDay"])
        self.assertEqual(draft["profile"]["work"][0]["companyName"], "示例公司")
        self.assertEqual(draft["profile"]["links"], [])
        task_id = draft["latestTask"]["id"]
        response = self.client.get(
            f"/v1/parsing/records/resume/{resume_id}/attempts/{task_id}/evidence"
        )
        self.assertNotIn(phone, response.text)
        evidence = self.envelope(response)
        self.assertTrue(any("个人作品" in w for w in evidence["warnings"]))
        self.assertTrue(any("出生日期" in w for w in evidence["warnings"]))
        self.assertFalse(
            any(e["field"].startswith("links.") for e in evidence["evidence"])
        )

    def test_anonymous_fallback_keeps_school_and_requires_name_before_confirmation(
        self,
    ):
        source = "个人简历\n教育经历\n学校：示例大学\n工作经历\n客户电话：13800138000"
        batch = self.upload([("匿名.txt", source.encode(), "text/plain")])
        resume_id = batch["items"][0]["resumeId"]
        with (
            patch.object(self.settings, "resume_parser_cloud_enabled", True),
            patch.object(
                self.service.parser.cloud, "mapping", return_value=("bad", False)
            ),
        ):
            (draft,) = self.parse([resume_id])
        self.assertEqual(draft["status"], ResumeStatus.PARSED)
        self.assertIsNone(draft["profile"]["basic"]["name"])
        self.assertEqual(draft["profile"]["education"][0]["schoolName"], "示例大学")
        self.assertEqual(draft["profile"]["contacts"], [])
        error = self.confirm(draft, want=422)
        self.assertEqual(error["errorCode"], ErrorCode.INVALID_REQUEST.value)
        self.assertEqual(error["errorMsg"], "关联人才前请填写姓名")
        self.assertIsNone(self.detail(resume_id)["talentId"])

    def test_parse_source_preserves_quotes_and_validates_the_task(self):
        name = f"证据复核{uuid4().hex}"
        quotes = [
            "手机号：138-0013-8000",
            "邮箱：review@example.invalid",
            "微信号：source_wx01",
        ]
        excerpt = "姓名：" + name + "\n" + " | ".join(quotes)
        original = (
            excerpt + "\n" + "其他留存原文\n" * 1300 + "留存末尾 manually_changed"
        )
        item = self.upload([("source.txt", original.encode(), "text/plain")])["items"][
            0
        ]
        resume_id = item["resumeId"]
        (draft,) = self.parse([resume_id])
        task_id = draft["profileParseTaskId"]
        base = f"/v1/parsing/records/resume/{resume_id}/attempts/{task_id}"

        def source(**params):
            response = self.client.get(base + "/source", params=params)
            self.assertEqual(response.headers["Cache-Control"], "no-store")
            return self.envelope(response)

        response = source()
        self.assertEqual(response["attemptId"], task_id)
        self.assertEqual(response["rawText"], original)
        self.assertFalse(response["textTruncated"])
        self.assertEqual(
            [
                item["quote"]
                for item in response["evidence"]
                if item["field"].startswith("contacts.")
            ],
            quotes,
        )
        masked = source(maskContacts="true")
        self.assertEqual(
            masked["rawText"],
            original.replace("138-0013-8000", "****")
            .replace("review@example.invalid", "****")
            .replace("source_wx01", "****"),
        )
        self.assertTrue(masked["contactsMaskedInText"])
        self.assertTrue(masked["contactsMaskedInEvidence"])
        self.assertFalse(masked["textTruncated"])
        for value in ("138-0013-8000", "review@example.invalid", "source_wx01"):
            self.assertNotIn(value, json.dumps(masked))
        safe = self.envelope(self.client.get(base + "/evidence"))
        self.assertTrue(safe["textTruncated"])
        self.assertNotIn("留存末尾", safe["redactedText"])
        self.assertNotIn("source_wx01", json.dumps(safe))

        snapshot = resume_parse_snapshot.c
        with self.engine.begin() as connection:
            data = connection.scalar(
                select(snapshot.parsed_json).where(snapshot.id == int(task_id))
            )
            self.assertNotIn("source_wx01", json.dumps(data))
            self.assertTrue(data.pop("evidence_cipher"))
            data.pop("source_text_truncated")
            connection.execute(
                update(resume_parse_snapshot)
                .where(snapshot.id == int(task_id))
                .values(parsed_json=data)
            )

        profile = draft["profile"]
        self.save(
            resume_id,
            draft["revision"],
            {**profile, "contacts": [{"contactType": 3, "value": "manually_changed"}]},
        )
        historical = source()
        self.assertEqual(historical, response)
        self.assertIn("留存末尾 manually_changed", historical["rawText"])
        self.assertEqual(source(maskContacts="true"), masked)
        pending = self.upload_profile(
            f"source-other-{uuid4()}", {"basic": {"name": "另一简历"}}
        )
        self.envelope(
            self.client.get(
                f"/v1/parsing/records/resume/{resume_id}/attempts/{pending['taskId']}/source"
            ),
            404,
        )
        self.envelope(
            self.client.get(
                f"/v1/parsing/records/resume/{pending['resumeId']}/attempts/{pending['taskId']}/source"
            ),
            404,
        )

    def test_parse_source_reports_actual_truncation_and_raw_only_failed_attempt(self):
        original = (
            "姓名：失败原文合成候选人\n微信：wx_unindexed\n" + "抽取留存原文" * 50
        )
        item = self.upload([("failed-source.txt", original.encode(), "text/plain")])[
            "items"
        ][0]
        resume_id = item["resumeId"]
        pending = self.detail(resume_id)
        task_id = pending["latestTask"]["id"]
        archive = self.service.archive
        claimed = archive.claim(int(resume_id), int(task_id), "evidence-worker", 360)
        self.assertTrue(
            archive.finish(
                int(resume_id),
                int(task_id),
                "evidence-worker",
                claimed["revision"],
                ParseOutcome(
                    raw_text=original,
                    failure_code="STRUCTURE_INVALID",
                    warnings=["提取原文超过解析上限，仅保留开头内容。"],
                ),
            )
        )
        data = self.envelope(
            self.client.get(
                f"/v1/parsing/records/resume/{resume_id}/attempts/{task_id}/source"
            )
        )
        self.assertEqual(data["evidence"], [])
        self.assertEqual(data["rawText"], original)
        self.assertTrue(data["textTruncated"])
        masked = self.envelope(
            self.client.get(
                f"/v1/parsing/records/resume/{resume_id}/attempts/{task_id}/source",
                params={"maskContacts": "true"},
            )
        )
        self.assertEqual(masked["evidence"], [])
        self.assertEqual(masked["rawText"], original.replace("wx_unindexed", "****"))
        self.assertTrue(masked["textTruncated"])
        self.assertFalse(masked["contactsMaskedInEvidence"])

    def test_paste_preserves_exact_input_and_exposes_masked_source_before_mapping(self):
        phone = f"139{uuid4().int % 10**8:08d}"
        raw = f" \r\n姓名：粘贴测试候选人\r\n手机号：{phone}\r\n公司：测试企业\r\n  "
        payload = {"requestKey": uuid4().hex, "text": raw}
        with patch.object(self.service, "schedule_parse_dispatch") as dispatch:
            receipt = self.envelope(
                self.client.post(BASE + "/paste", json=payload), 202
            )
            replay = self.envelope(self.client.post(BASE + "/paste", json=payload), 202)
            self.envelope(
                self.client.post(BASE + "/paste", json=payload | {"text": raw + "改"}),
                409,
            )
        self.assertGreaterEqual(dispatch.call_count, 1)
        self.assertTrue(replay["replayed"])
        self.assertEqual(
            (replay["resumeId"], replay["taskId"]),
            (receipt["resumeId"], receipt["taskId"]),
        )
        resume_id, task_id = receipt["resumeId"], receipt["taskId"]
        self.assertTrue(self.attempts(resume_id)[0]["hasSnapshot"])
        path = f"/v1/parsing/records/resume/{resume_id}/attempts/{task_id}/source"
        masked = self.envelope(self.client.get(path, params={"maskContacts": "true"}))
        self.assertEqual(masked["rawText"], raw.replace(phone, "****"))
        self.assertEqual(masked["evidence"], [])
        original = self.client.get(f"/v1/files/originals/resume/{resume_id}")
        self.assertEqual(original.content, raw.encode("utf-8"))

        archive = self.service.archive
        claimed = archive.claim(int(resume_id), int(task_id), "paste-worker", 360)
        self.assertEqual(claimed["reusable_raw_text"], raw)
        self.assertTrue(self.service._parse_one(claimed, int(task_id), "paste-worker"))
        parsed = self.detail(resume_id)
        self.assertEqual(parsed["latestTask"]["status"], ParseStatus.SUCCEEDED)
        parsing, mapping = parsed["parseConsumption"], parsed["mappingConsumption"]
        times = [
            datetime.fromisoformat(stage[key])
            for stage in (parsing, mapping)
            for key in ("startedAt", "finishedAt")
        ]
        self.assertEqual(times, sorted(times))
        self.assertEqual((parsing["totalTokens"], mapping["totalTokens"]), (0, 0))
        self.assertIs(parsed["identityMatchAllowed"], True)
        self.assertEqual(parsed["status"], ResumeStatus.PARSED)
        self.assertEqual(parsed["talentOutcome"], "new")
        self.assertEqual(self.envelope(self.client.get(path))["rawText"], raw)

    def test_file_source_checkpoint_survives_unexpected_mapping_failure_and_can_retry(
        self,
    ):
        raw = "姓名：留存原文候选人\n联系方式：13800138000\n职位：工程师"
        item = self.upload([("known-original.txt", raw.encode(), "text/plain")])[
            "items"
        ][0]
        resume_id = item["resumeId"]
        task_id = self.detail(resume_id)["latestTask"]["id"]
        claimed = self.service.archive.claim(
            int(resume_id), int(task_id), "file-worker", 360
        )
        path = f"/v1/parsing/records/resume/{resume_id}/attempts/{task_id}/source"

        def fail_after_checkpoint(source):
            checkpoint = self.service.parse_source(
                resume_id, task_id, mask_contacts=True
            )
            self.assertEqual(checkpoint.raw_text, source.value.replace(PHONE, "****"))
            self.assertEqual(checkpoint.evidence, [])
            raise RuntimeError("synthetic mapper failure")

        with patch(
            "app.services.resume.parsing.map_local_profile",
            side_effect=fail_after_checkpoint,
        ) as mapper:
            self.assertTrue(
                self.service._parse_one(claimed, int(task_id), "file-worker")
            )
        mapper.assert_called_once()
        detail = self.detail(resume_id)
        self.assertEqual(detail["latestTask"]["status"], ParseStatus.FAILED)
        self.assertEqual(self.envelope(self.client.get(path))["rawText"], raw)
        retry = self.envelope(
            self.client.post(
                f"/v1/parsing/records/{resume_id}/retry",
                json={
                    "purpose": "resume",
                    "expectedRevision": detail["revision"],
                    "reason": "验证原文重试",
                },
            ),
            202,
        )
        retry_id = int(retry["latestTask"]["id"])
        self.assertNotEqual(str(retry_id), task_id)
        latest, retained = self.attempts(resume_id)
        self.assertEqual((latest["id"], latest["hasSnapshot"]), (str(retry_id), False))
        self.assertEqual((retained["id"], retained["hasSnapshot"]), (task_id, True))
        claimed = self.service.archive.claim(
            int(resume_id), retry_id, "retry-worker", 360
        )
        self.assertEqual(claimed["reusable_raw_text"], raw)
        self.assertTrue(self.service._parse_one(claimed, retry_id, "retry-worker"))
        self.assertEqual(
            self.detail(resume_id)["latestTask"]["status"], ParseStatus.SUCCEEDED
        )
        self.assertEqual(
            self.client.get(f"/v1/files/originals/resume/{resume_id}").content,
            raw.encode(),
        )

    def test_legacy_empty_pdf_retry_reads_original_and_creates_talent(self):
        pdf = native_pdf("a7" * 26, image_height=760)
        item = self.upload([("scan.pdf", pdf, "application/pdf")], allowed=True)[
            "items"
        ][0]
        resume_id = item["resumeId"]
        archive = self.service.archive
        task_id = int(self.detail(resume_id)["latestTask"]["id"])
        claimed = archive.claim(int(resume_id), task_id, "old-parser", 360)
        failed = ParseOutcome(raw_text="文档无可读文字", failure_code="NOT_RESUME")
        self.assertTrue(
            archive.finish(
                int(resume_id), task_id, "old-parser", claimed["revision"], failed
            )
        )
        revision = self.detail(resume_id)["revision"]
        retry = archive.retry(
            resume_id,
            ResumeAction(expected_revision=revision, reason="按原始扫描页重试"),
        )
        retry_id = int(retry.latest_task.id)
        claimed = archive.claim(int(resume_id), retry_id, "scan-parser", 360)
        self.assertNotIn("reusable_raw_text", claimed)
        raw = "姓名：林样例\n手机号：13900000123\n工作经历\n示例企业"
        mapped = {
            "profile": {
                "basic": {"name": "林样例"},
                "contacts": [{"contactType": 1, "value": "13900000123"}],
            },
            "evidence": [
                {"field": "basic.name", "quote": "林样例"},
                {"field": "contacts.0.value", "quote": "13900000123"},
            ],
        }
        with (
            patch.object(self.settings, "resume_parser_cloud_enabled", True),
            patch.object(
                self.service.parser.cloud, "vision", return_value=(raw, False)
            ) as vision,
            patch.object(
                self.service.parser.cloud,
                "mapping",
                return_value=(json.dumps(mapped), False),
            ),
            patch.object(self.service.parser.cloud, "document") as document,
        ):
            self.assertTrue(self.service._parse_one(claimed, retry_id, "scan-parser"))
        vision.assert_called_once()
        document.assert_not_called()
        detail = self.detail(resume_id)
        self.assertEqual(detail["status"], ResumeStatus.PARSED)
        self.assertIsNotNone(detail["talentId"])
        self.assertEqual(
            archive.parse_source(
                resume_id, str(retry_id), mask_contacts=False
            ).raw_text,
            raw,
        )

    def test_docx_native_text_survives_cloud_failure_without_short_circuiting_retry(
        self,
    ):
        word = io.BytesIO()
        native = "姓名：本地提取候选人"
        full = f"{native}\n职位：云端转写补充内容"
        with ZipFile(word, "w") as archive:
            archive.writestr(
                "word/document.xml",
                '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
                f"<w:body><w:p><w:r><w:t>{native}</w:t></w:r></w:p></w:body></w:document>",
            )
        item = self.upload(
            [
                (
                    "native-fallback.docx",
                    word.getvalue(),
                    "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
                )
            ]
        )["items"][0]
        resume_id = item["resumeId"]
        first = self.detail(resume_id)["latestTask"]["id"]
        parser = self.service.parser

        def failed_transcription(record, task_id, blob, extension):
            self.assertEqual(
                (task_id, blob, extension), (int(first), word.getvalue(), "docx")
            )
            self.assertEqual(
                self.service.parse_source(resume_id, first).raw_text, native
            )
            raise CloudError("CLOUD_REJECTED")

        def verify_ready_for_structuring(task_id, source):
            self.assertEqual(source.value, full)
            self.assertEqual(
                self.service.parse_source(resume_id, str(task_id)).raw_text, full
            )
            return ParseOutcome(profile=ResumeProfile(basic={"name": "本地提取候选人"}))

        claimed = self.service.archive.claim(
            int(resume_id), int(first), "native-worker", 360
        )
        with (
            patch.object(parser.settings, "resume_parser_cloud_enabled", True),
            patch.object(
                parser.cloud, "document", side_effect=failed_transcription
            ) as transcription,
        ):
            self.assertTrue(
                self.service._parse_one(claimed, int(first), "native-worker")
            )
        transcription.assert_called_once()
        detail = self.detail(resume_id)
        self.assertEqual(detail["latestTask"]["failureCode"], "CLOUD_REJECTED")
        source = self.service.parse_source(resume_id, first)
        self.assertEqual(source.raw_text, native)
        self.assertTrue(
            any("完整转写仍待完成" in warning for warning in source.warnings)
        )

        retry = self.envelope(
            self.client.post(
                f"/v1/parsing/records/{resume_id}/retry",
                json={
                    "purpose": "resume",
                    "expectedRevision": detail["revision"],
                    "reason": "重新完整转写",
                },
            ),
            202,
        )
        second = int(retry["latestTask"]["id"])
        reclaimed = self.service.archive.claim(
            int(resume_id), second, "full-worker", 360
        )
        self.assertNotIn("reusable_raw_text", reclaimed)
        with (
            patch.object(parser.settings, "resume_parser_cloud_enabled", True),
            patch.object(
                parser.cloud, "document", return_value=(full, False)
            ) as transcription,
            patch.object(
                parser, "_map_cloud", side_effect=verify_ready_for_structuring
            ),
        ):
            self.assertTrue(self.service._parse_one(reclaimed, second, "full-worker"))
        transcription.assert_called_once()
        self.assertEqual(
            self.detail(resume_id)["latestTask"]["status"], ParseStatus.SUCCEEDED
        )
        self.assertEqual(self.service.parse_source(resume_id, first).raw_text, native)
        self.assertEqual(
            self.service.parse_source(resume_id, str(second)).raw_text, full
        )

    def test_parse_source_recovers_html_attributes_only_from_matching_attachment(self):
        asset = "gender-female@2x.12345678901234567890abcdefabcdef.png"
        original = f"""<!doctype html><html><body>
          <div class="resume-basic-new">
            <div class="resume-basic-new__name">附件验证{uuid4().hex}</div>
            <div class="resume-basic-new__gender">
              <img src="//fecdn3.zhaopin.cn/rd6_zhaopin_com/assets/{asset}">
            </div>
          </div>
        </body></html>""".encode()
        item = self.upload([("attachment.html", original, "text/html")])["items"][0]
        resume_id = item["resumeId"]
        (draft,) = self.parse([resume_id])
        task_id = draft["latestTask"]["id"]
        base = f"/v1/parsing/records/resume/{resume_id}/attempts/{task_id}"

        def gender(data):
            return next(
                item["quote"]
                for item in data["evidence"]
                if item["field"] == "basic.genderCode"
            )

        default = self.envelope(self.client.get(base + "/evidence"))
        self.assertEqual(gender(default), "[邮箱]")
        snapshot = resume_parse_snapshot.c
        with self.engine.begin() as connection:
            data = connection.scalar(
                select(snapshot.parsed_json).where(snapshot.id == int(task_id))
            )
            data.pop("evidence_cipher")
            connection.execute(
                update(resume_parse_snapshot)
                .where(snapshot.id == int(task_id))
                .values(parsed_json=data)
            )

        source = self.envelope(self.client.get(base + "/source"))
        self.assertEqual(gender(source), asset)
        self.assertNotIn(asset, source["rawText"])
        with patch.object(
            self.store, "read", return_value=original + b"<!-- changed -->"
        ):
            mismatched = self.envelope(self.client.get(base + "/source"))
        self.assertIsNone(gender(mismatched))
        self.assertEqual(mismatched["rawText"], source["rawText"])

    def test_busy_upload_does_not_consume_multipart_body(self):
        consumed = False

        def unconsumed_multipart():
            nonlocal consumed
            consumed = True
            yield b"--test-boundary--\r\n"

        with database_lock(self.engine, "resume-intake") as acquired:
            self.assertTrue(acquired)
            response = self.client.post(
                "/v1/files/uploads/resume",
                headers={"Content-Type": "multipart/form-data; boundary=test-boundary"},
                content=unconsumed_multipart(),
            )
        self.envelope(response, 409)
        self.assertFalse(consumed)

    def test_chunked_oversized_request_closes_spool_and_releases_upload_lock(self):
        prefix = (
            b"--test-boundary\r\n"
            b'Content-Disposition: form-data; name="files"; filename="test.txt"\r\n'
            b"Content-Type: text/plain\r\n\r\n"
            b"first file chunk"
        )
        spools = []

        def allocate_spool(*args, **kwargs):
            # The multipart parser owns the file lifetime during the assertion.
            file = SpooledTemporaryFile(*args, **kwargs)  # noqa: SIM115
            spools.append(file)
            self.addCleanup(file.close)
            return file

        async def multipart():
            yield prefix
            yield b"x" * 16

        async def send():
            async with AsyncClient(
                transport=ASGITransport(app=self.app),
                base_url="http://test",
            ) as client:
                return await client.post(
                    "/v1/files/uploads/resume",
                    content=multipart(),
                    headers={
                        "Content-Type": "multipart/form-data; boundary=test-boundary"
                    },
                )

        with (
            patch(
                "app.apps.web.api.files.resume_upload.MAX_BODY_BYTES", len(prefix) + 8
            ),
            patch(
                "starlette.formparsers.SpooledTemporaryFile", side_effect=allocate_spool
            ),
        ):
            response = asyncio.run(send())
        body = self.envelope(response, 413)
        self.assertEqual(body["errorCode"], ErrorCode.RESOURCE_LIMIT.value)
        self.assertEqual(len(spools), 1)
        self.assertTrue(spools[0].closed)
        with database_lock(self.engine, "resume-intake") as acquired:
            self.assertTrue(acquired)

    def test_size_limit_uses_actual_part_bytes_and_reports_oversize_per_item(self):
        with (
            patch("app.apps.web.api.files.resume_upload.UPLOAD_MAX_BYTES", 8),
            patch("app.common.util.resume_upload_util.UPLOAD_MAX_BYTES", 8),
        ):
            batch = self.upload(
                [
                    ("on-limit.txt", b"12345678", "text/plain"),
                    ("over-limit.txt", b"123456789", "text/plain"),
                ]
            )
        self.assertEqual((batch["acceptedCount"], batch["rejectedCount"]), (1, 1))
        accepted, rejected = batch["items"]
        self.assertEqual(rejected["errorCode"], "FILE_TOO_LARGE")
        resume_id = accepted["resumeId"]
        self.assertEqual(
            self.client.get(f"/v1/files/originals/resume/{resume_id}").content,
            b"12345678",
        )
        self.action(self.detail(resume_id), "cancel-parse")

    def test_unchanged_evidenced_reparse_keeps_confirmed_profile_and_records_new_attempt(
        self,
    ):
        batch = self.upload([("evidenced.txt", SYNTHETIC_TEXT, "text/plain")])
        resume_id = batch["items"][0]["resumeId"]
        (parsed,) = self.parse([resume_id])
        self.assertEqual(parsed["status"], ResumeStatus.PARSED)
        first = self.confirm(parsed)
        self.action(first, "parse-tasks", want=202)
        (automatic,) = self.parse([resume_id])
        self.assertEqual(automatic["status"], ResumeStatus.PARSED)
        self.assertEqual(automatic["talentId"], first["talentId"])
        self.assertEqual(automatic["profileParseTaskId"], first["profileParseTaskId"])
        self.assertNotEqual(
            automatic["profileParseTaskId"], automatic["latestTask"]["id"]
        )
        self.assertEqual(automatic["latestTask"]["status"], ParseStatus.SUCCEEDED)
        self.assertEqual(automatic["confirmedAt"], first["confirmedAt"])
        self.assertEqual(automatic["profile"], first["profile"])
        latest = self.envelope(
            self.client.get(
                f"/v1/parsing/records/resume/{resume_id}/attempts/{automatic['latestTask']['id']}/source"
            )
        )
        self.assertIn("测试企业", latest["rawText"])

    def test_work_confirmation_clock_survives_unrelated_edits(self):
        original = self.upload([("clock.txt", SYNTHETIC_TEXT, "text/plain")])
        resume_id = original["items"][0]["resumeId"]
        (parsed,) = self.parse([resume_id])
        profile = self.profile("确认工龄")
        profile["work"][0].update(
            startDate="2020-01-01", startPrecision=2, isOngoing=True
        )
        saved = self.save(resume_id, parsed["revision"], profile)
        first = self.confirm(saved)
        state = resume_archive_state.c

        def stamp():
            with self.engine.connect() as connection:
                return connection.scalar(
                    select(state.work_confirmed_at).where(
                        state.resume_id == int(resume_id)
                    )
                )

        self.assertIsNotNone(stamp())
        old = datetime(2021, 12, 31)
        with self.engine.begin() as connection:
            connection.execute(
                update(resume_archive_state)
                .where(state.resume_id == int(resume_id))
                .values(work_confirmed_at=old)
            )
            connection.execute(
                update(resume_basic)
                .where(resume_basic.c.resume_id == int(resume_id))
                .values(total_work_months=24)
            )
        profile["basic"].update(currentLocation="其他城市", totalWorkMonths=555)
        profile["work"][0].update(responsibilities="新增文字说明")
        edited = self.save(resume_id, first["revision"], profile)
        self.assertEqual(stamp(), old)
        self.assertEqual(edited["profile"]["basic"]["totalWorkMonths"], 24)
        renewed = self.action(edited, "profile", profile=profile, confirmWork=True)
        self.assertGreater(stamp(), old)
        self.assertEqual(renewed["confirmedAt"], first["confirmedAt"])
        self.assertGreater(renewed["profile"]["basic"]["totalWorkMonths"], 24)
        profile["work"][0].update(isOngoing=False, endDate="2022-03-01", endPrecision=2)
        ended = self.save(resume_id, renewed["revision"], profile)
        self.assertEqual(ended["profile"]["basic"]["totalWorkMonths"], 27)

    def test_confirmed_resume_can_be_edited_searched_and_invalidated(self):
        original = self.upload([("confirmed.txt", SYNTHETIC_TEXT, "text/plain")])
        resume_id = original["items"][0]["resumeId"]
        (parsed,) = self.parse([resume_id])
        saved = self.save(resume_id, parsed["revision"], self.profile("确认版候选人"))
        first = self.confirm(saved)
        confirmed_at = first["confirmedAt"]
        self.assertIsNotNone(confirmed_at)
        self.assertEqual(first["status"], ResumeStatus.PARSED)
        self.assertTrue(first["talentId"])
        self.confirm(saved, want=409)
        self.assertEqual(self.detail(resume_id)["confirmedAt"], confirmed_at)
        queued = self.action(first, "parse-tasks", want=202)
        first = self.action(queued, "cancel-parse")
        self.assertEqual(first["status"], ResumeStatus.PARSED)
        self.assertEqual(first["confirmedAt"], confirmed_at)

        with self.engine.connect() as connection:
            [contact] = resume_contact_rows(connection, int(resume_id))
        self.assertEqual(len(contact["value_hash"]), 32)
        self.assertNotIn(PHONE.encode(), contact["value_cipher"])
        listed = self.client.get(BASE, params={"q": "138 0013 8000", "status": 3})
        listed_extensions = {
            item["id"]: item["fileExtension"] for item in self.envelope(listed)["list"]
        }
        self.assertEqual(listed_extensions[resume_id], "txt")
        self.assertNotIn(PHONE, listed.text)
        self.assertNotIn(
            resume_id,
            [
                item["id"]
                for item in self.envelope(
                    self.client.get(BASE, params={"q": PHONE[-4:]})
                )["list"]
            ],
        )

        with self.engine.begin() as connection:
            write_operation_log(
                connection, "job", int(resume_id), action="职位测试记录", actor="test"
            )
        self.assertNotIn("职位测试记录", self.client.get(f"{BASE}/{resume_id}").text)

        current = self.save(resume_id, first["revision"], self.profile("更新版候选人"))
        self.assertEqual(current["profile"]["basic"]["name"], "更新版候选人")
        self.assertEqual(current["confirmedAt"], confirmed_at)
        self.assertEqual(current["talentId"], first["talentId"])

        invalidated = self.action(current, "invalidate")
        self.assertEqual(invalidated["status"], ResumeStatus.FAILED)
        self.assertTrue(invalidated["invalidReason"])
        self.assertIsNone(invalidated["confirmedAt"])
        self.assertIsNone(invalidated["talentId"])
        batch = self.envelope(
            self.client.get(f"/v1/parsing/batches/resume/{original['id']}")
        )
        (item,) = batch["items"]
        self.assertEqual(item["status"], ResumeStatus.FAILED)
        self.assertEqual(item["errorMessage"], invalidated["issue"])
        self.assertIn(invalidated["invalidReason"], item["errorMessage"])

    def test_lease_recovery_retries_then_cancel_blocks_the_old_attempt(self):
        key = f"workflow-lease-{uuid4()}"
        profile = self.profile("租约测试候选人")
        first = self.upload_profile(key, profile)
        repeated = self.upload_profile(key, profile)
        self.assertTrue(repeated["replayed"])
        self.assertEqual(repeated["resumeId"], first["resumeId"])
        self.assertEqual(repeated["taskId"], first["taskId"])
        resumed = first["resumeId"]
        task = first["taskId"]
        self.expire_lease(resumed, task)
        self.service.recover_parse(limit=10, max_attempts=3)
        self.service.recover_parse(limit=10, max_attempts=3)
        attempts = self.attempts(resumed)
        self.assertEqual(
            [(row["attemptNo"], row["status"]) for row in attempts],
            [(2, ParseStatus.PENDING), (1, ParseStatus.FAILED)],
        )
        self.assertEqual(attempts[1]["failureCode"], "LEASE_EXPIRED")
        current = self.detail(resumed)
        result = self.action(current, "cancel-parse")
        self.assertEqual(result["status"], ResumeStatus.FAILED)
        again = self.action(result, "cancel-parse")
        self.assertEqual(again["revision"], result["revision"])
        self.assertEqual(self.attempts(resumed)[0]["status"], ParseStatus.CANCELLED)
        self.service.dispatch_parse(limit=10, lease_seconds=360)
        self.assertEqual(self.attempts(resumed)[0]["status"], ParseStatus.CANCELLED)

    def test_confirmed_profile_persists_all_business_sections_and_field_evidence(self):
        source = ResumeProfile.model_validate(
            {
                "basic": {
                    "name": "全字段合成候选人",
                    "genderCode": 2,
                    "ethnicity": "合成民族",
                    "birthYear": 1996,
                    "birthMonth": 2,
                    "birthDay": 29,
                    "currentLocation": "合成现居",
                    "currentCityCode": "990001",
                    "nativePlace": "合成籍贯",
                    "politicalStatus": "合成面貌",
                    "sourceLocationNote": "合成原文地点",
                    "workStartYear": 2018,
                },
                "contacts": [
                    {"contactType": 1, "value": PHONE},
                    {"contactType": 2, "value": "projection@example.invalid"},
                    {"contactType": 3, "value": "fixture_projection"},
                ],
                "education": [
                    {
                        "schoolName": "合成甲院校",
                        "majorName": "合成甲专业",
                        "degreeName": "合成甲学位",
                        "educationLevel": 3,
                        "isFullTime": True,
                        "startDate": "2014-01-01",
                        "startPrecision": 1,
                        "endDate": "2018-06-01",
                        "endPrecision": 2,
                        "isOngoing": False,
                        "coursework": "合成课程甲、合成课程乙",
                        "activityDescription": "组织合成校园活动。",
                    }
                ],
                "intents": [
                    {
                        "expectedTitle": "合成启航职位",
                        "expectedCity": "合成意向城市",
                        "expectedIndustry": "合成样本行业",
                        "expectedJobType": 1,
                        "isPrimary": True,
                        "salaryText": "12K–15K 元/月·13薪",
                        "salaryMin": "12000",
                        "salaryMax": "15000",
                        "salaryCurrency": "CNY",
                        "salaryPeriod": 1,
                        "salaryMonths": 13,
                        "noticePeriodDays": 14,
                    }
                ],
                "work": [
                    {"companyName": "合成第一公司", "positionTitle": "合成第一职位"},
                    {
                        "companyName": "合成第二公司",
                        "positionTitle": "合成第二职位",
                        "roleName": "合成工作角色",
                        "industryName": "合成工作行业",
                        "employmentType": 1,
                        "departmentName": "合成工作部门",
                        "workCity": "合成工作城市",
                        "teamSize": 6,
                        "startDate": "2020-02-01",
                        "startPrecision": 2,
                        "isOngoing": True,
                        "responsibilities": "合成工作职责。",
                        "workContent": "合成工作正文。",
                        "workAchievements": "合成工作成果。",
                    },
                ],
                "projects": [
                    {
                        "workIndex": 1,
                        "projectName": "合成乙项目",
                        "companyName": "合成第二公司",
                        "positionTitle": "合成项目职位",
                        "roleName": "合成项目角色",
                        "industryName": "合成项目行业",
                        "startDate": "2020-04-15",
                        "startPrecision": 3,
                        "endDate": "2020-12-01",
                        "endPrecision": 2,
                        "isOngoing": False,
                        "responsibilities": "合成项目职责。",
                        "projectContent": "合成项目正文。",
                        "projectAchievements": "合成项目成果。",
                        "techStack": "合成技术栈。",
                    }
                ],
                "certificates": [
                    {
                        "certificateName": "合成证书",
                        "issuerName": "合成颁发机构",
                        "issuedOn": "2022-03-17",
                        "validFrom": "2022-03-18",
                        "validUntil": "2032-03-17",
                    }
                ],
                "awards": [
                    {
                        "awardName": "合成奖项",
                        "issuerName": "合成授予机构",
                        "awardedOn": "2023-02-09",
                        "description": "合成奖项说明。",
                    }
                ],
                "languages": [
                    {
                        "languageName": "合成样本语种",
                        "proficiencyCode": 3,
                        "proficiencyText": "合成语言等级",
                        "validUntil": "2030-04-15",
                    }
                ],
                "skills": [
                    {
                        "skillType": 1,
                        "skillName": "合成样本技能",
                        "proficiencyCode": 4,
                        "yearsOfExperience": "5.5",
                        "lastUsedDate": "2024-03-04",
                    },
                    {
                        "skillType": 2,
                        "skillName": "合成样本工具",
                        "proficiencyCode": 2,
                    },
                ],
                "evaluation": {
                    "summary": "合成自我评价及总结。",
                    "strengths": "合成优点。",
                    "weaknesses": "合成缺点。",
                    "specialties": "合成特长。",
                    "hobbies": "合成兴趣。",
                },
                "links": [
                    {
                        "linkType": 3,
                        "url": "https://example.invalid/projection",
                        "title": "合成作品集",
                    }
                ],
            }
        )
        document = source.model_dump(mode="json", by_alias=True, exclude_unset=True)
        receipt = self.upload_profile(f"workflow-full-profile-{uuid4()}", document)
        resume_id = receipt["resumeId"]
        parsed = self.parse([resume_id])[0]
        self.assertEqual(parsed["latestTask"]["status"], ParseStatus.SUCCEEDED)

        def expected_profile(at):
            end = datetime.fromisoformat(at).date() + timedelta(days=1)
            basic = source.basic.model_copy(
                update={
                    "ethnicity": None,
                    "ethnicity_raw": source.basic.ethnicity,
                    "current_location": None,
                    "current_location_raw": source.basic.current_location,
                    "current_city_code": None,
                    "work_start_month": 1,
                    "work_start_year_inferred": False,
                    "total_work_months": (end.year - 2020) * 12 + end.month - 2,
                }
            )
            intent = source.intents[0].model_copy(
                update={
                    "expected_city": None,
                    "expected_city_raw": source.intents[0].expected_city,
                }
            )
            return source.model_copy(
                update={
                    "basic": basic,
                    "intents": [intent],
                    "awards": [
                        row.model_copy(update={"perpetual": row.perpetual or 0})
                        for row in source.awards
                    ],
                    "certificates": [
                        row.model_copy(update={"perpetual": row.perpetual or 0})
                        for row in source.certificates
                    ],
                    "skills": [
                        row.model_copy(
                            update={
                                "archive_proficiency_code": skill_archive_code(
                                    row.proficiency_code
                                )
                            }
                        )
                        for row in source.skills
                    ],
                }
            )

        self.assertEqual(
            ResumeProfile.model_validate(parsed["profile"]),
            expected_profile(parsed["latestTask"]["finishedAt"]),
        )
        confirmed = self.confirm(parsed)
        self.assertIsNotNone(confirmed["confirmedAt"])
        self.assertEqual(
            ResumeProfile.model_validate(confirmed["profile"]),
            expected_profile(confirmed["confirmedAt"]),
        )
        evidence = self.envelope(
            self.client.get(
                f"/v1/parsing/records/resume/{resume_id}/attempts/{receipt['taskId']}/evidence"
            )
        )
        paths = {
            f"{section}.{index}.{key}"
            if isinstance(value, list)
            else f"{section}.{key}"
            for section, value in document.items()
            for index, item in enumerate(value if isinstance(value, list) else [value])
            for key in item
        }
        self.assertEqual({item["field"] for item in evidence["evidence"]}, paths)
        self.assertTrue(
            all(
                item["quote"] in evidence["redactedText"]
                for item in evidence["evidence"]
            )
        )
        for contact in source.contacts:
            self.assertNotIn(contact.value, evidence["redactedText"])

        tables = {
            "basic": resume_basic,
            "education": resume_education,
            "intents": resume_intent,
            "work": resume_work_experience,
            "projects": resume_project_experience,
            "certificates": resume_award,
            "awards": resume_award,
            "languages": resume_language,
            "skills": resume_skill,
            "links": resume_link,
        }
        projected_fields = expected_profile(confirmed["confirmedAt"]).model_dump(
            exclude_unset=True
        )
        with self.engine.connect() as connection:
            work_ids = []
            dao = ResumeDAO(connection)
            for section, table in tables.items():
                value = projected_fields[section]
                award_kind = {"awards": 1, "certificates": 2}.get(section)
                rows = dao.details(table, int(resume_id), award_kind=award_kind)
                expected = value if isinstance(value, list) else [value]
                with self.subTest(table=table.name, section=section):
                    self.assertEqual(len(rows), len(expected))
                    for row, item in zip(rows, expected, strict=True):
                        item = dict(item)
                        if section == "work":
                            work_ids.append(row["id"])
                        elif section == "projects":
                            self.assertEqual(
                                row["work_experience_id"],
                                work_ids[item.pop("work_index")],
                            )
                        elif section == "certificates":
                            item["award_name"] = item.pop("certificate_name")
                            if "issued_on" in item:
                                item["awarded_on"] = item.pop("issued_on")
                        elif section == "skills":
                            item["source_proficiency_code"] = item.pop(
                                "proficiency_code"
                            )
                            item["proficiency_code"] = item.pop(
                                "archive_proficiency_code"
                            )
                        self.assertEqual({key: row[key] for key in item}, item)

            [basic] = dao.details(resume_basic, int(resume_id))
            self.assertEqual(basic["self_evaluation"], source.evaluation.summary)
            state = (
                connection.execute(
                    select(resume_archive_state).where(
                        resume_archive_state.c.resume_id == int(resume_id)
                    )
                )
                .mappings()
                .one()
            )
            self.assertEqual(
                (state["evaluation_metadata"] or {}).get("strengths"),
                source.evaluation.strengths,
            )
            contacts = resume_contact_rows(connection, int(resume_id))
            self.assertEqual(len(contacts), len(source.contacts))
            for row, item in zip(contacts, source.contacts, strict=True):
                self.assertNotIn(item.value.encode(), row["value_cipher"])
                crypto = self.service.archive.crypto
                self.assertEqual(
                    crypto.decrypt(row["value_cipher"], b"contact:").decode(),
                    item.value,
                )
                self.assertEqual(
                    row["value_hash"],
                    crypto.contact_hash(item.contact_type, item.value),
                )

    def test_list_uses_the_same_ranked_previews_before_and_after_binding(self):
        name = f"合成摘要{uuid4().hex}"
        profile = {
            "basic": {
                "name": name,
                "genderCode": 1,
                "birthYear": 1990,
                "birthMonth": 11,
            },
            "education": [
                {"schoolName": "合成其他院校", "educationLevel": 6},
                {
                    "schoolName": "合成较早博士",
                    "educationLevel": 5,
                    "startDate": "2008-01-01",
                    "startPrecision": 1,
                },
                {
                    "schoolName": "合成博士院校",
                    "educationLevel": 5,
                    "majorName": "材料",
                    "degreeName": "工学博士",
                    "startDate": "2011-09-01",
                    "startPrecision": 2,
                    "endDate": "2016-01-01",
                    "endPrecision": 1,
                },
                {
                    "schoolName": "合成继续教育院校",
                    "majorName": "物理",
                    "startDate": "2022-09-01",
                    "startPrecision": 2,
                    "isOngoing": True,
                },
            ],
            "work": [
                {
                    "companyName": "合成最早",
                    "positionTitle": "技术助理",
                    "startDate": "2012-01-01",
                    "startPrecision": 1,
                    "isOngoing": False,
                },
                {
                    "companyName": "合成现在",
                    "positionTitle": "采购助理",
                    "startDate": "2020-02-01",
                    "startPrecision": 2,
                    "isOngoing": True,
                },
                {
                    "companyName": "合成近期",
                    "positionTitle": "行政助理",
                    "startDate": "2024-01-01",
                    "startPrecision": 1,
                    "isOngoing": False,
                },
                {
                    "companyName": "合成近况未知",
                    "positionTitle": "流程负责人",
                    "startDate": "2025-01-01",
                    "startPrecision": 1,
                },
            ],
        }
        receipt = self.upload_profile(f"workflow-summary-{uuid4()}", profile)
        parsed = self.parse([receipt["resumeId"]])[0]
        draft_page = self.envelope(
            self.client.get(BASE, params={"q": name, "pageSize": 1})
        )
        self.assertEqual(draft_page["total"], 1)
        draft = draft_page["list"][0]
        self.assertIsNotNone(draft["confirmedAt"])
        self.assertEqual(draft["fileExtension"], "txt")
        parsing = draft["parseConsumption"]
        self.assertGreaterEqual(
            datetime.fromisoformat(parsing["finishedAt"]),
            datetime.fromisoformat(parsing["startedAt"]),
        )
        self.assertEqual(parsing["totalTokens"], 0)
        self.assertIsNone(draft["mappingConsumption"])
        self.assertNotIn("parseDurationMs", draft)
        self.assertNotIn("parseTotalTokens", draft)
        self.assertEqual(draft["educationPreview"], parsed["educationPreview"])
        self.assertEqual(draft["workPreview"], parsed["workPreview"])
        self.confirm(parsed)
        search = self.envelope(self.client.get(BASE, params={"q": name, "pageSize": 1}))
        self.assertEqual(search["total"], 1)
        summary = search["list"][0]
        self.assertIsNotNone(summary["confirmedAt"])
        for key in (
            "name",
            "birthYear",
            "genderCode",
            "educationLevel",
            "school",
            "degree",
            "company",
            "position",
            "educationCount",
            "workCount",
            "educationPreview",
            "workPreview",
            "parseConsumption",
            "mappingConsumption",
        ):
            with self.subTest(key=key):
                self.assertEqual(draft[key], summary[key])
        self.assertEqual(
            (summary["genderCode"], summary["birthYear"], summary["age"]),
            (1, 1990, self.expected_age(1990, 11)),
        )
        self.assertNotIn("birthMonth", summary)
        self.assertNotIn("contacts", summary)
        self.assertEqual(
            (
                summary["educationLevel"],
                summary["educationCount"],
                summary["workCount"],
            ),
            (None, 4, 4),
        )
        self.assertEqual(
            [item["schoolName"] for item in summary["educationPreview"]],
            ["合成继续教育院校", "合成博士院校"],
        )
        self.assertEqual(
            [item["companyName"] for item in summary["workPreview"]],
            ["合成现在", "合成近况未知"],
        )
        self.assertIsNone(summary["workPreview"][1]["isOngoing"])
        first = summary["educationPreview"][0]
        self.assertEqual(
            (first["majorName"], first["startPrecision"], first["endPrecision"]),
            ("物理", 2, None),
        )
        self.assertEqual(
            (
                summary["school"],
                summary["degree"],
                summary["company"],
                summary["position"],
            ),
            ("合成继续教育院校", None, "合成现在", "采购助理"),
        )
        detail = self.detail(receipt["resumeId"])
        self.assertEqual(detail["educationPreview"], summary["educationPreview"])
        self.assertEqual(detail["workPreview"], summary["workPreview"])

    def test_filters_match_one_experience_and_the_current_profile(self):
        marker = uuid4().hex
        phone = "139" + str(uuid4().int)[:8]
        profile = self.profile("草稿" + marker, phone=phone)
        profile["education"] = [
            {"schoolName": "南校", "majorName": "海洋", "educationLevel": 4},
            {"schoolName": "北校", "majorName": "声学", "educationLevel": 3},
        ]
        profile["work"] = [
            {
                "companyName": "海天%_" + marker,
                "positionTitle": "编辑",
                "startDate": "2020-01-01",
                "startPrecision": 2,
                "endDate": "2020-12-01",
                "endPrecision": 2,
            },
            {"companyName": "林业单位", "positionTitle": "设计师"},
        ]
        profile["intents"] = [
            {"expectedTitle": "绘图", "expectedCity": "成都", "salaryText": "面议"},
            {"expectedTitle": "制片", "expectedCity": "武汉"},
        ]
        profile["skills"] = [{"skillType": 1, "skillName": "交互设计"}]
        profile["certificates"] = [{"certificateName": "普通话证书"}]
        receipt = self.upload_profile(f"filter-{uuid4()}", profile)
        resume_id = receipt["resumeId"]
        draft = self.parse([resume_id])[0]

        def results(**params):
            return self.envelope(self.client.get(BASE, params=params))

        for query in (
            {"q": marker, "school": "南校", "major": "海洋", "educationLevel": 4},
            {"q": marker, "company": "%_" + marker, "position": "编辑"},
            {
                "q": marker,
                "expectedTitle": "绘图",
                "expectedCity": "成都",
                "salary": "面议",
            },
            {
                "q": marker,
                "city": "测试市",
                "skill": "交互",
                "project": "测试项目",
                "certificate": "普通话",
                "minWorkYears": 1,
            },
            {"q": "海天%_" + marker},
            {"q": phone[:3] + "-" + phone[3:7] + "-" + phone[7:]},
        ):
            with self.subTest(query=query):
                page = results(**query)
                self.assertEqual([row["id"] for row in page["list"]], [resume_id])
                self.assertEqual(page["statusCounts"][str(draft["status"])], 1)
                self.assertNotIn(phone, json.dumps(page["list"]))
        for mismatch in (
            {"school": "南校", "major": "声学"},
            {"school": "北校", "educationLevel": 4},
            {"company": "林业单位", "position": "编辑"},
            {"expectedTitle": "绘图", "expectedCity": "武汉"},
            {"minWorkYears": 100},
        ):
            with self.subTest(mismatch=mismatch):
                self.assertEqual(results(q=marker, **mismatch)["total"], 0)
        updated = self.save(
            resume_id, draft["revision"], {"basic": {"name": "新稿" + marker}}
        )
        self.assertEqual(results(q=phone)["total"], 0)
        self.assertEqual(results(q=marker, school="南校")["total"], 0)
        self.assertEqual(results(q=marker)["list"][0]["name"], "新稿" + marker)
        self.save(resume_id, draft["revision"], profile, want=409)
        confirmed = self.confirm(updated)
        self.save(resume_id, confirmed["revision"], profile)
        shown = results(q=marker)["list"][0]
        self.assertEqual(shown["name"], "草稿" + marker)
        self.assertEqual(shown["educationCount"], 2)
        self.assertIsNotNone(shown["confirmedAt"])
        self.assertEqual(confirmed["id"], resume_id)
        self.assertEqual(results(q=marker, school="南校")["total"], 1)
        self.assertEqual(results(q=phone)["total"], 1)

    @staticmethod
    def expected_age(year, month):
        from app.common.constants.database_constants import DATABASE_TIME_ZONE

        today = datetime.now(DATABASE_TIME_ZONE).date()
        return today.year - year - (today.month < month)

    def test_reported_age_remains_only_in_evidence_and_birth_month_computes_age(self):
        name = f"年龄测试{uuid4().hex}"
        original = f"姓名：{name}\n出生日期：1990年11月\n年龄：22岁\n性别：女".encode()
        result = self.upload([("age.txt", original, "text/plain")])
        resume_id = result["items"][0]["resumeId"]
        (draft,) = self.parse([resume_id])
        self.assertIsNone(draft["profile"]["basic"]["reportedAge"])

        def listed():
            return self.envelope(self.client.get(BASE, params={"q": name}))["list"][0]

        for details in (draft, listed()):
            self.assertNotIn("reportedAge", details)
            self.assertEqual(
                (details["age"], details["birthYear"], details["genderCode"]),
                (self.expected_age(1990, 11), 1990, 2),
            )
        task_id = draft["latestTask"]["id"]
        evidence = self.envelope(
            self.client.get(
                f"/v1/parsing/records/resume/{resume_id}/attempts/{task_id}/evidence"
            )
        )["evidence"]
        self.assertEqual(
            next(
                item["quote"]
                for item in evidence
                if item["field"] == "basic.reportedAge"
            ),
            "年龄：22岁",
        )

        self.confirm(draft)
        confirmed = self.detail(resume_id)
        self.assertNotIn("reportedAge", confirmed)
        self.assertEqual(confirmed["age"], self.expected_age(1990, 11))
        modified = confirmed["profile"]
        modified["basic"]["birthDay"] = 4
        saved = self.save(resume_id, confirmed["revision"], modified)
        self.assertEqual(saved["confirmedAt"], confirmed["confirmedAt"])
        self.assertEqual(listed()["age"], self.expected_age(1990, 11))
        self.assertNotIn("reportedAge", listed())

    def test_parse_normalizes_expected_city_and_recomputes_work_duration(self):
        with self.engine.begin() as connection:
            connection.execute(
                text(
                    "INSERT IGNORE INTO kb_region "
                    "(region_code, region_name, parent_code, level_no, aliases) "
                    "VALUES ('440300', '深圳市', '440000', 2, JSON_ARRAY('深圳'))"
                )
            )
        source_key = f"work-duration-{uuid4()}"
        profile = {
            "basic": {
                "name": "合成工龄测试",
                "ethnicity": "汉",
                "currentLocation": "深圳",
                "totalWorkMonths": 999,
            },
            "education": [{"schoolName": "合成院校", "educationLevel": 3}],
            "intents": [{"expectedCity": "[深圳]"}],
            "work": [
                {
                    "startDate": "2019-11-01",
                    "startPrecision": 2,
                    "endDate": "2020-02-01",
                    "endPrecision": 2,
                },
                {
                    "startDate": "2020-01-01",
                    "startPrecision": 2,
                    "endDate": "2020-03-01",
                    "endPrecision": 2,
                },
            ],
        }
        receipt = self.upload_profile(source_key, profile)
        resume_id = receipt["resumeId"]
        (draft,) = self.parse([resume_id])

        def check(detail, start, inferred, total_months):
            basic = detail["profile"]["basic"]
            self.assertEqual(
                (
                    basic["workStartYear"],
                    basic["workStartMonth"],
                    basic["workStartYearInferred"],
                    basic["totalWorkMonths"],
                ),
                (*start, inferred, total_months),
            )
            self.assertEqual(basic["genderCode"], 3)
            self.assertEqual(
                (basic["ethnicity"], basic["ethnicityRaw"]), ("汉族", "汉")
            )
            self.assertEqual(
                (
                    basic["currentLocation"],
                    basic["currentLocationRaw"],
                    basic["currentCityCode"],
                ),
                ("深圳市", "深圳", "440300"),
            )
            education = detail["profile"]["education"][0]
            self.assertIsNone(education["isOngoing"])
            self.assertIsNone(education["isFullTime"])
            intent = detail["profile"]["intents"][0]
            self.assertEqual(
                (
                    intent["expectedCity"],
                    intent["expectedCityRaw"],
                    intent["expectedCityCode"],
                ),
                ("深圳市", "[深圳]", "440300"),
            )
            self.assertEqual(detail["dictionaryLabels"]["region"], {"440300": "深圳市"})

        check(draft, (2019, 11), True, 5)
        with self.engine.connect() as connection:
            stored_gender = connection.scalar(
                select(resume_basic.c.gender_code).where(
                    resume_basic.c.resume_id == int(resume_id),
                    resume_basic.c.is_deleted == 0,
                )
            )
            stored_education_flags = connection.execute(
                select(
                    resume_education.c.is_ongoing, resume_education.c.is_full_time
                ).where(
                    resume_education.c.resume_id == int(resume_id),
                    resume_education.c.is_deleted == 0,
                )
            ).one()
            document = connection.scalar(
                select(resume_parse_snapshot.c.parsed_json).where(
                    resume_parse_snapshot.c.id == int(draft["latestTask"]["id"])
                )
            )
            city = connection.execute(
                select(
                    resume_intent.c.expected_city,
                    resume_intent.c.expected_city_raw,
                    resume_intent.c.expected_city_code,
                ).where(
                    resume_intent.c.resume_id == int(resume_id),
                    resume_intent.c.is_deleted == 0,
                )
            ).one()
        self.assertEqual(stored_gender, 3)
        self.assertEqual(tuple(stored_education_flags), (2, 2))
        self.assertEqual(document["profile"]["basic"]["total_work_months"], 5)
        self.assertEqual(document["profile"]["basic"]["work_start_month"], 11)
        self.assertEqual(
            document["profile"]["intents"][0]["expected_city_code"], "440300"
        )
        self.assertEqual(tuple(city), ("深圳市", "[深圳]", "440300"))

        modified = draft["profile"]
        modified["basic"].update(workStartYearInferred=False, totalWorkMonths=999)
        modified["work"] = [
            {
                "startDate": "2021-07-01",
                "startPrecision": 2,
                "endDate": "2021-09-01",
                "endPrecision": 2,
            }
        ]
        revised = self.save(resume_id, draft["revision"], modified)
        check(revised, (2021, 7), True, 3)
        modified = revised["profile"]
        modified["basic"].update(workStartMonth=6, workStartYearInferred=True)
        explicit = self.save(resume_id, revised["revision"], modified)
        check(explicit, (2021, 6), False, 3)
        check(self.confirm(explicit), (2021, 6), False, 3)

    def test_archived_resumes_count_once_with_and_without_owner(self):
        marker = uuid4().hex
        ids = [
            self.upload_profile(str(uuid4()), {"basic": {"name": marker + suffix}})[
                "resumeId"
            ]
            for suffix in ("甲", "乙", "丙")
        ]
        drafts = self.parse(ids)
        confirmed = self.confirm(drafts[0])
        self.assertTrue(confirmed["talentId"])
        for archived in drafts:
            self.assertIsNone(archived["talentId"])
            self.assertIsNotNone(archived["confirmedAt"])
            self.assertEqual(archived["status"], ResumeStatus.PARSED)
        seen = []
        for number in range(1, 4):
            page = self.envelope(
                self.client.get(
                    BASE, params={"q": marker, "pageSize": 1, "pageNo": number}
                )
            )
            self.assertEqual(page["total"], 3)
            self.assertEqual(sum(page["statusCounts"].values()), 3)
            self.assertEqual(page["statusCounts"], {"1": 0, "2": 0, "3": 3, "4": 0})
            seen.append(page["list"][0]["id"])
        self.assertCountEqual(seen, ids)

    def test_lease_recovery_end_of_attempt_budget_stays_failed(self):
        captured = self.upload_profile(
            f"workflow-expire-{uuid4()}",
            self.profile("最终尝试候选人"),
        )
        resume_id = captured["resumeId"]
        self.expire_lease(resume_id, captured["taskId"])
        self.service.recover_parse(limit=10, max_attempts=1)
        self.assertEqual(self.detail(resume_id)["status"], ResumeStatus.FAILED)
        (row,) = self.attempts(resume_id)
        self.assertEqual(
            (row["attemptNo"], row["status"], row["failureCode"]),
            (1, ParseStatus.FAILED, "LEASE_EXPIRED"),
        )

    def test_transient_failure_recovers_only_latest_attempt(self):
        captured = self.upload_profile(
            f"workflow-transient-{uuid4()}",
            self.profile("暂时失败测试"),
        )
        resume_id, task_id = int(captured["resumeId"]), int(captured["taskId"])
        archive = self.service.archive
        claim = archive.claim(resume_id, task_id, "transient-fixture", 360)
        self.assertTrue(
            archive.finish(
                resume_id,
                task_id,
                "transient-fixture",
                claim["revision"],
                ParseOutcome(failure_code="RATE_LIMIT", transient=True),
            )
        )
        self.service.recover_parse(limit=10, max_attempts=3)
        (first,) = self.attempts(str(resume_id))
        self.assertEqual(first["failureCode"], "TRANSIENT_RATE_LIMIT")
        with self.engine.begin() as connection:
            connection.execute(
                update(resume_parse_task)
                .where(
                    resume_parse_task.c.id == task_id,
                )
                .values(finished_at=datetime(2000, 1, 1))
            )
        self.service.recover_parse(limit=10, max_attempts=3)
        self.service.recover_parse(limit=10, max_attempts=3)
        latest, previous = self.attempts(str(resume_id))
        self.assertEqual(
            (latest["attemptNo"], latest["status"]), (2, ParseStatus.PENDING)
        )
        self.assertEqual(
            (previous["attemptNo"], previous["status"]), (1, ParseStatus.FAILED)
        )
        self.action(self.detail(str(resume_id)), "cancel-parse")

    def test_cloud_timeout_queues_retry_without_failing_the_resume(self):
        captured = self.upload_profile(
            f"workflow-cloud-timeout-{uuid4()}",
            self.profile("百炼重试候选人"),
        )
        resume_id, task_id = int(captured["resumeId"]), int(captured["taskId"])
        archive = self.service.archive
        owner = "cloud-timeout-fixture"
        raw_text = "姓名：百炼重试候选人"
        warning = "原文测试警告"
        task = resume_parse_task.c
        for index, delay in enumerate((30, 60, 120, 240, 300, 300), start=1):
            with self.subTest(attempt=index):
                claim = archive.claim(resume_id, task_id, owner, 360)
                self.assertIsNotNone(claim)
                if index > 1:
                    self.assertEqual(claim.get("reusable_raw_text"), raw_text)
                    self.assertEqual(claim.get("reusable_warnings"), [warning])
                failure_code = "CLOUD_TIMEOUT" if index % 2 else "CLOUD_BUSY"
                outcome = ParseOutcome(
                    failure_code=failure_code,
                    failure_reason="百炼暂时不可用",
                    transient=True,
                    raw_text=raw_text,
                    warnings=[warning],
                )
                self.assertTrue(
                    archive.finish(
                        resume_id, task_id, owner, claim["revision"], outcome
                    )
                )
                self.assertEqual(self.detail(resume_id)["status"], ResumeStatus.PENDING)
                attempts = self.attempts(resume_id)
                self.assertEqual(len(attempts), index + 1)
                latest, previous = attempts[:2]
                self.assertEqual(latest["status"], ParseStatus.PENDING)
                self.assertEqual(previous["status"], ParseStatus.FAILED)
                self.assertEqual(previous["failureCode"], f"TRANSIENT_{failure_code}")
                next_task_id = int(latest["id"])
                with self.engine.connect() as connection:
                    finished_at = connection.scalar(
                        select(task.finished_at).where(task.id == task_id)
                    )
                    retry_at = connection.scalar(
                        select(task.retry_at).where(task.id == next_task_id)
                    )
                    self.assertEqual(retry_at - finished_at, timedelta(seconds=delay))
                    self.assertNotIn(
                        next_task_id,
                        [
                            row["id"]
                            for row in ResumeDAO(connection).pending_tasks(1000)
                        ],
                    )
                self.assertIsNone(archive.claim(resume_id, next_task_id, owner, 360))
                self.make_retry_due(next_task_id)
                with self.engine.connect() as connection:
                    self.assertIn(
                        next_task_id,
                        [
                            row["id"]
                            for row in ResumeDAO(connection).pending_tasks(1000)
                        ],
                    )
                task_id = next_task_id
        self.action(self.detail(resume_id), "cancel-parse")

    def test_cloud_retries_preserve_edit_saved_while_waiting(self):
        captured = self.upload_profile(
            f"workflow-cloud-edit-{uuid4()}", self.profile("百炼原件候选人")
        )
        resume_id, task_id = int(captured["resumeId"]), int(captured["taskId"])
        archive = self.service.archive
        owner = "cloud-edit-fixture"
        timeout = ParseOutcome(
            failure_code="CLOUD_TIMEOUT",
            transient=True,
            raw_text="姓名：百炼原件候选人",
        )
        claim = archive.claim(resume_id, task_id, owner, 360)
        self.assertTrue(
            archive.finish(resume_id, task_id, owner, claim["revision"], timeout)
        )
        saved = self.save(
            resume_id, self.detail(resume_id)["revision"], self.profile("人工修订档案")
        )
        task_id = int(self.attempts(resume_id)[0]["id"])
        self.make_retry_due(task_id)
        claim = archive.claim(resume_id, task_id, owner, 360)
        self.assertTrue(
            archive.finish(resume_id, task_id, owner, claim["revision"], timeout)
        )
        task_id = int(self.attempts(resume_id)[0]["id"])
        self.make_retry_due(task_id)
        claim = archive.claim(resume_id, task_id, owner, 360)
        success = ParseOutcome(
            profile=ResumeProfile.model_validate(self.profile("百炼解析候选人")),
            raw_text="姓名：百炼解析候选人",
        )
        self.assertTrue(
            archive.finish(resume_id, task_id, owner, claim["revision"], success)
        )
        actual = self.detail(resume_id)
        self.assertEqual(actual["status"], ResumeStatus.PARSED)
        self.assertEqual(actual["profile"], saved["profile"])
        self.assertEqual(self.attempts(resume_id)[0]["status"], ParseStatus.SUCCEEDED)

    def test_recovery_adopts_legacy_cloud_timeout_past_attempt_limit(self):
        captured = self.upload_profile(
            f"workflow-legacy-cloud-{uuid4()}", self.profile("旧超时记录候选人")
        )
        resume_id, task_id = int(captured["resumeId"]), int(captured["taskId"])
        archive = self.service.archive
        owner = "legacy-cloud-fixture"
        claim = archive.claim(resume_id, task_id, owner, 360)
        self.assertTrue(
            archive.finish(
                resume_id,
                task_id,
                owner,
                claim["revision"],
                ParseOutcome(failure_code="RATE_LIMIT", transient=True),
            )
        )
        task = resume_parse_task.c
        with self.engine.begin() as connection:
            connection.execute(
                update(resume_parse_task)
                .where(task.id == task_id)
                .values(
                    attempt_no=3,
                    failure_code="TRANSIENT_CLOUD_TIMEOUT",
                    finished_at=datetime(2000, 1, 1),
                )
            )
        self.assertEqual(self.detail(resume_id)["status"], ResumeStatus.FAILED)
        archive.recover(limit=10, max_attempts=3)
        archive.recover(limit=10, max_attempts=3)
        self.assertEqual(self.detail(resume_id)["status"], ResumeStatus.PENDING)
        resumed, original = self.attempts(resume_id)
        self.assertEqual(
            (resumed["attemptNo"], resumed["status"]), (4, ParseStatus.PENDING)
        )
        self.assertEqual(
            (original["attemptNo"], original["status"]), (3, ParseStatus.FAILED)
        )
        self.action(self.detail(resume_id), "cancel-parse")

    def test_current_parse_persists_disclosed_skill_and_its_field_evidence(self):
        payload = self.profile("技能样例") | {
            "skills": [{"skillName": "Excel", "skillType": 2}]
        }
        captured = self.upload_profile(f"skill-proof-{uuid4()}", payload)
        resume_id, task_id = int(captured["resumeId"]), int(captured["taskId"])
        archive = self.service.archive
        claim = archive.claim(resume_id, task_id, "skill-fixture", 360)
        line = "熟练掌握 Excel"
        result = ParseOutcome(
            profile=ResumeProfile.model_validate(payload),
            raw_text=line,
            evidence=[
                EvidenceItem(field="skills.0.skillName", quote=line, location="第 1 页")
            ],
        )
        self.assertTrue(
            archive.finish(
                resume_id, task_id, "skill-fixture", claim["revision"], result
            )
        )
        current = self.detail(str(resume_id))
        self.assertEqual(current["profile"]["skills"][0]["proficiencyCode"], 3)
        evidence = self.envelope(
            self.client.get(
                f"/v1/parsing/records/resume/{resume_id}/attempts/{task_id}/evidence"
            )
        )["evidence"]
        self.assertIn(
            {"field": "skills.0.proficiencyCode", "quote": line, "location": "第 1 页"},
            evidence,
        )

    def test_late_parse_completion_preserves_manual_edit_and_rejects_wrong_owner(self):
        captured = self.upload_profile(
            f"workflow-draft-{uuid4()}",
            self.profile("原件候选人"),
        )
        resume_id, task_id = int(captured["resumeId"]), int(captured["taskId"])
        archive = self.service.archive
        claim = archive.claim(resume_id, task_id, "draft-fixture", 360)
        current = self.detail(str(resume_id))
        saved = self.save(
            str(resume_id), current["revision"], self.profile("手工修订档案")
        )
        raw = "姓名：解析候选档案\n熟练使用 Excel"
        outcome = ParseOutcome(
            profile=ResumeProfile.model_validate(
                self.profile("解析候选档案")
                | {"skills": [{"skillType": 2, "skillName": "Excel"}]}
            ),
            raw_text=raw,
            evidence=[EvidenceItem(field="skills.0.skillName", quote="熟练使用 Excel")],
        )
        self.assertFalse(
            archive.finish(
                resume_id,
                task_id,
                "wrong-owner",
                claim["revision"],
                outcome,
            )
        )
        self.assertEqual(
            self.attempts(str(resume_id))[0]["status"], ParseStatus.RUNNING
        )
        self.assertTrue(
            archive.finish(
                resume_id,
                task_id,
                "draft-fixture",
                claim["revision"],
                outcome,
            )
        )
        after = self.detail(str(resume_id))
        self.assertEqual(after["status"], ResumeStatus.PARSED)
        self.assertEqual(after["profile"], saved["profile"])
        self.assertIsNotNone(after["confirmedAt"])
        source = self.envelope(
            self.client.get(
                f"/v1/parsing/records/resume/{resume_id}/attempts/{task_id}/source"
            )
        )
        self.assertEqual(source["rawText"], raw)
        self.assertNotIn(
            "skills.0.proficiencyCode", [e["field"] for e in source["evidence"]]
        )

    @unittest.skipUnless(
        os.environ.get("RESUME_WORKFLOW_LOCAL_SAMPLES"),
        "Set RESUME_WORKFLOW_LOCAL_SAMPLES to the local resume sample directory.",
    )
    def test_representative_actual_files_remain_on_local_services(self):
        root = Path(os.environ["RESUME_WORKFLOW_LOCAL_SAMPLES"])
        wanted = {
            "html": (".html", ".htm"),
            "pdf": (".pdf",),
            "docx": (".docx",),
            "image": (".png", ".jpg", ".jpeg"),
        }
        mime = {
            ".html": "text/html",
            ".htm": "text/html",
            ".pdf": "application/pdf",
            ".docx": "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
            ".png": "image/png",
            ".jpg": "image/jpeg",
            ".jpeg": "image/jpeg",
        }
        selected = {}
        for directory, _, filenames in os.walk(root):
            for filename in filenames:
                suffix = Path(filename).suffix.lower()
                category = next(
                    (key for key, variants in wanted.items() if suffix in variants),
                    None,
                )
                if category is None or category in selected:
                    continue
                path = Path(directory) / filename
                if 0 < path.stat().st_size < 8 * 1024 * 1024:
                    selected[category] = (
                        f"local-sample{suffix}",
                        path.read_bytes(),
                        mime[suffix],
                    )
            if len(selected) == len(wanted):
                break
        self.assertEqual(set(selected), set(wanted))
        originals = list(selected.values())
        batch = self.upload(originals)
        self.assertEqual(batch["acceptedCount"], len(originals))
        self.assertEqual(batch["rejectedCount"], 0)
        resume_ids = [record["resumeId"] for record in batch["items"]]
        for resume_id, (_, content, _) in zip(resume_ids, originals, strict=True):
            response = self.client.get(f"/v1/files/originals/resume/{resume_id}")
            self.assertEqual(response.status_code, 200)
            self.assertTrue(response.content == content, "Original file bytes changed.")
        for result in self.parse(resume_ids):
            self.assertIn(result["status"], {ResumeStatus.PARSED, ResumeStatus.FAILED})
            self.assertIsNotNone(result["latestTask"])
            if result["status"] == ResumeStatus.FAILED:
                self.assertTrue(result["latestTask"]["failureCode"])
