import unittest

from app.cli.rename_kb_mapping_audit_tables import RENAMES, rename_plan, run
from app.models.knowledge import audit_kb_mapping_occurrence, audit_kb_mapping_review
from sqlalchemy import create_engine


class KBMappingAuditTableRenameTest(unittest.TestCase):
    def test_plan_is_atomic_idempotent_and_reversible(self):
        old, new = map(set, zip(*RENAMES, strict=True))
        self.assertEqual(rename_plan(old, set()), RENAMES)
        self.assertEqual(rename_plan(new, set()), ())
        self.assertEqual(
            rename_plan(new, set(), rollback=True), tuple((b, a) for a, b in RENAMES)
        )
        for tables, views in ((old | new, set()), ({RENAMES[0][0]}, set()), (old, new)):
            with (
                self.subTest(tables=tables, views=views),
                self.assertRaises(RuntimeError),
            ):
                rename_plan(tables, views)

    def test_wrong_shape_is_not_migrated(self):
        engine = create_engine("sqlite://")
        self.addCleanup(engine.dispose)
        with engine.connect() as connection:
            for old, _ in RENAMES:
                connection.exec_driver_sql(f"CREATE TABLE {old} (id INT)")
            with self.assertRaisesRegex(RuntimeError, "不是预期"):
                run(connection, apply=True)

    def test_models_use_audit_table_names(self):
        self.assertEqual(
            (audit_kb_mapping_occurrence.name, audit_kb_mapping_review.name),
            tuple(new for _, new in RENAMES),
        )
