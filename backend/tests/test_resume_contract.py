import json
import unittest
from datetime import UTC, datetime, timedelta
from io import BytesIO
from unittest.mock import MagicMock, Mock, patch
from uuid import UUID

from fastapi import APIRouter
from fastapi.responses import StreamingResponse
from fastapi.testclient import TestClient

from app.apps.web.api.resume_api import router
from app.common.enums.resume_enums import ResumeChannel, ResumeStatus
from app.core.http import create_http_app
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.schemas.common.response import Page
from app.schemas.resume.profile import ResumeProfile
from app.schemas.resume.response import (
    BatchDetail,
    BatchSummary,
    ExportReceipt,
    IntakeReceipt,
    ParseSource,
    ResumeDetail,
    ResumeList,
    TalentOption,
)
from app.services.resume.intake import IntakeService

BASE = "/v1/resumes"
NOW = datetime(2026, 12, 1, 0, tzinfo=UTC)
BATCH_KEY = UUID("00000000-0000-4000-8000-000000000001")
BIG_ID = str(2**63 - 1)


class ResumeContractTests(unittest.TestCase):
    def setUp(self):
        api = APIRouter(prefix="/v1")
        api.include_router(router)
        self.app = create_http_app("测试", api)
        self.service = Mock()
        self.app.state.resume_service = self.service
        self.client = self.enterContext(TestClient(self.app))

    def envelope(self, response, status_code, code=None):
        self.assertEqual(response.status_code, status_code, response.text)
        body = response.json()
        self.assertEqual(
            set(body), {"status", "msg", "data", "errorCode", "errorMsg", "requestId"}
        )
        self.assertEqual(body["status"], "error" if code else "ok")
        self.assertEqual(body["errorCode"], code.value if code else None)
        self.assertEqual(body["errorMsg"], body["msg"] if code else None)
        self.assertTrue(body["requestId"])
        self.assertEqual(body["requestId"], response.headers["X-Request-ID"])
        return body["data"]

    def test_retry_parse_uses_default_reason_without_changing_other_actions(self):
        self.service.retry.return_value = self.detail()
        self.envelope(
            self.client.post(
                BASE + f"/{BIG_ID}/parse-tasks", json={"expectedRevision": 7}
            ),
            202,
        )
        self.assertEqual(self.service.retry.call_args.args[1].reason, "重新解析")
        self.assertEqual(
            self.client.post(
                BASE + f"/{BIG_ID}/cancel-parse", json={"expectedRevision": 7}
            ).status_code,
            422,
        )
        self.service.cancel.assert_not_called()

    def invalid(self, response):
        return self.envelope(response, 422, ErrorCode.INVALID_REQUEST)["fields"]

    def detail(self):
        return ResumeDetail(
            id=BIG_ID,
            status=3,
            channel_code=100,
            platform_code=500,
            ingest_method=1,
            name="测试候选人",
            file_available=True,
            created_at=NOW,
            updated_at=NOW,
            revision=1,
        )

    def batch(self):
        return BatchDetail(
            id="7",
            batch_key=BATCH_KEY,
            channel_code=100,
            state="complete",
            file_count=1,
            accepted_count=1,
            rejected_count=0,
            created_at=NOW,
            items=[{"ordinal": 1, "file_name": "测试.txt", "resume_id": BIG_ID}],
        )

    def receipt(self):
        return ExportReceipt(
            id="9", kind="xlsx", status="pending", item_count=2, created_at=NOW
        )

    def test_search_accepts_camel_case_filters_and_serializes_paging_and_counts(self):
        self.service.search.return_value = ResumeList(
            items=[],
            total=0,
            page_no=2,
            page_size=30,
            status_counts={"3": 4},
        )
        response = self.client.get(
            BASE,
            params={
                "pageNo": 2,
                "pageSize": 30,
                "q": "  测试  ",
                "status": 3,
                "channelCode": 401,
                "jobSearchStatus": 2,
                "educationLevel": 3,
                "minWorkYears": 0,
                "expectedTitle": "工程师",
                "expectedCity": "上海",
                "salary": "20K",
                "parsedFrom": "2026-12-01T08:00:00+08:00",
                "parsedTo": "2026-12-02T00:00:00Z",
            },
        )
        self.assertEqual(
            self.envelope(response, 200),
            {
                "list": [],
                "total": 0,
                "pageNo": 2,
                "pageSize": 30,
                "statusCounts": {"3": 4},
            },
        )
        model = self.service.search.call_args.args[0]
        self.assertEqual(
            (model.offset, model.q, model.status), (30, "测试", ResumeStatus.PARSED)
        )
        self.assertEqual(model.channel_code, ResumeChannel.BOSS_AUTOMATED)
        self.assertEqual(
            (model.job_search_status, model.min_work_years, model.salary), (2, 0, "20K")
        )
        self.assertEqual(
            (model.education_level, model.expected_title, model.expected_city),
            (3, "工程师", "上海"),
        )
        self.assertEqual(model.parsed_from.utcoffset(), timedelta(hours=8))
        self.assertEqual(model.parsed_from, NOW)
        self.assertEqual(model.parsed_to, NOW + timedelta(days=1))

    def test_search_rejects_invalid_filter_bounds_and_times(self):
        response = self.client.get(
            BASE,
            params={
                "pageSize": 101,
                "educationLevel": 7,
                "jobSearchStatus": 4,
                "unknown": "x",
            },
        )
        self.assertEqual(
            {tuple(path) for path in self.invalid(response)},
            {
                ("query", "pageSize"),
                ("query", "educationLevel"),
                ("query", "jobSearchStatus"),
                ("query", "unknown"),
            },
        )
        for params in (
            {"parsedFrom": "2026-12-01T00:00:00"},
            {
                "parsedFrom": "2026-12-01T08:00:00+08:00",
                "parsedTo": "2026-12-01T00:00:00Z",
            },
            {"parsedFrom": "2026-12-02T00:00:00Z", "parsedTo": "2026-12-01T00:00:00Z"},
        ):
            with self.subTest(params=params):
                self.invalid(self.client.get(BASE, params=params))
        self.service.search.assert_not_called()

    def test_multipart_upload_accepts_one_to_one_hundred_files(self):
        def upload(metadata, files):
            self.assertEqual(metadata.batch_key, BATCH_KEY)
            self.assertEqual(metadata.source_label, "内部推荐")
            self.assertEqual(
                [file.filename for file in files], ["测试.txt"] * len(files)
            )
            self.assertEqual(files[0].file.read(), b"test text")
            return self.batch()

        self.service.upload_batch.side_effect = upload
        form = {
            "metadata": json.dumps(
                {
                    "batchKey": str(BATCH_KEY),
                    "sourceLabel": "  内部推荐 ",
                }
            )
        }
        item = ("files", ("测试.txt", b"test text", "text/plain"))
        for count in (1, 100):
            with self.subTest(count=count):
                data = self.envelope(
                    self.client.post(
                        BASE + "/batches",
                        data=form,
                        files=[item] * count,
                    ),
                    202,
                )
                self.assertEqual(data["batchKey"], str(BATCH_KEY))
                self.assertEqual(data["items"][0]["resumeId"], BIG_ID)
        for count in (0, 101):
            with self.subTest(count=count):
                self.assertIn(
                    ["body", "files"],
                    self.invalid(
                        self.client.post(
                            BASE + "/batches",
                            files=[("metadata", (None, form["metadata"]))]
                            + [item] * count,
                        )
                    ),
                )
        self.assertEqual(self.service.upload_batch.call_count, 2)

    def test_multipart_accepts_legacy_authorization_field(self):
        self.service.upload_batch.return_value = self.batch()
        self.envelope(
            self.client.post(
                BASE + "/batches",
                data={
                    "metadata": json.dumps(
                        {"batchKey": str(BATCH_KEY), "authorized": True}
                    )
                },
                files=[("files", ("synthetic.txt", b"test text", "text/plain"))],
            ),
            202,
        )

    def test_multipart_rejects_invalid_metadata(self):
        item = ("files", ("synthetic.txt", b"test text", "text/plain"))
        cases = [
            ("not json", ["body", "metadata"]),
            ("{}", ["body", "metadata", "batchKey"]),
        ]
        for authorized in (False, "true", 1):
            cases.append(
                (
                    json.dumps({"batchKey": str(BATCH_KEY), "authorized": authorized}),
                    ["body", "metadata", "authorized"],
                )
            )
        for metadata, field in cases:
            with self.subTest(metadata=metadata):
                fields = self.invalid(
                    self.client.post(
                        BASE + "/batches",
                        data={"metadata": metadata},
                        files=[item],
                    )
                )
                self.assertIn(field, fields)
        self.service.upload_batch.assert_not_called()

    def test_multipart_resource_limit_failure_uses_error_envelope(self):
        self.service.upload_batch.side_effect = BusinessError(ErrorCode.RESOURCE_LIMIT)
        response = self.client.post(
            BASE + "/batches",
            data={"metadata": json.dumps({"batchKey": str(BATCH_KEY)})},
            files=[("files", ("synthetic.txt", b"test text", "text/plain"))],
        )
        self.envelope(response, 413, ErrorCode.RESOURCE_LIMIT)

    def test_structured_intake_validates_profile_and_received_timestamp(self):
        self.service.ingest_structured.return_value = IntakeReceipt(
            resume_id=BIG_ID, task_id="5", status=1, replayed=False
        )
        base = {
            "channelCode": 201,
            "ingestMethod": 2,
            "sourceKey": " test-record ",
            "fetchedAt": "2026-12-01T00:00:00Z",
            "authorized": True,
        }
        profile = {
            "work": [
                {
                    "companyName": "测试企业",
                    "startDate": "2020-01-01",
                    "startPrecision": 1,
                }
            ],
            "projects": [{"workIndex": 0, "projectName": "测试项目"}],
        }
        data = self.envelope(
            self.client.post(
                BASE + "/structured",
                json={**base, "profile": profile},
            ),
            202,
        )
        self.assertEqual(
            data, {"resumeId": BIG_ID, "taskId": "5", "status": 1, "replayed": False}
        )
        model = self.service.ingest_structured.call_args.args[0]
        self.assertEqual(
            (model.source_key, model.profile.projects[0].work_index), ("test-record", 0)
        )
        for body in (
            {**base, "authorized": False, "profile": profile},
            {**base, "fetchedAt": "2026-12-01T00:00:00", "profile": profile},
            {**base, "profile": {"projects": [{"workIndex": 0}]}},
            {**base, "profile": {"work": [{"startDate": "2020-01-01"}]}},
        ):
            with self.subTest(body=body):
                self.invalid(self.client.post(BASE + "/structured", json=body))
        self.assertEqual(self.service.ingest_structured.call_count, 1)

    def test_revision_and_bigint_id_contract(self):
        self.service.confirm.return_value = self.detail()
        path = f"{BASE}/{BIG_ID}/confirm"
        body = {
            "expectedRevision": 0,
            "reason": "  已核对  ",
            "talent": {"mode": "existing", "talentId": "2"},
        }
        data = self.envelope(self.client.post(path, json=body), 200)
        resume_id, model = self.service.confirm.call_args.args
        self.assertEqual(
            (resume_id, model.expected_revision, model.reason),
            (BIG_ID, 0, "已核对"),
        )
        self.assertEqual(
            (data["id"], data["revision"], data["fileAvailable"]), (BIG_ID, 1, True)
        )
        self.assertEqual((model.talent.mode, model.talent.talent_id), ("existing", "2"))
        for raw_id in ("0", "01", "-1", str(2**63), "abc"):
            with self.subTest(raw_id=raw_id):
                self.assertIn(
                    ["path", "resume_id"],
                    self.invalid(
                        self.client.post(
                            f"{BASE}/{raw_id}/confirm",
                            json=body,
                        )
                    ),
                )
        for field, value in (
            ("expectedRevision", -1),
            ("expectedRevision", 2**32),
            ("expectedRevision", True),
            ("expectedRevision", "0"),
            ("versionId", BIG_ID),
            ("reason", "  "),
        ):
            with self.subTest(field=field, value=value):
                self.assertIn(
                    ["body", field],
                    self.invalid(
                        self.client.post(
                            path,
                            json={**body, field: value},
                        )
                    ),
                )
        self.assertEqual(self.service.confirm.call_count, 1)
        self.service.confirm.side_effect = BusinessError(ErrorCode.VERSION_CONFLICT)
        self.envelope(
            self.client.post(path, json=body), 409, ErrorCode.VERSION_CONFLICT
        )

    def test_confirm_requires_a_known_talent_selection(self):
        path = f"{BASE}/{BIG_ID}/confirm"
        body = {"expectedRevision": 0, "reason": "核对"}
        self.assertIn(
            ["body", "talent"], self.invalid(self.client.post(path, json=body))
        )
        for talent in (
            {"mode": "later"},
            {"mode": "existing"},
            {"mode": "existing", "talentId": 2},
            {"mode": "new", "talentId": "2"},
        ):
            with self.subTest(talent=talent):
                self.invalid(self.client.post(path, json={**body, "talent": talent}))
        self.service.confirm.assert_not_called()
        self.service.confirm.return_value = self.detail()
        self.envelope(
            self.client.post(path, json={**body, "talent": {"mode": "new"}}), 200
        )
        self.assertEqual(self.service.confirm.call_args.args[1].talent.mode, "new")

    def test_profile_edit_saves_current_data_and_parse_source_uses_task(self):
        path = f"{BASE}/{BIG_ID}/profile"
        self.service.save_profile.return_value = self.detail().model_copy(
            update={
                "profile": ResumeProfile.model_validate(
                    {"basic": {"name": "当前简历"}}
                ),
                "profile_parse_task_id": "7",
            }
        )
        body = {
            "expectedRevision": 0,
            "reason": "修改姓名",
            "profile": {"basic": {"name": "当前简历"}},
        }
        data = self.envelope(self.client.put(path, json=body), 200)
        self.assertEqual(data["profile"]["basic"]["name"], "当前简历")
        self.assertEqual(data["profileParseTaskId"], "7")
        resume_id, model = self.service.save_profile.call_args.args
        self.assertEqual(
            (resume_id, model.expected_revision, model.profile.basic.name),
            (BIG_ID, 0, "当前简历"),
        )
        self.assertIn(
            ["body", "profile"],
            self.invalid(
                self.client.put(path, json={"expectedRevision": 0, "reason": "修改"})
            ),
        )
        self.service.save_profile.assert_called_once()

        self.service.parse_source.return_value = ParseSource(
            attempt_id="7",
            raw_text="手机：[电话]",
            evidence=[],
            warnings=[],
            contacts_masked_in_text=True,
        )
        source = self.envelope(
            self.client.get(
                f"{BASE}/{BIG_ID}/parse-tasks/7/source", params={"maskContacts": "true"}
            ),
            200,
        )
        self.assertTrue(source["contactsMaskedInText"])
        self.assertEqual(source["rawText"], "手机：[电话]")
        self.service.parse_source.assert_called_once_with(
            BIG_ID, "7", mask_contacts=True
        )

    def test_export_accepts_unique_ids_and_rejects_invalid_manifest(self):
        self.service.create_export.return_value = self.receipt()
        path = BASE + "/exports"
        body = {"kind": "xlsx", "resumeIds": [BIG_ID, "1"]}
        self.assertEqual(
            self.envelope(self.client.post(path, json=body), 202)["itemCount"], 2
        )
        self.assertEqual(
            self.service.create_export.call_args.args[0].resume_ids, [BIG_ID, "1"]
        )
        for invalid in (
            {"kind": "csv", "resumeIds": ["1"]},
            {"kind": "zip", "resumeIds": []},
            {"kind": "zip", "resumeIds": ["1", "1"]},
            {"kind": "zip", "resumeIds": [str(i) for i in range(1, 202)]},
        ):
            with self.subTest(invalid=invalid):
                self.invalid(self.client.post(path, json=invalid))
        self.assertEqual(self.service.create_export.call_count, 1)

    def test_static_indexes_and_binary_downloads_match_their_routes(self):
        self.service.batches.return_value = Page[BatchSummary](
            items=[self.batch()], total=1, page_no=1, page_size=20
        )
        self.service.exports.return_value = Page[ExportReceipt](
            items=[self.receipt()], total=1, page_no=2, page_size=10
        )
        self.service.talent_options.return_value = Page[TalentOption](
            items=[TalentOption(id="2", name="测试人才", current_location="上海")],
            total=1,
            page_no=1,
            page_size=20,
        )
        self.assertEqual(
            self.envelope(self.client.get(BASE + "/batches"), 200)["list"][0]["id"], "7"
        )
        data = self.envelope(
            self.client.get(
                BASE + "/exports",
                params={"pageNo": 2, "pageSize": 10},
            ),
            200,
        )
        self.assertEqual(
            (data["pageNo"], data["pageSize"], data["list"][0]["id"]), (2, 10, "9")
        )
        self.assertEqual(self.service.exports.call_args.args[0].offset, 10)
        data = self.envelope(
            self.client.get(BASE + "/talent-options", params={"q": "测试"}), 200
        )
        self.assertEqual(
            data["list"], [{"id": "2", "name": "测试人才", "currentLocation": "上海"}]
        )
        self.assertEqual(self.service.talent_options.call_args.args[0].q, "测试")
        self.service.detail.assert_not_called()
        for path, service_method, identifier, filename in (
            (f"/{BIG_ID}/original", self.service.original, BIG_ID, "original.pdf"),
            ("/exports/9/download", self.service.download_export, "9", "exports.xlsx"),
        ):
            with self.subTest(path=path):
                service_method.return_value = StreamingResponse(
                    iter([b"binary ", b"data"]),
                    media_type="application/octet-stream",
                    headers={
                        "Content-Disposition": f'attachment; filename="{filename}"'
                    },
                )
                response = self.client.get(BASE + path)
                self.assertEqual(response.status_code, 200)
                self.assertEqual(
                    response.headers["Content-Type"], "application/octet-stream"
                )
                self.assertIn(filename, response.headers["Content-Disposition"])
                self.assertTrue(response.headers["X-Request-ID"])
                self.assertEqual(response.content, b"binary data")
                service_method.assert_called_once_with(identifier)

    def test_original_preview_isolates_html_and_retains_download(self):
        content = (
            b"<html><script></script><p>Resume preview</p>"
            b'<img src="https://mypics.zhaopin.cn/avatar/123/456/789/sample.jpg?v=1">'
            b'<img src="https://storage-public.zhaopin.cn/user/sample/image/sample.png">'
            b"</html>"
        )
        store = Mock()
        store.open.side_effect = lambda key: BytesIO(content)
        intake = IntakeService(MagicMock(), Mock(resume_object_prefix="resume"), store)
        self.app.state.resume_service = intake
        path = f"{BASE}/{BIG_ID}/original"
        with patch("app.services.resume.intake.ResumeDAO") as dao:
            dao.return_value.get.return_value = {
                "file_id": "original",
                "file_name": "original.html",
                "file_extension": "html",
                "size_bytes": len(content),
            }
            preview = self.client.get(path, params={"preview": "true"})
            download = self.client.get(path)

        self.assertEqual(preview.status_code, 200)
        self.assertEqual(preview.headers["Content-Type"], "text/html")
        self.assertTrue(preview.headers["Content-Disposition"].startswith("inline;"))
        self.assertEqual(preview.headers["Cache-Control"], "no-store")
        self.assertEqual(preview.headers["X-Content-Type-Options"], "nosniff")
        self.assertEqual(preview.headers["Referrer-Policy"], "no-referrer")
        directives = {
            parts[0]: parts[1:]
            for directive in preview.headers["Content-Security-Policy"].split(";")
            if (parts := directive.split())
        }
        self.assertEqual(directives["sandbox"], [])
        self.assertEqual(directives["default-src"], ["'none'"])
        self.assertEqual(directives["frame-ancestors"], ["'self'"])
        self.assertEqual(directives["upgrade-insecure-requests"], [])
        stylesheet = "https://yilie.oss-cn-beijing.aliyuncs.com/zpzs_crx_mv3/"
        self.assertEqual(
            directives["style-src"],
            [
                "'unsafe-inline'",
                stylesheet + "zpinResumeDetail.css",
                stylesheet + "zpinResumeDetailV241114.css",
            ],
        )
        self.assertEqual(
            directives["img-src"],
            ["data:"]
            + [
                f"https://fecdn{host}.zhaopin.cn/rd6_zhaopin_com/assets/"
                for host in range(1, 6)
            ]
            + [
                "https://mypics.zhaopin.cn/avatar/",
                "https://storage-public.zhaopin.cn/user/",
            ],
        )
        self.assertEqual(preview.content, content)
        self.assertEqual(download.status_code, 200)
        self.assertEqual(download.headers["Content-Type"], "application/octet-stream")
        self.assertTrue(
            download.headers["Content-Disposition"].startswith("attachment;")
        )
        self.assertEqual(download.content, content)

    def test_original_preview_renders_text_and_keeps_legacy_files_downloadable(self):
        store = Mock()
        self.app.state.resume_service = IntakeService(
            MagicMock(), Mock(resume_object_prefix="resume"), store
        )
        path = f"{BASE}/{BIG_ID}/original"
        email = (
            b"From: candidate@example.test\r\nMIME-Version: 1.0\r\n"
            b"Content-Type: text/plain; charset=utf-8\r\n\r\n"
            b"Work history: <example>"
        )
        for extension, content, media_type, expected in (
            ("txt", "简历正文".encode("utf-16"), "text/plain", "简历正文"),
            ("eml", email, "text/html", "Work history: &lt;example&gt;"),
            ("doc", b"legacy document", "text/html", "暂时无法预览此原件"),
        ):
            with self.subTest(extension=extension):
                store.open.side_effect = lambda key: BytesIO(content)
                with patch("app.services.resume.intake.ResumeDAO") as dao:
                    dao.return_value.get.return_value = {
                        "file_id": "original",
                        "file_name": f"original.{extension}",
                        "file_extension": extension,
                        "size_bytes": len(content),
                    }
                    preview = self.client.get(path, params={"preview": "true"})
                    self.assertEqual(preview.status_code, 200)
                    self.assertTrue(
                        preview.headers["Content-Type"].startswith(media_type)
                    )
                    self.assertIn(expected, preview.text)
                    self.assertEqual(self.client.get(path).content, content)
                    store.open.side_effect = FileNotFoundError
                    self.envelope(
                        self.client.get(path, params={"preview": "true"}),
                        404,
                        ErrorCode.NOT_FOUND,
                    )

    def test_openapi_describes_multipart_query_binary_and_error_envelope(self):
        schema = self.client.get("/openapi.json").json()
        paths = schema["paths"]
        components = schema["components"]["schemas"]
        operations = [
            operation["operationId"]
            for item in paths.values()
            for operation in item.values()
        ]
        self.assertEqual(len(operations), len(set(operations)))
        search = paths[BASE]["get"]
        names = {parameter["name"] for parameter in search["parameters"]}
        self.assertTrue({"pageNo", "channelCode", "parsedFrom", "parsedTo"} <= names)
        self.assertNotIn("parsed_from", names)
        for retired in (
            "/{resume_id}/draft",
            "/{resume_id}/versions",
            "/{resume_id}/restore",
        ):
            self.assertNotIn(BASE + retired, paths)
        upload = paths[BASE + "/batches"]["post"]
        multipart = upload["requestBody"]["content"]["multipart/form-data"]["schema"][
            "$ref"
        ]
        properties = components[multipart.split("/")[-1]]["properties"]
        self.assertEqual(
            (properties["files"]["minItems"], properties["files"]["maxItems"]), (1, 100)
        )
        self.assertEqual(properties["metadata"]["contentMediaType"], "application/json")
        binary = {"schema": {"type": "string", "format": "binary"}}
        download = paths[BASE + "/exports/{export_id}/download"]["get"]
        self.assertEqual(
            download["responses"]["200"]["content"],
            {"application/octet-stream": binary},
        )
        original = paths[BASE + "/{resume_id}/original"]["get"]
        self.assertEqual(
            {p["name"] for p in original["parameters"]}, {"resume_id", "preview"}
        )
        original_content = original["responses"]["200"]["content"]
        self.assertEqual(original_content["application/octet-stream"], binary)
        self.assertEqual(original_content["application/pdf"], binary)
        self.assertEqual(original_content["text/html"], {"schema": {"type": "string"}})
        for operation in (search, upload):
            error = operation["responses"]["422"]["content"]["application/json"][
                "schema"
            ]["$ref"]
            self.assertIn("errorCode", components[error.split("/")[-1]]["properties"])
