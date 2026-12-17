"""The registry is authoritative. Fresh schemas have no mirror tables."""

import re
import unittest
from pathlib import Path

from app.common.enums.ethnicity import CODES, NAMES
from app.common.facets import FACETS, RECOMMENDATION_FACETS
from app.models.knowledge import CATALOGS


class CodeRegistryTests(unittest.TestCase):
    def test_catalogs(self):
        sql = (
            Path(__file__).resolve().parents[2] / "docs/schema/5. schema_kb.sql"
        ).read_text()
        self.assertEqual(
            set(re.findall("CREATE TABLE `?(kb_\\w+)", sql)),
            {v.name for v in CATALOGS.values()},
        )
        self.assertEqual(len(CATALOGS), 10)
        self.assertTrue(RECOMMENDATION_FACETS)
        self.assertTrue(RECOMMENDATION_FACETS.keys() <= FACETS.keys())

    def test_enum(self):
        self.assertEqual(len(NAMES), 56)
        for code, label in NAMES.items():
            self.assertEqual(CODES[label], code)
            self.assertEqual(CODES[code.lower()], code)
