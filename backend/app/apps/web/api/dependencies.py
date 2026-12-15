"""Web 层统一注入有类型的领域服务，路由无需访问应用状态或数据库连接。"""

from typing import Annotated

from fastapi import Depends, Request

from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.services.job.service import JobService
from app.services.knowledge.service import KnowledgeService
from app.services.resume.service import ResumeService
from app.services.talent.service import TalentService


def get_resume_service(request: Request) -> ResumeService:
    service = getattr(request.app.state, "resume_service", None)
    if service is None:
        raise BusinessError(ErrorCode.DEPENDENCY_UNAVAILABLE)
    return service


ResumeServiceDependency = Annotated[ResumeService, Depends(get_resume_service)]


def get_job_service(request: Request) -> JobService:
    service = getattr(request.app.state, "job_service", None)
    if service is None:
        raise BusinessError(ErrorCode.DEPENDENCY_UNAVAILABLE)
    return service


JobServiceDependency = Annotated[JobService, Depends(get_job_service)]


def get_talent_service(resumes: ResumeServiceDependency) -> TalentService:
    return TalentService(resumes.engine, resumes.settings.resume_actor, resumes)


def get_knowledge_service(resumes: ResumeServiceDependency) -> KnowledgeService:
    return KnowledgeService(resumes.engine, resumes.settings, resumes.archive)


TalentServiceDependency = Annotated[TalentService, Depends(get_talent_service)]
KnowledgeServiceDependency = Annotated[KnowledgeService, Depends(get_knowledge_service)]
