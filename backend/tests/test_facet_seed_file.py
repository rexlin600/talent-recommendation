"""Keep the checked-in facet seed from drifting from runtime definitions."""

import unittest
from pathlib import Path

from app.cli.render_facet_seed import render


class FacetSeedFileTests(unittest.TestCase):
    def test_checked_in_seed_is_generated_from_the_runtime_registry(self):
        repository = Path(__file__).resolve().parents[2]
        seed = repository / "docs" / "种子数据" / "14-推荐字段_kb_facet.sql"
        self.assertEqual(seed.read_text(encoding="utf-8"), render())
