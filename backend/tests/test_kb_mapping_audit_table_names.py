import unittest

from app.models.knowledge import audit_kb_mapping_occurrence, audit_kb_mapping_review


class KBMappingAuditTableNamesTest(unittest.TestCase):
    def test_models_use_audit_table_names(self):
        self.assertEqual(
            (audit_kb_mapping_occurrence.name, audit_kb_mapping_review.name),
            ("audit_kb_mapping_occurrence", "audit_kb_mapping_review"),
        )
