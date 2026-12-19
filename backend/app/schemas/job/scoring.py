"""Public contract for per-portrait scoring, controlled queries and migration."""

from datetime import date
from decimal import Decimal
from typing import Annotated, Literal

from pydantic import Field, StringConstraints, model_validator

from app.schemas.common.identifiers import RecordId
from app.schemas.common.model import ApiModel

Points = Annotated[int, Field(strict=True, ge=0, le=100)]
Term = Annotated[
    str, StringConstraints(strip_whitespace=True, min_length=1, max_length=64)
]
Section = Literal[
    "work", "project", "education", "credential", "intent", "skill", "summary"
]
RequestKey = Annotated[str, StringConstraints(pattern=r"^[a-zA-Z0-9_-]{8,80}$")]
Limit = Annotated[Decimal, Field(max_digits=10, decimal_places=2, ge=0)]


class ConditionRuleSpec(ApiModel):
    """单条岗位条件的检索范围与核实要求，字段名和检索语句由服务端生成。"""

    version: Literal[1] = Field(1, description="规则说明格式版本")
    purpose: Literal["score", "review", "recall"] = Field(
        "score", description="计分、仅核实提示或仅正向检索"
    )
    allow_recall: bool = Field(True, description="是否允许在岗位依据之外发起补充查询")
    sections: list[Section] = Field(
        default_factory=list, max_length=7, description="允许查找证据的原文章节"
    )
    phrases: list[Term] = Field(
        default_factory=list, max_length=12, description="直接查已采纳材料的词组或别称"
    )
    experience_query: str | None = Field(
        None,
        min_length=4,
        max_length=192,
        description="仅用于可独立描述工作动作及对象的经历语义句",
    )
    evidence_requirement: str | None = Field(
        None, min_length=2, max_length=256, description="判定成立须提供的本人证据"
    )
    same_record: bool = Field(False, description="复合条件必须在同一条来源记录成立")
    fact_code: str | None = Field(
        None, pattern=r"^[A-Z][A-Z0-9_.]{1,47}$", description="可选的已发布标准事实编码"
    )
    part: str | None = Field(
        None, pattern=r"^[a-z][a-z0-9_]{0,47}$", description="标准事实内可比较的属性"
    )
    operator: Literal["evidence", "in", "range", "on_or_after"] = Field(
        "evidence", description="按证据、枚举、数值区间或日期判定"
    )
    values: list[Term] = Field(
        default_factory=list,
        max_length=128,
        description="可接受的编码或目录成员，任一匹配即可",
    )
    minimum: Limit | None = Field(None, description="包含的数值下限")
    maximum: Limit | None = Field(None, description="包含的数值上限")
    unit: str | None = Field(
        None, pattern=r"^[a-zA-Z0-9_/]{1,16}$", description="数值比较使用的标准单位"
    )
    on_or_after: date | None = Field(None, description="允许的最早日期")

    @model_validator(mode="after")
    def validate_spec(self):
        from app.common.fact_definitions import definition
        from app.services.job.portrait.declarations import is_private_condition_text

        texts = [
            *self.phrases,
            *self.values,
            self.experience_query or "",
            self.evidence_requirement or "",
        ]
        if any(is_private_condition_text(t) for t in texts):
            raise ValueError("请移除个人联系方式和不适用的声明。")
        if self.purpose == "recall" and not self.allow_recall:
            raise ValueError("仅检索的条件必须允许召回。")
        if self.experience_query and (
            not self.sections or set(self.sections) - {"work", "project"}
        ):
            raise ValueError("经历语义句仅支持任职或项目章节。")
        numeric = self.minimum is not None or self.maximum is not None
        if (
            self.minimum is not None
            and self.maximum is not None
            and self.minimum > self.maximum
        ):
            raise ValueError("范围下限不能高于上限。")
        if (
            bool(self.values) != (self.operator == "in")
            or numeric != (self.operator == "range")
            or bool(self.unit) != numeric
            or bool(self.on_or_after) != (self.operator == "on_or_after")
        ):
            raise ValueError("取值、单位和比较方式不一致。")
        if self.operator != "evidence" or self.fact_code or self.part:
            rule = definition(self.fact_code, self.part)
            if (
                not rule
                or self.operator != rule.operator
                or rule.unit != self.unit
                or self.sections
                and set(self.sections) - set(rule.sections)
                or self.experience_query
                and not rule.semantic
            ):
                raise ValueError("请选择已发布的事实属性、允许的来源与单位。")
        if self.part in {"school_id", "certificate_id"} and any(
            not v.isascii() or not v.isdigit() or not 0 < int(v) < 2**63
            for v in self.values
        ):
            raise ValueError("院校和证书请使用有效目录编号。")
        if self.part == "accepted" and set(self.values) - {"true", "false"}:
            raise ValueError("出差意愿取值须为 true 或 false。")
        if self.part in {"max_days", "direct_stores"} and any(
            x is not None
            and (x != x.to_integral_value() or self.part == "max_days" and x > 31)
            for x in (self.minimum, self.maximum)
        ):
            raise ValueError("门店数和天数须使用整数，每月最多 31 天。")
        return self


CoreId = Annotated[str, StringConstraints(pattern=r"^core-[a-f0-9]{24}$")]
ScoreId = RecordId | CoreId


class DutyAction(ApiModel):
    """同一动作下允许的动词和业务对象。别称须经岗位负责人确认。"""

    action: Term = Field(description="实际做过的工作")
    aliases: list[Term] = Field(
        default_factory=list, max_length=8, description="允许直接举证的动作别称"
    )
    objects: list[Term] = Field(
        default_factory=list, max_length=8, description="同一行为中的可替代业务对象"
    )
    result: Term | None = Field(None, description="明确要求的完成结果，默认不推断")


class DutyCheck(ApiModel):
    """核心职责的判据，只接受受控的正向词和来源范围。"""

    key_group: int = Field(
        0,
        strict=True,
        ge=0,
        le=100,
        description="0 为普通职责，正数为重点组号，组内任一项有依据即标记该组。仅用于找人和解释，不拦截推荐",
    )
    responsibility: Literal["participant", "owner", "independent"] = Field(
        "owner", description="最低责任程度"
    )
    actions: list[DutyAction] = Field(
        min_length=1, max_length=12, description="可核实的动作和对象"
    )
    operator: Literal["all", "any"] = Field("all", description="动作全部满足或任选")
    scope: Literal["event", "record"] = Field(
        "event", description="同一事件或经允许在同一任职或项目内组合"
    )
    sections: list[Literal["work", "project"]] = Field(
        default=["work", "project"],
        min_length=1,
        max_length=2,
        description="可举证的经历章节",
    )
    exclusions: list[Term] = Field(
        default_factory=list, max_length=8, description="本条不采信的限定表述"
    )
    recency_months: int | None = Field(
        None, strict=True, ge=1, le=1200, description="仅核对最近若干个月"
    )
    min_months: int | None = Field(
        None, strict=True, ge=1, le=1200, description="去除重叠后的最短月数"
    )

    @model_validator(mode="after")
    def check_terms(self):
        from app.services.job.portrait.declarations import is_private_condition_text
        from app.services.job.portrait.duties import invalid_action

        if (
            self.min_months
            and self.recency_months
            and self.min_months > self.recency_months
        ):
            raise ValueError("最短月数不能超过核实期限。")
        if len(set(self.sections)) != len(self.sections):
            raise ValueError("同一来源章节只能选一次。")
        for a in self.actions:
            if any(invalid_action(t) for t in [a.action, *a.aliases]):
                raise ValueError("请填写具体可核实的正向动作。")
            if any(
                is_private_condition_text(t)
                for t in [*a.objects, *self.exclusions, a.result or ""]
            ):
                raise ValueError("请移除隐私信息或不适用的声明。")
        return self


class ScoreAssignment(ApiModel):
    """计分父条件或绑定原始职责的稳定编号。"""

    requirement_id: ScoreId = Field(description="当前条件或核心职责编号")
    points: Points = Field(description="此条件满足时获得的整数分值")
    check: DutyCheck | None = Field(None, description="仅核心职责可以编辑判据")


class UpdateScorePolicy(ApiModel):
    """每次提交一个完整的岗位评分版本，重复请求按请求 ID 校验。"""

    expected_portrait_token: str = Field(
        pattern=r"^[0-9a-f]{32}$", description="当前岗位画像的版本令牌"
    )
    expected_policy_version: int = Field(
        ge=0, strict=True, description="读取时的策略版本，零表示从未定制"
    )
    request_id: RequestKey = Field(description="同一保存动作重试时复用的请求 ID")
    match_points: Points = Field(description="岗位匹配度满分")
    items: list[ScoreAssignment] = Field(
        max_length=1024, description="核心职责、优先条件和加分项的完整明细"
    )

    @model_validator(mode="after")
    def unique_total(self):
        if len({x.requirement_id for x in self.items}) != len(self.items):
            raise ValueError("同一父条件只能配置一次。")
        core = [x for x in self.items if x.requirement_id.startswith("core-")]
        if not self.match_points or self.match_points != sum(x.points for x in core):
            raise ValueError("岗位匹配度必须等于核心职责分之和且大于零。")
        if any(
            x.check and (x not in core or (x.check.key_group and not x.points))
            for x in self.items
        ):
            raise ValueError("只有核心职责可编辑判据，关键职责必须分配正分。")
        if sum(x.points for x in self.items) != 100:
            raise ValueError("岗位匹配度与各项满分合计必须为 100 分。")
        return self


class PolicyItem(ScoreAssignment):
    """当前版本中能追溯来源和条件语义的分值条目。"""

    tier: Literal["core", "preferred", "tag"] = Field(
        description="核心职责、优先条件或加分项"
    )
    source: str | None = Field(None, description="岗位职责对应的表、记录与字段位置")
    label: str = Field(description="岗位条件显示名称")
    logical_key: str = Field(description="跨版本的来源与语义绑定键")
    semantic_digest: str = Field(description="条件语义、用途与证据范围摘要")
    sort_order: int = Field(description="显示和余分分配的稳定顺序")


class HistoricScore(ApiModel):
    """待调整时可供负责人核对的上一版配置，不参与本版加总。"""

    label: str = Field(description="原条件或历史岗位匹配度")
    points: Points = Field(description="上次配置分值")


class ScorePolicy(ApiModel):
    """一个岗位版本的百分制评分明细及计算得到的组小计。"""

    version: int = Field(description="岗位内递增的评分策略版本")
    mode: Literal["default", "custom"] = Field(description="默认分配或岗位自定义")
    state: Literal["active", "pending"] = Field(
        description="已生效或需确认新旧条件绑定"
    )
    pending_reason: str | None = Field(
        None, description="缺少关键工作或需重新确认的原因"
    )
    previous_allocations: list[HistoricScore] = Field(
        default_factory=list, description="待确认时对照显示的旧分值"
    )
    match_points: Points = Field(description="核心职责分值小计")
    preferred_points: int = Field(description="优先条件满分合计")
    bonus_points: int = Field(description="加分项满分合计")
    items: list[PolicyItem] = Field(description="计分父条件及分值")
    condition_digest: str = Field(description="条件语义和来源的版本摘要")
    policy_digest: str = Field(description="评分规则及条目绑定的版本摘要")
    rules_version: str = Field(description="程序换算及排序规则版本")
    can_edit: bool = Field(False, description="当前操作者有权独立保存分值")


class MigrationChange(ApiModel):
    """原准入条件与建议用途，保留原有父子和任选语义。"""

    requirement_id: RecordId = Field(description="待确认的父条件 ID")
    label: str = Field(description="历史要求的原始文字")
    previous_tier: str = Field(description="原条件层级")
    proposed_use: Literal["preferred", "review"] = Field(
        description="拟调整为优先条件或仅核实提示"
    )
    reason: str = Field(description="调整原因与需要核实的内容")


class MigrationReview(ApiModel):
    """确认历史硬条件用途变化时校验完整差异。"""

    digest: str = Field(description="岗位版本和全部待确认条件的摘要")
    changes: list[MigrationChange] = Field(description="确认后一次发布的差异清单")


class ConfirmMigration(ApiModel):
    """仅对当前预览过的条件迁移进行确认。"""

    expected_change_token: str = Field(
        pattern=r"^[0-9a-f]{32}$", description="当前岗位画像的版本令牌"
    )
    expected_policy_version: int = Field(
        ge=0, strict=True, description="预览时的评分版本"
    )
    migration_digest: str = Field(
        pattern=r"^[0-9a-f]{64}$", description="经岗位负责人确认的完整变更摘要"
    )
