"""A live selection never reads a historical recommendation window."""

from typing import Literal

from pydantic import Field, model_validator

from app.common.constants.pagination_constants import MAX_PAGE_SIZE
from app.schemas.common.identifiers import RecordId
from app.schemas.common.model import ApiModel
from app.schemas.common.request import PageRequest
from app.schemas.job.scoring import RequestKey
from app.schemas.recommendation.parallel import DecisionScoreItem, RunId, RunProgress
from app.schemas.recommendation.workspace import (
    LiveRecommendationPage,
    RecommendationProject,
)


class ReviewCandidatesRequest(PageRequest):
    """分页读取同一窗口中关键工作尚未得到证实的人才。"""

    run_id: RunId = Field(alias="runId", description="已经展示的实时批次")


class ReviewCandidate(ApiModel):
    """已参加计分的人才，可能在正式窗口或候补列表。此处仅供核对职责依据。"""

    talent_id: RecordId = Field(description="有权查阅的人才编号")
    display_name: str | None = Field(None, description="人才显示名称")
    status: Literal["review", "incomplete"] = Field(description="待核实或材料缺件")
    reason: str = Field(description="仍待核实或材料不完整的原因")
    items: list[DecisionScoreItem] = Field(
        description="待核职责及来源，未分组时包含普通职责"
    )


class _CandidatePageRequest(PageRequest):
    page_size: int = Field(
        default=10,
        alias="pageSize",
        ge=1,
        le=MAX_PAGE_SIZE,
        description="每页推荐人数，默认 10 人",
    )


class RecommendationSelectionRequest(_CandidatePageRequest):
    """选定岗位并读取实时推荐的分页请求。"""

    mode: Literal["auto", "recompute", "poll"] | None = Field(
        None, description="正常选岗、显式刷新或只查计算进度，缺省兼容旧窗口"
    )
    run_id: RunId | None = Field(
        None, alias="runId", description="仅轮询时指定的计算批次"
    )
    request_id: RequestKey | None = Field(
        None, alias="requestId", description="显式刷新动作的幂等请求编号"
    )
    expected_policy_version: int | None = Field(
        None, ge=0, alias="expectedPolicyVersion", description="预期读取的评分策略版本"
    )
    expected_portrait_token: str | None = Field(
        default=None,
        alias="expectedPortraitToken",
        pattern=r"^[0-9a-f]{32}$",
        description="刷新时指定已保存的画像版本。推荐索引尚未同步时不生成旧版推荐。",
    )

    @model_validator(mode="after")
    def check_run(self):
        if (
            bool(self.run_id) != (self.mode == "poll")
            or self.mode == "recompute"
            and not self.request_id
        ):
            raise ValueError("轮询需要批次编号，刷新需要独立请求编号。")
        return self


class RecommendationPageRequest(_CandidatePageRequest):
    """在同一计算批次中取页。"""

    run_id: RunId | None = Field(
        None,
        alias="runId",
        description="新推荐必须带已发布的批次号，仅历史实时取页可缺省",
    )


class RecommendationSelection(ApiModel):
    """同一岗位版本下的项目资料和实时推荐页。"""

    calculation: RunProgress | None = Field(
        None, description="当前计算进度，可与正在展示的上次成功批次不同"
    )
    policy_version: int | None = Field(None, description="已发布的评分版本")
    pending_reason: str | None = Field(
        None, description="尚不能推荐的职责缺口或策略原因"
    )
    policy_state: Literal["active", "pending", "migration"] | None = Field(
        None, description="策略可用、等待确认分值或历史条件迁移"
    )
    can_review_facts: bool = Field(False, description="是否拥有独立的个人事实审核权限")
    project: RecommendationProject = Field(description="与推荐页基于同一版本的招聘项目")
    page: LiveRecommendationPage | None = Field(
        description="实时推荐页，画像尚未就绪时可为空"
    )
    portrait_token: str | None = Field(
        default=None, description="条件发布时的岗位画像版本令牌"
    )
    sync_pending: bool = Field(
        default=False, description="最新岗位版本是否仍待同步至检索侧"
    )


class AcknowledgeRecommendations(ApiModel):
    """仅在成功展示推荐页之后确认实际显示的版本。"""

    run_id: RunId = Field(description="已经成功展示的批次")
    content_rev: int = Field(ge=0, description="用户看到的推荐内容版本")


class ReadReceipt(ApiModel):
    """本次已读确认结果。"""

    acknowledged: bool = Field(description="当前内容是否已确认查看")


class RefreshRecruitingJobs(ApiModel):
    """按调用时的在招范围异步刷新，允许仅重试上一批失败的岗位。"""

    request_id: RequestKey = Field(description="本次批量操作的幂等编号")
    retry_batch: RunId | None = Field(None, description="仅重试该批次的失败岗位")


class RecommendationBatch(ApiModel):
    """同一范围内的后台刷新进度。"""

    batch_id: RunId = Field(description="后台批次编号")
    running: bool = Field(description="是否仍有待执行或在途的岗位")
    total: int = Field(ge=0, description="本批固定的在招岗位数")
    completed: int = Field(ge=0, description="生成新内容的岗位数")
    unchanged: int = Field(ge=0, description="核实后内容没有变化的岗位数")
    skipped: int = Field(ge=0, description="停招、权限变化或已有同目标任务的岗位数")
    pending: int = Field(ge=0, description="画像、条件或分值待确认的岗位数")
    partial: int = Field(ge=0, description="部分完成的岗位数")
    failed: int = Field(ge=0, description="本次失败可重试的岗位数")
