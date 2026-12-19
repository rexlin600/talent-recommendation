"""Infer conditions independently from the current confirmed job facts."""

import json
import logging
from time import monotonic
from uuid import uuid4

import httpx
from sqlalchemy.engine import Engine
from sqlalchemy.exc import SQLAlchemyError

from app.cli.bailian_cli import BailianClient
from app.common.util.database_util import database_now
from app.core.config import LOCAL_JOB_RULES, Settings
from app.core.search.events import search_transaction
from app.dao.job.portrait import JobPortraitDAO
from app.exception.errors import MissingSetting
from app.prompts.job import read_prompt
from app.services.job.portrait.facts import (
    InvalidPortraitOutput,
    facet_prompt_catalog,
    rule_conditions,
    validated_conditions,
)

logger = logging.getLogger(__name__)


class JobPortraitWorker:
    def __init__(self, engine: Engine, settings: Settings, generate=None):
        self.engine = engine
        self.write_engine = engine.execution_options(isolation_level="READ COMMITTED")
        self.settings = settings
        self.actor = settings.resume_actor
        self.generate = generate

    def _request(self, model, system, payload, timeout):
        if self.generate is not None:
            return self.generate(model, system, payload, timeout)
        with httpx.Client(
            timeout=timeout, follow_redirects=False, trust_env=False
        ) as http:
            # The transport also sets a per-request timeout. Keep it within this
            # portrait's own time budget, including the remaining worker lease.
            settings = self.settings.model_copy(
                update={"dashscope_timeout_seconds": timeout}
            )
            content, finish = BailianClient(settings, http).chat_json(
                [
                    {"role": "system", "content": system},
                    {"role": "user", "content": payload},
                ],
                model=model,
                max_tokens=8192,
            )
        return content if finish != "length" else None

    def _infer(self, prepared, model, deadline):
        if model == LOCAL_JOB_RULES:
            return rule_conditions(prepared)
        payload = prepared.model_text(unresolved_only=True)
        if prepared.segments and not any(json.loads(payload).values()):
            return rule_conditions(prepared)
        instruction = read_prompt("job_portrait").replace(
            "{{facet_catalog}}", facet_prompt_catalog()
        )
        for attempt in range(2):
            remaining = deadline - monotonic() - 3
            if remaining <= 0:
                raise httpx.TimeoutException("Job portrait lease elapsed")
            response = self._request(
                model,
                instruction,
                payload,
                min(self.settings.job_portrait_model_timeout_seconds, remaining),
            )
            try:
                conditions = validated_conditions(prepared, response)
            except InvalidPortraitOutput:
                if attempt == 1:
                    raise
                instruction = (
                    instruction
                    + "\n重新输出完整 JSON。逐条复查所有档案字段和 JD 片段中的条件，"
                    "按硬条件、软条件和职位标签归档。引文必须逐字取自指定片段，保留每条独立且能举证的条件。"
                )
            else:
                return conditions
        raise InvalidPortraitOutput("岗位画像模型响应不可用")

    def _finish(self, claimed, **values):
        with search_transaction(self.write_engine) as connection:
            return JobPortraitDAO(connection).finish(claimed, **values)

    def _run(self, claimed, deadline):
        with self.engine.connect() as connection:
            inputs = JobPortraitDAO(connection).inputs(claimed)
        if inputs is None:
            return self._finish(claimed, superseded=True)
        try:
            conditions = self._infer(inputs, claimed["model_version"], deadline)
        except InvalidPortraitOutput:
            return self._finish(
                claimed,
                failure_code="PORTRAIT_EVIDENCE_INVALID",
                failure_reason="模型结果缺少可核对的岗位依据，请核对档案或重试。",
            )
        except (
            httpx.HTTPError,
            MissingSetting,
            ValueError,
            TypeError,
            KeyError,
            IndexError,
        ) as error:
            logger.warning(
                "Job portrait provider failed portrait_id=%d error_type=%s",
                claimed["id"],
                type(error).__name__,
            )
            return self._finish(
                claimed,
                failure_code="PORTRAIT_PROVIDER_UNAVAILABLE",
                failure_reason="岗位画像模型暂时无法完成推理，请稍后重试。",
            )
        return self._finish(claimed, conditions=conditions)

    def dispatch(
        self,
        limit: int = 5,
        lease_seconds: int = 180,
        *,
        job_id: int | None = None,
    ) -> dict[str, int]:
        result = {
            key: 0
            for key in (
                "seeded",
                "claimed",
                "succeeded",
                "failed",
                "superseded",
                "deferred",
                "disabled",
                "unavailable",
            )
        }
        if not self.settings.job_portrait_model_enabled:
            result["disabled"] = 1
            return result
        if self.generate is None and not self.settings.job_portrait_available:
            result["unavailable"] = 1
            return result
        model = self.settings.job_portrait_model
        if job_id is None:
            with self.write_engine.begin() as connection:
                result["seeded"] = JobPortraitDAO(connection).seed_current(
                    model, self.actor, limit
                )
        for _ in range(limit):
            deadline = monotonic() + lease_seconds
            with self.write_engine.begin() as connection:
                claimed = JobPortraitDAO(connection).claim(
                    f"job-portrait-{uuid4().hex}",
                    model,
                    database_now(connection),
                    lease_seconds,
                    job_id=job_id,
                )
            if claimed is None:
                break
            result["claimed"] += 1
            try:
                outcome = self._run(claimed, deadline)
            except SQLAlchemyError as error:
                logger.warning(
                    "Job portrait write deferred portrait_id=%d error_type=%s",
                    claimed["id"],
                    type(error).__name__,
                )
                outcome = "deferred"
            result[outcome] += 1
        return result

    def recover(self, limit: int = 50, max_attempts: int = 3) -> dict[str, int]:
        with self.write_engine.begin() as connection:
            return JobPortraitDAO(connection).recover(limit, max_attempts, self.actor)
