import re
import unittest
from pathlib import Path

from app.models import recommendation


class RecommendationTableNames(unittest.TestCase):
    def test_baseline_and_models_have_same_recommendation_tables(self):
        expected = {
            "recommend_match",
            "recommend_match_item",
            "recommend_match_feedback",
            "recommend_window",
            "recommend_window_item",
        }
        schema = (
            Path(__file__).resolve().parents[2] / "docs/schema/4. schema_recommend.sql"
        )
        ddl = schema.read_text(encoding="utf-8")
        tables = re.findall(
            r"^CREATE TABLE (?:IF NOT EXISTS )?`?(\w+)", ddl, re.MULTILINE
        )
        self.assertEqual(set(recommendation.metadata.tables), expected)
        self.assertCountEqual(tables, expected)
