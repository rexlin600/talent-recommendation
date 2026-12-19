"""The live desk neither reads history nor opens receipts for pending portraits."""

import unittest
from unittest.mock import Mock, patch

from fastapi.testclient import TestClient

from app.apps.web.api.recommendation.dependencies import workspace
from app.apps.web.main import create_app
from app.schemas.recommendation.selection import (
    PageRequest,
    RecommendationPageRequest,
    RecommendationSelectionRequest,
)
from app.schemas.recommendation.workspace import LiveRecommendationPage
from app.services.recommendation import service


class RecommendationSelectionTests(unittest.TestCase):
    base = "/v1/recommendations"
    job = 9007199254740993123

    def setUp(self):
        self.store = Mock(fact_engine=None)
        self.store.settings.recommendation_vector_enabled = False
        self.project = {
            "id": str(self.job),
            "company": None,
            "title": "演示",
            "planned_headcount": 1,
            "open_headcount": 1,
            "status": 2,
            "latest_window_id": None,
            "ready": True,
        }
        self.doc = {
            "job_id": self.job,
            "status": 2,
            "project": self.project,
            "ready": True,
        }
        self.store.get.return_value = self.doc
        self.live = self.enterContext(patch.object(service.es_live, "live_page"))
        self.latest = self.enterContext(
            patch.object(service.es_windows, "latest_windows")
        )
        app = create_app(service=Mock())
        app.dependency_overrides[workspace] = lambda: service.RecommendationWorkspace(
            self.store
        )
        self.client = self.enterContext(TestClient(app))

    def select(self):
        return self.client.post(
            f"{self.base}/jobs/{self.job}/select", json={"pageNo": 2, "pageSize": 20}
        )

    def test_default_page_size_is_scoped_to_candidates(self):
        self.assertEqual(PageRequest().page_size, 20)
        for model in (RecommendationSelectionRequest, RecommendationPageRequest):
            self.assertEqual(model().page_size, 10)
            self.assertEqual(model(pageSize=20).page_size, 20)
            for size in (0, 101):
                with self.assertRaises(ValueError):
                    model(pageSize=size)

    def test_manual_sync_targets_existing_job_index_only_and_reports_failure(self):
        from app.services.search import es_sync

        path = self.base + "/desk-projects/refresh"
        settings = self.client.app.state.recommendation_settings
        settings.elasticsearch_url = "http://127.0.0.1:9200"
        with (
            patch.object(service, "database_engine") as engine,
            patch.object(
                es_sync,
                "sync",
                return_value={
                    "es_jobs": 1,
                    "es_withdrawn": 2,
                    "es_deferred": 0,
                },
            ) as sync,
        ):
            response = self.client.post(path)
            self.assertEqual(response.status_code, 200)
            self.assertEqual(
                response.json()["data"], {"updated": 1, "removed": 2, "deferred": 0}
            )
            sync.assert_called_once_with(
                engine.return_value, settings, domain="job", allow_bootstrap=False
            )
            sync.side_effect = es_sync.PublicationBusy("job")
            self.assertEqual(self.client.post(path).status_code, 409)
            sync.side_effect = RuntimeError("private implementation detail")
            failed = self.client.post(path)
            self.assertEqual(failed.status_code, 503)
            self.assertNotIn("private implementation detail", failed.text)
            self.live.assert_not_called()

    def test_same_job_document_supplies_both_sides_of_one_selection(self):
        self.live.return_value = LiveRecommendationPage(
            id="9",
            job_id=str(self.job),
            title="演示",
            items=[],
            size=500,
            has_more=False,
            total=0,
            page_no=1,
            page_size=20,
        )
        response = self.select()
        self.assertEqual(response.status_code, 200, response.text)
        self.assertEqual(response.headers["Cache-Control"], "no-store")
        selected = response.json()["data"]
        self.assertEqual(selected["project"]["id"], str(self.job))
        self.assertEqual(selected["page"]["jobId"], str(self.job))
        self.assertEqual(selected["page"]["pageNo"], 1)
        self.store.get.assert_called_once_with(self.store.jobs, str(self.job))
        self.live.assert_called_once()
        self.assertIs(self.live.call_args.kwargs["job_doc"], self.doc)
        self.assertEqual(self.live.call_args.args[2].page_no, 2)
        self.latest.assert_not_called()

    def test_refresh_waits_for_the_saved_portrait_without_scoring_the_old_version(self):
        url = f"{self.base}/jobs/{self.job}/select"
        body = {"expectedPortraitToken": "b" * 32, "pageNo": 2, "pageSize": 20}
        self.doc["portrait_token"] = "a" * 32
        waiting = self.client.post(url, json=body).json()["data"]
        self.assertTrue(waiting["syncPending"])
        self.assertIsNone(waiting["page"])
        self.live.assert_not_called()
        self.doc["portrait_token"] = body["expectedPortraitToken"]
        self.live.return_value = LiveRecommendationPage(
            id="9",
            job_id=str(self.job),
            title="演示",
            items=[],
            size=500,
            has_more=False,
            total=0,
            page_no=1,
            page_size=20,
        )
        fresh = self.client.post(url, json=body).json()["data"]
        self.assertFalse(fresh["syncPending"])
        self.assertEqual(fresh["portraitToken"], body["expectedPortraitToken"])
        self.assertEqual(fresh["page"]["id"], "9")
        self.live.assert_called_once()
        self.latest.assert_not_called()

    def test_pending_inactive_and_inconsistent_jobs_do_not_open_a_receipt(self):
        self.doc["ready"] = False
        self.project["ready"] = False
        response = self.select()
        self.assertEqual(response.status_code, 200)
        self.assertIsNone(response.json()["data"]["page"])
        self.project["ready"] = True
        self.assertEqual(self.select().status_code, 409)
        self.doc["status"] = 3
        self.assertEqual(self.select().status_code, 404)
        self.live.assert_not_called()
        self.latest.assert_not_called()

    def test_desk_list_skips_history_and_legacy_api_is_not_registered(self):
        with patch.object(
            service.es_jobs, "list_projects", return_value=([self.project], 1)
        ):
            self.latest.return_value = {self.job: 55}
            desk = self.client.get(self.base + "/desk-projects?search=演示")
            self.assertIsNone(desk.json()["data"]["list"][0]["latestWindowId"])
            self.latest.assert_not_called()
            old = self.client.get(self.base + "/projects")
            self.assertEqual(old.status_code, 404)
            self.latest.assert_not_called()
