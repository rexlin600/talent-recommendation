"""Delete non-recommendation definitions from the local kb_facet registry."""

import argparse
import json

from app.common.util.database_util import database_lock
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.services.concepts import prune_kb_facets


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--apply", action="store_true", help="Apply after validating the registry"
    )
    args = parser.parse_args()
    settings = Settings()
    url = settings.require_database_url()
    if url.host not in {"127.0.0.1", "localhost", "::1"}:
        parser.error("此工具仅允许操作本地 MySQL 数据库。")
    engine = database_engine(settings)
    try:
        if args.apply:
            with database_lock(engine, "facet-prune") as acquired:
                if not acquired:
                    raise RuntimeError("正在清理字段字典，请稍后重试。")
                with engine.begin() as connection:
                    result = prune_kb_facets(connection, apply=True)
        else:
            with engine.connect() as connection:
                result = prune_kb_facets(connection)
        print(json.dumps(result, ensure_ascii=False, indent=2))
    finally:
        engine.dispose()


if __name__ == "__main__":
    main()
