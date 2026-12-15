"""Knowledge governance runs independently of portrait generation."""

from asyncio import to_thread

from pydantic import Field

from app.core.task.job_contract import JobParams, JobSchedule, bind_job
from app.services.knowledge.operations import run


class GovernanceParams(JobParams):
    """知识库自动审核与归一参数。"""

    domain = "知识库"
    limit: int = Field(description="单次任务最多处理的记录数", default=50, ge=1, le=500)


class RefreshParams(JobParams):
    """知识库变更影响对象刷新参数。"""

    domain = "知识库"
    limit: int = Field(
        description="单次任务最多处理的记录数", default=500, ge=1, le=500
    )


HANDLERS = {
    "review": JobSchedule(
        "knowledgeAutoReview",
        "【知识库】自动审核与归一",
        "10 0/3 * * * ?",
        300,
        GovernanceParams,
        enabled_on_install=True,
    ),
    "refresh": JobSchedule(
        "knowledgeRefresh",
        "【知识库】刷新受影响对象",
        "50 * * * * ?",
        300,
        RefreshParams,
        enabled_on_install=True,
    ),
}
RETIRED_KNOWLEDGE_JOBS = (
    "knowledgeDiscovery",
    "knowledgeArbitration",
    "knowledgePublish",
    "knowledgeQualityAudit",
    "knowledgeRecovery",
)
KNOWLEDGE_JOBS = tuple(HANDLERS.values())


def register_knowledge_jobs(handler, service):
    for stage, schedule in HANDLERS.items():
        bind_job(
            handler,
            schedule,
            lambda p, stage=stage: to_thread(
                run,
                service.engine,
                service.settings,
                stage,
                p.limit,
            ),
        )
