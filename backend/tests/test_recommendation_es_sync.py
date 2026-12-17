"""Exercise the real ES sync path with isolated aliases and synthetic source snapshots."""

import os
import unittest
from datetime import datetime
from unittest.mock import MagicMock, patch
from urllib.parse import urlsplit
from uuid import uuid4

from app.core.config import Settings
from app.core.search.connection import create_elasticsearch
from app.schemas.recommendation.workspace import RecommendationProjectSearch
from app.services.recommendation import es_jobs
from app.services.recommendation.es_store import RecommendationStore
from app.services.search import es_delta, es_sync


@unittest.skipUnless(
    os.environ.get("RECOMMENDATION_ES_TEST") == "1", "Needs local Elasticsearch"
)
class RecommendationProjectionTests(unittest.TestCase):
    def setUp(self):
        self.prefix = "test_rec_sync_" + uuid4().hex
        self.settings = Settings(
            recommendation_es_prefix=self.prefix,
            recommendation_vector_enabled=True,
            dashscope_embedding_dimension=4,
        )
        self.assertIn(
            urlsplit(self.settings.elasticsearch_url).hostname,
            {"127.0.0.1", "localhost", "::1"},
        )
        self.client = self.enterContext(create_elasticsearch(self.settings))
        self.store = RecommendationStore(self.client, self.settings)
        self.addCleanup(self._drop_test_indices)
        self.engine = MagicMock()
        self.engine.url.database = self.prefix
        self.engine.connect.return_value.__enter__.return_value.scalar.return_value = 1
        self.jobs, self.people = {71: 1, 72: 1}, {11: 1, 12: 1}
        self.enterContext(
            patch.object(es_sync, "database_now", return_value=datetime(2026, 12, 12))
        )
        self.enterContext(
            patch.object(es_delta, "source_keys", side_effect=self._editions)
        )
        self.enterContext(patch.object(es_sync, "job_document", side_effect=self._job))
        self.enterContext(
            patch.object(es_sync, "talent_documents", side_effect=self._talents)
        )

        def source_page(conn, kind, after, size, *, store=None):
            source = self.jobs if kind == "job" else self.people
            ids = set(source)
            if store:
                ids.update(es_sync._search_ids(store, kind, {"match_all": {}}, 100))
            return sorted(i for i in ids if i > after)[:size]

        self.enterContext(patch.object(es_sync, "source_page", side_effect=source_page))
        self.encode = self.enterContext(
            patch.object(es_sync.job_search, "project_many", side_effect=self._segments)
        )
        self.fetch = self.enterContext(
            patch.object(
                es_sync.talent_search, "project_many", side_effect=self._segments
            )
        )

    def _drop_test_indices(self):
        # Failed shadow builds and former alias targets are cleaned up as well.
        for name in self.client.indices.get(index=self.prefix + "_*"):
            self.assertTrue(name.startswith(self.prefix + "_"))
            self.client.indices.delete(index=name)

    def _editions(
        self,
        connection,
        today,
        settings,
        *,
        job_ids,
        talent_ids,
        live=None,
        observations=None,
    ):
        return (
            {i: f"job-{v}" for i, v in self.jobs.items() if i in job_ids},
            {i: f"talent-{v}" for i, v in self.people.items() if i in talent_ids},
        )

    def _job(self, connection, owner, today, *, compile_plan=True):
        return {
            "job_id": owner,
            "ready": False,
            "status": 2,
            "facts_token": self.jobs[owner],
            "portrait_token": str(self.jobs[owner]),
            "title": "测试岗位",
        }

    def _talents(self, connection, owners, today):
        return {
            i: {
                "talent_id": i,
                "active": False,
                "generation": self.people[i],
                "profile_version": self.people[i],
                "birth_year": 1996,
                "birth_month": 2,
                "facts": {"evidence": f"edition-{self.people[i]}"},
            }
            for i in owners
        }

    @staticmethod
    def _segments(conn, docs, *, publish_facts=True):
        return {
            i: (
                {"duties": [{"text": "测试职责"}], "input_state": "insufficient"}
                if "job_id" in d
                else {
                    "experiences": [
                        {"scope_id": f"scope/{i}", "input_state": "insufficient"}
                    ]
                }
            )
            for i, d in docs.items()
        }

    def targets(self):
        names = (
            self.store.jobs,
            self.store.talents,
        )
        return [
            tuple(self.client.indices.get_alias(name=name).keys()) for name in names
        ]

    def rebuild(self):
        return es_sync.sync(self.engine, self.settings, rebuild=True)

    def refresh(self, limit=50):
        return es_sync.refresh_changed(self.engine, self.settings, limit=limit)

    def test_job_appears_in_desk_after_recruiting_state_is_published(self):
        status = {71: 1, 72: 1}

        def build_job(connection, owner, today, *, compile_plan=True):
            doc = self._job(connection, owner, today, compile_plan=compile_plan)
            doc["status"] = status[owner]
            doc["facts_token"] = 1
            if doc["status"] == 2:
                doc["project"] = {
                    "id": str(owner),
                    "title": "测试岗位",
                    "status": 2,
                    "ready": False,
                }
            return doc

        with patch.object(es_sync, "job_document", side_effect=build_job):
            self.rebuild()
            query = RecommendationProjectSearch()
            self.assertEqual(es_jobs.list_projects(self.store, query), ([], 0))
            status[71] = 2
            self.jobs[71] += (
                1  # State changes the source key even if the facts token is stable.
            )
            self.assertEqual(
                es_sync.refresh_changed(
                    self.engine, self.settings, limit=10, domain="job"
                )["es_jobs"],
                1,
            )
            items, count = es_jobs.list_projects(self.store, query)
            self.assertEqual(
                (count, items[0]["id"], items[0]["ready"]), (1, "71", False)
            )

    def test_independent_strict_mappings_store_no_float_vectors(self):
        self.rebuild()
        for names in self.targets():
            mapping = next(
                iter(self.client.indices.get_mapping(index=names[0]).values())
            )["mappings"]
            self.assertEqual(mapping["dynamic"], "strict")
            self.assertNotIn("dense_vector", str(mapping))
        self.assertEqual(self.client.count(index=self.store.talents)["count"], 2)

    def test_busy_writer_retries_without_overwriting_a_live_edition(self):
        self.rebuild()
        self.people[11] += 1
        lock = self.engine.connect.return_value.__enter__.return_value.scalar
        lock.return_value = 0
        with self.assertLogs(es_sync.logger, level="WARNING"):
            self.assertEqual(self.refresh()["deferred"], 1)
        self.assertEqual(self.store.get(self.store.talents, 11)["profile_version"], 1)
        lock.return_value = 1
        self.assertEqual(self.refresh()["es_talents"], 1)
        self.assertEqual(self.store.get(self.store.talents, 11)["profile_version"], 2)

    def test_reconcile_editions_and_revoke_both_owner_and_details(self):
        result = self.rebuild()
        for key in ("es_talents", "es_jobs", "es_duties", "es_experiences"):
            self.assertEqual(result[key], 2)
        self.people.pop(11)
        self.jobs.pop(71)
        self.assertEqual(self.refresh()["es_withdrawn"], 2)
        for name, i in (
            (self.store.talents, 11),
            (self.store.jobs, 71),
        ):
            self.assertIsNone(self.store.get(name, i))
        self.assertEqual(self.refresh()["es_withdrawn"], 0)

    def test_partial_detail_bulk_does_not_expose_stale_owner_and_is_repaired(self):
        self.rebuild()
        self.people[11] += 1
        original = es_sync._write

        def write(client, index, docs, *args, **kwargs):
            if index == self.store.talents and docs:
                raise RuntimeError("simulated connection loss")
            return original(client, index, docs, *args, **kwargs)

        with (
            patch.object(es_sync, "_write", side_effect=write),
            self.assertLogs(es_sync.logger, level="WARNING"),
        ):
            self.assertEqual(self.refresh()["es_failed"], 1)
        self.assertIsNone(self.store.get(self.store.talents, 11))
        self.assertEqual(self.refresh()["es_talents"], 1)
        owner = self.store.get(self.store.talents, 11)
        self.assertEqual(owner["experiences"][0]["scope_id"], "scope/11")
        self.assertTrue(self.client.exists(index=self.store.talents, id="11"))

    def test_manual_job_refresh_cannot_bootstrap_cold_indices(self):
        with self.assertRaisesRegex(RuntimeError, "Job index is not initialized"):
            es_sync.sync(
                self.engine, self.settings, domain="job", allow_bootstrap=False
            )
        self.assertFalse(self.client.indices.exists(index=self.store.jobs))
        self.assertFalse(self.client.indices.exists(index=self.store.talents))

    def test_missing_alias_cannot_create_a_same_named_concrete_index(self):
        self.rebuild()
        self.client.indices.delete_alias(
            index=self.targets()[0][0], name=self.store.jobs
        )
        with self.assertLogs(es_sync.logger, level="WARNING"):
            self.assertGreater(self.refresh()["es_failed"], 0)
        self.assertFalse(self.client.indices.exists(index=self.store.jobs))
        self.rebuild()
        self.assertTrue(self.client.indices.exists_alias(name=self.store.jobs))
        self.assertFalse(any(self.refresh().values()))

    def test_ambiguous_alias_fails_before_loading_source_editions(self):
        self.rebuild()
        old = self.targets()[1][0]
        self.rebuild()
        self.client.indices.put_alias(
            index=old, name=self.store.talents, is_write_index=False
        )
        self.people[12] += 1
        with (
            patch.object(es_delta, "source_keys") as keys,
            self.assertLogs(es_sync.logger, level="WARNING"),
        ):
            self.assertGreater(self.refresh()["es_failed"], 0)
        keys.assert_not_called()

    def test_alias_disappears_between_preflight_and_bulk(self):
        self.rebuild()
        target = self.targets()[0][0]
        self.jobs[71] += 1

        def disappear(*args):
            self.client.indices.delete_alias(index=target, name=self.store.jobs)
            return self._segments(*args)

        self.encode.side_effect = disappear
        with self.assertLogs(es_sync.logger, level="WARNING"):
            self.assertGreater(self.refresh()["es_failed"], 0)
        self.assertFalse(self.client.indices.exists(index=self.store.jobs))
        self.assertEqual(self.store.get(target, "71")["facts_token"], 1)

    def test_same_daily_batch_for_both_aliases_after_interrupted_build(self):
        with patch("app.core.search.indices.datetime") as clock:
            clock.now.return_value = datetime(2026, 12, 16)
            self.rebuild()
            job, talent = self.store.jobs, self.store.talents
            self.assertEqual(
                self.targets(), [(f"{job}-20261216-001",), (f"{talent}-20261216-001",)]
            )
            self.client.indices.create(index=f"{job}-20261216-002")
            self.rebuild()
            self.assertEqual(
                self.targets(), [(f"{job}-20261216-003",), (f"{talent}-20261216-003",)]
            )
            clock.now.return_value = datetime(2026, 12, 17)
            self.rebuild()
            self.assertEqual(
                self.targets(), [(f"{job}-20261217-001",), (f"{talent}-20261217-001",)]
            )

    def test_alias_switch_requires_a_complete_build_and_preserves_feedback(self):
        self.rebuild()
        original = self.targets()
        self.client.index(
            index=self.store.feedback,
            id="71:11",
            document={"job_id": 71, "talent_id": 11, "verdict": 1},
            refresh=True,
        )
        self.people[11] += 1
        self.jobs[71] += 1
        # Force a strict mapping error inside a real bulk request.
        self.fetch.side_effect = lambda conn, docs, *, publish_facts: {
            i: {"unexpected_field": "x", "experiences": []} for i in docs
        }
        with self.assertRaises(RuntimeError):
            self.rebuild()
        self.assertEqual(self.targets(), original)
        self.assertEqual(self.store.get(self.store.jobs, 71)["facts_token"], 1)
        self.assertEqual(self.store.get(self.store.talents, 11)["profile_version"], 1)
        self.fetch.side_effect = self._segments
        self.rebuild()
        for before, after in zip(original, self.targets(), strict=True):
            self.assertEqual(len(after), 1)
            self.assertNotEqual(before, after)
        self.assertEqual(self.store.get(self.store.jobs, 71)["facts_token"], 2)
        self.assertEqual(self.store.get(self.store.talents, 11)["profile_version"], 2)
        self.assertEqual(self.store.get(self.store.feedback, "71:11")["verdict"], 1)
