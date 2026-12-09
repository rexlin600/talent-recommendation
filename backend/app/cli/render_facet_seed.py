"""Render the checked-in MySQL seed for the recommendation facet registry."""

import json

from app.common.facets import FACET_VERSION, RECOMMENDATION_FACETS


def _sql_string(value):
    if value is None:
        return "NULL"
    if isinstance(value, int):
        return str(value)
    if isinstance(value, tuple):
        value = json.dumps(value, ensure_ascii=False, separators=(",", ":"))
    if "\\" in value:
        raise ValueError("Backslashes are not supported in the facet seed")
    return "'" + value.replace("'", "''") + "'"


def render():
    columns = (
        "version",
        "facet_code",
        "facet_name",
        "dimension",
        "pair_kind",
        "value_kind",
        "comparator",
        "catalogs",
        "allowed_uses",
        "qualifier",
        "unit",
    )
    rows = [
        "  ("
        + ", ".join(
            map(
                _sql_string,
                (
                    FACET_VERSION,
                    facet.code,
                    facet.name,
                    facet.dimension,
                    facet.pair_kind,
                    facet.value_kind,
                    facet.comparator,
                    facet.catalogs,
                    facet.uses,
                    facet.qualifier,
                    facet.unit,
                ),
            )
        )
        + ")"
        for facet in sorted(RECOMMENDATION_FACETS.values(), key=lambda item: item.code)
    ]
    return (
        "-- 推荐字段字典种子。由 app.cli.render_facet_seed 从代码定义生成，请勿直接修改。\n"
        "-- 只用于空表初始化。已有库请先检查 app.cli.prune_kb_facets，不要重导。\n"
        "SET NAMES utf8mb4;\n"
        "START TRANSACTION;\n\n"
        "INSERT INTO kb_facet ("
        + ", ".join(columns)
        + ") VALUES\n"
        + ",\n".join(rows)
        + ";\n\nCOMMIT;\n"
    )


if __name__ == "__main__":
    print(render(), end="")
