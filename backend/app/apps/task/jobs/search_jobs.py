"""Independent ES publishers and a separately retriable Milvus delivery job."""

from asyncio import to_thread

from pydantic import Field

from app.core.task.job_contract import JobParams, JobSchedule, bind_job
from app.services.resume import search as resumes
from app.services.search import es_sync, streams, vector_sync


class SearchRefresh(JobParams):
    """搜索索引刷新参数。"""

    domain = "检索"
    limit: int = Field(description="每批处理的主体数", default=50, ge=1, le=200)


class VectorRefresh(JobParams):
    """向量刷新参数。"""

    domain = "向量"
    limit: int = Field(description="每批处理的主体数", default=32, ge=1, le=200)


RESUME = JobSchedule(
    "resumeSearchRefresh",
    "【简历】同步已确认档案至 ES",
    "2/30 * * * * ?",
    120,
    SearchRefresh,
    enabled_on_install=True,
)
TALENT = JobSchedule(
    "talentSearchRefresh",
    "【人才】对账并修复 ES 人才索引",
    "10 0/5 * * * ?",
    120,
    SearchRefresh,
    enabled_on_install=True,
)
JOB = JobSchedule(
    "jobSearchRefresh",
    "【岗位】对账并修复 ES 岗位索引",
    "25 0/5 * * * ?",
    120,
    SearchRefresh,
    enabled_on_install=True,
)
VECTOR = JobSchedule(
    "vectorSearchRefresh",
    "【检索】对账并修复 Milvus 向量",
    "7 1/10 * * * ?",
    300,
    VectorRefresh,
    enabled_on_install=True,
)
STREAM = JobSchedule(
    "searchStreamConsume",
    "【检索】消费 Redis 变更并同步 ES 和向量",
    "0/5 * * * * ?",
    180,
    SearchRefresh,
    enabled_on_install=True,
)
WINDOWS = JobSchedule(
    "recommendationWindowRefresh",
    "【推荐】刷新变更岗位、检查缺额和恢复失败批次",
    "37 * * * * ?",
    180,
    SearchRefresh,
    enabled_on_install=True,
)
SEARCH_JOBS = (RESUME, TALENT, JOB, VECTOR, STREAM, WINDOWS)


def _refresh_search(engine, settings, *, limit, domain):
    result = es_sync.refresh_changed(engine, settings, limit=limit, domain=domain)
    if result.get("es_failed"):
        # Do not acknowledge a failed publication as a successful scheduler run.
        # The previous index stays available and the next scheduled run can retry.
        raise RuntimeError("搜索索引同步失败")
    return result


def register_search_jobs(handler, service):
    from app.services.recommendation.lifecycle import tick

    args = service.engine, service.settings
    bind_job(handler, WINDOWS, lambda p: to_thread(tick, *args, limit=p.limit))
    bind_job(
        handler, STREAM, lambda p: to_thread(streams.consume, *args, limit=p.limit)
    )
    bind_job(handler, RESUME, lambda p: to_thread(resumes.sync, *args, limit=p.limit))
    bind_job(
        handler,
        TALENT,
        lambda p: to_thread(_refresh_search, *args, limit=p.limit, domain="talent"),
    )
    bind_job(
        handler,
        JOB,
        lambda p: to_thread(_refresh_search, *args, limit=p.limit, domain="job"),
    )
    bind_job(
        handler, VECTOR, lambda p: to_thread(vector_sync.sync, *args, limit=p.limit)
    )
