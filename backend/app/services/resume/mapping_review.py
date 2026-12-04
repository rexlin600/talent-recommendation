"""Apply audited dictionary decisions to current résumé fields."""

import json
from collections import defaultdict
from hashlib import sha256
from typing import TYPE_CHECKING

from pydantic import ValidationError
from sqlalchemy import select, update

from app.common.enums.resume_enums import ResumeStatus
from app.common.enums.talent_enums import ProfileState
from app.common.util.database_util import locked_insert, one
from app.common.util.resume_profile_util import redact_resume_text
from app.common.util.resume_text_util import resume_lookup_key
from app.dao import talent_construction as construction
from app.dao.resume import ResumeDAO
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.exception.resume_errors import resume_conflict
from app.models.knowledge import (
    CATALOGS,
    RESUME_MAPPING_SUBJECT,
    TALENT_MAPPING_SUBJECT,
    kb_mapping_occurrence,
    kb_mapping_review,
)
from app.models.talent import talent_profile
from app.schemas.resume.profile import ResumeProfile
from app.services.resume import mapping_catalog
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


class MappingReviewService:
    def __init__(self, archive: "ArchiveService"):
        self.archive = archive

    def decide(self, body):
        request_key = str(body.request_key)
        with self.archive.engine.connect() as connection:
            connection.execution_options(isolation_level="READ COMMITTED")
            # Subject identities never change. End this read before acquiring
            # parent locks so it cannot establish a stale transaction snapshot.
            initial = self._subjects(connection, body.items)
            connection.rollback()
            scopes = {kind for _, kind, _ in initial.values()}
            namespace = (
                next(iter(scopes)) if len(scopes) == 1 else RESUME_MAPPING_SUBJECT
            )
            if (
                scopes == {TALENT_MAPPING_SUBJECT}
                and body.action in ("bind", "create")
                and "publish_alias" not in body.model_fields_set
            ):
                body = body.model_copy(update={"publish_alias": True})
            request_hash = sha256(
                json.dumps(body.model_dump(mode="json"), sort_keys=True).encode()
            ).hexdigest()
            catalog = (
                body.catalog if body.action == "create" or body.publish_alias else None
            )
            with mapping_catalog.catalog_transaction(connection, catalog):
                return self._decide(
                    connection, body, request_key, request_hash, initial, namespace
                )

    def _decide(self, connection, body, request_key, request_hash, initial, namespace):
        review = kb_mapping_review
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
        conflicts = {}
        work = self._prepare(connection, body, initial, conflicts)
        target = self._target(connection, body, work, conflicts)
        self._publish_aliases(connection, body, work, target)
        receipt = {
            "requestKey": request_key,
            "applied": 0,
            "conflicts": [],
            "reference": target,
            "resumeCount": 0,
            "resumes": [],
        }
        for document, profile, items in work:
            if not items:
                continue
            effective = self._apply(
                connection, body, request["id"], document, profile, items, target
            )
            receipt["applied"] += len(items)
            receipt["resumeCount"] += 1
            receipt["resumes"].append(effective)
        receipt["conflicts"] = [
            conflicts[item.id] for item in body.items if item.id in conflicts
        ]
        connection.execute(
            update(review)
            .where(review.c.id == request["id"])
            .values(
                result={
                    "receipt": receipt,
                    "selection": [item.model_dump() for item in body.items],
                    "publishAlias": body.publish_alias,
                }
            )
        )
        return receipt

    @staticmethod
    def _subjects(connection, items):
        occurrence = kb_mapping_occurrence.c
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
                        (RESUME_MAPPING_SUBJECT, TALENT_MAPPING_SUBJECT)
                    ),
                    occurrence.id.in_([int(item.id) for item in items]),
                )
            )
        }

    def _prepare(self, connection, body, initial, conflicts):
        occurrence = kb_mapping_occurrence
        per_resume = defaultdict(list)
        for item in body.items:
            if (subject := initial.get(item.id)) is None:
                conflicts[item.id] = _rejected(item.id, "词条出现项不存在")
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
                    select(talent_profile.c.talent_id).where(
                        talent_profile.c.talent_id.in_(portrait_ids),
                        talent_profile.c.is_deleted == 0,
                        talent_profile.c.state == ProfileState.AVAILABLE,
                    )
                )
            )
            if portrait_ids
            else set()
        )
        for resume_id, document in documents.items():
            selections = per_resume[resume_id]
            if not document or document["status"] in (
                ResumeStatus.INVALID,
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
                elif row["status"] not in ("pending", "deferred", "ignored"):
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
        return work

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
            return mapping_catalog.create_term(
                connection, body.catalog, body.new_term, qualifiers, self.archive.actor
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
        occurrence = kb_mapping_occurrence
        status = "ignored" if body.action == "ignore" else "deferred"
        resume_items = [
            row
            for row in items
            if row["subject_type"] == RESUME_MAPPING_SUBJECT
            and not is_archive_semantic_path(row["path"])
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
        if target is not None and resume_items:
            paths = {row["path"] for row in resume_items}
            if body.catalog in {"region", "ethnicity"}:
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
            .values(status=status, reference=target, review_id=review_id)
        )
        if target is not None and resume_items:
            archive.write_profile(
                ResumeDAO(connection), document, profile, identity_changed=False
            )
        elif resume_items:
            archive._advance(connection, document)
        elif target is not None and portrait_ids:
            from app.dao.talent_profile import refresh_resume_portrait_knowledge

            if profile is None:
                profile = archive.current_profile(ResumeDAO(connection), document)
            refresh_resume_portrait_knowledge(
                connection, resume_id, contacts=profile.contacts if profile else ()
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
        if resume_items or semantic_items:
            archive._log(connection, resume_id, _ACTIONS[body.action], body.reason)
        for owner in sorted(portrait_ids):
            if target is not None:
                construction.mark_profile_pending(connection, owner, archive.actor)
        return {
            "resumeId": str(resume_id),
            "revision": revision,
        }
