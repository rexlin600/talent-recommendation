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
    """eligible 正式、reserve 候补、review 待核、gap 关键不符、excluded 资格排除、incomplete 材料缺件、unknown 历史缺证"""

    ELIGIBLE = "eligible"
    UNKNOWN = "unknown"
    EXCLUDED = "excluded"
    RESERVE = "reserve"
    REVIEW = "review"
    GAP = "gap"
    INCOMPLETE = "incomplete"
