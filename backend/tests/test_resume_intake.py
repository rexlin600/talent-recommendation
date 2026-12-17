import unittest
from contextlib import nullcontext
from datetime import UTC, datetime, timedelta
from io import BytesIO
from unittest.mock import Mock, patch
from uuid import uuid4

from fastapi import UploadFile
from sqlalchemy import (
    JSON,
    Column,
    DateTime,
    Integer,
    MetaData,
    String,
    Table,
    create_engine,
)
from sqlalchemy.exc import SQLAlchemyError

from app.common.enums.resume_enums import ResumeStatus
from app.core.config import Settings
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.schemas.common.request import PageRequest
from app.schemas.resume.request import IntakeMetadata
from app.schemas.resume.response import IntakeReceipt
from app.services.resume.intake import IntakeService


class ResumeIntakeTests(unittest.TestCase):
    def setUp(self):
        self.engine = create_engine("sqlite://")
        self.addCleanup(self.engine.dispose)
        metadata = MetaData()
        self.resume = Table(
            "resume",
            metadata,
            Column("id", Integer, primary_key=True),
            Column("channel_code", Integer),
            Column("ingest_method", Integer),
            Column("source_key", String),
            Column("file_id", String),
            Column("file_name", String),
            Column("size_bytes", Integer),
            Column("sha256", String),
            Column("credentials", JSON),
            Column("status", Integer),
            Column("invalid_reason", String),
            Column("is_deleted", Integer),
            Column("created_at", DateTime),
        )
        state = Table(
            "resume_archive_state",
            metadata,
            Column("resume_id", Integer, primary_key=True),
            Column("confirmed_at", DateTime),
        )
        self.state = state
        self.attempts = Table(
            "parse_snapshot",
            metadata,
            Column("id", Integer, primary_key=True),
            Column("batch_type", Integer),
            Column("instance_id", Integer),
            Column("attempt_no", Integer),
            Column("status", Integer),
            Column("failure_reason", String),
            Column("is_deleted", Integer, default=0),
        )
        Table(
            "talent_resume",
            metadata,
            Column("id", Integer, primary_key=True),
            Column("resume_id", Integer),
            Column("talent_id", Integer),
            Column("bind_reason", JSON),
            Column("bind_method", Integer),
            Column("is_deleted", Integer),
        )
        metadata.create_all(self.engine)
        self.store = Mock()
        self.service = IntakeService(self.engine, Settings(_env_file=None), self.store)
        self.params = IntakeMetadata(batch_key=uuid4())
        self.enterContext(
            patch(
                "app.services.resume.intake.database_now",
                return_value=datetime(2026, 12, 1),
            )
        )
        self.register = self.enterContext(
            patch.object(
                self.service, "_register_document", side_effect=self.register_document
            )
        )

    def register_document(self, connection, **values):
        row = {
            column.name: values[column.name]
            for column in self.resume.c
            if column.name in values
        }
        row.update(
            created_at=datetime(2026, 12, 1),
            status=ResumeStatus.PENDING,
            is_deleted=0,
        )
        record_id = connection.execute(
            self.resume.insert().values(row)
        ).inserted_primary_key[0]
        connection.execute(self.state.insert().values(resume_id=record_id))
        return IntakeReceipt(
            resume_id=str(record_id), status=ResumeStatus.PENDING, replayed=False
        )

    def upload(self, *entries):
        files = [
            UploadFile(BytesIO(content), filename=name) for name, content in entries
        ]
        return self.service.upload_batch(self.params, files)

    def test_receipts_retry_and_history_come_from_registered_resumes(self):
        files = (("first.txt", b"valid"), ("empty.txt", b""))
        result = self.upload(*files)
        self.assertEqual((result.accepted_count, result.rejected_count), (1, 1))
        self.assertEqual(result.items[1].error_code, "EMPTY_FILE")
        self.assertTrue(result.items[0].resume_id)
        self.assertIs(self.register.call_args.kwargs["identity_match_allowed"], True)
        repeated = self.upload(*files)
        self.assertEqual(repeated.id, result.id)
        self.assertEqual(repeated.items[0].resume_id, result.items[0].resume_id)
        self.assertTrue(repeated.items[0].replayed)
        self.store.put.assert_called_once()
        with self.assertRaises(BusinessError) as error:
            self.upload(files[0], ("changed.txt", b""))
        self.assertEqual(error.exception.code, ErrorCode.RESUME_BATCH_CONFLICT)
        listed = self.service.batches(PageRequest()).items[0]
        self.assertEqual(
            (listed.id, listed.file_count, listed.rejected_count), (result.id, 2, 1)
        )
        history = self.service.batch(listed.id)
        self.assertEqual([item.resume_id for item in history.items], [result.id])

    def test_failure_message_uses_latest_resume_attempt_excluding_other_domains(self):
        batch = self.upload(("test.txt", b"valid"))
        resume_id = int(batch.items[0].resume_id)
        with self.engine.begin() as connection:
            connection.execute(
                self.resume.update()
                .where(self.resume.c.id == resume_id)
                .values(status=ResumeStatus.FAILED)
            )
            for domain, attempt, reason in [
                (1, 1, "首次错误"),
                (1, 2, "无效简历，文件内容为发票"),
                (2, 3, "岗位错误"),
            ]:
                connection.execute(
                    self.attempts.insert().values(
                        batch_type=domain,
                        instance_id=resume_id,
                        attempt_no=attempt,
                        status=4,
                        failure_reason=reason,
                    )
                )
        (item,) = self.service.batch(batch.id).items
        self.assertEqual(item.status, ResumeStatus.FAILED)
        self.assertEqual(item.error_message, "无效简历，文件内容为发票")

    def test_retry_uses_recorded_matching_setting_when_omitted(self):
        files = (("first.txt", b"first"), ("second.txt", b"second"))
        default_params = self.params
        self.params = default_params.model_copy(
            update={"identity_match_allowed": False}
        )

        def first_attempt(connection, **values):
            if values["file_name"] == "second.txt":
                raise SQLAlchemyError()
            return self.register_document(connection, **values)

        self.register.side_effect = first_attempt
        with self.assertLogs("app.services.resume.intake", level="WARNING"):
            original = self.upload(*files)
        self.assertEqual(original.accepted_count, 1)

        self.params = default_params
        self.register.side_effect = self.register_document
        replay = self.upload(*files)
        self.assertEqual(replay.accepted_count, 2)
        self.assertTrue(replay.items[0].replayed)
        self.assertIs(self.register.call_args.kwargs["identity_match_allowed"], False)

        self.params = default_params.model_copy(update={"identity_match_allowed": True})
        with self.assertRaises(BusinessError) as error:
            self.upload(*files)
        self.assertEqual(error.exception.code, ErrorCode.RESUME_BATCH_CONFLICT)

    def test_rejected_only_batch_has_no_history_id(self):
        result = self.upload(("empty.txt", b""))
        self.assertIsNone(result.id)
        self.assertEqual(result.items[0].error_code, "EMPTY_FILE")
        self.store.put.assert_not_called()
        self.assertEqual(self.service.batches(PageRequest()).total, 0)

    def test_failed_registration_removes_object_and_reports_file_error(self):
        self.register.side_effect = SQLAlchemyError()
        with self.assertLogs("app.services.resume.intake", level="WARNING"):
            result = self.upload(("file.txt", b"valid"))
        self.assertIsNone(result.id)
        self.assertEqual(result.items[0].error_code, "UPLOAD_INTERRUPTED")
        self.store.delete.assert_called_once_with(self.store.put.call_args.args[0])

    def test_recovery_preserves_registered_and_recent_objects(self):
        result = self.upload(("file.txt", b"valid"))
        self.assertIsNotNone(result.id)
        registered_key = self.store.put.call_args.args[0]
        prefix = registered_key.rsplit("/", 1)[0] + "/upload-"
        abandoned_key = prefix + "b" * 64
        recent_key = prefix + "c" * 64
        today = datetime.now(UTC)
        self.store.list_resume_objects.return_value = iter(
            (
                (registered_key, today - timedelta(hours=1)),
                (abandoned_key, today - timedelta(hours=1)),
                (recent_key, today),
            )
        )
        with patch(
            "app.services.resume.intake.database_lock", return_value=nullcontext(True)
        ):
            self.assertEqual(
                self.service.recover_intake(10, 1800), {"cleaned": 1, "errors": 0}
            )
        self.store.delete.assert_called_once_with(abandoned_key)
