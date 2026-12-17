"""A live selection never reads a historical recommendation window."""

from typing import Literal

from pydantic import Field, model_validator

from app.schemas.common.model import ApiModel
from app.schemas.common.request import PageRequest
from app.schemas.job.scoring import RequestKey
from app.schemas.recommendation.parallel import RunId, RunProgress
from app.schemas.recommendation.workspace import (
    LiveRecommendationPage,
    RecommendationProject,
)


class RecommendationSelectionRequest(PageRequest):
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


class RecommendationPageRequest(PageRequest):
    """在同一计算批次中取页。"""

    run_id: RunId | None = Field(
        None, alias="runId", description="读取指定的完整计算批次，缺省兼容历史实时取页"
    )


class RecommendationSelection(ApiModel):
    """同一岗位版本下的项目资料和实时推荐页。"""

    calculation: RunProgress | None = Field(
        None, description="当前计算进度，可与正在展示的上次成功批次不同"
    )
    policy_version: int | None = Field(None, description="已发布的评分版本")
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
