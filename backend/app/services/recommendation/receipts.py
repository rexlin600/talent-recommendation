"""Per-viewer read receipts, separate from list contents and feedback."""

from elasticsearch import ApiError, TransportError

from app.dao.recommendation.windows import summaries
from app.exception.errors import BusinessError
from app.services.recommendation import es_jobs, es_windows, run_cache
from app.services.recommendation.plan import digest


def _key(scope, reader, job_id):
    return "read-" + digest([scope, reader, int(job_id)])


def with_counts(store, documents):
    if not getattr(store, "fact_engine", None):
        return run_cache.project_rows_with_counts(store.settings, documents)
    scope = run_cache.scope_of(store.settings)
    ids = [int(x["project"]["id"]) for x in documents]
    active = summaries(store.fact_engine, bytes.fromhex(scope), ids)
    reader = getattr(store, "reader", None)
    revisions = {}
    if reader and active:
        try:
            revisions = es_windows._mget(
                store,
                store.windows,
                [_key(scope, reader, i) for i in active],
                fields=["read_rev"],
            )
        except (ApiError, TransportError, BusinessError):
            pass
    rows = []
    for job_id, doc in zip(ids, documents, strict=True):
        project = dict(doc["project"])
        row = active.get(job_id)
        if (
            row
            and project["ready"]
            and row["progress"]["project_count_version"]
            == run_cache.project_count_version(doc)
        ):
            meta = row["progress"]
            last = revisions.get(_key(scope, reader, job_id), {}).get("read_rev", 0)
            project.update(
                content_rev=row["content_rev"],
                recommended_count=meta["count"],
                recommendation_count_at=meta["generated_at"],
                recommendation_count_partial=not meta["complete"],
                has_new=bool(reader and row["content_rev"] > last),
            )
        rows.append(project)
    return rows


def acknowledge(store, job_id, body):
    doc = es_jobs.require_job(store, job_id)
    reader = getattr(store, "reader", None)
    if not reader or not getattr(store, "fact_engine", None):
        return {"acknowledged": False}
    with run_cache.for_store(store, doc) as cache:
        row = cache.dao.lookup(body.run_id, check_job=True)
        if (
            not row
            or not row["active_slot"]
            or row["content_rev"] != body.content_rev
            or cache.current_id() != body.run_id
        ):
            return {"acknowledged": False}
        data = {
            "record_kind": "read",
            "scope_hash": cache.scope,
            "actor_key": digest(reader),
            "job_id": job_id,
            "read_rev": body.content_rev,
        }
        try:
            store.client.update(
                index=store.windows,
                id=_key(cache.scope, reader, job_id),
                retry_on_conflict=4,
                script={
                    "source": "if (ctx._source.read_rev < params.rev) { ctx._source.read_rev = params.rev } else { ctx.op = 'none' }",
                    "params": {"rev": body.content_rev},
                },
                upsert=data,
            )
        except (ApiError, TransportError):
            return {"acknowledged": False}
        return {"acknowledged": True}
