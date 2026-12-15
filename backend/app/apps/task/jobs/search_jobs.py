"""Independent ES publishers and a separately retriable Milvus delivery job."""

from asyncio import to_thread

from pydantic import Field

from app.core.task.job_contract import JobParams, JobSchedule, bind_job
from app.services.resume import search as resumes
from app.services.search import es_sync, vector_sync


class SearchRefresh(JobParams):
    """搜索索引刷新参数。"""

    domain = "检索"
    limit: int = Field(description="单次任务最多处理的记录数", default=50, ge=1, le=200)


class VectorRefresh(JobParams):
    """向量刷新参数。"""

    domain = "向量"
    limit: int = Field(description="单次任务最多处理的记录数", default=32, ge=1, le=200)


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
    "【人才】同步档案和经历至 ES",
    "10/30 * * * * ?",
    120,
    SearchRefresh,
    enabled_on_install=True,
)
JOB = JobSchedule(
    "jobSearchRefresh",
    "【岗位】同步岗位和条款至 ES",
    "25/30 * * * * ?",
    120,
    SearchRefresh,
    enabled_on_install=True,
)
VECTOR = JobSchedule(
    "vectorSearchRefresh",
    "【检索】同步整段经历和整岗向量至 Milvus",
    "7/15 * * * * ?",
    300,
    VectorRefresh,
    enabled_on_install=True,
)
SEARCH_JOBS = (RESUME, TALENT, JOB, VECTOR)


def register_search_jobs(handler, service):
    args = service.engine, service.settings
    bind_job(handler, RESUME, lambda p: to_thread(resumes.sync, *args, limit=p.limit))
    bind_job(
        handler,
        TALENT,
        lambda p: to_thread(
            es_sync.refresh_changed, *args, limit=p.limit, domain="talent"
        ),
    )
    bind_job(
        handler,
        JOB,
        lambda p: to_thread(
            es_sync.refresh_changed, *args, limit=p.limit, domain="job"
        ),
    )
    bind_job(
        handler, VECTOR, lambda p: to_thread(vector_sync.sync, *args, limit=p.limit)
    )
