"""XXL-JOB entry that freezes, generates and publishes portraits in one pass."""

from collections import Counter
from dataclasses import dataclass
from datetime import datetime
from logging import getLogger
from time import monotonic

from sqlalchemy import Engine, and_, func, or_, select, update
from sqlalchemy.exc import DBAPIError

from app.common.constants.talent_constants import (
    CONFIDENCE_ONLY_EXPERIENCE_CATALOGS,
)
from app.common.constants.talent_constants import (
    PROFILE_GENERATOR_VERSION as GENERATOR_VERSION,
)
from app.common.enums.talent_enums import ProfileState
from app.common.facets import FACET_VERSION
from app.common.util.database_util import database_lock, database_now, one
from app.dao.system import write_operation_log
from app.dao.talent_construction import lock_talents
from app.dao.talent_profile import (
    MissingResumeKnowledgeSnapshot,
    freeze_inputs,
    input_digest,
    source_manifest,
    validate_evidence,
)
from app.dao.talent_search import mark_search_dirty
from app.models.talent import talent_portrait as profile
from app.services.concepts import current_lexicon_version
from app.services.resume.archive_semantics import resolve_grounded_semantics
from app.services.resume.portrait_mapping import PortraitTerm, sync_portrait_mappings
from app.services.talent.profile_career import career_metrics
from app.services.talent.profile_dimensions import generate_dimensions
from app.services.talent.profile_display import occupation_preview
from app.services.talent.profile_facts import write_facts
from app.services.talent.profile_findings import summarize
from app.services.talent.profile_occupational_facts import occupational_facts
from app.services.talent.profile_risk import next_risk_assessment_on
from app.services.talent.profile_semantics import with_talent_semantics

logger = getLogger(__name__)

_PENDING = (ProfileState.PENDING, ProfileState.UPDATE_PENDING)


def build_digest(inputs: dict, assessed_at: datetime, *, assistance=None) -> bytes:
    return input_digest(
        {
            "generator": GENERATOR_VERSION,
            "facet_version": FACET_VERSION,
            "assessment_date": assessed_at.date().isoformat(),
            "inputs": inputs,
            "assistance": assistance,
        }
    )


@dataclass(frozen=True)
class _Staged:
    """One eligible input, frozen under the owner's lock and not yet published."""

    owner: int
    inputs: dict
    digest: bytes
    assessed_at: datetime
    lexicon_version: int = 0


def _needs_upgrade(row, model_signature, assessed_on):
    meta = row["build_meta"] or {}
    recheck_on = row["next_recheck_on"]
    return row["state"] == ProfileState.AVAILABLE and (
        row["source_manifest"] is None
        or row["generator_version"] != GENERATOR_VERSION
        or row["facet_version"] != FACET_VERSION
        or (recheck_on is not None and recheck_on <= assessed_on)
        or (
            model_signature is not None
            and meta.get("model_signature") != model_signature
        )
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
    mark_search_dirty(connection, owner)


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
    def __init__(self, engine: Engine, actor: str, *, assistance=None):
        self.engine = engine.execution_options(isolation_level="REPEATABLE READ")
        self.actor = actor
        self.assistance = assistance
        self.model_signature = (
            input_digest(assistance.signature()).hex() if assistance else None
        )

    def _digest(self, inputs, assessed_at):
        return build_digest(inputs, assessed_at, assistance=self.model_signature)

    def _reusable(self, row, digest, lexicon_version):
        if (
            row["input_digest"] != digest
            or row["generator_version"] != GENERATOR_VERSION
            or row["source_manifest"] is None
            or row["facet_version"] != FACET_VERSION
            or row["lexicon_version"] != lexicon_version
        ):
            return False
        meta = row["build_meta"] or {}
        runs = (meta.get("model_assistance") or {}).get("runs", [])
        return self.assistance is None or (
            runs and all(run["status"] in {"completed", "insufficient"} for run in runs)
        )

    def _stage(self, owner) -> tuple[str, _Staged | None]:
        """Freeze the eligible input under the owner's lock. Nothing is persisted."""
        with self.engine.begin() as c:
            row = _lock_profile(c, owner)
            if row is None:
                return "skipped", None
            assessed_at = database_now(c)
            if row["state"] not in _PENDING and not _needs_upgrade(
                row, self.model_signature, assessed_at.date()
            ):
                return "skipped", None
            inputs = freeze_inputs(c, owner)
            if inputs is None:
                _change_profile(c, owner, self.actor, ProfileState.WITHDRAWN)
                return "withdrawn", None
            digest = self._digest(inputs, assessed_at)
            lexicon_version = current_lexicon_version(c)
            if self._reusable(row, digest, lexicon_version):
                _change_profile(c, owner, self.actor, ProfileState.AVAILABLE)
                return "reused", None
            staged = _Staged(owner, inputs, digest, assessed_at, lexicon_version)
            return "staged", staged

    def _generate(self, staged: _Staged) -> dict:
        """Establish rule results before sending any unresolved evidence to the model."""
        inputs = staged.inputs
        output = {}
        dimensions = generate_dimensions(inputs, staged.assessed_at, parallel=True)
        if _invalid(dimensions):
            raise ValueError("画像构建结果不完整")
        validate_evidence(inputs, dimensions)
        occupation = occupational_facts(inputs, dimensions, staged.assessed_at)
        summary = summarize(inputs, dimensions, staged.assessed_at)
        method = "RULE"
        if self.assistance is not None:
            inference = self.assistance.generate(inputs, occupation, self.engine)
            output.update(
                talent_semantics=inference.semantics,
                semantic_proposals=inference.grounded,
                model_assistance=inference.assistance.model_dump(
                    mode="json", by_alias=True, exclude_none=True
                ),
            )
            supplemented = with_talent_semantics(inputs, inference.semantics)
            if supplemented is not inputs:
                inputs = supplemented
                dimensions = generate_dimensions(
                    inputs, staged.assessed_at, parallel=True
                )
                if _invalid(dimensions):
                    raise ValueError("画像构建结果不完整")
                validate_evidence(inputs, dimensions)
                occupation = occupational_facts(inputs, dimensions, staged.assessed_at)
                enriched = summarize(inputs, dimensions, staged.assessed_at)
                if enriched["summary_text"] != summary["summary_text"]:
                    method = "RULE_LLM"
                summary = enriched
        output.update(
            {
                "inputs": inputs,
                "dimensions": dimensions,
                "summary": summary,
                "summary_method": method,
                "occupational_facts": occupation.model_dump(
                    mode="json", by_alias=True, exclude_none=True
                ),
            }
        )
        return output

    def _fail(self, staged: _Staged, code: str, reason: str) -> str:
        with self.engine.begin() as c:
            row = _lock_profile(c, staged.owner)
            if row is None or (
                row["state"] not in _PENDING
                and not _needs_upgrade(
                    row, self.model_signature, staged.assessed_at.date()
                )
            ):
                return "skipped"
            fresh = freeze_inputs(c, staged.owner)
            if fresh is None:
                _change_profile(c, staged.owner, self.actor, ProfileState.WITHDRAWN)
                return "withdrawn"
            if (
                self._digest(fresh, staged.assessed_at) != staged.digest
                or current_lexicon_version(c) != staged.lexicon_version
            ):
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
                row["state"] not in _PENDING
                and not _needs_upgrade(
                    row, self.model_signature, staged.assessed_at.date()
                )
            ):
                return "skipped"
            fresh = freeze_inputs(c, staged.owner)
            if fresh is None:
                _change_profile(c, staged.owner, self.actor, ProfileState.WITHDRAWN)
                return "withdrawn"
            if (
                self._digest(fresh, staged.assessed_at) != staged.digest
                or current_lexicon_version(c) != staged.lexicon_version
            ):
                # The sources changed after staging. A later sweep starts from the new input.
                return "skipped"
            if self._reusable(row, staged.digest, staged.lexicon_version):
                # Same frozen input and already published: nothing to replace.
                _change_profile(c, staged.owner, self.actor, ProfileState.AVAILABLE)
                return "reused"
            if semantic_proposals := result.get("semantic_proposals"):
                _, digest = resolve_grounded_semantics(
                    c,
                    semantic_proposals,
                    confidence_only_catalogs=CONFIDENCE_ONLY_EXPERIENCE_CATALOGS,
                )
                if digest != result["talent_semantics"]["catalogDigest"]:
                    return "skipped"
            sync_portrait_mappings(
                c,
                staged.owner,
                [PortraitTerm(**term) for term in fresh["portrait_terms"]],
                fresh["portrait_references"],
                self.actor,
            )
            dimensions, summary = result["dimensions"], result["summary"]
            inputs = result["inputs"]
            version = row["profile_version"] + 1
            metrics = career_metrics(inputs, summary, staged.assessed_at.date())
            write_facts(
                c,
                inputs,
                summary,
                self.actor,
                profile_id=row["id"],
                profile_version=version,
                occupational_facts=result["occupational_facts"],
                dimensions=dimensions,
                model_assistance=result.get("model_assistance"),
                talent_semantics=result.get("talent_semantics"),
                career_metrics=metrics,
                lexicon_version=staged.lexicon_version,
            )
            occupation = result["occupational_facts"]
            manifest = source_manifest(staged.inputs, dimensions)
            assessment = summary["risk_assessment"]
            meta = {
                "rule_versions": {
                    "risk": assessment["rule_version"],
                    "classification": occupation.get("classificationRuleVersion"),
                },
                "coverage_scores": manifest.pop("coverage_scores"),
                "preview": manifest.pop("preview")
                | occupation_preview(dimensions, summary),
            }
            if assistance := result.get("model_assistance"):
                meta["model_assistance"] = {
                    "model": assistance["model"],
                    "runs": assistance["runs"],
                }
                meta["model_signature"] = self.model_signature
            if semantics := result.get("talent_semantics"):
                meta["model_catalog_digest"] = semantics["catalogDigest"]
            recheck_on = next_risk_assessment_on(
                staged.inputs,
                occupation["credentials"],
                staged.assessed_at.date(),
            )
            primary = inputs["primary_resume_id"]
            revision = next(
                source["revision"]
                for source in inputs["sources"]
                if source["resume_id"] == primary
            )
            _change_profile(
                c,
                staged.owner,
                self.actor,
                ProfileState.AVAILABLE,
                profile_version=version,
                input_digest=staged.digest,
                generator_version=GENERATOR_VERSION,
                facet_version=FACET_VERSION,
                lexicon_version=staged.lexicon_version,
                published_resume_id=primary,
                published_resume_revision=revision,
                generated_at=database_now(c),
                assessed_at=staged.assessed_at,
                source_manifest=manifest,
                build_meta=meta,
                next_recheck_on=recheck_on,
                **metrics,
                summary_method=result["summary_method"],
                summary_text=summary["summary_text"],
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
            upgrade_conditions = [
                profile.c.source_manifest.is_(None),
                profile.c.generator_version.is_(None),
                profile.c.generator_version != GENERATOR_VERSION,
                profile.c.facet_version.is_(None),
                profile.c.facet_version != FACET_VERSION,
            ]
            if self.model_signature:
                previous = func.json_unquote(
                    func.json_extract(profile.c.build_meta, "$.model_signature")
                )
                upgrade_conditions.append(
                    func.coalesce(previous, "") != self.model_signature
                )
            with self.engine.connect() as c:
                today = database_now(c).date()
                upgrade_conditions.append(profile.c.next_recheck_on <= today)
                owners = c.scalars(
                    select(profile.c.talent_id)
                    .where(
                        profile.c.is_deleted == 0,
                        # A current portrait can also become due for a date-sensitive rule.
                        or_(
                            profile.c.state.in_(_PENDING),
                            and_(
                                profile.c.state == ProfileState.AVAILABLE,
                                or_(*upgrade_conditions),
                            ),
                        ),
                    )
                    .order_by(profile.c.talent_id)
                    .limit(limit)
                ).all()
            deadline = monotonic() + 125 if self.assistance else None
            for owner in owners:
                if deadline is not None and monotonic() >= deadline:
                    break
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
                except MissingResumeKnowledgeSnapshot:
                    counts["skipped"] += 1
                except DBAPIError:
                    # Any failed statement rolled back that talent alone; a later sweep retries it.
                    logger.exception("Portrait build failed talent_id=%s", owner)
                    counts["errors"] += 1
        return dict(counts)
