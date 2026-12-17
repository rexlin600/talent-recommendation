"""知识库对外服务，统一管理访问连接、审核事务和结果校验。"""

from dataclasses import dataclass

from sqlalchemy import Engine

from app.common.util.language_kind import canonical_language_kind
from app.core.config import Settings
from app.dao.knowledge import directory
from app.dao.knowledge.mapping_review import mapping_groups, mapping_occurrences
from app.dao.knowledge.regions import region_options
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.models.knowledge.catalog import HIERARCHIES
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
    TermHistory,
)
from app.schemas.knowledge.management import (
    CandidateBatchDecision,
    CandidateBatchPreview,
    CandidateBatchPreviewResult,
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
    BatchSkillDecision,
    BatchSkillDecisionReceipt,
    SkillBatchConflict,
    SkillCandidate,
    SkillCandidateQuery,
    SkillDecision,
    SkillDecisionReceipt,
)
from app.services.knowledge import (
    candidate_batches,
    catalog_review,
    management,
    monitor,
)
from app.services.knowledge.mapping_catalog import (
    catalog_transaction,
    populate_mapping_suggestions,
    search_terms,
)
from app.services.knowledge.mapping_review import MappingReviewService
from app.services.knowledge.skill_review import decide_skill, skill_candidates
from app.services.resume.archive import ArchiveService


def _validated_directory(params: DirectoryQuery) -> DirectoryQuery:
    if params.reference and not params.catalog:
        raise BusinessError(ErrorCode.INVALID_REQUEST, "请先选择精确定位的知识库")
    if params.evidence and (not params.catalog or params.state != "3"):
        raise BusinessError(ErrorCode.INVALID_REQUEST, "按原文筛选时请选择知识库和待确认状态")
    if params.source and params.catalog not in {"position", "industry"}:
        raise BusinessError(ErrorCode.INVALID_REQUEST, "按渠道来源筛选时请选择职位库或行业库")
    if params.skill_kind and params.catalog != "skill":
        raise BusinessError(
            ErrorCode.INVALID_REQUEST, "按技能类别筛选时请选择技能库"
        )
    if (params.language_scope or params.language_usage or params.language_tag) and params.catalog != "language":
        raise BusinessError(ErrorCode.INVALID_REQUEST, "请先选择语言库")
    if params.language_kind:
        kind = canonical_language_kind(params.language_kind)
        if params.catalog != "language" or kind is None:
            raise BusinessError(ErrorCode.INVALID_REQUEST, "请选择语言库中的有效语种")
        params = params.model_copy(update={"language_kind": kind})
    if params.parent_code and params.catalog not in HIERARCHIES:
        raise BusinessError(ErrorCode.INVALID_REQUEST, "请选择支持上下级关系的词库")
    return params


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
        params = _validated_directory(params)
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

    def term_history(self, catalog: CatalogName, reference: str) -> list[TermHistory]:
        with self.engine.connect() as connection:
            return [
                TermHistory.model_validate(event)
                for event in directory.term_history(connection, catalog, reference)
            ]

    def sources(self, params: SourcesQuery) -> DirectorySources:
        if params.candidate_reference and (params.catalog != "skill" or params.grouped or params.term_summary):
            raise BusinessError(ErrorCode.INVALID_REQUEST, "技能候选来源须逐条查看")
        if params.term_summary and (
            params.grouped or params.status not in {"pending", "mapped", "ignored"}
        ):
            raise BusinessError(
                ErrorCode.INVALID_REQUEST,
                "词条汇总仅支持待自动处理、已归一或已忽略记录",
            )
        if params.group_members and (
            not params.catalog
            or not params.sense
            or params.grouped
            or params.term_summary
        ):
            raise BusinessError(
                ErrorCode.INVALID_REQUEST, "查询整组来源须指定目录与词义"
            )
        if params.reference and not params.catalog:
            raise BusinessError(ErrorCode.INVALID_REQUEST, "请同时指定词库")
        with self.engine.connect() as connection:
            return DirectorySources.model_validate(
                directory.sources(
                    connection,
                    params,
                    monitor.current_sources(
                        connection, params.catalog, catalogs=params.catalogs
                    ),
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
                skill_kind=params.skill_kind,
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

    def review_skill_batch(self, body: BatchSkillDecision) -> BatchSkillDecisionReceipt:
        applied = 0
        conflicts = []
        decision = SkillDecision(action=body.action)
        with (
            self.engine.connect() as connection,
            catalog_transaction(connection, "skill"),
        ):
            for code in dict.fromkeys(body.codes):
                try:
                    with connection.begin_nested():
                        decide_skill(connection, code, decision, self.archive.actor)
                except BusinessError as exc:
                    conflicts.append(SkillBatchConflict(code=code, reason=str(exc)))
                else:
                    applied += 1
        return BatchSkillDecisionReceipt(applied=applied, skipped=len(conflicts), conflicts=conflicts)

    def preview_candidate_batch(self, body: CandidateBatchPreview) -> CandidateBatchPreviewResult:
        with self.engine.begin() as connection:
            return candidate_batches.preview(
                connection, _validated_directory(body.directory_query()), body.action, self.archive.actor
            )

    def review_candidate_batch(self, body: CandidateBatchDecision) -> BatchSkillDecisionReceipt:
        with self.engine.connect() as connection, catalog_transaction(connection, body.catalog):
            return candidate_batches.decide(connection, body, self.archive.actor)
