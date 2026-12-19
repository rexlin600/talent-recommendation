"""Apply audited dictionary decisions to current résumé fields."""

import json
from collections import defaultdict
from hashlib import sha256
from typing import TYPE_CHECKING

from pydantic import ValidationError
from sqlalchemy import and_, case, func, or_, select, update

from app.common.enums.resume_enums import ResumeStatus
from app.common.enums.talent_enums import ProfileState
from app.common.util.database_util import locked_insert, one
from app.common.util.resume_profile_util import redact_resume_text
from app.common.util.resume_text_util import resume_lookup_key
from app.dao.job.portrait import JobPortraitDAO
from app.dao.knowledge import directory
from app.dao.resume.archive import ResumeDAO
from app.dao.talent import construction
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.exception.resume_errors import resume_conflict
from app.models.job import job, job_portrait
from app.models.knowledge import (
    CATALOGS,
    JOB_MAPPING_SUBJECT,
    RESUME_MAPPING_SUBJECT,
    TALENT_MAPPING_SUBJECT,
    ops_kb_mapping_occurrence,
    ops_kb_mapping_review_event,
)
from app.models.resume import resume, resume_archive_source, resume_archive_state
from app.models.talent import talent_portrait
from app.schemas.knowledge.mapping import MappingSelection
from app.schemas.resume.profile import ResumeProfile
from app.services.knowledge import management, mapping_catalog, monitor
from app.services.knowledge.ops_occurrence import sync as sync_operations
from app.services.knowledge.source_review_routing import (
    is_protected_source,
    protected_business_source,
)
from app.services.resume.archive_semantics_review import (
    apply_archive_semantic_review,
    current_archive_semantic_fields,
    is_archive_semantic_path,
)
from app.services.resume.dictionary import (
    _catalog_entries,
    _links,
    write_reviewed_demographics,
)
from app.services.resume.mapping_index import (
    occurrence_values,
    same_occurrence,
)

if TYPE_CHECKING:
    from app.services.resume.archive import ArchiveService

_ACTIONS = {
    "bind": "人工绑定词条",
    "create": "新建并绑定词条",
    "ignore": "保留词条未匹配",
    "defer": "延后词条复核",
}


def _rejected(item, reason):
    return {"id": str(item), "reason": reason}


def _receipt(result):
    receipt = result.get("receipt", result)
    if "versions" not in receipt:
        return receipt
    # Replay pre-migration receipts without inventing a historical revision.
    receipt = dict(receipt)
    receipt["resumes"] = [
        {"resumeId": item["resumeId"], "revision": None}
        for item in receipt.pop("versions")
    ]
    return receipt


def mapping_request_hash(body):
    # Old requests did not carry this optional field and must replay identically.
    value = body.model_dump(mode="json")
    for field in ("attributes", "relations"):
        if not value.get(field):
            value.pop(field, None)
    if not value.get("selected_only"):
        value.pop("selected_only", None)
    if value.get("group") is None:
        value.pop("group", None)
    if value.get("new_term") and not value["new_term"].get("aliases"):
        value["new_term"].pop("aliases", None)
    if value.get("new_term") and value["new_term"].get("language_kind") is None:
        value["new_term"].pop("language_kind", None)
    if value.get("new_term") and value["new_term"].get("language_tags") is None:
        value["new_term"].pop("language_tags", None)
    if value.get("new_term") and value["new_term"].get("language_tag") is None:
        value["new_term"].pop("language_tag", None)
    if body.new_term is not None:
        term = value["new_term"]
        for field in ("validity_months", "validity_days"):
            if term[field] is None:
                term.pop(field)
        term.pop("industry_codes", None)
        industries = body.new_term.selected_industry_codes
        if industries:
            # A singleton list must replay an older singular-code receipt.
            term["industry_code"] = industries[0]
        if len(industries) > 1:
            term["industry_codes"] = industries
    for item in value["items"]:
        if not item.get("sense"):
            item.pop("sense", None)
        if item.get("auto_revision") is None:
            item.pop("auto_revision", None)
        if item.get("source_version") is None:
            item.pop("source_version", None)
    return sha256(json.dumps(value, sort_keys=True).encode()).hexdigest()


def _current_auto(row, item):
    if item.sense and item.sense != (row.get("sense_key") or f"old-{row['id']}"):
        return False
    return str(row.get("auto_revision") or "") == (item.auto_revision or "")


class MappingReviewService:
    def __init__(self, archive: "ArchiveService"):
        self.archive = archive

    def decide(self, body):
        request_key = str(body.request_key)
        with self.archive.engine.connect() as connection:
            connection.execution_options(isolation_level="READ COMMITTED")
            # Subject identities never change. End this read before acquiring
            # parent locks so it cannot establish a stale transaction snapshot.
            initial = {} if body.group else self._subjects(connection, body.items)
            mention = False
            if body.catalog == "skill" and initial:
                o = ops_kb_mapping_occurrence.c
                mention = bool(
                    connection.scalar(
                        select(o.id)
                        .where(
                            o.id.in_([int(item.id) for item in body.items]),
                            o.catalog == "skill",
                            o.path.startswith("mention."),
                        )
                        .limit(1)
                    )
                )
            connection.rollback()
            if mention:
                from app.services.knowledge.mention_review import decide_mention

                with mapping_catalog.catalog_transaction(connection, "skill"):
                    return decide_mention(
                        connection, body, self.archive.actor, mapping_request_hash(body)
                    )
            scopes = {kind for _, kind, _ in initial.values()}
            namespace = (
                next(iter(scopes)) if len(scopes) == 1 else RESUME_MAPPING_SUBJECT
            )
            # Binding one occurrence never authorizes a catalog-wide change.
            request_hash = mapping_request_hash(body)
            catalog = (
                body.catalog if body.action == "create" or body.publish_alias else None
            )
            with mapping_catalog.catalog_transaction(connection, catalog):
                return self._decide(
                    connection, body, request_key, request_hash, initial, namespace
                )

    @staticmethod
    def _group_rows(connection, body):
        group = body.group
        ids = monitor.current_sources(connection, body.catalog)
        key = (body.catalog, group.sense)
        rows = directory.manual_group_members(connection, ids, {key}).get(key, ())
        if not rows or len(rows) > directory.MAX_GROUP_DECISIONS:
            raise resume_conflict("当前分组不可整组操作，请刷新或逐项选择")
        if directory.manual_group_token(rows) != group.token:
            raise resume_conflict("分组来源或修订已变化，请刷新后重新核对")
        return rows

    @classmethod
    def _group_selections(cls, connection, body):
        rows = cls._group_rows(connection, body)
        excluded = set(body.group.exclude_ids)
        present = {str(row["id"]) for row in rows}
        if not excluded <= present or excluded == present:
            raise resume_conflict("排除范围已变化或没有可处理的来源")
        return [
            MappingSelection(
                id=str(row["id"]),
                revision=row["revision"],
                sense=body.group.sense,
                auto_revision=str(row["auto_revision"])
                if row["auto_revision"]
                else None,
            )
            for row in rows
            if str(row["id"]) not in excluded
        ]

    def _decide(self, connection, body, request_key, request_hash, initial, namespace):
        review = ops_kb_mapping_review_event
        locked_insert(
            connection,
            review,
            subject_type=namespace,
            request_key=request_key,
            request_hash=request_hash,
            catalog=body.catalog,
            action=body.action,
            reason=redact_resume_text(body.reason),
            created_by=self.archive.actor,
        )
        request = one(
            connection,
            select(review)
            .where(
                review.c.subject_type == namespace,
                review.c.request_key == request_key,
            )
            .with_for_update(),
        )
        if (
            request["request_hash"] != request_hash
            or request["created_by"] != self.archive.actor
        ):
            raise resume_conflict("该请求编号已用于不同的审核决定")
        if request["result"] is not None:
            return _receipt(request["result"])
        group = body.group
        if group:
            selected = self._group_selections(connection, body)
            initial = self._subjects(connection, selected)
            body = body.model_copy(update={"items": selected, "selected_only": True})
        conflicts = {}
        selections = list(body.items)
        explicit_ids = {item.id for item in selections}
        if body.publish_alias and not body.selected_only:
            linked = self._linked_selections(connection, body.catalog, explicit_ids)
            selections.extend(linked)
            initial |= self._subjects(connection, linked)
        work = self._prepare(connection, body, selections, initial, conflicts)
        if group:
            if conflicts or any(
                row["status"] not in ("manual", "deferred")
                and not (
                    row["status"] == "pending" and is_protected_source(row, document)
                )
                for document, _, rows in work
                for row in rows
            ):
                raise resume_conflict("分组中有来源已变化，请刷新后重新核对")
            # Verify membership again after the normal parent/source write locks.
            # No newly arrived or altered source can silently enter this decision.
            self._group_rows(connection, body)
        manual_keys = {
            (row["term_key"], tuple(sorted(row["qualifiers"])))
            for *_, items in work
            for row in items
            if str(row["id"]) in explicit_ids
        }
        for *_, items in work:
            items[:] = [
                row
                for row in items
                if str(row["id"]) in explicit_ids
                or (row["term_key"], tuple(sorted(row["qualifiers"]))) in manual_keys
            ]
        work = [entry for entry in work if entry[-1]]
        target = self._target(connection, body, work, conflicts)
        if group and conflicts:
            raise resume_conflict("分组中有来源不符合本次决定，请逐项处理或排除后重试")
        self._publish_aliases(connection, body, work, target)
        receipt = {
            "requestKey": request_key,
            "applied": 0,
            "conflicts": [],
            "reference": target,
            "resumeCount": 0,
            "resumes": [],
            "jobCount": 0,
            "jobs": [],
        }
        for document, profile, items in work:
            if not items:
                continue
            if document.get("job_portrait_token"):
                effective = self._apply_job(
                    connection, body, request["id"], document, items, target
                )
                receipt["jobs"].append(effective)
                receipt["jobCount"] += 1
            else:
                effective = self._apply(
                    connection, body, request["id"], document, profile, items, target
                )
                receipt["resumes"].append(effective)
                receipt["resumeCount"] += 1
            receipt["applied"] += len(items)
        receipt["conflicts"] = [
            conflicts[item.id] for item in body.items if item.id in conflicts
        ]
        connection.execute(
            update(review)
            .where(review.c.id == request["id"])
            .values(
                target_reference=target,
                decision_scope="catalog"
                if body.publish_alias or body.action == "create"
                else "local",
                result={
                    "receipt": receipt,
                    "selection": [
                        item.model_dump(exclude_none=True) for item in body.items
                    ],
                    "publishAlias": body.publish_alias,
                },
            )
        )
        affected = {row["id"] for *_, rows in work for row in rows}
        if affected:
            # Applying a job binding can republish the portrait, giving current
            # field locators new IDs. The same receipt identifies both versions.
            occurrence = ops_kb_mapping_occurrence.c
            affected.update(
                connection.scalars(
                    select(occurrence.id).where(occurrence.review_id == request["id"])
                )
            )
        applied = (
            {
                row_id: (
                    body.action,
                    "manual",
                    bool(body.publish_alias and target),
                    request["created_at"],
                )
                for row_id in affected
            }
            if body.action in ("create", "bind", "ignore")
            else None
        )
        sync_operations(
            connection, ids=affected, applied=applied, actor=self.archive.actor
        )
        return receipt

    @staticmethod
    def _subjects(connection, items):
        occurrence = ops_kb_mapping_occurrence.c
        return {
            str(row.id): (
                row.source_resume_id or row.subject_id,
                row.subject_type,
                row.subject_id,
            )
            for row in connection.execute(
                select(
                    occurrence.id,
                    occurrence.subject_id,
                    occurrence.source_resume_id,
                    occurrence.subject_type,
                ).where(
                    occurrence.subject_type.in_(
                        (
                            RESUME_MAPPING_SUBJECT,
                            TALENT_MAPPING_SUBJECT,
                            JOB_MAPPING_SUBJECT,
                        )
                    ),
                    occurrence.id.in_([int(item.id) for item in items]),
                )
            )
        }

    @staticmethod
    def _linked_selections(connection, catalog, explicit_ids):
        o, r = ops_kb_mapping_occurrence.c, resume.c
        submitted = connection.execute(
            select(o.term_key, o.qualifiers, o.subject_type).where(
                o.id.in_([int(identifier) for identifier in explicit_ids]),
                o.catalog == catalog,
                o.is_active.is_(True),
            )
        )
        terms = defaultdict(set)
        scopes = defaultdict(set)
        for term_key, qualifiers, scope in submitted:
            keys = tuple(sorted(qualifiers))
            terms[term_key].add(keys)
            scopes[term_key, keys].add(scope)
        if not terms:
            return []
        source = ops_kb_mapping_occurrence.outerjoin(
            resume_archive_source,
            and_(
                o.subject_type == RESUME_MAPPING_SUBJECT,
                r.id == o.subject_id,
            ),
        )
        revision = case(
            (
                or_(
                    o.subject_type != RESUME_MAPPING_SUBJECT,
                    o.path.startswith("semantic."),
                ),
                func.coalesce(o.review_id, 0),
            ),
            else_=resume_archive_state.c.revision,
        )
        linked = connection.execute(
            select(o.id, o.term_key, o.qualifiers, revision, o.subject_type)
            .select_from(source)
            .where(
                o.catalog == catalog,
                o.term_key.in_(terms),
                o.is_active.is_(True),
                o.status == "pending",
                ~protected_business_source(),
            )
        )
        return [
            MappingSelection(id=str(identifier), revision=version)
            for identifier, key, qualifiers, version, scope in linked
            if str(identifier) not in explicit_ids
            and version is not None
            and tuple(sorted(qualifiers)) in terms[key]
            and (
                scope == JOB_MAPPING_SUBJECT
                or JOB_MAPPING_SUBJECT in scopes[key, tuple(sorted(qualifiers))]
            )
        ]

    def _prepare(self, connection, body, selections, initial, conflicts):
        occurrence = ops_kb_mapping_occurrence
        per_resume = defaultdict(list)
        per_job = defaultdict(list)
        selected_ids = {item.id for item in body.items}
        for item in selections:
            if (subject := initial.get(item.id)) is None:
                conflicts[item.id] = _rejected(item.id, "词条出现项不存在")
            elif subject[1] == JOB_MAPPING_SUBJECT:
                per_job[subject[2]].append(item)
            else:
                per_resume[subject[0]].append(item)
        work = []
        dao = ResumeDAO(connection)
        documents = {
            resume_id: dao.get(resume_id, lock=True) for resume_id in sorted(per_resume)
        }
        portrait_ids = {
            owner
            for _, kind, owner in initial.values()
            if kind == TALENT_MAPPING_SUBJECT
        }
        # Archive edits acquire résumé locks followed by ordered talent locks. Publishers
        # lock their talent before touching occurrences. Follow the same order here.
        bindings = {
            rid: link["talent_id"]
            for rid, doc in documents.items()
            if doc
            and doc["confirmed_at"] is not None
            and (link := construction.current_binding(connection, rid))
        }
        owners = construction.lock_talents(
            connection, portrait_ids | set(bindings.values())
        )
        active_portraits = (
            set(
                connection.scalars(
                    select(talent_portrait.c.talent_id).where(
                        talent_portrait.c.talent_id.in_(portrait_ids),
                        talent_portrait.c.is_deleted == 0,
                        talent_portrait.c.state == ProfileState.AVAILABLE,
                    )
                )
            )
            if portrait_ids
            else set()
        )
        for resume_id, document in documents.items():
            selections = per_resume[resume_id]
            if not document or document["status"] in (
                ResumeStatus.FAILED,
                ResumeStatus.PENDING,
                ResumeStatus.PARSING,
            ):
                conflicts.update(
                    {
                        item.id: _rejected(item.id, "当前简历状态不能审核词条")
                        for item in selections
                    }
                )
                continue
            needs_profile = any(
                initial[item.id][1] == RESUME_MAPPING_SUBJECT for item in selections
            )
            profile = (
                self.archive.current_profile(dao, document) if needs_profile else None
            )
            if needs_profile and profile is None:
                conflicts.update(
                    {
                        item.id: _rejected(item.id, "当前简历资料不可用")
                        for item in selections
                    }
                )
                continue
            fields = (
                {row["path"]: row for row in occurrence_values(profile)}
                if profile
                else {}
            )
            semantic_fields = current_archive_semantic_fields(document)
            current = {
                str(row["id"]): row
                for row in connection.execute(
                    select(occurrence)
                    .where(occurrence.c.id.in_([int(item.id) for item in selections]))
                    .with_for_update()
                ).mappings()
            }
            eligible = []
            for item in selections:
                row = current.get(item.id)
                is_portrait = initial[item.id][1] == TALENT_MAPPING_SUBJECT
                is_semantic = (
                    row and not is_portrait and is_archive_semantic_path(row["path"])
                )
                owner = initial[item.id][2]
                revision = (
                    (row["review_id"] or 0)
                    if row and (is_portrait or is_semantic)
                    else document["revision"]
                )
                if not row or not row["is_active"] or item.revision != revision:
                    reason = "简历资料或审核状态已更新，请刷新后重新选择"
                elif is_portrait and (
                    bindings.get(resume_id) != owner
                    or owner not in active_portraits
                    or not owners.get(owner, {}).get("available")
                ):
                    reason = "画像来源已更新，请在重新发布后审核"
                elif row["catalog"] != body.catalog:
                    reason = "词条出现项与所选目录不一致"
                elif item.id not in selected_ids and is_protected_source(row, document):
                    reason = "该来源受人工编辑保护，请逐项明确选择"
                elif not _current_auto(row, item) or (
                    not row.get("auto_revision")
                    and row["status"]
                    not in ("pending", "manual", "deferred", "ignored")
                ):
                    reason = "词条出现项已经完成审核"
                elif not is_portrait and (
                    not (
                        field := (semantic_fields if is_semantic else fields).get(
                            row["path"]
                        )
                    )
                    or not same_occurrence(row, field)
                ):
                    reason = "原值或限定条件已变更，请刷新后重新选择"
                else:
                    eligible.append(row)
                    continue
                conflicts[item.id] = _rejected(item.id, reason)
            if eligible:
                work.append((document, profile, eligible))
        for job_id, selections in sorted(per_job.items()):
            eligible = self._job_review_items(
                connection, body, job_id, selections, conflicts
            )
            if eligible:
                work.append(
                    (
                        {
                            "id": job_id,
                            "job_portrait_token": eligible[0]["job_portrait_token"],
                        },
                        None,
                        eligible,
                    )
                )
        return work

    @staticmethod
    def _job_review_items(connection, body, job_id, selections, conflicts):
        owner = connection.execute(
            select(job.c.id, job.c.facts_token)
            .where(
                job.c.id == job_id,
                job.c.is_deleted == 0,
            )
            .with_for_update()
        ).one_or_none()
        portrait = job_portrait.c
        token = (
            connection.scalar(
                select(portrait.change_token)
                .where(
                    portrait.job_id == job_id,
                    portrait.facts_token == owner.facts_token,
                    portrait.is_deleted == 0,
                )
                .with_for_update()
            )
            if owner
            else None
        )
        occurrence = ops_kb_mapping_occurrence
        rows = {}
        if token:
            rows = {
                str(row["id"]): row
                for row in connection.execute(
                    select(occurrence)
                    .where(
                        occurrence.c.subject_type == JOB_MAPPING_SUBJECT,
                        occurrence.c.subject_id == job_id,
                        occurrence.c.job_portrait_token == token,
                        occurrence.c.is_active.is_(True),
                        occurrence.c.id.in_([int(item.id) for item in selections]),
                    )
                    .with_for_update()
                ).mappings()
            }
        accepted = []
        for item in selections:
            row = rows.get(item.id)
            if not row or item.revision != (row["review_id"] or 0):
                reason = "岗位画像或审核状态已更新，请刷新后重新选择"
            elif row["catalog"] != body.catalog:
                reason = "词条出现项与所选目录不一致"
            elif not _current_auto(row, item) or (
                not row.get("auto_revision")
                and row["status"] not in ("pending", "manual", "deferred", "ignored")
            ):
                reason = "词条出现项已经完成审核"
            else:
                accepted.append(row)
                continue
            conflicts[item.id] = _rejected(item.id, reason)
        return accepted

    def _apply_job(self, connection, body, review_id, document, items, target):
        occurrence = ops_kb_mapping_occurrence
        status = (
            "mapped"
            if target is not None
            else "ignored"
            if body.action == "ignore"
            else "deferred"
        )
        connection.execute(
            update(occurrence)
            .where(occurrence.c.id.in_([row["id"] for row in items]))
            .values(
                status=status,
                reference=target,
                review_id=review_id,
                auto_revision=None,
                review_note=None,
                mapping_method="manual",
                issue_type=None,
                sense_key=None,
                suggestion_json=None,
            )
        )
        token = document["job_portrait_token"]
        if target is not None or any(
            row.get("auto_revision") and row["reference"] for row in items
        ):
            token = JobPortraitDAO(connection).apply_mapping_review(
                document["id"],
                token,
                {
                    row["job_requirement_term_id"]: (row["catalog"], target)
                    for row in items
                },
                self.archive.actor,
            )
        return {"jobId": str(document["id"]), "portraitToken": token}

    def _target(self, connection, body, work, conflicts):
        if not work or body.action not in ("bind", "create"):
            return None
        if body.action == "create":
            qualifiers = [
                set(keys)
                for keys in sorted(
                    {tuple(row["qualifiers"]) for *_, items in work for row in items}
                )
            ]
            return management.create_catalog_entry(
                connection,
                body.catalog,
                body.new_term,
                qualifiers,
                self.archive.actor,
                attributes=body.attributes,
                relations=body.relations,
            )

        validated = {}
        for *_, items in work:
            allowed_items = []
            for row in items:
                qualifiers = tuple(row["qualifiers"])
                if qualifiers not in validated:
                    try:
                        validated[qualifiers] = mapping_catalog.resolve_target(
                            connection,
                            body.catalog,
                            body.target_reference,
                            [set(qualifiers)],
                        )
                    except BusinessError as error:
                        validated[qualifiers] = error
                result = validated[qualifiers]
                if isinstance(result, BusinessError):
                    conflicts[str(row["id"])] = _rejected(row["id"], str(result))
                else:
                    allowed_items.append(row)
            items[:] = allowed_items
        return next(
            (result for result in validated.values() if isinstance(result, str)), None
        )

    def _publish_aliases(self, connection, body, work, target):
        if not body.publish_alias or target is None:
            return
        published = set()
        for *_, items in work:
            for row in items:
                original = row["original"]
                if any(
                    marker in original for marker in ("[联系方式]", "[邮箱]", "[电话]")
                ):
                    raise resume_conflict(
                        "脱敏词条不能发布为正式别名，请取消别名选项后再绑定"
                    )
                qualifiers = tuple(row["qualifiers"])
                key = (resume_lookup_key(original), qualifiers)
                if not key[0] or key in published:
                    continue
                mapping_catalog.publish_alias(
                    connection,
                    body.catalog,
                    target,
                    original,
                    [set(qualifiers)],
                    self.archive.actor,
                )
                published.add(key)

    def _apply(
        self,
        connection,
        body,
        review_id,
        document,
        profile,
        items,
        target,
    ):
        archive = self.archive
        resume_id = document["id"]
        occurrence = ops_kb_mapping_occurrence
        status = "ignored" if body.action == "ignore" else "deferred"
        from app.services.knowledge.occupational_terms import component_path

        directions = any(component_path(row["path"]) for row in items)
        resume_items = [
            row
            for row in items
            if row["subject_type"] == RESUME_MAPPING_SUBJECT
            and not is_archive_semantic_path(row["path"])
            and not component_path(row["path"])
        ]
        semantic_items = [
            row
            for row in items
            if row["subject_type"] == RESUME_MAPPING_SUBJECT
            and is_archive_semantic_path(row["path"])
        ]
        portrait_ids = {
            row["subject_id"]
            for row in items
            if row["subject_type"] == TALENT_MAPPING_SUBJECT
        }
        clear_auto = any(
            row.get("auto_revision") and row["reference"] for row in resume_items
        )
        for row in semantic_items:
            if row.get("auto_revision") and row["reference"]:
                from app.services.knowledge.binding import Stale, semantic

                try:
                    semantic(connection, row, document, None)
                except Stale as error:
                    raise resume_conflict(str(error)) from None
        if (target is not None or clear_auto) and resume_items:
            paths = {row["path"] for row in resume_items}
            if target and body.catalog == "region":
                spec = CATALOGS[body.catalog]
                (term,) = _catalog_entries(connection, spec, references={target})
                write_reviewed_demographics(profile, paths, target, term[spec.label])
            else:
                for link in _links(profile):
                    if link.path in paths:
                        setattr(link.item, link.field, target)
            try:
                profile = ResumeProfile.model_validate(profile.model_dump())
            except ValidationError:
                raise BusinessError(
                    ErrorCode.INVALID_REQUEST, "目标词条编码与档案字段类型不兼容"
                ) from None
        if target is not None:
            status = "mapped"
        # Profile synchronization keeps an existing mapping when it has a human decision.
        connection.execute(
            update(occurrence)
            .where(occurrence.c.id.in_([row["id"] for row in items]))
            .values(
                status=status,
                reference=target,
                review_id=review_id,
                auto_revision=None,
                review_note=None,
                mapping_method="manual",
                issue_type=None,
                sense_key=None,
                suggestion_json=None,
            )
        )
        if (target is not None or clear_auto) and resume_items:
            archive.write_profile(
                ResumeDAO(connection), document, profile, identity_changed=False
            )
        elif resume_items:
            archive._advance(connection, document)
        elif target is not None and portrait_ids:
            from app.dao.talent.profile import refresh_resume_portrait_knowledge

            if profile is None:
                profile = archive.current_profile(ResumeDAO(connection), document)
            refresh_resume_portrait_knowledge(
                connection,
                resume_id,
                contacts=profile.contacts if profile else (),
                candidate_name=profile.basic.name if profile else None,
            )
        revision = document["revision"] + bool(resume_items)
        if target is not None:
            for row in semantic_items:
                apply_archive_semantic_review(
                    connection,
                    dict(row)
                    | {
                        "reference": target,
                        "review_id": review_id,
                        "revision": revision,
                    },
                    archive.actor,
                )
        if resume_items or semantic_items or directions:
            archive._log(connection, resume_id, _ACTIONS[body.action], body.reason)
        if directions:
            from app.models.talent import talent_resume

            tr = talent_resume.c
            portrait_ids.update(
                connection.scalars(
                    select(tr.talent_id).where(
                        tr.resume_id == resume_id, tr.is_deleted == 0
                    )
                )
            )
        corrections_for_portrait = any(
            row.get("auto_revision")
            for row in items
            if row["subject_type"] == TALENT_MAPPING_SUBJECT
        )
        for owner in sorted(portrait_ids):
            if target is not None or corrections_for_portrait or directions:
                construction.mark_profile_pending(connection, owner, archive.actor)
        return {
            "resumeId": str(resume_id),
            "revision": revision,
        }
