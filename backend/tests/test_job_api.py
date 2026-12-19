import os
import unittest
from datetime import timedelta
from unittest.mock import Mock, patch
from uuid import uuid4

from cryptography.fernet import Fernet
from fastapi.testclient import TestClient
from pydantic import SecretStr
from sqlalchemy import delete, select

from app.apps.web.main import create_app
from app.common.enums.job_enums import JobParseStatus, JobQualityStatus, JobStatus
from app.common.util.database_util import database_now
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.dao.job.archive import JobDAO
from app.dao.job.portrait import JobPortraitDAO
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.models.job import (
    baseline_metadata,
    job,
    job_contact,
    job_parse_snapshot,
    job_parse_task,
    job_portrait,
    job_portrait_requirement,
    job_portrait_requirement_evidence,
    job_portrait_requirement_term,
)
from app.models.knowledge import ops_kb_mapping_occurrence
from app.models.system import sys_operation_log
from app.schemas.job.archive import JobPublishResult
from app.services.job.intake import JobIntake
from app.services.job.service import JobService


def _recruiting_update(payload):
    return {
        "editToken": payload["editToken"],
        "recruiting": {
            key: value for key, value in payload.items() if key != "editToken"
        },
    }


class JobPublishRouteTests(unittest.TestCase):
    def test_parse_snapshot_query_keeps_job_and_attempt_scope(self):
        connection = Mock()
        dao = JobDAO(connection)
        dao.snapshot(7281, job_id=9152)
        statement = connection.execute.call_args.args[0]
        sql = str(statement)
        outer_where = sql.split("WHERE", 1)[1]
        self.assertIn("parse_snapshot.instance_id =", outer_where)
        self.assertIn("parse_snapshot.id =", outer_where)
        self.assertIn("parse_snapshot.status =", outer_where)
        self.assertIsNotNone(
            next(
                (
                    key
                    for key, val in statement.compile().params.items()
                    if key.startswith("job_id") and val == 9152
                ),
                None,
            )
        )

    def test_single_and_multiple_publish_share_route_and_dispatch_only_success(self):
        service = Mock()
        app = create_app(Mock(), job_service=service)
        with TestClient(app) as client:
            for rows in (
                [JobPublishResult(job_id="1", published=True)],
                [
                    JobPublishResult(job_id="1", published=True),
                    JobPublishResult(job_id="2", published=False, message="岗位已变更"),
                ],
            ):
                with self.subTest(count=len(rows)):
                    service.reset_mock()
                    service.publish_many.return_value = (rows, [1])
                    response = client.post(
                        "/v1/jobs/publish",
                        json={
                            "jobs": [
                                {"jobId": row.job_id, "editToken": 9} for row in rows
                            ]
                        },
                    )
                    self.assertEqual(response.status_code, 200)
                    self.assertEqual(
                        [(r["jobId"], r["published"]) for r in response.json()["data"]],
                        [(r.job_id, r.published) for r in rows],
                    )
                    targets = service.publish_many.call_args.args[0].jobs
                    self.assertEqual(
                        [(t.job_id, t.edit_token) for t in targets],
                        [(r.job_id, 9) for r in rows],
                    )
                    service.dispatch_published_portraits.assert_called_once_with([1])


@unittest.skipUnless(
    os.getenv("RESUME_WORKFLOW_TEST_URL"), "Requires an isolated migrated MySQL schema"
)
class JobAPIMySQLTests(unittest.TestCase):
    def setUp(self):
        settings = Settings(
            database_url=os.environ["RESUME_WORKFLOW_TEST_URL"],
            recommendation_es_prefix=None,
            resume_data_key=Fernet.generate_key().decode(),
            job_portrait_model_enabled=False,
            job_parser_cloud_enabled=False,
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
        job_service = JobService(
            self.engine, settings, intake=JobIntake(self.engine, settings, store=Mock())
        )
        self.job_service = job_service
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
            owner = (
                job.c.source_system == "text-paste",
                job.c.source_job_key == self.key,
            )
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
                    job_portrait,
                ):
                    conn.execute(delete(table).where(table.c.job_id.in_(ids)))
            profiles = select(job_portrait.c.id).where(job_portrait.c.job_id.in_(ids))
            conditions = select(job_portrait_requirement.c.id).where(
                job_portrait_requirement.c.job_profile_id.in_(profiles)
            )
            for table in (
                job_portrait_requirement_term,
                job_portrait_requirement_evidence,
            ):
                conn.execute(
                    delete(table).where(table.c.requirement_id.in_(conditions))
                )
            conn.execute(
                delete(job_portrait_requirement).where(
                    job_portrait_requirement.c.job_profile_id.in_(profiles)
                )
            )
            conn.execute(
                delete(ops_kb_mapping_occurrence).where(
                    ops_kb_mapping_occurrence.c.subject_type == "job",
                    ops_kb_mapping_occurrence.c.subject_id.in_(ids),
                )
            )
            conn.execute(delete(job_portrait).where(job_portrait.c.job_id.in_(ids)))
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

    def paste_and_save(self, payload):
        title = payload["profile"]["title"]
        text = payload.get("jdText") or f"招聘岗位：{title}\n岗位职责：处理日常业务。"
        receipt = self.request(
            "POST",
            "/v1/jobs/paste",
            code=202,
            json={"requestKey": payload["requestKey"], "text": text},
        )
        path = f"/v1/jobs/{receipt['jobId']}"
        draft = self.request("GET", path)
        self.assertTrue(draft["job"]["hasArchive"])
        return self.request(
            "PUT",
            path + "/facts",
            json={key: payload[key] for key in ("profile", "details") if key in payload}
            | {"editToken": draft["job"]["editToken"]},
        )

    def test_archive_core_shape_addresses_and_stable_encrypted_contact(self):
        email = "fixture@example.invalid"
        detail = self.paste_and_save(
            {
                "requestKey": self.key,
                "profile": {
                    "title": "质检员",
                    "industryName": "制造业",
                    "qualifications": ["大专及以上", "持证"],
                    "qualificationSummary": "任职摘要",
                    "contentSummary": "执行日常质检",
                    "contentItems": ["来料检验", "成品抽样"],
                    "salaryMin": "3000",
                    "salaryMax": "5000",
                    "benefits": ["五险", "一金", "员工体检"],
                },
                "details": {
                    "workTime": [
                        {
                            "startTime": "08:00",
                            "endTime": "17:00",
                            "breakText": "12:00 至 13:00",
                        }
                    ],
                    "workAddresses": [
                        {
                            "sortOrder": 1,
                            "provinceName": "四川省",
                            "cityName": "成都市",
                            "districtName": "双流区",
                        },
                        {
                            "sortOrder": 2,
                            "provinceName": "重庆市",
                            "addressDetail": "某街",
                        },
                    ],
                    "contacts": [
                        {
                            "sortOrder": 1,
                            "name": "负责人",
                            "email": email,
                            "interviewRoundNo": 1,
                        },
                        {"sortOrder": 2, "name": "另一个联系人"},
                    ],
                    "interview": [{"roundNo": 1, "mode": 1, "feedbackTime": "两天内"}],
                    "onboarding": [
                        {"needOffer": True, "items": ["证件"], "notes": "到了联系前台"}
                    ],
                    "workPlan": [
                        {
                            "stageType": 1,
                            "durationValue": "1",
                            "durationUnit": 4,
                            "assessmentItems": ["通过质检考核"],
                        }
                    ],
                },
            }
        )
        job_id = detail["job"]["id"]
        target = f"/v1/jobs/{job_id}"
        self.assertEqual(detail["profile"]["salaryCurrency"], "CNY")
        self.assertEqual(detail["profile"]["industryName"], "制造业")
        self.assertEqual(detail["profile"]["contentItems"], ["来料检验", "成品抽样"])
        self.assertEqual(detail["profile"]["qualifications"], ["大专及以上", "持证"])
        self.assertEqual(len(detail["details"]["workAddresses"]), 2)
        self.assertEqual(
            detail["details"]["workAddresses"][0]["workCity"], "四川省/成都市/双流区"
        )
        self.assertEqual(
            detail["details"]["workTime"][0]["breakText"], "12:00 至 13:00"
        )
        self.assertEqual(
            detail["details"]["workPlan"][0]["assessmentItems"], ["通过质检考核"]
        )
        contact, other = detail["details"]["contacts"]
        self.assertTrue(contact["hasEmail"])
        self.assertNotIn(email, str(detail))
        source = self.request(
            "GET", target.replace("/v1/jobs/", "/v1/parsing/records/job/") + "/history"
        )
        self.assertNotIn(email, str(source))
        with self.engine.connect() as connection:
            raw = connection.scalar(
                select(job_contact.c.email_ciphertext).where(
                    job_contact.c.id == int(contact["contactId"])
                )
            )
        self.assertNotEqual(raw, email)
        self.assertEqual(
            self.crypto.decrypt(
                raw, f"job-contact:v1:{job_id}:email:".encode()
            ).decode(),
            email,
        )

        attached = self.request(
            "PUT",
            f"{target}/facts",
            json={
                "editToken": detail["job"]["editToken"],
                "details": {
                    "interview": [
                        {
                            "roundNo": 1,
                            "contactId": contact["contactId"],
                            "feedbackTime": "三天内",
                        }
                    ],
                },
            },
        )
        reordered = self.request(
            "PUT",
            f"{target}/facts",
            json={
                "editToken": attached["job"]["editToken"],
                "details": {
                    "contacts": [
                        {
                            "sortOrder": 2,
                            "contactId": contact["contactId"],
                            "name": "修改姓名",
                            "interviewRoundNo": 1,
                        },
                        {
                            "sortOrder": 1,
                            "contactId": other["contactId"],
                            "name": "换序",
                        },
                    ],
                },
            },
        )
        self.assertEqual(
            reordered["details"]["interview"][0]["contactId"], contact["contactId"]
        )
        self.assertEqual(
            reordered["details"]["contacts"][1]["contactId"], contact["contactId"]
        )
        self.assertTrue(reordered["details"]["contacts"][1]["hasEmail"])
        self.request(
            "PUT",
            f"{target}/facts",
            code=422,
            json={
                "editToken": reordered["job"]["editToken"],
                "details": {
                    "interview": [{"roundNo": 1, "contactId": "9223372036854775807"}],
                },
            },
        )
        updated = self.request(
            "PUT",
            target + "/facts",
            json=_recruiting_update(
                {
                    "editToken": reordered["job"]["editToken"],
                    "status": 1,
                    "recruitingStartedOn": "2026-12-01",
                    "recruitingEndsOn": "2026-12-31",
                    "openHeadcount": 5,
                }
            ),
        )
        self.assertEqual(updated["job"]["recruitingEndsOn"], "2026-12-31")
        self.assertEqual(updated["job"]["openHeadcount"], 5)

    def test_pasted_job_lifecycle_edits_the_current_archive_in_place(self):
        url = "/v1/jobs"
        title = f"自动化验证职位 {self.key}"
        customer_name, source_job_no = f"验证客户 {self.key}", f"POS-{self.key}"
        responsibilities = "职责说明：" + "核验" * 110
        payload = {
            "requestKey": self.key,
            "jdText": f"招聘岗位：{title}\n岗位职责：具备结构化设计能力。",
            "profile": {
                "title": title,
                "companyName": customer_name,
                "sourceJobNo": source_job_no,
                "workCity": "深圳市",
                "workContext": ["车间"],
                "salaryMin": "12345.67",
                "salaryMax": 23456.78,
                "salaryCurrency": "CNY",
                "salaryPeriod": 1,
                "plannedHeadcount": 2,
                "qualificationText": "本科及以上，至少 1.5 年工作经验。具备结构化设计能力。",
                "employmentType": 1,
                "workMode": 2,
                "urgency": 2,
                "expectedStartDate": "2027-02-01",
                "responsibilities": [responsibilities],
                "summaryText": responsibilities[:100],
                "scheduleText": "周一至周五 9:00–18:00",
            },
            "details": {
                "interview": [
                    {"roundNo": 0, "processSummary": "候选人先核对会议信息。"},
                    {"roundNo": 1, "mode": 2, "feedbackDays": 0},
                ],
                "employmentPlan": [
                    {"stageType": 0, "summaryText": "用工阶段统一安排。"}
                ],
                "contacts": [
                    {"sortOrder": 1, "interviewRoundNo": 1, "name": "招聘对接"}
                ],
            },
        }
        created = self.paste_and_save(payload)
        job_id = created["job"]["id"]
        self.assertIsInstance(job_id, str)
        target = f"{url}/{job_id}"
        profile = f"{target}/facts"
        self.assertTrue(created["job"]["hasArchive"])
        self.assertFalse(created["job"]["archiveConfirmed"])
        self.assertEqual(created["profile"]["salaryMin"], "12345.67")
        self.assertEqual(
            [
                {key: value for key, value in row.items() if value is not None}
                for row in created["details"]["interview"]
            ],
            [
                {"roundNo": 0, "processSummary": "候选人先核对会议信息。"},
                {"roundNo": 1, "mode": 2, "feedbackTime": "当天"},
            ],
        )
        self.assertEqual(
            created["details"]["workPlan"][0]["summaryText"], "用工阶段统一安排。"
        )
        draft_item = self.request("GET", url, params={"q": self.key})["list"][0]
        for field, value in (
            ("companyName", customer_name),
            ("sourceJobNo", source_job_no),
            ("salaryMin", "12345.67"),
            ("salaryMax", "23456.78"),
            ("salaryCurrency", "CNY"),
            ("salaryPeriod", 1),
            ("plannedHeadcount", 2),
            ("employmentType", 1),
            ("workMode", 2),
            ("urgency", 2),
            ("expectedStartDate", "2027-02-01"),
            ("summaryText", responsibilities[:100]),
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
        replay = self.request(
            "POST",
            url + "/paste",
            code=202,
            json={"requestKey": self.key, "text": payload["jdText"]},
        )
        self.assertEqual(replay["jobId"], job_id)
        self.assertEqual(self.request("GET", target)["profile"], created["profile"])
        sources = self.request(
            "GET", target.replace("/v1/jobs/", "/v1/parsing/records/job/") + "/history"
        )
        self.assertEqual(len(sources), 1)
        self.assertEqual(sources[0]["sourceSystem"], "text-paste")
        self.assertEqual(sources[0]["sourceJobKey"], self.key)
        self.assertIsNone(sources[0]["sourceUpdatedAt"])
        self.assertIsNone(sources[0]["fileExtension"])
        self.assertEqual(sources[0]["jdText"], payload["jdText"])
        self.assertEqual(sources[0]["attempts"][0]["status"], 3)
        self.assertEqual(sources[0]["attempts"][0]["qualityStatus"], 1)
        self.assertEqual(sources[0]["attempts"][0]["snapshot"]["qualityStatus"], 1)
        self.assertTrue(sources[0]["selected"])

        original_token = created["job"]["editToken"]
        self.request(
            "POST", profile + "/confirm", code=404, json={"editToken": original_token}
        )
        active = self.request(
            "PUT",
            target + "/facts",
            json=_recruiting_update(
                {
                    "editToken": original_token,
                    "status": 2,
                    "openHeadcount": 2,
                }
            ),
        )
        self.assertEqual(active["job"]["status"], 2)
        self.assertEqual(active["job"]["openHeadcount"], 2)
        self.assertTrue(active["job"]["archiveConfirmed"])
        self.assertEqual(active["profile"]["confirmedBy"], self.job_service.actor)
        self.assertIsNotNone(active["profile"]["confirmedAt"])
        self.assertEqual(active["job"]["editToken"], original_token + 1)
        self.request(
            "PUT",
            target + "/facts",
            code=409,
            json=_recruiting_update(
                {
                    "editToken": original_token,
                    "status": 2,
                    "openHeadcount": 1,
                }
            ),
        )
        results = self.request("GET", url, params={"q": self.key, "status": 2})
        self.assertEqual(results["total"], 1)
        self.assertEqual(results["statusCounts"]["2"], 1)
        self.assertEqual(results["list"][0]["id"], job_id)

        revised_title = f"修订后 {self.key}"
        self.request(
            "PUT",
            profile,
            code=409,
            json={
                "editToken": active["job"]["editToken"],
                "profile": {"title": revised_title},
            },
        )
        paused = self.request(
            "PUT",
            target + "/facts",
            json=_recruiting_update(
                {"editToken": active["job"]["editToken"], "status": 3}
            ),
        )
        changed = self.request(
            "PUT",
            profile,
            json={
                "editToken": paused["job"]["editToken"],
                "profile": {
                    "title": revised_title,
                    "salaryMin": "15000.00",
                    "qualificationText": "本科及以上，工作年限 1.5–5 年。",
                },
                "details": {
                    "employmentPlan": [
                        {"stageType": 0, "summaryText": "新版用工说明。"}
                    ]
                },
            },
        )
        self.assertEqual(changed["details"]["interview"][1]["feedbackTime"], "当天")
        self.assertEqual(
            changed["details"]["interview"], created["details"]["interview"]
        )
        self.assertEqual(
            changed["details"]["workPlan"][0]["summaryText"], "新版用工说明。"
        )
        self.assertIn("1.5–5 年", changed["profile"]["qualificationText"])
        self.assertFalse(changed["job"]["archiveConfirmed"])
        self.assertEqual(
            changed["profile"]["parseSnapshotId"], created["profile"]["parseSnapshotId"]
        )
        self.assertEqual(changed["details"]["contacts"][0]["name"], "招聘对接")
        self.assertEqual(changed["job"]["openHeadcount"], 2)
        new_item = self.request("GET", url, params={"q": revised_title})["list"][0]
        self.assertEqual(new_item["id"], job_id)
        self.assertEqual(new_item["salaryMin"], "15000.00")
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
        self.publish_one(job_id, changed["job"]["editToken"], published=False)
        self.change_status(changed, JobStatus.DRAFT, code=409)
        detail = self.change_status(changed, JobStatus.RECRUITING)
        self.assertEqual(detail["profile"]["title"], revised_title)
        self.assertTrue(detail["job"]["archiveConfirmed"])
        self.assertEqual(detail["job"]["status"], 2)
        self.assertNotIn("profileVersion", detail)
        self.assertEqual(
            self.request(
                "GET",
                target.replace("/v1/jobs/", "/v1/parsing/records/job/") + "/history",
            )[0]["jdText"],
            payload["jdText"],
        )
        activity = self.request(
            "GET", target.replace("/v1/jobs/", "/v1/operation-records/job/")
        )
        self.assertEqual(
            [row["action"] for row in activity[:4]],
            [
                "reopen_job",
                "edit_profile",
                "update_recruiting",
                "publish_job",
            ],
        )

    def change_status(self, detail, status, *, code=200):
        item = detail["job"]
        return self.request(
            "PUT",
            f"/v1/jobs/{item['id']}/facts",
            code=code,
            json={"editToken": item["editToken"], "recruiting": {"status": status}},
        )

    def publish_one(self, job_id, token, *, published=True):
        results = self.request(
            "POST",
            "/v1/jobs/publish",
            json={"jobs": [{"jobId": job_id, "editToken": token}]},
        )
        self.assertEqual(len(results), 1)
        self.assertEqual(
            (results[0]["jobId"], results[0]["published"]), (job_id, published)
        )

    def test_parse_tabs_and_publication_follow_the_latest_current_input_attempt(self):
        draft = self.paste_and_save(
            {"requestKey": self.key, "profile": {"title": self.key}}
        )
        job_id = draft["job"]["id"]
        token = draft["job"]["editToken"]
        actor = self.job_service.actor
        self.assertIsNone(draft["job"]["publishBlocker"])

        def retry():
            with self.engine.begin() as conn:
                return JobDAO(conn).retry_parse(
                    int(draft["selectedSourceId"]), "retry", actor
                )

        def search(**filters):
            return self.request("GET", "/v1/jobs", params={"q": self.key, **filters})

        def blocked(expected, state=JobStatus.FAILED):
            detail = self.request("GET", f"/v1/jobs/{job_id}")
            self.assertEqual(detail["job"]["latestParseStatus"], expected)
            self.assertEqual(detail["job"]["status"], state)
            self.assertEqual(detail["job"]["allowedTransitions"], [])
            with self.engine.connect() as conn:
                self.assertEqual(JobDAO(conn).get(int(job_id)).status, state)
            page = search(status=state)
            self.assertEqual(page["list"], [detail["job"]])
            self.assertEqual(page["statusCounts"][str(int(state))], 1)
            self.assertEqual(sum(page["statusCounts"].values()), 1)
            self.assertTrue(detail["job"]["hasArchive"])
            self.assertTrue(detail["job"]["publishBlocker"])
            self.publish_one(job_id, detail["job"]["editToken"], published=False)
            self.change_status(detail, JobStatus.DRAFT, code=409)
            self.change_status(detail, JobStatus.RECRUITING, code=409)
            self.assertEqual(self.request("GET", f"/v1/jobs/{job_id}"), detail)

        self.request(
            "GET", "/v1/jobs", params={"status": 1, "parseStatus": 1}, code=422
        )
        task_id = retry()
        pending = search(parseStatus=1)
        self.assertEqual(pending["total"], 1)
        self.assertEqual(pending["list"][0]["id"], job_id)
        self.assertEqual(pending["parseStatusCounts"], {"1": 1, "2": 0})
        self.assertEqual(pending["statusCounts"]["1"], 0)
        self.assertEqual(search(status=1)["total"], 0)
        self.assertEqual(search()["total"], 1)
        blocked(JobParseStatus.PENDING, JobStatus.PENDING)
        with self.engine.begin() as conn:
            now = database_now(conn)
            self.assertTrue(
                JobDAO(conn).claim_task(task_id, actor, now, now + timedelta(minutes=1))
            )
        self.assertEqual(search(parseStatus=1)["total"], 0)
        running = search(parseStatus=2)
        self.assertEqual(running["parseStatusCounts"], {"1": 0, "2": 1})
        self.assertEqual(running["list"][0]["id"], job_id)
        blocked(JobParseStatus.RUNNING, JobStatus.PARSING)
        with self.engine.begin() as conn:
            self.assertTrue(
                JobDAO(conn).finish_task(
                    task_id, actor, database_now(conn), failure_code="TEST_FAILED"
                )
            )
        blocked(JobParseStatus.FAILED)
        task_id = retry()
        with self.engine.begin() as conn:
            self.assertTrue(JobDAO(conn).cancel_attempt(int(job_id), task_id, actor))
        blocked(JobParseStatus.CANCELLED)
        for quality in (JobQualityStatus.BLOCKED, JobQualityStatus.PASSED):
            task_id = retry()
            with self.engine.begin() as conn:
                dao = JobDAO(conn)
                now = database_now(conn)
                self.assertTrue(
                    dao.claim_task(task_id, actor, now, now + timedelta(minutes=1))
                )
                self.assertTrue(
                    dao.finish_task(
                        task_id, actor, now, parsed_json={}, quality_status=quality
                    )
                )
            if quality == JobQualityStatus.BLOCKED:
                blocked(JobParseStatus.SUCCEEDED)
        completed = search(status=1)
        self.assertEqual(completed["total"], 1)
        self.assertEqual(completed["parseStatusCounts"], {"1": 0, "2": 0})
        self.assertIsNone(completed["list"][0]["publishBlocker"])
        self.publish_one(job_id, token, published=False)
        self.publish_one(job_id, completed["list"][0]["editToken"])

    def test_only_paused_and_closed_jobs_can_reopen_without_batch_publication(self):
        detail = self.paste_and_save(
            {"requestKey": self.key, "profile": {"title": self.key}}
        )
        self.assertEqual(detail["job"]["allowedTransitions"], [JobStatus.RECRUITING])
        for state in set(JobStatus) - {JobStatus.DRAFT, JobStatus.RECRUITING}:
            self.change_status(detail, state, code=409)
        detail = self.change_status(detail, JobStatus.RECRUITING)
        for state in (JobStatus.PAUSED, JobStatus.CLOSED, JobStatus.FILLED):
            self.assertEqual(detail["job"]["allowedTransitions"], [3, 4, 5])
            self.change_status(detail, JobStatus.DRAFT, code=409)
            detail = self.change_status(detail, state)
            item = detail["job"]
            self.assertEqual(item["status"], state)
            ended = self.request(
                "GET", "/v1/jobs", params={"q": self.key, "status": "ended"}
            )
            self.assertEqual(ended["total"], 1)
            self.assertEqual(ended["list"], [item])
            self.assertTrue(item["publishBlocker"])
            self.publish_one(item["id"], item["editToken"], published=False)
            self.change_status(detail, JobStatus.DRAFT, code=409)
            if state == JobStatus.FILLED:
                self.assertEqual(item["allowedTransitions"], [])
                self.change_status(detail, JobStatus.RECRUITING, code=409)
                with self.assertRaises(BusinessError):
                    self.job_service.intake.retry(
                        int(item["id"]), int(detail["selectedSourceId"])
                    )
            else:
                self.assertEqual(item["allowedTransitions"], [JobStatus.RECRUITING])
                detail = self.change_status(detail, JobStatus.RECRUITING)
                self.assertEqual(detail["job"]["status"], JobStatus.RECRUITING)
                self.assertEqual(
                    self.request(
                        "GET", "/v1/jobs", params={"q": self.key, "status": "ended"}
                    )["total"],
                    0,
                )

    def test_publish_queues_the_current_facts_and_batch_keeps_per_job_results(self):
        service = self.job_service
        service.settings.job_portrait_model_enabled = True
        service.settings.dashscope_api_key = SecretStr("test-provider-key")
        service.dispatch_portraits = Mock()
        draft = self.paste_and_save(
            {"requestKey": self.key, "profile": {"title": "待发布岗位"}}
        )
        job_id = draft["job"]["id"]
        target = f"/v1/jobs/{job_id}"
        facts = target + "/facts"
        portrait = target.replace("/v1/jobs/", "/v1/job-portraits/")
        self.assertIsNone(self.request("GET", portrait))
        edited = self.request(
            "PUT",
            facts,
            json={
                "editToken": draft["job"]["editToken"],
                "profile": {"title": "修订待发布岗位"},
            },
        )
        self.assertIsNone(self.request("GET", portrait))
        self.request("POST", portrait, code=409)
        service.dispatch_portraits.assert_not_called()

        token = edited["job"]["editToken"]
        self.publish_one(job_id, token - 1, published=False)
        with patch.object(
            JobPortraitDAO,
            "enqueue",
            side_effect=BusinessError(ErrorCode.VERSION_CONFLICT, "画像任务登记失败。"),
        ):
            self.publish_one(job_id, token, published=False)
        self.assertEqual(self.request("GET", target), edited)
        self.assertIsNone(self.request("GET", portrait))
        service.dispatch_portraits.assert_not_called()

        missing = "9223372036854775807"
        results = self.request(
            "POST",
            "/v1/jobs/publish",
            json={
                "jobs": [
                    {"jobId": missing, "editToken": 1},
                    {"jobId": job_id, "editToken": token},
                ]
            },
        )
        self.assertEqual(
            [(item["jobId"], item["published"]) for item in results],
            [(missing, False), (job_id, True)],
        )
        self.assertIn("岗位不存在", results[0]["message"])
        active = self.request("GET", target)
        self.assertEqual(active["job"]["status"], 2)
        self.assertTrue(active["job"]["archiveConfirmed"])
        self.assertIsNotNone(active["profile"]["confirmedAt"])
        first_portrait = self.request("GET", portrait)
        self.assertEqual(first_portrait["state"], 1)
        profile_facts = select(job_portrait.c.facts_token).where(
            job_portrait.c.job_id == int(job_id)
        )
        with self.engine.connect() as connection:
            first_facts = connection.scalar(profile_facts)
        self.publish_one(job_id, token, published=False)
        self.publish_one(job_id, active["job"]["editToken"], published=False)
        service.dispatch_portraits.assert_called_once_with(int(job_id))

        self.request(
            "PUT",
            target + "/facts",
            code=409,
            json={
                "editToken": active["job"]["editToken"],
                "profile": {"title": "不能覆盖在招岗位"},
            },
        )
        active = self.request(
            "PUT",
            target + "/facts",
            json=_recruiting_update(
                {
                    "editToken": active["job"]["editToken"],
                    "status": 2,
                    "openHeadcount": 3,
                }
            ),
        )
        service.dispatch_portraits.assert_called_once_with(int(job_id))
        paused = self.request(
            "PUT",
            target + "/facts",
            json=_recruiting_update(
                {"editToken": active["job"]["editToken"], "status": 3}
            ),
        )
        self.publish_one(job_id, paused["job"]["editToken"], published=False)
        resumed = self.change_status(paused, JobStatus.RECRUITING)
        self.assertEqual(self.request("GET", portrait), first_portrait)
        self.assertEqual(resumed["job"]["openHeadcount"], 3)
        self.assertEqual(
            resumed["profile"]["confirmedAt"], active["profile"]["confirmedAt"]
        )

        paused = self.request(
            "PUT",
            target + "/facts",
            json=_recruiting_update(
                {"editToken": resumed["job"]["editToken"], "status": 3}
            ),
        )
        edited = self.request(
            "PUT",
            facts,
            json={
                "editToken": paused["job"]["editToken"],
                "profile": {"title": "重新开启岗位"},
            },
        )
        self.assertFalse(edited["job"]["archiveConfirmed"])
        self.assertIsNone(self.request("GET", portrait))
        service.dispatch_portraits.reset_mock()
        self.publish_one(job_id, edited["job"]["editToken"], published=False)
        published = self.change_status(edited, JobStatus.RECRUITING)
        self.assertEqual(published["job"]["status"], 2)
        self.assertTrue(published["job"]["archiveConfirmed"])
        next_portrait = self.request("GET", portrait)
        self.assertEqual(next_portrait["id"], first_portrait["id"])
        self.assertEqual(next_portrait["state"], 1)
        with self.engine.connect() as connection:
            self.assertGreater(connection.scalar(profile_facts), first_facts)
        service.dispatch_portraits.assert_called_once_with(int(job_id))

    def test_save_updates_facts_and_recruiting_atomically(self):
        draft = self.paste_and_save(
            {"requestKey": self.key, "profile": {"title": "合并保存"}}
        )
        path = f"/v1/jobs/{draft['job']['id']}/facts"
        self.request(
            "PUT",
            path,
            code=422,
            json={
                "editToken": draft["job"]["editToken"],
                "profile": {"title": "不能部分生效"},
                "recruiting": {
                    "status": 2,
                    "recruitingStartedOn": "2027-05-01",
                    "recruitingEndsOn": "2027-04-01",
                },
            },
        )
        self.assertEqual(self.request("GET", path.removesuffix("/facts")), draft)
        active = self.request(
            "PUT",
            path,
            json={
                "editToken": draft["job"]["editToken"],
                "profile": {"title": "保存并进入招聘中"},
                "recruiting": {"status": 2, "openHeadcount": 3},
            },
        )
        self.assertEqual(active["profile"]["title"], "保存并进入招聘中")
        self.assertEqual(
            (active["job"]["status"], active["job"]["openHeadcount"]), (2, 3)
        )
        paused = self.request(
            "PUT",
            path,
            json={
                "editToken": active["job"]["editToken"],
                "profile": {"title": "暂停并修订"},
                "recruiting": {"status": 3},
            },
        )
        self.assertEqual(paused["profile"]["title"], "暂停并修订")
        self.assertEqual(
            (paused["job"]["status"], paused["job"]["openHeadcount"]), (3, 3)
        )
        self.assertFalse(paused["job"]["archiveConfirmed"])

    def test_consolidated_sections_and_recruiting_updates(self):
        # A fresh test database has no region dictionary. Do not depend on a
        # previous knowledge-mapping test to have created the two entries.
        with self.engine.begin() as conn:
            conn.exec_driver_sql(
                "INSERT IGNORE INTO kb_region (region_code, region_name, parent_code, level_no) VALUES "
                "('110000', '北京市', NULL, 1), ('110105', '朝阳区', '110000', 3)"
            )
        detail = self.paste_and_save(
            {
                "requestKey": self.key,
                "profile": {
                    "title": f"结构化模块岗位 {self.key}",
                    "companyName": "用人单位",
                    "positionCoefficient": "1.2500",
                    "performanceCoefficient": 0,
                    "jobNotes": "保留备注",
                    "scheduleText": "早九晚六",
                    "sourceJobNo": "EXT-099",
                    "workContext": ["车间"],
                },
                "details": {
                    "contacts": [{"sortOrder": 1, "contactType": 1, "name": "负责人"}]
                },
            }
        )
        job_id = detail["job"]["id"]
        target = f"/v1/jobs/{job_id}"
        draft_url = target + "/facts"
        self.assertEqual(detail["profile"]["sourceJobNo"], "EXT-099")
        self.assertEqual(detail["profile"]["positionCoefficient"], "1.2500")
        self.assertEqual(detail["profile"]["performanceCoefficient"], "0.0000")
        self.assertEqual(detail["profile"]["workContext"], ["车间"])
        self.assertEqual(detail["details"]["workTime"][0]["scheduleText"], "早九晚六")
        self.assertEqual(detail["details"]["workTime"][0]["startTime"], "09:00:00")
        self.assertEqual(detail["details"]["workTime"][0]["endTime"], "18:00:00")
        [listing] = self.request("GET", "/v1/jobs", params={"q": self.key})["list"]
        details_summary = self.request("GET", target)["job"]
        for summary in (listing, details_summary):
            self.assertEqual(
                (summary["startTime"], summary["endTime"]), ("09:00:00", "18:00:00")
            )
        self.assertEqual(detail["details"]["contacts"][0]["contactType"], 1)
        self.assertEqual(detail["job"]["companyName"], "用人单位")

        detail = self.request(
            "PUT",
            draft_url,
            json={
                "editToken": detail["job"]["editToken"],
                "profile": {"benefits": ["社保/五险", "餐食/提供午餐"]},
                "details": {
                    "workAddresses": [
                        {
                            "sortOrder": 1,
                            "locationText": "北京市朝阳区",
                            "addressDetail": "示范楼",
                        },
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
        self.assertEqual(detail["details"]["workTime"][0]["endTime"], "06:00:00")
        [listing] = self.request("GET", "/v1/jobs", params={"q": self.key})["list"]
        for summary in (listing, detail["job"]):
            self.assertIsNone(summary["startTime"])
            self.assertIsNone(summary["endTime"])
        self.assertEqual(listing["scheduleText"], "夜班轮换")
        self.assertEqual(listing["benefits"], ["社保/五险", "餐食/提供午餐"])
        self.assertEqual(detail["job"]["benefits"], listing["benefits"])
        self.assertEqual(
            detail["details"]["workAddresses"][0]["workCity"], "北京/北京市/朝阳区"
        )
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
                },
            },
        )
        self.assertEqual(detail["details"]["workTime"][0]["startTime"], "22:30:00")
        self.assertEqual(detail["details"]["workTime"][0]["restText"], "双休")
        self.assertEqual(detail["profile"]["workContext"], ["车间"])

        for fields, expected in (
            (
                {"openHeadcount": 8, "headcountChangeNote": "增加两个名额"},
                "增加两个名额",
            ),
            ({"openHeadcount": 7}, "增加两个名额"),
            ({"headcountChangeNote": None}, None),
        ):
            detail = self.request(
                "PUT",
                target + "/facts",
                json=_recruiting_update(
                    {
                        "status": 1,
                        "editToken": detail["job"]["editToken"],
                        **fields,
                    }
                ),
            )
            self.assertEqual(detail["job"]["headcountChangeNote"], expected)

        updated = self.request(
            "PUT",
            draft_url,
            json={
                "editToken": detail["job"]["editToken"],
                "details": {"workAddresses": [], "workSchedule": []},
            },
        )
        self.assertIsNone(updated["profile"]["scheduleText"])
        self.assertEqual(updated["details"]["workAddresses"], [])
        self.assertEqual(updated["details"]["workTime"], [])

    def test_inline_contact_rename_and_reorder_keep_channels_without_reading_secrets(
        self,
    ):
        created = self.paste_and_save(
            {
                "requestKey": self.key,
                "profile": {"title": "岗位编辑测试"},
                "details": {
                    "contacts": [
                        {
                            "sortOrder": 1,
                            "name": "原联系人",
                            "phone": "13000000001",
                            "wechat": "fixture-id",
                        }
                    ]
                },
            }
        )
        original = created["details"]["contacts"][0]
        self.assertTrue(original["hasPhone"] and original["hasWechat"])
        self.assertNotIn("phone", original)
        archive_path = f"/v1/jobs/{created['job']['id']}/facts"
        patch = {
            "editToken": created["job"]["editToken"],
            "details": {
                "contacts": [
                    {
                        "contactId": original["contactId"],
                        "sortOrder": 7,
                        "name": "更名联系人",
                    }
                ]
            },
        }
        saved = self.request("PUT", archive_path, json=patch)
        contact = saved["details"]["contacts"][0]
        self.assertEqual((contact["sortOrder"], contact["name"]), (7, "更名联系人"))
        self.assertTrue(contact["hasPhone"] and contact["hasWechat"])
        self.assertNotIn("phone", contact)
        self.assertNotIn("wechat", contact)
        self.request("PUT", archive_path, json=patch, code=409)

    def test_private_channels_are_write_only_for_pasted_archives(self):
        phone, wechat = "+86 130 0000 0012", "job-contact-demo-only"
        contact = {"sortOrder": 1, "name": "约面联络", "phone": phone, "wechat": wechat}
        created = self.paste_and_save(
            {
                "requestKey": self.key,
                "profile": {
                    "title": "初版",
                    "salaryMin": "10000.00",
                    "salaryPeriod": 1,
                    "qualificationText": "具备流程设计经验。",
                },
                "details": {
                    "contacts": [contact],
                    "workAddresses": [
                        {"sortOrder": 1, "cityCode": "310000", "locationText": "上海市"}
                    ],
                },
            }
        )
        job_id = created["job"]["id"]
        url = f"/v1/jobs/{job_id}"
        visible = created["details"]["contacts"][0]
        self.assertTrue(visible["hasPhone"])
        self.assertTrue(visible["hasWechat"])
        self.assertNotIn("phone", visible)
        self.assertNotIn("wechat", visible)
        with self.engine.connect() as conn:
            dao = JobDAO(conn)
            saved = dao.read_current_fact(int(job_id), include_recruiting_contacts=True)
            db_contact = saved["details"]["job_contact"][0]
            self.assertEqual(
                self.crypto.decrypt(
                    db_contact.phone_ciphertext,
                    f"job-contact:v1:{job_id}:phone:".encode(),
                ).decode(),
                phone,
            )
            evidence = dao.source_attempts(int(job_id))[0].snapshot_parsed_json
            self.assertNotIn(phone, str(evidence))
            self.assertNotIn(wechat, str(evidence))

        changed = self.request(
            "PUT",
            url + "/facts",
            json={
                "editToken": created["job"]["editToken"],
                "details": {
                    "contacts": [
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
        visible = changed["details"]["contacts"][0]
        self.assertTrue(visible["hasPhone"])
        self.assertFalse(visible["hasWechat"])
