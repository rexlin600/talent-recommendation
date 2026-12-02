"""Scheduling contracts for standalone talent profile generation.

Install TALENT_JOBS once durable build records, per-dimension leases and atomic
publication are implemented.
"""

from pydantic import Field

from app.apps.task.jobs.resume_jobs import JobParams, JobSchedule


class ProfileDispatch(JobParams):
    limit: int = Field(default=5, ge=1, le=20)
    lease_seconds: int = Field(default=120, ge=30, le=150)


class ProfileRecovery(JobParams):
    limit: int = Field(default=50, ge=1, le=500)
    max_attempts: int = Field(default=3, ge=1, le=10)


class ProfilePublish(JobParams):
    limit: int = Field(default=10, ge=1, le=100)


# Dispatch claims bounded batches of dimension tasks under independent leases.
PROFILE_DISPATCH = JobSchedule(
    "talentProfileDispatch",
    "【人才】调度画像构建",
    "20/30 * * * * ?",
    180,
    ProfileDispatch,
)
# Recovery retries only failed or expired dimensions up to the attempt limit.
PROFILE_RECOVERY = JobSchedule(
    "talentProfileRecover",
    "【人才】恢复画像构建",
    "40 * * * * ?",
    60,
    ProfileRecovery,
)
# Publish validates all seven results and their shared input before committing.
PROFILE_PUBLISH = JobSchedule(
    "talentProfilePublish", "【人才】发布画像", "25/30 * * * * ?", 90, ProfilePublish
)

TALENT_JOBS = (PROFILE_DISPATCH, PROFILE_RECOVERY, PROFILE_PUBLISH)
