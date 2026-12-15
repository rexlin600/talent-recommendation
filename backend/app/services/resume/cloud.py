"""Aliyun Model Studio parsing and task-scoped temporary file cleanup."""

import base64
import json
import re
from collections.abc import Mapping
from hashlib import sha256
from logging import INFO, WARNING, getLogger
from time import monotonic, sleep, time
from typing import Any
from urllib.parse import quote
from uuid import uuid4

import httpx
from sqlalchemy import Engine, select

from app.common.constants.resume_cloud_constants import (
    CLEANUP_BUDGET_SECONDS,
    DOCUMENT_POLL_DELAYS,
    DOCUMENT_RETRY_STATUSES,
    FILE_LIST_MAX_PAGES,
    FILE_LIST_PAGE_SIZE,
    INLINE_CLEANUP_BUDGET_SECONDS,
    INLINE_CLEANUP_RETRY_DELAYS,
    LEASE_WRITEBACK_RESERVE_SECONDS,
    MAX_JSON_BYTES,
    RECONCILIATION_GRACE,
    TERMINAL_PARSE_STATUSES,
)
from app.common.enums.resume_enums import ParseStatus
from app.common.util.cloud_file_util import validate_cloud_file_id
from app.common.util.database_util import database_now
from app.core.config import Settings
from app.core.task.job_logging import log_job_step
from app.exception.resume_errors import CloudError
from app.models.parsing import ParseBatchType
from app.models.resume import resume_parse_task
from app.prompts.resume import mapping_system_instruction, read_prompt
from app.services.knowledge.metering import provider_call
from app.services.resume.cloud_diagnostics import (
    RequestTimings,
    error_request_id,
    provider_id,
    provider_processing_ms,
)
from app.services.resume.parse_consumption import record_model_usage

logger = getLogger(__name__)


class CloudResume:
    _file_scope = "resume"
    _parse_task = resume_parse_task
    _batch_type = ParseBatchType.RESUME
    _running_status = ParseStatus.RUNNING
    _terminal_statuses = TERMINAL_PARSE_STATUSES

    def __init__(
        self,
        settings: Settings,
        engine: Engine,
        *,
        transport: httpx.BaseTransport | None = None,
    ) -> None:
        self.settings = settings
        self.engine = engine
        self.transport = transport
        db = engine.url
        identity = (
            db.host,
            db.port,
            db.database,
            settings.object_store_bucket,
            settings.resume_object_prefix,
        )
        namespace = sha256(repr(identity).encode()).hexdigest()[:24]
        self._file_prefix = f"{self._file_scope}-{namespace}-"
        self._file_name = re.compile(
            rf"{self._file_prefix}([1-9][0-9]{{0,18}})-([0-9]{{10}})-[0-9a-f]{{32}}\.[a-zA-Z0-9]{{1,12}}"
        )

    def _client(self) -> httpx.Client:
        if self.settings.dashscope_api_key is None:
            raise CloudError("CLOUD_CONFIGURATION")
        return httpx.Client(
            base_url=self.settings.dashscope_compatible_base_url.rstrip("/") + "/",
            headers={
                "Authorization": f"Bearer {self.settings.dashscope_api_key.get_secret_value()}"
            },
            follow_redirects=False,
            trust_env=False,
            transport=self.transport,
        )

    def _deadline(self, task_id: int, *, resume_id: int | None = None) -> float:
        task = self._parse_task.c
        query = select(task.lease_expire_at).where(
            task.id == task_id,
            task.batch_type == self._batch_type,
            task.status == self._running_status,
            task.is_deleted == 0,
        )
        if resume_id is not None:
            query = query.where(task.resume_id == resume_id)
        with self.engine.connect() as connection:
            lease = connection.scalar(query)
            now = database_now(connection)
        if lease is None or lease <= now:
            raise CloudError("CLOUD_LEASE_ENDED")
        return monotonic() + max(
            0.0, (lease - now).total_seconds() - LEASE_WRITEBACK_RESERVE_SECONDS
        )

    def _request(
        self,
        client: httpx.Client,
        deadline: float,
        method: str,
        path: str,
        *,
        task_id: int | None = None,
        operation: str | None = None,
        **kwargs: Any,
    ) -> dict[str, Any]:
        started = monotonic()
        remaining = deadline - started
        request_timeout = self.settings.resume_cloud_timeout_seconds
        if request_timeout is None:
            request_timeout = max(120.0, self.settings.dashscope_timeout_seconds)
        timeout = max(0, min(request_timeout, remaining))
        timings = RequestTimings()
        status = None
        request_id = None
        processing_ms = None
        timeout_phase = None
        transport_error = None
        outcome = "internal_error"
        try:
            if remaining <= 0:
                outcome, timeout_phase = "lease_timeout", "before_request"
                raise CloudError("CLOUD_TIMEOUT", transient=True)
            if operation is not None:
                kwargs["extensions"] = {"trace": timings.observe}
            with client.stream(method, path, timeout=timeout, **kwargs) as response:
                status = response.status_code
                if operation is not None:
                    request_id = provider_id(
                        response.headers.get("x-request-id")
                    ) or provider_id(response.headers.get("x-dashscope-request-id"))
                    processing_ms = provider_processing_ms(response.headers)
                    if request_id is None and not response.is_success:
                        request_id = error_request_id(response, deadline)
                if status == 408:
                    outcome = "provider_timeout"
                    raise CloudError("CLOUD_TIMEOUT", transient=True, status=status)
                if status == 429 or status >= 500:
                    outcome = "provider_busy"
                    raise CloudError("CLOUD_BUSY", transient=True, status=status)
                if not response.is_success:
                    outcome = "provider_rejected"
                    raise CloudError("CLOUD_REJECTED", status=status)
                chunks = bytearray()
                for chunk in response.iter_bytes():
                    if monotonic() >= deadline:
                        outcome, timeout_phase = "lease_timeout", "read_body"
                        raise CloudError("CLOUD_TIMEOUT", transient=True)
                    if len(chunks) + len(chunk) > MAX_JSON_BYTES:
                        outcome = "invalid_response"
                        raise CloudError("CLOUD_BAD_RESPONSE")
                    chunks.extend(chunk)
            try:
                payload = json.loads(chunks)
            except (ValueError, RecursionError):
                outcome = "invalid_response"
                raise CloudError("CLOUD_BAD_RESPONSE") from None
            if not isinstance(payload, dict):
                outcome = "invalid_response"
                raise CloudError("CLOUD_BAD_RESPONSE")
            if operation is not None and request_id is None:
                request_id = provider_id(payload.get("request_id"))
            outcome = "success"
            return payload
        except httpx.TimeoutException as error:
            outcome = "client_timeout"
            timeout_phase = timings.timeout_phase(
                error, has_response=status is not None
            )
            transport_error = type(error).__name__
            raise CloudError("CLOUD_TIMEOUT", transient=True) from None
        except httpx.HTTPError as error:
            outcome = "transport_error"
            transport_error = type(error).__name__
            raise CloudError("CLOUD_BUSY", transient=True) from None
        finally:
            if operation is not None:
                elapsed_ms = round((monotonic() - started) * 1000)
                logger.log(
                    INFO if outcome == "success" else WARNING,
                    f"Bailian {self._file_scope} request task_id=%s operation=%s outcome=%s "
                    "http_status=%s timeout_phase=%s transport_error=%s "
                    "elapsed_ms=%d timeout_ms=%d lease_remaining_ms=%d "
                    "connect_ms=%s tls_ms=%s send_ms=%s wait_headers_ms=%s read_body_ms=%s "
                    "provider_request_id=%s provider_processing_ms=%s",
                    task_id,
                    operation,
                    outcome,
                    status if status is not None else "-",
                    timeout_phase or "-",
                    transport_error or "-",
                    elapsed_ms,
                    round(timeout * 1000),
                    round(max(0, remaining) * 1000),
                    timings.milliseconds("connect"),
                    timings.milliseconds("tls"),
                    timings.milliseconds("send"),
                    timings.milliseconds("wait_headers"),
                    timings.milliseconds("read_body"),
                    request_id or "-",
                    processing_ms or "-",
                )
                log_job_step(
                    f"Bailian {self._file_scope} request task_id=%s operation=%s outcome=%s "
                    "http_status=%s elapsed_ms=%d",
                    task_id,
                    operation,
                    outcome,
                    status if status is not None else "-",
                    elapsed_ms,
                )

    def _chat(
        self,
        client: httpx.Client,
        deadline: float,
        model: str,
        messages: list[dict[str, Any]],
        *,
        task_id: int,
        operation: str,
        max_tokens: int,
        json_mode: bool = False,
    ) -> tuple[str, bool]:
        payload: dict[str, Any] = {
            "model": model,
            "messages": messages,
            "max_tokens": max_tokens,
            "stream": False,
        }
        if json_mode:
            payload.update(
                response_format={"type": "json_object"},
                temperature=self.settings.resume_mapping_temperature,
                enable_thinking=self.settings.resume_mapping_enable_thinking,
            )
        result = None
        try:
            with provider_call(self._file_scope, operation, model) as stats:
                result = self._request(
                    client,
                    deadline,
                    "POST",
                    "chat/completions",
                    task_id=task_id,
                    operation=operation,
                    json=payload,
                )
                stats["usage"] = result.get("usage") if result else None
        finally:
            record_model_usage(result.get("usage") if result else None)
        try:
            choice = result["choices"][0]
            content = choice["message"]["content"]
            if not isinstance(content, str):
                raise TypeError
        except (IndexError, KeyError, TypeError):
            raise CloudError("CLOUD_BAD_RESPONSE") from None
        return content, choice.get("finish_reason") == "length"

    def vision(self, task_id: int, blob: bytes, mime: str) -> tuple[str, bool]:
        deadline = self._deadline(task_id)
        encoded = base64.b64encode(blob).decode("ascii")
        with self._client() as client:
            return self._chat(
                client,
                deadline,
                self.settings.resume_vision_model,
                [
                    {
                        "role": "user",
                        "content": [
                            {
                                "type": "image_url",
                                "image_url": {"url": f"data:{mime};base64,{encoded}"},
                            },
                            {"type": "text", "text": self._vision_prompt()},
                        ],
                    }
                ],
                task_id=task_id,
                operation="vision",
                max_tokens=self.settings.resume_vision_max_tokens,
            )

    def _vision_prompt(self) -> str:
        return read_prompt("parse_visual")

    def mapping(
        self,
        task_id: int,
        instruction: str,
        source: str,
        *,
        repair: bool = False,
        layout: list[str] | None = None,
        evidence_only: bool = False,
    ) -> tuple[str, bool]:
        deadline = self._deadline(task_id)
        document = {"sourceText": source}
        if layout:
            document["layoutText"] = "\n".join(layout)
        with self._client() as client:
            return self._chat(
                client,
                deadline,
                self.settings.resume_mapping_model,
                [
                    {
                        "role": "system",
                        "content": (
                            instruction
                            if evidence_only
                            else mapping_system_instruction(instruction, repair=repair)
                        ),
                    },
                    {
                        "role": "user",
                        "content": json.dumps(document, ensure_ascii=False),
                    },
                ],
                task_id=task_id,
                operation="mapping_repair" if repair else "mapping",
                max_tokens=self.settings.resume_mapping_max_tokens,
                json_mode=True,
            )

    def document(
        self, record: Mapping[str, Any], task_id: int, blob: bytes, suffix: str
    ) -> tuple[str, bool]:
        return self._document(task_id, blob, suffix, resume_id=int(record["id"]))

    def _document(
        self, task_id: int, blob: bytes, suffix: str, *, resume_id: int | None = None
    ) -> tuple[str, bool]:
        deadline = self._deadline(task_id, resume_id=resume_id)
        remote_name = (
            f"{self._file_prefix}{task_id}-{int(time())}-{uuid4().hex}.{suffix}"
        )
        remote_id = None
        with self._client() as client:
            try:
                payload = self._request(
                    client,
                    deadline,
                    "POST",
                    "files",
                    task_id=task_id,
                    operation="document_upload",
                    data={"purpose": "file-extract"},
                    files={"file": (remote_name, blob, "application/octet-stream")},
                )
                remote_id = validate_cloud_file_id(payload.get("id"))
                return self._transcribe_document(client, deadline, remote_id, task_id)
            finally:
                self._cleanup_upload(client, remote_name, remote_id, task_id=task_id)

    def _transcribe_document(
        self, client: httpx.Client, deadline: float, remote_id: str, task_id: int
    ) -> tuple[str, bool]:
        last_transient_error = None
        for wait in (*DOCUMENT_POLL_DELAYS, None):
            status = self._request(
                client,
                deadline,
                "GET",
                f"files/{quote(remote_id, safe='')}",
                task_id=task_id,
                operation="document_status",
            ).get("status")
            if status == "error":
                raise CloudError("CLOUD_REJECTED")
            if status == "processed":
                try:
                    return self._chat(
                        client,
                        deadline,
                        self.settings.resume_document_model,
                        [
                            {"role": "system", "content": self._document_prompt()},
                            {"role": "system", "content": f"fileid://{remote_id}"},
                            {
                                "role": "user",
                                "content": self._document_instruction(),
                            },
                        ],
                        task_id=task_id,
                        operation="document_transcription",
                        max_tokens=self.settings.resume_document_max_tokens,
                    )
                except CloudError as error:
                    if error.transient:
                        last_transient_error = error
                    elif error.status not in DOCUMENT_RETRY_STATUSES:
                        raise
            if wait is None or monotonic() + wait >= deadline:
                break
            sleep(wait)
        if last_transient_error is not None:
            raise last_transient_error
        raise CloudError("CLOUD_FILE_NOT_READY", transient=True)

    def _document_prompt(self) -> str:
        return read_prompt("parse_file")

    def _document_instruction(self) -> str:
        return "请转写本次附带简历文档的可读原文。"

    def _file_pages(self, client: httpx.Client, deadline: float):
        cursor = None
        for _ in range(FILE_LIST_MAX_PAGES):
            params: dict[str, str | int] = {
                "purpose": "file-extract",
                "limit": FILE_LIST_PAGE_SIZE,
            }
            if cursor is not None:
                params["after"] = cursor
            response = self._request(client, deadline, "GET", "files", params=params)
            rows = response.get("data")
            more = response.get("has_more")
            if not isinstance(rows, list) or not isinstance(more, bool):
                raise CloudError("CLOUD_BAD_RESPONSE")
            if any(not isinstance(row, dict) for row in rows):
                raise CloudError("CLOUD_BAD_RESPONSE")
            yield rows
            if not more:
                return
            next_cursor = validate_cloud_file_id(rows[-1].get("id")) if rows else None
            if next_cursor is None or next_cursor == cursor:
                raise CloudError("CLOUD_BAD_RESPONSE")
            cursor = next_cursor
        raise CloudError("CLOUD_BAD_RESPONSE")

    def _lookup(self, client: httpx.Client, deadline: float, name: str) -> list[str]:
        return [
            validate_cloud_file_id(row.get("id"))
            for rows in self._file_pages(client, deadline)
            for row in rows
            if row.get("filename") == name and row.get("purpose") == "file-extract"
        ]

    def _cleanup_upload(
        self,
        client: httpx.Client,
        remote_name: str,
        remote_id: str | None,
        *,
        task_id: int,
    ) -> None:
        started = monotonic()
        deadline = started + INLINE_CLEANUP_BUDGET_SECONDS
        for delay in INLINE_CLEANUP_RETRY_DELAYS:
            if monotonic() + delay >= deadline:
                break
            if delay:
                sleep(delay)
            try:
                files = (
                    [remote_id]
                    if remote_id
                    else self._lookup(client, deadline, remote_name)
                )
                for file_id in files:
                    self._delete(client, deadline, file_id)
                if files:
                    log_job_step(
                        f"Bailian {self._file_scope} upload cleanup task_id=%d "
                        "operation=document_delete outcome=success elapsed_ms=%d",
                        task_id,
                        round((monotonic() - started) * 1000),
                    )
                    return
            except CloudError:
                continue
        logger.warning("解析临时文件可能尚未清除，等待定时复核")
        log_job_step(
            f"Bailian {self._file_scope} upload cleanup task_id=%d "
            "operation=document_delete outcome=deferred elapsed_ms=%d",
            task_id,
            round((monotonic() - started) * 1000),
        )

    def _delete(self, client: httpx.Client, deadline: float, remote_id: str) -> None:
        try:
            result = self._request(
                client, deadline, "DELETE", f"files/{quote(remote_id, safe='')}"
            )
        except CloudError as error:
            if error.status == 404:
                return
            raise
        if result.get("deleted") is not True:
            raise CloudError("CLOUD_BAD_RESPONSE")

    def cleanup(self, limit: int) -> dict[str, int]:
        counts = {"deleted": 0, "deferred": 0}
        if self.settings.dashscope_api_key is None:
            log_job_step("Cloud file cleanup skipped: API key is not configured")
            return counts
        deadline = monotonic() + CLEANUP_BUDGET_SECONDS
        grace_seconds = RECONCILIATION_GRACE.total_seconds()
        cutoff = time() - grace_seconds
        log_job_step(
            "Cloud file cleanup listing files limit=%d grace_seconds=%d",
            limit,
            grace_seconds,
        )
        ready = []
        scanned = matched = 0
        with self._client() as client:
            try:
                for rows in self._file_pages(client, deadline):
                    scanned += len(rows)
                    candidates = {}
                    for row in rows:
                        name = row.get("filename")
                        if (
                            not isinstance(name, str)
                            or row.get("purpose") != "file-extract"
                        ):
                            continue
                        match = self._file_name.fullmatch(name)
                        if match and int(match[2]) <= cutoff and int(match[1]) < 2**63:
                            remote_id = validate_cloud_file_id(row.get("id"))
                            candidates[remote_id] = int(match[1])
                    matched += len(candidates)
                    active = self._active_tasks(set(candidates.values()))
                    ready.extend(
                        remote_id
                        for remote_id, task_id in candidates.items()
                        if task_id not in active
                    )
                    if len(ready) >= limit:
                        break
            except CloudError:
                logger.warning("暂未完成百炼解析临时文件复核")
                counts["deferred"] += 1
                log_job_step("Cloud file cleanup scan incomplete")
            selected = ready[:limit]
            log_job_step(
                "Cloud file cleanup filtered files scanned=%d matching_age_and_scope=%d "
                "protected_by_lease=%d selected_for_delete=%d",
                scanned,
                matched,
                matched - len(ready),
                len(selected),
            )
            for remote_id in selected:
                try:
                    self._delete(client, deadline, remote_id)
                except CloudError:
                    counts["deferred"] += 1
                else:
                    counts["deleted"] += 1
        return counts

    def _active_tasks(self, ids: set[int]) -> set[int]:
        if not ids:
            return set()
        task = self._parse_task.c
        with self.engine.connect() as connection:
            now = database_now(connection)
            return set(
                connection.scalars(
                    select(task.id).where(
                        task.id.in_(ids),
                        task.batch_type == self._batch_type,
                        task.is_deleted == 0,
                        task.status.not_in(self._terminal_statuses),
                        task.lease_expire_at > now,
                    )
                )
            )
