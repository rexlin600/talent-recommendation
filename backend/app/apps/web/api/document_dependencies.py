"""Bind each document purpose to its service strategy at the HTTP boundary."""

from collections.abc import Callable

from fastapi import Request

from app.apps.web.api.dependencies import get_job_service, get_resume_service
from app.apps.web.api.parameters import DocumentPurpose
from app.services.documents.contracts import DocumentStrategy
from app.services.documents.job import JobDocumentStrategy
from app.services.documents.resume import ResumeDocumentStrategy

_STRATEGIES: dict[DocumentPurpose, Callable[[Request], DocumentStrategy]] = {
    "resume": lambda request: ResumeDocumentStrategy(
        lambda: get_resume_service(request)
    ),
    "job": lambda request: JobDocumentStrategy(lambda: get_job_service(request)),
}


def document_strategy(request: Request, purpose: DocumentPurpose) -> DocumentStrategy:
    return _STRATEGIES[purpose](request)
