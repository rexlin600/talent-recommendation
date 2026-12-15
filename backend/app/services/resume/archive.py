"""Read and update current résumés, review decisions, and parse attempts."""

from collections.abc import Callable, Mapping
from datetime import datetime, timedelta

from pydantic import ValidationError
from sqlalchemy import exists, func, or_, select, update
from sqlalchemy.engine import Engine

from app.common.constants.database_constants import DATABASE_TIME_ZONE
from app.common.constants.resume_constants import (
    CONTACT_FIELD_NAMES,
    DEFAULT_RESUME_ACTOR,
    MAX_PREVIEW_LENGTH,
    PARSE_FAILURE_CODE_RE,
    RESUME_DOMAIN,
    TRANSIENT_PARSE_REASON,
)
from app.common.constants.resume_parser_constants import (
    REVIEW_FALLBACK,
    REVIEW_FILENAME,
    REVIEW_HEADER,
    REVIEW_MISSING,
)
from app.common.enums.resume_enums import ParseStatus, ResumeStatus
from app.common.enums.talent_enums import BindingMethod, MatchStatus
from app.common.util.database_util import (
    actor_fields,
    database_now,
    inserted,
    one,
)
from app.common.util.datetime_util import api_time
from app.common.util.resume_backfill import (
    BackfillResult,
    backfill_profile,
    compare_backfill_fields,
    same_homepage,
)
from app.common.util.resume_contact_mask import ResumeContactMask
from app.common.util.resume_crypto_util import ResumeCrypto
from app.common.util.resume_file_util import SourceText
from app.common.util.resume_manual_protection import ManualEditProtection
from app.common.util.resume_mapping_util import application_header_intent_indexes
from app.common.util.resume_profile_util import (
    derive_resume_work_duration,
    has_candidate_name,
    identity_match_profile,
    normalize_contact_value,
    normalize_profile_contacts,
    redact_resume_text,
)
from app.common.util.resume_response_util import (
    parse_attempt_response,
    resume_item_response,
    talent_outcome,
)
from app.common.util.resume_skill_levels import restore_skill_levels
from app.common.util.resume_source_util import (
    needs_original_attributes,
    needs_quote_recovery,
    raw_parse_snapshot,
    recover_original_attributes,
    recover_source_quotes,
    source_text_truncated,
)
from app.common.util.resume_text_util import resume_compact_key
from app.common.util.text_util import normalize_phone
from app.core.config import Settings
from app.core.task.job_logging import log_job_step
from app.dao.resume.archive import RESUME_ATTEMPT_COLUMNS, ResumeDAO
from app.dao.resume.profile import read_profile, write_profile_rows
from app.dao.resume.projection import (
    resume_page_previews,
    resume_search_filters,
    resume_search_projection,
)
from app.dao.system.operations import list_operation_logs, write_operation_log
from app.dao.talent import construction
from app.dao.talent.profile import (
    refresh_resume_portrait_knowledge,
    revoke_changed_supplements,
)
from app.dao.talent.sources import primary_resume_city, primary_resume_source
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.exception.resume_errors import resume_conflict, resume_not_found
from app.models import resume as model
from app.models.parsing import ParseBatchType
from app.models.system import sys_operation_log
from app.models.talent import talent
from app.schemas.common.response import Page
from app.schemas.resume.parsing import ParseOutcome
from app.schemas.resume.profile import Contact, ResumeProfile
from app.schemas.resume.request import (
    ConfirmResume,
    ExistingTalent,
    IdentityMatchPermission,
    KeepArchive,
    LinkTalent,
    ResolveReparseReview,
    ResumeAction,
    ResumeSearch,
    SaveResume,
    TalentSearch,
)
from app.schemas.resume.response import (
    EvidenceItem,
    HistoryItem,
    ParseAttempt,
    ParseBackfill,
    ParseComparison,
    ParseEvidence,
    ParseSource,
    ReparseReview,
    ResumeDetail,
    ResumeList,
    SourceEvidence,
    TalentOption,
)
from app.services.resume.dictionary import (
    _links,
    normalize_backfill_dictionaries,
    normalize_resume_dictionaries,
    region_dictionary_labels,
    resume_dictionary_labels,
    selected_resume_education_terms,
    selected_resume_regions,
)
from app.services.resume.mapping_index import reviewed_references, sync_resume_mappings
from app.services.resume.reparse_review import (
    ReviewAttempt,
    apply_review_decisions,
    build_review_changes,
    describe_review_changes,
)
from app.services.talent.identity import contact_prints, stored_prints
from app.services.talent.matching import (
    RULE_VERSION,
    evaluate_matches,
    lock_identity_changes,
    public_review,
)

CLOUD_RETRY_CODES = frozenset({"TRANSIENT_CLOUD_TIMEOUT", "TRANSIENT_CLOUD_BUSY"})
CLOUD_RETRY_DELAYS = (30, 60, 120, 240, 300)
CLOUD_RETRY_REASON = "百炼暂时未能完成解析，已排队自动重试。"


class ArchiveService:
    def __init__(
        self, engine: Engine, settings: Settings, actor: str = DEFAULT_RESUME_ACTOR
    ):
        self.engine = engine
        self.actor = actor
        self.crypto = ResumeCrypto(settings.resume_data_key)

    def search(self, params: ResumeSearch) -> ResumeList:
        resume = model.resume.c
        statement, source, parsed = resume_search_projection()
        phone = normalize_phone(params.q) if params.q else None
        phone_hash = self.crypto.contact_hash(1, phone) if phone else None
        filters = resume_search_filters(params, parsed, phone_hash)
        count_query = (
            select(resume.status, func.count())
            .select_from(source)
            .where(*filters)
            .group_by(resume.status)
        )
        with self.engine.connect() as connection:
            counts = {str(status.value): 0 for status in ResumeStatus}
            counts.update(
                (str(status), count)
                for status, count in connection.execute(count_query)
            )
            if params.status is not None:
                filters.append(resume.status == params.status)
            rows = (
                connection.execute(
                    statement.where(*filters)
                    .order_by(parsed.desc(), resume.id.desc())
                    .offset(params.offset)
                    .limit(params.page_size)
                )
                .mappings()
                .all()
            )
            education, work = resume_page_previews(connection, rows)
            region_paths = region_dictionary_labels(
                connection,
                {row["current_city_code"] for row in rows if row["current_city_code"]},
            ).get("regionPath", {})
            today = datetime.now(DATABASE_TIME_ZONE).date()
            items = [
                resume_item_response(
                    dict(row)
                    | {
                        "current_location": region_paths.get(
                            row["current_city_code"], row["current_location"]
                        )
                    },
                    education=education.get(row["id"], ()),
                    work=work.get(row["id"], ()),
                    today=today,
                )
                for row in rows
            ]
        return ResumeList(
            items=items,
            total=counts[str(params.status.value)]
            if params.status is not None
            else sum(counts.values()),
            page_no=params.page_no,
            page_size=params.page_size,
            status_counts=counts,
        )

    def _record(self, dao: ResumeDAO, resume_id: str | int, *, lock: bool = False):
        row = dao.get(int(resume_id), lock=lock)
        if row is None:
            raise resume_not_found("简历不存在")
        return row

    def _history(self, connection, resume_id: int) -> list[HistoryItem]:
        rows = list_operation_logs(connection, RESUME_DOMAIN, resume_id, limit=100)
        return [
            HistoryItem(
                action=row["action"],
                reason=redact_resume_text(row["reason"]),
                created_by=row["created_by"],
                created_at=api_time(row["created_at"]),
            )
            for row in rows
        ]

    def current_profile(self, dao: ResumeDAO, row) -> ResumeProfile | None:
        return read_profile(dao, row, self.crypto)

    def _detail(self, dao: ResumeDAO, row) -> ResumeDetail:
        connection = dao.connection
        resume_id = row["id"]
        statement, _, _ = resume_search_projection(include_talent=True)
        summary = one(connection, statement.where(model.resume.c.id == resume_id))
        education, work = resume_page_previews(connection, [summary])
        has_owner = (
            summary["status"] != ResumeStatus.INVALID
            and summary["talent_id"] is not None
        )
        profile_record_ids: dict[str, list[str]] = {}
        profile = read_profile(dao, row, self.crypto, record_ids=profile_record_ids)
        latest = self._latest(connection, resume_id, lock=False)
        review_profile = profile
        if (
            profile is not None
            and row["status"] == ResumeStatus.REVIEW
            and row["confirmed_at"] is None
            and row["identity_match_allowed"]
        ):
            review_profile, _ = self._current_identity_input(dao, row, profile)
        candidates, review_reason = public_review(
            connection, row, review_profile, crypto=self.crypto
        )
        from app.services.knowledge.fragments import visible_skills

        return ResumeDetail(
            skill_evidence=visible_skills(connection, resume_id)
            if row["status"] == ResumeStatus.PARSED and profile is not None
            else [],
            **resume_item_response(
                summary,
                education=education.get(resume_id, ()),
                work=work.get(resume_id, ()),
            ).model_dump(),
            revision=row["revision"],
            backfill_review_task_id=str(row["backfill_review_task_id"])
            if row["backfill_review_task_id"]
            else None,
            profile=profile,
            profile_record_ids=profile_record_ids,
            application_header_intent_indexes=self._application_header_intents(
                dao, row, profile
            ),
            profile_parse_task_id=str(row["profile_parse_task_id"])
            if row["profile_parse_task_id"]
            else None,
            talent_id=str(summary["talent_id"]) if has_owner else None,
            talent_name=summary["talent_name"] if has_owner else None,
            talent_outcome=talent_outcome(summary["bind_reason"])
            if has_owner
            else None,
            identity_match_allowed=bool(row["identity_match_allowed"]),
            match_candidates=candidates,
            talent_review_reason=review_reason,
            latest_task=parse_attempt_response(latest) if latest else None,
            invalid_reason=redact_resume_text(row["invalid_reason"]),
            history=self._history(connection, resume_id),
            dictionary_labels=resume_dictionary_labels(connection, profile)
            if profile
            else {},
        )

    @staticmethod
    def _application_header_intents(dao, row, profile):
        task_id = row["profile_parse_task_id"]
        if (
            not profile
            or not profile.intents
            or not task_id
            or row.get("manual_profile_protection")
            or row.get("structured_content") is not None
        ):
            return []
        snapshot = dao.snapshot(task_id)
        if not snapshot:
            return []
        return application_header_intent_indexes(
            profile, snapshot["raw_text"], snapshot["parsed_json"]
        )

    def detail(self, resume_id: str) -> ResumeDetail:
        with self.engine.connect() as connection:
            dao = ResumeDAO(connection)
            return self._detail(dao, self._record(dao, resume_id))

    def attempts(self, resume_id: str) -> list[ParseAttempt]:
        with self.engine.connect() as connection:
            dao = ResumeDAO(connection)
            row = self._record(dao, resume_id)
            return [parse_attempt_response(task) for task in dao.tasks(row["id"])]

    def evidence(self, resume_id: str, task_id: str) -> ParseEvidence:
        with self.engine.connect() as connection:
            dao = ResumeDAO(connection)
            row = self._record(dao, resume_id)
            snapshot = self._parse_snapshot(dao, row["id"], int(task_id))
            parsed = snapshot["parsed_json"] or {}
            public_text = parsed.get("redacted_text")
            # New snapshots explicitly persist sanitized preview. Legacy rows are
            # read using their original text and the standard contact masker.
            if public_text is None and "redacted_text" not in parsed:
                public_text = redact_resume_text(snapshot["raw_text"])
            evidence = [
                EvidenceItem.model_validate(item) for item in parsed.get("evidence", ())
            ]
            return ParseEvidence(
                attempt_id=task_id,
                evidence=[
                    item.model_copy(
                        update={
                            "quote": redact_resume_text(item.quote),
                            "location": redact_resume_text(item.location),
                        }
                    )
                    for item in evidence
                ],
                warnings=[
                    redact_resume_text(warning)
                    for warning in parsed.get("warnings", ())
                ],
                redacted_text=public_text[:MAX_PREVIEW_LENGTH] if public_text else None,
                text_truncated=bool(
                    parsed.get("text_truncated")
                    or public_text
                    and len(public_text) > MAX_PREVIEW_LENGTH
                ),
            )

    def _parse_snapshot(self, dao: ResumeDAO, resume_id: int, task_id: int):
        task = dao.task(task_id)
        if not task or task["resume_id"] != resume_id:
            raise resume_not_found("解析任务不存在")
        snapshot = dao.snapshot(task_id)
        if snapshot is None:
            raise resume_not_found("解析证据暂不可用")
        return snapshot

    def parse_source(
        self,
        resume_id: str,
        task_id: str,
        *,
        mask_contacts: bool = False,
        original_source: Callable[[Mapping], SourceText | None] | None = None,
    ) -> ParseSource:
        with self.engine.connect() as connection:
            dao = ResumeDAO(connection)
            row = self._record(dao, resume_id)
            resume_key, task_key = row["id"], int(task_id)
            snapshot = self._parse_snapshot(dao, resume_key, task_key)
            parsed = snapshot["parsed_json"] or {}
            raw = snapshot["raw_text"]
            warnings = parsed.get("warnings") or []
            contacts = (
                self._parse_contacts(dao, row, task_key, parsed)
                if mask_contacts
                else []
            )
            evidence, masked = self._snapshot_evidence(dao, row, snapshot, contacts)
            backfill = (
                ParseBackfill.model_validate(data)
                if (data := parsed.get("backfill")) is not None
                else None
            )
            comparison = (
                self._parse_comparison(dao, row, snapshot, backfill, mask_contacts)
                if backfill and (backfill.conflicts or backfill.filled)
                else None
            )
        if original_source and raw and needs_original_attributes(evidence):
            original = original_source(row)
            if original and original.value == raw:
                evidence = recover_original_attributes(evidence, masked, original)
        safe_raw, safe_evidence = raw, evidence
        if mask_contacts:
            masker = ResumeContactMask(contacts, evidence)
            safe_raw = masker.text(raw)
            safe_evidence = [masker.evidence(item) for item in evidence]
        return ParseSource(
            backfill=backfill,
            comparison=comparison,
            attempt_id=task_id,
            evidence=safe_evidence,
            warnings=[redact_resume_text(warning) for warning in warnings],
            raw_text=safe_raw,
            contacts_masked_in_text=safe_raw != raw,
            contacts_masked_in_evidence=safe_evidence != evidence,
            text_truncated=parsed.get(
                "source_text_truncated", source_text_truncated(warnings)
            ),
        )

    def _snapshot_profile(self, data) -> ResumeProfile | None:
        profile = data.get("profile")
        if profile is None:
            return None
        try:
            result = ResumeProfile.model_validate(profile)
            if cipher := data.get("contacts_cipher"):
                result.contacts = ResumeProfile.model_validate_json(
                    self.crypto.decrypt(cipher, b"profile:")
                ).contacts
        except ValidationError:
            return None
        return result

    def _parse_comparison(self, dao, row, snapshot, backfill, mask_contacts):
        parsed = self._snapshot_profile(snapshot["parsed_json"])
        if parsed is None:
            return None
        prior = dao.previous_snapshot(row["id"], snapshot["attempt_no"])
        previous = self._snapshot_profile(prior["parsed_json"] or {}) if prior else None
        fields, masked = compare_backfill_fields(
            parsed,
            previous,
            self.current_profile(dao, row),
            backfill,
            mask_contacts=mask_contacts,
        )
        return ParseComparison(
            attempt_no=snapshot["attempt_no"],
            previous_attempt_no=prior["attempt_no"] if previous is not None else None,
            fields=fields,
            contacts_masked=masked,
        )

    def _parse_contacts(self, dao, row, task_id: int, parsed) -> list[Contact]:
        if cipher := parsed.get("contacts_cipher"):
            return ResumeProfile.model_validate_json(
                self.crypto.decrypt(cipher, b"profile:")
            ).contacts
        if row["profile_parse_task_id"] == task_id:
            profile = self.current_profile(dao, row)
            return profile.contacts if profile else []
        return []

    def _snapshot_evidence(self, dao, row, snapshot, contacts=()):
        parsed = snapshot["parsed_json"] or {}
        if ciphertext := parsed.get("evidence_cipher"):
            return [
                SourceEvidence.model_validate(item.model_dump())
                for item in self.crypto.decrypt_parse_evidence(
                    snapshot.get("evidence_context_id") or snapshot["id"], ciphertext
                )
            ], []
        masked = [
            EvidenceItem.model_validate(item) for item in parsed.get("evidence", ())
        ]
        raw = snapshot["raw_text"]
        if not contacts and raw and needs_quote_recovery(masked):
            contacts = self._parse_contacts(dao, row, snapshot["id"], parsed)
        return recover_source_quotes(
            masked, raw, snapshot["parser_version"], contacts
        ), masked

    @staticmethod
    def _pending_reparse(row) -> int:
        task_id = row["backfill_review_task_id"]
        if (
            row["status"] != ResumeStatus.REVIEW
            or row["confirmed_at"] is None
            or not task_id
        ):
            raise resume_conflict("当前简历没有待复核的解析冲突")
        return task_id

    def _reparse_review_attempts(self, dao, row, task_id, *, comparisons=False):
        attempts = []
        seen = set()
        while task_id:
            if task_id in seen:
                raise resume_conflict("待复核的解析任务记录异常")
            seen.add(task_id)
            snapshot = self._parse_snapshot(dao, row["id"], task_id)
            data = snapshot["parsed_json"] or {}
            if not data.get("backfill"):
                raise resume_conflict("待复核的解析任务资料不可用")
            backfill = ParseBackfill.model_validate(data["backfill"])
            previous = None
            previous_no = None
            evidence = ()
            if comparisons:
                prior = dao.previous_snapshot(row["id"], snapshot["attempt_no"])
                if prior:
                    previous = self._snapshot_profile(prior["parsed_json"] or {})
                    previous_no = prior["attempt_no"]
                evidence, _ = self._snapshot_evidence(dao, row, snapshot)
            attempts.append(
                ReviewAttempt(
                    id=task_id,
                    attempt_no=snapshot["attempt_no"],
                    profile=self._snapshot_profile(data),
                    conflicts=backfill.conflicts,
                    previous=previous,
                    previous_attempt_no=previous_no,
                    evidence=tuple(evidence),
                )
            )
            task_id = (
                int(data["previous_review_task_id"])
                if data.get("previous_review_task_id")
                else None
            )
        return attempts

    def reparse_review(
        self, resume_id: str, *, mask_contacts: bool = True
    ) -> ReparseReview:
        with self.engine.connect() as connection:
            dao = ResumeDAO(connection)
            row = self._record(dao, resume_id)
            task_id = self._pending_reparse(row)
            archive = self.current_profile(dao, row)
            if archive is None:
                raise resume_conflict("当前档案资料不可用")
            attempts = self._reparse_review_attempts(
                dao, row, task_id, comparisons=True
            )
            changes = build_review_changes(archive, attempts)
            if not changes:
                raise resume_conflict("当前简历没有可核对的解析冲突")
            steps, masked = describe_review_changes(
                archive, attempts, changes, mask_contacts=mask_contacts
            )
            return ReparseReview(
                task_id=str(task_id),
                revision=row["revision"],
                steps=steps,
                contacts_masked=masked,
            )

    def resolve_reparse_review(
        self, resume_id: str, body: ResolveReparseReview
    ) -> ResumeDetail:
        with construction.matching_transaction(self.engine) as connection:
            dao = ResumeDAO(connection)
            row = self._edit(dao, resume_id, body.expected_revision)
            task_id = self._pending_reparse(row)
            if task_id != int(body.task_id):
                raise resume_conflict("待复核的解析任务已变化，请刷新后重试")
            if not construction.current_binding(connection, row["id"]):
                raise resume_conflict("请先为简历确认人才归属")
            archive = self.current_profile(dao, row)
            if archive is None:
                raise resume_conflict("当前档案资料不可用")
            attempts = self._reparse_review_attempts(dao, row, task_id)
            changes = build_review_changes(archive, attempts)
            profile, affected = apply_review_decisions(archive, changes, body.decisions)
            if profile == archive:
                self._advance(connection, row, backfill_review_task_id=None)
            else:
                for link in _links(profile, include_employer_nature=True):
                    if link.source_field in affected:
                        setattr(link.item, link.field, None)
                profile = normalize_backfill_dictionaries(
                    connection,
                    profile,
                    affected,
                    reviewed_references(connection, row["id"], profile),
                )
                if any(field.startswith("contacts.") for field in affected):
                    profile = normalize_profile_contacts(profile, strict=True)
                guard = self.manual_protection(dao, row, archive)
                guard.record(archive, profile)
                self._store_manual_protection(dao, row["id"], guard)
                self.write_profile(
                    dao,
                    dict(row) | {"manual_profile_protection": guard.payload()},
                    profile,
                )
                connection.execute(
                    update(model.resume_archive_state)
                    .where(model.resume_archive_state.c.resume_id == row["id"])
                    .values(backfill_review_task_id=None)
                )
            dao.change_status(row["id"], ResumeStatus.PARSED, self.actor)
            adopted = sum(choice == "parsed" for choice in body.decisions.values())
            self._log(
                connection,
                row["id"],
                "完成重新解析冲突复核",
                f"采用档案当前值 {len(body.decisions) - adopted} 项，采用本次解析结果 {adopted} 项",
            )
            return self._result(dao, row["id"])

    def _log(self, connection, resume_id: int, action: str, reason: str | None = None):
        write_operation_log(
            connection,
            RESUME_DOMAIN,
            resume_id,
            action=action,
            reason=redact_resume_text(reason),
            actor=self.actor,
        )

    def _edit(
        self,
        dao: ResumeDAO,
        resume_id: str,
        revision: int,
        *,
        allow_invalid: bool = False,
    ):
        row = self._record(dao, resume_id, lock=True)
        if row["status"] == ResumeStatus.INVALID and not allow_invalid:
            raise resume_conflict("简历已标记无效")
        if revision != row["revision"]:
            raise BusinessError(ErrorCode.VERSION_CONFLICT)
        return row

    def _advance(self, connection, row, **changes):
        # Published evidence identifies this exact revision, including when a new
        # parse attempt leaves the previous confirmed structured facts in place.
        if row["confirmed_at"] is not None:
            construction.mark_revised_source_pending(connection, row["id"], self.actor)
            revoke_changed_supplements(connection, row["id"], self.actor)
        state = model.resume_archive_state
        changed = connection.execute(
            update(state)
            .where(state.c.resume_id == row["id"], state.c.revision == row["revision"])
            .values(revision=row["revision"] + 1, **changes)
        )
        if changed.rowcount != 1:
            raise BusinessError(ErrorCode.VERSION_CONFLICT)
        connection.execute(
            update(model.resume)
            .where(model.resume.c.id == row["id"])
            .values(updated_by=self.actor, updated_at=database_now(connection))
        )

    def _result(self, dao, resume_id: int):
        return self._detail(dao, self._record(dao, resume_id))

    def manual_protection(
        self, dao, row, current: ResumeProfile, *, persist=True
    ) -> ManualEditProtection:
        """Called under the résumé lock, before replacing its applied source."""
        stored = row.get("manual_profile_protection")
        guard = ManualEditProtection(self.crypto, row["id"], stored)
        if stored is not None:
            return guard
        log = sys_operation_log.c
        edit_count = dao.connection.scalar(
            select(func.count())
            .select_from(sys_operation_log)
            .where(
                log.domain == RESUME_DOMAIN,
                log.subject_id == row["id"],
                log.action == "修改简历资料",
            )
        )
        if not edit_count:
            return guard
        task_id = row.get("profile_parse_task_id")
        task = dao.task(task_id) if task_id else None
        snapshot = (
            dao.snapshot(task_id) if task and task["resume_id"] == row["id"] else None
        )
        parsed = snapshot["parsed_json"] if snapshot else {}
        baseline = (parsed or {}).get("applied_profile", (parsed or {}).get("profile"))
        if baseline is not None and edit_count == 1:
            try:
                original = ResumeProfile.model_validate(baseline)
            except ValidationError:
                guard.unknown_history = True
            else:
                contact_field = (
                    "applied_contacts_cipher"
                    if "applied_profile" in parsed
                    else "contacts_cipher"
                )
                if encrypted := parsed.get(contact_field):
                    original.contacts = ResumeProfile.model_validate_json(
                        self.crypto.decrypt(encrypted, b"profile:")
                    ).contacts
                elif contact_field not in parsed and "contacts" not in baseline:
                    guard.unknown_contacts = True
                guard.record(original, current)
        else:
            # Historical logs did not store field changes. Multiple edits may
            # have added and then deleted a fact absent from both endpoints.
            guard.unknown_history = True
        if persist:
            self._store_manual_protection(dao, row["id"], guard)
        return guard

    def _store_manual_protection(self, dao, resume_id, guard):
        dao.connection.execute(
            update(model.resume_archive_state)
            .where(model.resume_archive_state.c.resume_id == resume_id)
            .values(manual_profile_protection=guard.payload())
        )

    def save_profile(
        self,
        resume_id: str,
        body: SaveResume,
        *,
        expected_talent: tuple[int, int] | None = None,
    ) -> ResumeDetail:
        with construction.matching_transaction(self.engine) as connection:
            dao = ResumeDAO(connection)
            row = self._edit(dao, resume_id, body.expected_revision)
            if body.reviewed_parse_task_id is not None and (
                row["status"] != ResumeStatus.REVIEW
                or row["backfill_review_task_id"] != int(body.reviewed_parse_task_id)
            ):
                raise resume_conflict("待复核的解析任务已变化，请刷新后重试")
            reviewed_links = reviewed_references(connection, row["id"], body.profile)
            profile = normalize_resume_dictionaries(
                connection,
                body.profile,
                reviewed_links
                | selected_resume_regions(connection, body.profile)
                | selected_resume_education_terms(
                    connection, body.profile, reviewed_links
                ),
            )
            saved_basic = dao.details(model.resume_basic, row["id"])
            profile.basic.work_start_year_inferred = bool(
                saved_basic
                and saved_basic[0]["work_start_year_inferred"]
                and saved_basic[0]["work_start_year"] == profile.basic.work_start_year
                and (
                    "work_start_month" not in profile.basic.model_fields_set
                    or (saved_basic[0]["work_start_month"] or 1)
                    == (profile.basic.work_start_month or 1)
                )
            )
            if row["confirmed_at"] is not None:
                profile = normalize_profile_contacts(profile, strict=True)
                if not has_candidate_name(profile):
                    raise BusinessError(
                        ErrorCode.INVALID_REQUEST, "已确认简历必须填写姓名"
                    )
            reviewed = (
                dao.snapshot(int(body.reviewed_parse_task_id))["parsed_json"]
                if body.reviewed_parse_task_id is not None
                else None
            )
            before = self.current_profile(dao, row) or ResumeProfile()
            guard = self.manual_protection(dao, row, before)
            guard.record(before, profile)
            self._store_manual_protection(dao, row["id"], guard)
            self.write_profile(
                dao,
                dict(row) | {"manual_profile_protection": guard.payload()},
                profile,
                **(
                    {"expected_talent": expected_talent}
                    if expected_talent is not None
                    else {}
                ),
            )
            if row["confirmed_at"] is None and row["status"] not in (
                ResumeStatus.PENDING,
                ResumeStatus.PARSING,
            ):
                dao.change_status(row["id"], ResumeStatus.REVIEW, self.actor)
            if reviewed is not None:
                previous = reviewed.get("previous_review_task_id")
                connection.execute(
                    update(model.resume_archive_state)
                    .where(model.resume_archive_state.c.resume_id == row["id"])
                    .values(backfill_review_task_id=previous)
                )
                dao.change_status(
                    row["id"],
                    ResumeStatus.REVIEW if previous else ResumeStatus.PARSED,
                    self.actor,
                )
                self._log(connection, row["id"], "完成重新解析冲突复核", body.reason)
            self._log(connection, row["id"], "修改简历资料", body.reason)
            return self._result(dao, row["id"])

    def talent_options(self, params: TalentSearch) -> Page[TalentOption]:
        t, basic = talent.c, model.resume_basic.c
        source = primary_resume_source()
        location = primary_resume_city(
            basic.current_city_code, basic.current_location_raw, basic.current_location
        )
        filters = [t.tenant_id == 0, t.is_deleted == 0, construction.available_talent()]
        if params.q:
            lookup = [
                basic.name.contains(params.q, autoescape=True),
                location.contains(params.q, autoescape=True),
            ]
            if (
                params.q.isascii()
                and params.q.isdecimal()
                and len(params.q) <= 19
                and int(params.q) < 2**63
            ):
                lookup.append(t.id == int(params.q))
            filters.append(or_(*lookup))
        with self.engine.connect() as connection:
            total = connection.scalar(
                select(func.count()).select_from(source).where(*filters)
            )
            rows = connection.execute(
                select(t.id, basic.name, location.label("current_location"))
                .select_from(source)
                .where(*filters)
                .order_by(basic.name, t.id)
                .offset(params.offset)
                .limit(params.page_size)
            ).mappings()
            return Page[TalentOption].from_request(
                params,
                [
                    TalentOption(
                        id=str(row["id"]),
                        name=row["name"],
                        current_location=row["current_location"],
                    )
                    for row in rows
                ],
                total,
            )

    def _refresh_owner(self, dao: ResumeDAO, owner) -> None:
        connection = dao.connection
        talent_id = owner["id"]
        sources = construction.active_sources(connection, talent_id)
        primary = next(
            (
                source
                for source in sources
                if source["id"] == owner["resume_primary_id"]
            ),
            sources[0] if sources else None,
        )
        fields = {"resume_primary_id": primary["id"] if primary else None}
        contacts = construction.active_contact_sources(
            connection, talent_id, fields["resume_primary_id"]
        )
        for contact_type, name in CONTACT_FIELD_NAMES.items():
            id_field = f"resume_contact_{name}_id"
            choices = [
                entry for entry in contacts if entry["contact_type"] == contact_type
            ]
            contact = next(
                (entry for entry in choices if entry["id"] == owner[id_field]),
                choices[0] if choices else None,
            )
            fields[id_field] = contact["id"] if contact else None
        connection.execute(
            update(talent)
            .where(talent.c.id == talent_id)
            .values(**fields, updated_by=self.actor, version=talent.c.version + 1)
        )
        construction.mark_profile_pending(connection, talent_id, self.actor)

    def _sync_source_identity(self, dao: ResumeDAO, row, talent_id, old, *, allowed):
        marks = (
            stored_prints(dao, self.crypto, row)
            if allowed and talent_id is not None
            else ()
        )
        construction.replace_identities(
            dao.connection, row, talent_id if allowed else None, marks, old, self.actor
        )

    def _project(self, dao: ResumeDAO, resume_id: int, profile: ResumeProfile) -> None:
        write_profile_rows(dao, resume_id, profile, self.crypto, self.actor)

    def write_profile(
        self,
        dao: ResumeDAO,
        row,
        profile: ResumeProfile,
        *,
        identity_changed: bool = True,
        backfill_task_id: int | None = None,
        expected_talent: tuple[int, int] | None = None,
    ) -> None:
        """Refresh the current draft or confirmed facts in the caller's transaction."""
        connection = dao.connection
        binding = (
            construction.current_binding(connection, row["id"])
            if row["confirmed_at"] is not None
            else None
        )
        if expected_talent is not None and (
            not binding or binding["talent_id"] != expected_talent[0]
        ):
            raise resume_conflict("人才主简历已变更，请刷新档案后重试")
        if binding:
            old = (
                lock_identity_changes(connection, row, self.crypto, profile)
                if identity_changed
                else ()
            )
            owner = construction.lock_talents(connection, [binding["talent_id"]]).get(
                binding["talent_id"]
            )
            if expected_talent is not None and (
                not owner
                or not owner["available"]
                or owner["version"] != expected_talent[1]
                or owner["resume_primary_id"] != row["id"]
            ):
                raise resume_conflict("人才档案或主简历已变更，请刷新后重试")
            self._store_profile(
                dao,
                row,
                profile,
                backfill_task_id=backfill_task_id,
            )
            if owner is not None:
                if identity_changed:
                    self._sync_source_identity(
                        dao,
                        row,
                        owner["id"],
                        old,
                        allowed=row["identity_match_allowed"],
                    )
                self._refresh_owner(dao, owner)
        else:
            if identity_changed:
                construction.expire_candidates(connection, row["id"], None, self.actor)
                if row["status"] == ResumeStatus.REVIEW and row["confirmed_at"] is None:
                    construction.sync_review_placeholder(
                        connection, row["id"], self.actor
                    )
            self._store_profile(
                dao,
                row,
                profile,
                backfill_task_id=backfill_task_id,
            )

    def _derive_saved_duration(self, dao, row, profile, as_of):
        stored = row.get("manual_profile_protection")
        confirmed = row["confirmed_at"] is not None
        if confirmed and stored is None:
            # The first reparse of a legacy résumé may have just reconstructed
            # its protection in this transaction, after this row was selected.
            stored = dao.connection.scalar(
                select(model.resume_archive_state.c.manual_profile_protection).where(
                    model.resume_archive_state.c.resume_id == row["id"]
                )
            )
        stored = stored or {}
        preserve = stored.get("workStartEdited") or (
            confirmed
            and (
                stored.get("unknownHistory")
                or (
                    profile.basic.work_start_year is not None
                    and not profile.basic.work_start_year_inferred
                )
            )
        )
        return derive_resume_work_duration(
            profile, as_of, preserve_start=bool(preserve)
        )

    def _store_profile(
        self,
        dao: ResumeDAO,
        row,
        profile: ResumeProfile,
        *,
        parse_task_id: int | None = None,
        backfill_task_id: int | None = None,
        confirmed_at=None,
        now: datetime | None = None,
    ) -> None:
        connection = dao.connection
        if backfill_task_id is None:
            # Backfills already derived their final values for the applied snapshot.
            profile = self._derive_saved_duration(
                dao,
                row,
                profile,
                (now or confirmed_at or database_now(connection)).date(),
            )
        self._project(dao, row["id"], profile)
        self._advance(
            connection,
            row,
            profile_parse_task_id=backfill_task_id
            or parse_task_id
            or row["profile_parse_task_id"],
            confirmed_at=confirmed_at
            if confirmed_at is not None
            else row["confirmed_at"],
        )
        sync_resume_mappings(
            connection,
            row["id"],
            profile,
            parse_task_id=parse_task_id,
            backfill_parse_task_id=backfill_task_id,
        )
        refresh_resume_portrait_knowledge(
            connection,
            row["id"],
            contacts=profile.contacts,
            candidate_name=profile.basic.name,
        )

    def _confirm_ownership(
        self,
        dao,
        row,
        profile,
        owner,
        old,
        *,
        method,
        reason,
        now,
        parse_task_id=None,
        decision=None,
    ):
        connection = dao.connection
        resume_id = row["id"]
        binding = construction.current_binding(connection, resume_id)
        if binding and (owner is None or owner["id"] != binding["talent_id"]):
            raise resume_conflict("简历已有其他归属，请先处理当前关联")
        outcome = "existing" if owner is not None else "new"
        if owner is None:
            talent_id = inserted(connection, talent, **actor_fields(self.actor))
            owner = construction.lock_talents(connection, [talent_id])[talent_id]
        talent_id = owner["id"]
        if binding is None:
            selected = None
            basis = {"outcome": outcome, "reason": redact_resume_text(reason)}
            if method == BindingMethod.AUTOMATIC:
                basis["ruleVersion"] = RULE_VERSION
                selected = (
                    next(
                        (
                            item
                            for item in decision.candidates
                            if item.talent_id == talent_id
                        ),
                        None,
                    )
                    if decision and decision.outcome == "existing"
                    else None
                )
                if selected:
                    basis.update(
                        {
                            "contactTypes": selected.evidence["contact_types"],
                            "corroboratingTypes": selected.evidence[
                                "corroborating_types"
                            ],
                        }
                    )
            construction.add_binding(
                connection,
                resume_id,
                talent_id,
                method,
                basis,
                self.actor,
                score=selected.score if selected is not None else None,
                evidence=selected.evidence if selected is not None else None,
            )
        self._store_profile(
            dao,
            row,
            profile,
            parse_task_id=parse_task_id,
            confirmed_at=now,
        )
        dao.change_status(resume_id, ResumeStatus.PARSED, self.actor)
        self._sync_source_identity(
            dao, row, talent_id, old, allowed=row["identity_match_allowed"]
        )
        self._refresh_owner(dao, owner)
        construction.expire_candidates(connection, resume_id, None, self.actor)

    def _locked_decision(self, connection, row, profile, *, auto_eligible):
        decision = evaluate_matches(
            connection, row, profile, self.crypto, auto_eligible=auto_eligible
        )
        if not decision.candidates:
            return decision, {}
        owners = construction.lock_talents(
            connection, [candidate[0] for candidate in decision.candidates]
        )
        decision = evaluate_matches(
            connection, row, profile, self.crypto, auto_eligible=auto_eligible
        )
        if decision.talent_id is not None and decision.talent_id not in owners:
            raise resume_conflict("人才归属线索已变化，请刷新后重试")
        return decision, owners

    def _current_identity_input(self, dao, row, profile) -> tuple[ResumeProfile, bool]:
        task_id = row["profile_parse_task_id"]
        snapshot = dao.snapshot(task_id) if task_id is not None else None
        if not snapshot:
            return identity_match_profile(profile, [], None, ())
        parsed = snapshot["parsed_json"] or {}
        ciphertext = parsed.get("evidence_cipher")
        evidence = (
            self.crypto.decrypt_parse_evidence(
                snapshot.get("evidence_context_id") or task_id, ciphertext
            )
            if ciphertext
            else [
                EvidenceItem.model_validate(item) for item in parsed.get("evidence", ())
            ]
        )
        if backfill := parsed.get("backfill"):
            paths = backfill["paths"]
            evidence = [
                item.model_copy(update={"field": paths[item.field]})
                for item in evidence
                if item.field in paths
            ]
        verified, eligible = identity_match_profile(
            profile, evidence, snapshot["raw_text"], parsed.get("warnings") or ()
        )
        if eligible and len(verified.contacts) < len(profile.contacts):
            original = (
                ResumeProfile.model_validate_json(
                    self.crypto.decrypt(cipher, b"profile:")
                ).contacts
                if (cipher := parsed.get("contacts_cipher"))
                else ()
            )

            def keys(contacts):
                canonical = normalize_profile_contacts(
                    ResumeProfile(contacts=list(contacts)), strict=False
                ).contacts
                return {(item.contact_type, item.value) for item in canonical} | {
                    (item.contact_type, item.value)
                    for item in contacts
                    if not normalize_contact_value(item)
                }

            eligible = keys(profile.contacts) <= keys(verified.contacts) | keys(
                original
            )
        return verified, eligible

    def confirm(self, resume_id: str, body: ConfirmResume) -> ResumeDetail:
        with construction.matching_transaction(self.engine) as connection:
            dao = ResumeDAO(connection)
            row = self._edit(dao, resume_id, body.expected_revision)
            if row["status"] != ResumeStatus.REVIEW:
                raise resume_conflict("当前简历不能确认入库")
            if isinstance(body.talent, KeepArchive):
                if row["confirmed_at"] is None or not construction.current_binding(
                    connection, row["id"]
                ):
                    raise resume_conflict("请先为简历确认人才归属")
                self._advance(connection, row, backfill_review_task_id=None)
                dao.change_status(row["id"], ResumeStatus.PARSED, self.actor)
                self._log(connection, row["id"], "保留当前档案并入库", body.reason)
                return self._result(dao, row["id"])
            if row["confirmed_at"] is not None:
                raise resume_conflict("当前简历已确认归属，请选择保留当前档案入库")
            current = self.current_profile(dao, row)
            if current is None or not has_candidate_name(current):
                raise BusinessError(ErrorCode.INVALID_REQUEST, "确认入库前请填写姓名")
            profile = normalize_profile_contacts(current, strict=True)
            profile = normalize_resume_dictionaries(
                connection,
                profile,
                reviewed_references(connection, row["id"], profile),
            )
            old = lock_identity_changes(connection, row, self.crypto, profile)
            binding = construction.current_binding(connection, row["id"])
            owner = None
            if isinstance(body.talent, ExistingTalent):
                talent_id = int(body.talent.talent_id)
                if binding and binding["talent_id"] != talent_id:
                    raise resume_conflict("简历已归属其他人才，请先处理归属")
                owner = construction.lock_talents(connection, [talent_id]).get(
                    talent_id
                )
                if body.talent.from_candidate:
                    pending = any(
                        item["talent_id"] == talent_id
                        and item["status"] == MatchStatus.PENDING
                        for item in construction.candidate_rows(connection, row["id"])
                    )
                    verified, _ = self._current_identity_input(dao, row, current)
                    fresh = evaluate_matches(
                        connection, row, verified, self.crypto, auto_eligible=False
                    )
                    if not pending or not any(
                        key == talent_id and evidence["can_confirm"]
                        for key, _, evidence in fresh.candidates
                    ):
                        raise resume_conflict("人才候选已变化，请重新查重或刷新")
                if owner is None or not owner["available"]:
                    raise resume_not_found("人才不存在或已经停用")
            elif binding:
                raise resume_conflict("简历已有归属，请选择已关联人才")
            self._confirm_ownership(
                dao,
                row,
                profile,
                owner,
                old,
                method=BindingMethod.MANUAL,
                reason=body.reason,
                now=database_now(connection),
            )
            self._log(connection, row["id"], "确认档案并归属人才", body.reason)
            return self._result(dao, row["id"])

    def recheck_talent(self, resume_id: str, body: ResumeAction) -> ResumeDetail:
        with construction.matching_transaction(self.engine) as connection:
            dao = ResumeDAO(connection)
            row = self._edit(dao, resume_id, body.expected_revision)
            if row["status"] != ResumeStatus.REVIEW or row["confirmed_at"] is not None:
                raise resume_conflict("当前简历不能重新查重")
            if not row["identity_match_allowed"]:
                raise resume_conflict("请先登记身份比对许可")
            if construction.current_binding(connection, row["id"]):
                raise resume_conflict("简历已有归属，请从人工确认继续")
            profile = self.current_profile(dao, row)
            if profile is None or not has_candidate_name(profile):
                raise BusinessError(
                    ErrorCode.INVALID_REQUEST, "请先保存可供核对的简历资料和姓名"
                )
            verified, auto_eligible = self._current_identity_input(dao, row, profile)
            old = lock_identity_changes(connection, row, self.crypto, verified)
            decision, owners = self._locked_decision(
                connection,
                row,
                verified,
                auto_eligible=auto_eligible,
            )
            if decision.outcome:
                self._confirm_ownership(
                    dao,
                    row,
                    verified,
                    owners.get(decision.talent_id),
                    old,
                    method=BindingMethod.AUTOMATIC,
                    reason=body.reason,
                    now=database_now(connection),
                    decision=decision,
                )
            else:
                construction.refresh_candidates(
                    connection, row["id"], decision.candidates, RULE_VERSION, self.actor
                )
                construction.sync_review_placeholder(connection, row["id"], self.actor)
                self._advance(connection, row)
            self._log(connection, row["id"], "复查人才归属", body.reason)
            return self._result(dao, row["id"])

    def reject_match_candidate(
        self, resume_id: str, talent_id: str, body: ResumeAction
    ) -> ResumeDetail:
        with self.engine.begin() as connection:
            dao = ResumeDAO(connection)
            row = self._edit(dao, resume_id, body.expected_revision)
            if row["status"] != ResumeStatus.REVIEW or row["confirmed_at"] is not None:
                raise resume_conflict("当前简历不在待复核状态")
            if not construction.decide_candidate(
                connection, row["id"], int(talent_id), MatchStatus.REJECTED, self.actor
            ):
                raise resume_conflict("人才候选已变化，请重新查重或刷新")
            construction.sync_review_placeholder(connection, row["id"], self.actor)
            self._advance(connection, row)
            self._log(connection, row["id"], "拒绝人才候选", body.reason)
            return self._result(dao, row["id"])

    def set_identity_match_permission(
        self, resume_id: str, body: IdentityMatchPermission
    ) -> ResumeDetail:
        with construction.matching_transaction(self.engine) as connection:
            dao = ResumeDAO(connection)
            row = self._edit(dao, resume_id, body.expected_revision)
            if bool(row["identity_match_allowed"]) == body.allowed:
                return self._result(dao, row["id"])
            if row["status"] == ResumeStatus.PARSING and body.allowed:
                raise resume_conflict("解析完成后可变更身份比对许可")
            binding = construction.current_binding(connection, row["id"])
            profile = (
                self.current_profile(dao, row) if binding and body.allowed else None
            )
            old = lock_identity_changes(
                connection, row, self.crypto, profile, allowed=body.allowed
            )
            owner_id = (
                binding["talent_id"]
                if binding and row["confirmed_at"] is not None
                else None
            )
            if owner_id is not None:
                construction.lock_talents(connection, [owner_id])
            self._sync_source_identity(dao, row, owner_id, old, allowed=body.allowed)
            if not body.allowed:
                construction.expire_candidates(connection, row["id"], None, self.actor)
                if row["status"] == ResumeStatus.REVIEW and row["confirmed_at"] is None:
                    construction.sync_review_placeholder(
                        connection, row["id"], self.actor
                    )
            self._advance(connection, row, identity_match_allowed=body.allowed)
            self._log(
                connection,
                row["id"],
                "登记身份比对许可" if body.allowed else "撤回身份比对许可",
                body.reason,
            )
            return self._result(dao, row["id"])

    def link_talent(self, resume_id: str, body: LinkTalent) -> ResumeDetail:
        with construction.matching_transaction(self.engine) as connection:
            dao = ResumeDAO(connection)
            row = self._edit(dao, resume_id, body.expected_revision)
            if row["confirmed_at"] is None:
                raise resume_conflict("请确认简历后再更改归属")
            binding = construction.current_binding(connection, row["id"])
            new_talent_id = int(body.talent_id)
            if binding and binding["talent_id"] == new_talent_id:
                return self._result(dao, row["id"])
            profile = self.current_profile(dao, row)
            old = lock_identity_changes(connection, row, self.crypto, profile)
            ids = [new_talent_id] + ([binding["talent_id"]] if binding else [])
            owners = construction.lock_talents(connection, ids)
            if new_talent_id not in owners or not owners[new_talent_id]["available"]:
                raise resume_not_found("人才不存在或已经停用")
            if binding:
                construction.close_binding(connection, binding["id"], self.actor)
            construction.add_binding(
                connection,
                row["id"],
                new_talent_id,
                BindingMethod.MANUAL,
                {"outcome": "existing", "reason": redact_resume_text(body.reason)},
                self.actor,
            )
            self._sync_source_identity(
                dao, row, new_talent_id, old, allowed=row["identity_match_allowed"]
            )
            for owner in owners.values():
                self._refresh_owner(dao, owner)
            self._advance(connection, row)
            refresh_resume_portrait_knowledge(
                connection,
                row["id"],
                contacts=profile.contacts if profile else (),
                candidate_name=profile.basic.name if profile else None,
            )
            self._log(connection, row["id"], "人工关联人才", body.reason)
            return self._result(dao, row["id"])

    def retain_review(self, resume_id: str, body: ResumeAction) -> ResumeDetail:
        with self.engine.begin() as connection:
            dao = ResumeDAO(connection)
            row = self._edit(dao, resume_id, body.expected_revision)
            if row["status"] != ResumeStatus.REVIEW:
                raise resume_conflict("当前简历不在待复核状态")
            self._advance(connection, row)
            self._log(connection, row["id"], "保留待复核", body.reason)
            return self._result(dao, row["id"])

    def invalidate(self, resume_id: str, body: ResumeAction) -> ResumeDetail:
        with construction.matching_transaction(self.engine) as connection:
            dao = ResumeDAO(connection)
            row = self._edit(dao, resume_id, body.expected_revision, allow_invalid=True)
            if row["status"] == ResumeStatus.INVALID:
                return self._result(dao, row["id"])
            dao.cancel_active_tasks(row["id"], database_now(connection), self.actor)
            old = lock_identity_changes(connection, row, self.crypto)
            binding = construction.current_binding(connection, row["id"])
            owners = (
                construction.lock_talents(connection, [binding["talent_id"]])
                if binding
                else {}
            )
            dao.change_status(
                row["id"],
                ResumeStatus.INVALID,
                self.actor,
                invalid_reason=redact_resume_text(body.reason),
            )
            if binding:
                construction.close_binding(connection, binding["id"], self.actor)
            self._sync_source_identity(dao, row, None, old, allowed=False)
            construction.expire_candidates(connection, row["id"], None, self.actor)
            if (row["portrait_knowledge_snapshot"] or {}).get("semantic"):
                from app.services.resume.archive_semantics_review import (
                    sync_archive_semantic_occurrences,
                )

                sync_archive_semantic_occurrences(connection, row["id"], None)
            for owner in owners.values():
                self._refresh_owner(dao, owner)
            self._advance(connection, row)
            self._log(connection, row["id"], "标记无效", body.reason)
            return self._result(dao, row["id"])

    def _latest(self, connection, resume_id: int, *, lock: bool = True):
        table = model.resume_parse_task.c
        query = (
            select(*RESUME_ATTEMPT_COLUMNS)
            .where(
                table.resume_id == resume_id,
                table.batch_type == ParseBatchType.RESUME,
                table.is_deleted == 0,
            )
            .order_by(table.attempt_no.desc())
            .limit(1)
        )
        return one(connection, query.with_for_update() if lock else query)

    def retry(self, resume_id: str, body: ResumeAction) -> ResumeDetail:
        with self.engine.begin() as connection:
            dao = ResumeDAO(connection)
            row = self._edit(dao, resume_id, body.expected_revision)
            latest = self._latest(connection, row["id"])
            if latest and latest["status"] in (
                ParseStatus.PENDING,
                ParseStatus.RUNNING,
            ):
                raise resume_conflict("已有解析任务正在排队或执行")
            if not row["file_id"] and row["structured_content"] is None:
                raise resume_conflict("原始输入不可用，请换件接入")
            dao.next_attempt(row["id"], self.actor)
            dao.change_status(row["id"], ResumeStatus.PENDING, self.actor)
            self._advance(connection, row)
            self._log(connection, row["id"], "提交重新解析", body.reason)
            return self._result(dao, row["id"])

    def cancel(self, resume_id: str, body: ResumeAction) -> ResumeDetail:
        with self.engine.begin() as connection:
            dao = ResumeDAO(connection)
            row = self._record(dao, resume_id, lock=True)
            latest = self._latest(connection, row["id"])
            if (
                latest
                and latest["status"] == ParseStatus.CANCELLED
                and row["status"] in (ResumeStatus.PARSED, ResumeStatus.REVIEW)
            ):
                return self._result(dao, row["id"])
            row = self._edit(dao, resume_id, body.expected_revision)
            if not latest or latest["status"] not in (
                ParseStatus.PENDING,
                ParseStatus.RUNNING,
            ):
                raise resume_conflict("当前没有可取消的解析任务")
            dao.cancel_active_tasks(row["id"], database_now(connection), self.actor)
            status = (
                ResumeStatus.PARSED
                if row["confirmed_at"] is not None
                and not row["backfill_review_task_id"]
                else ResumeStatus.REVIEW
            )
            dao.change_status(row["id"], status, self.actor)
            self._advance(connection, row)
            self._log(connection, row["id"], "取消当前解析", body.reason)
            return self._result(dao, row["id"])

    def claim(
        self, resume_id: int, task_id: int, owner: str, lease_seconds: int
    ) -> Mapping | None:
        with self.engine.begin() as connection:
            dao = ResumeDAO(connection)
            row = dao.get(resume_id, lock=True)
            if not row or row["status"] != ResumeStatus.PENDING:
                return None
            task = self._latest(connection, resume_id)
            if (
                not task
                or task["id"] != task_id
                or task["status"] != ParseStatus.PENDING
            ):
                return None
            now = database_now(connection)
            if not dao.claim_task(
                task_id, owner, now, now + timedelta(seconds=lease_seconds)
            ):
                return None
            dao.change_status(resume_id, ResumeStatus.PARSING, self.actor)
            result = dict(row) | {
                "lease_expire_at": now + timedelta(seconds=lease_seconds),
            }
            if task["target_revision"] is not None:
                result["revision"] = task["target_revision"]
            task_table = model.resume_parse_task.c
            previous = one(
                connection,
                select(task_table.id, task_table.status)
                .where(
                    task_table.resume_id == resume_id,
                    task_table.batch_type == ParseBatchType.RESUME,
                    task_table.attempt_no < task["attempt_no"],
                    task_table.is_deleted == 0,
                    # Expired cloud retries do not produce a snapshot. Keep
                    # looking back to the last attempt that ran the parser.
                    or_(
                        task_table.target_revision.is_(None),
                        task_table.failure_code.is_(None),
                        task_table.failure_code != "LEASE_EXPIRED",
                    ),
                )
                .order_by(task_table.attempt_no.desc())
                .limit(1),
            )
            retained = dao.snapshot(task_id)
            pasted = (row["credentials"] or {}).get("inputKind") == "paste"
            if (
                retained is None
                and previous
                and (
                    previous["status"] in (ParseStatus.FAILED, ParseStatus.CANCELLED)
                    or pasted
                )
            ):
                retained = dao.snapshot(previous["id"])
            saved_source = (retained["parsed_json"] or {}) if retained else {}
            if (
                retained
                and (pasted or saved_source.get("raw_only"))
                and saved_source.get("extraction_complete", True)
                and retained["raw_text"]
            ):
                result["reusable_raw_text"] = retained["raw_text"]
                result["reusable_warnings"] = saved_source.get("warnings", [])
            return result

    def checkpoint_source(
        self,
        resume_id: int,
        task_id: int,
        owner: str,
        source: SourceText,
        parser_version: str,
    ) -> bool:
        with self.engine.begin() as connection:
            dao = ResumeDAO(connection)
            row = dao.get(resume_id, lock=True)
            if not row or row["status"] == ResumeStatus.INVALID:
                return False
            task = self._latest(connection, resume_id)
            if (
                not task
                or task["id"] != task_id
                or task["status"] != ParseStatus.RUNNING
                or task["locked_by"] != owner
                or task["lease_expire_at"] is None
                or task["lease_expire_at"] <= database_now(connection)
            ):
                return False
            saved = dao.snapshot(task_id)
            if saved is None:
                dao.add_snapshot(
                    task_id,
                    self.actor,
                    parser_version=parser_version,
                    raw_text=source.value,
                    parsed_json=raw_parse_snapshot(
                        source.value,
                        source.warnings,
                        extraction_complete=source.extraction_complete,
                    ),
                )
            elif (
                source.extraction_complete
                and (saved["parsed_json"] or {}).get("extraction_complete") is False
            ):
                dao.complete_snapshot(
                    saved["id"],
                    self.actor,
                    parser_version=parser_version,
                    raw_text=source.value,
                    parsed_json=raw_parse_snapshot(source.value, source.warnings),
                )
        return True

    def _record_parse_result(
        self, dao, task_id, checkpoint, parser_version, raw_text, parsed_json
    ):
        if checkpoint is None:
            dao.add_snapshot(
                task_id,
                self.actor,
                parser_version=parser_version,
                raw_text=raw_text,
                parsed_json=parsed_json,
            )
        else:
            dao.complete_snapshot(
                checkpoint["id"],
                self.actor,
                parser_version=parser_version,
                parsed_json=parsed_json,
            )

    def _queue_cloud_retry(self, dao, row, task, finished_at, claimed_revision):
        delay = CLOUD_RETRY_DELAYS[min(task["attempt_no"], len(CLOUD_RETRY_DELAYS)) - 1]
        # Follow the revision created by the requeue only while the current
        # parse is still allowed to update the draft.
        target_revision = (
            claimed_revision + 1
            if claimed_revision == row["revision"]
            else claimed_revision
        )
        dao.next_attempt(
            row["id"],
            self.actor,
            retry_at=finished_at + timedelta(seconds=delay),
            target_revision=target_revision,
            failure_reason=CLOUD_RETRY_REASON,
        )
        dao.change_status(row["id"], ResumeStatus.PENDING, self.actor)
        self._log(dao.connection, row["id"], "百炼解析等待重试", CLOUD_RETRY_REASON)

    def _finish_failed_parse(
        self,
        dao: ResumeDAO,
        row,
        task,
        checkpoint,
        raw_text: str | None,
        outcome: ParseOutcome,
        *,
        now: datetime,
        claimed_revision: int,
    ) -> bool:
        """Record the failed attempt before requeuing or changing the archive status."""
        connection = dao.connection
        resume_id, task_id = row["id"], task["id"]
        code = outcome.failure_code or "NO_PROFILE"
        if not PARSE_FAILURE_CODE_RE.fullmatch(code):
            code = "PARSE_FAILED"
        if outcome.transient and not code.startswith("TRANSIENT_"):
            code = ("TRANSIENT_" + code)[:64]
        failure = (redact_resume_text(outcome.failure_reason) or "简历解析失败")[:1000]
        if not dao.finish_task(
            task_id,
            task["locked_by"],
            now,
            ParseStatus.FAILED,
            parser_version=outcome.parser_version,
            failure_code=code,
            failure_reason=failure,
            parsing=outcome.parsing,
            mapping=outcome.mapping,
        ):
            return False
        if raw_text and raw_text.strip():
            source_meta = (
                (checkpoint["parsed_json"] or {}) if checkpoint is not None else {}
            )
            warnings = outcome.warnings or source_meta.get("warnings", [])
            self._record_parse_result(
                dao,
                task_id,
                checkpoint,
                outcome.parser_version,
                raw_text,
                raw_parse_snapshot(
                    raw_text,
                    warnings,
                    extraction_complete=source_meta.get(
                        "extraction_complete", outcome.extraction_complete
                    ),
                ),
            )
        if code in CLOUD_RETRY_CODES and row["status"] == ResumeStatus.PARSING:
            self._queue_cloud_retry(dao, row, task, now, claimed_revision)
            self._advance(connection, row)
            return True
        if row["revision"] == claimed_revision or row["status"] == ResumeStatus.PARSING:
            if row["confirmed_at"] is not None:
                status = (
                    ResumeStatus.REVIEW
                    if row["backfill_review_task_id"]
                    else ResumeStatus.PARSED
                )
            else:
                status = (
                    ResumeStatus.REVIEW
                    if self.current_profile(dao, row) is not None
                    else ResumeStatus.FAILED
                )
            dao.change_status(resume_id, status, self.actor)
        self._advance(connection, row)
        self._log(connection, resume_id, "解析失败", failure)
        return True

    def _plan_confirmed_backfill(
        self, dao, row, candidate, evidence, outcome, *, persist_guard
    ):
        current = self.current_profile(dao, row)
        if current is None:
            return None
        if any(
            w in {REVIEW_MISSING, REVIEW_FALLBACK, REVIEW_FILENAME, REVIEW_HEADER}
            or "多人" in w
            or "疑似非简历" in w
            for w in outcome.warnings
        ):
            return current, None, BackfillResult(current, (), ("basic.name",), {})
        guard = self.manual_protection(dao, row, current, persist=persist_guard)
        _, name_and_contact_proven = identity_match_profile(
            candidate, evidence, outcome.raw_text, ()
        )
        same_name = resume_compact_key(current.basic.name or "") == resume_compact_key(
            candidate.basic.name or ""
        )
        result = backfill_profile(
            current,
            candidate,
            evidence,
            outcome.raw_text,
            protection=guard,
            allow_new_contacts=same_name and name_and_contact_proven,
        )
        if "basic.name" in result.conflicts and not same_name:
            result = BackfillResult(current, (), ("basic.name",), {})
        return current, guard, result

    def _confirmed_backfill(self, dao, row, binding, candidate, evidence, outcome):
        planned = self._plan_confirmed_backfill(
            dao, row, candidate, evidence, outcome, persist_guard=True
        )
        if planned is None:
            return None
        current, guard, result = planned
        if not result.filled:
            return result
        lock_identity_changes(dao.connection, row, self.crypto, result.profile)
        owner = construction.lock_talents(dao.connection, [binding["talent_id"]]).get(
            binding["talent_id"]
        )
        if owner is None or not owner["available"]:
            return None
        if row["identity_match_allowed"] and len(result.profile.contacts) > len(
            current.contacts
        ):
            additions = result.profile.contacts[len(current.contacts) :]
            keys = [
                mark.key
                for contact in additions
                for mark in contact_prints(self.crypto, contact)
            ]
            if any(
                hit["talent_id"] != binding["talent_id"]
                for hit in construction.match_identities(dao.connection, keys)
            ):
                result = backfill_profile(
                    current, candidate, evidence, outcome.raw_text, protection=guard
                )
        return result

    @staticmethod
    def _same_reviewed_value(path, prior, current):
        # Include raw geographic labels and the surrounding row identity. The same
        # array index can refer to a different experience after a new extraction.
        pieces = path.split(".")
        if len(pieces) == 2:
            section, field = pieces
            before, after = prior.get(section, {}), current.get(section, {})
            return before.get(field) is not None and all(
                before.get(key) == after.get(key) for key in (field, field + "Raw")
            )
        if len(pieces) != 3 or not pieces[1].isdigit():
            return False
        section, ordinal, field = pieces
        index = int(ordinal)
        before, after = prior.get(section, []), current.get(section, [])
        return (
            index < min(len(before), len(after))
            and before[index].get(field) is not None
            and (
                before[index] == after[index]
                or (
                    section == "links"
                    and field in {"url", "linkType"}
                    and same_homepage(before[index], after[index])
                )
            )
        )

    def _remaining_review(self, dao, pending_task_id, parsed, profile, backfill):
        """Keep earlier unresolved attempts unless this attempt repeats all their disputes."""
        if not pending_task_id:
            return None
        previous = dao.snapshot(pending_task_id)["parsed_json"]
        prior_fields = previous["backfill"]["conflicts"]
        if all(path in backfill.paths for path in prior_fields):
            prior = ResumeProfile.model_validate(previous["profile"])
            if cipher := previous.get("contacts_cipher"):
                prior.contacts = ResumeProfile.model_validate_json(
                    self.crypto.decrypt(cipher, b"profile:")
                ).contacts
            before = prior.model_dump(mode="json", by_alias=True)
            after = profile.model_dump(mode="json", by_alias=True)
            if all(
                self._same_reviewed_value(path, before, after) for path in prior_fields
            ):
                return previous.get("previous_review_task_id")
        repeated = (
            set(prior_fields) <= set(backfill.conflicts)
            and previous["profile"] == parsed["profile"]
            and previous.get("evidence") == parsed["evidence"]
        )
        if repeated and any(path.startswith("contacts.") for path in prior_fields):
            cipher = previous.get("contacts_cipher")
            repeated = (
                bool(cipher)
                and ResumeProfile.model_validate_json(
                    self.crypto.decrypt(cipher, b"profile:")
                ).contacts
                == profile.contacts
            )
        return previous.get("previous_review_task_id") if repeated else pending_task_id

    def finish(
        self,
        resume_id: int,
        task_id: int,
        owner: str,
        claimed_revision: int,
        outcome: ParseOutcome,
    ) -> bool:
        with construction.matching_transaction(self.engine) as connection:
            dao = ResumeDAO(connection)
            row = dao.get(resume_id, lock=True)
            if not row or row["status"] == ResumeStatus.INVALID:
                return False
            task = self._latest(connection, resume_id)
            if task is None or task["id"] != task_id:
                return False
            now = database_now(connection)
            if (
                task["status"] != ParseStatus.RUNNING
                or task["locked_by"] != owner
                or task["lease_expire_at"] is None
                or task["lease_expire_at"] <= now
            ):
                return False
            checkpoint = dao.snapshot(task_id)
            raw_text = (
                checkpoint["raw_text"] if checkpoint is not None else outcome.raw_text
            )
            profile = outcome.profile
            if outcome.failure_code or profile is None:
                return self._finish_failed_parse(
                    dao,
                    row,
                    task,
                    checkpoint,
                    raw_text,
                    outcome,
                    now=now,
                    claimed_revision=claimed_revision,
                )
            profile = normalize_resume_dictionaries(
                connection,
                profile,
                reviewed_references(connection, resume_id, profile),
            )
            profile.basic.work_start_year_inferred = False
            profile = derive_resume_work_duration(profile, now.date())
            evidence = [EvidenceItem.model_validate(item) for item in outcome.evidence]
            same_revision = row["revision"] == claimed_revision
            if same_revision:
                profile, evidence = restore_skill_levels(
                    profile, evidence, outcome.raw_text
                )
            secrets = tuple(item.value for item in profile.contacts)
            preview = redact_resume_text(raw_text, secrets)
            safe_evidence = [
                item.model_copy(
                    update={
                        "field": redact_resume_text(item.field, secrets),
                        "quote": redact_resume_text(item.quote, secrets),
                        "location": redact_resume_text(item.location, secrets),
                    }
                ).model_dump(mode="json")
                for item in evidence
            ]
            confirmation = profile
            backfill = None
            applied = None
            warnings = [
                redact_resume_text(warning, secrets) for warning in outcome.warnings
            ]
            decision = None
            target = None
            old = ()
            if same_revision:
                binding = construction.current_binding(connection, resume_id)
                if binding and row["confirmed_at"] is not None:
                    candidate, _ = restore_skill_levels(
                        outcome.profile, evidence, outcome.raw_text
                    )
                    backfill = self._confirmed_backfill(
                        dao, row, binding, candidate, evidence, outcome
                    )
                    if backfill is not None and backfill.filled:
                        applied = normalize_backfill_dictionaries(
                            connection,
                            backfill.profile,
                            backfill.filled,
                            reviewed_references(
                                connection, resume_id, backfill.profile
                            ),
                        )
                        applied = self._derive_saved_duration(
                            dao, row, applied, now.date()
                        )
                    if backfill is not None and backfill.conflicts:
                        warnings.insert(
                            0,
                            f"{len(backfill.conflicts)} 项解析字段存在冲突，请在原文与证据中复核。",
                        )
                elif binding is None and row["confirmed_at"] is None:
                    confirmation, eligible = identity_match_profile(
                        profile, evidence, outcome.raw_text, outcome.warnings
                    )
                    old = lock_identity_changes(
                        connection, row, self.crypto, confirmation
                    )
                    decision, owners = self._locked_decision(
                        connection,
                        row,
                        confirmation,
                        auto_eligible=eligible,
                    )
                    target = owners.get(decision.talent_id)
            now = database_now(connection)
            if not dao.finish_task(
                task_id,
                owner,
                now,
                ParseStatus.SUCCEEDED,
                parser_version=outcome.parser_version,
                parsing=outcome.parsing,
                mapping=outcome.mapping,
            ):
                return False
            parsed = {
                "profile": profile.model_dump(mode="json", exclude={"contacts"}),
                "contacts_cipher": self.crypto.encrypt_profile(
                    ResumeProfile(contacts=profile.contacts)
                ).decode("ascii")
                if profile.contacts
                else None,
                "evidence": safe_evidence,
                "evidence_cipher": self.crypto.encrypt_parse_evidence(
                    task_id, evidence
                ),
                "warnings": warnings,
                "redacted_text": preview[:MAX_PREVIEW_LENGTH] if preview else None,
                "text_truncated": bool(preview and len(preview) > MAX_PREVIEW_LENGTH),
                "source_text_truncated": source_text_truncated(outcome.warnings),
            }
            pending_review = row["backfill_review_task_id"]
            if backfill is not None:
                previous_source = row["profile_parse_task_id"]
                parsed["backfill"] = {
                    "previousProfileTaskId": str(previous_source)
                    if previous_source
                    else None,
                    "filled": list(backfill.filled),
                    "conflicts": list(backfill.conflicts),
                    "paths": backfill.paths,
                }
                pending_review = self._remaining_review(
                    dao, pending_review, parsed, profile, backfill
                )
                if backfill.conflicts:
                    parsed["previous_review_task_id"] = pending_review
                    pending_review = task_id
            if applied is not None:
                parsed["applied_profile"] = applied.model_dump(
                    mode="json", exclude={"contacts"}
                )
                parsed["applied_contacts_cipher"] = (
                    self.crypto.encrypt_profile(
                        ResumeProfile(contacts=applied.contacts)
                    ).decode("ascii")
                    if applied.contacts
                    else None
                )
            self._record_parse_result(
                dao,
                task_id,
                checkpoint,
                outcome.parser_version,
                raw_text,
                parsed,
            )
            automatic = target is not None or (
                decision is not None and decision.outcome == "new"
            )
            if automatic:
                self._confirm_ownership(
                    dao,
                    row,
                    confirmation,
                    target,
                    old,
                    method=BindingMethod.AUTOMATIC,
                    reason="依据可信解析证据确定归属",
                    now=now,
                    parse_task_id=task_id,
                    decision=decision,
                )
            elif applied is not None:
                self.write_profile(
                    dao,
                    row,
                    applied,
                    backfill_task_id=task_id,
                )
            elif same_revision and row["confirmed_at"] is None:
                if decision is not None:
                    construction.refresh_candidates(
                        connection,
                        resume_id,
                        decision.candidates,
                        RULE_VERSION,
                        self.actor,
                    )
                self._store_profile(
                    dao,
                    row,
                    profile,
                    parse_task_id=task_id,
                    now=now,
                )
            else:
                self._advance(connection, row)
            if pending_review != row["backfill_review_task_id"]:
                connection.execute(
                    update(model.resume_archive_state)
                    .where(model.resume_archive_state.c.resume_id == resume_id)
                    .values(backfill_review_task_id=pending_review)
                )
            if not automatic:
                status = (
                    ResumeStatus.PARSED
                    if row["confirmed_at"] is not None and not pending_review
                    else ResumeStatus.REVIEW
                )
                dao.change_status(resume_id, status, self.actor)
            action, reason = "解析完成", None
            if automatic:
                action = "解析完成并自动确认"
            elif backfill is not None:
                action = "重新解析回补"
                reason = f"按原文补齐 {len(backfill.filled)} 项，{len(backfill.conflicts)} 项待复核"
            elif not same_revision or row["confirmed_at"] is not None:
                reason = "保留现有简历资料，解析结果可在记录中查看"
            self._log(connection, resume_id, action, reason)
            return True

    def recover(self, limit: int, max_attempts: int) -> dict[str, int]:
        log_job_step(
            "Parse recovery scanning limit=%d max_attempts=%d", limit, max_attempts
        )
        task = model.resume_parse_task.c
        later = model.resume_parse_task.alias("later_attempt").c
        with self.engine.connect() as connection:
            now = database_now(connection)
            expired = ResumeDAO(connection).expired_tasks(now, limit)
            # Earlier workers closed cloud failures without queueing a new attempt.
            transient = (
                connection.execute(
                    select(task.id, task.resume_id)
                    .join(model.resume, model.resume.c.id == task.resume_id)
                    .where(
                        model.resume.c.status == ResumeStatus.FAILED,
                        model.resume.c.is_deleted == 0,
                        task.status == ParseStatus.FAILED,
                        task.batch_type == ParseBatchType.RESUME,
                        task.is_deleted == 0,
                        or_(
                            task.attempt_no < max_attempts,
                            task.failure_code.in_(CLOUD_RETRY_CODES),
                        ),
                        task.failure_code.startswith("TRANSIENT_", autoescape=True),
                        task.finished_at <= now - timedelta(seconds=30),
                        ~exists(
                            select(1).where(
                                later.resume_id == task.resume_id,
                                later.batch_type == ParseBatchType.RESUME,
                                later.attempt_no > task.attempt_no,
                                later.is_deleted == 0,
                            )
                        ),
                    )
                    .order_by(task.finished_at, task.id)
                    .limit(max(0, limit - len(expired)))
                )
                .mappings()
                .all()
                if len(expired) < limit
                else []
            )
        log_job_step(
            "Parse recovery candidates expired_leases=%d transient_failures=%d",
            len(expired),
            len(transient),
        )
        counts = {"expired": 0, "requeued": 0}
        skipped = closed_without_retry = 0
        for candidate in (*expired, *transient):
            with self.engine.begin() as connection:
                dao = ResumeDAO(connection)
                row = dao.get(candidate["resume_id"], lock=True)
                if not row or row["status"] == ResumeStatus.INVALID:
                    skipped += 1
                    continue
                latest = self._latest(connection, row["id"])
                if not latest or latest["id"] != candidate["id"]:
                    skipped += 1
                    continue
                now = database_now(connection)
                is_expired = latest["status"] == ParseStatus.RUNNING
                if is_expired and not dao.expire_task(latest["id"], now, self.actor):
                    skipped += 1
                    continue
                if is_expired:
                    counts["expired"] += 1
                elif (
                    latest["status"] != ParseStatus.FAILED
                    or not (latest["failure_code"] or "").startswith("TRANSIENT_")
                    or row["status"] != ResumeStatus.FAILED
                ):
                    skipped += 1
                    continue
                if (
                    is_expired
                    and latest["target_revision"] is not None
                    and row["status"] == ResumeStatus.PARSING
                ):
                    self._queue_cloud_retry(
                        dao, row, latest, now, latest["target_revision"]
                    )
                    counts["requeued"] += 1
                elif not is_expired and latest["failure_code"] in CLOUD_RETRY_CODES:
                    self._queue_cloud_retry(
                        dao, row, latest, latest["finished_at"], row["revision"]
                    )
                    counts["requeued"] += 1
                elif latest["attempt_no"] < max_attempts and row["status"] in (
                    ResumeStatus.PARSING,
                    ResumeStatus.FAILED,
                ):
                    dao.next_attempt(row["id"], self.actor)
                    dao.change_status(row["id"], ResumeStatus.PENDING, self.actor)
                    self._log(
                        connection, row["id"], "追加解析重试", TRANSIENT_PARSE_REASON
                    )
                    counts["requeued"] += 1
                elif is_expired and row["status"] == ResumeStatus.PARSING:
                    status = (
                        ResumeStatus.REVIEW
                        if self.current_profile(dao, row) is not None
                        else ResumeStatus.FAILED
                    )
                    dao.change_status(row["id"], status, self.actor)
                    self._log(connection, row["id"], "解析租约已过期")
                    closed_without_retry += 1
                self._advance(connection, row)
        log_job_step(
            "Parse recovery recheck skipped=%d closed_without_retry=%d",
            skipped,
            closed_without_retry,
        )
        return counts
