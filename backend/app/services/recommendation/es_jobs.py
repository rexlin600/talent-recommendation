"""Project browsing for the recruitment workspace. Reads the job domain via ES."""

from datetime import datetime

from app.common.constants.database_constants import DATABASE_TIME_ZONE
from app.common.enums.job_enums import JobStatus
from app.common.util.datetime_util import api_time
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.schemas.recommendation.fit import JobOption
from app.schemas.recommendation.workspace import RecommendationProjectDetail
from app.services.job.search.documents import active_job


def require_job(store, job_id, *, ready=True):
    doc = store.get(store.jobs, str(job_id))
    if not active_job(doc, getattr(store, "now", None)) or doc["job_id"] != int(job_id):
        if not ready:
            raise BusinessError(ErrorCode.NOT_FOUND, "招聘项目不存在或已不在招聘中。")
        raise BusinessError(
            ErrorCode.VERSION_CONFLICT,
            "所选岗位的信息已更新或已停止招聘，请刷新后重新选择。",
        )
    if ready and not doc["ready"]:
        raise BusinessError(
            ErrorCode.VERSION_CONFLICT, "岗位画像尚未就绪，请生成画像后再匹配。"
        )
    return doc


def get_project(store, job_id):
    doc = require_job(store, job_id, ready=False)
    return RecommendationProjectDetail(**doc["project"], criteria=doc.get("criteria"))


def _filters(store, search):
    now = api_time(getattr(store, "now", None)) or datetime.now(DATABASE_TIME_ZONE)
    filters = [
        {"term": {"status": int(JobStatus.RECRUITING)}},
        {
            "bool": {
                "should": [
                    {"bool": {"must_not": [{"exists": {"field": "valid_until"}}]}},
                    {"range": {"valid_until": {"gt": now.isoformat()}}},
                ],
                "minimum_should_match": 1,
            }
        },
    ]
    if text := search.strip():
        literal = text.replace("\\", "\\\\").replace("*", "\\*").replace("?", "\\?")
        filters.append(
            {
                "bool": {
                    "should": [
                        {
                            "wildcard": {
                                key: {"value": f"*{literal}*", "case_insensitive": True}
                            }
                        }
                        for key in ("title.keyword", "company.keyword")
                    ],
                    "minimum_should_match": 1,
                }
            }
        )
    return filters


def _search(store, **options):
    page = store.client.search(
        index=store.jobs, allow_partial_search_results=False, **options
    )
    if page.get("timed_out"):
        raise BusinessError(
            ErrorCode.DEPENDENCY_UNAVAILABLE, "未能完整读取推荐岗位，请重试。"
        )
    return page["hits"]


def list_projects(store, params, *, with_counts=False):
    query = {"bool": {"filter": _filters(store, params.search)}}
    # Keep arbitrarily large page numbers below ES's default result window.
    offset, limit, after = params.offset, params.page_size, None
    while offset and (after is not None or offset + limit > 10_000):
        page = _search(
            store,
            query=query,
            source=False,
            track_total_hits=True,
            size=min(offset, 1000),
            sort=[{"job_id": "desc"}],
            search_after=after,
        )
        total = page["total"]["value"]
        if not page["hits"] or params.offset >= total:
            return [], total
        after = page["hits"][-1]["sort"]
        offset -= len(page["hits"])
    page = _search(
        store,
        query=query,
        source_includes=(
            ["project", "portrait_token", "policy_version", "lexicon_version"]
            if with_counts
            else ["project"]
        ),
        track_total_hits=True,
        size=limit,
        from_=offset,
        sort=[{"job_id": "desc"}],
        search_after=after,
    )
    documents = [hit["_source"] for hit in page["hits"]]
    if with_counts:
        from app.services.recommendation.receipts import with_counts as counts_for

        rows = counts_for(store, documents)
    else:
        rows = [item["project"] for item in documents]
    return rows, page["total"]["value"]


def list_jobs(store, search):
    page = _search(
        store,
        size=50,
        source_includes=["job_id", "title", "company", "portrait_token"],
        query={
            "bool": {"filter": [*_filters(store, search), {"term": {"ready": True}}]}
        },
        sort=[{"confirmed_at": "desc"}, {"job_id": "desc"}],
    )
    return [
        JobOption(
            id=str(doc["job_id"]),
            title=doc["title"],
            company=doc["company"],
            change_token=doc["portrait_token"],
        )
        for hit in page["hits"]
        if (doc := hit.get("_source"))
    ]
