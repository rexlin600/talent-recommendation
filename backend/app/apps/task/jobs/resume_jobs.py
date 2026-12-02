from pydantic import Field

from app.common.constants.resume_constants import MAX_PARSE_WORKERS
from app.core.task import job_contract

# Keep the existing résumé worker integration importable.
JobSchedule = job_contract.JobSchedule
parse_job_params = job_contract.parse_job_params
bind_resume_job = job_contract.bind_job


class JobParams(job_contract.JobParams):
    domain = "简历"


class ParseDispatch(JobParams):
    limit: int = Field(default=10, ge=1, le=MAX_PARSE_WORKERS)
    lease_seconds: int = Field(default=360, ge=60, le=480)


class ParseRecovery(JobParams):
    limit: int = Field(default=50, ge=1, le=500)
    max_attempts: int = Field(default=3, ge=1, le=10)


class ExportDispatch(JobParams):
    limit: int = Field(default=1, ge=1, le=3)
    lease_seconds: int = Field(default=900, ge=120, le=1200)


class CloudCleanup(JobParams):
    limit: int = Field(default=20, ge=1, le=100)


class IntakeRecovery(JobParams):
    limit: int = Field(default=20, ge=1, le=100)
    stale_seconds: int = Field(default=1800, ge=300, le=86400)


ResumeJob = JobSchedule


PARSE_DISPATCH = ResumeJob(
    "resumeParseDispatch",
    "【简历】解析并抽取简历",
    "0/10 * * * * ?",
    540,
    ParseDispatch,
)
PARSE_RECOVERY = ResumeJob(
    "resumeParseRecover", "【简历】回收解析超时简历", "15 * * * * ?", 60, ParseRecovery
)
EXPORT_DISPATCH = ResumeJob(
    "resumeExportDispatch",
    "【简历】生成导出文件",
    "5/10 * * * * ?",
    1260,
    ExportDispatch,
)
CLOUD_CLEANUP = ResumeJob(
    "resumeCloudFileCleanup",
    "【手动】清理百炼临时文件",
    "45 * * * * ?",
    120,
    CloudCleanup,
)
INTAKE_RECOVERY = ResumeJob(
    "resumeIntakeRecover", "【简历】清理未登记原件", "30 * * * * ?", 60, IntakeRecovery
)

RESUME_JOBS = (
    PARSE_DISPATCH,
    PARSE_RECOVERY,
    EXPORT_DISPATCH,
    CLOUD_CLEANUP,
    INTAKE_RECOVERY,
)
