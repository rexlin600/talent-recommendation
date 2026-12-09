import unittest
from unittest.mock import Mock

from app.cli.rename_recommendation_tables import (
    RENAMES,
    WINDOW_TABLES,
    execute_renames,
    legacy_cutover_plan,
    rename_plan,
)
from app.models import recommendation


class RecommendationTableNames(unittest.TestCase):
    old = {x for x, _ in RENAMES}
    new = {y for _, y in RENAMES}
    old_db = old | WINDOW_TABLES
    new_db = new | WINDOW_TABLES

    def test_migration_forward_rollback_idempotency_and_model_prefix(self):
        self.assertEqual(rename_plan(self.old_db, set()), RENAMES)
        self.assertEqual(rename_plan(self.new_db, set()), ())
        self.assertEqual(rename_plan(self.old_db, set(), rollback=True), ())
        self.assertEqual(
            rename_plan(self.new_db, set(), rollback=True),
            tuple((new, old) for old, new in RENAMES),
        )
        self.assertEqual(set(recommendation.metadata.tables), self.new_db)
        self.assertTrue(all(name.startswith("recommend_") for name in self.new_db))

    def test_ambiguous_schemas_are_refused(self):
        for tables, views in [
            (self.old_db | {RENAMES[0][1]}, set()),
            (self.old_db - {RENAMES[0][0]}, set()),
            (self.old_db - {"recommend_window"}, set()),
            (self.old_db, {RENAMES[1][1]}),
        ]:
            with self.subTest(tables=tables, views=views):
                with self.assertRaises(RuntimeError):
                    rename_plan(tables, views)

    def test_portrait_bootstrap_can_create_missing_recommendation_details(self):
        names = WINDOW_TABLES | {RENAMES[0][0]}
        self.assertEqual(legacy_cutover_plan(names, set()), RENAMES[:1])
        self.assertEqual(legacy_cutover_plan(self.new_db, set()), ())

    def test_atomic_statement_uses_one_rename_and_preserves_lock_timeout(self):
        connection = Mock()
        connection.dialect.name = "mysql"
        connection.dialect.identifier_preparer.quote_identifier.side_effect = (
            lambda name: f"`{name}`"
        )
        connection.execute.return_value = iter(())
        connection.exec_driver_sql.return_value.scalar_one.return_value = 500
        execute_renames(connection, RENAMES)
        statements = [c.args[0] for c in connection.exec_driver_sql.call_args_list]
        self.assertEqual(len(statements), 4)
        self.assertEqual(statements[1], "SET SESSION lock_wait_timeout = 5")
        self.assertTrue(statements[2].startswith("RENAME TABLE "))
        self.assertEqual(statements[2].count(" TO "), 3)
        self.assertEqual(statements[3], "SET SESSION lock_wait_timeout = 500")

    def test_sqlite_cannot_accidentally_run_mysql_ddl(self):
        connection = Mock()
        connection.dialect.name = "sqlite"
        with self.assertRaises(RuntimeError):
            execute_renames(connection, RENAMES)
        connection.exec_driver_sql.assert_not_called()
