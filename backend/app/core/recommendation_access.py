"""Two independently configurable permissions for the workbench service actor."""

from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError


def permitted(actor: str, configured: str) -> bool:
    return bool(
        actor and actor != "-" and actor in {s.strip() for s in configured.split(",")}
    )


def require_rollout(settings, job_id: int) -> None:
    scope = settings.recommendation_parallel_job_ids
    if scope != "*" and str(job_id) not in scope.split(","):
        raise BusinessError(
            ErrorCode.VERSION_CONFLICT,
            "该岗位已暂停新版推荐，请联系管理员确认启用范围。",
        )


def require_permission(actor: str, configured: str) -> None:
    if not permitted(actor, configured):
        raise BusinessError(ErrorCode.FORBIDDEN)
