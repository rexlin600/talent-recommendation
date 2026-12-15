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
                    self.assertIn('"operationsSorter": (() => {', response.text)
                    self.assertNotIn("__route_declaration_order__", response.text)
                    self.assertNotIn(path, schema["paths"])
                self.assertNotIn("/api/openapi.json", schema["paths"])

    def test_knowledge_paths_have_exactly_two_domain_groups(self):
        schema = web.openapi()
        for path, methods in schema["paths"].items():
            if not path.startswith("/v1/knowledge/"):
                continue
            self.assertIn(path.split("/")[3], ("management", "operations"))
            tag = (
                "知识库管理"
                if path.startswith("/v1/knowledge/management/")
                else "知识库运营"
            )
            self.assertTrue(all(op["tags"] == [tag] for op in methods.values()), path)
        self.assertEqual(
            set(schema["paths"]["/v1/knowledge/management/directory"]), {"get", "post"}
        )
        self.assertEqual(
            schema["paths"]["/v1/knowledge/operations/mappings/decisions"]["post"][
                "operationId"
            ],
            "decideMapping",
        )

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
            ("/v1/job-portraits/{job_id}", "get"),
            ("/v1/talent-portraits/{talent_id}", "get"),
            ("/v1/talent-portraits/{talent_id}/rebuild", "post"),
            ("/v1/talent-portraits/{talent_id}/supplements", "get"),
            ("/v1/talent-portraits/{talent_id}/supplements", "post"),
            ("/v1/job-portraits/{job_id}", "post"),
            ("/v1/job-portraits/{job_id}", "put"),
            ("/v1/job-portraits/{job_id}/conditions/{condition_id}", "delete"),
            ("/v1/files/uploads/{purpose}", "post"),
            ("/v1/files/originals/{purpose}/{record_id}", "get"),
            ("/v1/parsing/batches/{purpose}", "get"),
            ("/v1/parsing/batches/{purpose}/{batch_id}", "get"),
            ("/v1/parsing/records/{purpose}/{record_id}/history", "get"),
            ("/v1/parsing/records/{record_id}/retry", "post"),
            ("/v1/resumes/{resume_id}/profile", "put"),
            (
                "/v1/talents/resume-ownership/{resume_id}/identity-match-permission",
                "put",
            ),
            ("/v1/ready", "get"),
        ):
            self.assertIn(method, paths[path], path)
        self.assertNotIn(
            "/v1/talents/resume-ownership/{resume_id}/candidates/{talent_id}/reject",
            paths,
        )
        self.assertNotIn("post", paths["/v1/jobs"])
        self.assertNotIn("/v1/jobs/{job_id}/sources", paths)
        self.assertNotIn("/v1/jobs/{job_id}/sources/{source_id}/select", paths)
        self.assertNotIn("/v1/jobs/{job_id}/recruiting", paths)
        for path in (
            "/v1/jobs/{job_id}/publish",
            "/v1/jobs/{job_id}/portrait",
            "/v1/talents/{talent_id}/profile",
            "/v1/talent-portraits/{talent_id}/job-options",
            "/v1/talent-portraits/{talent_id}/job-comparison",
            "/v1/jobs/{job_id}/history",
            "/v1/job-portraits/{job_id}/conditions/{condition_id}/restore",
            "/v1/resumes/{resume_id}/review",
            "/v1/resumes/{resume_id}/confirm",
            "/v1/resumes/{resume_id}/retain-review",
            "/v1/resumes/{resume_id}/invalidate",
        ):
            self.assertNotIn(path, paths)
        self.assertFalse(
            any(
                path.startswith(("/v1/parsing/resumes/", "/v1/parsing/jobs/"))
                for path in paths
            )
        )
        for suffix, method in (
            ("/reparse-review", "get"),
            ("/reparse-review", "post"),
            ("/cancel", "post"),
        ):
            path = "/v1/parsing/records/{purpose}/{record_id}" + suffix
            parameters = paths[path][method]["parameters"]
            purpose = next(param for param in parameters if param["name"] == "purpose")
            self.assertEqual(set(purpose["schema"]["enum"]), {"resume", "job"})
        for suffix in ("source", "evidence"):
            path = (
                "/v1/parsing/records/{purpose}/{record_id}/attempts/{task_id}/" + suffix
            )
            purpose = next(
                param
                for param in paths[path]["get"]["parameters"]
                if param["name"] == "purpose"
            )
            self.assertEqual(set(purpose["schema"]["enum"]), {"resume", "job"})
        for path in (
            "/v1/parsing/jobs/{job_id}/sources/{source_id}/retry",
            "/v1/jobs/batches",
            "/v1/resumes/batches",
            "/v1/resumes/{resume_id}/original",
        ):
            self.assertNotIn(path, paths)
