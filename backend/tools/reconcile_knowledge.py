"""Local-only historical projections. Defaults to a read-only inventory."""

import argparse
import json
import time
from collections import Counter
from concurrent.futures import ThreadPoolExecutor

from sqlalchemy import text

from app.common.util.database_util import database_lock
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.dao.job.portrait import JobPortraitDAO
from app.services.knowledge.reconcile import ResumeCrypto, refresh_resume
from app.services.knowledge.term_groups import ACTOR
from app.services.talent.profile.worker import ProfileWorker

QUERIES = {
    "resume": "select id from resume where status in (3,5) and is_deleted=0",
    "job": "select job_id from job_portrait where state=3 and is_deleted=0",
    "talent": "select talent_id from talent_portrait where state=2 and is_deleted=0",
}


def run(engine, settings, *, apply=False, workers=2, force=False):
    started = time.perf_counter()
    report = {}
    with database_lock(engine, "portrait-build") as acquired:
        if not acquired:
            raise RuntimeError("Portrait build in progress")

        def job(i):
            with engine.begin() as c:
                return JobPortraitDAO(c).refresh_skills(i, ACTOR)

        def resume(i):
            return refresh_resume(engine, i, crypto, force=force, settings=settings)

        if apply:
            crypto = ResumeCrypto(settings.resume_data_key)
            worker = ProfileWorker(engine, ACTOR)
            functions = {"resume": resume, "job": job, "talent": worker.refresh_skills}
        for domain, sql in QUERIES.items():
            with engine.connect() as c:
                ids = c.scalars(text(sql + " order by 1")).all()
            start = time.perf_counter()
            counts = Counter(total=len(ids))
            if apply:

                def refresh(i, domain=domain):
                    for attempt in range(3):
                        try:
                            result = functions[domain](i)
                            return (
                                Counter([result]) if isinstance(result, str) else result
                            )
                        except Exception as exc:  # noqa: BLE001 - stop on any failed owner, printing no private payload
                            code = (
                                getattr(getattr(exc, "orig", None), "args", ())
                                or (None,)
                            )[0]
                            if code in (1205, 1213) and attempt < 2:
                                time.sleep(0.1 * (attempt + 1))
                                continue
                            import traceback

                            location = traceback.extract_tb(exc.__traceback__)[-1]
                            print(
                                json.dumps(
                                    {
                                        "domain": domain,
                                        "id": i,
                                        "error": type(exc).__name__,
                                        "site": location.name,
                                        "line": location.lineno,
                                    }
                                ),
                                flush=True,
                            )
                            return Counter(failed=1)

                with ThreadPoolExecutor(max_workers=workers) as pool:
                    for offset in range(0, len(ids), 100):
                        for row in pool.map(refresh, ids[offset : offset + 100]):
                            counts.update(row)
                        if counts["failed"]:
                            break
            report[domain] = {
                **counts,
                "seconds": round(time.perf_counter() - start, 3),
            }
            print(json.dumps({domain: report[domain]}), flush=True)
            if counts["failed"]:
                raise RuntimeError(
                    "Replay stopped. Fix and retry before advancing to the next domain."
                )
    report["seconds"] = round(time.perf_counter() - started, 3)
    return report


def sync_replay(engine, settings, **options):
    """Refresh each domain through its regular publisher after a knowledge replay."""
    from app.services.resume.search import sync as sync_resumes
    from app.services.search.es_sync import sync as sync_documents
    from tools.sync_vectors import deliver

    if not options.get("apply"):
        raise ValueError("Search delivery requires --apply")
    report = run(engine, settings, **options)
    report["resume_index"] = sync_resumes(engine, settings)
    report["index"] = sync_documents(engine, settings)
    if any(
        report["index"].get(k) for k in ("es_failed", "es_gate_failed", "es_deferred")
    ):
        raise RuntimeError(
            "Domain publication incomplete. Check ES delivery before retrying."
        )
    if settings.vector_index_enabled:
        owners = report["talent"]["total"] + report["job"]["total"]
        deliveries = deliver(engine, settings, limit=32, batches=owners // 32 + 2)
        report["deliveries"] = deliveries
        if deliveries["failed"] or deliveries["deferred"]:
            raise RuntimeError("Milvus delivery incomplete. Check publication status.")
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    parser.add_argument(
        "--force", action="store_true", help="Recheck unchanged archive versions"
    )
    parser.add_argument("--workers", type=int, default=2, choices=range(1, 5))
    parser.add_argument(
        "--sync-search",
        action="store_true",
        help="Publish changed ES documents and pending Milvus segments. Requires --apply.",
    )
    args = parser.parse_args()
    if args.sync_search and not args.apply:
        parser.error("--sync-search requires --apply")
    execute = sync_replay if args.sync_search else run
    del args.sync_search
    settings = Settings()
    print(json.dumps(execute(database_engine(settings), settings, **vars(args))))


if __name__ == "__main__":
    main()
