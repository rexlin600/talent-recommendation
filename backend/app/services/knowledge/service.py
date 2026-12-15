"""知识库对外服务，统一管理访问连接、审核事务和结果校验。"""

from dataclasses import dataclass

from sqlalchemy import Engine

from app.core.config import Settings
from app.dao.knowledge import directory
from app.dao.knowledge.mapping_review import mapping_groups, mapping_occurrences
from app.dao.knowledge.regions import region_options
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.schemas.common.response import Page
from app.schemas.knowledge.directory import (
    ChangedTerm,
    CreatedTerm,
    DirectoryDetail,
    DirectoryResult,
    DirectorySources,
    GovernanceOverview,
    PairReceipt,
    PendingPairs,
)
from app.schemas.knowledge.management import (
    ChangeTerm,
    CreateEntry,
    DirectoryQuery,
    PairQuery,
    ResolvePair,
    SourcesQuery,
)
from app.schemas.knowledge.mapping import (
    CatalogName,
    MappingDecision,
    MappingGroups,
    MappingOccurrence,
    MappingQuery,
    MappingReceipt,
    StandardTerm,
    TermSearch,
)
from app.schemas.knowledge.region import RegionOption
from app.schemas.knowledge.skill_candidates import (
    SkillCandidate,
    SkillCandidateQuery,
    SkillDecision,
    SkillDecisionReceipt,
)
from app.services.knowledge import catalog_review, management, monitor
from app.services.knowledge.mapping_catalog import (
    catalog_transaction,
    populate_mapping_suggestions,
    search_terms,
)
from app.services.knowledge.mapping_review import MappingReviewService
from app.services.knowledge.skill_review import decide_skill, skill_candidates
from app.services.resume.archive import ArchiveService


@dataclass(frozen=True, slots=True)
class KnowledgeService:
    """同一请求使用同一个档案操作人，连接按业务操作获取和释放。"""

    engine: Engine
    settings: Settings
    archive: ArchiveService

    def overview(self) -> GovernanceOverview:
        with self.engine.connect() as connection:
            return GovernanceOverview.model_validate(
                monitor.overview(connection, self.settings)
            )

    def list_directory(self, params: DirectoryQuery) -> DirectoryResult:
        with self.engine.connect() as connection:
            return DirectoryResult.model_validate(
                directory.directory(
                    connection,
                    params,
                    monitor.current_sources(connection, params.catalog),
                )
            )

    def entry(self, catalog: CatalogName, reference: str) -> DirectoryDetail:
        with self.engine.connect() as connection:
            return DirectoryDetail.model_validate(
                directory.detail(
                    connection,
                    catalog,
                    reference,
                    monitor.current_sources(connection, catalog),
                )
            )

    def sources(self, params: SourcesQuery) -> DirectorySources:
        if params.reference and not params.catalog:
            raise BusinessError(ErrorCode.INVALID_REQUEST, "请同时指定词库")
        with self.engine.connect() as connection:
            return DirectorySources.model_validate(
                directory.sources(
                    connection,
                    params,
                    monitor.current_sources(connection, params.catalog),
                )
            )

    # 目录维护与词对审核各自持有词库锁和幂等事务，外层只负责连接生命周期。
    def change_entry(self, body: ChangeTerm) -> ChangedTerm:
        with self.engine.connect() as connection:
            return ChangedTerm.model_validate(
                management.change(connection, body, self.archive.actor)
            )

    def create_entry(self, body: CreateEntry) -> CreatedTerm:
        with self.engine.connect() as connection:
            return CreatedTerm.model_validate(
                management.create(connection, body, self.archive.actor)
            )

    def pending_pairs(self, params: PairQuery) -> PendingPairs:
        with self.engine.connect() as connection:
            return PendingPairs.model_validate(
                catalog_review.pending(connection, params)
            )

    def resolve_pair(self, body: ResolvePair) -> PairReceipt:
        return PairReceipt.model_validate(
            catalog_review.decide_pair(self.engine, body, self.archive.actor)
        )

    def groups(self, params: MappingQuery) -> MappingGroups:
        return mapping_groups(self.engine, params)

    def occurrences(self, params: MappingQuery) -> Page[MappingOccurrence]:
        # 原词与建议必须在同一个读事务中取得，避免混入并发审核后的词条。
        with self.engine.connect() as connection:
            page = mapping_occurrences(connection, params)
            populate_mapping_suggestions(connection, page.items)
            return page

    def terms(self, params: TermSearch) -> Page[StandardTerm]:
        with self.engine.connect() as connection:
            return search_terms(
                connection,
                params.catalog,
                params.q,
                params,
                education_level=params.education_level,
            )

    def decide_mapping(self, body: MappingDecision) -> MappingReceipt:
        return MappingReceipt.model_validate(
            MappingReviewService(self.archive).decide(body)
        )

    def regions(self) -> list[RegionOption]:
        with self.engine.connect() as connection:
            return region_options(connection)

    def skills(self, query: SkillCandidateQuery) -> Page[SkillCandidate]:
        with self.engine.connect() as connection:
            return skill_candidates(connection, query)

    def review_skill(self, code: str, body: SkillDecision) -> SkillDecisionReceipt:
        with (
            self.engine.connect() as connection,
            catalog_transaction(connection, "skill"),
        ):
            return decide_skill(connection, code, body, self.archive.actor)
