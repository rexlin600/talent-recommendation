"""Read and maintain the knowledge catalogs used by résumé and portrait review."""

import re
from collections.abc import Sequence
from contextlib import contextmanager
from hashlib import sha256
from uuid import uuid4

from sqlalchemy import (
    JSON,
    BigInteger,
    String,
    cast,
    column,
    func,
    insert,
    literal_column,
    or_,
    select,
    table,
    text,
    update,
)
from sqlalchemy.engine import Connection
from sqlalchemy.exc import DBAPIError

from app.common.util.database_util import actor_fields, one
from app.common.util.resume_text_util import resume_lookup_key, resume_text
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.exception.resume_errors import resume_conflict, resume_not_found
from app.models.knowledge import CATALOGS
from app.schemas.common.request import PageRequest
from app.schemas.common.response import Page
from app.schemas.resume.mapping import NewTerm, StandardTerm
from app.services.resume.dictionary import region_dictionary_labels

Qualifiers = Sequence[set[str] | None]

_CODE_COLUMNS = {
    "school": "school_code",
    "company": "company_code",
    "certificate": None,
}
_CODE_FORMATS = {
    "ethnicity": r"[A-Z]{2}",
    "position": r"ZW[0-9]{6}",
    "industry": r"HY[0-9]{6}",
    "function": r"[A-Z0-9]{8}",
    "major": r"[A-Z0-9]{8}",
    "company": r"[A-Z0-9]{18}",
    "language": r"(?:lang-[a-z]{2,3}|(?:[a-z0-9]+-){0,2}[0-9]+)",
}
_SKILL_KINDS = {"SKILL", "TOOL", "METHOD", "EXPERIENCE", "CONDITION"}


def _invalid(message: str) -> BusinessError:
    return BusinessError(ErrorCode.INVALID_REQUEST, message)


def _catalog(name: str):
    spec = CATALOGS.get(name)
    if spec is None:
        raise _invalid("不支持的知识库类别")
    code = _CODE_COLUMNS.get(name, spec.reference)
    cols = [
        column("id", BigInteger),
        column(spec.label, String),
        column("aliases", JSON),
        column("state"),
        column("is_deleted"),
        column("created_by"),
        column("updated_by"),
    ]
    if code:
        cols.append(column(code, String))
    if spec.qualifier:
        cols.append(column(spec.qualifier, String))
    if name == "position":
        cols.append(column("industry_json", JSON))
    if name == "industry":
        cols.append(column("review_status"))
    if name == "company":
        cols.append(column("unified_code", String))
    if name == "certificate":
        cols.append(column("certificate_type"))
    return spec, table(spec.name, *cols), code


def _active(kb):
    filters = [kb.c.is_deleted == 0, kb.c.state == 1]
    if "review_status" in kb.c:
        filters.append(kb.c.review_status != 2)
    return filters


def _id(value: str) -> int | None:
    if value.isascii() and value.isdecimal() and len(value) <= 19:
        number = int(value)
        if 0 < number < 2**63:
            return number
    return None


def _reference(spec, value: str) -> str | int:
    if spec.reference == "id":
        result = _id(value)
        if result is None:
            raise _invalid("词条编号格式有误")
        return result
    return value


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
        with connection.begin():
            if catalog is not None:
                spec, _, _ = _catalog(catalog)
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
    connection: Connection, catalog: str, q: str | None, page: PageRequest
) -> Page[StandardTerm]:
    spec, kb, code = _catalog(catalog)
    filters = list(_active(kb))
    query = resume_text(q or "").strip()
    if query:
        escaped = query.lower().replace("!", "!!").replace("%", "!%").replace("_", "!_")
        matches = [
            kb.c[spec.label].contains(query, autoescape=True),
            func.json_search(
                func.lower(cast(kb.c.aliases, String)),
                "one",
                f"%{escaped}%",
                literal_column("'!'"),
                "$[*]",
            ).is_not(None),
        ]
        if code and (catalog not in {"company", "ethnicity"} or query.isascii()):
            matches.append(
                func.lower(kb.c[code]).contains(query.lower(), autoescape=True)
            )
        if spec.reference == "id" and (number := _id(query)) is not None:
            matches.append(kb.c.id == number)
        filters.append(or_(*matches))
    total = connection.scalar(select(func.count()).select_from(kb).where(*filters))
    cols = [kb.c[spec.reference], kb.c[spec.label]]
    if spec.qualifier:
        cols.append(kb.c[spec.qualifier])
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
        )
        for row in entries
    ]
    return Page[StandardTerm].from_request(page, terms, total)


def _target(connection, spec, kb, reference: str, qualifiers: Qualifiers):
    row = one(
        connection,
        select(kb)
        .where(kb.c[spec.reference] == _reference(spec, reference), *_active(kb))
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
    spec, kb, _ = _catalog(catalog)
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
    statement = select(*cols).where(*_active(kb)).with_for_update(read=True)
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
    if catalog in {"position", "industry", "function", "major"}:
        prefix = {
            "position": "ZW",
            "industry": "HY",
            "function": "FN",
            "major": "MA",
        }[catalog]
        code = kb.c[code_column]
        previous = connection.scalar(
            select(code)
            .where(func.regexp_like(code, "^" + prefix + "[0-9]{6}$", "c"))
            .order_by(code.desc())
            .limit(1)
            .with_for_update()
        )
        number = int(previous[2:]) + 1 if previous else 1
        if number > 999999:
            raise resume_conflict("可自动分配的词条编码已用完")
        return f"{prefix}{number:06d}"
    if catalog == "language":
        return f"manual-{uuid4().int}"
    return f"manual-{uuid4().hex}"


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
    spec, kb, code_column = _catalog(catalog)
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
    if catalog == "ethnicity" and code is None:
        raise _invalid("新增民族需要提供两位大写字母代码")
    if catalog == "company" and code is None:
        raise _invalid("新增企业需要提供 18 位统一社会信用代码")
    if catalog != "position" and new_term.industry_code is not None:
        raise _invalid("只有职位词条接受所属行业")
    if catalog != "certificate" and new_term.certificate_type is not None:
        raise _invalid("当前词库不接受证书类型")
    values = {spec.label: label, **actor_fields(actor)}
    if spec.qualifier:
        values[spec.qualifier] = qualifier
    if catalog == "certificate":
        if new_term.certificate_type not in {1, 2, 3}:
            raise _invalid("请选择有效的证书类型")
        values["certificate_type"] = new_term.certificate_type
    for row in _matching_entries(connection, spec, kb, resume_lookup_key(label)):
        same_qualifier = not spec.qualifier or resume_lookup_key(
            row[spec.qualifier] or ""
        ) == resume_lookup_key(qualifier or "")
        if same_qualifier:
            raise resume_conflict("词条名称或别名已存在，请绑定已有词条")
    if catalog == "position":
        if not new_term.industry_code:
            raise _invalid("新增职位需要选择启用的行业")
        industry = resolve_target(connection, "industry", new_term.industry_code, ())
        values["industry_json"] = [industry]
    if catalog == "industry":
        values["review_status"] = 1
    if code_column:
        code = code or _generate_code(connection, catalog, kb, code_column)
        values[code_column] = code
    if catalog == "company" and code:
        values["unified_code"] = code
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
    spec, kb, _ = _catalog(catalog)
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
            .values(aliases=[*(aliases or []), key], updated_by=actor)
        )
