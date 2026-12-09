from enum import IntEnum, StrEnum

MATCH_MODEL_VERSION = "facet-match-v6"


class RecommendationStatus(IntEnum):
    """推荐状态 1 待查看、2 已查看、3 已采纳、4 已忽略、5 已过期"""

    UNREAD = 1
    VIEWED = 2
    ACCEPTED = 3
    IGNORED = 4
    EXPIRED = 5


class RecommendationDecision(StrEnum):
    """资格核验 eligible 已通过、unknown 待核验、excluded 不符合"""

    ELIGIBLE = "eligible"
    UNKNOWN = "unknown"
    EXCLUDED = "excluded"
