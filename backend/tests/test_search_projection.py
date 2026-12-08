import unittest
from datetime import datetime, timedelta
from unittest.mock import MagicMock, patch

from app.core.config import Settings
from app.dao.talent_search import mark_search_dirty
from app.exception.errors import MissingSetting
from app.models.system import sys_talent_search_refresh
from app.services.talent.search_projection import (
    _labels,
    lexical_candidates,
    sync_search_projections,
)
from app.services.talent.vector_recall import VectorProjectionError, _fragments
from sqlalchemy import create_engine, select

_OWNER = 42
_NOW = datetime(2026, 12, 4, 9, 0)


class SearchLabelTests(unittest.TestCase):
    def test_raw_labels_enable_lexical_recall_and_canonical_labels_keep_vector_scopes(
        self,
    ):
        with create_engine("sqlite://").begin() as connection:
            connection.exec_driver_sql("""
                CREATE TABLE talent_portrait_signal (
                    id INTEGER PRIMARY KEY,
                    profile_id INTEGER NOT NULL DEFAULT 42,
                    profile_version INTEGER NOT NULL DEFAULT 2,
                    is_deleted INTEGER NOT NULL DEFAULT 0,
                    signal_type TEXT NOT NULL,
                    catalog_type TEXT NOT NULL,
                    concept_code TEXT,
                    facet_code TEXT,
                    scope_key TEXT NOT NULL DEFAULT '9/resume_work_experience/5',
                    relation_type TEXT NOT NULL,
                    publish_status TEXT NOT NULL,
                    details_json JSON
                )
            """)
            connection.exec_driver_sql(
                """INSERT INTO talent_portrait_signal
                (signal_type, catalog_type, concept_code, relation_type,
                 publish_status, details_json) VALUES (?, ?, ?, ?, ?, json_object('name', ?))""",
                [
                    (
                        "recall_label",
                        "skill",
                        "SQL",
                        "source_label",
                        "published",
                        "SQL",
                    ),
                    (
                        "occupational_relation",
                        "skill",
                        "SQL",
                        "practiced_skill",
                        "published",
                        "SQL",
                    ),
                    (
                        "recall_label",
                        "position",
                        None,
                        "source_label",
                        "published",
                        "现场实施工程师",
                    ),
                    (
                        "recall_label",
                        "function",
                        "F42",
                        "source_label",
                        "published",
                        "上线交付",
                    ),
                    (
                        "recall_label",
                        "position",
                        None,
                        "source_label",
                        "published",
                        "工程师 user@example.invalid",
                    ),
                    (
                        "skill_context",
                        "skill",
                        None,
                        "team_environment",
                        "context",
                        "Go",
                    ),
                ],
            )
            connection.exec_driver_sql("""
                INSERT INTO talent_portrait_signal (
                    signal_type, catalog_type, concept_code, scope_key, relation_type,
                    publish_status, details_json
                ) VALUES (
                    'recall_label', 'skill', 'SQL', '9/resume_project_experience/6',
                    'source_label', 'published', json_object('name', 'SQL')
                )
            """)
            labels = list(_labels(connection, {"profile_id": 42, "profile_version": 2}))

        self.assertEqual(
            [(item["label"], item["concept"], item["relation"]) for item in labels],
            [
                ("SQL", "skill:SQL", "practiced_skill"),
                ("现场实施工程师", "", "source_label"),
                ("上线交付", "function:F42", "source_label"),
                ("SQL", "skill:SQL", "source_label"),
            ],
        )
        self.assertEqual(
            _fragments({"resume_id": 9, "signals": labels}),
            [
                ("9/resume_work_experience/5", "本人实践：SQL；职能：上线交付"),
                ("9/resume_project_experience/6", "技能：SQL"),
            ],
        )

    def test_lexical_query_checks_projected_labels_and_concepts(self):
        settings = Settings(
            _env_file=None,
            recommendation_es_index="occupations-test",
            elasticsearch_url="http://localhost:19200",
        )
        with patch(
            "app.services.talent.search_projection.create_elasticsearch"
        ) as elasticsearch:
            client = elasticsearch.return_value.__enter__.return_value
            client.search.return_value = {"hits": {"hits": []}}
            lexical_candidates(settings, ["现场实施工程师"], {"function:F42"})

        query = client.search.call_args.kwargs["query"]
        clauses = query["bool"]["must"][0]["nested"]["query"]["bool"]["should"]
        self.assertEqual(
            clauses,
            [
                {"match": {"signals.label": "现场实施工程师"}},
                {"terms": {"signals.concept": ["function:F42"]}},
            ],
        )


class SearchProjectionTests(unittest.TestCase):
    def setUp(self):
        self.engine = create_engine("sqlite://")
        self.addCleanup(self.engine.dispose)
        self.queue = sys_talent_search_refresh
        with self.engine.begin() as connection:
            connection.exec_driver_sql("""
                CREATE TABLE sys_talent_search_refresh (
                    talent_id INTEGER PRIMARY KEY,
                    generation INTEGER NOT NULL DEFAULT 1,
                    applied_generation INTEGER NOT NULL DEFAULT 0,
                    vector_applied_generation INTEGER NOT NULL DEFAULT 0,
                    next_check_on DATE,
                    retry_at DATETIME,
                    failures INTEGER NOT NULL DEFAULT 0,
                    vector_retry_at DATETIME,
                    vector_failures INTEGER NOT NULL DEFAULT 0,
                    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
                )
            """)
            mark_search_dirty(connection, _OWNER)

        self.now = _NOW
        module = "app.services.talent.search_projection"
        self.enterContext(
            patch(f"{module}.database_now", side_effect=lambda _: self.now)
        )
        self.projection = self.enterContext(patch(f"{module}._projection"))
        self.projection.side_effect = lambda _, owner, generation, today: (
            {"talent_id": owner, "generation": generation, "active": True},
            today + timedelta(days=90),
        )
        self.client = MagicMock()
        self.client.__enter__.return_value = self.client
        self.client.indices.exists.return_value = True
        self.lexical = self.enterContext(
            patch(f"{module}.create_elasticsearch", return_value=self.client)
        )
        self.vector = self.enterContext(patch(f"{module}.sync_vector"))
        self.settings = Settings(
            _env_file=None,
            recommendation_es_index="occupations-test",
            elasticsearch_url="http://localhost:19200",
            recommendation_vector_enabled=True,
        )

    def row(self):
        with self.engine.connect() as connection:
            return (
                connection.execute(
                    select(self.queue).where(self.queue.c.talent_id == _OWNER)
                )
                .mappings()
                .one()
            )

    def refresh(self, **settings):
        return sync_search_projections(
            self.engine, self.settings.model_copy(update=settings), 10
        )

    def test_vector_failure_leaves_new_lexical_generation_available_and_retries_only_vector(
        self,
    ):
        self.vector.side_effect = VectorProjectionError("test")
        result = self.refresh()
        row = self.row()
        self.assertEqual((result["updated"], result["vector_failed"]), (1, 1))
        self.assertEqual(
            (
                row["generation"],
                row["applied_generation"],
                row["vector_applied_generation"],
            ),
            (1, 1, 0),
        )
        self.assertIsNone(row["retry_at"])
        self.assertGreater(row["vector_retry_at"], self.now)

        self.vector.side_effect = None
        self.assertEqual(self.refresh()["vector_updated"], 0)
        self.now += timedelta(seconds=3)
        self.assertEqual(self.refresh()["vector_updated"], 1)
        self.assertEqual(self.row()["vector_applied_generation"], 1)
        self.assertIsNone(self.row()["vector_retry_at"])
        self.assertEqual(self.client.index.call_count, 1)
        self.assertEqual(self.vector.call_count, 2)

    def test_vector_recovers_with_unavailable_or_unconfigured_elasticsearch(self):
        self.lexical.side_effect = MissingSetting("ELASTICSEARCH_PASSWORD")
        result = self.refresh()
        self.assertEqual((result["failed"], result["vector_updated"]), (1, 1))
        self.assertEqual(
            (self.row()["applied_generation"], self.row()["vector_applied_generation"]),
            (0, 1),
        )

        with self.engine.begin() as connection:
            mark_search_dirty(connection, _OWNER)
        result = self.refresh(elasticsearch_url=None)
        self.assertEqual((result["failed"], result["vector_updated"]), (0, 1))
        self.assertEqual(
            (self.row()["generation"], self.row()["vector_applied_generation"]), (2, 2)
        )

    def test_withdrawal_supersedes_retry_and_acknowledges_only_the_new_generation(self):
        self.vector.side_effect = VectorProjectionError("test")
        self.refresh()
        with self.engine.begin() as connection:
            mark_search_dirty(connection, _OWNER)
        self.assertEqual(self.row()["generation"], 2)
        self.assertIsNone(self.row()["vector_retry_at"])
        self.assertEqual(self.row()["applied_generation"], 1)
        self.assertEqual(self.row()["vector_applied_generation"], 0)

        self.projection.side_effect = lambda _, owner, generation, today: (
            {"talent_id": owner, "generation": generation, "active": False},
            None,
        )
        self.vector.side_effect = None
        result = self.refresh()
        self.assertEqual((result["withdrawn"], result["vector_withdrawn"]), (1, 1))
        self.assertEqual(
            (self.row()["applied_generation"], self.row()["vector_applied_generation"]),
            (2, 2),
        )
        self.assertEqual(
            self.vector.call_args.args[1],
            {"talent_id": _OWNER, "generation": 2, "active": False},
        )
        self.assertEqual(self.client.index.call_args.kwargs["version"], 2)
        self.assertFalse(self.client.index.call_args.kwargs["document"]["active"])

    def test_dated_invalidation_advances_both_even_when_a_lane_lags(self):
        self.lexical.side_effect = MissingSetting("ELASTICSEARCH_PASSWORD")
        self.refresh()
        self.assertEqual(
            (self.row()["applied_generation"], self.row()["vector_applied_generation"]),
            (0, 1),
        )
        self.now += timedelta(days=90)
        self.projection.side_effect = lambda _, owner, generation, today: (
            {"talent_id": owner, "generation": generation, "active": False},
            None,
        )
        self.lexical.side_effect = None
        result = self.refresh()
        self.assertEqual((result["withdrawn"], result["vector_withdrawn"]), (1, 1))
        self.assertEqual(
            (self.row()["generation"], self.row()["vector_applied_generation"]), (2, 2)
        )
        self.assertIsNone(self.row()["next_check_on"])

    def test_recreating_es_does_not_mark_current_vector_documents_dirty(self):
        self.refresh()
        self.client.indices.exists.return_value = False
        result = self.refresh()
        self.assertEqual((result["updated"], result["vector_updated"]), (1, 0))
        self.assertEqual(self.row()["generation"], 1)
        self.assertEqual(self.vector.call_count, 1)
        self.assertEqual(self.client.index.call_count, 2)
        self.client.indices.create.assert_called_once()
