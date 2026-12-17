"""Capture safe failures and scope summaries to the current source versions."""

from contextlib import nullcontext
from datetime import UTC, datetime, timedelta
from time import monotonic
from types import SimpleNamespace
from unittest import TestCase
from unittest.mock import MagicMock, patch

import httpx
from sqlalchemy import create_engine, literal, select, union_all

from app.dao.knowledge.automatic_review import receipt_rows, summarize
from app.models.knowledge import ops_kb_mapping_review_event as audit
from app.services.knowledge import operations
from app.services.knowledge.operations import _failure_code


class AutomaticReviewReceiptTests(TestCase):
    def test_provider_status_does_not_leak_headers_url_or_body(self):
        request = httpx.Request(
            "POST", "https://example.invalid/private?token=NOT_FOR_LOGS"
        )
        response = httpx.Response(429, request=request, text="NOT_FOR_LOGS")
        try:
            response.raise_for_status()
        except httpx.HTTPStatusError as exc:
            self.assertEqual(_failure_code(exc), ("request_http", 429))
        self.assertEqual(
            _failure_code(httpx.ReadTimeout("NOT_FOR_LOGS")), ("request_timeout", None)
        )
        self.assertEqual(
            _failure_code(ValueError("NOT_FOR_LOGS")), ("processing_error", None)
        )

    def test_receipt_scope_no_leak_and_groups_can_have_different_outcomes(self):
        engine = create_engine("sqlite://")
        self.addCleanup(engine.dispose)
        with engine.begin() as conn:
            conn.exec_driver_sql(
                "CREATE TABLE ops_kb_mapping_review_event (id INTEGER PRIMARY KEY, "
                "subject_type TEXT, request_key TEXT, request_hash TEXT, catalog TEXT, "
                "action TEXT, reason TEXT, result JSON, decision_source TEXT, "
                "decision_scope TEXT, target_reference TEXT, created_by TEXT)"
            )
            conn.exec_driver_sql(
                "CREATE TABLE resume_archive_state (resume_id INT, confirmed_at TEXT, revision INT,"
                " manual_profile_protection JSON)"
            )
            conn.exec_driver_sql(
                """INSERT INTO resume_archive_state VALUES (1,'2026-12-17',1,'{"protected":true}')"""
            )
            conn.exec_driver_sql(
                "CREATE TABLE talent_portrait (id INT, talent_id INT, profile_version INT, is_deleted INT, state INT)"
            )
            at = datetime(2026, 12, 17, tzinfo=UTC)
            term = SimpleNamespace(
                catalog="skill",
                label="NOT_FOR_LOGS",
                rows=tuple(
                    SimpleNamespace(
                        id=i,
                        hash="v1",
                        version="generation-1",
                        status="pending" if i < 5 else "manual",
                        context="NOT_FOR_LOGS",
                    )
                    for i in range(1, 6)
                ),
            )
            records = list(
                receipt_rows(
                    term,
                    code="request_http",
                    attempted_at=at,
                    retry_at=at + timedelta(minutes=10),
                    http_status=429,
                )
            )
            self.assertEqual(len(records), 4)
            self.assertEqual(records[0]["target_reference"], "occ:1")
            self.assertNotIn("NOT_FOR_LOGS", repr(records))
            conn.execute(audit.insert(), records)

            def member(id_, hash_, subject, path, resume_id, version="generation-1"):
                return select(
                    *[
                        literal(value).label(key)
                        for key, value in {
                            "display_id": 99,
                            "id": id_,
                            "catalog": "skill",
                            "source_hash": hash_,
                            "subject_type": subject,
                            "path": path,
                            "resume_id": resume_id,
                            "subject_id": resume_id,
                            "job_version": version,
                            "mention_version": version,
                        }.items()
                    ]
                )

            result = summarize(
                conn,
                union_all(
                    member(1, "v1", "job", "title", 1),
                    member(2, "v2", "job", "title", 1),
                    member(3, "v1", "resume", "summary", 1),
                    member(4, "v1", "job", "title", 1),
                    member(5, "v1", "job", "title", 1),
                    member(1, "v1", "job", "title", 1, "reparsed-generation"),
                ),
            )
            by_code = {item["code"]: item for item in result[99]}
            self.assertEqual(
                {code: item["count"] for code, item in by_code.items()},
                {"request_http": 2, "not_recorded": 3, "protected": 1},
            )
            self.assertEqual(by_code["request_http"]["httpStatus"], 429)
            self.assertEqual(
                by_code["request_http"]["retryAt"], "2026-12-17T00:10:00+00:00"
            )
            self.assertIsNone(by_code["protected"]["httpStatus"])
            self.assertIsNone(by_code["not_recorded"]["attemptedAt"])

    def test_backoff_does_not_overwrite_receipt_and_final_failure_is_recorded(self):
        engine = MagicMock()
        engine.url.database = "isolated"
        settings = SimpleNamespace(
            knowledge_governance_mode="live", knowledge_review_concurrency=1
        )
        row = SimpleNamespace(id=1, hash="hash", version="v1", status="pending")
        term = SimpleNamespace(
            fingerprint="synthetic-fingerprint", catalog="skill", rows=(row,)
        )
        request = httpx.Request("POST", "https://example.invalid")
        error = httpx.HTTPStatusError(
            "private response",
            request=request,
            response=httpx.Response(503, request=request),
        )
        with (
            patch.object(operations, "database_lock", return_value=nullcontext(True)),
            patch.object(operations, "discover", return_value=[term]),
            patch.object(operations, "current_lexicon_version", return_value=1),
            patch.object(operations, "CatalogIndex"),
            patch.object(operations, "role_reader"),
            patch.object(operations, "decide", side_effect=error) as judge,
            patch.object(operations, "save") as save,
            patch.object(
                operations,
                "_retry",
                {("isolated", term.fingerprint): (1, monotonic() + 300)},
            ),
        ):
            self.assertEqual(
                operations.review(engine, settings), {"available": 1, "selected": 0}
            )
            judge.assert_not_called()
            save.assert_not_called()
            result = operations.review(engine, settings, terms=("synthetic",))
            self.assertEqual(result["retry"], 1)
            self.assertEqual(judge.call_count, 2)
            save.assert_called_once()
            records = save.call_args.args[1]
            self.assertEqual(len(records), 1)
            self.assertEqual(records[0]["result"]["httpStatus"], 503)
            self.assertEqual(records[0]["result"]["sourceVersion"], "v1")
            self.assertIsNotNone(records[0]["result"]["retryAt"])
            self.assertNotIn("private response", repr(records))
