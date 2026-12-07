from enum import IntEnum


class BindingMethod(IntEnum):
    MANUAL = 1
    AUTOMATIC = 2


class TalentState(IntEnum):
    """档案状态 1 正常、2 停用、3 已归档、4 已合并"""

    ACTIVE = 1
    DISABLED = 2
    ARCHIVED = 3
    MERGED = 4


class MatchStatus(IntEnum):
    """审核状态 1 待审、2 已确认并绑定、3 已拒绝、4 已过期"""

    PENDING = 1
    ACCEPTED = 2
    REJECTED = 3
    EXPIRED = 4


class ProfileState(IntEnum):
    """画像状态 1 待生成、2 可用、3 已撤下、4 生成失败、5 生成中、6 待更新"""

    PENDING = 1
    AVAILABLE = 2
    WITHDRAWN = 3
    FAILED = 4
    # 保留在接口契约中。画像在单个事务内生成并发布，不再落库中间状态。
    RUNNING = 5
    UPDATE_PENDING = 6


class RiskStatus(IntEnum):
    """第 8 维「风险与冲突」每条规则的判定结果。"""

    TRIGGERED = 1
    NOT_TRIGGERED = 2
    INSUFFICIENT = 3
