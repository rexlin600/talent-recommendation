"""Build and apply the decisions for a confirmed résumé's pending reparses."""

from collections import defaultdict
from dataclasses import dataclass

from pydantic import ValidationError

from app.common.util.resume_backfill import (
    _ATOMIC,
    _RAW_FIELDS,
    _SKIPPED,
    END_DATE_FIELDS,
    ROW_IDENTITY_FIELDS,
    START_DATE_FIELDS,
    VALIDITY_FIELDS,
    _best,
    _comparison_paths,
    _comparison_row_matches,
    _comparison_value,
    _document,
    _missing,
    mask_comparison_value,
)
from app.common.util.resume_contact_mask import ResumeContactMask
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.schemas.resume.profile import ResumeProfile
from app.schemas.resume.response import (
    ParseComparisonValue,
    ParseFieldComparison,
    ReparseReviewStep,
    SourceEvidence,
)

_COUPLED_FIELDS = (
    (*START_DATE_FIELDS, *END_DATE_FIELDS),
    *(
        group
        for group in _ATOMIC
        if group not in (START_DATE_FIELDS, END_DATE_FIELDS, VALIDITY_FIELDS)
    ),
    (*VALIDITY_FIELDS, "perpetual"),
    ("travelAcceptance", "maxTravelDaysPerMonth"),
    ("contactType", "value"),
    ("fileName", "url"),
)
_RECORD_LABELS = {
    **{section: keys[0] for section, keys in ROW_IDENTITY_FIELDS.items()},
    "links": "title",
}


@dataclass(frozen=True)
class ReviewAttempt:
    id: int
    attempt_no: int
    profile: ResumeProfile | None
    conflicts: list[str]
    previous: ResumeProfile | None = None
    previous_attempt_no: int | None = None
    evidence: tuple[SourceEvidence, ...] = ()


@dataclass
class ReviewChange:
    attempt_id: int
    record_path: str
    target_path: str | None
    fields: tuple[str, ...]
    values: dict
    unavailable_reason: str | None = None
    adoption_note: str | None = None
    linked_work: int | str | None = None

    @property
    def id(self) -> str:
        return f"{self.attempt_id}:{self.record_path}.{self.fields[0]}"

    @property
    def section(self) -> str:
        return self.record_path.split(".", 1)[0]


def _record(document, path):
    section, dot, ordinal = path.partition(".")
    rows = document.get(section)
    if not dot:
        return rows if isinstance(rows, dict) else {}
    if (
        isinstance(rows, list)
        and ordinal.isdecimal()
        and (index := int(ordinal)) < len(rows)
    ):
        return rows[index]
    return {}


def _field_groups(fields, parsed, archive):
    groups = {}
    for field in fields:
        coupled = next((group for group in _COUPLED_FIELDS if field in group), (field,))
        group = tuple(
            key for key in coupled if key == field or key in parsed or key in archive
        )
        groups[group] = None
    return groups


def _values(fields, parsed):
    values = {field: parsed.get(field) for field in fields}
    for field in fields:
        if field in _RAW_FIELDS:
            values[f"{field}Raw"] = parsed.get(f"{field}Raw")
    if "workStartYear" in values:
        values["workStartYearInferred"] = False
    return values


def _ambiguous_record(section, parsed, archive):
    if not archive:
        return False
    if section == "contacts":
        return any(
            row.get("contactType") == parsed.get("contactType") for row in archive
        )
    if section in ROW_IDENTITY_FIELDS:
        anchor = ROW_IDENTITY_FIELDS[section][0]
        return not parsed.get(anchor) or bool(_best(section, parsed, archive)[0])
    return True


def build_review_changes(
    archive: ResumeProfile, attempts: list[ReviewAttempt]
) -> list[ReviewChange]:
    """Use established record matching and let newer tasks supersede the same field."""
    saved = _document(archive)
    changes = []
    resolved: set[tuple] = set()
    for attempt in attempts:
        parsed = _document(attempt.profile) if attempt.profile is not None else {}
        pending = defaultdict(list)
        for path in attempt.conflicts:
            record, dot, field = path.rpartition(".")
            if dot:
                pending[record].append(field)
        sections = {path.split(".", 1)[0] for path in pending}
        matches = (
            _comparison_row_matches(parsed, saved, sections | {"work"})
            if parsed
            else {}
        )
        task_changes = []
        for record_path, fields in pending.items():
            section, dot, ordinal = record_path.partition(".")
            incoming = _record(parsed, record_path)
            index = (
                matches.get(section, {}).get(int(ordinal))
                if dot and ordinal.isdecimal()
                else None
            )
            target = record_path if not dot else None
            if index is not None:
                target = f"{section}.{index}"
            current = _record(saved, target) if target is not None else {}
            if target is None and isinstance(saved.get(section), list):
                # A new record is one decision. Include all accompanying values it would add.
                displayed = tuple(
                    dict.fromkeys(
                        fields
                        + [
                            key
                            for key, value in incoming.items()
                            if key not in _SKIPPED
                            and not _missing(key, value)
                            and not (key == "isPrimary" and value is False)
                        ]
                    )
                )
                groups = (displayed,)
            else:
                groups = _field_groups(fields, incoming, current)

            for group in groups:
                # Coupled groups may include different supplied fields on different attempts.
                family = next(
                    (keys for keys in _COUPLED_FIELDS if group[0] in keys), group
                )
                key = (target, family)
                if target is not None and key in resolved:
                    continue
                if target is not None:
                    resolved.add(key)
                values = _values(group, incoming)
                change = ReviewChange(attempt.id, record_path, target, group, values)
                if not any(field in incoming for field in fields if field in group):
                    change.unavailable_reason = "本次解析缺少可采用的字段值。"
                elif (
                    record_path == "basic"
                    and "name" in group
                    and not values.get("name")
                ):
                    change.unavailable_reason = "解析成功的档案须填写姓名。"
                elif target is None:
                    rows = saved.get(section)
                    if not isinstance(rows, list) or _ambiguous_record(
                        section, incoming, rows
                    ):
                        change.unavailable_reason = (
                            "无法唯一定位对应的档案记录。可先修订档案，再重新核对。"
                        )
                    else:
                        change.adoption_note = "采用本次解析结果会新增一条档案记录。"
                if values.get("isPrimary") and any(
                    row.is_primary for row in archive.intents
                ):
                    change.adoption_note = (
                        change.adoption_note or ""
                    ) + "该意向将设为主要求职意向。"
                if target and any(
                    current.get(field) is not None and values[field] is None
                    for field in group
                ):
                    change.adoption_note = (
                        change.adoption_note or ""
                    ) + "本次未提取的联动字段会清空。"
                task_changes.append(change)

        work_targets: dict[int, int | str] = dict(matches.get("work", {}))
        for change in task_changes:
            if (
                change.section == "work"
                and change.target_path is None
                and not change.unavailable_reason
            ):
                work_targets[int(change.record_path.split(".")[1])] = change.id
        for change in task_changes:
            if (
                change.section == "projects"
                and (work_index := change.values.get("workIndex")) is not None
            ):
                change.linked_work = work_targets.get(work_index)
                if change.linked_work is None:
                    change.unavailable_reason = "本次解析关联的工作经历无法定位。"
                elif isinstance(change.linked_work, str):
                    change.adoption_note = (
                        change.adoption_note or ""
                    ) + "同时选择对应的工作经历才能保留项目关联。"
        changes.extend(task_changes)
    return changes


def describe_review_changes(
    archive: ResumeProfile,
    attempts: list[ReviewAttempt],
    changes: list[ReviewChange],
    *,
    mask_contacts: bool,
) -> tuple[list[ReparseReviewStep], bool]:
    saved = _document(archive)
    by_id = {attempt.id: attempt for attempt in attempts}
    parsed_documents = {
        attempt.id: _document(attempt.profile) if attempt.profile is not None else {}
        for attempt in attempts
    }
    previous_documents = {
        attempt.id: _document(attempt.previous) if attempt.previous is not None else {}
        for attempt in attempts
    }
    paths = defaultdict(list)
    for change in changes:
        paths[change.attempt_id].extend(
            f"{change.record_path}.{field}" for field in change.fields
        )
    previous_paths = {
        key: _comparison_paths(parsed_documents[key], document, paths[key])
        for key, document in previous_documents.items()
        if document and parsed_documents[key]
    }
    contacts = list(archive.contacts)
    for attempt in attempts:
        for profile in (attempt.profile, attempt.previous):
            if profile is not None:
                contacts.extend(profile.contacts)
    masker = ResumeContactMask(contacts) if mask_contacts else None
    masked = False
    steps = []
    for change in changes:
        attempt = by_id[change.attempt_id]
        parsed = parsed_documents[attempt.id]
        previous = previous_documents[attempt.id]
        record = _record(saved, change.target_path) if change.target_path else {}
        context_document = saved if record else parsed
        context_path = change.target_path if record else change.record_path
        record = record or _record(parsed, change.record_path)
        label = record.get(_RECORD_LABELS.get(change.section, ""))
        context_values = [
            record[key]
            for key in ("positionTitle", "majorName")
            if record.get(key) and record[key] != label
        ]
        start = _comparison_value(context_document, f"{context_path}.startDate")
        end = _comparison_value(context_document, f"{context_path}.endDate")
        period = [str(value.value) for value in (start, end) if value and value.value]
        if record.get("isOngoing"):
            period.append("至今")
        if period:
            context_values.append("—".join(period))
        context = " · ".join(context_values)
        if label and masker:
            safe_label = masker.text(label)
            masked |= label != safe_label
            label = safe_label
        if context and masker:
            safe_context = masker.text(context)
            masked |= context != safe_context
            context = safe_context
        fields = []
        evidence = []
        proof_paths = {item.field: item for item in attempt.evidence}
        seen_quotes = set()
        for field in change.fields:
            path = f"{change.record_path}.{field}"
            parsed_value = _comparison_value(parsed, path) or ParseComparisonValue(
                field=path
            )
            archive_value = (
                _comparison_value(saved, f"{change.target_path}.{field}")
                if change.target_path
                else None
            )
            previous_value = _comparison_value(
                previous, previous_paths.get(attempt.id, {}).get(path)
            )
            safe_parsed = mask_comparison_value(masker, parsed_value)
            safe_archive = mask_comparison_value(masker, archive_value)
            safe_previous = mask_comparison_value(masker, previous_value)
            masked |= (
                safe_parsed is not parsed_value
                or safe_archive is not archive_value
                or safe_previous is not previous_value
            )
            fields.append(
                ParseFieldComparison(
                    field=path,
                    kind="conflict",
                    archive=safe_archive,
                    parsed=safe_parsed,
                    previous=safe_previous,
                    changed=parsed_value.value
                    != (archive_value.value if archive_value else None),
                )
            )
            if proof := proof_paths.get(path):
                key = (proof.quote, proof.location)
                if key not in seen_quotes:
                    seen_quotes.add(key)
                    safe_proof = masker.evidence(proof) if masker else proof
                    masked |= safe_proof != proof
                    evidence.append(safe_proof)
        steps.append(
            ReparseReviewStep(
                id=change.id,
                attempt_no=attempt.attempt_no,
                previous_attempt_no=attempt.previous_attempt_no,
                record_path=change.target_path or change.record_path,
                record_label=label,
                record_context=context or None,
                fields=fields,
                evidence=evidence,
                adoption_note=change.adoption_note,
                unavailable_reason=change.unavailable_reason,
            )
        )
    return steps, masked


def apply_review_decisions(
    archive: ResumeProfile, changes: list[ReviewChange], decisions: dict[str, str]
) -> tuple[ResumeProfile, set[str]]:
    if decisions.keys() != {change.id for change in changes}:
        raise BusinessError(ErrorCode.INVALID_REQUEST, "请逐项完成本次解析冲突的复核。")
    selected = [change for change in changes if decisions[change.id] == "parsed"]
    if not selected:
        return archive, set()
    if sum(change.values.get("isPrimary") is True for change in selected) > 1:
        raise BusinessError(ErrorCode.INVALID_REQUEST, "请只选择一个主要求职意向。")
    document = _document(archive)
    appended: dict[str, int] = {}
    affected = set()
    # New work records must have archive indexes before a project can use them.
    for change in sorted(selected, key=lambda item: item.section == "projects"):
        if change.unavailable_reason:
            raise BusinessError(ErrorCode.INVALID_REQUEST, change.unavailable_reason)
        values = change.values.copy()
        if isinstance(change.linked_work, str):
            if change.linked_work not in appended:
                raise BusinessError(
                    ErrorCode.INVALID_REQUEST,
                    "请同时采用该项目关联的工作经历，或保留项目的档案当前值。",
                )
            values["workIndex"] = appended[change.linked_work]
        elif change.linked_work is not None:
            values["workIndex"] = change.linked_work

        target = change.target_path
        if target is None:
            rows = document[change.section]
            index = next((i for i, row in enumerate(rows) if row == values), None)
            if index is None:
                index = len(rows)
                rows.append(values)
            appended[change.id] = index
            target = f"{change.section}.{index}"
        entry = _record(document, target)
        if values.get("isPrimary"):
            for other in document["intents"]:
                other["isPrimary"] = False
        entry.update(values)
        if change.section == "skills" and "proficiencyCode" in values:
            entry.pop("archiveProficiencyCode", None)
        affected.update(f"{target}.{field}" for field in change.fields)
        if change.section == "education" and "educationLevel" in values:
            affected.add(f"{target}.majorName")
        if change.section == "certificates" and "issuerName" in values:
            affected.add(f"{target}.certificateName")
        if change.section == "skills" and "skillType" in values:
            affected.add(f"{target}.skillName")
    try:
        return ResumeProfile.model_validate(document), affected
    except ValidationError:
        raise BusinessError(
            ErrorCode.INVALID_REQUEST, "部分所选结果无法合并到档案，请修改选择后重试。"
        ) from None
