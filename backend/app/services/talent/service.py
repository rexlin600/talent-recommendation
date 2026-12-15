"""人才工作台的应用服务，维护主简历、画像和补充事实的业务边界。"""

from dataclasses import dataclass

from sqlalchemy import Engine

from app.common.enums.talent_enums import ProfileState
from app.dao.job.published import list_job_options
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.schemas.recommendation.fit import JobComparison, JobOption, Target
from app.schemas.resume.response import ResumeDetail
from app.schemas.talent.directory import (
    TalentDetail,
    TalentDirectorySearch,
    TalentList,
    UpdateTalentDirectory,
    UpdateTalentPrimaryResume,
)
from app.schemas.talent.profile import RebuildPortrait, TalentPortrait
from app.schemas.talent.profile_supplement import (
    SupplementCandidate,
    SupplementDecision,
)
from app.services.recommendation.job_comparison import compare_job
from app.services.resume.service import ResumeService
from app.services.talent.directory import (
    get_talent,
    list_talents,
    update_talent_directory,
)
from app.services.talent.profile.service import (
    get_profile,
    read_current_profile,
    rebuild_profile,
)
from app.services.talent.profile.supplements import decide_supplement, list_supplements


@dataclass(frozen=True, slots=True)
class TalentService:
    """人才业务入口，主简历沿用档案域的并发校验和归属事务。"""

    engine: Engine
    actor: str
    resumes: ResumeService

    def search(self, params: TalentDirectorySearch) -> TalentList:
        return list_talents(self.engine, params)

    def detail(self, talent_id: int) -> TalentDetail:
        return get_talent(self.engine, talent_id)

    def update_directory(
        self, talent_id: int, body: UpdateTalentDirectory
    ) -> TalentDetail:
        return update_talent_directory(self.engine, talent_id, body, self.actor)

    def revise_primary(
        self, talent_id: int, resume_id: str, body: UpdateTalentPrimaryResume
    ) -> ResumeDetail:
        return self.resumes.save_profile(
            resume_id, body, expected_talent=(talent_id, body.expected_talent_version)
        )

    def profile(self, talent_id: int) -> TalentPortrait:
        return get_profile(self.engine, talent_id)

    def rebuild(self, talent_id: int, body: RebuildPortrait) -> TalentPortrait:
        return rebuild_profile(self.engine, talent_id, body, self.actor)

    def job_options(self, talent_id: int, search: str) -> list[JobOption]:
        with self.engine.connect() as connection:
            if (
                read_current_profile(connection, talent_id).state
                != ProfileState.AVAILABLE
            ):
                raise BusinessError(
                    ErrorCode.VERSION_CONFLICT, "当前没有可用于岗位对照的已发布画像"
                )
            return [
                JobOption.model_validate(row)
                for row in list_job_options(connection, search.strip())
            ]

    def compare(self, talent_id: int, body: Target) -> JobComparison:
        return compare_job(self.engine, talent_id, body)

    def supplements(self, talent_id: int) -> list[SupplementCandidate]:
        with self.engine.connect() as connection:
            return list_supplements(connection, talent_id)

    def review_supplement(
        self, talent_id: int, body: SupplementDecision
    ) -> SupplementCandidate:
        with self.engine.begin() as connection:
            return decide_supplement(connection, talent_id, body, self.actor)
