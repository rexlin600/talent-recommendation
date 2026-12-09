"""Normalize explicit job facts and keep evidence for recruiter review."""

import re
from collections import defaultdict
from collections.abc import Sequence
from dataclasses import dataclass, field, replace
from datetime import date, time
from decimal import Decimal
from unicodedata import normalize

from app.common.constants.job_constants import MAX_JOB_TEXT
from app.common.enums.job_enums import (
    Acceptance,
    CompensationItem,
    DurationUnit,
    EmploymentStage,
    EmploymentType,
    InterviewMode,
    JobQualityStatus,
    JobUrgency,
    PayPolicy,
    RecruitmentPurpose,
    WorkMode,
)
from app.services.job.document import (
    JobDocument,
    JobParseError,
    extract_job_documents,
    normalized_label,
)

__all__ = [
    "PARSER_VERSION",
    "JobDocument",
    "JobParseError",
    "ParsedJob",
    "extract_job_documents",
    "parse_job_document",
    "work_schedule_times",
]

PARSER_VERSION = "job-local-v5"

_ALIASES = {
    "title": (
        "职位名称",
        "岗位名称",
        "职位标题",
        "岗位标题",
        "招聘岗位",
        "招聘职位",
        "职位",
        "岗位",
        "招聘",
        "job title",
        "position",
    ),
    "company_name": (
        "公司",
        "公司名称",
        "招聘单位",
        "用人单位",
        "用工单位",
        "雇主",
        "甲方/用人方",
        "企业名称",
        "company",
    ),
    "summary_text": ("岗位简介", "职位简介", "岗位描述", "职位描述", "JD", "summary"),
    "position_category": (
        "职位类型",
        "岗位类型",
        "职位分类",
        "岗位分类",
        "job_category_path",
    ),
    "industry_name": ("行业", "所属行业", "用工行业", "行业领域", "industry"),
    "work_context": ("工作环境", "工作场景", "工作条件", "作业环境"),
    "interview_process": ("面试流程", "面试安排", "面试要求", "面试说明"),
    "employment_summary": ("用工阶段说明", "用工安排"),
    "position_coefficient": ("职位系数", "岗位系数"),
    "performance_coefficient": ("绩效系数",),
    "job_notes": ("职位备注", "岗位备注"),
    "project_name": ("所属项目", "项目名称"),
    "customer_name": ("客户", "客户名称", "岗位客户", "职位客户"),
    "contact_name": ("招聘联系人", "招聘对接人", "招聘负责人", "联系人"),
    "contact_department": ("联系人部门", "招聘对接部门"),
    "contact_role": ("联系人角色", "招聘对接角色"),
    "contact_notes": ("联系人备注", "联系说明"),
    "group_tag": ("集团标签",),
    "store_info": ("门店信息", "门店名称"),
    "public_display": ("C端是否展示", "是否对候选人展示"),
    "display_customer_name": (
        "C端是否展示客户公司名称",
        "展示客户公司名称",
        "是否展示客户名称",
    ),
    "introduction": ("职位介绍", "岗位介绍"),
    "open_headcount": ("当前缺口", "当前待招人数", "招聘缺口"),
    "headcount_change_note": ("缺口变更备注", "缺口调整说明"),
    "responsibilities": (
        "岗位职责",
        "工作职责",
        "职位职责",
        "职责",
        "responsibilities",
    ),
    "content_items": ("工作内容", "工作事项", "工作任务", "work content"),
    "content_summary": ("工作内容摘要", "工作内容概述"),
    "content_notes": ("工作内容说明", "工作内容备注"),
    "qualification_summary": ("任职资格摘要", "任职要求摘要"),
    "qualification_notes": ("任职资格补充说明", "任职资格说明", "资格其他说明"),
    "planned_headcount": (
        "招聘人数",
        "需求人数",
        "计划人数",
        "计划招聘人数",
        "拟招聘人数",
        "人数",
        "headcount",
    ),
    "urgency": ("紧急程度", "招聘紧急度"),
    "recruitment_purpose": ("招聘性质", "招聘用途", "招聘目的", "职位用途", "岗位用途"),
    "employment_type": (
        "用工形式",
        "雇佣类型",
        "用工类型",
        "employment type",
    ),
    "work_mode": ("工作模式", "工作方式", "办公方式", "办公模式", "work mode"),
    "expected_start_date": (
        "预计到岗日期",
        "预计到岗时间",
        "期望到岗日期",
        "期望到岗时间",
        "到岗日期",
        "到岗时间",
        "expected start date",
    ),
    "schedule_text": ("工作时间", "工作时间说明", "排班", "工作排班", "工作时间及排班"),
    "start_time": ("上班时间", "开始工作时间"),
    "end_time": ("下班时间", "结束工作时间"),
    "break_text": ("休息时段", "工间休息", "午休时间"),
    "rest_text": ("休息安排", "休假安排", "休息制度", "工作安排备注"),
    "salary": (
        "薪资",
        "薪酬",
        "薪资范围",
        "薪资区间",
        "薪酬范围",
        "薪酬待遇",
        "工资",
        "薪资待遇",
        "月薪",
        "年薪",
        "日薪",
        "时薪",
        "salary",
    ),
    "salary_min": ("薪资下限", "最低薪资", "薪资最小值"),
    "salary_max": ("薪资上限", "最高薪资", "薪资最大值"),
    "salary_period": ("计薪周期",),
    "salary_currency": ("币种", "薪资币种", "currency"),
    "salary_notes": ("薪资说明", "薪资备注", "待遇说明", "薪资及考核标准"),
    "benefit_notes": ("福利", "福利待遇", "福利说明", "福利备注", "benefits"),
    "other_benefit_notes": ("其他福利信息",),
    "compensation": ("薪资构成", "薪资组成", "薪酬组成", "福利项目", "薪资构成与说明"),
    "work_city": ("工作城市", "城市", "work city"),
    "work_city_code": ("城市代码", "工作城市编码"),
    "work_location": (
        "工作地点",
        "工作地址",
        "上班地点",
        "办公地点",
        "工作区域",
        "location",
    ),
    "address_detail": ("详细地址", "具体地址"),
    "education_level_min": ("学历", "学历要求", "最低学历", "education"),
    "experience": (
        "经验",
        "工作经验",
        "工作年限",
        "工作年限要求",
        "经验要求",
        "工作经历要求",
        "experience",
    ),
    "work_years_min": ("最低工作年限", "最低经验"),
    "work_years_max": ("最高工作年限", "最高经验"),
    "accepts_self_study": ("接受自考", "是否接受自考", "自考学历", "接受自考学历"),
    "accepts_interns": ("接受实习生", "是否接受实习生"),
    "accepts_fresh_graduates": ("接受应届生", "是否接受应届生"),
    "related_experience": (
        "相关经验",
        "相关经验要求",
        "相关经历",
        "行业经验要求",
        "相关岗位/行业经验",
    ),
    "other_requirements": (
        "任职要求",
        "任职资格",
        "职位要求",
        "其他要求",
        "requirements",
    ),
    "bonus_notes": ("加分项",),
    "preferred_requirements": ("优先条件", "优先要求"),
    "required_qualifications": ("必要条件", "必备条件", "硬性条件", "硬性要求"),
    "method": ("方法", "方法要求"),
    "industry_requirement": ("行业要求", "从业行业要求"),
    "position_requirement": ("职位经验要求", "岗位经验要求", "职能经验要求"),
    "age_requirement": ("年龄", "年龄要求"),
    "gender_requirement": ("性别", "性别要求"),
    "political_requirement": ("政治面貌", "政治面貌要求"),
    "skill": ("技能", "专业技能", "技能要求"),
    "required_skill": ("必须掌握", "必备技能", "硬性技能"),
    "tool": ("工具", "工具要求"),
    "language": ("语言", "语言要求"),
    "certificate": ("证书", "证书要求"),
    "major": ("专业", "专业要求"),
    "probation": ("试用", "试用期", "试用安排"),
    "trial": ("试岗", "试岗期", "试岗安排"),
    "training": ("培训", "培训期", "培训安排", "岗前培训"),
    "need_offer": (
        "是否需发Offer",
        "是否发Offer",
        "是否发放Offer",
        "需要Offer",
        "是否需要 Offer",
    ),
    "materials": ("入职材料", "入职资料", "入职准备", "入职需携带资料"),
    "onboarding_notes": ("入职说明", "入职备注", "入职须知", "其他入职流程说明"),
    "onboarding_timeline": ("入职时间节点",),
    "source_job_key": (
        "职位编号",
        "岗位编号",
        "职位ID",
        "岗位ID",
        "job id",
        "position id",
    ),
}
_LABELS = {
    normalized_label(label): field_name
    for field_name, labels in _ALIASES.items()
    for label in (field_name, *labels)
}

_TEXT_FIELDS = {
    "title": 192,
    "job_notes": 16000,
    "salary_notes": None,
    "benefit_notes": None,
}
_QUALIFICATION_LABELS = {
    "education_level_min": "学历要求",
    "experience": "工作经验",
    "work_years_min": "最低工作年限",
    "work_years_max": "最高工作年限",
    "accepts_self_study": "接受自考",
    "accepts_interns": "接受实习生",
    "accepts_fresh_graduates": "接受应届生",
    "related_experience": "相关经验",
    "other_requirements": "任职要求",
    "required_qualifications": "必要条件",
    "preferred_requirements": "优先条件",
    "bonus_notes": "加分项",
    "skill": "技能",
    "required_skill": "必备技能",
    "tool": "工具",
    "method": "方法",
    "language": "语言",
    "certificate": "证书",
    "major": "专业",
    "industry_requirement": "行业经验",
    "position_requirement": "职位经验",
    "age_requirement": "年龄要求",
    "gender_requirement": "性别要求",
    "political_requirement": "政治面貌要求",
}
_SCHEDULE_FIELDS = ("schedule_text", "break_text", "rest_text")
_FORM_CONTACT_FIELDS = {
    "客户负责人/姓名": "name",
    "客户负责人/需求部门": "department",
    "客户负责人/岗位角色": "role_name",
    "客户负责人/备注": "notes",
}
_MULTILINE = {
    "summary_text",
    "responsibilities",
    "job_notes",
    "introduction",
    "headcount_change_note",
    *_SCHEDULE_FIELDS,
    "salary_notes",
    "benefit_notes",
    *_QUALIFICATION_LABELS,
    "work_context",
    "compensation",
    "interview_process",
    "employment_summary",
    "probation",
    "trial",
    "training",
    "materials",
    "onboarding_notes",
}
_UNRESTRICTED = {"不限", "无要求", "不限制", "未要求", "无", "none", "any", "n/a"}
_SALARY_NOTES = {"面议", "待定", "保密", "negotiable", "面谈"}
_RANGE = r"[-~～—–至到]"
_NUMBER = r"[0-9]{1,12}(?:\.[0-9]{1,4})?"
_MONEY = rf"({_NUMBER})([k千w万元]?)"
_SALARY_PERIODS = {
    1: ("月", "个月", "月薪", "每月", "按月", "month", "monthly"),
    2: ("年", "年薪", "每年", "按年", "year", "yearly", "annual"),
    3: ("日", "天", "日薪", "每天", "按日", "day", "daily"),
    4: ("小时", "时", "时薪", "每小时", "按小时", "hour", "hourly"),
}
_CURRENCY_MARKERS = {
    "人民币": "CNY",
    "cny": "CNY",
    "美元": "USD",
    "usd": "USD",
    "港币": "HKD",
    "港元": "HKD",
    "hkd": "HKD",
    "欧元": "EUR",
    "eur": "EUR",
    "英镑": "GBP",
    "gbp": "GBP",
}
_ACCEPTANCE = {
    Acceptance.NO: ("0", "否", "不接受", "不接收", "不招", "不允许", "no", "false"),
    Acceptance.YES: ("1", "是", "接受", "接收", "允许", "可接受", "yes", "true"),
    Acceptance.UNRESTRICTED: ("2", "不限", "无要求", "不限制", "any"),
}
_ENUMS = {
    "urgency": {
        JobUrgency.NORMAL: ("1", "普通", "一般", "正常", "normal"),
        JobUrgency.URGENT: ("2", "紧急", "急招", "urgent"),
        JobUrgency.CRITICAL: ("3", "特急", "非常紧急", "critical"),
    },
    "recruitment_purpose": {
        RecruitmentPurpose.DEMAND: ("1", "实际需求", "业务需求", "项目需求", "demand"),
        RecruitmentPurpose.PIPELINE: ("2", "人才储备", "人才获取", "储备", "pipeline"),
    },
    "employment_type": {
        EmploymentType.FULL_TIME: ("1", "全职", "fulltime"),
        EmploymentType.PART_TIME: ("2", "兼职", "parttime"),
        EmploymentType.INTERNSHIP: ("3", "实习", "internship"),
        EmploymentType.CONTRACTOR: ("4", "合同用工", "外包", "contractor"),
    },
    "work_mode": {
        WorkMode.ON_SITE: ("1", "现场", "坐班", "线下", "onsite"),
        WorkMode.HYBRID: ("2", "混合", "混合办公", "hybrid"),
        WorkMode.REMOTE: ("3", "远程", "远程办公", "remote"),
    },
}
_COMPENSATION = {
    CompensationItem.BASE_PAY: ("底薪", "基本工资"),
    CompensationItem.PERFORMANCE_PAY: ("绩效", "绩效工资", "绩效奖"),
    CompensationItem.COMMISSION: ("提成", "销售提成"),
    CompensationItem.ATTENDANCE_PAY: ("全勤", "全勤奖"),
    CompensationItem.BONUS: ("奖金", "年终奖", "季度奖"),
    CompensationItem.SOCIAL_INSURANCE: ("社保", "五险"),
    CompensationItem.HOUSING_FUND: ("公积金", "住房公积金"),
    CompensationItem.MEALS: ("餐食", "餐补", "工作餐", "包吃", "提供餐食"),
    CompensationItem.ACCOMMODATION: ("住宿", "包住", "提供住宿"),
    CompensationItem.PAID_LEAVE: ("带薪休假", "带薪年假"),
    CompensationItem.TRANSPORT: ("交通", "交通补贴", "班车"),
    CompensationItem.SUPPLEMENTAL_INSURANCE: ("补充保险", "商业保险", "补充医疗保险"),
}
_STAGE_TYPES = {
    "probation": EmploymentStage.PROBATION,
    "trial": EmploymentStage.TRIAL,
    "training": EmploymentStage.TRAINING,
}
_DURATION_UNITS = {
    "小时": DurationUnit.HOUR,
    "天": DurationUnit.DAY,
    "日": DurationUnit.DAY,
    "周": DurationUnit.WEEK,
    "星期": DurationUnit.WEEK,
    "个月": DurationUnit.MONTH,
    "月": DurationUnit.MONTH,
}
_INTERVIEW_MODES = {
    "现场": InterviewMode.ON_SITE,
    "线下": InterviewMode.ON_SITE,
    "视频": InterviewMode.VIDEO,
    "电话": InterviewMode.PHONE,
}
_CONTACT_TEXT = re.compile(
    r"联系方式|联系(?:人|电话|手机|邮箱)|(?:手机|微信)号|"
    r"(?<!\d)(?:\+86[ -]?)?1[3-9]\d{9}(?!\d)|"
    r"(?i:\b(?:phone|wechat|e-mail|email)\s*[:：])"
)
_SPECIAL_CONTEXT = re.compile(
    r"高空作业|高温作业|低温作业|交通不便|夜班|露天作业|井下作业|噪音环境|粉尘环境"
)
_LIST_LINES = re.compile(
    r"[；;\n]+|(?:^|\s+)(?:[0-9]{1,2}[.、)）]|[一二三四五六七八九十][、.])\s*"
)
_BENEFIT_SPLIT = re.compile(r"[、，；;。\n]+|(?<!\d),|,(?!\d)")
_TITLE_HINT = re.compile(
    r"工程师|架构师|设计师|会计|客服|顾问|主管|经理|专员|助理|销售|运营|分析师|开发|管理岗|实习生|"
    r"(?i:\b(?:engineer|designer|analyst|manager|assistant|developer|intern)\b)"
)
_SPLIT_ITEMS = re.compile(r"[、，,；;\n]+")
_MORNING = r"早上|早晨|上午|清晨|凌晨|早|朝"
_AFTERNOON = r"下午|晚上|晚间|傍晚|夜间|中午|晚"
_DAY_PART = rf"{_MORNING}|{_AFTERNOON}"
_HOUR_AND_MINUTE = r"[0-9]{1,2}(?:\s*:\s*[0-9]{2}|\s*点(?:\s*(?:半|[0-9]{1,2}\s*分))?)?"
_WORK_CLOCK = rf"(?:(?:{_DAY_PART})\s*)?{_HOUR_AND_MINUTE}"
_CLOCK_LEFT = r"(?<![0-9])(?<![0-9][.:])"
_CLOCK_RIGHT = (
    r"(?![0-9]|\.[0-9]|\s*:\s*[0-9]|"
    r"\s*(?:点|小时|分钟|[hH]\b|天|周(?![0-9日天末休])|月(?![休薪])|年|元))"
)
_CLOCK_GAP = r"\s*(?:[,;、]\s*)?"
_NEXT_DAY = r"次日|翌日|第2天"
_NEXT_DAY_CLOCK = rf"(?:(?P<next_day>{_NEXT_DAY})\s*)?"
_CLOCK_RANGE = r"[-‐‑–—−~]+|至|到"
_WORK_INTERVALS = (
    re.compile(
        rf"{_CLOCK_LEFT}(?P<start>{_WORK_CLOCK})"
        rf"\s*(?:{_CLOCK_RANGE})\s*{_NEXT_DAY_CLOCK}"
        rf"(?P<end>{_WORK_CLOCK}){_CLOCK_RIGHT}"
    ),
    re.compile(
        rf"(?P<start>(?:{_MORNING})\s*{_HOUR_AND_MINUTE}){_CLOCK_GAP}"
        rf"(?P<end>(?:{_AFTERNOON})\s*{_HOUR_AND_MINUTE}){_CLOCK_RIGHT}"
    ),
    re.compile(
        rf"上班(?:时间)?\s*:?\s*(?P<start>{_WORK_CLOCK}){_CLOCK_GAP}"
        rf"下班(?:时间)?\s*:?\s*{_NEXT_DAY_CLOCK}"
        rf"(?P<end>{_WORK_CLOCK}){_CLOCK_RIGHT}"
    ),
    re.compile(
        rf"{_CLOCK_LEFT}(?P<start>{_WORK_CLOCK})\s*上班{_CLOCK_GAP}"
        rf"{_NEXT_DAY_CLOCK}(?P<end>{_WORK_CLOCK})\s*下班"
    ),
)
_WORK_CLOCK_PARTS = re.compile(
    rf"(?P<part>{_DAY_PART})?\s*(?P<hour>[0-9]{{1,2}})"
    r"(?:\s*:\s*(?P<minute>[0-9]{2})|"
    r"\s*点(?:\s*(?:(?P<half>半)|(?P<spoken_minute>[0-9]{1,2})\s*分))?)?"
)
_SHIFT_NAME = r"[早中白日晚夜]班"
_NEGATED_SHIFT = re.compile(
    rf"(?:不(?:用|需(?:要)?)?|无(?:需|须)?|没有)\s*"
    rf"(?:轮班|倒班|轮换|轮值|换班|排班|{_SHIFT_NAME})"
)
_VARIABLE_SCHEDULE = re.compile(
    r"轮班|倒班|轮换|轮值|换班|[0-9]\s*班\s*倒|"
    r"[早中晚白夜]{2,3}\s*(?:[0-9]\s*)?班|排班(?!\s*(?:轮休|休))|"
    r"弹性|灵活(?:上下班|上班|下班|打卡)|不定时(?!\s*(?:工作制|工时制|加班))|"
    r"(?:时间|上班|下班)\s*(?:不固定|不明确|不确定|待定|视情况)|随(?:业务|项目|医院)|"
    rf"或(?:者)?\s*(?:(?:{_DAY_PART})\s*[0-9]|[0-9]{{1,2}}(?::[0-9]{{2}}|点))"
)
_APPROXIMATE_START = re.compile(r"(?:约|大概|参考(?:时间|时段)?)\s*[:(]?\s*$")
_UNCERTAIN_END = re.compile(
    rf"\s*(?:左右|前后|之间|(?:{_CLOCK_RANGE}|/)\s*{_WORK_CLOCK}{_CLOCK_RIGHT}|"
    rf"(?:{_DAY_PART})\s*{_HOUR_AND_MINUTE}|"
    rf"(?:[,;、]\s*)?下班(?:时间)?\s*:?\s*{_WORK_CLOCK})"
)
_WEEKDAY_PREFIX = re.compile(r"(?:周|星期|礼拜)\s*$")
_BREAK_LABEL = r"午休|工间休息|休息(?:时间|时段)?|午餐(?:时间)?|用餐(?:时间)?"
_NON_WORK_PREFIX = re.compile(
    rf"(?:{_BREAK_LABEL}|营业时间|培训时间|面试时间|直播时间)\s*[:(]?\s*$"
)
_BREAK_SUFFIX = re.compile(
    rf"\s*(?:\(\s*(?:{_BREAK_LABEL})\s*\)|"
    rf"(?:{_BREAK_LABEL})(?=\s*(?:[,;、。)]|$)))"
)
_SCHEDULE_PROSE = re.compile(
    r"(?:上班|下班|上下班|工作时间|排班).{0,12}\d|\d.{0,12}(?:上班|下班)"
)
_TEXT_LABEL = re.compile(r"^([^:：\t]{1,36})(?:[:：]|\t+)\s*(.*)$")
_INTERVIEW_LABEL = re.compile(r"(?:第)?([0-9]{1,3}|[一二三])轮面试|初试|复试|终试")
_INTERVIEW_ROUND_NUMBERS = {"初试": 1, "复试": 2, "终试": 3, "一": 1, "二": 2, "三": 3}
_FORM_ROW_LABEL = re.compile(r"^(.*) \[第 ([1-9][0-9]*) 行\]$")
_FORM_INTERVIEW_LABEL = re.compile(r"^第([1-9][0-9]{0,2})轮面试/(.*)$")
_FORM_INTERVIEW_FIELDS = {
    "面试形式": "mode",
    "面试官": "contact_name",
    "面试官角色": "interviewer_role",
    "面试时间": "schedule_text",
    "面试地点": "location_text",
    "携带材料": "materials",
    "反馈周期": "feedback",
    "路线指引": "notes",
}
_FORM_STAGE_FIELDS = {
    "试用期": "form_probation_enabled",
    "试用期时长": "form_probation_duration",
    "试用期薪资": "form_probation_pay",
    "试用期考核标准": "form_probation_assessment",
    "试岗期": "form_trial_enabled",
    "试岗时长": "form_trial_duration",
    "试岗薪资": "form_trial_pay",
    "试岗薪资说明": "form_trial_pay_description",
    "试岗考核标准": "form_trial_assessment",
    "培训": "form_training_enabled",
    "培训周期": "form_training_duration",
    "是否脱岗培训": "form_training_off_job",
    "培训期待遇": "form_training_pay",
    "离职是否算薪": "form_training_pay_on_departure",
    "培训期说明": "form_training_notes",
}
_CHINESE_NUMBERS = dict(
    zip("一二三四五六七八九十两", (1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 2), strict=True)
)
_SCRIPT_NUMBER = re.compile(r"[一二三四五六七八九十两]+")


@dataclass(frozen=True)
class ParsedJob:
    profile: dict
    details: dict[str, list[dict]]
    snapshot: dict
    recruiting: dict = field(default_factory=dict)


@dataclass(frozen=True)
class _Observation:
    field: str
    label: str
    value: str
    line: int = 0
    inferred: bool = False
    evidence_quote: str | None = None


def _label_field(text: str) -> str:
    key = normalized_label(re.sub(r" \[第 \d+ 列\]$", "", text))
    if key in _LABELS:
        return _LABELS[key]
    if match := _INTERVIEW_LABEL.fullmatch(key):
        value = match[1] or match[0]
        number = int(value) if value.isdecimal() else _INTERVIEW_ROUND_NUMBERS[value]
        return f"interview_{number}"
    return ""


def _form_field(label: str) -> str:
    if label == "地址明细":
        return "form_work_location"
    if label.startswith("上级项目/"):
        return "project_fallback_" + _label_field(label.partition("/")[2])
    if label in _FORM_CONTACT_FIELDS:
        return "form_client_contact_" + _FORM_CONTACT_FIELDS[label]
    if (match := _FORM_INTERVIEW_LABEL.fullmatch(label)) and (
        field_name := _FORM_INTERVIEW_FIELDS.get(match[2])
    ):
        return f"form_interview_{match[1]}_{field_name}"
    if label in _FORM_STAGE_FIELDS:
        return _FORM_STAGE_FIELDS[label]
    return _label_field(label)


def _observations(document: JobDocument, structure_text: str) -> list[_Observation]:
    if document.fields:
        observations = []
        detail_form = document.locator.get("layout") == "detail-form"
        for label, value in document.fields.items():
            if value is None or not str(value).strip():
                continue
            if detail_form and (match := _FORM_ROW_LABEL.fullmatch(label)):
                observations.append(
                    _Observation(
                        _form_field(match[1]), match[1], str(value), int(match[2])
                    )
                )
            else:
                observations.append(
                    _Observation(_label_field(label), label, str(value).strip())
                )
        return observations
    observations = []
    active: tuple[str, str, int] | None = None
    parts: list[str] = []

    def flush() -> None:
        nonlocal active
        if active and parts:
            field_name, label, line = active
            observations.append(_Observation(field_name, label, "\n".join(parts), line))
        parts.clear()
        active = None

    for number, original in enumerate(structure_text.splitlines(), 1):
        value = re.sub(r"^\s*(?:#{1,6}\s+|[-*•]\s+)", "", original).strip()
        value = value.replace("**", "")
        if not value:
            continue
        match = _TEXT_LABEL.fullmatch(value)
        label = match[1].strip() if match else value.rstrip("：:")
        field_name = _label_field(label)
        if field_name:
            flush()
            active = (field_name, label, number)
            if match and (direct := match[2].strip()):
                parts.append(direct)
            continue
        if active and (
            re.match(r"^\s*(?:[-*•]\s+|\d+[.、]\s*)", original)
            or active[0] in _MULTILINE
            and match is None
        ):
            parts.append(value)
        elif not match and re.search(_SCHEDULE_PROSE, value):
            flush()
            observations.append(
                _Observation("schedule_text", "", value, number, inferred=True)
            )
        elif match and not re.match(r"^\s*(?:[-*•]\s+|\d+[.、]\s*)", original):
            flush()
            observations.append(_Observation("", label, match[2].strip(), number))
        elif active and (not parts or active[0] in _MULTILINE):
            parts.append(value)
        else:
            flush()
            observations.append(_Observation("", "", value, number))
    flush()
    if not any(item.field == "title" for item in observations) and observations:
        first = observations[0]
        if (
            not first.label
            and len(first.value) <= 60
            and _TITLE_HINT.search(first.value)
            and re.search(r"[！!？?。；;，,]", first.value) is None
        ):
            observations[0] = _Observation(
                "title", "", first.value, first.line, inferred=True
            )
    return observations


def _profile_text(value: str, limit: int | None = None) -> str:
    # Exclude contact channels from archive text and preserve unrelated clauses.
    if _CONTACT_TEXT.search(value):
        values = re.split(r"[\n；;。]+", value)
        value = "；".join(
            part.strip() for part in values if not _CONTACT_TEXT.search(part)
        )
    value = value.strip()
    if limit is not None:
        return value[:limit]
    return (
        value[:16000]
        .encode("utf-8", errors="replace")[:65_000]
        .decode("utf-8", errors="ignore")
    )


def _compact(text: str) -> str:
    return re.sub(r"\s+", "", normalize("NFKC", text).lower())


def _enum_value(value: str, values: dict):
    text = normalized_label(value)
    return next(
        (int(code) for code, labels in values.items() if text in labels),
        None,
    )


def _script_numbers(value: str) -> str:
    def convert(match: re.Match[str]) -> str:
        label = match[0]
        if label in _CHINESE_NUMBERS:
            return str(_CHINESE_NUMBERS[label])
        tens, separator, units = label.partition("十")
        if separator and len(tens) <= 1 and len(units) <= 1 and units != "十":
            return str(
                10 * _CHINESE_NUMBERS.get(tens, 1) + _CHINESE_NUMBERS.get(units, 0)
            )
        return label

    return _SCRIPT_NUMBER.sub(convert, value)


def _count(value: str) -> int | None:
    if match := re.fullmatch(
        r"([0-9]{1,10})(?:名|人|位|个)?", _script_numbers(_compact(value))
    ):
        count = int(match[1])
        return count if count <= 2**32 - 1 else None
    return None


def _date(value: str) -> date | None:
    match = re.fullmatch(r"(\d{4})[-./年](\d{1,2})[-./月](\d{1,2})日?", _compact(value))
    if match and int(match[1]) >= 1000:
        try:
            return date(*(int(part) for part in match.groups()))
        except ValueError:
            return None
    return None


def _work_clock(value: str) -> time | None:
    match = _WORK_CLOCK_PARTS.fullmatch(value)
    if match is None:
        return None
    hour = int(match["hour"])
    minute = (
        30 if match["half"] else int(match["minute"] or match["spoken_minute"] or 0)
    )
    part = match["part"]
    if hour == 12 and part in {"凌晨", "晚上", "晚间", "夜间", "晚"}:
        hour = 0
    elif part == "中午" and hour == 1:
        hour = 13
    elif (
        part not in (None, "中午") and re.fullmatch(_AFTERNOON, part) and 0 < hour < 12
    ):
        hour += 12
    if part and re.fullmatch(_MORNING, part) and hour > 12:
        return None
    return time(hour, minute) if hour < 24 and minute < 60 else None


def _fixed_work_interval(match: re.Match[str]) -> tuple[time, time] | None:
    start = _work_clock(match["start"])
    midnight = re.fullmatch(r"24(?:\s*:\s*00|\s*点)?", match["end"]) is not None
    end = time(0) if midnight else _work_clock(match["end"])
    if start is None or end is None:
        return None
    next_day = midnight or bool(match.groupdict().get("next_day"))
    if (
        not next_day
        and max(start.hour, end.hour) < 13
        and match["start"].isdigit()
        and match["end"].isdigit()
    ):
        return None  # Bare hours like 9-6 do not establish morning and evening.
    overnight = end < start and (end.hour == 0 or (start.hour >= 13 and end.hour < 12))
    if end <= start and not next_day and not overnight:
        return None
    return start, end


def work_schedule_times(
    description: str | None, start: time | None = None, end: time | None = None
) -> tuple[time | None, time | None]:
    """Show one fixed interval and fill gaps only when the saved times agree."""
    if not description:
        return start, end
    text = _script_numbers(normalize("NFKC", description)).replace("点零", "点0")
    shift_text = _NEGATED_SHIFT.sub("", text)
    shifts = set(re.findall(_SHIFT_NAME, shift_text))
    if _VARIABLE_SCHEDULE.search(shift_text) or len(shifts) > 1:
        return None, None
    intervals = set()
    for pattern in _WORK_INTERVALS:
        for match in pattern.finditer(text):
            prefix = text[max(0, match.start() - 24) : match.start()]
            if _NON_WORK_PREFIX.search(prefix) or _BREAK_SUFFIX.match(
                text, match.end()
            ):
                continue
            if match["start"].isdigit() and _WEEKDAY_PREFIX.search(prefix):
                continue
            if _APPROXIMATE_START.search(prefix) or _UNCERTAIN_END.match(
                text, match.end()
            ):
                return None, None
            intervals.add(_fixed_work_interval(match))
    if len(intervals) > 1:
        return None, None
    if not intervals or (interval := intervals.pop()) is None:
        return start, end
    inferred_start, inferred_end = interval
    if (start is not None and start != inferred_start) or (
        end is not None and end != inferred_end
    ):
        return start, end
    return start or inferred_start, end or inferred_end


def _terms(
    value: str, separators: re.Pattern, max_items: int, item_width: int, *, unique=False
) -> list[str]:
    items = [
        item
        for part in separators.split(value)
        if (item := _profile_text(part, item_width))
        and item not in {"—", "-", "--", "待生成", "未生成", "暂无"}
        and normalized_label(item) not in _UNRESTRICTED
    ]
    return (list(dict.fromkeys(items)) if unique else items)[:max_items]


def _scaled_number(value: str, maximum: str, scale: str) -> Decimal | None:
    amount = Decimal(value)
    return (
        amount
        if amount <= Decimal(maximum) and amount == amount.quantize(Decimal(scale))
        else None
    )


def _money(value: str, unit: str) -> Decimal | None:
    factor = {"": 1, "元": 1, "k": 1000, "千": 1000, "w": 10000, "万": 10000}[unit]
    return _scaled_number(str(Decimal(value) * factor), "9999999999.99", ".01")


def _salary(value: str, label: str) -> tuple[dict, bool]:
    text = _compact(value)
    if text in _SALARY_NOTES:
        return {"salary_notes": value}, False
    period = _enum_value(label, _SALARY_PERIODS)
    for code, names in _SALARY_PERIODS.items():
        for name in names:
            if len(name) >= 2 and text.startswith(name):
                period, text = code, text[len(name) :]
                break
    currency = None
    for marker, code in _CURRENCY_MARKERS.items():
        if marker in text:
            if currency and currency != code:
                return {"salary_notes": value}, True
            currency = code
            text = text.replace(marker, "")
    if "¥" in text or re.search(r"(?<!欧)元", text):
        if currency not in (None, "CNY"):
            return {"salary_notes": value}, True
        currency = "CNY"
        text = text.replace("¥", "")
        text = re.sub(r"([k千w万])元", r"\1", text)
    if period_hint := re.search(
        r"(?:/|每|按)(个月|小时|月|年|日|天|时|month|year|day|hour)(?=$|[,x×*·])", text
    ):
        suffix_period = _enum_value(period_hint[1], _SALARY_PERIODS)
        if period and period != suffix_period:
            return {"salary_notes": value}, True
        period = suffix_period
        text = text[: period_hint.start()] + text[period_hint.end() :]
    text = re.sub(r"(?:[x×*·]|[,，])\d{1,2}(?:薪|个月|月)$", "", text)
    text = re.sub(r"(?<=\d),(?=\d{3}(?:\D|$))", "", text)
    match = re.fullmatch(
        rf"(?:不低于|至少|起薪)?{_MONEY}(?:{_RANGE}{_MONEY})?(以上|以下|起|\+)?", text
    )
    if not match:
        return {"salary_notes": value}, True
    left, left_unit, right, right_unit, bound = match.groups()
    if right and not left_unit and right_unit and Decimal(left) < 1000:
        left_unit = right_unit
    if right and not right_unit and left_unit and Decimal(right) < 1000:
        right_unit = left_unit
    low = _money(left, left_unit)
    high = _money(right, right_unit) if right else None
    if low is None or right and (high is None or high < low or bound):
        return {"salary_notes": value}, True
    if bound == "以下":
        low, high = None, low
    elif not right and not bound and not text.startswith(("不低于", "至少", "起薪")):
        high = low
    fields = {"salary_notes": value}
    if low is not None:
        fields["salary_min"] = low
    if high is not None:
        fields["salary_max"] = high
    if currency:
        fields["salary_currency"] = currency
    if period:
        fields["salary_period"] = period
    return fields, currency is None or period is None


def _stage(value: str, code: EmploymentStage) -> tuple[dict | None, bool]:
    text = _compact(value)
    if text in _UNRESTRICTED | {"无试用期", "无试岗", "无需培训", "不试岗"}:
        return None, False
    row = {"stage_type": int(code)}
    if notes := _profile_text(value):
        row["notes"] = notes
    duration_text = _script_numbers(text)
    durations = set(
        re.findall(
            rf"(?<![0-9.])({_NUMBER})(小时|个月|星期|周|天|日|月)", duration_text
        )
    )
    duration_valid = False
    if len(durations) == 1:
        amount, unit = next(iter(durations))
        duration_value = _scaled_number(amount, "9999.99", ".01")
        if duration_value and not re.search(
            rf"\d(?:小时|个月|周|天|月)?{_RANGE}\d", duration_text
        ):
            row["duration_value"] = duration_value
            row["duration_unit"] = int(_DURATION_UNITS[unit])
            duration_valid = True
    if re.search(r"同正式薪资|按正式薪资|转正同薪", text):
        row["pay_policy"] = int(PayPolicy.REGULAR_PAY)
    elif re.search(r"无薪|不发工资|不支付工资", text):
        row["pay_policy"] = int(PayPolicy.UNPAID)
    elif re.search(r"有薪|带薪", text):
        row["pay_policy"] = int(PayPolicy.PAID)
    if code == EmploymentStage.TRAINING and "脱产" in text:
        row["off_job_training"] = int("不脱产" not in text and "非脱产" not in text)
    return row, bool(durations and not duration_valid)


def _form_stage(field_name, code, collect, review) -> dict | None:
    fields = {
        name: item.value
        for name in (
            "enabled",
            "duration",
            "pay",
            "pay_description",
            "assessment",
            "off_job",
            "pay_on_departure",
            "notes",
        )
        if (item := collect(f"form_{field_name}_{name}"))
    }
    if not fields or fields.get("enabled") in {"关", "否", "关闭", "不启用", "0"}:
        return None
    row = {"stage_type": int(code)}
    notes = [fields["notes"]] if "notes" in fields else []
    if value := fields.get("duration"):
        duration = re.fullmatch(
            rf"({_NUMBER})({'|'.join(_DURATION_UNITS)})", _compact(value)
        )
        amount = _scaled_number(duration[1], "9999.99", ".01") if duration else None
        if amount:
            row["duration_value"] = amount
            row["duration_unit"] = int(_DURATION_UNITS[duration[2]])
        else:
            notes.append(f"时长：{value}")
            review(f"form_{field_name}_duration", "时长未能归为单一数值，请核对原文。")
    if value := fields.get("pay"):
        pay, _ = _stage(value, code)
        if pay and "pay_policy" in pay:
            row["pay_policy"] = pay["pay_policy"]
        elif code == EmploymentStage.TRIAL and value in {"有", "无"}:
            row["pay_policy"] = int(
                PayPolicy.PAID if value == "有" else PayPolicy.UNPAID
            )
    description = "；".join(
        fields[key] for key in ("pay", "pay_description") if key in fields
    )
    if text := _profile_text(description, 500):
        row["pay_description"] = text
    if text := _profile_text(fields.get("assessment", "")):
        row["assessment_text"] = text
    if (value := fields.get("off_job")) and (
        flag := _enum_value(value, _ACCEPTANCE)
    ) in (0, 1):
        row["off_job_training"] = flag
    if value := fields.get("pay_on_departure"):
        notes.append(f"离职是否算薪：{value}")
    if text := _profile_text("；".join(notes)):
        row["notes"] = text
    return row


def _form_work_locations(items: list[_Observation]) -> list[dict]:
    rows = []
    for item in items:
        province, city, district, address = (item.value.split("\t") + [""] * 4)[:4]
        display = _profile_text("/".join(filter(None, (province, city, district))), 128)
        address = _profile_text(address, 300)
        if display or address:
            row = {"sort_order": len(rows) + 1, "location_text": display or address}
            if display:
                row["work_city"] = display
            if address:
                row["address_detail"] = address
            rows.append(row)
    return rows


def _ordered_items(value: str) -> list[str]:
    items = []
    for part in _LIST_LINES.split(_profile_text(value)):
        text = re.sub(
            r"^\s*(?:[0-9]{1,2}[.、)）]|[一二三四五六七八九十][、.])\s*", "", part
        )
        if text := text.strip(" 。、-•"):
            items.append(text)
    return list(dict.fromkeys(items))[:100]


def _benefit_tags(value: str) -> list[str]:
    tags = []
    names = sorted(
        ((alias, labels[0]) for labels in _COMPENSATION.values() for alias in labels),
        key=lambda pair: -len(pair[0]),
    )
    for part in _BENEFIT_SPLIT.split(_profile_text(value)):
        token = normalize("NFKC", part).strip()
        if not token:
            continue
        if _compact(token) in {"五险一金", "社保及公积金", "社保和公积金"}:
            tags.extend(("社保/提供", "公积金/提供"))
            continue
        exact = next((pair for pair in names if token.startswith(pair[0])), None)
        if exact:
            alias, name = exact
            detail = token[len(alias) :].strip(" :/()") or "提供"
            if match := re.fullmatch(r"([0-9]+(?:\.[0-9]+)?)\s*元", detail):
                detail = match[1]
            tags.append(f"{name}/{detail}"[:500])
        elif token.startswith("按件提成"):
            tags.append(f"提成/{token}"[:500])
        elif name_detail := re.fullmatch(r"([^/:]{1,40})\s*[/ :]\s*(.+)", token):
            name, detail = (piece.strip() for piece in name_detail.groups())
            tags.append(f"{name}/{detail}"[:500])
        else:
            tags.append(f"其他福利/{token}"[:500])
    return tags


def _json_safe(value):
    if isinstance(value, dict):
        return {key: _json_safe(item) for key, item in value.items()}
    if isinstance(value, list):
        return [_json_safe(item) for item in value]
    if isinstance(value, Decimal):
        return str(value)
    if isinstance(value, (date, time)):
        return value.isoformat()
    return value


def _structure_text(document: JobDocument) -> str:
    text = document.raw_text
    if len(text) <= MAX_JOB_TEXT:
        return text
    limit = text[:MAX_JOB_TEXT]
    return limit if text[MAX_JOB_TEXT] == "\n" else limit.rpartition("\n")[0]


def parse_job_document(
    document: JobDocument, *, observations: Sequence[_Observation] | None = None
) -> ParsedJob:
    """Return SQL-ready values alongside separately serializable original evidence."""
    profile = {}
    details = {}
    recruiting = {}
    confidence = {}
    evidence = {}
    findings = [
        {"code": "EXTRACTION_WARNING", "field": "", "message": warning}
        for warning in document.warnings
    ]
    structure_text = _structure_text(document)
    if len(document.raw_text) > MAX_JOB_TEXT:
        findings.append(
            {
                "code": "STRUCTURE_TEXT_LIMIT",
                "field": "",
                "message": "本次只解析前 120,000 个字符内的完整行，全部提取原文已保存在来源中。",
            }
        )
    if observations is None:
        observations = _observations(document, structure_text)
    by_field = defaultdict(list)
    for item in observations:
        by_field[item.field].append(item)

    def finding(code: str, field_name: str, message: str) -> None:
        findings.append({"code": code, "field": field_name, "message": message})

    def quote(item: _Observation) -> dict:
        return {
            "quote": (item.evidence_quote or item.value)[:1000],
            "value": item.value[:1000],
            "label": item.label,
            "locator": document.evidence_location(item.line),
        }

    def collect(field_name: str) -> _Observation | None:
        candidates = by_field[field_name]
        if not candidates:
            return None
        evidence[field_name] = [quote(item) for item in candidates[:10]]
        comparable = {_compact(item.value) for item in candidates}
        if len(comparable) > 1 and field_name in _MULTILINE | {"work_location"}:
            return replace(
                candidates[0],
                value="\n".join(dict.fromkeys(item.value for item in candidates)),
            )
        if len(comparable) > 1:
            finding("CONFLICTING_VALUES", field_name, "原文包含不同值，请核对。")
            return None
        return candidates[0]

    def review(field_name: str, message: str = "未能确定标准值，请核对原文。") -> None:
        finding("AMBIGUOUS_VALUE", field_name, message)

    def record_profile(field_name: str, value, item: _Observation) -> None:
        profile[field_name] = value
        confidence[field_name] = 0.65 if item.inferred else 1.0

    def set_text(
        field_name: str, item: _Observation | None, limit=None, target=None
    ) -> None:
        if item is None or not (value := _profile_text(item.value, limit)):
            return
        if target is None:
            record_profile(field_name, value, item)
        else:
            target[field_name] = value
        if len(item.value) > (limit or 16000):
            review(field_name, "字段超过可保存长度，已保留截取值与原文。")

    for field_name, maximum in _TEXT_FIELDS.items():
        set_text(field_name, collect(field_name), maximum)
    set_text("source_job_no", collect("source_job_key"), 128)
    company = collect("company_name")
    absent_names = {"", "—", "-", "--", "无", "未提及", "未知", "未填写", "n/a"}
    if (company is None and not by_field["company_name"]) or (
        company is not None and _compact(company.value) in absent_names
    ):
        company = collect("customer_name")
        if (company is None and not by_field["customer_name"]) or (
            company is not None and _compact(company.value) in absent_names
        ):
            company = collect("project_fallback_customer_name")
    if company is not None and _compact(company.value) in absent_names:
        company = None
    set_text("company_name", company, 192)
    profile.setdefault("company_name", "未提及")
    if company is not None and "company_name" not in evidence:
        evidence["company_name"] = [quote(company)]

    duties = collect("responsibilities")
    source_summary = collect("summary_text") or collect("introduction")
    if duties and (responsibilities := _ordered_items(duties.value)):
        record_profile("responsibilities", responsibilities, duties)
    summary_basis = duties or source_summary
    if summary_basis and (parts := _ordered_items(summary_basis.value)):
        record_profile("summary_text", "；".join(parts[:5])[:100], summary_basis)
        evidence["summary_text"] = [quote(summary_basis)]
    content = collect("content_items")
    if content and (items := _ordered_items(content.value)):
        record_profile("content_items", items, content)
        if not by_field["content_summary"]:
            record_profile("content_summary", "；".join(items[:5])[:100], content)
    for field, limit in (("content_summary", 100), ("content_notes", 16000), ("qualification_summary", 100), ("qualification_notes", 16000)):
        set_text(field, collect(field), limit)
    context = collect("work_context")
    if context and (
        items := _terms(context.value, _SPLIT_ITEMS, 100, 16000, unique=True)
    ):
        record_profile("work_context", items, context)
    else:
        context_sources = [item for item in (duties, source_summary, content) if item]
        context_sources.extend(by_field["schedule_text"])
        contexts = []
        for item in context_sources:
            for match in _SPECIAL_CONTEXT.finditer(item.value):
                if not re.search(
                    r"(?:不需(?:要)?|不用|无(?:需)?|没有|不上|不排|不做)\s*$",
                    item.value[max(0, match.start() - 5) : match.start()],
                ):
                    contexts.append(match[0])
                    evidence.setdefault("work_context", []).append(quote(item))
        if contexts:
            profile["work_context"] = list(dict.fromkeys(contexts))
            confidence["work_context"] = 1.0

    schedule = {}
    for field_name in _SCHEDULE_FIELDS:
        set_text(field_name, collect(field_name), 16000, schedule)
    for field_name in ("start_time", "end_time"):
        if item := collect(field_name):
            clock = _script_numbers(normalize("NFKC", item.value))
            if field_name == "end_time":
                clock = re.sub(rf"^(?:{_NEXT_DAY})\s*", "", clock)
            if value := _work_clock(clock):
                schedule[field_name] = value
            else:
                review(field_name)
    work_times = work_schedule_times(
        schedule.get("schedule_text"),
        schedule.get("start_time"),
        schedule.get("end_time"),
    )
    for field_name, value in zip(("start_time", "end_time"), work_times, strict=True):
        if value is not None:
            schedule.setdefault(field_name, value)
            if field_name not in evidence and "schedule_text" in evidence:
                evidence[field_name] = evidence["schedule_text"]
    if schedule:
        details["job_work_time"] = [schedule]

    set_text(
        "headcount_change_note", collect("headcount_change_note"), 2000, recruiting
    )
    if item := collect("open_headcount"):
        if (number := _count(item.value)) is not None:
            recruiting["open_headcount"] = number
        else:
            review("open_headcount")
    if len(by_field["title"]) == 1 and by_field["title"][0].inferred:
        review("title", "岗位名称取自首行，请核对。")

    for field_name, converter in (
        ("planned_headcount", _count),
        ("expected_start_date", _date),
        ("urgency", lambda value: _enum_value(value, _ENUMS["urgency"])),
        (
            "recruitment_purpose",
            lambda value: _enum_value(value, _ENUMS["recruitment_purpose"]),
        ),
        (
            "employment_type",
            lambda value: _enum_value(value, _ENUMS["employment_type"]),
        ),
        ("work_mode", lambda value: _enum_value(value, _ENUMS["work_mode"])),
    ):
        if item := collect(field_name):
            value = converter(item.value)
            if value is None:
                review(field_name)
            else:
                record_profile(field_name, value, item)

    if (
        (item := collect("position_category"))
        and "employment_type" not in profile
        and (employment := _enum_value(item.value, _ENUMS["employment_type"]))
    ):
        record_profile("employment_type", employment, item)
    for key in ("employment_type", "work_mode", "urgency", "recruitment_purpose"):
        profile.setdefault(key, 1)
    for field_name in ("position_coefficient", "performance_coefficient"):
        if item := collect(field_name):
            value = _compact(item.value)
            if (
                re.fullmatch(r"[0-9]{1,12}(?:\.[0-9]{1,4})?", value)
                and (coefficient := _scaled_number(value, "9999.9999", ".0001"))
                is not None
            ):
                record_profile(field_name, coefficient, item)
            else:
                review(field_name)

    profile.setdefault("position_coefficient", Decimal("1.0"))
    profile.setdefault("performance_coefficient", Decimal("1.0"))

    if item := collect("salary"):
        values, ambiguous = _salary(item.value, item.label)
        for key, value in values.items():
            if key == "salary_notes":
                notes = _profile_text(value)
                if notes and not profile.get(key):
                    record_profile(key, notes, item)
            else:
                record_profile(key, value, item)
        if ambiguous:
            review("salary", "薪资的金额、币种或计薪周期需要核对。")
    if (item := collect("other_benefit_notes")) and (text := _profile_text(item.value)):
        notes = "\n".join(filter(None, (profile.get("benefit_notes"), text)))
        record_profile("benefit_notes", _profile_text(notes), item)
    for key in ("salary_min", "salary_max", "salary_period", "salary_currency"):
        if not (item := collect(key)):
            continue
        text = _compact(item.value)
        value = None
        if key == "salary_period":
            value = _enum_value(item.value, _SALARY_PERIODS)
            if value is None and text in ("1", "2", "3", "4"):
                value = int(text)
        elif key == "salary_currency":
            value = _CURRENCY_MARKERS.get(text)
            if value is None and re.fullmatch(r"[a-z]{3}", text):
                value = text.upper()
        elif money := re.fullmatch(_MONEY, text):
            value = _money(*money.groups())
        if value is None:
            review(key)
        elif key in profile and profile[key] != value:
            profile.pop(key, None)
            confidence.pop(key, None)
            review(key, "单独标注的值与原文区间不一致，请核对。")
        else:
            record_profile(key, value, item)

    if (
        "salary_min" in profile
        and "salary_max" in profile
        and profile["salary_min"] > profile["salary_max"]
    ):
        for key in ("salary_min", "salary_max"):
            profile.pop(key)
            confidence.pop(key)
        review("salary_min", "区间下限大于上限，请核对。")

    qualification_lines = []
    source_qualifications = {
        _compact(item.value)
        for item in observations
        if item.field in _QUALIFICATION_LABELS and item.evidence_quote is None
    }
    for item in observations:
        if not (label := _QUALIFICATION_LABELS.get(item.field)):
            continue
        if not (value := _profile_text(item.value)):
            continue
        # The model can classify a clause from a labeled qualification block
        # without adding a second copy of the same clause to the archive.
        if item.evidence_quote and any(
            _compact(value) in source for source in source_qualifications
        ):
            continue
        qualification_lines.append(f"{label}：{value}")
        if len(evidence.setdefault("qualification_text", [])) < 20:
            evidence["qualification_text"].append(quote(item))
    if qualification_lines:
        text = _profile_text("\n".join(dict.fromkeys(qualification_lines)))
        if text:
            profile["qualifications"] = [line for line in text.splitlines() if line.strip()][:100]
            confidence["qualifications"] = 1.0
    collect("industry_name")

    city = collect("work_city")
    location = collect("work_location")
    address = collect("address_detail")
    city_code = collect("work_city_code")
    cities = _terms(city.value, _SPLIT_ITEMS, 30, 128, unique=True) if city else []
    places = (
        _terms(location.value, _SPLIT_ITEMS, 31, 300, unique=True)
        if location
        else cities
    )
    if address and not places and (place := _profile_text(address.value)):
        places = [place[:300]]
    if places:
        if len(places) > 30:
            review("work_addresses", "只生成前 30 个地点，请对照原文核对。")
        details["job_work_address"] = [
            {"sort_order": index, "location_text": part}
            for index, part in enumerate(places[:30], 1)
        ]
        if len(places) == 1:
            primary = details["job_work_address"][0]
            if cities:
                primary["work_city"] = cities[0]
            if address:
                set_text("address_detail", address, 300, primary)
            if city_code and (value := _compact(city_code.value)):
                if re.fullmatch(r"[0-9]{6,12}", value):
                    primary["city_code"] = value
                else:
                    review("work_city_code", "城市编码格式无效。")
        elif city_code:
            review("work_city_code", "地点不唯一，请核对城市编码。")
    if work_locations := by_field["form_work_location"]:
        evidence["work_addresses"] = [quote(item) for item in work_locations[:30]]
        if len(work_locations) > 30:
            review("work_addresses", "只生成前 30 个地点，请对照原文核对。")
        if rows := _form_work_locations(work_locations[:30]):
            details["job_work_address"] = rows
    if locations := details.get("job_work_address"):
        first = locations[0]
        if display := first.get("work_city"):
            profile["work_city"] = display
        if code := first.get("city_code"):
            profile["work_city_code"] = code

    benefits = []
    for key in ("compensation", "benefit_notes", "other_benefit_notes"):
        if item := collect(key):
            benefits.extend(_benefit_tags(item.value))
            evidence.setdefault("benefits", []).extend(evidence[key])
    if benefits:
        profile["benefits"] = list(dict.fromkeys(benefits))[:100]
        confidence["benefits"] = 1.0

    stage_rows = []
    if (item := collect("employment_summary")) and (text := _profile_text(item.value)):
        stage_rows.append({"stage_type": 0, "summary_text": text})
    for field_name, code in _STAGE_TYPES.items():
        if item := collect(field_name):
            row, ambiguous = _stage(item.value, code)
            if row:
                stage_rows.append(row)
            if ambiguous:
                review(field_name, "时长未能归为单一数值，请核对原文。")
        elif row := _form_stage(field_name, code, collect, review):
            stage_rows.append(row)
    if stage_rows:
        details["job_plan"] = stage_rows

    onboarding = {}
    onboarding_items = []
    onboarding_notes = []
    for item in observations:
        if item.field in {"materials", "onboarding_timeline", "onboarding_notes"}:
            evidence.setdefault("onboarding", []).append(quote(item))
            if item.field == "materials":
                onboarding_items.extend(_ordered_items(item.value))
            else:
                label = "时间节点：" if item.field == "onboarding_timeline" else ""
                onboarding_notes.extend(f"{label}{entry}" for entry in _ordered_items(item.value))
    if onboarding_items:
        onboarding["items"] = list(dict.fromkeys(onboarding_items))[:100]
    if onboarding_notes:
        onboarding["notes"] = _profile_text("\n".join(dict.fromkeys(onboarding_notes)))
    if item := collect("need_offer"):
        value = _enum_value(item.value, _ACCEPTANCE)
        if value in (0, 1):
            onboarding["need_offer"] = value
        else:
            review("need_offer")
    if onboarding:
        details["job_onboarding"] = [onboarding]

    interview_rounds = []
    for key in tuple(by_field):
        if not re.fullmatch(r"interview_[0-9]+", key) or not (item := collect(key)):
            continue
        number = int(key.removeprefix("interview_"))
        if not number:
            review(key, "面试轮次须从 1 起。")
            continue
        if not (notes := _profile_text(item.value)):
            continue
        row = {"round_no": number, "notes": notes}
        text = _compact(notes)
        modes = {
            int(code) for marker, code in _INTERVIEW_MODES.items() if marker in text
        }
        if len(modes) == 1:
            row["mode"] = modes.pop()
        elif len(modes) > 1:
            review(key, "面试方式不唯一，请核对。")
        if re.search(r"当天反馈|当日反馈", text):
            row["feedback_days"] = 0
        elif feedback := re.search(r"([0-9]{1,4})[天日](?:内)?反馈", text):
            row["feedback_days"] = int(feedback[1])
        interview_rounds.append(row)
    form_rounds = {}
    round_contacts = {}
    for key in tuple(by_field):
        if not key.startswith("form_interview_") or not (item := collect(key)):
            continue
        number, field_name = key.removeprefix("form_interview_").split("_", 1)
        round_no = int(number)
        row = form_rounds.setdefault(round_no, {"round_no": round_no})
        if field_name == "mode":
            text = _compact(item.value).removesuffix("面试")
            if mode := _INTERVIEW_MODES.get(text):
                row["mode"] = int(mode)
            elif value := _profile_text(item.value, 300):
                row["notes"] = f"面试形式：{value}"
        elif field_name == "feedback":
            text = _compact(item.value)
            if text in {"当天", "当日", "立即", "当天反馈", "当日反馈"}:
                row["feedback_days"] = 0
            elif match := re.fullmatch(r"([0-9]{1,4})(?:天|日)(?:内)?(?:反馈)?", text):
                row["feedback_days"] = int(match[1])
            elif text and (value := _profile_text(item.value)):
                row["notes"] = "\n".join(
                    filter(None, (row.get("notes"), f"反馈周期：{value}"))
                )
        elif field_name == "notes":
            if value := _profile_text(item.value):
                row["notes"] = _profile_text(
                    "\n".join(filter(None, (row.get("notes"), value)))
                )
        elif field_name == "contact_name":
            if names := _terms(item.value, _SPLIT_ITEMS, 10, 128, unique=True):
                round_contacts[round_no] = names
        else:
            limit = {
                "interviewer_role": 128,
                "schedule_text": 300,
                "location_text": 300,
            }.get(field_name)
            set_text(field_name, item, limit, row)
    interview_rounds = {row["round_no"]: row for row in interview_rounds}
    for number, illustrated in form_rounds.items():
        interview_rounds[number] = {**interview_rounds.get(number, {}), **illustrated}
    if (item := collect("interview_process")) and (text := _profile_text(item.value)):
        interview_rounds[0] = {"round_no": 0, "process_summary": text}
    if interview_rounds:
        details["job_interview"] = [
            interview_rounds[number] for number in sorted(interview_rounds)
        ]

    public_contacts: dict[int, dict] = {}
    for item in observations:
        prefix = "form_client_contact_"
        if item.field.startswith(prefix):
            name = item.field.removeprefix(prefix)
            values = public_contacts.setdefault(item.line, {"contact_type": 1})
            set_text(name, item, 500 if name == "notes" else 128, values)
    contacts = [row for row in public_contacts.values() if row.get("name")]
    if item := collect("contact_name"):
        contact = {"contact_type": 3}
        set_text("name", item, 128, contact)
        for key, field, limit in (
            ("contact_department", "department", 128),
            ("contact_role", "role_name", 128),
            ("contact_notes", "notes", 500),
        ):
            set_text(field, collect(key), limit, contact)
        if contact.get("name"):
            contacts.append(contact)
    for round_no, names in sorted(round_contacts.items()):
        contacts.extend(
            {
                "contact_type": 2,
                "interview_round_no": round_no,
                "name": name,
                "role_name": form_rounds[round_no].get("interviewer_role"),
            }
            for name in names
        )
    if contacts:
        if len(contacts) > 100:
            review("recruiting_contacts", "只生成前 100 个联系人，请对照原文核对。")
        details["job_contact"] = [
            {"sort_order": index, **row} for index, row in enumerate(contacts[:100], 1)
        ]

    if not profile.get("title"):
        finding("TITLE_REQUIRED", "title", "未找到唯一、明确的岗位名称。")
        quality = JobQualityStatus.BLOCKED
    else:
        quality = JobQualityStatus.PASSED
    parsed = {
        "profile": _json_safe(profile),
        "details": _json_safe(details),
        "recruiting": recruiting,
        "evidence": evidence,
        "unknownFields": [quote(item) for item in by_field[""][:100]],
        "locator": dict(document.locator),
    }
    return ParsedJob(
        profile,
        details,
        {
            "raw_text": structure_text,
            "parsed_json": parsed,
            "field_confidence": confidence,
            "quality_status": int(quality),
            "quality_findings": findings,
        },
        recruiting,
    )
