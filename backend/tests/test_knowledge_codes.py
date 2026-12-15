"""Catalog keys and the one-time reference migration share the same rules."""

import unittest

from app.common.util.knowledge_code import PREFIXES, concept_code, valid_code
from app.common.util.resume_text_util import resume_lookup_key
from app.models.knowledge import CATALOGS
from tools.migrate_kb_codes import code_column, migrated_code, remap


class KnowledgeCodeTests(unittest.TestCase):
    def test_catalogs_have_distinct_prefixes_and_fixed_width_columns(self):
        self.assertEqual(set(CATALOGS) - set(PREFIXES), {"school", "region", "company"})
        self.assertEqual(len(set(PREFIXES.values())), len(PREFIXES))
        for cat in PREFIXES:
            with self.subTest(cat=cat):
                column = CATALOGS[cat].table.c[code_column(cat)]
                self.assertEqual(column.type.length, 12)
                self.assertFalse(column.nullable)
                for code in (concept_code(cat), concept_code(cat, "same-input")):
                    self.assertRegex(code, r"^[A-Z]{2}[A-Z0-9]{10}$")
                    self.assertTrue(valid_code(cat, code))
                    self.assertEqual(migrated_code(cat, code, "重命名"), code)
        for bad in ("ZW000001", "HY0000000001", "zw0000000001", "ZWabcdefghij"):
            self.assertFalse(valid_code("position", bad))

    def test_replay_preserves_seed_and_candidate_identity(self):
        position = migrated_code("position", "ZW000001", "业务运营")
        self.assertEqual(position, migrated_code("position", "ZW000001", "业务运营岗"))
        self.assertEqual(
            migrated_code("skill", "extracted-old", "Python"),
            concept_code("skill", resume_lookup_key("PYTHON")),
        )
        cert = migrated_code("certificate", None, "同名证书", "甲机构")
        self.assertTrue(valid_code("certificate", cert))
        self.assertNotEqual(
            cert, migrated_code("certificate", None, "同名证书", "乙机构")
        )

    def test_reference_replacement_is_exact_and_idempotent(self):
        code = concept_code("skill", "extracted-old")
        keys = {"extracted-old": code}
        old = {
            "extracted-old": ["mention.extracted-old", {"ref": "extracted-old"}],
            "quote": "保留原文中的 extracted-old",
            "id": 7,
        }
        expected = {
            code: [f"mention.{code}", {"ref": code}],
            "quote": old["quote"],
            "id": 7,
        }
        self.assertEqual(remap(old, keys), expected)
        self.assertEqual(remap(expected, keys), expected)
        with self.assertRaises(ValueError):
            remap({"extracted-old": 1, code: 2}, keys)
