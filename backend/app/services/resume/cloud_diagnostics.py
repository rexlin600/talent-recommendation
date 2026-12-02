"""Allowlisted transport timing and provider metadata for resume requests."""

import json
import re
from time import monotonic
from typing import Any

import httpx

_PHASE_EVENTS = {
    "connection.connect_tcp": "connect",
    "connection.start_tls": "tls",
    **{
        f"{protocol}.{event}": phase
        for protocol in ("http11", "http2")
        for event, phase in (
            ("send_request_headers", "send"),
            ("send_request_body", "send"),
            ("receive_response_headers", "wait_headers"),
            ("receive_response_body", "read_body"),
        )
    },
}
_TIMEOUT_PHASES = (
    (httpx.ConnectTimeout, "connect"),
    (httpx.WriteTimeout, "send"),
    (httpx.PoolTimeout, "pool"),
)
_SAFE_ID = re.compile(r"[A-Za-z0-9][A-Za-z0-9_-]{0,127}")
_DURATION = re.compile(r"[0-9]{1,9}(?:\.[0-9]{1,6})?")
_SERVER_DURATION = re.compile(
    r"(?:^|,)\s*(?:processing|inference)\s*;\s*dur=([\d.]+)\s*(?:;|,|$)", re.ASCII
)
_MAX_ERROR_BODY_BYTES = 8192


def provider_id(value: Any) -> str | None:
    if (
        isinstance(value, str)
        and _SAFE_ID.fullmatch(value)
        and not value.lower().startswith(("sk-", "file-"))
    ):
        return value
    return None


def provider_processing_ms(headers: httpx.Headers) -> str | None:
    value = headers.get("openai-processing-ms", "").strip()
    if not value and (
        match := _SERVER_DURATION.search(headers.get("server-timing", ""))
    ):
        value = match[1]
    return value if _DURATION.fullmatch(value) else None


def error_request_id(response: httpx.Response, deadline: float) -> str | None:
    """Read only small JSON error metadata without waiting out the request timeout."""
    content_type = response.headers.get("content-type", "").partition(";")[0].lower()
    content_encoding = response.headers.get("content-encoding", "identity").lower()
    if content_type != "application/json" or content_encoding != "identity":
        return None
    if response.is_stream_consumed:
        body = response.content
    else:
        length = response.headers.get("content-length", "")
        remaining = min(1.0, deadline - monotonic())
        if (
            not re.fullmatch(r"[0-9]{1,4}", length)
            or int(length) > _MAX_ERROR_BODY_BYTES
            or remaining <= 0
        ):
            return None
        body = bytearray()
        read_deadline = monotonic() + remaining
        # HTTPX's transport reads the request timeout again on body iteration.
        timeouts = response.request.extensions["timeout"]
        original_read = timeouts["read"]
        timeouts["read"] = min(remaining, original_read)
        try:
            for chunk in response.iter_raw():
                if (
                    monotonic() >= read_deadline
                    or len(body) + len(chunk) > _MAX_ERROR_BODY_BYTES
                ):
                    return None
                body.extend(chunk)
        except httpx.HTTPError:
            return None
        finally:
            timeouts["read"] = original_read
    if len(body) > _MAX_ERROR_BODY_BYTES:
        return None
    try:
        payload = json.loads(body)
    except (ValueError, RecursionError):
        return None
    return provider_id(payload.get("request_id")) if isinstance(payload, dict) else None


class RequestTimings:
    def __init__(self) -> None:
        self.starts: dict[str, float] = {}
        self.durations: dict[str, float] = {}
        self.failed_phase: str | None = None

    def observe(self, event: str, _info: dict[str, Any]) -> None:
        name, _, state = event.rpartition(".")
        phase = _PHASE_EVENTS.get(name)
        if phase is None:
            return
        now = monotonic()
        if state == "started":
            self.starts[name] = now
        elif state in ("complete", "failed"):
            if (start := self.starts.pop(name, None)) is not None:
                self.durations[phase] = self.durations.get(phase, 0) + now - start
            if state == "failed":
                self.failed_phase = phase

    def milliseconds(self, phase: str) -> int | str:
        duration = self.durations.get(phase)
        return round(duration * 1000) if duration is not None else "-"

    def timeout_phase(
        self, error: httpx.TimeoutException, *, has_response: bool
    ) -> str | None:
        if self.failed_phase:
            return self.failed_phase
        for kind, phase in _TIMEOUT_PHASES:
            if isinstance(error, kind):
                return phase
        if isinstance(error, httpx.ReadTimeout):
            return "read_body" if has_response else "wait_headers"
        return None
