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
]

PARSER_VERSION = "job-local-v4"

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
        "甲方/用人方",
        "企业名称",
        "company",
    ),
    "summary_text": ("岗位简介", "职位简介", "岗位描述", "职位描述", "JD", "summary"),
    "job_category_path": ("职位类型", "岗位类型", "职位分类", "岗位分类"),
    "position_coefficient": ("职位系数", "岗位系数"),
    "performance_coefficient": ("绩效系数",),
    "job_notes": ("职位备注", "岗位备注"),
    "keywords": ("职位关键词", "岗位关键词"),
    "project_name": ("所属项目", "项目名称"),
    "customer_name": ("客户", "客户名称", "岗位客户", "职位客户"),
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
        "工作内容",
        "职位职责",
        "职责",
        "responsibilities",
    ),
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
    "schedule_text": ("工作时间", "排班", "工作排班", "工作时间及排班"),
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
    "bonus_notes": ("加分项", "优先条件"),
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
    "company_name": 192,
    "summary_text": None,
    "responsibilities": None,
    "job_notes": 16000,
    "salary_notes": None,
    "benefit_notes": None,
}
_QUALIFICATION_TEXT = ("related_experience", "other_requirements", "bonus_notes")
_CLIENT_FIELDS = {
    "project_name": 192,
    "customer_name": 192,
    "group_tag": 128,
    "store_info": 256,
    "introduction": 16000,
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
    *_QUALIFICATION_TEXT,
    "probation",
    "trial",
    "training",
    "materials",
    "onboarding_notes",
}
_UNRESTRICTED = {"不限", "无要求", "不限制", "未要求", "无", "none", "any", "n/a"}
_EXPERIENCE_UNRESTRICTED = {
    "经验不限",
    "工作经验不限",
    "工作年限不限",
    "无经验要求",
    "无工作经验要求",
}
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
_EDUCATION = {
    1: (
        "高中及以下",
        "高中",
        "高中中专",
        "职高",
        "中专",
        "中技",
        "技校",
        "初中",
        "小学",
        "highschool",
    ),
    2: ("大专", "专科", "associate"),
    3: ("大学本科", "本科", "学士", "bachelor"),
    4: ("硕士", "研究生", "master"),
    5: ("博士", "phd", "doctorate"),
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
_REQUIREMENT_TYPES = {
    "skill": 1,
    "required_skill": 1,
    "tool": 2,
    "language": 4,
    "certificate": 5,
    "major": 9,
}
_DEMOGRAPHIC_OR_CONTACT = re.compile(
    r"年龄|性别|出生日期|年龄段|民族要求|男女不限|(?:男|女)性?优先|(?:限|招|需)(?:男|女)性?|"
    r"(?<![a-z\d])\d{1,3}\s*周?岁|仅(?:限|招)(?:男|女)|"
    r"联系方式|联系(?:人|电话|手机|邮箱)|(?:手机|微信)号|"
    r"(?<!\d)(?:\+86[ -]?)?1[3-9]\d{9}(?!\d)|"
    r"(?i:\b(?:age|gender|phone|wechat|e-mail|email)\s*[:：]|"
    r"\bage(?:d)?\s+\d|\b(?:male|female|men|women)\s+(?:only|preferred))"
)
_TITLE_HINT = re.compile(
    r"工程师|架构师|设计师|会计|客服|顾问|主管|经理|专员|助理|销售|运营|分析师|开发|管理岗|实习生|"
    r"(?i:\b(?:engineer|designer|analyst|manager|assistant|developer|intern)\b)"
)
_SPLIT_ITEMS = re.compile(r"[、，,；;\n]+")
_CATEGORY_SEPARATORS = re.compile(r"[/＞>»→]+")
_CLOCK = re.compile(
    r"(?<![\d:])(?:[01]?\d|2[0-3])(?::[0-5]\d|点(?:[0-5]\d分)?)(?![\d:])"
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
        if match and not re.match(r"^\s*(?:[-*•]\s+|\d+[.、]\s*)", original):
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
    # Keep independently written clauses and exclude sensitive qualifications or contact text.
    if _DEMOGRAPHIC_OR_CONTACT.search(value):
        values = re.split(r"[\n；;。]+", value)
        value = "；".join(
            part.strip() for part in values if not _DEMOGRAPHIC_OR_CONTACT.search(part)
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


def _clock_time(value: str) -> time | None:
    value = _compact(value)
    if not _CLOCK.fullmatch(value):
        return None
    hour, _, minute = value.replace("点", ":").removesuffix("分").partition(":")
    return time(int(hour), int(minute or 0))


def _work_interval(value: str) -> dict:
    value = _compact(value)
    times = list(_CLOCK.finditer(value))
    if len(times) != 2:
        return {}
    start, end = times
    if not re.fullmatch(_RANGE, value[start.end() : end.start()]):
        return {}
    return {"start_time": _clock_time(start[0]), "end_time": _clock_time(end[0])}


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


def _experience(value: str) -> dict | None:
    text = _compact(value)
    if text in _UNRESTRICTED | _EXPERIENCE_UNRESTRICTED:
        return {}
    text = re.sub(r"(?:工作经验|相关经验|工作经历|经验)$", "", text)
    text = text.replace("半年", "0.5年")
    text = _script_numbers(text)
    match = re.fullmatch(
        rf"(至少|不少于|不低于|至多|不超过)?({_NUMBER})(年|个月|月)?(?:{_RANGE}({_NUMBER})(年|个月|月)?)?(以上|以下|起|\+)?",
        text,
    )
    if not match:
        return None
    prefix, start, start_unit, end, end_unit, bound = match.groups()
    if end and (prefix or bound) or prefix and bound:
        return None
    if start_unit and end_unit and start_unit != end_unit:
        return None
    unit = start_unit or end_unit
    if not unit and end:
        unit = "年"
    first = _scaled_number(
        str(Decimal(start) / (12 if unit in {"月", "个月"} else 1)), "999.9", ".1"
    )
    last = (
        _scaled_number(
            str(Decimal(end) / (12 if unit in {"月", "个月"} else 1)), "999.9", ".1"
        )
        if end
        else None
    )
    if first is None or end and (last is None or last < first):
        return None
    if prefix in {"至多", "不超过"} or bound == "以下":
        return {"work_years_max": first}
    if last is not None:
        return {"work_years_min": first, "work_years_max": last}
    return {"work_years_min": first}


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


def _form_work_locations(items: list[_Observation]) -> tuple[list[dict], str | None]:
    rows = []
    cities = set()
    for item in items:
        province, city, district, address = (item.value.split("\t") + [""] * 4)[:4]
        city = _profile_text(city, 128)
        display = _profile_text(
            " ".join(dict.fromkeys(filter(None, (province, city, district)))), 300
        )
        address = _profile_text(address, 300)
        if display or address:
            row = {"sort_order": len(rows) + 1, "location_text": display or address}
            if address and display:
                row["address_detail"] = address
            rows.append(row)
            cities.add(city)
    return rows, next(iter(cities)) if len(cities) == 1 else None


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
            "label": item.label,
            "locator": document.evidence_location(item.line),
        }

    def collect(field_name: str) -> _Observation | None:
        candidates = by_field[field_name]
        if not candidates:
            return None
        evidence[field_name] = [quote(item) for item in candidates[:10]]
        comparable = {_compact(item.value) for item in candidates}
        if (
            len(comparable) > 1
            and field_name in _MULTILINE | {"keywords", "work_location", "compensation"}
            and all(item.evidence_quote is not None for item in candidates)
        ):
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
    client = {}
    for field_name, maximum in _CLIENT_FIELDS.items():
        item = collect(field_name)
        if item is None and not by_field[field_name]:
            item = collect("project_fallback_" + field_name)
        set_text(field_name, item, maximum, client)
    for field_name in ("public_display", "display_customer_name"):
        if item := collect(field_name):
            value = _enum_value(item.value, _ACCEPTANCE)
            if value in (0, 1):
                client[field_name] = bool(value)
            else:
                review(field_name)
    if client:
        details["job_client"] = [client]

    schedule = {}
    for field_name in _SCHEDULE_FIELDS:
        set_text(field_name, collect(field_name), 16000, schedule)
    if schedule.get("schedule_text"):
        schedule.update(_work_interval(schedule["schedule_text"]))
    for field_name in ("start_time", "end_time"):
        if item := collect(field_name):
            if value := _clock_time(item.value):
                schedule[field_name] = value
            else:
                review(field_name)
    if schedule:
        details["job_work_schedule"] = [schedule]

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

    if item := collect("job_category_path"):
        employment = _enum_value(item.value, _ENUMS["employment_type"])
        if employment is not None:
            if not by_field["employment_type"]:
                record_profile("employment_type", employment, item)
        elif categories := _terms(item.value, _CATEGORY_SEPARATORS, 8, 128):
            record_profile("job_category_path", categories, item)
    if (item := collect("keywords")) and (
        words := _terms(item.value, _SPLIT_ITEMS, 100, 100, unique=True)
    ):
        record_profile("keywords", words, item)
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
    for label, key in (
        ("compensation", "salary_notes"),
        ("other_benefit_notes", "benefit_notes"),
    ):
        if (item := collect(label)) and (text := _profile_text(item.value)):
            notes = "\n".join(filter(None, (profile.get(key), text)))
            record_profile(key, _profile_text(notes), item)
    if item := collect("experience"):
        values = _experience(item.value)
        if values is None:
            review("experience")
        else:
            for key, value in values.items():
                record_profile(key, value, item)

    for key in (
        "salary_min",
        "salary_max",
        "work_years_min",
        "work_years_max",
        "salary_period",
        "salary_currency",
    ):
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
        elif key.startswith("salary_"):
            if money := re.fullmatch(_MONEY, text):
                value = _money(*money.groups())
        elif (experience := _experience(text)) and len(experience) == 1:
            value = next(iter(experience.values()))
        if value is None:
            review(key)
        elif key in profile and profile[key] != value:
            profile.pop(key, None)
            confidence.pop(key, None)
            review(key, "单独标注的值与原文区间不一致，请核对。")
        else:
            record_profile(key, value, item)

    for lower, upper in (
        ("salary_min", "salary_max"),
        ("work_years_min", "work_years_max"),
    ):
        if lower in profile and upper in profile and profile[lower] > profile[upper]:
            for key in (lower, upper):
                profile.pop(key)
                confidence.pop(key)
            review(lower, "区间下限大于上限，请核对。")
    if item := collect("education_level_min"):
        text = normalized_label(item.value)
        if text not in _UNRESTRICTED:
            text = re.sub(r"^(?:最低要求|最低|至少)", "", text)
            text = re.sub(r"(?:及以上学历|以上学历|及以上|以上|起|学历)$", "", text)
            value = _enum_value(text, _EDUCATION)
            if (
                value is None
                and item.label == "education_level_min"
                and text in ("1", "2", "3", "4", "5")
            ):
                value = int(text)
            if value is None:
                review("education_level_min")
            else:
                record_profile("education_level_min", value, item)

    qualification = {}
    for field_name in _QUALIFICATION_TEXT:
        set_text(field_name, collect(field_name), target=qualification)
    for field_name in (
        "accepts_self_study",
        "accepts_interns",
        "accepts_fresh_graduates",
    ):
        if item := collect(field_name):
            if (value := _enum_value(item.value, _ACCEPTANCE)) is not None:
                qualification[field_name] = value
            else:
                review(field_name)
    if qualification:
        details["job_qualification"] = [qualification]

    city = collect("work_city")
    location = collect("work_location")
    address = collect("address_detail")
    city_code = collect("work_city_code")
    cities = _SPLIT_ITEMS.split(_profile_text(city.value)) if city else []
    if len(cities) == 1 and cities[0] and len(cities[0]) <= 128:
        record_profile("work_city", cities[0], city)
    places = _SPLIT_ITEMS.split(_profile_text(location.value)) if location else cities
    places = list(dict.fromkeys(part.strip() for part in places if part.strip()))
    if address and not places and (place := _profile_text(address.value)):
        places.append(place)
    if places:
        if len(places) > 30:
            review("work_location", "只生成前 30 个地点，请对照原文核对。")
        details["job_work_location"] = [
            {"sort_order": index, "location_text": part[:300]}
            for index, part in enumerate(places[:30], 1)
        ]
        if len(places) == 1 and address:
            set_text("address_detail", address, 300, details["job_work_location"][0])
    if city_code:
        value = _compact(city_code.value)
        if len(places) <= 1 and re.fullmatch(r"[0-9]{6,12}", value):
            record_profile("work_city_code", value, city_code)
            if places:
                details["job_work_location"][0]["city_code"] = value
        else:
            review("work_city_code", "城市编码格式无效或地点不唯一。")
    if work_locations := by_field["form_work_location"]:
        evidence["work_locations"] = [quote(item) for item in work_locations[:30]]
        rows, summary_city = _form_work_locations(work_locations[:30])
        if len(work_locations) > 30:
            review("work_locations", "只生成前 30 个地点，请对照原文核对。")
        if rows:
            details["job_work_location"] = rows
        if summary_city and len(work_locations) <= 30:
            record_profile("work_city", summary_city, work_locations[0])

    requirements = {}
    for field_name, requirement_type in _REQUIREMENT_TYPES.items():
        candidates = by_field[field_name]
        if candidates and all(item.evidence_quote is not None for item in candidates):
            evidence[field_name] = [quote(item) for item in candidates[:10]]
        else:
            item = collect(field_name)
            candidates = [item] if item else []
        for item in candidates:
            for token in _SPLIT_ITEMS.split(item.value):
                label = _profile_text(token, 192)
                if not label or normalized_label(label) in _UNRESTRICTED:
                    continue
                key = (requirement_type, label.casefold())
                requirements[key] = {
                    "requirement_type": requirement_type,
                    "requirement_name": label,
                    "evidence_origin": 1,
                    "evidence_text": _profile_text(item.evidence_quote or token, 1000),
                    "evidence_locator": document.evidence_location(item.line),
                    "is_must_have": int(field_name == "required_skill"),
                }
    if requirements:
        if len(requirements) > 100:
            review("requirements", "只生成前 100 条明确要求，请对照原文核对。")
        details["job_requirement"] = list(requirements.values())[:100]

    compensation = {}
    for field_name in ("compensation", "benefit_notes", "other_benefit_notes"):
        if not (item := collect(field_name)):
            continue
        for token in _SPLIT_ITEMS.split(item.value):
            value = _profile_text(token, 500)
            text = _compact(value)
            if text in {"五险一金", "社保及公积金", "社保和公积金"}:
                codes = (
                    CompensationItem.SOCIAL_INSURANCE,
                    CompensationItem.HOUSING_FUND,
                )
            else:
                codes = tuple(
                    code
                    for code, labels in _COMPENSATION.items()
                    if any(
                        text == label or text.startswith((label + "(", label + ":"))
                        for label in labels
                    )
                )
            for code in codes:
                compensation.setdefault(
                    int(code), {"item_code": int(code), "description": value}
                )
    if compensation:
        details["job_compensation_item"] = list(compensation.values())

    stage_rows = []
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
        details["job_employment_stage"] = stage_rows

    onboarding = {}
    for key in ("materials", "onboarding_notes"):
        set_text(
            "notes" if key == "onboarding_notes" else key,
            collect(key),
            target=onboarding,
        )
    if (item := collect("onboarding_timeline")) and (text := _profile_text(item.value)):
        lines = [f"入职时间节点：{text}", onboarding.get("notes")]
        onboarding["notes"] = _profile_text("\n".join(filter(None, lines)))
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
        if not key.startswith("interview_") or not (item := collect(key)):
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
    if interview_rounds:
        details["job_interview_round"] = [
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
        details["job_recruiting_contact"] = [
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
