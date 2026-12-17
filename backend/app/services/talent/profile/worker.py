"""XXL-JOB entry that freezes, generates and publishes portraits in one pass."""

from collections import Counter
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass
from datetime import datetime
from logging import getLogger
from threading import Lock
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
from app.common.util.portrait_version import newer_generator, supported_generator
from app.core.search.events import changed, search_transaction
from app.dao.knowledge.catalog import current_lexicon_version
from app.dao.system.operations import write_operation_log
from app.dao.talent.construction import lock_talents
from app.dao.talent.profile import (
    MissingResumeKnowledgeSnapshot,
    freeze_inputs,
    input_digest,
    source_manifest,
    validate_evidence,
)
from app.models.talent import talent_portrait as profile
from app.models.talent import talent_portrait_signal
from app.services.knowledge.skill_candidates import (
    publish_skill_candidates,
    talent_skill_observations,
)
from app.services.resume.archive_semantics import resolve_grounded_semantics
from app.services.resume.portrait_mapping import PortraitTerm, sync_portrait_mappings
from app.services.talent.profile.career import career_metrics
from app.services.talent.profile.dimensions import generate_dimensions
from app.services.talent.profile.display import (
    occupation_preview,
    published_findings,
    restore_published_semantics,
)
from app.services.talent.profile.facts import write_facts
from app.services.talent.profile.findings import summarize
from app.services.talent.profile.occupational_facts import occupational_facts
from app.services.talent.profile.risk import next_risk_assessment_on
from app.services.talent.profile.semantics import with_talent_semantics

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
    changed(connection, "talent", owner)


def _reuse_profile(connection, row, actor):
    owner = row["talent_id"]
    _change_profile(connection, owner, actor, ProfileState.AVAILABLE)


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
    def __init__(self, engine: Engine, actor: str, *, assistance=None, workers=1):
        self.workers = workers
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
        with search_transaction(self.engine) as c:
            row = _lock_profile(c, owner)
            if row is None or newer_generator(
                row["generator_version"], GENERATOR_VERSION
            ):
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
                _reuse_profile(c, row, self.actor)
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
        with search_transaction(self.engine) as c:
            row = _lock_profile(c, staged.owner)
            if (
                row is None
                or newer_generator(row["generator_version"], GENERATOR_VERSION)
                or (
                    row["state"] not in _PENDING
                    and not _needs_upgrade(
                        row, self.model_signature, staged.assessed_at.date()
                    )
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
        with search_transaction(self.engine) as c:
            row = _lock_profile(c, staged.owner)
            if (
                row is None
                or newer_generator(row["generator_version"], GENERATOR_VERSION)
                or (
                    row["state"] not in _PENDING
                    and not _needs_upgrade(
                        row, self.model_signature, staged.assessed_at.date()
                    )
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
                _reuse_profile(c, row, self.actor)
                return "reused"
            if semantic_proposals := result.get("semantic_proposals"):
                _, digest = resolve_grounded_semantics(
                    c,
                    semantic_proposals,
                    confidence_only_catalogs=CONFIDENCE_ONLY_EXPERIENCE_CATALOGS,
                )
                if digest != result["talent_semantics"]["catalogDigest"]:
                    return "skipped"
            return self._write(c, row, staged, result)

    def refresh_skills(self, owner: int) -> str:
        """Rebuild from the same confirmed sources, including local evidence upgrades.

        Hold this owner's lock throughout the short local build. Model evidence is
        only reusable while the same exact resume revisions and adopted rows
        are still live. A changed resume follows the normal renewal workflow.
        """
        if self.assistance is not None:
            raise ValueError("历史技能补全仅支持本地执行")
        with search_transaction(self.engine) as c:
            row = _lock_profile(c, owner)
            if (
                not row
                or row["state"] != ProfileState.AVAILABLE
                or not (
                    row["generator_version"] == GENERATOR_VERSION
                    or (
                        GENERATOR_VERSION == "portrait-rules-33"
                        and row["generator_version"]
                        in {
                            "portrait-rules-29",
                            "portrait-rules-30",
                            "portrait-rules-31",
                            "portrait-rules-32",
                        }
                    )
                )
            ):
                return "skipped"
            frozen = freeze_inputs(c, owner)
            if frozen is None:
                return "skipped"
            original = row["source_manifest"] or {}
            manifest = source_manifest(frozen)
            if any(
                original.get(k) != manifest.get(k)
                for k in ("primary_resume_id", "sources", "supplement_ids")
            ):
                return "skipped"
            meta = row["build_meta"] or {}
            assessed_at = database_now(c)
            signature = meta.get("model_signature")
            digest = build_digest(frozen, assessed_at, assistance=signature)
            version = current_lexicon_version(c)
            if meta.get("skill_projection") == 1 and self._reusable(
                row, digest, version
            ):
                return "reused"
            # Current sources, normalized fields, catalog context and skill
            # fragments are already covered by build_digest. Advancing only
            # the dictionary version must not recreate facts or vector slots.
            if meta.get("skill_projection") == 1 and self._reusable(
                row, digest, row["lexicon_version"]
            ):
                signal = talent_portrait_signal.c
                c.execute(
                    update(talent_portrait_signal)
                    .where(
                        signal.profile_id == row["id"],
                        signal.profile_version == row["profile_version"],
                        signal.is_deleted == 0,
                    )
                    .values(lexicon_version=version)
                )
                c.execute(
                    update(profile)
                    .where(profile.c.id == row["id"])
                    .values(lexicon_version=version, updated_by=self.actor)
                )
                changed(c, "talent", owner)
                return "reused"
            publication = dict(row) | {"profile_id": row["id"]}
            contexts = {}
            enriched = restore_published_semantics(
                c, publication, frozen, contexts=contexts
            )
            assistance = (
                published_findings(c, publication)[3]
                if meta.get("model_assistance")
                else None
            )
            result = self._generate(
                _Staged(owner, enriched, digest, assessed_at, version)
            )
            if assistance:
                result["model_assistance"] = assistance.model_dump(
                    mode="json", by_alias=True, exclude_none=True
                )
                result["summary_method"] = row["summary_method"]
                result["prior_signature"] = signature
            if contexts or meta.get("model_catalog_digest"):
                result["talent_semantics"] = {
                    "experiences": contexts,
                    "catalogDigest": meta.get("model_catalog_digest"),
                }
            staged = _Staged(owner, frozen, digest, assessed_at, version)
            return self._write(c, row, staged, result)

    def _write(self, c, row, staged, result):
        fresh = staged.inputs
        sync_portrait_mappings(
            c,
            staged.owner,
            [PortraitTerm(**term) for term in fresh["portrait_terms"]],
            fresh["portrait_references"],
            self.actor,
        )
        dimensions, summary = result["dimensions"], result["summary"]
        inputs = result["inputs"]
        publish_skill_candidates(
            c,
            "talent",
            staged.owner,
            talent_skill_observations(inputs, result.get("talent_semantics")),
            self.actor,
        )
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
        from app.dao.talent.reviewed_facts import replay

        replay(
            c,
            fresh,
            self.actor,
            profile_id=row["id"],
            profile_version=version,
            lexicon_version=staged.lexicon_version,
        )
        occupation = result["occupational_facts"]
        manifest = source_manifest(staged.inputs, dimensions)
        assessment = summary["risk_assessment"]
        meta = {
            "skill_projection": 1,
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
            meta["model_signature"] = result.get(
                "prior_signature", self.model_signature
            )
        if semantics := result.get("talent_semantics"):
            meta["model_catalog_digest"] = semantics["catalogDigest"]
        recheck_on = next_risk_assessment_on(
            staged.inputs,
            occupation["credentials"],
            staged.assessed_at.date(),
        )
        for fact in fresh.get("reviewed_facts", ()):
            if end := fact["value"].get("valid_to"):
                from datetime import date, timedelta

                next_day = date.fromisoformat(end) + timedelta(days=1)
                recheck_on = min(recheck_on, next_day) if recheck_on else next_day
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
                        supported_generator(
                            profile.c.generator_version, GENERATOR_VERSION
                        ),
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
            # InnoDB can lock overlapping gaps when replacing signals for two
            # new owners. Keep generation parallel, serialize only publication.
            publish_lock = Lock()

            # Stage and publish each owner in separate, short transactions.
            # A slow model response never holds another owner's write lock.
            def build_owner(owner):
                if deadline is not None and monotonic() >= deadline:
                    return "skipped"
                try:
                    outcome, staged = self._stage(owner)
                    if staged is None:
                        return outcome
                    try:
                        result = self._generate(staged)
                    except ValueError:
                        return self._fail(
                            staged, "INVALID_DIMENSIONS", "画像构建结果或证据不完整"
                        )
                    except Exception as exc:  # noqa: BLE001 - isolate each model failure
                        # Leave the queued owner available for the next executor on shutdown.
                        if isinstance(
                            exc, RuntimeError
                        ) and "cannot schedule new futures after" in str(exc):
                            return "skipped"
                        logger.warning(
                            "Portrait generation failed talent_id=%s type=%s",
                            owner,
                            type(exc).__name__,
                        )
                        return self._fail(
                            staged, "PORTRAIT_GENERATION_FAILED", "画像生成失败"
                        )
                    with publish_lock:
                        return self._publish(staged, result)
                except MissingResumeKnowledgeSnapshot:
                    return "skipped"
                except DBAPIError as exc:
                    logger.warning(
                        "Portrait build deferred talent_id=%s type=%s",
                        owner,
                        type(exc.orig).__name__,
                    )
                    return "errors"

            if self.workers == 1 or len(owners) < 2:
                counts.update(map(build_owner, owners))
            else:
                with ThreadPoolExecutor(
                    max_workers=self.workers, thread_name_prefix="talent-profile"
                ) as pool:
                    counts.update(pool.map(build_owner, owners))
        return dict(counts)
