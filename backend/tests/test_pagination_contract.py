import unittest
from typing import Annotated

import httpx
from fastapi import FastAPI, Query

from app.exception.error_codes import ErrorCode, ErrorDomain
from app.exception.errors import BusinessError, MissingSetting
from app.exception.handlers import register_exception_handlers
from app.schemas.common.request import PageRequest
from app.schemas.common.response import ApiResponse, Page


class PaginationContractTests(unittest.IsolatedAsyncioTestCase):
    async def asyncSetUp(self):
        test_app = FastAPI()
        register_exception_handlers(test_app)

        def page_response(page: PageRequest) -> ApiResponse[Page[int]]:
            rows = [1, 2, 3]
            items = rows[page.offset : page.offset + page.page_size]
            return ApiResponse[Page[int]].ok(
                Page[int].from_request(page, items, len(rows)), "test-request"
            )

        @test_app.get("/pages")
        def list_page(page: Annotated[PageRequest, Query()]) -> ApiResponse[Page[int]]:
            return page_response(page)

        @test_app.post("/pages")
        def search_page(page: PageRequest) -> ApiResponse[Page[int]]:
            return page_response(page)

        @test_app.get("/conflict")
        def conflict():
            raise BusinessError(ErrorCode.VERSION_CONFLICT)

        @test_app.get("/dependency-error")
        def unavailable():
            raise MissingSetting("TEST_SETTING")

        @test_app.get("/internal-error")
        def failure():
            raise RuntimeError("internal details")

        self.client = httpx.AsyncClient(
            transport=httpx.ASGITransport(app=test_app, raise_app_exceptions=False),
            base_url="http://test",
        )
        self.addAsyncCleanup(self.client.aclose)

    async def test_query_and_body_use_the_same_page_contract(self):
        params = {"pageNo": 2, "pageSize": 2}
        expected = {"list": [3], "total": 3, **params}
        for response in (
            await self.client.get("/pages", params=params),
            await self.client.post("/pages", json=params),
        ):
            self.assertEqual(response.status_code, 200, response.text)
            self.assertEqual(response.json()["data"], expected)
            self.assertEqual(response.json()["requestId"], "test-request")

        defaults = (await self.client.get("/pages")).json()["data"]
        self.assertEqual(
            defaults, {"list": [1, 2, 3], "total": 3, "pageNo": 1, "pageSize": 20}
        )
        empty = (
            await self.client.get("/pages", params={"pageNo": 3, "pageSize": 2})
        ).json()["data"]
        self.assertEqual(empty, {"list": [], "total": 3, "pageNo": 3, "pageSize": 2})

    async def test_validation_and_business_errors_use_the_envelope(self):
        invalid = await self.client.get("/pages", params={"pageNo": 0, "pageSize": 101})
        self.assertEqual(invalid.status_code, 422, invalid.text)
        self.assertEqual(
            invalid.json()["data"]["fields"],
            [["query", "pageNo"], ["query", "pageSize"]],
        )
        self.assertEqual(invalid.json()["errorCode"], 10000001)

        legacy = await self.client.post("/pages", json={"limit": 10, "cursor": "old"})
        self.assertEqual(legacy.status_code, 422)
        self.assertEqual(legacy.json()["errorCode"], 10000001)

        conflict = await self.client.get("/conflict")
        self.assertEqual(conflict.status_code, 409)
        body = conflict.json()
        self.assertEqual(body["status"], "error")
        self.assertEqual(body["errorCode"], 10000011)
        self.assertEqual(body["errorMsg"], "记录已更新")
        self.assertEqual(body["requestId"], conflict.headers["X-Request-ID"])

    async def test_dependency_and_internal_errors_use_public_descriptions(self):
        for path, status, code in (
            ("/dependency-error", 503, ErrorCode.DEPENDENCY_UNAVAILABLE),
            ("/internal-error", 500, ErrorCode.INTERNAL_ERROR),
        ):
            response = await self.client.get(path)
            self.assertEqual(response.status_code, status)
            body = response.json()
            self.assertEqual(body["errorCode"], code.value)
            self.assertEqual(body["errorMsg"], code.description)
            self.assertEqual(body["requestId"], response.headers["X-Request-ID"])


class ErrorCodeTests(unittest.TestCase):
    def test_catalog_uses_unique_eight_digit_codes_in_reserved_domains(self):
        codes = [member.value for member in ErrorCode]
        self.assertEqual(len(codes), len(set(codes)))
        for code in codes:
            self.assertRegex(str(code), r"^[0-9]{8}$")
            self.assertIn(code // 1_000_000, {domain.value for domain in ErrorDomain})
        self.assertEqual(ErrorDomain.RESUME.code(1), 20000001)
        self.assertEqual(ErrorDomain.JOB.code(1), 22000001)
        with self.assertRaises(ValueError):
            ErrorDomain.JOB.code(1_000_000)
