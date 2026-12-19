"""实时推荐工作台，聚合已发布岗位、推荐结果和历史窗口。"""

import logging
from time import perf_counter
from typing import Any

from app.core.config import Settings
from app.core.database.engine import database_engine
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.schemas.common.request import PageRequest
from app.schemas.recommendation.selection import (
    RecommendationSelection,
    RecommendationSelectionRequest,
)
from app.schemas.recommendation.workspace import (
    JobIndexRefreshResult,
    LiveRecommendationPage,
    RecommendationFeedback,
    RecommendationFeedbackInput,
    RecommendationProject,
    RecommendationProjectSearch,
)
from app.services.recommendation import (
    es_jobs,
    es_live,
    es_windows,
    latency,
    milvus_live,
)
from app.services.recommendation.es_store import RecommendationStore

_LOG = logging.getLogger(__name__)


def sync_workspace_jobs(settings: Settings) -> JobIndexRefreshResult:
    """Reconcile the existing job projection without bootstrapping or rebuilding indices."""
    from app.services.search.es_sync import PublicationBusy, sync

    if not settings.elasticsearch_url:
        raise BusinessError(ErrorCode.DEPENDENCY_UNAVAILABLE, "岗位搜索索引未配置。")
    try:
        status = sync(
            database_engine(settings), settings, domain="job", allow_bootstrap=False
        )
    except PublicationBusy:
        raise BusinessError(
            ErrorCode.VERSION_CONFLICT, "岗位正在同步，请稍后重试。"
        ) from None
    except Exception as exc:  # noqa: BLE001 - avoid returning search documents or settings
        _LOG.warning("Manual job reconciliation failed (%s)", type(exc).__name__)
        raise BusinessError(
            ErrorCode.DEPENDENCY_UNAVAILABLE, "岗位同步失败，请检查索引或稍后重试。"
        ) from None
    return JobIndexRefreshResult(
        updated=status["es_jobs"],
        removed=status["es_withdrawn"],
        deferred=status["es_deferred"],
    )


class RecommendationWorkspace:
    """基于同一检索存储读取当前项目，协调推荐和反馈。"""

    def __init__(self, store: RecommendationStore) -> None:
        self.store = store

    def refresh_recruiting(self, body):
        from app.services.recommendation.lifecycle import refresh_all

        return refresh_all(self.store, body)

    def refresh_status(self, batch_id):
        from app.services.recommendation.lifecycle import batch_status

        return batch_status(self.store, batch_id)

    def acknowledge(self, job_id, body):
        from app.services.recommendation.receipts import acknowledge

        return acknowledge(self.store, job_id, body)

    def desk_projects(
        self, params: RecommendationProjectSearch
    ) -> tuple[list[dict[str, Any]], int]:
        # Only compact count snapshots are read here; never open a recommendation window.
        if params.page_no == 1 and not params.search:
            milvus_live.preconnect(self.store.settings)
        return es_jobs.list_projects(self.store, params, with_counts=True)

    def select_project(
        self, job_id: int, page: RecommendationSelectionRequest
    ) -> RecommendationSelection:
        # One authorized document supplies both the rail and the live criteria.
        # save_window still checks for intervening updates before display.
        started = perf_counter()
        doc = es_jobs.require_job(self.store, job_id, ready=False)
        job_read_ms = latency.elapsed(started)
        latency.event("job_read", duration=job_read_ms)
        project = RecommendationProject.model_validate(doc["project"])
        if project.id != str(job_id) or project.ready != doc["ready"]:
            raise BusinessError(
                ErrorCode.VERSION_CONFLICT, "岗位资料已变更，请刷新后重试。"
            )
        # Calibration commits before the asynchronous search projection. A
        # version check must precede scoring and opening an immutable receipt.
        if getattr(self.store, "fact_engine", None) or getattr(page, "mode", None) in {
            "auto",
            "recompute",
            "poll",
        }:
            from app.services.recommendation.parallel_pages import select

            return select(self.store, doc, project, page)
        token = doc.get("portrait_token")
        if page.expected_portrait_token and page.expected_portrait_token != token:
            return RecommendationSelection(
                project=project, page=None, portrait_token=token, sync_pending=True
            )
        live = (
            es_live.live_page(self.store, job_id, page, job_doc=doc)
            if doc["ready"]
            else None
        )
        if live is not None and live.funnel is not None:
            # /select reads the job before entering live_page. Include that
            # round trip exactly once, just as the standalone /live path does.
            phases = live.funnel.phase_ms
            phases["job"] = round(phases.get("job", 0) + job_read_ms, 3)
            live.funnel.elapsed_ms = round((perf_counter() - started) * 1000)
        return RecommendationSelection(project=project, page=live, portrait_token=token)

    def review_candidates(self, job_id, request):
        from app.services.recommendation.parallel_pages import review_candidates

        return review_candidates(self.store, job_id, request)

    def live_page(self, job_id: int, page: PageRequest) -> LiveRecommendationPage:
        if getattr(self.store, "fact_engine", None) or getattr(page, "run_id", None):
            from app.services.recommendation.parallel_pages import live

            return live(self.store, job_id, page)
        return es_live.live_page(self.store, job_id, page)

    def feedback(
        self, window_id: int, talent_id: int, body: RecommendationFeedbackInput
    ) -> RecommendationFeedback:
        return es_windows.record_feedback(
            self.store, window_id, talent_id, body, self.store.settings.resume_actor
        )
