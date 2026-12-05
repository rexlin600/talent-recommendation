from enum import IntEnum


class JobStatus(IntEnum):
    DRAFT = 1
    RECRUITING = 2
    PAUSED = 3
    CLOSED = 4
    FILLED = 5


class JobParseStatus(IntEnum):
    PENDING = 1
    RUNNING = 2
    SUCCEEDED = 3
    FAILED = 4
    CANCELLED = 5


class JobIngestMethod(IntEnum):
    MANUAL = 1
    FILE = 2
    EXTERNAL_PULL = 3
    API_PUSH = 4
    BATCH_IMPORT = 5


class JobQualityStatus(IntEnum):
    PASSED = 1
    REVIEW = 2  # Stored on legacy snapshots.
    BLOCKED = 3


class JobUrgency(IntEnum):
    NORMAL = 1
    URGENT = 2
    CRITICAL = 3


class RecruitmentPurpose(IntEnum):
    DEMAND = 1
    PIPELINE = 2


class EmploymentType(IntEnum):
    FULL_TIME = 1
    PART_TIME = 2
    INTERNSHIP = 3
    CONTRACTOR = 4


class WorkMode(IntEnum):
    ON_SITE = 1
    HYBRID = 2
    REMOTE = 3


class Acceptance(IntEnum):
    NO = 0
    YES = 1
    UNRESTRICTED = 2


class CompensationItem(IntEnum):
    BASE_PAY = 101
    PERFORMANCE_PAY = 102
    COMMISSION = 103
    ATTENDANCE_PAY = 104
    BONUS = 105
    OTHER_PAY = 199
    SOCIAL_INSURANCE = 201
    HOUSING_FUND = 202
    MEALS = 203
    ACCOMMODATION = 204
    PAID_LEAVE = 205
    TRANSPORT = 206
    SUPPLEMENTAL_INSURANCE = 207
    OTHER_BENEFIT = 299


class EmploymentStage(IntEnum):
    PROBATION = 1
    TRIAL = 2
    TRAINING = 3


class DurationUnit(IntEnum):
    HOUR = 1
    DAY = 2
    WEEK = 3
    MONTH = 4


class PayPolicy(IntEnum):
    UNPAID = 1
    PAID = 2
    REGULAR_PAY = 3


class InterviewMode(IntEnum):
    ON_SITE = 1
    VIDEO = 2
    PHONE = 3


class JobContactType(IntEnum):
    CUSTOMER = 1
    INTERVIEW = 2
    RECRUITING = 3
