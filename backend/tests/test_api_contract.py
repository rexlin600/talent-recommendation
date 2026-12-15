import unittest
from unittest.mock import MagicMock

import httpx
from sqlalchemy.exc import OperationalError

from app.apps.rpc.main import app as rpc_app
from app.apps.web.main import app, create_app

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
        self.assertNotEqual(
            first.headers["X-Request-ID"], missing.headers["X-Request-ID"]
        )

    async def test_request_log_uses_only_route_and_correlation_metadata(self):
        with self.assertLogs("app.core.middleware.request_id", level="INFO") as logs:
            response = await self.client.post(
                "/private-path?text=private-query", json={"q": "private-body"}
            )
        record = logs.output[0]
        self.assertIn(response.headers["X-Request-ID"], record)
        self.assertIn("method=POST route=unmatched status=404 duration_ms=", record)
        self.assertNotIn("private-", record)

    async def test_resume_routes_are_mounted_on_web(self):
        schema = (await self.client.get("/openapi.json")).json()
        self.assertEqual(
            schema["paths"]["/v1/resumes"]["get"]["operationId"], "searchResumes"
        )
        self.assertEqual(
            schema["paths"]["/v1/files/uploads/{purpose}"]["post"]["operationId"],
            "uploadFiles",
        )

    async def test_readiness_tracks_database_outage_and_recovery(self):
        service = MagicMock()
        service.engine.connect.side_effect = OperationalError(
            "SELECT :private_value",
            {"private_value": "private-sql-parameter"},
            RuntimeError(2003, "private-driver-message"),
        )
        async with httpx.AsyncClient(
            transport=httpx.ASGITransport(app=create_app(service)),
            base_url="http://test",
        ) as client:
            self.envelope(await client.get("/v1/health"), 200)
            service.engine.connect.assert_not_called()

            with self.assertLogs("app.exception.handlers", level="WARNING") as captured:
                unavailable = await client.get(
                    "/v1/ready?secret=private-query-parameter"
                )
            self.envelope(unavailable, 503, 10000007)
            self.assertEqual(unavailable.headers["Cache-Control"], "no-store")
            log = captured.output[0]
            self.assertIn(unavailable.headers["X-Request-ID"], log)
            self.assertIn(
                "route=get_readiness exception=OperationalError driver_code=2003", log
            )
            self.assertNotIn("private-", log)

            service.engine.connect.side_effect = None
            ready = await client.get("/v1/ready")
            self.envelope(ready, 200)
            self.assertEqual(ready.headers["Cache-Control"], "no-store")
            connection = service.engine.connect.return_value.__enter__.return_value
            connection.exec_driver_sql.assert_called_once_with("SELECT 1")

    async def test_rpc_is_a_separate_http_application(self):
        self.envelope(await self.client.get("/rpc/v1/health"), 404, 10000003)
        async with httpx.AsyncClient(
            transport=httpx.ASGITransport(app=rpc_app), base_url="http://test-rpc"
        ) as rpc:
            self.assertIsNone(self.envelope(await rpc.get("/rpc/v1/health"), 200))
            self.envelope(await rpc.get("/v1/health"), 404, 10000003)
            schema = (await rpc.get("/openapi.json")).json()
            self.assertEqual(set(schema["paths"]), {"/rpc/v1/health"})
