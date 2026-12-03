"""Schedule and validated batch parameter for the talent portrait job."""

from pydantic import Field

from app.core.task.job_contract import JobParams, JobSchedule


class ProfileBuild(JobParams):
    domain = "画像"

    limit: int = Field(default=20, ge=1, le=200)


# One run freezes, generates and publishes each queued portrait in a single transaction.
PROFILE_BUILD = JobSchedule(
    "talentProfileBuild",
    "【人才】生成人才画像",
    "20/30 * * * * ?",
    180,
    ProfileBuild,
)

TALENT_JOBS = (PROFILE_BUILD,)

# Handlers of earlier designs. The installer removes their scheduler records.
RETIRED_TALENT_JOBS = (
    "talentProfileDispatch",
    "talentProfileRecover",
    "talentProfilePublish",
)
