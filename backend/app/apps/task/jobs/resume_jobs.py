from pydantic import Field

from app.common.constants.resume_constants import MAX_PARSE_WORKERS
from app.core.task import job_contract

# Keep the existing résumé worker integration importable.
JobSchedule = job_contract.JobSchedule
parse_job_params = job_contract.parse_job_params
bind_resume_job = job_contract.bind_job


class JobParams(job_contract.JobParams):
    """任务调度器传入的业务参数，拒绝未知字段。"""

    domain = "简历"


class ParseDispatch(JobParams):
    """简历解析派发参数。"""

    limit: int = Field(
        description="单次任务最多处理的记录数", default=10, ge=1, le=MAX_PARSE_WORKERS
    )
    lease_seconds: int = Field(
        description="任务领取后保留执行权的秒数", default=360, ge=60, le=480
    )


class ParseRecovery(JobParams):
    """简历解析超时回收参数。"""

    limit: int = Field(description="单次任务最多处理的记录数", default=50, ge=1, le=500)
    max_attempts: int = Field(description="允许尝试的最大次数", default=3, ge=1, le=10)


class CloudCleanup(JobParams):
    """简历解析临时文件清理参数。"""

    limit: int = Field(description="单次任务最多处理的记录数", default=20, ge=1, le=100)


class IntakeRecovery(JobParams):
    """简历接入中断恢复参数。"""

    limit: int = Field(description="单次任务最多处理的记录数", default=20, ge=1, le=100)
    stale_seconds: int = Field(
        description="超过此秒数未更新的接入记录可进入恢复流程",
        default=1800,
        ge=300,
        le=86400,
    )


ResumeJob = JobSchedule


PARSE_DISPATCH = ResumeJob(
    "resumeParseDispatch",
    "【简历】解析并抽取简历",
    "0/10 * * * * ?",
    540,
    ParseDispatch,
    enabled_on_install=True,
)
PARSE_RECOVERY = ResumeJob(
    "resumeParseRecover",
    "【简历】回收解析超时简历",
    "15 * * * * ?",
    60,
    ParseRecovery,
    enabled_on_install=True,
)
CLOUD_CLEANUP = ResumeJob(
    "resumeCloudFileCleanup",
    "【手动】清理百炼临时文件",
    "45 * * * * ?",
    120,
    CloudCleanup,
)
INTAKE_RECOVERY = ResumeJob(
    "resumeIntakeRecover",
    "【简历】清理未登记原件",
    "30 * * * * ?",
    60,
    IntakeRecovery,
    enabled_on_install=True,
)

RESUME_JOBS = (
    PARSE_DISPATCH,
    PARSE_RECOVERY,
    CLOUD_CLEANUP,
    INTAKE_RECOVERY,
)
