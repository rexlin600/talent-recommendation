from contextlib import nullcontext
from types import SimpleNamespace
from unittest import TestCase
from unittest.mock import Mock, patch

from redis.exceptions import ConnectionError

from app.exception.errors import BusinessError
from app.schemas.recommendation.parallel import DecisionEvidence
from app.schemas.recommendation.selection import RecommendationSelectionRequest
from app.services.recommendation import es_windows, parallel_pages, run_cache


class RecommendationSidebarTest(TestCase):
    def settings(self):
        return SimpleNamespace(
            resume_actor="test",
            talent_fact_review_actors="",
            recommendation_es_prefix="sidebar-test",
            milvus_database="unit",
            milvus_job_collection="job",
            milvus_talent_collection="talent",
        )

    def test_one_short_redis_read_preserves_zero_partial_unknown_and_version(self):
        def doc(i, *, ready=True):
            return {
                "project": {"id": str(i), "ready": ready},
                "portrait_token": "current",
                "policy_version": 4,
                "lexicon_version": 6,
            }

        scopes = [doc(1), doc(2), doc(3), doc(4, ready=False), doc(5)]
        topics = [
            {
                "version": ["current", 4, 6],
                "count": 0,
                "partial": False,
                "at": "2026-12-17T12:00:00+08:00",
            },
            {"version": ["current", 4, 6], "count": 12, "partial": True},
            {"version": ["older", 4, 6], "count": 45},
        ]
        redis = Mock()
        redis.mget.return_value = [*[run_cache._encode(d) for d in topics], None]
        settings = self.settings()
        with patch.object(
            run_cache, "create_redis", return_value=nullcontext(redis)
        ) as connect:
            rows = run_cache.project_rows_with_counts(settings, scopes)
        connect.assert_called_once_with(settings, timeout=0.15)
        redis.mget.assert_called_once()
        self.assertEqual(len(redis.mget.call_args.args[0]), 4)
        self.assertEqual(rows[0]["recommended_count"], 0)
        self.assertEqual(rows[1]["recommended_count"], 12)
        self.assertTrue(rows[1]["recommendation_count_partial"])
        for row in rows[2:]:
            self.assertNotIn("recommended_count", row)

        with patch.object(run_cache, "create_redis", side_effect=ConnectionError):
            self.assertEqual(
                run_cache.project_rows_with_counts(settings, scopes),
                [x["project"] for x in scopes],
            )

    def test_running_poll_skips_roster_but_finished_poll_revalidates(self):
        store = SimpleNamespace(settings=self.settings())
        doc = {
            "ready": True,
            "job_id": 42,
            "policy_state": "active",
            "policy_version": 1,
        }
        project = {
            "id": "42",
            "title": "测试岗位",
            "ready": True,
            "status": 2,
            "company": None,
            "planned_headcount": None,
            "open_headcount": None,
            "latest_window_id": None,
        }
        run_id = "a" * 32
        cache = Mock()
        cache.current_id.return_value = run_id
        batch = {
            "run_id": run_id,
            "started_at": "2026-12-17T12:00:00+08:00",
            "status": "running",
            "completed": 0,
            "total": 0,
            "stage": "等待计算",
        }
        cache.status.return_value = {"signature": "original", "progress": batch}
        request = RecommendationSelectionRequest(mode="poll", runId=run_id)
        with (
            patch.object(parallel_pages, "require_rollout"),
            patch.object(parallel_pages, "valid_plan", return_value=True),
            patch.object(run_cache, "connect", return_value=nullcontext(cache)),
            patch.object(
                parallel_pages, "_dependencies", return_value={"signature": "changed"}
            ) as deps,
        ):
            running = parallel_pages.select(store, doc, project, request)
            self.assertEqual(running.calculation.status, "running")
            self.assertIsNone(running.page)
            deps.assert_not_called()
            cache.batch.assert_not_called()
            batch["status"] = "completed"
            finished = parallel_pages.select(store, doc, project, request)
            deps.assert_called_once_with(store, doc)
            self.assertEqual(finished.calculation.status, "invalid")
            self.assertIsNone(finished.page)
            cache.batch.assert_not_called()

    def test_joined_evidence_withdrawal_and_stale_passages_fail_closed(self):
        proof = DecisionEvidence(
            passage_id="p1",
            scope_key="s1",
            revision=7,
            section="work",
            source_ref="work/1/responsibilities",
        )
        card = SimpleNamespace(
            score_breakdown=SimpleNamespace(evidence_refs=[proof], items=[])
        )
        person = {
            "source_key": "rev",
            "evidence_passages": [
                {
                    "passage_id": "p1",
                    "scope_key": "s1",
                    "revision": 7,
                    "section": "work",
                    "source_ref": "work/1/responsibilities",
                    "text": "合成证据",
                },
            ],
        }
        es_windows._validated_excerpts(card, person, "rev")
        self.assertEqual(proof.excerpt, "合成证据")
        proof.clause_start, proof.clause_end = 2, 4
        es_windows._validated_excerpts(card, person, "rev")
        self.assertEqual(proof.excerpt, "证据")
        for key, value in (
            ("source_ref", "work/1/achievements"),
            ("section", "project"),
            ("scope_key", "s2"),
            ("clause_start", 4),
            ("clause_end", 5),
            ("clause_end", None),
        ):
            old = getattr(proof, key)
            setattr(proof, key, value)
            with self.subTest(field=key), self.assertRaises(BusinessError):
                es_windows._validated_excerpts(card, person, "rev")
            setattr(proof, key, old)
        with self.assertRaises(BusinessError):
            es_windows._validated_excerpts(card, person, "wrong")
        person["evidence_passages"][0]["revision"] = 9
        with self.assertRaises(BusinessError):
            es_windows._validated_excerpts(card, person, "rev")
