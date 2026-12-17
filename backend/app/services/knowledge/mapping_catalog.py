"""Read and maintain the knowledge catalogs used by résumé and portrait review."""

import re
from collections import defaultdict
from collections.abc import Sequence
from contextlib import contextmanager
from hashlib import sha256
from uuid import uuid4

from sqlalchemy import (
    and_,
    func,
    insert,
    or_,
    select,
    text,
    update,
)
from sqlalchemy.engine import Connection
from sqlalchemy.exc import DBAPIError

from app.common.util.database_util import actor_fields, one
from app.common.util.knowledge_code import PREFIXES, code_pattern, concept_code
from app.common.util.language_kind import canonical_language_kind
from app.common.util.language_recruitment import (
    normalize_language_tags,
    recruitment_tags,
)
from app.common.util.resume_text_util import resume_lookup_key, resume_text
from app.core.search.events import search_transaction
from app.dao.knowledge.catalog import (
    active_terms,
    catalog_table,
    name_matches,
    parse_term_id,
    reference_value,
)
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.exception.resume_errors import resume_conflict, resume_not_found
from app.models.knowledge import CATALOGS
from app.schemas.common.request import PageRequest
from app.schemas.common.response import Page
from app.schemas.knowledge.mapping import (
    CatalogName,
    MappingOccurrence,
    MappingSuggestion,
    NewTerm,
    StandardTerm,
)
from app.schemas.knowledge.skill_candidates import SkillKind
from app.services.resume.dictionary import (
    _catalog_entries,
    _entry_names,
    major_catalog_kinds,
    region_dictionary_labels,
)

Qualifiers = Sequence[set[str] | None]

_CODE_FORMATS = {catalog: code_pattern(catalog) for catalog in PREFIXES}
_CODE_FORMATS["company"] = r"[A-Z0-9]{18}"
_SKILL_KINDS = {"SKILL", "TOOL", "METHOD", "EXPERIENCE", "CONDITION"}
_MISSING_TARGET_REASONS = {
    "company": "补齐统一社会信用代码后核对企业词条",
    "region": "核对所属省市区后绑定已有地区",
}
_CREATE_REASONS = {
    "position": "确认岗位名称和所属行业后新增",
    "skill": "确认标准名称和技能种类后新增",
    "certificate": "确认颁发机构和证书类型后新增",
}


def _invalid(message: str) -> BusinessError:
    return BusinessError(ErrorCode.INVALID_REQUEST, message)


def next_revision(connection, kb):
    """Called under catalog_transaction, only when a term becomes effective."""
    return (connection.scalar(select(func.max(kb.c.catalog_revision))) or 0) + 1


def _key_choices(choices: set[str] | None) -> set[str]:
    return {resume_lookup_key(choice) for choice in choices or ()}


def _check_qualifiers(value: str | None, qualifiers: Qualifiers) -> None:
    key = resume_lookup_key(value or "")
    if any(allowed and key not in _key_choices(allowed) for allowed in qualifiers):
        raise _invalid("目标词条的类别或适用限定与来源不一致")


@contextmanager
def catalog_transaction(connection: Connection, catalog: str | None):
    """Hold the per-catalog writer lock through commit or rollback."""
    acquired = False
    name = None
    try:
        with search_transaction(connection):
            if catalog is not None:
                spec, _, _ = catalog_table(catalog)
                schema = connection.engine.url.database or ""
                digest = sha256(f"{schema}:{spec.name}".encode()).hexdigest()[:40]
                name = f"talent:kb-mapping:{digest}"
                acquired = (
                    connection.scalar(text("SELECT GET_LOCK(:name, 5)"), {"name": name})
                    == 1
                )
                if not acquired:
                    raise resume_conflict("该词库正在更新，请稍后重试")
            yield
    finally:
        if acquired and not connection.invalidated:
            try:
                released = connection.scalar(
                    text("SELECT RELEASE_LOCK(:name)"), {"name": name}
                )
                if released == 1:
                    connection.rollback()
                else:
                    connection.invalidate()
            except DBAPIError:
                connection.invalidate()


def search_terms(
    connection: Connection,
    catalog: str,
    q: str | None,
    page: PageRequest,
    *,
    education_level: int | None = None,
    skill_kind: SkillKind | None = None,
) -> Page[StandardTerm]:
    spec, kb, code = catalog_table(catalog)
    filters = list(active_terms(kb))
    if skill_kind is not None:
        if catalog != "skill":
            raise _invalid("仅技能库支持按技能类型筛选")
        filters.append(kb.c.skill_kind == skill_kind)
    if catalog == "major" and (kinds := major_catalog_kinds(education_level)):
        filters.append(kb.c.catalog_kind.in_(sorted(kinds)))
    query = resume_text(q or "").strip()
    if query:
        matches = [name_matches(spec, kb, query)]
        # Region codes are six ASCII digits. Comparing this ASCII column
        # with a Chinese name makes MySQL reject the entire OR expression.
        search_code = (
            query.isascii() and query.isdecimal() and len(query) <= 6
            if catalog == "region"
            else catalog != "company" or query.isascii()
        )
        if code and search_code:
            matches.append(
                func.lower(kb.c[code]).contains(query.lower(), autoescape=True)
            )
        if spec.reference == "id" and (number := parse_term_id(query)) is not None:
            matches.append(kb.c.id == number)
        filters.append(or_(*matches))
    total = connection.scalar(select(func.count()).select_from(kb).where(*filters))
    cols = [kb.c[spec.reference], kb.c[spec.label]]
    if spec.qualifier:
        cols.append(kb.c[spec.qualifier])
    if "description" in kb.c:
        cols.append(kb.c.description)
    entries = (
        connection.execute(
            select(*cols)
            .where(*filters)
            .order_by(kb.c[spec.label], kb.c.id)
            .offset(page.offset)
            .limit(page.page_size)
        )
        .mappings()
        .all()
    )
    paths = (
        region_dictionary_labels(
            connection, {row[spec.reference] for row in entries}
        ).get("regionPath", {})
        if catalog == "region"
        else {}
    )
    terms = [
        StandardTerm(
            reference=str(row[spec.reference]),
            label=paths.get(row[spec.reference], row[spec.label]),
            qualifier=row[spec.qualifier] if spec.qualifier else None,
            description=row.get("description"),
        )
        for row in entries
    ]
    return Page[StandardTerm].from_request(page, terms, total)


def _existing_suggestion(item, spec, matches, region_paths) -> MappingSuggestion:
    allowed = _key_choices(set(item.qualifiers))
    eligible = [
        row
        for row in matches
        if (
            not spec.qualifier
            or not allowed
            or resume_lookup_key(row[spec.qualifier] or "") in allowed
        )
        and (item.catalog != "region" or row[spec.reference] in region_paths)
    ]
    if len(eligible) != 1:
        if eligible:
            reason = f"有 {len(eligible)} 个候选，核对后再绑定"
        elif item.catalog == "region":
            reason = _MISSING_TARGET_REASONS["region"]
        else:
            reason = "同名或别名词条的适用限定不一致，需核对词库分类"
        return MappingSuggestion(action="defer", reason=reason)
    (row,) = eligible
    label = row[spec.label]
    reference = row[spec.reference]
    exact = resume_lookup_key(label) == resume_lookup_key(item.original)
    return MappingSuggestion(
        action="bind",
        reason="标准名称一致" if exact else "原词是该标准词条的别名",
        target=StandardTerm(
            reference=str(reference),
            label=region_paths.get(reference, label),
            qualifier=row[spec.qualifier] if spec.qualifier else None,
        ),
    )


def _related_names(
    connection: Connection, catalog: CatalogName, names: set[str]
) -> set[str]:
    if not names:
        return set()
    spec, kb, _ = catalog_table(catalog)
    probes = sorted(names)
    enabled = and_(*active_terms(kb))
    # A disabled term can still reserve a standard name in the catalog.
    related = [
        func.max(
            or_(
                kb.c[spec.label] == name,
                and_(enabled, name_matches(spec, kb, name)),
            )
        )
        for name in probes
    ]
    matches = connection.execute(select(*related).where(kb.c.is_deleted == 0)).one()
    return {name for name, found in zip(probes, matches, strict=True) if found}


def populate_mapping_suggestions(
    connection: Connection, items: Sequence[MappingOccurrence], *, local_model=None
) -> None:
    """Use the current catalog to suggest decisions for editable rows on a page."""
    by_catalog: dict[CatalogName, list[MappingOccurrence]] = defaultdict(list)
    for item in items:
        if item.editable:
            by_catalog[item.catalog].append(item)
    for catalog, group in by_catalog.items():
        spec = CATALOGS[catalog]
        entries = _catalog_entries(
            connection, spec, names={item.original for item in group}
        )
        by_name = defaultdict(list)
        for row in entries:
            for key in _entry_names(row, spec.label):
                by_name[key].append(row)
        region_paths = (
            region_dictionary_labels(
                connection, {row[spec.reference] for row in entries}
            ).get("regionPath", {})
            if catalog == "region"
            else {}
        )
        proposed = []
        for item in group:
            label = resume_text(item.original).strip()
            if matches := by_name.get(resume_lookup_key(label)):
                item.suggestion = _existing_suggestion(
                    item, spec, matches, region_paths
                )
            elif reason := _MISSING_TARGET_REASONS.get(catalog):
                item.suggestion = MappingSuggestion(action="defer", reason=reason)
            elif not label or len(label) > 192:
                item.suggestion = MappingSuggestion(
                    action="defer", reason="核对原文并提取有效的词条名称"
                )
            else:
                proposed.append((item, label))
        related = _related_names(connection, catalog, {label for _, label in proposed})
        index = None
        if proposed and catalog in {
            "skill",
            "industry",
            "position",
            "function",
            "major",
        }:
            from app.services.knowledge.alignment import vocabulary

            _, kb, _ = catalog_table(catalog)
            index = vocabulary(connection, catalog, spec, kb, active_terms(kb))
        for item, label in proposed:
            nearest = (
                index.nearest(catalog, label, item.qualifiers, model=local_model)
                if index
                else None
            )
            if nearest is not None:
                item.suggestion = MappingSuggestion(
                    action="defer",
                    reason="职能方向相关，请核对原职责范围"
                    if catalog == "function"
                    else "近似名称，请核对语境与适用范围",
                    target=StandardTerm(
                        reference=nearest.reference,
                        label=nearest.label,
                        qualifier=nearest.qualifier,
                    ),
                )
            elif label in related:
                item.suggestion = MappingSuggestion(
                    action="defer", reason="已有同名或相近词条，核对状态和含义后再处理"
                )
            else:
                item.suggestion = MappingSuggestion(
                    action="create",
                    reason=_CREATE_REASONS.get(
                        catalog, "未找到相近词条，确认标准名称后新增"
                    ),
                )


def _target(connection, spec, kb, reference: str, qualifiers: Qualifiers):
    row = one(
        connection,
        select(kb)
        .where(
            kb.c[spec.reference] == reference_value(spec, reference), *active_terms(kb)
        )
        .with_for_update(),
    )
    if row is None:
        raise resume_not_found("目标词条不存在或尚未启用")
    if spec.qualifier:
        _check_qualifiers(row[spec.qualifier], qualifiers)
    return row


def resolve_target(
    connection: Connection, catalog: str, reference: str, qualifiers: Qualifiers
) -> str:
    spec, kb, _ = catalog_table(catalog)
    target = str(_target(connection, spec, kb, reference, qualifiers)[spec.reference])
    if catalog == "region" and target not in region_dictionary_labels(
        connection, {target}
    ).get("regionPath", {}):
        raise _invalid("目标地区的上级行政区划不完整或尚未启用")
    return target


def _matching_entries(connection, spec, kb, key: str):
    cols = [kb.c[spec.reference], kb.c[spec.label], kb.c.aliases]
    if spec.qualifier:
        cols.append(kb.c[spec.qualifier])
    # Current reads are necessary because a surrounding review transaction may
    # already have a snapshot that predates the serialized catalog update.
    statement = select(*cols).where(*active_terms(kb)).with_for_update(read=True)
    for row in connection.execute(statement).mappings():
        aliases = row["aliases"] if isinstance(row["aliases"], list) else ()
        names = (row[spec.label], *aliases)
        if any(
            isinstance(name, str) and resume_lookup_key(name) == key for name in names
        ):
            yield row


def _choose_qualifier(
    catalog: str, proposed: str | None, qualifiers: Qualifiers
) -> str | None:
    constrained = [choices for choices in qualifiers if choices]
    selected = resume_text(proposed).strip() if proposed else None
    if not CATALOGS[catalog].qualifier:
        if selected:
            raise _invalid("当前词库不接受附加限定")
        return None
    if selected is None and constrained:
        intersection = set.intersection(
            *(_key_choices(choices) for choices in constrained)
        )
        if len(intersection) != 1:
            raise _invalid("请选择符合所选来源的词条限定")
        selected = next(
            value
            for value in sorted(constrained[0])
            if resume_lookup_key(value) in intersection
        )
    if catalog == "skill":
        selected = (selected or "").upper()
        if selected not in _SKILL_KINDS:
            raise _invalid("请选择有效的技能种类")
    if catalog == "certificate" and not selected:
        raise _invalid("请填写证书的颁发机构")
    maximum = 192 if catalog == "certificate" else 32
    if selected and len(selected) > maximum:
        raise _invalid("词条限定超出长度上限")
    _check_qualifiers(selected, qualifiers)
    return selected


def _generate_code(connection, catalog, kb, code_column: str) -> str:
    if catalog == "school":
        return f"manual-{uuid4().hex}"
    for _ in range(5):
        code = concept_code(catalog)
        if (
            connection.scalar(
                select(kb.c.id).where(kb.c[code_column] == code).with_for_update()
            )
            is None
        ):
            return code
    raise resume_conflict("词条编码冲突，请重试")


def _save_term(connection, kb, values: dict):
    try:
        return connection.execute(insert(kb).values(**values))
    except DBAPIError as exc:
        error = exc.orig.args[0] if exc.orig.args else None
        if error == 1062:
            raise resume_conflict("词条名称或编码已存在，请核对已有词条") from exc
        if error in {1264, 1366, 1406, 3819, 4025}:
            raise _invalid("词条字段不符合所属词库的约束") from exc
        raise


def _new_aliases(connection, spec, kb, label, requested, existing=()):
    if len(requested) > 20:
        raise _invalid("一次最多新增 20 个别名")
    if not isinstance(existing, (list, tuple)) or any(
        not isinstance(value, str) for value in existing
    ):
        raise resume_conflict("目标词条的别名数据需要先核对")
    aliases = list(existing)
    label_key = resume_lookup_key(label)
    seen = {label_key, *(resume_lookup_key(value) for value in existing)}
    checked = {label_key}
    for original in requested:
        key = resume_lookup_key(original)
        if not key or len(key) > 192:
            raise _invalid("别名不能为空或超过 192 字符")
        if key in checked:
            continue
        checked.add(key)
        # Draft aliases are not active yet; when explicitly proposed, check them
        # against every other active owner before enabling the draft.
        if any(_matching_entries(connection, spec, kb, key)):
            raise resume_conflict("别名与其他启用词条的名称或别名冲突")
        if key not in seen:
            aliases.append(resume_text(original).strip())
            seen.add(key)
    return aliases


def create_term(
    connection: Connection,
    catalog: str,
    new_term: NewTerm,
    qualifiers: Qualifiers,
    actor: str,
) -> str:
    """Create a term inside a transaction holding its catalog writer lock."""
    if catalog == "region":
        raise _invalid("请绑定现有行政区划词条")
    spec, kb, code_column = catalog_table(catalog)
    label = resume_text(new_term.label).strip()
    if not label or len(label) > 192:
        raise _invalid("词条名称不能为空或超过 192 字符")
    qualifier = _choose_qualifier(catalog, new_term.qualifier, qualifiers)
    code = new_term.code.strip() if new_term.code else None
    if code is not None and (
        not code_column
        or not code
        or len(code) > 64
        or (catalog in _CODE_FORMATS and not re.fullmatch(_CODE_FORMATS[catalog], code))
    ):
        raise _invalid("编码格式不符合所属词库")
    if catalog == "company" and code is None:
        raise _invalid("新增企业需要提供 18 位统一社会信用代码")
    if catalog != "position" and new_term.selected_industry_codes:
        raise _invalid("只有岗位词条接受所属行业")
    if catalog != "certificate" and new_term.certificate_type is not None:
        raise _invalid("当前词库不接受证书类型")
    if catalog != "certificate" and any(
        value is not None for value in (new_term.validity_months, new_term.validity_days)
    ):
        raise _invalid("只有证书词条接受证书有效期")
    values = {spec.label: label, **actor_fields(actor)}
    if catalog == "language":
        kind = canonical_language_kind(new_term.language_kind)
        tag = new_term.language_tag
        if new_term.language_tags is not None:
            try:
                legacy_tag = normalize_language_tags(new_term.language_tags)[0]
            except ValueError as exc:
                raise _invalid(str(exc)) from exc
            if tag and tag != legacy_tag:
                raise _invalid("语种标签不一致")
            tag = tag or legacy_tag
        if not tag and kind:
            tag = recruitment_tags("", kind)[0]
        if not tag:
            raise _invalid("请选择有效的语种")
        if kind == "地区称谓" and tag != "方言":
            raise _invalid("检索用称谓归到方言")
        values.update(language_tag=tag, lookup_only=int(kind == "地区称谓"))
    elif any(x is not None for x in (new_term.language_kind, new_term.language_tags, new_term.language_tag)):
        raise _invalid("只有语言词条接受语种")
    if spec.qualifier:
        values[spec.qualifier] = qualifier
    if catalog == "certificate":
        if new_term.certificate_type not in {1, 2, 3}:
            raise _invalid("请选择有效的证书类型")
        values["certificate_type"] = new_term.certificate_type
        values["validity_months"] = new_term.validity_months
        values["validity_days"] = new_term.validity_days
    for row in _matching_entries(connection, spec, kb, resume_lookup_key(label)):
        same_qualifier = not spec.qualifier or resume_lookup_key(
            row[spec.qualifier] or ""
        ) == resume_lookup_key(qualifier or "")
        if same_qualifier:
            raise resume_conflict("词条名称或别名已存在，请绑定已有词条")
    if catalog == "skill":
        draft = connection.execute(
            select(kb.c.id, kb.c.concept_code, kb.c.aliases)
            .where(kb.c.concept_name == label, kb.c.state == 3, kb.c.is_deleted == 0)
            .with_for_update()
        ).first()
        if draft:
            if code and code != draft.concept_code:
                raise _invalid("该候选已经分配编码，请保留候选编码")
            alias_changes = {}
            if new_term.aliases:
                alias_changes["aliases"] = _new_aliases(
                    connection,
                    spec,
                    kb,
                    label,
                    new_term.aliases,
                    draft.aliases if draft.aliases is not None else (),
                )
            connection.execute(
                update(kb)
                .where(kb.c.id == draft.id)
                .values(
                    state=1,
                    **alias_changes,
                    skill_kind=qualifier,
                    updated_by=actor,
                    catalog_revision=next_revision(connection, kb),
                )
            )
            return draft.concept_code
    if new_term.aliases:
        values["aliases"] = _new_aliases(connection, spec, kb, label, new_term.aliases)
    if catalog == "position":
        industry_codes = new_term.selected_industry_codes
        if not industry_codes:
            raise _invalid("新增岗位需要选择启用的行业")
        # Lock rows in a stable order, but preserve the user's primary selection.
        industries = {
            code: resolve_target(connection, "industry", code, ())
            for code in sorted(industry_codes)
        }
        values["industry_json"] = [industries[code] for code in industry_codes]
    if code_column:
        code = code or _generate_code(connection, catalog, kb, code_column)
        values[code_column] = code
    if catalog == "company" and code:
        values["unified_code"] = code
    values["catalog_revision"] = next_revision(connection, kb)
    result = _save_term(connection, kb, values)
    return str(result.lastrowid) if spec.reference == "id" else code


def publish_alias(
    connection: Connection,
    catalog: str,
    reference: str,
    original: str,
    qualifiers: Qualifiers,
    actor: str,
) -> None:
    """Publish an alias inside a transaction holding its catalog writer lock."""
    spec, kb, _ = catalog_table(catalog)
    key = resume_lookup_key(original)
    if not key or len(key) > 192:
        raise _invalid("别名不能为空或超过 192 字符")
    if catalog == "region" and re.search(r"[/、,，;；|｜]", key):
        raise _invalid("仅单个地区名称可发布为别名，请取消发布别名后绑定")
    target = _target(connection, spec, kb, reference, qualifiers)
    target_reference = target[spec.reference]
    aliases = target["aliases"]
    if aliases is not None and not isinstance(aliases, list):
        raise resume_conflict("目标词条的别名数据需要先核对")
    already_linked = False
    for match in _matching_entries(connection, spec, kb, key):
        if match[spec.reference] != target_reference:
            raise resume_conflict("别名与其他启用词条的名称或别名冲突")
        already_linked = True
    if not already_linked:
        connection.execute(
            update(kb)
            .where(kb.c[spec.reference] == target_reference)
            .values(
                aliases=[*(aliases or []), key],
                updated_by=actor,
                catalog_revision=next_revision(connection, kb),
            )
        )
