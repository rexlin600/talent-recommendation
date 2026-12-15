"""Read-your-write coverage on disposable, auto-refresh-disabled ES indices."""

import os
import unittest
from types import SimpleNamespace
from unittest.mock import Mock, patch

from elasticsearch.helpers import bulk

from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.schemas.recommendation.workspace import (
    LiveRecommendationPage,
    RecommendationHistorySearch,
)
from app.services.recommendation import es_windows as windows
from app.services.recommendation.es_store import RecommendationStore
from app.services.recommendation.es_timing import measure
from tests.test_recommendation_es_windows import (
    _candidate,
    _DisposableIndices,
    _fit,
    _job,
    _talent,
)


class ReceiptBarrierTests(unittest.TestCase):
    def test_exclusions_page_exact_ids_without_loading_receipts(self):
        client = Mock()
        store = SimpleNamespace(client=client, feedback="units")
        first = 9007199254740993
        client.search.side_effect = [
            {"hits": {"hits": [{"sort": [first + i]} for i in range(1000)]}},
            {"hits": {"hits": [{"sort": [first + 1000]}]}},
        ]
        self.assertEqual(
            windows.excluded_ids(store, 91), set(range(first, first + 1001))
        )
        self.assertEqual(client.search.call_args.kwargs["search_after"], [first + 999])
        self.assertFalse(client.search.call_args.kwargs["source"])
        self.assertFalse(client.search.call_args.kwargs["track_total_hits"])

    def test_refresh_failure_is_never_reported_as_empty_history(self):
        client = Mock()
        client.indices.refresh.return_value = {"_shards": {"failed": 1}}
        store = SimpleNamespace(client=client, windows="units")
        with self.assertRaises(BusinessError) as failed:
            windows.list_history(store, RecommendationHistorySearch())
        self.assertEqual(failed.exception.code, ErrorCode.DEPENDENCY_UNAVAILABLE)
        client.search.assert_not_called()


@unittest.skipUnless(
    os.environ.get("RECOMMENDATION_ES_TEST") == "1", "Needs local Elasticsearch"
)
class ReceiptVisibilityTests(_DisposableIndices, unittest.TestCase):
    def setUp(self):
        super().setUp()
        store = self.store
        es = store.client
        es.indices.put_settings(
            index=store.windows, settings={"refresh_interval": "-1"}
        )
        es.indices.put_mapping(
            index=store.talents, properties={"proof_key": {"type": "keyword"}}
        )
        self.job = _job(19)
        es.index(index=store.jobs, id="0:19", document=self.job)
        es.index(
            index=store.talents,
            id="0:7",
            document=_talent(7) | {"proof_key": "current"},
        )

    def live(self, proof="current"):
        seat = _candidate(7)
        seat.display_name = None
        return windows.save_window(
            self.store,
            self.job,
            LiveRecommendationPage(
                id="1",
                job_id="19",
                title=self.job["title"],
                items=[seat],
                scan_complete=True,
                has_more=False,
                total=1,
                size=500,
                page_no=1,
                page_size=20,
            ),
            proof_keys={7: proof},
        )

    def test_empty_page_validates_job_and_preserves_readable_history(self):
        store = self.store

        def empty():
            return windows.save_window(
                store,
                self.job,
                LiveRecommendationPage(
                    id="1",
                    job_id="19",
                    title=self.job["title"],
                    items=[],
                    scan_complete=True,
                    has_more=False,
                    total=0,
                    size=500,
                    page_no=1,
                    page_size=20,
                ),
                proof_keys={},
            )

        with patch.object(store.client, "get", wraps=store.client.get) as get:
            page = empty()
            get.assert_called_once()
        self.assertEqual(windows.read_window(store, page.id, historical=True).items, [])
        store.client.index(
            index=store.jobs, id="0:19", document=self.job | {"ready": False}
        )
        with self.assertRaises(BusinessError):
            empty()

    def test_witness_on_page_is_checked_without_reading_same_owner_twice(self):
        store = self.store
        current = store.client.get(index=store.talents, id="0:7")
        marker = tuple(
            current[k] for k in ("_index", "_id", "_seq_no", "_primary_term")
        )
        window = store.get(store.windows, self.live().id)
        with patch.object(store.client, "mget", wraps=store.client.mget) as read:
            windows._validate_page(
                store, self.job, window, {7: "current"}, witness=marker
            )
        self.assertEqual(
            sum(d["_index"] == store.talents for d in read.call_args.kwargs["docs"]), 1
        )
        with self.assertRaises(BusinessError):
            windows._validate_page(
                store,
                self.job,
                window,
                {7: "current"},
                witness=(*marker[:2], -1, marker[3]),
            )

    def test_one_real_time_mget_and_feedback_before_any_refresh(self):
        store = self.store
        es = store.client
        with (
            patch.object(es, "create", wraps=es.create) as write,
            patch.object(es, "mget", wraps=es.mget) as display,
            measure() as timings,
        ):
            page = self.live()
        self.assertEqual(display.call_count, 1)
        self.assertFalse(write.call_args.kwargs["refresh"])
        self.assertIn("window_validate", timings.result())
        self.assertIn("window_write", timings.result())
        self.assertEqual(page.items[0].display_name, "仅当前资料可见")
        self.assertNotIn("仅当前资料可见", str(store.get(store.windows, page.id)))
        other = RecommendationStore(es, store.settings)
        body = _fit()
        first = windows.record_feedback(other, page.id, 7, body, "test")
        self.assertEqual(
            windows.record_feedback(store, page.id, 7, body, "test"), first
        )
        self.assertEqual(windows.excluded_ids(store, 19), {7})
        with self.assertRaises(BusinessError):
            self.live()
        archive = windows.read_window(other, page.id, historical=True)
        self.assertIsNone(archive.items[0].display_name)
        self.assertIsNone(archive.items[0].profile_summary)
        self.assertEqual(archive.items[0].feedback[0], first)
        self.assertEqual(windows.latest_windows(other, [19]), {19: int(page.id)})

    def test_immediate_history_without_prior_latest_or_automatic_refresh(self):
        store = self.store
        with self.assertRaises(BusinessError) as changed:
            self.live("stale")
        self.assertEqual(changed.exception.code, ErrorCode.VERSION_CONFLICT)
        first, second = self.live(), self.live()
        other = RecommendationStore(store.client, store.settings)
        rows, total = windows.list_history(other, RecommendationHistorySearch())
        self.assertEqual(total, 2)
        self.assertEqual([row["id"] for row in rows], [second.id, first.id])
        with (
            patch.object(store.client, "create", side_effect=RuntimeError("failed")),
            self.assertRaises(RuntimeError),
        ):
            self.live()
        self.assertEqual(
            windows.list_history(other, RecommendationHistorySearch())[1], 2
        )

    def test_history_pages_distinct_owners_without_reading_unrelated_jobs(self):
        store = self.store
        es = store.client

        def receipts():
            # One more than the aggregate page size, plus two invalid owners.
            for owner in range(1001, 2004):
                if owner != 2003:
                    yield {
                        "_index": store.jobs,
                        "_id": f"0:{owner}",
                        "_source": _job(owner)
                        | {
                            "tenant_id": int(owner == 1001),
                            "company": "A\\B" if owner == 2002 else "机构",
                        },
                    }
                yield {
                    "_index": store.windows,
                    "_id": str(owner),
                    "_source": {
                        "id": owner,
                        "job_id": owner,
                        "tenant_id": 0,
                        "title": "原岗位",
                        "created_at": store.now.isoformat(),
                    },
                }

        bulk(es, receipts())
        search = RecommendationHistorySearch(pageNo=51, pageSize=20)
        with (
            patch.object(es, "search", wraps=es.search) as queries,
            patch.object(es, "mget", wraps=es.mget) as doc_reads,
        ):
            rows, total = windows.list_history(store, search)
        self.assertEqual(total, 1001)
        self.assertEqual([row["job_id"] for row in rows], ["1002"])
        self.assertTrue(
            all(q.kwargs["index"] == store.windows for q in queries.call_args_list)
        )
        self.assertTrue(
            all("19" not in r.kwargs["ids"] for r in doc_reads.call_args_list)
        )
        rows, total = windows.list_history(
            store, RecommendationHistorySearch(search="a\\b")
        )
        self.assertEqual(total, 1)
        self.assertEqual(rows[0]["job_id"], "2002")
        self.assertEqual(
            windows.list_history(store, RecommendationHistorySearch(jobId="1001")),
            ([], 0),
        )
