"""Read and update current résumés, review decisions, and parse attempts."""

from collections.abc import Callable, Mapping
from datetime import datetime, timedelta

from sqlalchemy import exists, func, or_, select, update
from sqlalchemy.engine import Connection, Engine

from app.common.constants.database_constants import DATABASE_TIME_ZONE
from app.common.constants.resume_constants import (
    CONTACT_FIELD_NAMES,
    DEFAULT_RESUME_ACTOR,
    MAX_PREVIEW_LENGTH,
    PARSE_FAILURE_CODE_RE,
    RESUME_DOMAIN,
    TRANSIENT_PARSE_REASON,
)
from app.common.enums.resume_enums import ParseStatus, ResumeStatus
from app.common.util.database_util import (
    actor_fields,
    database_now,
    inserted,
    one,
)
from app.common.util.datetime_util import api_time
from app.common.util.resume_contact_mask import ResumeContactMask
from app.common.util.resume_crypto_util import ResumeCrypto
from app.common.util.resume_file_util import SourceText
from app.common.util.resume_profile_util import (
    decode_education_flag,
    derive_resume_work_duration,
    detail_database_fields,
    detail_profile_fields,
    has_candidate_name,
    normalize_contact_value,
    normalize_profile_contacts,
    profile_has_sufficient_evidence,
    redact_resume_text,
    talent_profile_fields,
)
from app.common.util.resume_response_util import (
    parse_attempt_response,
    resume_item_response,
)
from app.common.util.resume_source_util import (
    needs_original_attributes,
    needs_quote_recovery,
    recover_original_attributes,
    recover_source_quotes,
    source_text_truncated,
)
from app.common.util.text_util import normalize_phone
from app.core.config import Settings
from app.dao.resume import ResumeDAO
from app.dao.resume_projection import (
    PROFILE_COLLECTION_TABLES,
    PROFILE_SINGLETON_TABLES,
    resume_page_previews,
    resume_search_filters,
    resume_search_projection,
)
from app.dao.system import list_operation_logs, write_operation_log
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.exception.resume_errors import resume_conflict, resume_not_found
from app.models import resume as model
from app.models.talent import talent, talent_resume
from app.schemas.common.response import Page
from app.schemas.resume.profile import Contact, ResumeProfile
from app.schemas.resume.request import (
    ConfirmResume,
    ExistingTalent,
    LinkTalent,
    ResumeAction,
    ResumeSearch,
    SaveResume,
    TalentSearch,
)
from app.schemas.resume.response import (
    EvidenceItem,
    HistoryItem,
    ParseAttempt,
    ParseEvidence,
    ParseSource,
    ResumeDetail,
    ResumeList,
    SourceEvidence,
    TalentOption,
)
from app.services.resume.dictionary import (
    normalize_resume_dictionaries,
    resume_dictionary_labels,
)
from app.services.resume.mapping_index import reviewed_references, sync_resume_mappings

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
            today = datetime.now(DATABASE_TIME_ZONE).date()
            items = [
                resume_item_response(
                    row,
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

    def _binding(self, connection, resume_id: int):
        table = talent_resume
        query = select(table).where(
            table.c.resume_id == resume_id, table.c.is_deleted == 0
        )
        # The DDL ownership contract serializes binding changes by first locking
        # the owning résumé. An absent binding should not lock an index gap.
        return one(connection, query)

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
        resume_id = row["id"]
        payload = {}
        for name, table in PROFILE_SINGLETON_TABLES.items():
            values = dao.details(table, resume_id)
            if values:
                payload[name] = detail_profile_fields(values[0])
        work = dao.details(model.resume_work_experience, resume_id)
        positions = {entry["id"]: index for index, entry in enumerate(work)}
        for name, table in PROFILE_COLLECTION_TABLES.items():
            entries = work if name == "work" else dao.details(table, resume_id)
            payload[name] = [detail_profile_fields(entry) for entry in entries]
            if name == "education":
                for item in payload[name]:
                    item["is_ongoing"] = decode_education_flag(item["is_ongoing"])
                    item["is_full_time"] = decode_education_flag(item["is_full_time"])
            elif name == "projects":
                for item, entry in zip(payload[name], entries):
                    item["work_index"] = positions.get(entry["work_experience_id"])
        payload["contacts"] = [
            Contact(
                contact_type=entry["contact_type"],
                value=self.crypto.decrypt(entry["value_cipher"], b"contact:").decode(),
            )
            for entry in dao.details(model.resume_contact, resume_id)
        ]
        return ResumeProfile.model_validate(payload) if any(payload.values()) else None

    def _detail(self, dao: ResumeDAO, row) -> ResumeDetail:
        connection = dao.connection
        resume_id = row["id"]
        statement, _, _ = resume_search_projection()
        summary = one(connection, statement.where(model.resume.c.id == resume_id))
        education, work = resume_page_previews(connection, [summary])
        binding = self._binding(connection, resume_id)
        profile = self.current_profile(dao, row)
        latest = self._latest(connection, resume_id, lock=False)
        return ResumeDetail(
            **resume_item_response(
                summary,
                education=education.get(resume_id, ()),
                work=work.get(resume_id, ()),
            ).model_dump(),
            revision=row["revision"],
            profile=profile,
            profile_parse_task_id=str(row["profile_parse_task_id"])
            if row["profile_parse_task_id"]
            else None,
            talent_id=str(binding["talent_id"]) if binding else None,
            latest_task=parse_attempt_response(latest) if latest else None,
            invalid_reason=redact_resume_text(row["invalid_reason"]),
            history=self._history(connection, resume_id),
            dictionary_labels=resume_dictionary_labels(connection, profile)
            if profile
            else {},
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
            masked = []
            contacts = (
                self._parse_contacts(dao, row, task_key, parsed)
                if mask_contacts
                else []
            )
            if ciphertext := parsed.get("evidence_cipher"):
                evidence = [
                    SourceEvidence.model_validate(item.model_dump())
                    for item in self.crypto.decrypt_parse_evidence(task_key, ciphertext)
                ]
            else:
                masked = [
                    EvidenceItem.model_validate(item)
                    for item in parsed.get("evidence", ())
                ]
                if not mask_contacts and raw and needs_quote_recovery(masked):
                    contacts = self._parse_contacts(dao, row, task_key, parsed)
                evidence = recover_source_quotes(
                    masked, raw, snapshot["parser_version"], contacts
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

    def _parse_contacts(self, dao, row, task_id: int, parsed) -> list[Contact]:
        if cipher := parsed.get("contacts_cipher"):
            return ResumeProfile.model_validate_json(
                self.crypto.decrypt(cipher, b"profile:")
            ).contacts
        if row["profile_parse_task_id"] == task_id:
            profile = self.current_profile(dao, row)
            return profile.contacts if profile else []
        return []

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
        connection.execute(
            update(model.resume)
            .where(model.resume.c.id == row["id"])
            .values(revision=row["revision"] + 1, updated_by=self.actor, **changes)
        )

    def _result(self, dao, resume_id: int):
        return self._detail(dao, self._record(dao, resume_id))

    def save_profile(self, resume_id: str, body: SaveResume) -> ResumeDetail:
        with self.engine.begin() as connection:
            dao = ResumeDAO(connection)
            row = self._edit(dao, resume_id, body.expected_revision)
            profile = normalize_resume_dictionaries(
                connection,
                body.profile,
                reviewed_references(connection, row["id"], body.profile),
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
            self.write_profile(dao, row, profile)
            if row["confirmed_at"] is None and row["status"] not in (
                ResumeStatus.PENDING,
                ResumeStatus.PARSING,
            ):
                dao.change_status(row["id"], ResumeStatus.REVIEW, self.actor)
            self._log(connection, row["id"], "修改简历资料", body.reason)
            return self._result(dao, row["id"])

    def _required_talent(self, connection, talent_id: int):
        t = talent.c
        row = one(
            connection,
            select(talent)
            .where(
                t.id == talent_id,
                t.tenant_id == 0,
                t.is_deleted == 0,
                t.state == 1,
            )
            .with_for_update(),
        )
        if not row:
            raise resume_not_found("人才不存在或已经停用")
        return row

    def _add_binding(self, connection, resume_id: int, talent_id: int, reason: str):
        inserted(
            connection,
            talent_resume,
            talent_id=talent_id,
            resume_id=resume_id,
            bind_method=1,
            bind_reason={"reason": redact_resume_text(reason)},
            **actor_fields(self.actor),
        )

    def talent_options(self, params: TalentSearch) -> Page[TalentOption]:
        t = talent.c
        filters = [t.tenant_id == 0, t.is_deleted == 0, t.state == 1]
        if params.q:
            lookup = [
                t.name.contains(params.q, autoescape=True),
                t.current_location.contains(params.q, autoescape=True),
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
                select(func.count()).select_from(talent).where(*filters)
            )
            rows = connection.execute(
                select(t.id, t.name, t.current_location)
                .where(*filters)
                .order_by(t.name, t.id)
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

    def _sync_talent(
        self,
        connection,
        owner,
        resume_id: int,
        profile: ResumeProfile | None,
        old_contact_ids,
        contact_entries=(),
    ):
        if not owner:
            return
        fields = {}
        is_primary = owner["resume_primary_id"] == resume_id
        if is_primary or owner["resume_primary_id"] is None and profile is not None:
            fields.update(talent_profile_fields(profile))
            fields["resume_primary_id"] = resume_id if profile else None
        new_ids = {}
        for entry_id, contact, cipher in contact_entries:
            new_ids.setdefault(contact.contact_type, (entry_id, cipher))
        for contact_type, name in CONTACT_FIELD_NAMES.items():
            source_name = f"resume_contact_{name}_id"
            current = owner[source_name]
            if current in old_contact_ids or current is None and profile is not None:
                identifier, cipher = new_ids.get(contact_type, (None, None))
                fields.update({source_name: identifier, f"{name}_cipher": cipher})
        if fields:
            connection.execute(
                update(talent)
                .where(talent.c.id == owner["id"])
                .values(
                    **fields,
                    updated_by=self.actor,
                    version=talent.c.version + 1,
                )
            )

    def _project(self, dao: ResumeDAO, resume_id: int, owner, profile: ResumeProfile):
        old_contacts = dao.details(model.resume_contact, resume_id)
        old_contact_ids = {entry["id"] for entry in old_contacts}
        existing_ciphers = {
            (
                entry["contact_type"],
                self.crypto.decrypt(entry["value_cipher"], b"contact:").decode(),
            ): entry["value_cipher"]
            for entry in old_contacts
        }
        contact_ciphers = [
            existing_ciphers.get((item.contact_type, item.value))
            or self.crypto.encrypt_contact(item.value)
            for item in profile.contacts
        ]
        contact_ids = dao.sync_details(
            model.resume_contact,
            resume_id,
            self.actor,
            [
                {
                    "contact_type": item.contact_type,
                    "value_cipher": cipher,
                    "value_hash": self.crypto.contact_hash(
                        item.contact_type, normalize_contact_value(item) or item.value
                    ),
                    "key_version": 1,
                }
                for item, cipher in zip(profile.contacts, contact_ciphers)
            ],
        )
        for name, table in PROFILE_SINGLETON_TABLES.items():
            source = detail_database_fields(getattr(profile, name).model_dump())
            present = any(value is not None for value in source.values())
            if name == "basic" and source["gender_code"] is None:
                source["gender_code"] = 3
            dao.sync_details(
                table,
                resume_id,
                self.actor,
                [source] if present else [],
            )
        work_ids = []
        for name, table in PROFILE_COLLECTION_TABLES.items():
            entries = []
            for item in getattr(profile, name):
                fields = detail_database_fields(item.model_dump())
                if name == "education":
                    for key in ("is_ongoing", "is_full_time"):
                        fields[key] = 2 if fields[key] is None else int(fields[key])
                elif name == "projects":
                    index = fields.pop("work_index")
                    fields["work_experience_id"] = (
                        work_ids[index] if index is not None else None
                    )
                entries.append(fields)
            new_ids = dao.sync_details(table, resume_id, self.actor, entries)
            if name == "work":
                work_ids = new_ids
        self._sync_talent(
            dao.connection,
            owner,
            resume_id,
            profile,
            old_contact_ids,
            zip(contact_ids, profile.contacts, contact_ciphers),
        )

    def write_profile(
        self,
        dao: ResumeDAO,
        row,
        profile: ResumeProfile,
        *,
        parse_task_id: int | None = None,
        confirmed_at=None,
        owner=None,
        now: datetime | None = None,
    ) -> None:
        """Persist the active details and their review entries in the caller's transaction."""
        connection = dao.connection
        profile = derive_resume_work_duration(
            profile, (now or confirmed_at or database_now(connection)).date()
        )
        if owner is None and row["confirmed_at"] is not None:
            owner = self._current_parse_owner(connection, row["id"])
        self._project(dao, row["id"], owner, profile)
        self._advance(
            connection,
            row,
            profile_parse_task_id=parse_task_id
            if parse_task_id is not None
            else row["profile_parse_task_id"],
            confirmed_at=confirmed_at
            if confirmed_at is not None
            else row["confirmed_at"],
        )
        sync_resume_mappings(
            connection, row["id"], profile, parse_task_id=parse_task_id
        )

    def confirm(self, resume_id: str, body: ConfirmResume) -> ResumeDetail:
        with self.engine.begin() as connection:
            dao = ResumeDAO(connection)
            row = self._edit(dao, resume_id, body.expected_revision)
            if row["status"] != ResumeStatus.REVIEW or row["confirmed_at"] is not None:
                raise resume_conflict("当前简历不能确认入库")
            current = self.current_profile(dao, row)
            if current is None or not has_candidate_name(current):
                raise BusinessError(ErrorCode.INVALID_REQUEST, "确认入库前请填写姓名")
            profile = normalize_profile_contacts(current, strict=True)
            profile = normalize_resume_dictionaries(
                connection,
                profile,
                reviewed_references(connection, row["id"], profile),
            )
            binding = self._binding(connection, row["id"])
            if isinstance(body.talent, ExistingTalent):
                talent_id = int(body.talent.talent_id)
                if binding and binding["talent_id"] != talent_id:
                    raise resume_conflict("简历已归属其他人才，请先处理归属")
                owner = self._required_talent(connection, talent_id)
            else:
                if binding:
                    raise resume_conflict("简历已有归属，请选择已关联人才")
                talent_id = inserted(
                    connection,
                    talent,
                    name=profile.basic.name,
                    **actor_fields(self.actor),
                )
                owner = self._required_talent(connection, talent_id)
            if not binding:
                self._add_binding(connection, row["id"], talent_id, body.reason)
            self.write_profile(
                dao,
                row,
                profile,
                owner=owner,
                confirmed_at=database_now(connection),
            )
            dao.change_status(row["id"], ResumeStatus.PARSED, self.actor)
            self._log(connection, row["id"], "确认档案并归属人才", body.reason)
            return self._result(dao, row["id"])

    def link_talent(self, resume_id: str, body: LinkTalent) -> ResumeDetail:
        with self.engine.begin() as connection:
            dao = ResumeDAO(connection)
            row = self._edit(dao, resume_id, body.expected_revision)
            if row["confirmed_at"] is None:
                raise resume_conflict("请确认简历后再更改归属")
            binding = self._binding(connection, row["id"])
            new_talent_id = int(body.talent_id)
            if binding and binding["talent_id"] == new_talent_id:
                return self._result(dao, row["id"])
            contacts = dao.details(model.resume_contact, row["id"])
            contact_ids = {contact["id"] for contact in contacts}
            if binding:
                old_talent_id = binding["talent_id"]
                owner_ids = sorted((old_talent_id, new_talent_id))
                owners = {
                    talent_id: one(
                        connection,
                        select(talent)
                        .where(talent.c.id == talent_id)
                        .with_for_update(),
                    )
                    for talent_id in owner_ids
                }
                old_owner = owners[old_talent_id]
                owner = self._required_talent(connection, new_talent_id)
                self._sync_talent(connection, old_owner, row["id"], None, contact_ids)
                connection.execute(
                    update(talent_resume)
                    .where(talent_resume.c.id == binding["id"])
                    .values(
                        is_deleted=talent_resume.c.id,
                        updated_by=self.actor,
                    )
                )
            else:
                owner = self._required_talent(connection, new_talent_id)
            self._add_binding(connection, row["id"], new_talent_id, body.reason)
            profile = self.current_profile(dao, row)
            self._sync_talent(
                connection,
                owner,
                row["id"],
                profile,
                (),
                (
                    (
                        contact["id"],
                        Contact(
                            contact_type=contact["contact_type"],
                            value=self.crypto.decrypt(
                                contact["value_cipher"], b"contact:"
                            ).decode(),
                        ),
                        contact["value_cipher"],
                    )
                    for contact in contacts
                ),
            )
            self._advance(connection, row)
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
        with self.engine.begin() as connection:
            dao = ResumeDAO(connection)
            row = self._edit(dao, resume_id, body.expected_revision, allow_invalid=True)
            if row["status"] == ResumeStatus.INVALID:
                return self._result(dao, row["id"])
            dao.cancel_active_tasks(row["id"], database_now(connection), self.actor)
            dao.change_status(
                row["id"],
                ResumeStatus.INVALID,
                self.actor,
                invalid_reason=redact_resume_text(body.reason),
            )
            binding = self._binding(connection, row["id"])
            if binding:
                owner = one(
                    connection,
                    select(talent)
                    .where(talent.c.id == binding["talent_id"])
                    .with_for_update(),
                )
                contact_ids = {
                    entry["id"]
                    for entry in dao.details(model.resume_contact, row["id"])
                }
                self._sync_talent(connection, owner, row["id"], None, contact_ids)
            self._advance(connection, row)
            self._log(connection, row["id"], "标记无效", body.reason)
            return self._result(dao, row["id"])

    def _latest(self, connection, resume_id: int, *, lock: bool = True):
        table = model.resume_parse_task.c
        query = (
            select(model.resume_parse_task)
            .where(
                table.resume_id == resume_id,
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
            if previous and previous["status"] == ParseStatus.FAILED:
                retained = dao.snapshot(previous["id"])
                if (
                    retained
                    and (retained["parsed_json"] or {}).get("raw_only")
                    and retained["raw_text"]
                ):
                    result["reusable_raw_text"] = retained["raw_text"]
                    result["reusable_warnings"] = retained["parsed_json"].get(
                        "warnings", []
                    )
            return result

    def _current_parse_owner(self, connection, resume_id: int):
        binding = self._binding(connection, resume_id)
        if binding is None:
            return None
        t = talent.c
        return one(
            connection,
            select(talent)
            .where(
                t.id == binding["talent_id"],
                t.tenant_id == 0,
                t.is_deleted == 0,
                t.state == 1,
            )
            .with_for_update(),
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

    def finish(
        self, resume_id: int, task_id: int, owner: str, claimed_revision: int, outcome
    ) -> bool:
        with self.engine.begin() as connection:
            dao = ResumeDAO(connection)
            row = dao.get(resume_id, lock=True)
            if not row or row["status"] == ResumeStatus.INVALID:
                return False
            task = self._latest(connection, resume_id)
            if task is None or task["id"] != task_id:
                return False
            now = database_now(connection)
            profile = outcome.profile
            if outcome.failure_code or profile is None:
                code = outcome.failure_code or "NO_PROFILE"
                if not PARSE_FAILURE_CODE_RE.fullmatch(code):
                    code = "PARSE_FAILED"
                if outcome.transient and not code.startswith("TRANSIENT_"):
                    code = ("TRANSIENT_" + code)[:64]
                failure = redact_resume_text(outcome.failure_reason) or "简历解析失败"
                if not dao.finish_task(
                    task_id,
                    owner,
                    now,
                    ParseStatus.FAILED,
                    parser_version=outcome.parser_version,
                    failure_code=code,
                    failure_reason=failure[:1000],
                ):
                    return False
                if outcome.raw_text and outcome.raw_text.strip():
                    preview = redact_resume_text(outcome.raw_text)
                    dao.add_snapshot(
                        task_id,
                        self.actor,
                        parser_version=outcome.parser_version,
                        raw_text=outcome.raw_text,
                        parsed_json={
                            "raw_only": True,
                            "warnings": [
                                redact_resume_text(warning)
                                for warning in outcome.warnings
                            ],
                            "redacted_text": preview[:MAX_PREVIEW_LENGTH],
                            "text_truncated": len(preview) > MAX_PREVIEW_LENGTH,
                            "source_text_truncated": source_text_truncated(
                                outcome.warnings
                            ),
                        },
                    )
                if code in CLOUD_RETRY_CODES and row["status"] == ResumeStatus.PARSING:
                    self._queue_cloud_retry(dao, row, task, now, claimed_revision)
                    self._advance(connection, row)
                    return True
                if (
                    row["revision"] == claimed_revision
                    or row["status"] == ResumeStatus.PARSING
                ):
                    status = (
                        ResumeStatus.REVIEW
                        if self.current_profile(dao, row) is not None
                        else ResumeStatus.FAILED
                    )
                    dao.change_status(resume_id, status, self.actor)
                self._advance(connection, row)
                self._log(connection, resume_id, "解析失败", failure[:1000])
                return True
            if not dao.finish_task(
                task_id,
                owner,
                now,
                ParseStatus.SUCCEEDED,
                parser_version=outcome.parser_version,
            ):
                return False
            profile = normalize_resume_dictionaries(
                connection,
                profile,
                reviewed_references(connection, resume_id, profile),
            )
            profile.basic.work_start_year_inferred = False
            profile = derive_resume_work_duration(profile, now.date())
            evidence = [EvidenceItem.model_validate(item) for item in outcome.evidence]
            secrets = tuple(item.value for item in profile.contacts)
            preview = redact_resume_text(outcome.raw_text, secrets)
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
            normalized = normalize_profile_contacts(profile, strict=False)
            dao.add_snapshot(
                task_id,
                self.actor,
                parser_version=outcome.parser_version,
                raw_text=outcome.raw_text,
                parsed_json={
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
                    "warnings": [
                        redact_resume_text(warning, secrets)
                        for warning in outcome.warnings
                    ],
                    "redacted_text": preview[:MAX_PREVIEW_LENGTH] if preview else None,
                    "text_truncated": bool(
                        preview and len(preview) > MAX_PREVIEW_LENGTH
                    ),
                    "source_text_truncated": source_text_truncated(outcome.warnings),
                },
            )
            target = self._current_parse_owner(connection, resume_id)
            same_revision = row["revision"] == claimed_revision
            automatic = (
                same_revision
                and target is not None
                and not outcome.warnings
                and all(
                    normalize_contact_value(contact) for contact in profile.contacts
                )
                and profile_has_sufficient_evidence(profile, evidence, outcome.raw_text)
            )
            if automatic:
                self.write_profile(
                    dao,
                    row,
                    normalized,
                    owner=target,
                    parse_task_id=task_id,
                    confirmed_at=now,
                )
            elif same_revision and row["confirmed_at"] is None:
                self.write_profile(dao, row, profile, parse_task_id=task_id, now=now)
            else:
                self._advance(connection, row)
            status = (
                ResumeStatus.PARSED
                if automatic or row["confirmed_at"] is not None
                else ResumeStatus.REVIEW
            )
            dao.change_status(resume_id, status, self.actor)
            self._log(
                connection,
                resume_id,
                "解析完成并自动确认" if automatic else "解析完成",
                None
                if automatic or same_revision and row["confirmed_at"] is None
                else "保留现有简历资料，解析结果可在记录中查看",
            )
            return True

    def recover(self, limit: int, max_attempts: int) -> dict[str, int]:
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
        counts = {"expired": 0, "requeued": 0}
        for candidate in (*expired, *transient):
            with self.engine.begin() as connection:
                dao = ResumeDAO(connection)
                row = dao.get(candidate["resume_id"], lock=True)
                if not row or row["status"] == ResumeStatus.INVALID:
                    continue
                latest = self._latest(connection, row["id"])
                if not latest or latest["id"] != candidate["id"]:
                    continue
                now = database_now(connection)
                is_expired = latest["status"] == ParseStatus.RUNNING
                if is_expired and not dao.expire_task(latest["id"], now, self.actor):
                    continue
                if is_expired:
                    counts["expired"] += 1
                elif (
                    latest["status"] != ParseStatus.FAILED
                    or not (latest["failure_code"] or "").startswith("TRANSIENT_")
                    or row["status"] != ResumeStatus.FAILED
                ):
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
                self._advance(connection, row)
        return counts

    def freeze_for_export(
        self, connection: Connection, resume_id: int
    ) -> tuple[ResumeProfile | None, str | None]:
        dao = ResumeDAO(connection)
        row = self._record(dao, resume_id, lock=True)
        if row["status"] == ResumeStatus.INVALID:
            raise resume_conflict("清单包含已标记无效的简历")
        if row["confirmed_at"] is None:
            raise resume_conflict("清单包含尚未确认的简历")
        return self.current_profile(dao, row), row["file_id"]
