"""Identify labeled fields and retain their source rows and lines."""

import re
from dataclasses import dataclass

from app.common.constants.job_constants import MAX_JOB_TEXT
from app.services.job.document import JobDocument, normalized_label

FIELD_ALIASES = {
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
    "position_requirement": (
        "职位经验要求",
        "岗位经验要求",
        "职能经验要求",
        "从事岗位要求",
    ),
    "current_location_requirement": (
        "现居城市",
        "现居地要求",
        "当前居住地",
        "常驻城市",
    ),
    "age_requirement": ("年龄", "年龄要求", "年龄范围", "年龄区间"),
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
    for field_name, labels in FIELD_ALIASES.items()
    for label in (field_name, *labels)
}


QUALIFICATION_LABELS = {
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
    "current_location_requirement": "现居地要求",
    "age_requirement": "年龄要求",
    "gender_requirement": "性别要求",
    "political_requirement": "政治面貌要求",
}

SCHEDULE_FIELDS = ("schedule_text", "break_text", "rest_text")

FORM_CONTACT_FIELDS = {
    "客户负责人/姓名": "name",
    "客户负责人/需求部门": "department",
    "客户负责人/岗位角色": "role_name",
    "客户负责人/备注": "notes",
}

MULTILINE_FIELDS = {
    "summary_text",
    "responsibilities",
    "job_notes",
    "introduction",
    "headcount_change_note",
    *SCHEDULE_FIELDS,
    "salary_notes",
    "benefit_notes",
    *QUALIFICATION_LABELS,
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


_TITLE_HINT = re.compile(
    r"工程师|架构师|设计师|会计|客服|顾问|主管|经理|专员|助理|销售|运营|分析师|开发|管理岗|实习生|"
    r"(?i:\b(?:engineer|designer|analyst|manager|assistant|developer|intern)\b)"
)


_SCHEDULE_PROSE = re.compile(
    r"(?:上班|下班|上下班|工作时间|排班).{0,12}\d|\d.{0,12}(?:上班|下班)"
)

_TEXT_LABEL = re.compile(r"^([^:：\t]{1,36})(?:[:：]|\t+)\s*(.*)$")

_INTERVIEW_LABEL = re.compile(r"(?:第)?([0-9]{1,3}|[一二三])轮面试|初试|复试|终试")

_INTERVIEW_ROUND_NUMBERS = {"初试": 1, "复试": 2, "终试": 3, "一": 1, "二": 2, "三": 3}

_FORM_ROW_LABEL = re.compile(r"^(.*) \[第 ([1-9][0-9]*) 行\]$")

_FORM_INTERVIEW_LABEL = re.compile(r"^第([1-9][0-9]{0,2})轮面试/(.*)$")

FORM_INTERVIEW_FIELDS = {
    "面试形式": "mode",
    "面试官": "contact_name",
    "面试官角色": "interviewer_role",
    "面试时间": "schedule_text",
    "面试地点": "location_text",
    "携带材料": "materials",
    "反馈周期": "feedback",
    "路线指引": "notes",
}

FORM_STAGE_FIELDS = {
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


@dataclass(frozen=True)
class Observation:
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
    if label in FORM_CONTACT_FIELDS:
        return "form_client_contact_" + FORM_CONTACT_FIELDS[label]
    if (match := _FORM_INTERVIEW_LABEL.fullmatch(label)) and (
        field_name := FORM_INTERVIEW_FIELDS.get(match[2])
    ):
        return f"form_interview_{match[1]}_{field_name}"
    if label in FORM_STAGE_FIELDS:
        return FORM_STAGE_FIELDS[label]
    return _label_field(label)


def extract_observations(
    document: JobDocument, structure_text: str
) -> list[Observation]:
    if document.fields:
        observations = []
        detail_form = document.locator.get("layout") == "detail-form"
        for label, value in document.fields.items():
            if value is None or not str(value).strip():
                continue
            if detail_form and (match := _FORM_ROW_LABEL.fullmatch(label)):
                observations.append(
                    Observation(
                        _form_field(match[1]), match[1], str(value), int(match[2])
                    )
                )
            else:
                observations.append(
                    Observation(_label_field(label), label, str(value).strip())
                )
        return observations
    observations = []
    active: tuple[str, str, int] | None = None
    parts: list[str] = []

    def flush() -> None:
        nonlocal active
        if active and parts:
            field_name, label, line = active
            observations.append(Observation(field_name, label, "\n".join(parts), line))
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
            or active[0] in MULTILINE_FIELDS
            and match is None
        ):
            parts.append(value)
        elif not match and re.search(_SCHEDULE_PROSE, value):
            flush()
            observations.append(
                Observation("schedule_text", "", value, number, inferred=True)
            )
        elif match and not re.match(r"^\s*(?:[-*•]\s+|\d+[.、]\s*)", original):
            flush()
            observations.append(Observation("", label, match[2].strip(), number))
        elif active and (not parts or active[0] in MULTILINE_FIELDS):
            parts.append(value)
        else:
            flush()
            observations.append(Observation("", "", value, number))
    flush()
    if not any(item.field == "title" for item in observations) and observations:
        first = observations[0]
        if (
            not first.label
            and len(first.value) <= 60
            and _TITLE_HINT.search(first.value)
            and re.search(r"[！!？?。；;，,]", first.value) is None
        ):
            observations[0] = Observation(
                "title", "", first.value, first.line, inferred=True
            )
    return observations


def structure_text(document: JobDocument) -> str:
    text = document.raw_text
    if len(text) <= MAX_JOB_TEXT:
        return text
    limit = text[:MAX_JOB_TEXT]
    return limit if text[MAX_JOB_TEXT] == "\n" else limit.rpartition("\n")[0]
