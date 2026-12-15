"""Collect actual timestamps and model usage for each resume processing stage."""

from collections.abc import Iterator
from contextlib import contextmanager
from contextvars import ContextVar
from datetime import datetime

from app.common.constants.database_constants import DATABASE_TIME_ZONE
from app.schemas.resume.parsing import ParseStageConsumption

_current_stage: ContextVar[ParseStageConsumption | None] = ContextVar(
    "resume_consumption_stage", default=None
)


@contextmanager
def measure_stage(stage: ParseStageConsumption) -> Iterator[None]:
    stage.started_at = datetime.now(DATABASE_TIME_ZONE)
    token = _current_stage.set(stage)
    try:
        yield
    finally:
        stage.finished_at = datetime.now(DATABASE_TIME_ZONE)
        _current_stage.reset(token)


def _token_count(value: object) -> int | None:
    return value if type(value) is int and value >= 0 else None


def _sum_known(left: int | None, right: int | None) -> int | None:
    return left + right if left is not None and right is not None else None


def record_model_usage(usage: object) -> None:
    stage = _current_stage.get()
    if stage is None:
        return
    fields = usage if isinstance(usage, dict) else {}
    prompt = _token_count(fields.get("prompt_tokens", fields.get("input_tokens")))
    completion = _token_count(
        fields.get("completion_tokens", fields.get("output_tokens"))
    )
    total = _token_count(fields.get("total_tokens"))
    if total is None:
        total = _sum_known(prompt, completion)
    stage.input_tokens = _sum_known(stage.input_tokens, prompt)
    stage.output_tokens = _sum_known(stage.output_tokens, completion)
    stage.total_tokens = _sum_known(stage.total_tokens, total)
