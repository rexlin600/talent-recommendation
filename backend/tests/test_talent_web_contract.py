import os
import unittest
from datetime import UTC, date, datetime
from unittest.mock import Mock, patch
from uuid import uuid4

from fastapi.testclient import TestClient
from pydantic import ValidationError
from sqlalchemy import delete, event, insert

from app.apps.web.main import create_app
from app.common.enums.resume_enums import IngestMethod, ResumeChannel, ResumeStatus
from app.common.enums.talent_enums import ProfileState, TalentState
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.models.resume import (
    resume,
    resume_archive_state,
    resume_basic,
    resume_education,
    resume_intent,
    resume_work_experience,
)
from app.models.talent import talent, talent_resume
from app.schemas.common.response import Page
from app.schemas.resume.request import IdentityMatchPermission, ResumeAction
from app.schemas.resume.response import MatchCandidate, ResumeDetail, TalentOption
from app.schemas.talent.directory import (
    TalentDetail,
    TalentDirectorySearch,
    TalentList,
    TalentSource,
    TalentSummary,
)

RESUME_ID = str(2**63 - 1)
TALENT_ID = str(2**63 - 2)
RESUME = f"/v1/resumes/{RESUME_ID}"
OWNERSHIP = f"/v1/talents/resume-ownership/{RESUME_ID}"
RECHECK = OWNERSHIP + "/recheck"
PERMISSION = OWNERSHIP + "/identity-match-permission"
ACTION = {"expectedRevision": 7, "reason": "  人工复核  "}
NOW = datetime(2026, 12, 2, tzinfo=UTC)
PUBLIC_TALENT_FIELDS = {
    "id",
    "name",
    "genderCode",
    "primaryResumeId",
    "currentLocation",
    "company",
    "position",
    "school",
    "degree",
    "expectedTitle",
    "version",
    "state",
    "profileState",
    "profileVersion",
    "industries",
    "positions",
    "profileRoleTags",
    "profileHighlights",
    "profileSkills",
    "profileFacets",
    "profileRiskSummary",
    "totalWorkYears",
    "salaryText",
    "salaryMin",
    "salaryMax",
    "salaryCurrency",
    "salaryPeriod",
    "noticePeriodDays",
    "educationLevel",
    "workStartYear",
    "latestJobStartDate",
    "latestJobStartPrecision",
    "latestJobEndDate",
    "latestJobEndPrecision",
    "latestJobIsOngoing",
    "expectedCity",
    "jobSearchStatus",
    "updatedAt",
    "createdAt",
    "lastActiveAt",
}


class TalentWebContractTests(unittest.TestCase):
    def setUp(self):
        self.service = Mock()
        self.client = self.enterContext(TestClient(create_app(self.service)))

    def envelope(self, response, code=200, error=None):
        self.assertEqual(response.status_code, code, response.text)
        self.assertEqual(response.headers["Cache-Control"], "no-store")
        body = response.json()
        self.assertEqual(
            set(body), {"status", "msg", "data", "errorCode", "errorMsg", "requestId"}
        )
        self.assertEqual(body["requestId"], response.headers["X-Request-ID"])
        self.assertTrue(body["requestId"])
        self.assertEqual(body["errorCode"], error.value if error else None)
        self.assertEqual(body["errorMsg"], body["msg"] if error else None)
        self.assertEqual(body["status"], "error" if error else "ok")
        return body["data"]

    def resume(self):
        return ResumeDetail(
            id=RESUME_ID,
            status=ResumeStatus.REVIEW,
            channel_code=100,
            platform_code=500,
            ingest_method=1,
            file_available=True,
            created_at=NOW,
            updated_at=NOW,
            revision=8,
            identity_match_allowed=True,
            match_candidates=[
                MatchCandidate(
                    talent_id=TALENT_ID,
                    name="测试候选人",
                    contact_types=["EMAIL"],
                    corroborating_types=["WORK"],
                    conflicts=["NAME_CONFLICT"],
                    can_confirm=False,
                )
            ],
        )

    def test_resume_construction_actions_serialize_public_candidate_evidence(self):
        cases = (
            ("POST", RECHECK, self.service.recheck_talent, ACTION, (RESUME_ID,)),
            (
                "PUT",
                PERMISSION,
                self.service.set_identity_match_permission,
                {**ACTION, "allowed": False},
                (RESUME_ID,),
            ),
        )
        for method, path, handle, body, ids in cases:
            with self.subTest(path=path):
                handle.return_value = self.resume()
                data = self.envelope(self.client.request(method, path, json=body))
                self.assertEqual(data["id"], RESUME_ID)
                self.assertEqual(data["revision"], 8)
                self.assertIs(data["identityMatchAllowed"], True)
                self.assertEqual(
                    data["matchCandidates"],
                    [
                        {
                            "talentId": TALENT_ID,
                            "name": "测试候选人",
                            "contactTypes": ["EMAIL"],
                            "corroboratingTypes": ["WORK"],
                            "conflicts": ["NAME_CONFLICT"],
                            "canConfirm": False,
                        }
                    ],
                )
                action = handle.call_args.args[-1]
                self.assertIsInstance(action, ResumeAction)
                self.assertEqual(
                    (action.expected_revision, action.reason), (7, "人工复核")
                )
                handle.assert_called_once_with(*ids, action)
                if method == "PUT":
                    self.assertIsInstance(action, IdentityMatchPermission)
                    self.assertIs(action.allowed, False)

    def test_request_rejects_coercion_unknown_fields_and_numeric_body_ids(self):
        for revision in ("7", 7.0, True, -1, 2**32):
            with self.subTest(revision=revision):
                result = self.envelope(
                    self.client.post(
                        RECHECK, json={**ACTION, "expectedRevision": revision}
                    ),
                    422,
                    ErrorCode.INVALID_REQUEST,
                )
                self.assertIn(["body", "expectedRevision"], result["fields"])
        for body, key in (
            ({**ACTION, "allowed": "false"}, "allowed"),
            ({**ACTION, "allowed": 1}, "allowed"),
            (ACTION, "allowed"),
            (
                {**ACTION, "allowed": True, "identityEvidence": "unexpected"},
                "identityEvidence",
            ),
        ):
            with self.subTest(body=body):
                result = self.envelope(
                    self.client.put(PERMISSION, json=body),
                    422,
                    ErrorCode.INVALID_REQUEST,
                )
                self.assertIn(["body", key], result["fields"])
        result = self.envelope(
            self.client.put(
                RESUME + "/profile",
                json={
                    **ACTION,
                    "decision": "confirm",
                    "talent": {"mode": "existing", "talentId": int(TALENT_ID)},
                },
            ),
            422,
            ErrorCode.INVALID_REQUEST,
        )
        self.assertTrue(
            any(
                p[0] == "body"
                and p[-4:] == ["confirm", "talent", "existing", "talentId"]
                for p in result["fields"]
            ),
            result,
        )
        self.service.recheck_talent.assert_not_called()
        self.service.set_identity_match_permission.assert_not_called()
        self.service.confirm.assert_not_called()

    def test_invalid_path_ids_and_version_conflict_return_the_error_envelope(self):
        for talent_id in ("0", "01", "1e3", str(2**63)):
            with self.subTest(talent_id=talent_id):
                self.envelope(
                    self.client.get(f"/v1/talents/{talent_id}"),
                    422,
                    ErrorCode.INVALID_REQUEST,
                )
        self.service.recheck_talent.side_effect = BusinessError(
            ErrorCode.VERSION_CONFLICT
        )
        self.envelope(
            self.client.post(RECHECK, json=ACTION), 409, ErrorCode.VERSION_CONFLICT
        )

    def test_candidate_schema_rejects_internal_fields_and_sensitive_text(self):
        (candidate,) = self.resume().match_candidates
        public = candidate.model_dump(by_alias=True)
        for extra in (
            {"keyHash": "fake digest"},
            {"sourceRecordId": "321"},
            {"score": 100},
        ):
            with self.subTest(extra=extra), self.assertRaises(ValidationError):
                MatchCandidate.model_validate(public | extra)
        for label in ("contactTypes", "corroboratingTypes", "conflicts"):
            with self.subTest(label=label), self.assertRaises(ValidationError):
                MatchCandidate.model_validate(
                    public | {label: ["private@example.invalid"]}
                )

    def test_talent_list_and_detail_use_string_ids_and_camel_case_paging(self):
        summary = TalentSummary(
            id=TALENT_ID,
            name="测试",
            primary_resume_id=RESUME_ID,
            current_location=None,
            company=None,
            position=None,
            school=None,
            degree=None,
            expected_title=None,
            expected_city="测试城市",
            latest_job_start_date=date(2022, 8, 1),
            latest_job_start_precision=2,
            updated_at=NOW,
            education_level=3,
            job_search_status=0,
            version=0,
            state=TalentState.ARCHIVED,
            profile_state=ProfileState.UPDATE_PENDING,
            profile_version=3,
        )
        detail = TalentDetail(**summary.model_dump())
        sources = [
            TalentSource(
                resume_id=RESUME_ID,
                file_name=None,
                file_extension="pdf",
                size_bytes=2048,
                sha256="a" * 64,
                is_primary=True,
                status=ResumeStatus.PARSED,
                revision=7,
                channel_code=ResumeChannel.BOSS,
                ingest_method=IngestMethod.PLATFORM_DOWNLOAD,
                updated_by="operator",
                updated_at=NOW,
                file_available=True,
            )
        ]
        with (
            patch(
                "app.services.talent.service.list_talents",
                return_value=TalentList(
                    items=[summary],
                    total=21,
                    page_no=2,
                    page_size=20,
                    state_counts={"1": 9, "2": 2, "3": 21, "4": 4},
                ),
            ) as list_talents,
            patch(
                "app.services.talent.service.get_talent", return_value=detail
            ) as get_talent,
            patch(
                "app.services.talent.service.get_talent_resumes", return_value=sources
            ) as linked_resumes,
        ):
            listing = self.envelope(
                self.client.get(
                    "/v1/talents",
                    params={
                        "q": " 测试 ",
                        "pageNo": 2,
                        "pageSize": 20,
                        "state": TalentState.ARCHIVED,
                        "updatedFrom": "2026-12-02T08:00:00+08:00",
                        "updatedTo": "2026-12-03T00:00:00Z",
                        "jobSearchStatus": 0,
                    },
                )
            )
            params = list_talents.call_args.args[1]
            list_talents.assert_called_once_with(
                self.service.engine, params, linkable_only=False
            )
            self.assertIsInstance(params, TalentDirectorySearch)
            self.assertEqual((params.q, params.offset), ("测试", 20))
            self.assertEqual(
                (params.state, params.updated_from, params.job_search_status),
                (TalentState.ARCHIVED, NOW, 0),
            )
            self.assertIsNotNone(params.updated_to.utcoffset())
            self.assertEqual(
                (listing["pageNo"], listing["pageSize"], listing["total"]), (2, 20, 21)
            )
            self.assertEqual(listing["list"][0]["id"], TALENT_ID)
            self.assertEqual(listing["stateCounts"], {"1": 9, "2": 2, "3": 21, "4": 4})
            row = listing["list"][0]
            self.assertEqual(set(row), PUBLIC_TALENT_FIELDS)
            self.assertEqual(
                (
                    row["expectedCity"],
                    row["latestJobStartDate"],
                    row["latestJobStartPrecision"],
                    row["jobSearchStatus"],
                ),
                ("测试城市", "2022-08-01", 2, 0),
            )
            person = self.envelope(self.client.get(f"/v1/talents/{TALENT_ID}"))
            get_talent.assert_called_once_with(self.service.engine, int(TALENT_ID))
            self.assertEqual(person["primaryResumeId"], RESUME_ID)
            self.assertNotIn("sources", person)
            linked_resumes.assert_not_called()
            self.assertTrue({"genderCode", "birthYear", "birthMonth"}.issubset(person))
            self.assertEqual(
                (person["profileState"], person["profileVersion"]),
                (ProfileState.UPDATE_PENDING, 3),
            )
            self.assertEqual(
                self.envelope(self.client.get(f"/v1/talents/{TALENT_ID}/resumes")),
                [
                    {
                        "resumeId": RESUME_ID,
                        "fileName": None,
                        "fileExtension": "pdf",
                        "sizeBytes": 2048,
                        "sha256": "a" * 64,
                        "isPrimary": True,
                        "status": ResumeStatus.PARSED,
                        "revision": 7,
                        "channelCode": ResumeChannel.BOSS,
                        "ingestMethod": IngestMethod.PLATFORM_DOWNLOAD,
                        "updatedBy": "operator",
                        "updatedAt": "2026-12-02T00:00:00Z",
                        "fileAvailable": True,
                    }
                ],
            )

    def test_talent_directory_rejects_invalid_states_ranges_and_private_queries(self):
        with patch("app.services.talent.service.list_talents") as list_talents:
            for query in (
                {"state": 0},
                {"state": 5},
                {"updatedFrom": "2026-12-02T08:00:00"},
                {"updatedTo": "2026-12-02T08:00:00"},
                {
                    "updatedFrom": "2026-12-02T08:00:00+08:00",
                    "updatedTo": "2026-12-02T00:00:00Z",
                },
                {
                    "updatedFrom": "2026-12-03T08:00:00+08:00",
                    "updatedTo": "2026-12-02T00:00:00Z",
                },
                {"educationLevel": 7},
                {"jobSearchStatus": 4},
                {"phoneCipher": "test-only-value"},
            ):
                with self.subTest(query=query):
                    error = self.envelope(
                        self.client.get("/v1/talents", params=query),
                        422,
                        ErrorCode.INVALID_REQUEST,
                    )
                    self.assertTrue(error["fields"])
            list_talents.assert_not_called()

    def test_openapi_documents_talent_directory_and_construction_contract(self):
        schema = self.client.get("/openapi.json").json()
        for method, path in (
            ("get", "/v1/talents"),
            ("get", "/v1/talents/{talent_id}"),
            ("get", "/v1/talents/{talent_id}/resumes"),
            ("get", "/v1/talents/{talent_id}/evidence"),
            ("patch", "/v1/talents/{talent_id}"),
            ("post", "/v1/talents/resume-ownership/{resume_id}/recheck"),
            (
                "put",
                "/v1/talents/resume-ownership/{resume_id}/identity-match-permission",
            ),
        ):
            with self.subTest(path=path):
                operation = schema["paths"][path][method]
                self.assertIn("200", operation["responses"])
                error = operation["responses"]["422"]["content"]["application/json"][
                    "schema"
                ]
                self.assertIn("ApiResponse_ErrorDetails", error["$ref"])
                for parameter in operation["parameters"]:
                    if parameter["in"] == "path":
                        self.assertEqual(parameter["schema"]["type"], "string")
                if method in ("post", "put"):
                    response = operation["responses"]["200"]["content"][
                        "application/json"
                    ]["schema"]
                    self.assertIn("ResumeDetail", response["$ref"])
        permission = schema["components"]["schemas"]["IdentityMatchPermission"]
        self.assertEqual(permission["properties"]["allowed"]["type"], "boolean")
        self.assertEqual(
            permission["properties"]["expectedRevision"]["type"], "integer"
        )
        directory = schema["paths"]["/v1/talents"]["get"]
        self.assertTrue(
            {
                "q",
                "state",
                "updatedFrom",
                "updatedTo",
                "educationLevel",
                "jobSearchStatus",
            }.issubset(parameter["name"] for parameter in directory["parameters"])
        )
        response = directory["responses"]["200"]["content"]["application/json"][
            "schema"
        ]
        variants = schema["components"]["schemas"][response["$ref"].split("/")[-1]][
            "properties"
        ]["data"]["anyOf"]
        self.assertTrue(any("TalentList" in item.get("$ref", "") for item in variants))
        self.assertTrue(
            any("TalentOption" in item.get("$ref", "") for item in variants)
        )
        self.assertTrue(
            {"view", "linkableOnly"}.issubset(
                parameter["name"] for parameter in directory["parameters"]
            )
        )
        self.assertNotIn("/v1/talents/resume-ownership/options", schema["paths"])

    def test_simple_paging_uses_a_dedicated_projection_with_optional_eligibility(self):
        response = Page[TalentOption](
            items=[TalentOption(id="2", name="合成人才", current_location="上海")],
            total=4,
            page_no=2,
            page_size=1,
        )
        with (
            patch(
                "app.services.talent.service.list_simple_talents", return_value=response
            ) as simple,
            patch("app.services.talent.service.list_talents") as directory,
        ):
            for linkable in ("true", "false"):
                query = {
                    "view": "simple",
                    "linkableOnly": linkable,
                    "q": "合成",
                    "pageNo": 2,
                    "pageSize": 1,
                }
                data = self.envelope(self.client.get("/v1/talents", params=query))
                self.assertEqual(
                    data,
                    {
                        "list": [
                            {"id": "2", "name": "合成人才", "currentLocation": "上海"}
                        ],
                        "total": 4,
                        "pageNo": 2,
                        "pageSize": 1,
                    },
                )
                params = simple.call_args.args[1]
                self.assertEqual(params.q, "合成")
                self.assertEqual(params.page_no, 2)
                self.assertEqual(params.page_size, 1)
                self.assertEqual(params.linkable_only, linkable == "true")
            directory.assert_not_called()
            invalid = self.client.get(
                "/v1/talents", params={"view": "simple", "company": "合成"}
            )
            self.assertEqual(invalid.status_code, 422)


@unittest.skipUnless(
    os.environ.get("RESUME_WORKFLOW_TEST_URL"),
    "Requires an isolated, migrated local MySQL database.",
)
class TalentDirectoryMySQLTests(unittest.TestCase):
    def test_search_filters_all_state_counts_before_applying_tab_and_paging(self):
        settings = Settings(database_url=os.environ["RESUME_WORKFLOW_TEST_URL"])
        test_db = settings.require_database_url()
        self.assertNotEqual(
            test_db.database, Settings().require_database_url().database
        )
        self.assertIn(test_db.host, {"127.0.0.1", "localhost", "::1"})
        engine = database_engine(settings)
        self.addCleanup(engine.dispose)
        marker = "隔离筛选%" + uuid4().hex
        base = {
            "state": TalentState.ACTIVE,
            "job_search_status": 0,
            "updated_at": datetime(2026, 12, 2, 8),
        }
        matches, hidden = [], []
        resume_ids = []
        with engine.begin() as connection:

            def add_person(*, name=marker, current_location="合成测试城", **overrides):
                resume_id = connection.execute(
                    insert(resume).values(
                        channel_code=100,
                        source_key=uuid4().hex,
                        sha256="0" * 64,
                        fetched_at=base["updated_at"],
                        status=ResumeStatus.PARSED,
                    )
                ).inserted_primary_key[0]
                connection.execute(
                    insert(resume_archive_state).values(
                        resume_id=resume_id, confirmed_at=base["updated_at"]
                    )
                )
                resume_ids.append(resume_id)
                owner_id = connection.execute(
                    insert(talent).values(
                        **(base | overrides), resume_primary_id=resume_id
                    )
                ).inserted_primary_key[0]
                for model, fields in (
                    (
                        resume_basic,
                        {"name": name, "current_location": current_location},
                    ),
                    (
                        resume_education,
                        {"school_name": "合成院校", "education_level": 3},
                    ),
                    (resume_work_experience, {"company_name": "合成公司"}),
                    (resume_intent, {"expected_city": "合成意向城", "is_primary": 1}),
                    (
                        talent_resume,
                        {"talent_id": owner_id, "bind_method": 1, "bind_reason": {}},
                    ),
                ):
                    connection.execute(
                        insert(model).values(resume_id=resume_id, **fields)
                    )
                return owner_id

            for state in (TalentState.ACTIVE, *TalentState):
                matches.append(add_person(state=state))
            for overrides in (
                {"tenant_id": 4},
                {"retention_until": date(2000, 1, 1)},
                {"is_deleted": 1},
            ):
                hidden.append(add_person(**overrides))
            excluded = [
                add_person(**overrides)
                for overrides in (
                    {"updated_at": datetime(2026, 12, 3, 8)},
                    {"updated_at": datetime(2026, 12, 2, 7, 59, 59)},
                    {"current_location": "其他城市"},
                    {"name": marker.replace("%", "不同")},
                )
            ]

        def clean_synthetic_records():
            with engine.begin() as connection:
                for model in (
                    talent_resume,
                    resume_archive_state,
                    resume_basic,
                    resume_education,
                    resume_work_experience,
                    resume_intent,
                ):
                    connection.execute(
                        delete(model).where(model.c.resume_id.in_(resume_ids))
                    )
                connection.execute(
                    delete(talent).where(talent.c.id.in_(matches + hidden + excluded))
                )
                connection.execute(delete(resume).where(resume.c.id.in_(resume_ids)))

        self.addCleanup(clean_synthetic_records)
        client = self.enterContext(TestClient(create_app(Mock(engine=engine))))
        filters = {
            "q": marker,
            "city": "合成测试城",
            "school": "合成院校",
            "company": "合成公司",
            "expectedCity": "合成意向城",
            "educationLevel": 3,
            "jobSearchStatus": 0,
            "updatedFrom": "2026-12-02T00:00:00Z",
            "updatedTo": "2026-12-03T00:00:00Z",
        }
        counts = {"1": 2, "2": 1, "3": 1, "4": 1}

        def check_page(expected_ids, total, **params):
            response = client.get("/v1/talents", params=filters | params)
            self.assertEqual(response.status_code, 200, response.text)
            self.assertEqual(response.headers["Cache-Control"], "no-store")
            self.assertNotIn("-cipher", response.text)
            data = response.json()["data"]
            self.assertEqual(data["stateCounts"], counts)
            self.assertEqual(data["total"], total)
            self.assertEqual(
                [row["id"] for row in data["list"]],
                [str(identifier) for identifier in expected_ids],
            )
            for row in data["list"]:
                self.assertEqual(set(row), PUBLIC_TALENT_FIELDS)
                self.assertEqual(
                    datetime.fromisoformat(row["updatedAt"]).astimezone(UTC), NOW
                )

        check_page(reversed(matches), 5)
        check_page([matches[1]], 2, state=1, pageNo=1, pageSize=1)
        check_page([matches[0]], 2, state=1, pageNo=2, pageSize=1)
        for state in (TalentState.DISABLED, TalentState.ARCHIVED, TalentState.MERGED):
            check_page([matches[state]], 1, state=state)
        statements = []

        def capture(_conn, _cursor, statement, *_args):
            statements.append(statement.lower())

        event.listen(engine, "before_cursor_execute", capture)
        try:
            for linkable, ids in (
                (False, matches + excluded[:3]),
                (True, matches[:2] + excluded[:3]),
            ):
                response = client.get(
                    "/v1/talents",
                    params={
                        "view": "simple",
                        "linkableOnly": str(linkable),
                        "q": marker,
                    },
                )
                self.assertEqual(response.status_code, 200, response.text)
                data = response.json()["data"]
                self.assertEqual(data["total"], len(ids))
                self.assertEqual(
                    data["list"],
                    [
                        {
                            "id": str(identifier),
                            "name": marker,
                            "currentLocation": "其他城市"
                            if identifier == excluded[2]
                            else "合成测试城",
                        }
                        for identifier in ids
                    ],
                )
            page = client.get(
                "/v1/talents",
                params={
                    "view": "simple",
                    "linkableOnly": "true",
                    "q": marker,
                    "pageNo": 2,
                    "pageSize": 1,
                },
            ).json()["data"]
            self.assertEqual([r["id"] for r in page["list"]], [str(matches[1])])
        finally:
            event.remove(engine, "before_cursor_execute", capture)
        self.assertTrue(statements)
        for heavy_join in (
            "talent_portrait",
            "resume_work_experience",
            "resume_education",
            "resume_intent",
        ):
            self.assertFalse(
                any(heavy_join in query for query in statements), heavy_join
            )

        for identifier in hidden:
            response = client.get(f"/v1/talents/{identifier}")
            self.assertEqual(response.status_code, 404)
