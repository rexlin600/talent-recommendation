from sqlalchemy import inspect, select
from sqlalchemy.engine import Connection

from app.models.knowledge.kb_region import kb_region
from app.schemas.knowledge.region import RegionOption


def region_options(connection: Connection) -> list[RegionOption]:
    if not inspect(connection).has_table(kb_region.name):
        return []
    region = kb_region.c
    rows = connection.execute(
        select(
            region.region_code,
            region.region_name,
            region.parent_code,
            region.level_no,
            region.aliases,
        )
        .where(
            region.state == 1, region.is_deleted == 0, region.level_no.in_((1, 2, 3))
        )
        .order_by(region.level_no, region.region_code)
    )
    options = []
    levels = {}
    for code, name, parent, level, aliases in rows:
        # Municipalities and province-administered counties may skip level 2.
        if not ((level == 1 and parent is None) or 0 < levels.get(parent, 0) < level):
            continue
        levels[code] = level
        names = aliases if isinstance(aliases, list) else []
        options.append(
            RegionOption(
                code=code,
                name=name,
                parent_code=parent,
                level_no=level,
                aliases=[alias for alias in names if isinstance(alias, str)],
            )
        )
    return options
