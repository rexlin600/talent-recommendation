"""One initial-data file and one INSERT for each knowledge-base table."""

import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SQL_LITERAL_OR_COMMENT = re.compile(r"'(?:''|\\.|[^'\\])*'|--[^\n]*")


class KnowledgeSeedLayoutTests(unittest.TestCase):
    def test_all_catalog_tables_have_one_bulk_insert(self):
        schema = (ROOT / "docs/schema/5. schema_kb.sql").read_text()
        tables = set(re.findall(r"(?im)^CREATE TABLE `?(kb_\w+)`?\s*\(", schema))
        self.assertEqual(len(tables), 10)
        found = set()
        for seed in (ROOT / "docs/种子数据").glob("*.sql"):
            if seed.name.startswith("13-"):
                continue  # XXL-JOB is not a knowledge-base table.
            with self.subTest(file=seed.name):
                sql = SQL_LITERAL_OR_COMMENT.sub(lambda m: "" if m[0].startswith("--") else "''", seed.read_text())
                statements = [part.strip() for part in sql.split(";") if part.strip()]
                self.assertEqual(len(statements), 2)
                self.assertEqual(statements[0], "SET NAMES utf8mb4")
                match = re.fullmatch(
                    r"INSERT INTO `(kb_\w+)` \([^\n]+\) VALUES\n"
                    r"\(.+\)(?:,\n\(.+\))+",
                    statements[1],
                    flags=re.DOTALL,
                )
                self.assertIsNotNone(match)
                table = match.group(1)
                self.assertNotIn(table, found)
                found.add(table)
        self.assertEqual(found, tables)
