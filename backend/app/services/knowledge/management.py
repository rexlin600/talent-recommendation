"""Catalog maintenance with opt-in canonical grouping and transactional receipts."""

import json
from hashlib import sha256
from uuid import uuid4

from sqlalchemy import select, text, update
from sqlalchemy.dialects import mysql

from app.common.util.language_kind import canonical_language_kind
from app.common.util.language_recruitment import normalize_language_tags
from app.common.util.knowledge_util import catalog_array
from app.common.util.resume_profile_util import redact_resume_text
from app.common.util.resume_text_util import resume_lookup_key as key
from app.dao.knowledge.catalog import (
    catalog_table,
    current_lexicon_version,
    reference_value,
)
from app.exception.resume_errors import resume_conflict, resume_not_found
from app.models.knowledge import CATALOGS
from app.models.knowledge import audit_kb_mapping_review as audit
from app.models.knowledge.catalog import relation_fields
from app.services.knowledge.mapping_catalog import (
    _invalid,
    _matching_entries,
    catalog_transaction,
    next_revision,
    resolve_target,
)


def digest(data):
    return sha256(
        json.dumps(data, ensure_ascii=False, sort_keys=True, default=str).encode()
    ).hexdigest()


def receipt(
    c,
    *,
    catalog,
    action,
    target,
    source,
    scope,
    actor,
    reason,
    result,
    request=None,
    fingerprint=None,
):
    c.execute(
        audit.insert().values(
            subject_type="catalog" if scope == "catalog" else "mapping",
            catalog=catalog,
            action=action,
            request_key=str(request or uuid4()),
            request_hash=fingerprint or digest(result),
            decision_source=source,
            decision_scope=scope,
            target_reference=target,
            created_by=actor,
            reason=redact_resume_text(reason)[:1000],
            result=result,
        )
    )


def _check_links(c, cat, ref, current, updates):
    spec = CATALOGS[cat]
    fields = relation_fields(cat)
    changes = {}
    for field, values in updates.items():
        if field not in fields:
            raise _invalid("此词库不支持该关系")
        values = list(dict.fromkeys(values))
        _, target = fields[field]
        many = field.endswith("_json")
        if not many and len(values) > 1:
            raise _invalid("仅可指定一个上级或标准词")
        if cat == "position" and field == "industry_json" and not values:
            raise _invalid("岗位需保留所属行业")
        prev = (
            catalog_array(current[field])
            if many
            else ([current[field]] if current[field] else [])
        )
        if values == prev:
            continue
        if any(
            rule["relation"] == fields[field][0] and rule["catalog"] == target
            for rule in catalog_array(current.get("relation_rules"))
        ):
            # A removed judge link must not reappear via an override.
            rules = changes.get(
                "relation_rules", catalog_array(current.get("relation_rules"))
            )
            changes["relation_rules"] = [
                r
                for r in rules
                if not (
                    r["relation"] == fields[field][0]
                    and r["catalog"] == target
                    and r["ref"] in prev
                    and r["ref"] not in values
                )
            ]
        for dest in values:
            if target == cat and dest == ref:
                raise _invalid("不能指向自身")
            checks = (
                [{current[spec.qualifier]}]
                if spec.qualifier
                and field == "standard_code"
                and current[spec.qualifier]
                else []
            )
            if resolve_target(c, target, dest, checks) != dest:
                raise _invalid("目标引用不规范")
            if field in ("parent_code", "standard_code"):
                cursor = dest
                seen = {ref}
                while cursor:
                    if cursor in seen:
                        raise _invalid("词条关系存在循环")
                    seen.add(cursor)
                    cursor = c.scalar(
                        text(
                            f"SELECT {field} FROM {spec.name} WHERE {spec.reference}=:ref"
                        ),
                        {"ref": cursor},
                    )
                    if field == "standard_code" and cursor:
                        raise _invalid("请直接选择最终标准词条")
                if field == "standard_code" and c.scalar(
                    text(
                        f"SELECT COUNT(*) FROM {spec.name} WHERE standard_code=:ref AND is_deleted=0"
                    ),
                    {"ref": ref},
                ):
                    raise _invalid("当前为其他词条的归一目标，请先调整这些引用")
        changes[field] = values if many else (values[0] if values else None)
    return changes


def change(c, body, actor):
    cat, ref = body.catalog, body.reference
    spec, kb, _ = catalog_table(cat)
    request = str(body.request_key)
    payload = body.model_dump(mode="json")
    if body.description is None:
        payload.pop("description", None)
    if body.language_tags is None:
        payload.pop("language_tags", None)
    if body.language_tag is None:
        payload.pop("language_tag", None)
    fingerprint = digest(payload)
    with catalog_transaction(c, cat):
        a = audit.c
        prior = c.execute(
            select(a.request_hash, a.created_by, a.result).where(
                a.subject_type == "catalog", a.request_key == request
            )
        ).first()
        if prior:
            if (prior.request_hash, prior.created_by) != (fingerprint, actor):
                raise resume_conflict("请求已被其他操作使用")
            return prior.result
        row = (
            c.execute(
                text(
                    f"SELECT * FROM {spec.name} WHERE {spec.reference}=:ref AND is_deleted=0 FOR UPDATE"
                ),
                {"ref": reference_value(spec, ref)},
            )
            .mappings()
            .first()
        )
        if not row or str(row[spec.reference]) != ref:
            raise resume_not_found("未找到词条")
        if (
            row["catalog_revision"] != body.revision
            or current_lexicon_version(c) != body.version
        ):
            raise resume_conflict("词库已变化，请刷新详情再确认")
        if row["state"] == 3:
            raise _invalid("请先在候选决策中确认技能")
        if body.description is not None and (
            cat not in {"position", "industry", "function", "language"} or body.action != "edit"
        ):
            raise _invalid("描述仅可在编辑岗位、行业、职能或语言词条时修改")
        changes = {}
        if body.language_tags is not None or body.language_tag is not None:
            if cat != "language" or body.action != "edit":
                raise _invalid("仅可在编辑语言词条时修改语种标签")
            tag = body.language_tag
            if body.language_tags is not None:
                try:
                    legacy_tag = normalize_language_tags(body.language_tags)[0]
                except ValueError as exc:
                    raise _invalid(str(exc)) from exc
                if tag and tag != legacy_tag:
                    raise _invalid("语种标签不一致")
                tag = tag or legacy_tag
            if row["lookup_only"] and tag != "方言":
                raise _invalid("这条词仅作为方言称谓检索，须保留方言标签")
            if tag != row["language_tag"]:
                changes["language_tag"] = tag
        if body.action in ("enable", "disable"):
            changes["state"] = 1 if body.action == "enable" else 2
            if changes["state"] == row["state"]:
                raise _invalid("状态未变化")
            if changes["state"] == 1:
                for n in [row[spec.label], *catalog_array(row["aliases"])]:
                    if any(
                        str(r[spec.reference]) != ref
                        for r in _matching_entries(c, spec, kb, key(n))
                    ):
                        raise _invalid("启用后名称或别名会与已有词条冲突")
                for field, (_, target) in relation_fields(cat).items():
                    for dest in (
                        catalog_array(row[field])
                        if field.endswith("_json")
                        else ([row[field]] if row[field] else [])
                    ):
                        resolve_target(c, target, str(dest), [])
            if changes["state"] == 2:
                if cat == "function" and c.scalar(
                    text("SELECT 1 FROM kb_function WHERE state=1 AND is_deleted=0 "
                         "AND JSON_CONTAINS(relation_rules, JSON_OBJECT("
                         "'ref',:ref,'catalog','function','relation','EQUIVALENT',"
                         "'canonical',JSON_EXTRACT('true','$'),'enabled',JSON_EXTRACT('true','$'))) LIMIT 1"),
                    {"ref": ref},
                ):
                    raise _invalid("仍有启用的职能归一到本词，请先处理归一引用")
                for source, s in CATALOGS.items():
                    for field, (_, target) in relation_fields(source).items():
                        if target != cat:
                            continue
                        predicate = (
                            f"JSON_CONTAINS({field},JSON_QUOTE(:ref))"
                            if field.endswith("_json")
                            else f"{field}=:ref"
                        )
                        if c.scalar(
                            text(
                                f"SELECT 1 FROM {s.name} WHERE state=1 AND is_deleted=0 AND {predicate} LIMIT 1"
                            ),
                            {"ref": ref},
                        ):
                            raise _invalid(
                                f"仍有 {s.name} 的关系指向本词，请先处理引用"
                            )
        elif body.action == "merge":
            if not body.relations.get("standard_code") or row["state"] != 1:
                raise _invalid("请为启用的词条选择归一目标")
            changes = _check_links(
                c, cat, ref, row, {"standard_code": body.relations["standard_code"]}
            )
        else:
            changes.update(_check_links(c, cat, ref, row, body.relations))
            label = body.label or row[spec.label]
            aliases = (
                catalog_array(row["aliases"])
                if body.aliases is None
                else list(dict.fromkeys(body.aliases))
            )
            previous = {
                key(n) for n in [row[spec.label], *catalog_array(row["aliases"])]
            }
            for n in [label, *aliases]:
                if not key(n):
                    raise _invalid("名称不能为空")
                if key(n) not in previous and any(
                    str(r[spec.reference]) != ref
                    for r in _matching_entries(c, spec, kb, key(n))
                ):
                    raise _invalid("名称或别名与其他启用词条冲突")
            if body.description is not None and (body.description or None) != row.get(
                "description"
            ):
                changes["description"] = body.description or None
            if label != row[spec.label]:
                changes[spec.label] = label
            if aliases != catalog_array(row["aliases"]):
                changes["aliases"] = aliases
        if not changes:
            raise _invalid("没有需要保存的修改")
        result = write_changes(c, cat, ref, row, changes, actor)
        receipt(
            c,
            catalog=cat,
            action=body.action,
            target=changes.get("standard_code") or ref,
            source="manual",
            scope="catalog",
            actor=actor,
            reason=body.reason,
            result=result,
            request=request,
            fingerprint=fingerprint,
        )
        return result


def write_changes(c, cat, ref, row, changes, actor):
    spec, kb, _ = catalog_table(cat)
    before = {
        k: catalog_array(row[k]) if isinstance(v, list) else row[k]
        for k, v in changes.items()
    }
    values = {
        k: json.dumps(v, ensure_ascii=False) if isinstance(v, list) else v
        for k, v in changes.items()
    }
    values.update(updated_by=actor, catalog_revision=next_revision(c, kb))
    # Every column key is provided by the catalog descriptor above.
    assignments = ",".join(f"{k}=:{k}" for k in values)
    c.execute(
        text(f"UPDATE {spec.name} SET {assignments} WHERE id=:pk"),
        dict(values, pk=row["id"]),
    )
    result = {
        "source": ref,
        "before": before,
        "after": changes,
        "version": current_lexicon_version(c),
    }
    return result


# Only business fields may be supplied. Identity, audit and generated fields
# continue to be owned by create_term and the existing review workflows.
_CREATE_FIELDS = {
    "position": {"level_no", "source", "description"},
    "industry": {"level_no", "source", "description"},
    "function": {"level_no", "description"},
    "skill": {"level_no", "description"},
    "language": {"description"},
    "certificate": {"validity_months", "validity_days", "usage_scope"},
    "major": {"level_no"},
    "company": {
        "main_business",
    },
    "school": {
        "country_code",
        "province_code",
        "city_code",
        "school_category",
        "school_level",
        "is_985",
        "is_211",
        "is_double",
        "qs_rank",
        "qs_year",
    },
}


def _create_attributes(cat, table, attributes):
    values = {}
    for name, value in attributes.items():
        if name not in _CREATE_FIELDS.get(cat, ()):
            raise _invalid("此词库不接受该业务属性")
        column_type = table.c[name].type
        if isinstance(column_type, (mysql.TINYINT, mysql.SMALLINT)):
            bounds = {
                "source": (10, 44),
                "usage_scope": (1, 2),
                "validity_days": (1, 65535),
                "level_no": (1, 255),
            }
            low, high = (
                (0, 1)
                if name.startswith("is_")
                else bounds.get(
                    name, (0, 255 if isinstance(column_type, mysql.TINYINT) else 65535)
                )
            )
            if name == "source" and cat in {"position", "industry"}:
                if type(value) is not int or not (low <= value <= high or value == 100):
                    raise _invalid("来源须为 10 至 44 的渠道编码或 100（其他）")
            elif type(value) is not int or not low <= value <= high:
                raise _invalid(f"{name} 须为 {low} 至 {high} 的整数")
        else:
            if not isinstance(value, str):
                raise _invalid(f"{name} 须为文本")
            value = value.strip()
            maximum = column_type.length or 16000
            if not value or len(value) > maximum:
                raise _invalid(f"{name} 须为 1 至 {maximum} 个字符")
            if name == "country_code":
                value = value.upper()
                if len(value) != 2 or not value.isascii() or not value.isalpha():
                    raise _invalid("国家或地区须用两位字母代码")
        values[name] = value
    if cat == "certificate" and {"validity_months", "validity_days"} <= values.keys():
        raise _invalid("证书有效期只能按月或按天填写一项")
    return values


def _create_extras(c, cat, ref, body, attributes, actor):
    spec, kb, _ = catalog_table(cat)
    row = (
        c.execute(select(kb).where(kb.c[spec.reference] == reference_value(spec, ref)))
        .mappings()
        .one()
    )
    relations = dict(body.relations)
    if cat == "major" and "school_json" in relations:
        codes = []
        school, school_table, _ = catalog_table("school")
        for target in dict.fromkeys(relations.pop("school_json")):
            resolved = resolve_target(c, "school", target, ())
            code = c.scalar(
                select(school_table.c.school_code).where(
                    school_table.c[school.reference]
                    == reference_value(school, resolved)
                )
            )
            if not code:
                raise _invalid("开设院校不存在")
            codes.append(code)
        attributes["school_json"] = codes
    attributes.update(_check_links(c, cat, ref, row, relations))
    aliases = {}
    for alias in body.aliases:
        normalized = key(alias)
        if not normalized:
            raise _invalid("别名不能为空")
        if normalized == key(body.term.label):
            continue
        if any(
            str(match[spec.reference]) != ref
            for match in _matching_entries(c, spec, kb, normalized)
        ):
            raise _invalid("别名与已有标准词条冲突")
        aliases.setdefault(normalized, alias)
    if aliases:
        attributes["aliases"] = list(aliases.values())
    attributes.update(origin=4, updated_by=actor)
    c.execute(update(kb).where(kb.c.id == row["id"]).values(**attributes))


def create(c, body, actor):
    from app.services.knowledge.mapping_catalog import create_term

    snapshot = body.model_dump(
        mode="json",
        exclude={name for name in ("aliases", "attributes", "relations") if not getattr(body, name)},
    )
    if body.term.language_kind is None:
        snapshot["term"].pop("language_kind", None)
    if body.term.language_tags is None:
        snapshot["term"].pop("language_tags", None)
    if body.term.language_tag is None:
        snapshot["term"].pop("language_tag", None)
    fingerprint = digest(snapshot)
    with catalog_transaction(c, body.catalog):
        a = audit.c
        prior = c.execute(
            select(a.request_hash, a.created_by, a.result).where(
                a.subject_type == "catalog", a.request_key == str(body.request_key)
            )
        ).first()
        if prior:
            if (prior.request_hash, prior.created_by) != (fingerprint, actor):
                raise resume_conflict("请求已被其他操作使用")
            return prior.result
        if body.catalog == "skill" and c.scalar(
            text(
                "SELECT 1 FROM kb_skill WHERE state=3 AND is_deleted=0 AND concept_name=:name LIMIT 1"
            ),
            {"name": body.term.label},
        ):
            raise _invalid("该名称已有待审技能，请从技能候选处理对应来源")
        _, table, _ = catalog_table(body.catalog)
        raw_attributes = dict(body.attributes)
        term = body.term
        if body.catalog == "language" and "language_kind" in raw_attributes:
            kind = raw_attributes.pop("language_kind")
            kind = canonical_language_kind(kind) if isinstance(kind, str) else None
            if not kind or (term.language_kind and canonical_language_kind(term.language_kind) != kind):
                raise _invalid("语种设置不一致")
            term = term.model_copy(update={"language_kind": kind})
        attributes = _create_attributes(body.catalog, table, raw_attributes)
        if body.catalog == "position" and body.relations.get("industry_json"):
            selected = body.relations["industry_json"][0]
            if term.industry_code and term.industry_code != selected:
                raise _invalid("首选行业与所属行业不一致")
            term = term.model_copy(update={"industry_code": selected})
        ref = create_term(c, body.catalog, term, (), actor)
        _create_extras(c, body.catalog, ref, body, attributes, actor)
        result = {"reference": ref, "version": current_lexicon_version(c)}
        receipt(
            c,
            catalog=body.catalog,
            action="create",
            target=ref,
            source="manual",
            scope="catalog",
            actor=actor,
            reason=body.reason,
            result=result,
            request=body.request_key,
            fingerprint=fingerprint,
        )
        return result
