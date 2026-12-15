"""The archive workflow owns retirement of derived records and its savepoint."""

import unittest
from unittest.mock import Mock, patch

from sqlalchemy import create_engine

from app.services.job.archive_write import materialize_current, save_current


class ArchiveWriteTests(unittest.TestCase):
    def test_no_change_does_not_retire_portrait_or_mapping(self):
        dao = Mock()
        dao.connection.begin_nested.return_value = unittest.mock.MagicMock()
        for operation, method in (
            (save_current, dao.save_current),
            (materialize_current, dao.materialize_current),
        ):
            with self.subTest(operation=operation.__name__):
                method.return_value = False
                with patch(
                    "app.services.job.archive_write.sync_job_portrait_occurrences"
                ) as sync:
                    self.assertFalse(operation(dao, 1, 2, "test", fields={}))
                dao.invalidate_current_portrait.assert_not_called()
                sync.assert_not_called()

    def test_mapping_error_rolls_back_archive_and_portrait_in_same_savepoint(self):
        engine = create_engine("sqlite://")
        self.addCleanup(engine.dispose)
        with engine.begin() as connection:
            connection.exec_driver_sql("BEGIN")
            connection.exec_driver_sql("CREATE TABLE changes (event TEXT NOT NULL)")

            def record(event):
                connection.exec_driver_sql("INSERT INTO changes VALUES (?)", (event,))
                return True

            dao = Mock(connection=connection)
            dao.save_current.side_effect = lambda *args, **kwargs: record("archive")
            dao.invalidate_current_portrait.side_effect = lambda *args: record(
                "portrait"
            )

            def retire(conn, job_id, token, rows, *, actor):
                self.assertIs(conn, connection)
                self.assertEqual((job_id, token, rows, actor), (1, None, [], "test"))
                record("mapping")
                raise RuntimeError("mapping failed")

            with (
                patch(
                    "app.services.job.archive_write.sync_job_portrait_occurrences",
                    side_effect=retire,
                ),
                self.assertRaisesRegex(RuntimeError, "mapping failed"),
            ):
                save_current(dao, 1, 2, "test", fields={})
            self.assertEqual(
                connection.exec_driver_sql("SELECT event FROM changes").all(), []
            )
