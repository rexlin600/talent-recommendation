"""Inspect or run the same term loop as the scheduler. Defaults to shadow."""

import argparse
import json
import logging

from app.core.config import Settings
from app.core.database.engine import database_engine
from app.models.knowledge import CATALOGS
from app.services.knowledge.operations import review


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--catalog", choices=sorted(CATALOGS))
    parser.add_argument("--term", action="append", default=[])
    parser.add_argument("--limit", type=int)
    parser.add_argument("--include-manual", action="store_true")
    parser.add_argument("--apply", action="store_true")
    opts = parser.parse_args()
    if opts.limit is not None and opts.limit < 1:
        parser.error("limit must be positive")
    s = Settings()
    logging.basicConfig(level=logging.INFO)
    logging.getLogger("httpx").setLevel(logging.WARNING)
    engine = database_engine(s)
    try:
        result = review(
            engine,
            s,
            opts.limit,
            catalog=opts.catalog,
            terms=opts.term,
            include_manual=opts.include_manual,
            shadow=not opts.apply,
        )
        print(json.dumps(result, sort_keys=True))
    finally:
        engine.dispose()


if __name__ == "__main__":
    main()
