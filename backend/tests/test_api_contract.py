import unittest

import httpx

from app.apps.rpc.main import app as rpc_app
from app.apps.web.main import app

RESPONSE_FIELDS = {"status", "msg", "data", "errorCode", "errorMsg", "requestId"}


class ApiContractTests(unittest.IsolatedAsyncioTestCase):
    async def asyncSetUp(self):
        self.client = httpx.AsyncClient(
            transport=httpx.ASGITransport(app=app, raise_app_exceptions=False),
            base_url="http://test",
        )
        self.addAsyncCleanup(self.client.aclose)

    def envelope(self, response, status_code, code=None):
        self.assertEqual(response.status_code, status_code, response.text)
        body = response.json()
        self.assertEqual(set(body), RESPONSE_FIELDS)
        self.assertEqual(body["status"], "error" if code else "ok")
        self.assertEqual(body["errorCode"], code)
        if code is not None:
            self.assertIs(type(body["errorCode"]), int)
        self.assertEqual(body["errorMsg"], body["msg"] if code else None)
        self.assertTrue(body["requestId"])
        self.assertEqual(body["requestId"], response.headers["X-Request-ID"])
        return body["data"]

    async def test_health_and_error_handlers(self):
        first = await self.client.get("/v1/health")
        self.assertIsNone(self.envelope(first, 200))
        missing = await self.client.get("/missing")
        self.envelope(missing, 404, 10000003)
        wrong_method = await self.client.delete("/v1/health")
        self.envelope(wrong_method, 405, 10000004)
        self.assertEqual(wrong_method.headers["Allow"], "GET")
        self.assertNotEqual(first.headers["X-Request-ID"], missing.headers["X-Request-ID"])

    async def test_legacy_resume_routes_are_removed(self):
        schema = (await self.client.get("/openapi.json")).json()
        self.assertEqual(set(schema["paths"]), {"/v1/health"})
        self.envelope(await self.client.get("/v1/resumes"), 404, 10000003)


    async def test_rpc_is_a_separate_http_application(self):
        self.envelope(await self.client.get("/rpc/v1/health"), 404, 10000003)
        async with httpx.AsyncClient(
            transport=httpx.ASGITransport(app=rpc_app), base_url="http://test-rpc"
        ) as rpc:
            self.assertIsNone(self.envelope(await rpc.get("/rpc/v1/health"), 200))
            self.envelope(await rpc.get("/v1/health"), 404, 10000003)
            schema = (await rpc.get("/openapi.json")).json()
            self.assertEqual(set(schema["paths"]), {"/rpc/v1/health"})
