"""Inspect or run the same term loop as the scheduler. Defaults to shadow."""

import argparse
import json
import logging

from app.core.config import Settings
from app.core.database.engine import database_engine
from app.models.knowledge import CATALOGS
from app.services.knowledge.operations import review, sweep


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--catalog", choices=sorted(CATALOGS))
    parser.add_argument("--term", action="append", default=[])
    parser.add_argument("--limit", type=int)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--include-manual", action="store_true")
    mode.add_argument(
        "--recheck-scope",
        action="store_true",
        help="locally requeue machine bindings that add an unsupported specialty or task",
    )
    mode.add_argument(
        "--rebind-known",
        action="store_true",
        help="only retry deterministic matches of prior machine abstentions",
    )
    mode.add_argument(
        "--sweep",
        action="store_true",
        help="one complete pass over pending spellings in bounded batches",
    )
    mode.add_argument(
        "--close-drafts",
        action="store_true",
        help="close completed machine skill drafts, preserving per-source bindings",
    )
    parser.add_argument(
        "--include-unlinked",
        action="store_true",
        help="also close untouched generated skill drafts without a current source",
    )
    parser.add_argument("--batch-size", type=int, default=250)
    parser.add_argument(
        "--local-only",
        action="store_true",
        help="disable model calls during this invocation",
    )
    parser.add_argument("--apply", action="store_true")
    opts = parser.parse_args()
    if opts.recheck_scope and opts.catalog not in (
        None,
        "skill",
        "major",
        "industry",
        "position",
    ):
        parser.error("--recheck-scope supports skill, major, industry and position")
    if opts.include_unlinked and not opts.close_drafts:
        parser.error("--include-unlinked requires --close-drafts")
    if opts.close_drafts and (opts.catalog not in (None, "skill") or opts.term):
        parser.error(
            "--close-drafts supports only the skill catalog and no --term filter"
        )
    if opts.limit is not None and opts.limit < 1 or not 1 <= opts.batch_size <= 1000:
        parser.error("limit must be positive and batch-size must be 1..1000")
    s = Settings()
    if opts.local_only or opts.rebind_known:
        s = s.model_copy(
            update={
                "knowledge_model_review_enabled": False,
                "knowledge_web_search_enabled": False,
            }
        )
    logging.basicConfig(level=logging.INFO)
    logging.getLogger("httpx").setLevel(logging.WARNING)
    engine = database_engine(s)
    try:
        if opts.recheck_scope:
            from app.services.knowledge.scope_review import recheck

            report = recheck(
                engine,
                s,
                apply=opts.apply,
                limit=opts.limit,
                catalog=opts.catalog,
                terms=opts.term,
                batch_size=opts.batch_size,
            )
            print(json.dumps(report, sort_keys=True))
            return
        if opts.close_drafts:
            from app.services.knowledge.skill_cleanup import retire_drafts

            report = retire_drafts(
                engine,
                apply=opts.apply and s.knowledge_governance_mode == "live",
                include_unlinked=opts.include_unlinked,
                limit=opts.limit,
            )
            print(json.dumps(report, sort_keys=True))
            return
        run = sweep if opts.sweep else review
        kwargs = (
            {"batch_size": opts.batch_size}
            if opts.sweep
            else {
                "include_manual": opts.include_manual,
                "known_only": opts.rebind_known,
            }
        )
        result = run(
            engine,
            s,
            limit=opts.limit,
            catalog=opts.catalog,
            terms=opts.term,
            shadow=not opts.apply,
            **kwargs,
        )
        print(json.dumps(result, sort_keys=True))
    finally:
        engine.dispose()


if __name__ == "__main__":
    main()
