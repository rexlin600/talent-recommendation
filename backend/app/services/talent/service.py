"""人才工作台的应用服务，维护主简历、画像和补充事实的业务边界。"""

from dataclasses import dataclass

from sqlalchemy import Engine

from app.core.search.events import search_transaction
from app.schemas.common.response import Page
from app.schemas.resume.response import TalentOption
from app.schemas.talent.directory import (
    TalentDetail,
    TalentList,
    TalentPageRequest,
    TalentSource,
    UpdateTalentDirectory,
    UpdateTalentPrimaryResume,
)
from app.schemas.talent.profile import (
    RebuildPortrait,
    TalentEvidenceView,
    TalentPortrait,
)
from app.schemas.talent.profile_supplement import (
    SupplementCandidate,
    SupplementDecision,
)
from app.services.resume.service import ResumeService
from app.services.talent.directory import (
    get_talent,
    get_talent_resumes,
    list_simple_talents,
    list_talents,
    update_talent_directory,
)
from app.services.talent.profile.service import (
    get_profile,
    get_profile_evidence,
    rebuild_profile,
)
from app.services.talent.profile.supplements import decide_supplement, list_supplements


@dataclass(frozen=True, slots=True)
class TalentService:
    """人才业务入口，主简历沿用档案域的并发校验和归属事务。"""

    engine: Engine
    actor: str
    resumes: ResumeService

    def search(self, params: TalentPageRequest) -> TalentList | Page[TalentOption]:
        if params.view == "simple":
            return list_simple_talents(self.engine, params)
        return list_talents(self.engine, params, linkable_only=params.linkable_only)

    def detail(self, talent_id: int) -> TalentDetail:
        return get_talent(self.engine, talent_id)

    def linked_resumes(self, talent_id: int) -> list[TalentSource]:
        return get_talent_resumes(self.engine, talent_id)

    def source_evidence(self, talent_id: int) -> TalentEvidenceView:
        return get_profile_evidence(self.engine, talent_id)

    def update_archive(
        self, talent_id: int, body: UpdateTalentDirectory | UpdateTalentPrimaryResume
    ) -> TalentDetail:
        if isinstance(body, UpdateTalentPrimaryResume):
            self.resumes.save_profile(
                body.resume_id,
                body,
                expected_talent=(talent_id, body.expected_talent_version),
            )
            return self.detail(talent_id)
        return update_talent_directory(self.engine, talent_id, body, self.actor)

    def profile(self, talent_id: int) -> TalentPortrait:
        return get_profile(self.engine, talent_id)

    def rebuild(self, talent_id: int, body: RebuildPortrait) -> TalentPortrait:
        return rebuild_profile(self.engine, talent_id, body, self.actor)

    def supplements(
        self, talent_id: int, resume_id: int | None = None
    ) -> list[SupplementCandidate]:
        with self.engine.connect() as connection:
            return list_supplements(connection, talent_id, resume_id)

    def review_supplement(
        self, talent_id: int, body: SupplementDecision
    ) -> SupplementCandidate:
        with search_transaction(self.engine) as connection:
            return decide_supplement(connection, talent_id, body, self.actor)
