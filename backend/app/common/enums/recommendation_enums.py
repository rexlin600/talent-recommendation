from enum import IntEnum, StrEnum

MATCH_MODEL_VERSION = "facet-match-v34-task-evidence"


class RecommendationStatus(IntEnum):
    """推荐状态 1 待查看、2 已查看、3 已采纳、4 已忽略、5 已过期"""

    UNREAD = 1
    VIEWED = 2
    ACCEPTED = 3
    IGNORED = 4
    EXPIRED = 5


class RecommendationDecision(StrEnum):
    """仅 ELIGIBLE 可进入推荐排序，UNKNOWN 和 EXCLUDED 用于区分缺证与明确不符。"""

    ELIGIBLE = "eligible"
    UNKNOWN = "unknown"
    EXCLUDED = "excluded"
