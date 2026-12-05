import os
import unittest
from unittest.mock import Mock
from uuid import uuid4

from app.apps.web.main import create_app
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.dao.job import JobDAO
from app.models.job import (
    baseline_metadata,
    job,
    job_parse_snapshot,
    job_parse_task,
)
from app.models.job_portrait import job_profile
from app.models.system import sys_operation_log
from app.services.job.service import JobService
from cryptography.fernet import Fernet
from fastapi.testclient import TestClient
from sqlalchemy import delete, select


@unittest.skipUnless(
    os.getenv("RESUME_WORKFLOW_TEST_URL"), "Requires an isolated migrated MySQL schema"
)
class JobAPIMySQLTests(unittest.TestCase):
    def setUp(self):
        settings = Settings(
            database_url=os.environ["RESUME_WORKFLOW_TEST_URL"],
            resume_data_key=Fernet.generate_key().decode(),
            job_portrait_model_enabled=False,
        )
        url = settings.require_database_url()
        self.assertIn(url.host, {"127.0.0.1", "localhost", "::1"})
        local = Settings()
        if local.database_url is not None:
            self.assertNotEqual(url.database, local.require_database_url().database)
        self.engine = database_engine(settings)
        self.addCleanup(self.engine.dispose)
        self.key = uuid4().hex
        self.addCleanup(self.remove_job)
        job_service = JobService(self.engine, settings, intake=object())
        self.crypto = job_service.crypto
        self.client = self.enterContext(
            TestClient(
                create_app(
                    Mock(engine=self.engine, settings=settings),
                    job_service=job_service,
                )
            )
        )

    def remove_job(self):
        with self.engine.begin() as conn:
            owner = (job.c.source_system == "manual", job.c.source_job_key == self.key)
            ids = select(job.c.id).where(*owner)
            batches = list(
                conn.scalars(
                    select(job_parse_snapshot.c.parse_task_id)
                    .where(job_parse_snapshot.c.job_id.in_(ids))
                    .distinct()
                )
            )
            conn.execute(
                delete(sys_operation_log).where(
                    sys_operation_log.c.domain == "job",
                    sys_operation_log.c.subject_id.in_(ids),
                )
            )
            for table in baseline_metadata.tables.values():
                if "job_id" in table.c and table not in (
                    job_parse_snapshot,
                    job_profile,
                ):
                    conn.execute(delete(table).where(table.c.job_id.in_(ids)))
            conn.execute(delete(job_profile).where(job_profile.c.job_id.in_(ids)))
            conn.execute(
                delete(job_parse_snapshot).where(job_parse_snapshot.c.job_id.in_(ids))
            )
            conn.execute(delete(job_parse_task).where(job_parse_task.c.id.in_(batches)))
            conn.execute(delete(job).where(*owner))

    def request(self, method, path, *, code=200, **options):
        response = self.client.request(method, path, **options)
        self.assertEqual(response.status_code, code, response.text)
        self.assertEqual(response.headers["Cache-Control"], "no-store")
        return response.json()["data"]

    def test_manual_lifecycle_edits_the_current_archive_in_place(self):
        url = "/v1/jobs"
        title = f"自动化验证职位 {self.key}"
        customer_name, source_job_no = f"验证客户 {self.key}", f"POS-{self.key}"
        responsibilities = "职责说明：" + "核验" * 110
        payload = {
            "requestKey": self.key,
            "jdText": "具备结构化设计能力。",
            "profile": {
                "title": title,
                "companyName": "直接聘用公司",
                "workCity": "深圳市",
                "workContext": {
                    "customer_name": customer_name,
                    "source_job_no": source_job_no,
                },
                "salaryMin": "12345.67",
                "salaryMax": 23456.78,
                "salaryCurrency": "CNY",
                "salaryPeriod": 1,
                "plannedHeadcount": 2,
                "workYearsMin": "1.5",
                "educationLevelMin": 3,
                "employmentType": 1,
                "workMode": 2,
                "urgency": 2,
                "expectedStartDate": "2027-02-01",
                "responsibilities": responsibilities,
                "scheduleText": "周一至周五 9:00–18:00",
            },
            "details": {
                "interview": [{"processSummary": "候选人先核对会议信息。"}],
                "interviewRounds": [{"roundNo": 1, "mode": 2, "feedbackDays": 0}],
                "employmentPlan": [{"summaryText": "用工阶段统一安排。"}],
                "recruitingContacts": [
                    {"sortOrder": 1, "interviewRoundNo": 1, "name": "招聘对接"}
                ],
                "requirements": [
                    {
                        "requirementType": 1,
                        "requirementName": "设计",
                        "isMustHave": True,
                    }
                ],
            },
        }
        created = self.request("POST", url, code=201, json=payload)
        job_id = created["job"]["id"]
        self.assertIsInstance(job_id, str)
        target = f"{url}/{job_id}"
        profile = f"{target}/facts"
        self.assertTrue(created["job"]["hasArchive"])
        self.assertFalse(created["job"]["archiveConfirmed"])
        self.assertEqual(created["profile"]["salaryMin"], "12345.67")
        self.assertEqual(
            created["details"]["interview"], payload["details"]["interview"]
        )
        self.assertEqual(
            created["details"]["employmentPlan"], payload["details"]["employmentPlan"]
        )
        draft_item = self.request("GET", url, params={"q": self.key})["list"][0]
        for field, value in (
            ("companyName", "直接聘用公司"),
            ("customerName", customer_name),
            ("sourceJobNo", source_job_no),
            ("salaryMin", "12345.67"),
            ("salaryMax", "23456.78"),
            ("salaryCurrency", "CNY"),
            ("salaryPeriod", 1),
            ("workYearsMin", "1.5"),
            ("workYearsMax", None),
            ("educationLevelMin", 3),
            ("plannedHeadcount", 2),
            ("employmentType", 1),
            ("workMode", 2),
            ("urgency", 2),
            ("expectedStartDate", "2027-02-01"),
            ("summaryText", responsibilities[:200]),
            ("scheduleText", "周一至周五 9:00–18:00"),
            ("latestParseQualityStatus", 1),
            ("sourceFileName", None),
        ):
            self.assertEqual(draft_item[field], value, field)
        for term in (customer_name, source_job_no):
            found = self.request("GET", url, params={"q": term})
            self.assertEqual(found["total"], 1)
            self.assertEqual(found["statusCounts"]["1"], 1)
            self.assertEqual(found["list"][0]["id"], job_id)
        filters = {
            "q": self.key,
            "city": "深圳",
            "employmentType": 1,
            "educationLevel": 3,
            "workMode": 2,
            "updatedFrom": draft_item["updatedAt"],
        }
        matched = self.request("GET", url, params=filters)
        self.assertEqual([item["id"] for item in matched["list"]], [job_id])
        hidden = self.request("GET", url, params=filters | {"status": 2})
        self.assertEqual((hidden["total"], hidden["statusCounts"]["1"]), (0, 1))
        for name, value in (
            ("city", "杭州"),
            ("employmentType", 2),
            ("educationLevel", 4),
            ("workMode", 1),
        ):
            empty = self.request("GET", url, params=filters | {name: value})
            self.assertEqual(sum(empty["statusCounts"].values()), 0)
        cutoff = self.request(
            "GET", url, params={"q": self.key, "updatedTo": draft_item["updatedAt"]}
        )
        self.assertEqual(cutoff["total"], 0)
        self.request(
            "GET",
            url,
            code=422,
            params=filters | {"updatedTo": draft_item["updatedAt"]},
        )
        self.request("GET", url, code=422, params={"updatedFrom": "2026-12-01T00:00"})
        replay = self.request("POST", url, code=201, json=payload)
        self.assertEqual(replay["job"]["id"], job_id)
        self.assertEqual(replay["profile"], created["profile"])
        sources = self.request("GET", target + "/sources")
        self.assertEqual(len(sources), 1)
        self.assertEqual(sources[0]["jdText"], payload["jdText"])
        self.assertEqual(sources[0]["attempts"][0]["snapshot"]["qualityStatus"], 1)
        self.assertTrue(sources[0]["selected"])

        confirmed = self.request(
            "POST",
            profile + "/confirm",
            json={"editToken": created["job"]["editToken"]},
        )
        self.assertTrue(confirmed["job"]["archiveConfirmed"])
        original_token = confirmed["job"]["editToken"]
        active = self.request(
            "PATCH",
            target + "/recruiting",
            json={
                "editToken": original_token,
                "status": 2,
                "openHeadcount": 2,
            },
        )
        self.assertEqual(active["job"]["status"], 2)
        self.assertEqual(active["job"]["openHeadcount"], 2)
        self.request(
            "PATCH",
            target + "/recruiting",
            code=409,
            json={
                "editToken": original_token,
                "status": 2,
                "openHeadcount": 1,
            },
        )
        results = self.request("GET", url, params={"q": self.key, "status": 2})
        self.assertEqual(results["total"], 1)
        self.assertEqual(results["statusCounts"]["2"], 1)
        self.assertEqual(results["list"][0]["id"], job_id)

        revised_title = f"修订后 {self.key}"
        changed = self.request(
            "PUT",
            profile,
            json={
                "editToken": active["job"]["editToken"],
                "profile": {
                    "title": revised_title,
                    "salaryMin": "15000.00",
                    "workYearsMax": "5",
                },
                "details": {"employmentPlan": [{"summaryText": "新版用工说明。"}]},
            },
        )
        self.assertEqual(changed["details"]["interviewRounds"][0]["feedbackDays"], 0)
        self.assertEqual(
            changed["details"]["interview"], payload["details"]["interview"]
        )
        self.assertEqual(
            changed["details"]["employmentPlan"], [{"summaryText": "新版用工说明。"}]
        )
        self.assertTrue(changed["details"]["requirements"][0]["isMustHave"])
        self.assertFalse(changed["job"]["archiveConfirmed"])
        self.assertEqual(
            changed["profile"]["parseSnapshotId"], created["profile"]["parseSnapshotId"]
        )
        self.assertEqual(
            changed["details"]["recruitingContacts"][0]["name"], "招聘对接"
        )
        self.assertEqual(changed["job"]["openHeadcount"], 2)
        new_item = self.request("GET", url, params={"q": revised_title})["list"][0]
        self.assertEqual(new_item["id"], job_id)
        self.assertEqual(new_item["salaryMin"], "15000.00")
        self.assertEqual(new_item["workYearsMax"], "5.0")
        self.request("GET", target + "/versions", code=404)
        self.request(
            "PUT",
            profile,
            code=409,
            json={
                "editToken": active["job"]["editToken"],
                "profile": {"title": "覆盖当前"},
            },
        )
        self.request(
            "POST",
            profile + "/confirm",
            json={
                "editToken": changed["job"]["editToken"],
                "reviewNote": "确认人工修改",
            },
        )
        detail = self.request("GET", target)
        self.assertEqual(detail["profile"]["title"], revised_title)
        self.assertTrue(detail["job"]["archiveConfirmed"])
        self.assertNotIn("profileVersion", detail)
        self.assertEqual(
            self.request("GET", target + "/sources")[0]["jdText"], payload["jdText"]
        )
        activity = self.request("GET", target + "/history")
        self.assertEqual(
            [row["action"] for row in activity],
            [
                "confirm_profile",
                "edit_profile",
                "update_recruiting",
                "confirm_profile",
                "create",
            ],
        )

    def test_typed_sections_preserve_legacy_updates_in_the_current_archive(self):
        customer = f"委托客户 {self.key}"
        detail = self.request(
            "POST",
            "/v1/jobs",
            code=201,
            json={
                "requestKey": self.key,
                "profile": {
                    "title": "结构化模块岗位",
                    "companyName": "用人单位",
                    "jobCategoryPath": ["工程", "设备"],
                    "positionCoefficient": "1.2500",
                    "performanceCoefficient": 0,
                    "jobNotes": "保留备注",
                    "keywords": ["设备", "夜班"],
                    "scheduleText": "原排班文本",
                    "workContext": {
                        "customer_name": customer,
                        "source_job_no": "EXT-099",
                        "hazards": "车间",
                    },
                },
                "details": {
                    "recruitingContacts": [
                        {"sortOrder": 1, "contactType": 1, "name": "负责人"}
                    ]
                },
            },
        )
        job_id = detail["job"]["id"]
        target = f"/v1/jobs/{job_id}"
        draft_url = target + "/facts"
        self.assertEqual(detail["profile"]["sourceJobNo"], "EXT-099")
        self.assertEqual(detail["profile"]["jobCategoryPath"], ["工程", "设备"])
        self.assertEqual(detail["profile"]["positionCoefficient"], "1.2500")
        self.assertEqual(detail["profile"]["performanceCoefficient"], "0.0000")
        self.assertEqual(detail["profile"]["workContext"], {"hazards": "车间"})
        self.assertEqual(detail["details"]["client"][0]["customerName"], customer)
        self.assertEqual(
            detail["details"]["workSchedule"][0]["scheduleText"], "原排班文本"
        )
        self.assertEqual(detail["details"]["recruitingContacts"][0]["contactType"], 1)
        self.assertEqual(detail["job"]["companyName"], "用人单位")

        detail = self.request(
            "PUT",
            draft_url,
            json={
                "editToken": detail["job"]["editToken"],
                "details": {
                    "client": [
                        {
                            "customerName": customer,
                            "projectName": "示范项目",
                            "publicDisplay": False,
                        }
                    ],
                    "workSchedule": [
                        {
                            "scheduleText": "夜班轮换",
                            "startTime": "22:30",
                            "endTime": "06:00",
                            "restText": "双休",
                        }
                    ],
                },
            },
        )
        self.assertEqual(detail["profile"]["scheduleText"], "夜班轮换")
        self.assertEqual(detail["details"]["workSchedule"][0]["endTime"], "06:00:00")
        self.request(
            "PUT",
            draft_url,
            code=422,
            json={
                "editToken": detail["job"]["editToken"],
                "details": {"workSchedule": [{"startTime": "25:00"}]},
            },
        )
        detail = self.request(
            "PUT",
            draft_url,
            json={
                "editToken": detail["job"]["editToken"],
                "profile": {
                    "scheduleText": "调整夜班轮换",
                    "workContext": {"customerName": customer},
                },
            },
        )
        self.assertEqual(detail["details"]["workSchedule"][0]["startTime"], "22:30:00")
        self.assertEqual(detail["details"]["workSchedule"][0]["restText"], "双休")
        self.assertEqual(detail["details"]["client"][0]["projectName"], "示范项目")
        self.assertFalse(detail["details"]["client"][0]["publicDisplay"])
        self.assertEqual(detail["profile"]["workContext"], {"hazards": "车间"})

        for fields, expected in (
            (
                {"openHeadcount": 8, "headcountChangeNote": "增加两个名额"},
                "增加两个名额",
            ),
            ({"openHeadcount": 7}, "增加两个名额"),
            ({"headcountChangeNote": None}, None),
        ):
            detail = self.request(
                "PATCH",
                target + "/recruiting",
                json={
                    "status": 1,
                    "editToken": detail["job"]["editToken"],
                    **fields,
                },
            )
            self.assertEqual(detail["job"]["headcountChangeNote"], expected)

        confirmed = self.request(
            "POST",
            draft_url + "/confirm",
            json={"editToken": detail["job"]["editToken"]},
        )
        updated = self.request(
            "PUT",
            draft_url,
            json={
                "editToken": confirmed["job"]["editToken"],
                "details": {"client": [], "workSchedule": []},
            },
        )
        self.assertIsNone(updated["profile"]["scheduleText"])
        self.assertEqual(updated["details"]["client"], [])
        self.assertEqual(updated["details"]["workSchedule"], [])
        self.assertEqual(
            self.request("GET", "/v1/jobs", params={"q": customer})["total"], 0
        )

    def test_private_channels_are_write_only_and_manual_replacement_replays(self):
        phone, wechat = "+86 130 0000 0012", "job-contact-demo-only"
        contact = {"sortOrder": 1, "name": "约面联络", "phone": phone, "wechat": wechat}
        created = self.request(
            "POST",
            "/v1/jobs",
            code=201,
            json={
                "requestKey": self.key,
                "profile": {
                    "title": "初版",
                    "salaryMin": "10000.00",
                    "salaryPeriod": 1,
                },
                "details": {
                    "recruitingContacts": [contact],
                    "workLocations": [
                        {"sortOrder": 1, "cityCode": "310100", "locationText": "上海"}
                    ],
                    "requirements": [
                        {
                            "requirementType": 1,
                            "requirementName": "流程设计",
                            "evidenceOrigin": 1,
                            "evidenceLocator": {"line": 12},
                        }
                    ],
                },
            },
        )
        job_id = created["job"]["id"]
        url = f"/v1/jobs/{job_id}"
        visible = created["details"]["recruitingContacts"][0]
        self.assertTrue(visible["hasPhone"])
        self.assertTrue(visible["hasWechat"])
        self.assertNotIn("phone", visible)
        self.assertNotIn("wechat", visible)
        with self.engine.connect() as conn:
            dao = JobDAO(conn)
            saved = dao.read_current_fact(int(job_id), include_recruiting_contacts=True)
            db_contact = saved["details"]["job_recruiting_contact"][0]
            self.assertEqual(
                self.crypto.decrypt(
                    db_contact.phone_ciphertext,
                    f"job-contact:v1:{job_id}:phone:".encode(),
                ).decode(),
                phone,
            )
            sources = dao.sources(int(job_id))
            self.assertNotIn(
                "phone",
                sources[0].structured_content["details"]["recruiting_contacts"][0],
            )
            evidence = dao.source_attempts(int(job_id))[0].snapshot_parsed_json
            self.assertNotIn("wechat", evidence["details"]["recruiting_contacts"][0])

        changed = self.request(
            "PUT",
            url + "/facts",
            json={
                "editToken": created["job"]["editToken"],
                "details": {
                    "recruitingContacts": [
                        {
                            "sortOrder": 1,
                            "name": contact["name"],
                            "wechat": None,
                            "notes": "工作日可联系",
                        }
                    ]
                },
            },
        )
        visible = changed["details"]["recruitingContacts"][0]
        self.assertTrue(visible["hasPhone"])
        self.assertFalse(visible["hasWechat"])

        partial = self.request(
            "POST",
            url + "/sources",
            json={
                "requestKey": uuid4().hex,
                "editToken": changed["job"]["editToken"],
                "jdText": "只补充一条说明。",
                "profile": {"title": "补录说明后的职位"},
            },
        )
        self.assertEqual(partial["profile"]["salaryMin"], "10000.00")
        self.assertEqual(partial["details"]["workLocations"][0]["cityCode"], "310100")
        carried = partial["details"]["requirements"][0]
        self.assertEqual(carried["requirementName"], "流程设计")
        self.assertEqual(
            carried["evidenceLocator"],
            {
                "retainedFrom": {
                    "parseSnapshotId": changed["profile"]["parseSnapshotId"],
                },
                "locator": {"line": 12},
            },
        )
        self.assertTrue(partial["details"]["recruitingContacts"][0]["hasPhone"])

        replacement = {
            "requestKey": uuid4().hex,
            "editToken": partial["job"]["editToken"],
            "profile": {"title": "人工补交"},
            "details": {"recruitingContacts": [contact], "requirements": []},
        }
        first = self.request("POST", url + "/sources", json=replacement)
        self.assertEqual(first["details"]["requirements"], [])
        replay = self.request("POST", url + "/sources", json=replacement)
        self.assertEqual(first["profile"], replay["profile"])
        self.assertEqual(first["selectedSourceId"], replay["selectedSourceId"])
        replacement["details"]["recruitingContacts"][0]["wechat"] = (
            "changed-test-contact"
        )
        self.request("POST", url + "/sources", code=409, json=replacement)
