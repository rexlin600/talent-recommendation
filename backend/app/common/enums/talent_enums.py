from enum import IntEnum


class BindingMethod(IntEnum):
    MANUAL = 1
    AUTOMATIC = 2


class TalentState(IntEnum):
    ACTIVE = 1
    DISABLED = 2
    ARCHIVED = 3
    MERGED = 4


class MatchStatus(IntEnum):
    PENDING = 1
    ACCEPTED = 2
    REJECTED = 3
    EXPIRED = 4


class ProfileState(IntEnum):
    PENDING = 1
    AVAILABLE = 2
    WITHDRAWN = 3
    FAILED = 4
    RUNNING = 5
    UPDATE_PENDING = 6
