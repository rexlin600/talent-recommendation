"""标准词库查询的列映射、引用解析和统一过滤条件。"""

from sqlalchemy import Connection, String, Table, cast, func, literal_column, or_, text
from sqlalchemy.sql.elements import ColumnElement

from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.models.knowledge import CATALOGS, Catalog

_CODE_COLUMNS = {
    "school": "school_code",
    "company": "company_code",
    "certificate": None,
}


def catalog_table(name: str) -> tuple[Catalog, Table, str | None]:
    spec = CATALOGS.get(name)
    if spec is None:
        raise BusinessError(ErrorCode.INVALID_REQUEST, "不支持的知识库类别")
    code = _CODE_COLUMNS.get(name, spec.reference)
    return spec, spec.table, code


def active_terms(kb: Table) -> list[ColumnElement[bool]]:
    filters = [kb.c.is_deleted == 0, kb.c.state == 1]
    if "review_status" in kb.c:
        filters.append(kb.c.review_status != 2)
    return filters


def parse_term_id(value: str) -> int | None:
    if value.isascii() and value.isdecimal() and len(value) <= 19:
        number = int(value)
        if 0 < number < 2**63:
            return number
    return None


def reference_value(spec: Catalog, value: str) -> str | int:
    if spec.reference == "id":
        result = parse_term_id(value)
        if result is None:
            raise BusinessError(ErrorCode.INVALID_REQUEST, "词条编号格式有误")
        return result
    return value


def name_matches(spec: Catalog, kb: Table, query: str) -> ColumnElement[bool]:
    escaped = query.lower().replace("!", "!!").replace("%", "!%").replace("_", "!_")
    return or_(
        kb.c[spec.label].contains(query, autoescape=True),
        func.json_search(
            func.lower(cast(kb.c.aliases, String)),
            "one",
            f"%{escaped}%",
            literal_column("'!'"),
            "$[*]",
        ).is_not(None),
    )


# Each directory has a serialized writer. Summing its indexed high-water marks
# keeps concurrent writes in different directories independent and monotonic.
_LEXICON_VERSION = text(
    "SELECT 1 + "
    + " + ".join(
        f"(SELECT COALESCE(MAX(catalog_revision), 0) FROM {spec.name})"
        for spec in CATALOGS.values()
    )
)


def current_lexicon_version(connection: Connection) -> int:
    return int(connection.scalar(_LEXICON_VERSION))
