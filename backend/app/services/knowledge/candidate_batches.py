"""Catalog-only review; no business occurrence is resolved here."""

from collections import defaultdict
from datetime import UTC, datetime
from uuid import uuid4

from sqlalchemy import select, update

from app.common.util.knowledge_util import catalog_array
from app.common.util.resume_text_util import resume_lookup_key
from app.dao.knowledge.catalog import active_terms, catalog_table, reference_value
from app.dao.knowledge.directory import batch_directory_criteria
from app.exception.errors import BusinessError
from app.exception.resume_errors import resume_conflict, resume_not_found
from app.models.knowledge import ops_kb_mapping_review_event as audit
from app.models.knowledge.catalog import relation_fields
from app.schemas.knowledge.management import (
    CANDIDATE_ACTION_STATE,
    CandidateBatchPreviewResult,
    DirectoryQuery,
)
from app.schemas.knowledge.skill_candidates import (
    BatchSkillDecisionReceipt,
    SkillBatchConflict,
)
from app.services.knowledge.management import (
    checked_state_change,
    digest,
    receipt,
    write_changes,
)
from app.services.knowledge.mapping_catalog import (
    _invalid,
    _matching_entries,
    next_revision,
    publish_alias,
    resolve_target,
)
from app.services.knowledge.monitor import current_sources

_SCOPE_TTL = 600
_MAX_SCOPE = 50_000
_CHUNK = 400
_CONFLICT_LIMIT = 100


def _now():
    return datetime.now(UTC).timestamp()


def _version(row):
    return [row["catalog_revision"], str(row["updated_at"])]


def _pending(kb):
    return (kb.c.is_deleted == 0, kb.c.state == 3)


def _selection_criteria(c, query):
    live_ids = (
        current_sources(c, query.catalog) if query.evidence or query.unused else None
    )
    return batch_directory_criteria(c, query, live_ids)


def preview(c, query, action, actor):
    cat = query.catalog
    spec, kb, _ = catalog_table(cat)
    scope = _selection_criteria(c, query)
    rows = (
        c.execute(
            select(
                kb.c.id, kb.c[spec.reference], kb.c.catalog_revision, kb.c.updated_at
            )
            .where(*scope)
            .order_by(kb.c.id)
            .limit(_MAX_SCOPE + 1)
        )
        .mappings()
        .all()
    )
    if len(rows) > _MAX_SCOPE:
        raise _invalid("符合条件的词条超过 50,000 条，请缩小筛选范围")
    token = uuid4()
    snapshot = [[r["id"], str(r[spec.reference]), *_version(r)] for r in rows]
    params = query.model_dump(mode="json", exclude_none=True, by_alias=True)
    c.execute(
        audit.insert().values(
            subject_type="catalog_batch",
            request_key=str(token),
            request_hash=digest([action, params, snapshot]),
            catalog=cat,
            action="batch_preview",
            reason="预览单一词库与状态下的全部筛选结果",
            created_by=actor,
            decision_source="manual",
            decision_scope="catalog",
            result={
                "expires_at": _now() + _SCOPE_TTL,
                "action": action,
                "query": params,
                "snapshot": snapshot,
            },
        )
    )
    return CandidateBatchPreviewResult(token=token, total=len(snapshot))


def _qualifier(spec, row):
    return row[spec.qualifier] if spec.qualifier else None


def _validate_enable(c, cat, spec, kb, row, reference, match_entries):
    wanted = resume_lookup_key(_qualifier(spec, row) or "")
    for label in [row[spec.label], *catalog_array(row["aliases"])]:
        if any(
            str(peer[spec.reference]) != reference
            and resume_lookup_key(_qualifier(spec, peer) or "") == wanted
            for peer in match_entries(c, spec, kb, resume_lookup_key(label))
        ):
            raise _invalid("启用后词条名称或别名会与现有词条冲突")
    for field, (_, target) in relation_fields(cat).items():
        dests = (
            catalog_array(row[field])
            if field.endswith("_json")
            else [row[field]]
            if row[field]
            else []
        )
        for dest in dests:
            resolve_target(c, target, str(dest), [])


def decide_one(
    c,
    cat,
    reference,
    action,
    actor,
    *,
    expected=None,
    target=None,
    kind=None,
    row=None,
    match_entries=_matching_entries,
    same_catalog_contains=None,
):
    spec, kb, _ = catalog_table(cat)
    if row is None:
        row = (
            c.execute(
                select(kb)
                .where(
                    kb.c[spec.reference] == reference_value(spec, reference),
                    kb.c.is_deleted == 0,
                )
                .with_for_update()
            )
            .mappings()
            .first()
        )
    if row is None or str(row[spec.reference]) != reference:
        raise resume_not_found("词条不存在")
    from_state = CANDIDATE_ACTION_STATE[action]
    if row["state"] != from_state or (
        expected is not None and row["catalog_revision"] != expected
    ):
        raise resume_conflict("词条已变化，请刷新后重试")
    if action in ("enable", "disable"):
        changes = checked_state_change(
            c,
            cat,
            reference,
            row,
            action,
            match_entries=match_entries,
            same_catalog_contains=same_catalog_contains,
        )
        result = write_changes(c, cat, reference, row, changes, actor)
        receipt(
            c,
            catalog=cat,
            action=action,
            target=reference,
            source="manual",
            scope="catalog",
            actor=actor,
            reason="手动批量启用词条" if action == "enable" else "手动批量停用词条",
            result=result,
        )
        return changes["state"], None

    changes = {"state": 2, "updated_by": actor}
    actual_target = None
    if kind and cat == "skill":
        changes["skill_kind"] = kind
        row = dict(row, skill_kind=kind)
    if action == "approve":
        _validate_enable(c, cat, spec, kb, row, reference, match_entries)
        actual_target = reference
        changes.update(state=1, catalog_revision=next_revision(c, kb))
    elif action == "merge":
        qualifier = _qualifier(spec, row)
        qualifiers = [{qualifier}] if qualifier else []
        actual_target = resolve_target(c, cat, target, qualifiers)
        publish_alias(c, cat, actual_target, row[spec.label], qualifiers, actor)
    c.execute(update(kb).where(kb.c.id == row["id"]).values(**changes))
    receipt(
        c,
        catalog=cat,
        action=action,
        target=actual_target or reference,
        source="manual",
        scope="catalog",
        actor=actor,
        reason="待确认词条审核",
        result={
            "source": reference,
            "state": changes["state"],
            "target": actual_target,
            "applied": 0,
        },
    )
    return changes["state"], actual_target


def _record_rejections(c, cat, kb, matches, actor):
    c.execute(
        update(kb)
        .where(kb.c.id.in_([pk for pk, _ in matches]), *_pending(kb))
        .values(state=2, updated_by=actor)
    )
    results = [
        {"source": ref, "state": 2, "target": None, "applied": 0} for _, ref in matches
    ]
    c.execute(
        audit.insert(),
        [
            {
                "subject_type": "catalog",
                "request_key": str(uuid4()),
                "request_hash": digest(result),
                "catalog": cat,
                "action": "reject",
                "reason": "全量预览后停用待确认词条",
                "result": result,
                "created_by": actor,
                "decision_source": "manual",
                "target_reference": result["source"],
                "decision_scope": "catalog",
            }
            for result in results
        ],
    )


class _ActiveLabels:
    """Index active catalog names once using the same normalization as single actions."""

    def __init__(self, c, spec, kb):
        self.spec = spec
        self.by_key = defaultdict(list)
        columns = [kb.c[spec.reference], kb.c[spec.label], kb.c.aliases]
        if spec.qualifier:
            columns.append(kb.c[spec.qualifier])
        for row in c.execute(
            select(*columns).where(*active_terms(kb)).with_for_update(read=True)
        ).mappings():
            self.add(row)

    def add(self, row):
        aliases = row["aliases"] if isinstance(row["aliases"], list) else ()
        keys = {
            resume_lookup_key(value)
            for value in (row[self.spec.label], *aliases)
            if isinstance(value, str)
        }
        for key in keys:
            self.by_key[key].append(row)

    def match(self, _connection, _spec, _table, key):
        return self.by_key.get(key, ())


class _InboundRelations:
    """Index same-catalog inbound references; guards across catalogs still query SQL."""

    def __init__(self, c, cat, spec, kb):
        self.fields = [
            field
            for field, (_, target) in relation_fields(cat).items()
            if target == cat
        ]
        self.refs = defaultdict(int)
        if not self.fields:
            return
        for row in c.execute(
            select(kb.c[spec.reference], *(kb.c[f] for f in self.fields))
            .where(*active_terms(kb))
            .with_for_update(read=True)
        ).mappings():
            self.change(row, 1)

    @staticmethod
    def _json_strings(value):
        if isinstance(value, str):
            yield value
        elif isinstance(value, list):
            for part in value:
                yield from _InboundRelations._json_strings(part)

    def change(self, row, delta):
        for field in self.fields:
            value = row[field]
            references = (
                self._json_strings(value)
                if field.endswith("_json")
                else [str(value)]
                if value is not None
                else []
            )
            for ref in references:
                self.refs[(field, ref)] += delta

    def contains(self, field, reference):
        return self.refs[(field, reference)] > 0


def _apply_frozen(c, query, action, snapshot, actor):
    cat = query.catalog
    spec, kb, _ = catalog_table(cat)
    scope = _selection_criteria(c, query)
    applied = skipped = 0
    conflicts = []
    index = (
        _ActiveLabels(c, spec, kb)
        if snapshot and action in ("approve", "enable")
        else None
    )
    inbound = (
        _InboundRelations(c, cat, spec, kb)
        if snapshot and action == "disable"
        else None
    )
    columns = (
        [kb.c.id, kb.c[spec.reference], kb.c.catalog_revision, kb.c.updated_at]
        if action == "reject"
        else [kb]
    )

    def skip(ref, reason):
        nonlocal skipped
        skipped += 1
        if len(conflicts) < _CONFLICT_LIMIT:
            conflicts.append(SkillBatchConflict(code=ref, reason=reason))

    for start in range(0, len(snapshot), _CHUNK):
        batch = snapshot[start : start + _CHUNK]
        candidates = {
            row["id"]: row
            for row in c.execute(
                select(*columns)
                .where(kb.c.id.in_([r[0] for r in batch]), *scope)
                .order_by(kb.c.id)
                .with_for_update()
            ).mappings()
        }
        matches = []
        for pk, ref, revision, timestamp in batch:
            row = candidates.get(pk)
            if row is None or [str(row[spec.reference]), *_version(row)] != [
                ref,
                revision,
                timestamp,
            ]:
                skip(ref, "词条已变化或不再符合预览条件")
            elif action == "reject":
                matches.append((pk, ref))
            else:
                try:
                    with c.begin_nested():
                        decide_one(
                            c,
                            cat,
                            ref,
                            action,
                            actor,
                            expected=revision,
                            row=row,
                            match_entries=index.match if index else _matching_entries,
                            same_catalog_contains=inbound.contains if inbound else None,
                        )
                except BusinessError as exc:
                    skip(ref, str(exc))
                else:
                    if index is not None:
                        index.add(row)
                    if inbound is not None:
                        inbound.change(row, -1)
                    applied += 1
        if matches:
            _record_rejections(c, cat, kb, matches, actor)
            applied += len(matches)
    return BatchSkillDecisionReceipt(
        applied=applied, skipped=skipped, conflicts=conflicts
    )


def decide(c, body, actor):
    if body.token:
        token = str(body.token)
        row = c.execute(
            select(audit.c.id, audit.c.result)
            .where(
                audit.c.subject_type == "catalog_batch",
                audit.c.request_key == token,
                audit.c.catalog == body.catalog,
                audit.c.created_by == actor,
                audit.c.action == "batch_preview",
            )
            .with_for_update()
        ).first()
        if not row or not row.result:
            raise resume_conflict("全量预览无效，请重新预览")
        if row.result.get("action", "reject") != body.action:
            raise resume_conflict("所选操作与全量预览不匹配，请重新预览")
        if "receipt" in row.result:
            return BatchSkillDecisionReceipt.model_validate(row.result["receipt"])
        if float(row.result["expires_at"]) < _now():
            raise resume_conflict("全量预览已过期，请重新预览")
        query = DirectoryQuery.model_validate(
            row.result.get("query") or {"catalog": body.catalog, "state": "3"}
        )
        if (
            query.catalog != body.catalog
            or int(query.state or 0) != CANDIDATE_ACTION_STATE[body.action]
        ):
            raise resume_conflict("全量预览的范围已失效，请重新预览")
        result = _apply_frozen(c, query, body.action, row.result["snapshot"], actor)
        c.execute(
            update(audit)
            .where(audit.c.id == row.id)
            .values(
                result={
                    "action": body.action,
                    "receipt": result.model_dump(mode="json"),
                }
            )
        )
        return result

    applied = 0
    conflicts = []
    for ref in sorted(set(body.references)):
        try:
            with c.begin_nested():
                decide_one(
                    c,
                    body.catalog,
                    ref,
                    body.action,
                    actor,
                    expected=body.revisions.get(ref),
                    target=body.target_reference,
                )
        except BusinessError as exc:
            conflicts.append(SkillBatchConflict(code=ref, reason=str(exc)))
        else:
            applied += 1
    return BatchSkillDecisionReceipt(
        applied=applied, skipped=len(conflicts), conflicts=conflicts
    )
