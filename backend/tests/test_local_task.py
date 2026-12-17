import logging
import unittest
from hashlib import sha256
from pathlib import Path
from runpy import run_path
from unittest.mock import AsyncMock, MagicMock, Mock, call, patch

from pyxxl.error import XXLClientError
from sqlalchemy.exc import OperationalError

from app.apps.task.main import require_foreground
from app.core.task.presence import hold_presence
from app.core.task.xxl_job import TaskClient


class LocalTaskTests(unittest.TestCase):
    def test_background_or_redirected_task_is_refused(self):
        with (
            patch("sys.stdin") as stdin,
            patch("sys.stdout") as stdout,
            patch("os.tcgetpgrp", return_value=4),
            patch("os.getpgrp", return_value=4) as group,
        ):
            stdin.isatty.return_value = stdout.isatty.return_value = True
            require_foreground()
            group.return_value = 5
            with self.assertRaisesRegex(SystemExit, "前台"):
                require_foreground()
            group.return_value = 4
            stdin.isatty.return_value = False
            with self.assertRaisesRegex(SystemExit, "前台"):
                require_foreground()

    def test_lost_session_reacquires_same_lock_and_closes_on_stop(self):
        first, second = MagicMock(), MagicMock()
        for conn in (first, second):
            conn.__enter__.return_value = conn
            conn.scalar.return_value = 1
        first.exec_driver_sql.side_effect = OperationalError("SELECT 1", {}, OSError())
        engine, stop = Mock(), Mock()
        engine.connect.side_effect = [first, second]
        stop.is_set.side_effect = [False, False, True]
        stop.wait.side_effect = [False, False, True]
        with self.assertLogs("app.task.executor", level="WARNING"):
            hold_presence(engine, "test", "http://local:9999", stop)
        key = sha256(b"tr:task:test:http://local:9999").hexdigest()
        for conn in (first, second):
            self.assertEqual(conn.scalar.call_args.args[1], {"key": key})
            conn.detach.assert_called_once()
            conn.__exit__.assert_called_once()

    def test_only_scheduler_query_changes_and_unknown_versions_fail_build(self):
        path = Path(__file__).resolve().parents[1] / "docker/xxl-job/prepare_mappers.py"
        patch_query = run_path(str(path))["filter_schedule"]
        original = '<select id="loadById">WHERE t.trigger_status = 1</select>'
        schedule = original.replace("loadById", "scheduleJobQuery")
        result = patch_query(original + schedule)
        self.assertTrue(result.startswith(original))
        self.assertIn("IS_USED_LOCK", result)
        self.assertIn("r.registry_value = g.address_list", result)
        with self.assertRaises(ValueError):
            patch_query(schedule.replace("trigger_status", "status"))


class TaskCallbackTests(unittest.IsolatedAsyncioTestCase):
    async def asyncSetUp(self):
        self.client = TaskClient(
            "http://127.0.0.1:18080/api/", logger=Mock(spec=logging.Logger)
        )
        self.addAsyncCleanup(self.client.close)

    async def test_retries_original_callback_without_reexecuting_job(self):
        self.client._post = AsyncMock(side_effect=[XXLClientError("offline"), None])
        with patch("asyncio.sleep", new_callable=AsyncMock):
            await self.client.callback(123, 456, 200, "done")
        payload = [
            {
                "logId": 123,
                "logDateTim": 456,
                "handleCode": 200,
                "handleMsg": "done",
                "executeResult": {"code": 200, "msg": "done"},
            }
        ]
        self.assertEqual(
            self.client._post.await_args_list, [call("callback", payload)] * 2
        )

    async def test_unavailable_admin_does_not_abort_executor_cleanup(self):
        self.client._post = AsyncMock(side_effect=TimeoutError)
        await self.client.registryRemove("test", "http://local:9999")
        self.client.logger.warning.assert_called_once()
