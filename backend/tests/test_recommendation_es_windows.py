"""Exercise the receipt mappings and visibility contract on disposable, local ES indices."""

import os
import unittest
from concurrent.futures import ThreadPoolExecutor
from datetime import timedelta
from types import SimpleNamespace
from unittest.mock import Mock, patch
from urllib.parse import urlsplit
from uuid import uuid4

from elasticsearch.helpers import bulk

from app.core.config import Settings
from app.core.search.connection import create_elasticsearch
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.schemas.recommendation.workspace import (
    LiveRecommendationPage,
    RecommendationCandidate,
    RecommendationFeedbackInput,
    RecommendationHistorySearch,
    RecommendationWindow,
)
from app.services.job.search.documents import JOB_MAPPING
from app.services.recommendation import es_windows as windows
from app.services.recommendation.es_history import _merge
from app.services.recommendation.es_store import RecommendationStore
from app.services.talent.search.documents import TALENT_MAPPING


def _candidate(owner):
    return RecommendationCandidate(
        talent_id=str(owner),
        display_name="仅当前资料可见",
        profile_version=7,
        position=owner,
        match_id="1",
        score=80,
        reason="命中职业经历",
        requirements=[
            {
                "requirementId": "16",
                "requirement": "销售经验",
                "required": False,
                "state": "unknown",
                "observation": "缺证",
            }
        ],
    )


def _job(job_id):
    return {
        "job_id": job_id,
        "title": "销售*岗",
        "company": "职场公司",
        "status": 2,
        "ready": True,
        "facts_token": 17,
        "portrait_token": "p17",
        "facet_version": 1,
        "lexicon_version": 5,
    }


def _talent(owner):
    return {
        "talent_id": owner,
        "profile_version": 7,
        "active": True,
        "basics": None,
        "card": {"display_name": "仅当前资料可见", "profile_summary": {}},
    }


def _fit(verdict=1):
    return RecommendationFeedbackInput(
        kind="fit", request_key=uuid4(), verdict=verdict, reason="操作说明"
    )


class ReceiptUnits(unittest.TestCase):
    def test_stored_seat_excludes_identity_and_embedded_feedback(self):
        seat = windows._snapshot_item(_candidate(67))
        self.assertTrue(
            {"display_name", "profile_summary", "feedback"}.isdisjoint(seat)
        )
        self.assertEqual(seat["requirements"][0]["requirement_id"], "16")

    def test_missing_document_and_partial_failures_are_distinct(self):
        store = SimpleNamespace(client=Mock())
        store.client.mget.return_value = {"docs": [{"found": False}]}
        self.assertEqual(windows._mget(store, "test", [7]), {})
        store.client.mget.return_value = {"docs": [{"error": {}}]}
        with self.assertRaises(BusinessError):
            windows._mget(store, "test", [7])

    def test_rejected_stale_expired_and_withdrawn_cards(self):
        from datetime import date

        today = date(2026, 12, 12)
        item = windows._snapshot_item(_candidate(3))
        doc = _talent(3)
        self.assertTrue(
            windows._is_current(
                doc | {"retention_until": today.isoformat()}, item, today
            )
        )
        for edits in (
            {"active": False},
            {"profile_version": 8},
            {"retention_until": "2026-12-11"},
            {"next_recheck_on": today.isoformat()},
        ):
            self.assertFalse(windows._is_current(doc | edits, item, today))


class _DisposableIndices:
    def setUp(self):
        config = Settings(recommendation_es_prefix="test_rec_" + uuid4().hex)
        self.assertIn(
            urlsplit(config.elasticsearch_url).hostname,
            {"127.0.0.1", "localhost", "::1"},
        )
        es = self.enterContext(create_elasticsearch(config))
        store = self.store = RecommendationStore(es, config)
        for name, mapping in [
            (store.windows, windows.WINDOW_MAPPING),
            (store.feedback, windows.FEEDBACK_MAPPING),
            (store.jobs, JOB_MAPPING),
            (store.talents, TALENT_MAPPING),
        ]:
            via_alias = name in {store.jobs, store.talents}
            physical = name + "_generation" if via_alias else name
            es.indices.create(
                index=physical,
                mappings=mapping,
                settings={"number_of_replicas": 0},
                aliases={name: {"is_write_index": True}} if via_alias else None,
            )
            self.addCleanup(es.indices.delete, index=physical)


@unittest.skipUnless(
    os.environ.get("RECOMMENDATION_ES_TEST") == "1", "Needs local Elasticsearch"
)
class ReceiptElasticsearchTests(_DisposableIndices, unittest.TestCase):
    def setUp(self):
        super().setUp()
        store = self.store
        es = store.client
        self.job_id = 9007199254740993
        self.job = _job(self.job_id)
        self.put_job(self.job)
        bulk(
            es,
            (
                {
                    "_index": store.talents,
                    "_id": f"{owner}",
                    "_source": _talent(owner),
                }
                for owner in range(1, 502)
            ),
            refresh=True,
        )

    def put_job(self, job):
        self.store.client.index(
            index=self.store.jobs,
            id=str(job["job_id"]),
            document=job,
            refresh=True,
        )

    def live(self, owner=1):
        result = LiveRecommendationPage(
            id="1",
            job_id=str(self.job_id),
            title=self.job["title"],
            items=[_candidate(owner)],
            scan_complete=True,
            has_more=False,
            size=500,
            total=1,
            page_no=1,
            page_size=20,
        )
        return windows.save_window(self.store, self.job, result)

    def test_concurrent_fit_receipts_exclusion_and_revision(self):
        store = self.store
        first = self.live()
        self.assertNotIn("仅当前资料可见", str(store.get(store.windows, first.id)))
        body = _fit()

        def send(_):
            return windows.record_feedback(store, first.id, 1, body, "test")

        with ThreadPoolExecutor(max_workers=4) as pool:
            ids = {entry.id for entry in pool.map(send, range(4))}
        self.assertEqual(len(ids), 1)
        self.assertEqual(windows.excluded_ids(store, self.job_id), {1})
        self.assertEqual(windows.excluded_ids(store, self.job_id + 1), set())
        with self.assertRaises(BusinessError) as conflict:
            windows.record_feedback(
                store, first.id, 1, body.model_copy(update={"reason": "另一条"}), "test"
            )
        self.assertEqual(conflict.exception.code, ErrorCode.VERSION_CONFLICT)
        follow = RecommendationFeedbackInput(
            kind="follow_up",
            request_key=uuid4(),
            requirement_id="16",
            reason="补充",
        )
        windows.record_feedback(store, first.id, 1, follow, "test")
        self.assertEqual(windows.excluded_ids(store, self.job_id), {1})
        windows.record_feedback(store, first.id, 1, _fit(3), "test")
        self.assertEqual(windows.excluded_ids(store, self.job_id), set())
        self.assertEqual(len(self.live().items[0].feedback), 3)
        with self.assertRaises(BusinessError) as missing:
            windows.record_feedback(
                store,
                first.id,
                1,
                follow.model_copy(
                    update={
                        "requirement_id": "77",
                        "request_key": uuid4(),
                    }
                ),
                "test",
            )
        self.assertEqual(missing.exception.code, ErrorCode.INVALID_REQUEST)
        self.job = self.job | {"portrait_token": "p2"}
        self.put_job(self.job)
        self.assertIn(send(0).id, ids)
        with self.assertRaises(BusinessError):
            windows.record_feedback(store, first.id, 1, _fit(), "test")
        self.assertEqual(self.live().items[0].feedback, [])
        store.client.index(
            index=store.talents, id="1", document=_talent(1) | {"active": False}
        )
        with self.assertRaises(BusinessError):
            send(0)

    def test_rechecks_visibility_and_editions_when_search_was_already_finished(self):
        store = self.store
        first = self.live()
        windows.record_feedback(store, first.id, 1, _fit(), "test")
        with self.assertRaises(BusinessError):
            self.live()
        store.client.index(
            index=store.talents, id="2", document=_talent(2) | {"profile_version": 8}
        )
        with self.assertRaises(BusinessError):
            self.live(2)
        self.put_job(self.job | {"lexicon_version": 6})
        with self.assertRaises(BusinessError):
            self.live(3)
        self.assertEqual(store.client.count(index=store.windows)["count"], 1)

    def test_old_links_follow_all_replacements_without_mixing_projects_or_history(self):
        store = self.store
        first = self.live()
        next_owner = iter(range(2, 11))

        def replacement(store, job_id, size):
            return self.live(next(next_owner))

        with patch(
            "app.services.recommendation.es_live.open_window", side_effect=replacement
        ):
            for version in range(8):
                self.job = self.job | {"portrait_token": f"new-{version}"}
                self.put_job(self.job)
                current = windows.read_window(store, first.id)
        self.assertEqual(current.items[0].talent_id, "9")
        original = windows.read_window(store, first.id, historical=True)
        self.assertEqual(original.items[0].talent_id, "1")
        self.assertEqual(windows.read_window(store, first.id).id, current.id)
        with self.assertRaises(BusinessError):
            windows.record_feedback(store, first.id, 1, _fit(), "test")
        store.client.update(
            index=store.windows,
            id=current.id,
            doc={"replacement_window_id": int(first.id)},
        )
        with self.assertRaises(BusinessError):
            windows.read_window(store, first.id)

    def test_history_enforces_visibility_scope_and_literal_search(self):
        store = self.store
        first = self.live()
        second = self.live()
        self.assertEqual(
            windows.latest_windows(store, [self.job_id]), {self.job_id: int(second.id)}
        )
        result = windows.read_window(store, first.id)
        self.assertEqual(result.items[0].display_name, "仅当前资料可见")
        self.put_job(self.job | {"status": 4, "title": "结束招聘", "ready": False})
        result = windows.read_window(store, first.id, historical=True)
        self.assertTrue(result.archived)
        self.assertIsNone(result.items[0].display_name)
        self.assertIsNone(result.items[0].profile_summary)
        with self.assertRaises(BusinessError):
            windows.read_window(store, first.id)
        for q, n in (("?", 0), ("*", 2), ("职场", 2), ("销售", 2)):
            params = RecommendationHistorySearch(search=q, pageNo=2, pageSize=1)
            rows, total = windows.list_history(store, params)
            self.assertEqual(total, n)
            if n:
                self.assertEqual(rows[0]["id"], first.id)
                self.assertFalse(rows[0]["recruiting"])
        store.client.delete(index=store.jobs, id=str(self.job_id), refresh=True)
        self.assertEqual(
            windows.list_history(store, RecommendationHistorySearch()), ([], 0)
        )
        with self.assertRaises(BusinessError):
            windows.read_window(store, first.id, historical=True)

    def test_501st_fills_500th_seat_and_unauthorized_reserve_cannot_receive_feedback(
        self,
    ):
        store = self.store
        window = RecommendationWindow(
            id="1",
            job_id=str(self.job_id),
            title=self.job["title"],
            items=[_candidate(i) for i in range(1, 501)],
            scan_complete=True,
            has_more=True,
            size=500,
        )
        windows.save_window(store, self.job, window, reserve=[_candidate(501)])
        with self.assertRaises(BusinessError):
            windows.record_feedback(store, window.id, 501, _fit(), "test")
        windows.record_feedback(store, window.id, 1, _fit(), "test")
        partial = windows.read_window(store, window.id)
        self.assertEqual(len(partial.items), 499)
        self.assertTrue(partial.can_refill)
        filled = windows.read_window(store, window.id, refill=True)
        self.assertEqual(len(filled.items), 500)
        self.assertEqual(
            (filled.items[-1].talent_id, filled.items[-1].position), ("501", 501)
        )
        self.assertEqual(filled.items[0].position, 2)
        windows.record_feedback(store, window.id, 2, _fit(), "test")
        self.assertEqual(
            len(windows.read_window(store, window.id, refill=True).items), 499
        )

    def test_migrating_an_earlier_decision_never_overwrites_newer_operator_input(self):
        store = self.store
        first = self.live()
        windows.record_feedback(store, first.id, 1, _fit(2), "test")
        key = windows._pair(self.job_id, 1)
        migrated = {
            "job_id": self.job_id,
            "talent_id": 1,
            "verdict": 1,
            "receipts": [{"request_key": "old", "window_id": 33, "match_id": "50"}],
            "reviewed_at": (store.now - timedelta(days=1)).isoformat(),
        }
        self.assertEqual(_merge(store, key, migrated), (1, 1))
        self.assertEqual(_merge(store, key, migrated), (0, 0))
        self.assertEqual(store.get(store.feedback, key)["verdict"], 2)


@unittest.skipUnless(
    os.environ.get("RECOMMENDATION_ES_TEST") == "1"
    and os.environ.get("RESUME_WORKFLOW_TEST_URL"),
    "Needs both local Elasticsearch and a migrated disposable workflow schema",
)
class MigratedRecommendationTests(_DisposableIndices, unittest.TestCase):
    def test_historical_receipt_migration_and_live_501_over_http_without_sql(self):
        from fastapi.testclient import TestClient

        from app.apps.web.main import create_app
        from app.services.job.search.documents import job_document
        from app.services.recommendation import es_jobs, es_live
        from app.services.recommendation import feedback as old_feedback
        from app.services.recommendation import windows as old_windows
        from app.services.talent.search.documents import talent_documents
        from tests.test_recommendation_windows import RecommendationWindowMySQLTests

        # Establish the old result using the real SQL fixture, not a mocked sidecar.
        legacy = RecommendationWindowMySQLTests()
        self.addCleanup(legacy.doCleanups)
        legacy.setUp()
        store = self.store
        job, other_job = legacy.job(), legacy.job()
        owner = legacy.applicant()
        actor = store.settings.resume_actor
        sql_window = old_windows.open_window(
            legacy.engine, legacy.settings, job, 5, actor
        )
        prior_body = _fit(3)
        old = old_feedback.record_feedback(
            legacy.engine,
            int(sql_window.id),
            owner,
            prior_body,
            actor,
        )
        with legacy.engine.connect() as conn:
            jobs = [job_document(conn, key, store.today) for key in (job, other_job)]
            doc = talent_documents(conn, [owner], store.today)[owner]
        # Equal evidence across synthetic people forces deterministic tie-breaking.
        bulk(
            store.client,
            [
                {
                    "_index": store.jobs,
                    "_id": str(job_doc["job_id"]),
                    "_source": job_doc,
                }
                for job_doc in jobs
            ]
            + [
                {
                    "_index": store.talents,
                    "_id": f"{t}",
                    "_source": doc | {"talent_id": t, "profile_id": t},
                }
                for t in range(owner, owner + 501)
            ],
            refresh=True,
        )
        self.assertGreaterEqual(
            windows.import_history(legacy.engine, store)["imported_feedback"], 1
        )
        self.assertFalse(any(windows.import_history(legacy.engine, store).values()))
        self.assertEqual(
            windows.record_feedback(store, sql_window.id, owner, prior_body, actor), old
        )
        config = store.settings.model_copy(
            update={
                "database_url": None,
                "recommendation_vector_enabled": False,
            }
        )
        base = "/v1/recommendations"
        with (
            patch("app.apps.web.main.Settings", return_value=config),
            patch(
                "sqlalchemy.engine.Engine.connect",
                side_effect=AssertionError("online SQL"),
            ),
            TestClient(create_app()) as client,
        ):

            def request(method, path, **kwargs):
                result = client.request(method, base + path, **kwargs)
                self.assertEqual(result.status_code, 200, result.text[:250])
                return result.json()["data"]

            def live(job_id, page_no=1):
                return request(
                    "POST",
                    f"/jobs/{job_id}/live",
                    json={"pageNo": page_no, "pageSize": 20},
                )

            def match(page):
                candidate = page["items"][0]["talentId"]
                request(
                    "POST",
                    f"/windows/{page['id']}/candidates/{candidate}/feedback",
                    json=_fit().model_dump(mode="json", by_alias=True),
                )

            # Archived endpoints are now internal. Exercise those reads against
            # the same ES publication as the desk and feedback HTTP requests.
            archive = windows.read_window(store, sql_window.id, historical=True)
            self.assertEqual(archive.items[0].feedback[0].id, old.id)
            self.assertIsNone(archive.items[0].display_name)
            self.assertTrue(request("GET", "/desk-projects")["total"])
            self.assertEqual(
                windows.latest_windows(store, [job])[job], int(sql_window.id)
            )
            self.assertTrue(es_jobs.list_jobs(store, ""))
            self.assertTrue(
                windows.list_history(
                    store, RecommendationHistorySearch(jobId=str(job))
                )[1]
            )
            original = live(job)
            self.assertEqual(
                (original["total"], original["funnel"]["qualifiedCount"]), (500, 501)
            )
            self.assertEqual(original["items"][0]["talentId"], str(owner))
            match(original)
            filled = live(job, 25)
            self.assertEqual(filled["total"], 500)
            self.assertEqual(filled["items"][-1]["talentId"], str(owner + 500))
            match(filled)
            self.assertEqual(live(job)["total"], 499)
            self.assertEqual(live(other_job)["items"][0]["talentId"], str(owner))
            replacement = es_live.open_window(store, job, 2)
            self.assertEqual(
                windows.read_window(store, replacement.id, refill=True).items,
                replacement.items,
            )
        self.assertFalse(any(windows.import_history(legacy.engine, store).values()))
        self.assertIn(owner, windows.excluded_ids(store, job))
