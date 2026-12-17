from unittest import TestCase

from app.models.knowledge import (
    ops_kb_mapping_occurrence,
    ops_kb_mapping_review_event,
    metadata,
)


class KBMappingAuditTableNamesTest(TestCase):
    def test_clean_database_has_only_two_mapping_tables(self):
        self.assertEqual(
            {name for name in metadata.tables if "mapping" in name or "ops_kb" in name},
            {"ops_kb_mapping_occurrence", "ops_kb_mapping_review_event"},
        )
        self.assertIn("review_id", ops_kb_mapping_occurrence.c)
        self.assertIn("effective_review_id", ops_kb_mapping_occurrence.c)
        self.assertIn("target_name_snapshot", ops_kb_mapping_occurrence.c)
        self.assertIn("request_key", ops_kb_mapping_review_event.c)
