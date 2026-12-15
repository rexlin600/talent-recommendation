"""Offline SQL oracle for legacy fixtures and migration comparisons only.

These tests assert database row locks, old window rows and the original coverage
baseline. Production API dependencies contain no switch to this implementation.
"""

from fastapi import Request

from app.apps.web.api.recommendation.dependencies import workspace
from app.apps.web.main import create_app
from app.dao.job.published import (
    get_recommendation_project,
    list_job_options,
    list_recommendation_history,
    list_recommendation_projects,
)
from app.schemas.recommendation.workspace import RecommendationProjectDetail
from app.services.recommendation import feedback, windows
from app.services.recommendation.rules import (
    recommendation_criteria,
    summarize_criteria,
)


class SQLReference:
    def __init__(self, request: Request):
        self.service = request.app.state.resume_service

    def projects(self, params):
        with self.service.engine.connect() as c:
            return list_recommendation_projects(
                c, params.search, params.offset, params.page_size
            )

    def project(self, job_id):
        with self.service.engine.connect() as c:
            project, reqs = get_recommendation_project(c, job_id)
        criteria = None
        if reqs is not None:
            criteria = summarize_criteria(
                recommendation_criteria(reqs),
                project.pop("occupational_target", None),
                requirements=reqs,
            )
        return RecommendationProjectDetail(**project, criteria=criteria)

    def jobs(self, search):
        with self.service.engine.connect() as c:
            return list_job_options(c, search)

    def history(self, params):
        with self.service.engine.connect() as c:
            return list_recommendation_history(
                c,
                params.search,
                int(params.job_id) if params.job_id else None,
                params.offset,
                params.page_size,
            )

    def live_page(self, job_id, page):
        s = self.service
        return windows.live_recommendations(
            s.engine, s.settings, job_id, page, s.settings.resume_actor
        )

    def open_window(self, job_id, size):
        s = self.service
        return windows.open_window(
            s.engine, s.settings, job_id, size, s.settings.resume_actor
        )

    def read_window(self, window_id, *, historical=False, refill=False):
        s = self.service
        return windows.read_window(
            s.engine,
            window_id,
            settings=s.settings,
            actor=s.settings.resume_actor if refill else None,
            historical=historical,
        )

    def feedback(self, window_id, talent_id, body):
        s = self.service
        return feedback.record_feedback(
            s.engine, window_id, talent_id, body, s.settings.resume_actor
        )


def reference_app(*args, **kwargs):
    app = create_app(*args, **kwargs)
    from tests.recommendation_legacy_routes import router

    app.include_router(router, prefix="/v1")
    app.dependency_overrides[workspace] = SQLReference
    return app
