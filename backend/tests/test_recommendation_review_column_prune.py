import unittest
from types import SimpleNamespace

from app.cli.diagnose_recommendation_gate import summarize
from app.cli.prune_recommendation_review_columns import COLUMNS, SCHEMA_SIGNATURE, plan


class RecommendationReviewColumnPruneTests(unittest.TestCase):
    def test_migration_only_targets_two_retired_columns_and_refuses_partial(self):
        self.assertEqual(plan(SCHEMA_SIGNATURE | set(COLUMNS)), COLUMNS)
        self.assertEqual(plan(SCHEMA_SIGNATURE), ())
        with self.assertRaises(RuntimeError):
            plan(SCHEMA_SIGNATURE | {COLUMNS[0]})
        with self.assertRaises(RuntimeError):
            plan(set(COLUMNS))

    def test_diagnostic_strips_empty_label_and_never_exports_evidence_text(self):
        result = SimpleNamespace(
            requirement="—",
            requirement_id="12",
            state="unknown",
            evidence=["private résumé text"],
        )
        self.assertEqual(
            summarize(result),
            {
                "requirementId": "12",
                "label": None,
                "state": "unknown",
                "hasEvidence": True,
            },
        )
