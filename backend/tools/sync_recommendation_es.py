"""Publish complete read indices atomically or reconcile changed documents."""

import argparse
import json

from app.core.config import Settings
from app.core.database.engine import database_engine
from app.core.search.connection import create_elasticsearch
from app.services.recommendation.es_store import RecommendationStore
from app.services.resume.search import sync as sync_resume
from app.services.search.es_sync import sync


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--rebuild",
        action="store_true",
        help="Rebuild the resume alias and atomically swap the two job/talent aliases.",
    )
    parser.add_argument(
        "--history",
        action="store_true",
        help="Import pre-ES receipts and feedback once.",
    )
    parser.add_argument(
        "--job-talent-only",
        action="store_true",
        help="Publish only the paired job and talent indices, leaving independent resume/history data unchanged.",
    )
    args = parser.parse_args()
    if args.history and args.job_talent_only:
        parser.error("--job-talent-only cannot be combined with --history")
    settings = Settings()
    engine = database_engine(settings)
    try:
        counts = (
            {}
            if args.job_talent_only
            else sync_resume(engine, settings, rebuild=args.rebuild)
        )
        counts.update(sync(engine, settings, rebuild=args.rebuild))
        if args.history:
            from app.services.recommendation.es_windows import import_history

            with create_elasticsearch(settings) as client:
                counts.update(
                    import_history(
                        engine,
                        RecommendationStore(
                            client.options(request_timeout=60), settings
                        ),
                    )
                )
        print(json.dumps(counts, sort_keys=True))
        return int(counts["es_failed"] > 0)
    finally:
        engine.dispose()


if __name__ == "__main__":
    raise SystemExit(main())
