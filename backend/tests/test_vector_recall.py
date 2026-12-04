import json
import unittest
from hashlib import sha256

import httpx
from app.core.config import Settings
from app.services.talent.vector_recall import (
    VectorProjectionError,
    sync_vector,
    vector_candidates,
)


def settings():
    return Settings(
        _env_file=None,
        recommendation_vector_enabled=True,
        recommendation_es_index="test-occupations-v1",
        dashscope_api_key="test-model-key",
        dashscope_http_base_url="https://embedding.example.invalid/api/v1",
        dashscope_embedding_dimension=3,
        dashvector_endpoint="vectors.example.invalid",
        dashvector_api_key="test-vector-key",
        dashvector_collection="occupations-test",
    )


def document(signals):
    return {
        "active": True,
        "talent_id": 9007199254741101,
        "profile_version": 9,
        "generation": 41,
        "resume_id": 100,
        "resume_revision": 4,
        "signals": signals,
    }


def signal(scope, category="skill", label="SQL", **values):
    return {
        "scope": scope,
        "concept": f"{category}:test-code",
        "relation": "practiced_skill" if category == "skill" else "",
        "label": label,
    } | values


def embeddings(request, embedding_calls):
    payload = json.loads(request.content)
    embedding_calls.append(payload)
    return httpx.Response(
        200,
        json={
            "output": {
                "embeddings": [
                    {"text_index": index, "embedding": [index, 0.2, 0.4]}
                    for index in reversed(range(len(payload["input"]["texts"])))
                ]
            }
        },
    )


class VectorRecallTests(unittest.TestCase):
    def test_sync_bounds_slots_and_refreshes_safe_same_episode_labels_only(self):
        cfg = settings()
        calls, embedding_calls = [], []

        def provider(request):
            if request.url.host.startswith("embedding"):
                return embeddings(request, embedding_calls)
            self.assertEqual(
                request.headers["dashvector-auth-token"], "test-vector-key"
            )
            self.assertNotIn("authorization", request.headers)
            body = json.loads(request.content)
            calls.append((request.method, request.url.path, body))
            return httpx.Response(200, json={"code": 0})

        transport = httpx.MockTransport(provider)
        first = "100/resume_work_experience/12"
        rows = [
            signal(first, label="SQL"),
            signal(first, "position", "数据分析员", relation="owned_role"),
            signal(first, label="联系方式：13912345678"),
            signal("talent", "ethnicity", "不访问此字段"),
            *[
                signal(f"100/resume_project_experience/{index}", label=f"方法{index}")
                for index in range(10)
            ],
        ]
        sync_vector(cfg, document(rows), transport=transport)
        method, path, body = calls[0]
        self.assertEqual(
            (method, path), ("POST", "/v1/collections/occupations-test/docs/upsert")
        )
        docs = body["docs"]
        self.assertEqual(len(docs), 8)
        self.assertEqual(len({part["id"] for part in docs}), 8)
        self.assertTrue(all(len(part["id"]) == 64 for part in docs))
        self.assertEqual(docs[0]["fields"]["scopeKey"], first)
        self.assertEqual(docs[0]["fields"]["talentId"], "9007199254741101")
        self.assertEqual(docs[0]["fields"]["generationKey"], "41")
        self.assertEqual(docs[0]["fields"]["sourceResumeId"], "100")
        self.assertEqual(docs[0]["vector"], [0, 0.2, 0.4])
        self.assertNotIn("SQL", json.dumps(body))
        parts = embedding_calls[0]["input"]["texts"]
        self.assertEqual(parts[0], "本人实践：SQL；本人职责：数据分析员")
        self.assertFalse(any("13912345678" in part for part in parts))
        self.assertEqual(embedding_calls[0]["parameters"]["text_type"], "document")

        sync_vector(cfg, document(rows[:1]) | {"generation": 42}, transport=transport)
        self.assertEqual(calls[1][2]["docs"][0]["id"], docs[0]["id"])
        self.assertEqual(calls[1][2]["docs"][0]["fields"]["generationKey"], "42")
        self.assertEqual(
            calls[2],
            (
                "DELETE",
                "/v1/collections/occupations-test/docs",
                {"ids": [part["id"] for part in docs[1:]]},
            ),
        )
        sync_vector(
            cfg,
            {"active": False, "talent_id": document([])["talent_id"]},
            transport=transport,
        )
        self.assertEqual(calls[3][2]["ids"], [part["id"] for part in docs])
        self.assertEqual(calls[3][0], "DELETE")
        self.assertEqual(len(embedding_calls), 2)

    def test_query_checks_scope_and_generation_and_survives_one_unavailable_lane(self):
        cfg = settings()
        embedding_calls, query_calls = [], []
        embedding_key = sha256(
            f"{cfg.dashscope_embedding_model}:{cfg.dashscope_embedding_dimension}".encode()
        ).hexdigest()[:24]
        owner = 9007199254741101

        def hit(generation, **values):
            return {
                "score": 0.5,
                "fields": {
                    "namespace": cfg.recommendation_es_index,
                    "embeddingKey": embedding_key,
                    "talentId": str(owner),
                    "profileVersion": "9",
                    "generationKey": str(generation),
                    "scopeKey": "100/resume_work_experience/18",
                    "resumeId": "100",
                    "resumeRevision": "4",
                    "sourceResumeId": "100",
                }
                | values,
            }

        def provider(request):
            if request.url.host.startswith("embedding"):
                return embeddings(request, embedding_calls)
            payload = json.loads(request.content)
            query_calls.append(payload)
            self.assertEqual(request.url.path, "/v1/collections/occupations-test/query")
            self.assertIn("test-occupations-v1", payload["filter"])
            self.assertIn(embedding_key, payload["filter"])
            self.assertEqual(payload["topk"], 20)
            if payload["vector"][0] == 2:
                return httpx.Response(503)
            output = (
                [hit(39), hit(41, namespace="wrong"), hit(41, scopeKey="untrusted")]
                if payload["vector"][0] == 0
                else [
                    hit(
                        41,
                        scopeKey="200/resume_project_experience/17",
                        sourceResumeId="200",
                    )
                ]
            )
            return httpx.Response(200, json={"code": 0, "output": output})

        (result,) = vector_candidates(
            cfg,
            ["数据治理", "任职行业", "分析师", "联系方式：13912345678", "数据治理"],
            limit=20,
            transport=httpx.MockTransport(provider),
        )
        self.assertEqual(result["talent_id"], owner)
        self.assertEqual(result["generation"], 41)
        self.assertEqual(result["profile_version"], 9)
        self.assertEqual(result["source_resume_id"], 200)
        self.assertEqual(result["resume_revision"], 4)
        self.assertEqual(
            embedding_calls[0]["input"]["texts"], ["数据治理", "任职行业", "分析师"]
        )
        self.assertEqual(embedding_calls[0]["parameters"]["text_type"], "query")
        self.assertEqual(len(query_calls), 3)

    def test_provider_failure_is_retryable_for_projection_and_empty_for_recall(self):
        cfg = settings()

        def provider(request):
            if request.url.host.startswith("embedding"):
                return httpx.Response(
                    200, json={"output": {"embeddings": [{"embedding": [1.0]}]}}
                )
            self.fail("向量维度错误时不应访问向量库")

        transport = httpx.MockTransport(provider)
        row = signal("100/resume_work_experience/12")
        with self.assertRaises(VectorProjectionError):
            sync_vector(cfg, document([row]), transport=transport)
        self.assertEqual(vector_candidates(cfg, ["数据治理"], transport=transport), [])

    def test_disabled_vector_lane_does_not_call_services(self):
        cfg = settings().model_copy(update={"recommendation_vector_enabled": False})
        transport = httpx.MockTransport(lambda _: self.fail("未开启的通道不应访问服务"))
        sync_vector(cfg, document([]), transport=transport)
        self.assertEqual(vector_candidates(cfg, ["数据治理"], transport=transport), [])
