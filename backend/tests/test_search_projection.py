import unittest
from unittest.mock import patch

from sqlalchemy import create_engine

from app.core.config import Settings
from app.services.recommendation.search_projection import (
    lexical_candidates,
    published_labels_batch,
)


class SearchLabelTests(unittest.TestCase):
    def test_lexical_labels_keep_independent_experience_scopes(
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
            connection.exec_driver_sql("""
                INSERT INTO talent_portrait_signal (
                    signal_type, catalog_type, facet_code, relation_type,
                    publish_status, details_json
                ) VALUES
                    ('facet_fact', 'position', 'ROLE.POSITION', 'facet_value',
                     'published', json_object('value', '销售代表')),
                    ('facet_fact', 'position', 'INTENT.POSITION', 'facet_value',
                     'published', json_object('value', '销售总监'))
            """)
            labels = published_labels_batch(connection, [(42, 2)])[42, 2]

        self.assertEqual(
            [(item["label"], item["concept"], item["relation"]) for item in labels],
            [
                ("SQL", "skill:SQL", "practiced_skill"),
                ("销售代表", "", "facet_value"),
                ("现场实施工程师", "", "source_label"),
                ("上线交付", "function:F42", "source_label"),
                ("SQL", "skill:SQL", "source_label"),
            ],
        )
        self.assertEqual(
            {label["scope"] for label in labels},
            {"9/resume_work_experience/5", "9/resume_project_experience/6"},
        )

    def test_archive_title_and_industry_can_recall_without_requirement_labels(self):
        from app.services.recommendation import windows

        settings = Settings(_env_file=None, recommendation_vector_enabled=True)
        context = {"title": "销售专员-广州", "industry_name": "快消品"}
        with (
            patch.object(windows, "lexical_candidates", return_value=[]) as lexical,
        ):
            windows._recall_lanes(settings, [], job_context=context)
        self.assertIn("销售", lexical.call_args.args[1])
        self.assertIn("快消品", lexical.call_args.args[1])

    def test_lexical_query_checks_projected_labels_and_concepts(self):
        settings = Settings(
            _env_file=None,
            recommendation_es_prefix="occupations-test",
            elasticsearch_url="http://localhost:19200",
        )
        with patch(
            "app.services.recommendation.search_projection.create_elasticsearch"
        ) as elasticsearch:
            client = elasticsearch.return_value.__enter__.return_value
            client.search.return_value = {"hits": {"hits": []}}
            lexical_candidates(settings, ["现场实施工程师"], {"function:F42"})

        self.assertEqual(
            client.search.call_args.kwargs["index"], "occupations-test_talent"
        )
        query = client.search.call_args.kwargs["query"]
        clauses = query["bool"]["must"][0]["nested"]["query"]["bool"]["should"]
        self.assertEqual(
            clauses,
            [
                {"match": {"signals.label": "现场实施工程师"}},
                {"terms": {"signals.concept": ["function:F42"]}},
            ],
        )
