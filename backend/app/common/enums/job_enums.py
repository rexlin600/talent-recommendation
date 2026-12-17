from enum import IntEnum


class JobStatus(IntEnum):
    """岗位状态 1 草稿、2 招聘中、3 暂停、4 已关闭、5 已满员、6 待解析、7 解析中、8 解析失败"""

    DRAFT = 1
    RECRUITING = 2
    PAUSED = 3
    CLOSED = 4
    FILLED = 5
    PENDING = 6
    PARSING = 7
    FAILED = 8


class JobParseStatus(IntEnum):
    """执行状态 1 待执行、2 执行中、3 成功、4 失败、5 已取消"""

    PENDING = 1
    RUNNING = 2
    SUCCEEDED = 3
    FAILED = 4
    CANCELLED = 5


class JobIngestMethod(IntEnum):
    """岗位接入方式，1 手工录入、2 文件、3 外部拉取、4 接口推送、5 批量导入。"""

    MANUAL = 1
    FILE = 2
    EXTERNAL_PULL = 3
    API_PUSH = 4
    BATCH_IMPORT = 5


class JobQualityStatus(IntEnum):
    """质量状态 1 通过、2 待复核、3 阻断"""

    PASSED = 1
    REVIEW = 2  # Stored on legacy snapshots.
    BLOCKED = 3


class JobPortraitState(IntEnum):
    """画像生成状态 1 排队、2 推理中、3 可用、4 失败"""

    QUEUED = 1
    RUNNING = 2
    READY = 3
    FAILED = 4


class JobUrgency(IntEnum):
    """招聘紧急程度，1 普通、2 紧急、3 特急。"""

    NORMAL = 1
    URGENT = 2
    CRITICAL = 3


class RecruitmentPurpose(IntEnum):
    """招聘目的，1 需求招聘、2 人才储备。"""

    DEMAND = 1
    PIPELINE = 2


class EmploymentType(IntEnum):
    """用工类型，1 全职、2 兼职、3 实习、4 外包。"""

    FULL_TIME = 1
    PART_TIME = 2
    INTERNSHIP = 3
    CONTRACTOR = 4


class WorkMode(IntEnum):
    """工作方式，1 现场、2 混合、3 远程。"""

    ON_SITE = 1
    HYBRID = 2
    REMOTE = 3


class Acceptance(IntEnum):
    """接受程度，0 不接受、1 接受、2 不限。"""

    NO = 0
    YES = 1
    UNRESTRICTED = 2


class CompensationItem(IntEnum):
    """薪酬或福利项目编码，1 开头为薪酬，2 开头为福利。"""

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
    """入职阶段，1 试用、2 试岗、3 培训。"""

    PROBATION = 1
    TRIAL = 2
    TRAINING = 3


class DurationUnit(IntEnum):
    """时长单位，1 小时、2 天、3 周、4 月。"""

    HOUR = 1
    DAY = 2
    WEEK = 3
    MONTH = 4


class PayPolicy(IntEnum):
    """薪资政策，1 无薪、2 有薪、3 正常薪资。"""

    UNPAID = 1
    PAID = 2
    REGULAR_PAY = 3


class InterviewMode(IntEnum):
    """面试方式，1 现场、2 视频、3 电话。"""

    ON_SITE = 1
    VIDEO = 2
    PHONE = 3


class JobContactType(IntEnum):
    """联系人角色，1 客户、2 面试、3 招聘。"""

    CUSTOMER = 1
    INTERVIEW = 2
    RECRUITING = 3
