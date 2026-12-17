"""Directory references in configurable conditions and independently approved facts."""

from collections import defaultdict
from itertools import batched

from sqlalchemy import select

from app.dao.knowledge.catalog import active_terms, parse_term_id
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.models.knowledge import CATALOGS

# Arbitrary customer wording, scalar values and free-form evidence are not vocabulary.
_DIRECTORY = {
    "school_id": "school",
    "major_code": "major",
    "certificate_id": "certificate",
    "skill_code": "skill",
}


def _references(value):
    part = value.get("part")
    if part in _DIRECTORY:
        for code in value.get("values") or [value.get("value_code")]:
            yield part, str(code)


def inactive(conn, records):
    """Return keys whose reference is missing, pending, retired, or ambiguous in type."""
    grouped = defaultdict(set)
    for record in records:
        for part, code in _references(record):
            grouped[part].add(code)
    invalid = set()
    for part, codes in grouped.items():
        spec = CATALOGS[_DIRECTORY[part]]
        kb = spec.table
        col = kb.c[spec.reference]
        ids = (
            [i for c in codes if (i := parse_term_id(c))]
            if spec.reference == "id"
            else codes
        )
        found = set()
        for chunk in batched(ids, 500):
            found.update(
                str(i)
                for i in conn.scalars(
                    select(col).where(col.in_(chunk), *active_terms(kb))
                )
            )
        invalid.update((part, value) for value in codes - found)
    return invalid


def unavailable(record, keys):
    return any(key in keys for key in _references(record))


def require_active(conn, value):
    if inactive(conn, [value]):
        raise BusinessError(
            ErrorCode.INVALID_REQUEST,
            "目录编号或编码未启用，请核对标准词条。尚未归一的条件可以先按原文核实。",
        )


def unavailable_requirements(conn, rows):
    """Revalidate already saved conditions after a vocabulary release."""
    specs = {
        str(r["id"]): r["rule_spec"]
        for r in rows
        if r.get("enabled", True)
        and r.get("rule_spec")
        and r["rule_spec"].get("purpose") != "review"
    }
    keys = inactive(conn, specs.values())
    return sorted(key for key, value in specs.items() if unavailable(value, keys))
