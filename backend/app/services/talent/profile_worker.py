"""XXL-JOB entry that freezes, generates and publishes portraits in one pass."""

from collections import Counter
from dataclasses import dataclass
from datetime import date, datetime
from logging import getLogger

from sqlalchemy import Engine, and_, or_, select, update
from sqlalchemy.exc import DBAPIError

from app.common.constants.talent_constants import (
    PROFILE_GENERATOR_VERSION as GENERATOR_VERSION,
)
from app.common.enums.talent_enums import ProfileState, RiskStatus
from app.common.util.database_util import database_lock, database_now, one
from app.dao.system import write_operation_log
from app.dao.talent_construction import lock_talents
from app.dao.talent_profile import (
    freeze_inputs,
    input_digest,
    source_manifest,
    validate_evidence,
)
from app.models.talent import talent_profile as profile
from app.services.resume.portrait_mapping import PortraitTerm, sync_portrait_mappings
from app.services.talent.profile_career import career_metrics
from app.services.talent.profile_dimensions import generate_dimensions
from app.services.talent.profile_facts import write_facts
from app.services.talent.profile_findings import summarize

logger = getLogger(__name__)

_PENDING = (ProfileState.PENDING, ProfileState.UPDATE_PENDING)
_VERDICTS = {
    "triggered": RiskStatus.TRIGGERED,
    "not_triggered": RiskStatus.NOT_TRIGGERED,
    "insufficient": RiskStatus.INSUFFICIENT,
}


def build_digest(inputs: dict, assessed_at: datetime) -> bytes:
    return input_digest(
        {
            "generator": GENERATOR_VERSION,
            "assessment_date": assessed_at.date().isoformat(),
            "inputs": inputs,
        }
    )


@dataclass(frozen=True)
class _Staged:
    """One eligible input, frozen under the owner's lock and not yet published."""

    owner: int
    inputs: dict
    digest: bytes
    assessed_at: datetime


def _needs_upgrade(row):
    return row["state"] == ProfileState.AVAILABLE and (
        row["source_manifest"] is None or row["generator_version"] != GENERATOR_VERSION
    )


def _lock_profile(connection, owner):
    # Read candidates on a separate connection first. Lock the owner before the
    # first consistent read, so a waiter observes the preceding writer's commit.
    lock_talents(connection, [owner])
    return one(
        connection,
        select(profile)
        .where(profile.c.talent_id == owner, profile.c.is_deleted == 0)
        .with_for_update(),
    )


def _change_profile(connection, owner, actor, state, **values):
    connection.execute(
        update(profile)
        .where(profile.c.talent_id == owner, profile.c.is_deleted == 0)
        .values(
            state=state,
            updated_by=actor,
            **({"failure_code": None, "failure_reason": None} | values),
        )
    )


def _invalid(dimensions: dict) -> bool:
    return any(
        not isinstance(items, list)
        or any(
            not isinstance(item, dict)
            or not isinstance(item.get("label"), str)
            or not isinstance(item.get("detail"), str)
            for item in items
        )
        for items in dimensions.values()
    )


class ProfileWorker:
    def __init__(self, engine: Engine, actor: str):
        self.engine = engine.execution_options(isolation_level="REPEATABLE READ")
        self.actor = actor

    def _stage(self, owner) -> tuple[str, _Staged | None]:
        """Freeze the eligible input under the owner's lock. Nothing is persisted."""
        with self.engine.begin() as c:
            row = _lock_profile(c, owner)
            if row is None:
                return "skipped", None
            if row["state"] not in _PENDING and not _needs_upgrade(row):
                return "skipped", None
            inputs = freeze_inputs(c, owner)
            if inputs is None:
                _change_profile(c, owner, self.actor, ProfileState.WITHDRAWN)
                return "withdrawn", None
            assessed_at = database_now(c)
            staged = _Staged(
                owner, inputs, build_digest(inputs, assessed_at), assessed_at
            )
            return "staged", staged

    def _generate(self, staged: _Staged) -> dict:
        """Run independent dimensions on one snapshot before opening the publish transaction."""
        dimensions = generate_dimensions(
            staged.inputs, staged.assessed_at, parallel=True
        )
        if _invalid(dimensions):
            raise ValueError("画像构建结果不完整")
        validate_evidence(staged.inputs, dimensions)
        summary = summarize(staged.inputs, dimensions, staged.assessed_at)
        return {"dimensions": dimensions, "summary": summary}

    def _fail(self, staged: _Staged, code: str, reason: str) -> str:
        with self.engine.begin() as c:
            row = _lock_profile(c, staged.owner)
            if row is None or (
                row["state"] not in _PENDING and not _needs_upgrade(row)
            ):
                return "skipped"
            fresh = freeze_inputs(c, staged.owner)
            if fresh is None:
                _change_profile(c, staged.owner, self.actor, ProfileState.WITHDRAWN)
                return "withdrawn"
            if build_digest(fresh, staged.assessed_at) != staged.digest:
                return "skipped"
            _change_profile(
                c,
                staged.owner,
                self.actor,
                ProfileState.FAILED,
                failure_code=code,
                failure_reason=reason,
            )
            write_operation_log(
                c,
                "talent",
                staged.owner,
                action="人才画像生成失败",
                reason=reason,
                actor=self.actor,
            )
            return "failed"

    def _publish(self, staged: _Staged, result: dict) -> str:
        """Replace the typed facts and the profile pointer in one transaction."""
        with self.engine.begin() as c:
            row = _lock_profile(c, staged.owner)
            if row is None or (
                row["state"] not in _PENDING and not _needs_upgrade(row)
            ):
                return "skipped"
            fresh = freeze_inputs(c, staged.owner)
            if fresh is None:
                _change_profile(c, staged.owner, self.actor, ProfileState.WITHDRAWN)
                return "withdrawn"
            if build_digest(fresh, staged.assessed_at) != staged.digest:
                # The sources changed after staging. A later sweep starts from the new input.
                return "skipped"
            if (
                row["input_digest"] == staged.digest
                and row["source_manifest"] is not None
            ):
                # Same frozen input and already published: nothing to replace.
                _change_profile(c, staged.owner, self.actor, ProfileState.AVAILABLE)
                return "reused"
            sync_portrait_mappings(
                c,
                staged.owner,
                [PortraitTerm(**term) for term in fresh["portrait_terms"]],
                fresh["portrait_references"],
                self.actor,
            )
            dimensions, summary = result["dimensions"], result["summary"]
            write_facts(c, staged.inputs, dimensions, summary, self.actor)
            assessment = summary["risk_assessment"]
            version = row["profile_version"] + 1
            _change_profile(
                c,
                staged.owner,
                self.actor,
                ProfileState.AVAILABLE,
                profile_version=version,
                input_digest=staged.digest,
                generator_version=GENERATOR_VERSION,
                resume_primary_id=staged.inputs["primary_resume_id"],
                generated_at=database_now(c),
                assessed_at=staged.assessed_at,
                source_manifest=source_manifest(staged.inputs, dimensions),
                **career_metrics(staged.inputs, summary, staged.assessed_at.date()),
                summary_text=summary["summary_text"],
                risk_rule_version=assessment["rule_version"],
                risk_assessed_on=date.fromisoformat(assessment["assessed_on"]),
                **{
                    f"risk_{check['key']}": _VERDICTS[check["status"]]
                    for check in assessment["checks"]
                },
            )
            write_operation_log(
                c,
                "talent",
                staged.owner,
                action="发布人才画像",
                reason=f"画像第 {version} 版，采用 {len(staged.inputs['sources'])} 份有效简历",
                actor=self.actor,
            )
            return "published"

    def build(self, limit: int) -> dict[str, int]:
        """Publish up to `limit` queued portraits; each one succeeds or fails as a whole."""
        counts = Counter(
            dict.fromkeys(
                ("published", "reused", "withdrawn", "failed", "skipped", "errors"), 0
            )
        )
        # One builder at a time; a second executor would only repeat frozen inputs.
        with database_lock(self.engine, "portrait-build") as acquired:
            if not acquired:
                counts["skipped"] += 1
                return dict(counts)
            with self.engine.connect() as c:
                owners = c.scalars(
                    select(profile.c.talent_id)
                    .where(
                        profile.c.is_deleted == 0,
                        # Already published portraits upgrade once when the rule version changes.
                        or_(
                            profile.c.state.in_(_PENDING),
                            and_(
                                profile.c.state == ProfileState.AVAILABLE,
                                or_(
                                    profile.c.source_manifest.is_(None),
                                    profile.c.generator_version.is_(None),
                                    profile.c.generator_version != GENERATOR_VERSION,
                                ),
                            ),
                        ),
                    )
                    .order_by(profile.c.talent_id)
                    .limit(limit)
                ).all()
            for owner in owners:
                try:
                    outcome, staged = self._stage(owner)
                    if staged is None:
                        counts[outcome] += 1
                        continue
                    try:
                        result = self._generate(staged)
                    except ValueError:
                        outcome = self._fail(
                            staged, "INVALID_DIMENSIONS", "画像构建结果或证据不完整"
                        )
                        counts[outcome] += 1
                        continue
                    except Exception:  # One résumé must not stop the batch.
                        logger.exception(
                            "Portrait generation failed talent_id=%s", owner
                        )
                        self._fail(staged, "PORTRAIT_GENERATION_FAILED", "画像生成失败")
                        counts[outcome] += 1
                        continue
                    counts[self._publish(staged, result)] += 1
                except DBAPIError:
                    # Any failed statement rolled back that talent alone; a later sweep retries it.
                    logger.exception("Portrait build failed talent_id=%s", owner)
                    counts["errors"] += 1
        return dict(counts)
