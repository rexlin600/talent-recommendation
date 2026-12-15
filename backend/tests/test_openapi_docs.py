"""Prevent undocumented fields from reaching Scalar or the generated TypeScript API."""

import unittest

import httpx

from app.apps.rpc.main import app as rpc
from app.apps.web.main import app as web


class DocumentationTests(unittest.IsolatedAsyncioTestCase):
    async def test_documentation_routes(self):
        for app in (web, rpc):
            async with httpx.AsyncClient(
                transport=httpx.ASGITransport(app=app), base_url="http://test"
            ) as client:
                schema = (await client.get("/openapi.json")).json()
                self.assertEqual(schema, app.openapi())
                paths = ["/docs"]
                if app is web:
                    paths.append("/api/docs")
                    self.assertEqual(
                        (await client.get("/api/openapi.json")).json(), schema
                    )
                else:
                    self.assertEqual(set(schema["paths"]), {"/rpc/v1/health"})
                for path in paths:
                    response = await client.get(path)
                    self.assertEqual(response.status_code, 200)
                    self.assertIn("Scalar.createApiReference", response.text)
                    self.assertIn('"/openapi.json"', response.text)
                    self.assertRegex(
                        response.text, r'"agent":\s*\{\s*"disabled":\s*true'
                    )
                    self.assertRegex(response.text, r'"telemetry":\s*false')
                    self.assertNotIn(path, schema["paths"])
                self.assertNotIn("/api/openapi.json", schema["paths"])

    def assert_documented(self, item, name):
        self.assertRegex(item.get("description", ""), "[一-鿿]", name)

    def test_operations_and_models_are_documented(self):
        for app in (web, rpc):
            schema = app.openapi()
            tags = {t["name"] for t in schema["tags"]}
            for name, model in schema["components"]["schemas"].items():
                self.assert_documented(model, name)
                for key, field in model.get("properties", {}).items():
                    self.assert_documented(field, f"{name}.{key}")
            for path in schema["paths"].values():
                for op in path.values():
                    name = op["operationId"]
                    self.assertRegex(op["summary"], "[一-鿿]", name)
                    self.assert_documented(op, name)
                    self.assertTrue(set(op["tags"]) <= tags, name)
                    for param in op.get("parameters", []):
                        self.assert_documented(param, f"{name}.{param['name']}")
                    if "requestBody" in op:
                        self.assert_documented(op["requestBody"], name)
                    for code, response in op["responses"].items():
                        self.assert_documented(response, f"{name}.{code}")
                        self.assert_documented(
                            response["headers"]["X-Request-ID"], name
                        )

    def test_workbench_endpoint_surface_keeps_active_and_non_page_contracts(self):
        paths = web.openapi()["paths"]
        root = "/v1/recommendations"
        for path in (
            "/projects",
            "/projects/{job_id}",
            "/jobs",
            "/history",
            "/jobs/{job_id}/windows",
            "/windows/{window_id}",
            "/windows/{window_id}/refill",
        ):
            self.assertNotIn(root + path, paths)
        for path, method in (
            (root + "/desk-projects", "get"),
            (root + "/jobs/{job_id}/select", "post"),
            (root + "/jobs/{job_id}/live", "post"),
            (root + "/windows/{window_id}/candidates/{talent_id}/feedback", "post"),
            ("/v1/jobs/publish", "post"),
            ("/v1/files/uploads/{purpose}", "post"),
            ("/v1/files/originals/{purpose}/{record_id}", "get"),
            ("/v1/parsing/batches/{purpose}", "get"),
            ("/v1/parsing/batches/{purpose}/{batch_id}", "get"),
            ("/v1/parsing/records/{purpose}/{record_id}/history", "get"),
            ("/v1/parsing/records/{record_id}/retry", "post"),
            ("/v1/resumes/{resume_id}/review", "post"),
            ("/v1/resumes/structured", "post"),
            ("/v1/resumes/{resume_id}/identity-match-permission", "put"),
            ("/v1/resumes/{resume_id}/match-candidates/{talent_id}/reject", "post"),
            ("/v1/ready", "get"),
        ):
            self.assertIn(method, paths[path], path)
        for path in (
            "/v1/jobs/{job_id}/publish",
            "/v1/jobs/{job_id}/portrait/conditions/{condition_id}/restore",
            "/v1/resumes/{resume_id}/confirm",
            "/v1/resumes/{resume_id}/retain-review",
            "/v1/resumes/{resume_id}/invalidate",
        ):
            self.assertNotIn(path, paths)
        for path in (
            "/v1/parsing/resumes/{resume_id}/parse-tasks",
            "/v1/parsing/jobs/{job_id}/sources/{source_id}/retry",
            "/v1/jobs/batches",
            "/v1/resumes/batches",
            "/v1/resumes/{resume_id}/original",
        ):
            self.assertNotIn(path, paths)
