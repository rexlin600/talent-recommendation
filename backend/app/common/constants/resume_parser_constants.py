"""Format signatures and validation limits for resume extraction and mapping."""

import re

MAX_TEXT = 120_000
MAX_MARKUP = 8 * 1024 * 1024
MAX_MIME = 24 * 1024 * 1024
PDF_WATERMARK = re.compile(r"(?=.*[A-Za-z])(?=.*\d)[A-Za-z0-9_-]{32,}~{0,2}")
MAX_PIXELS = 28_000_000
MAX_VISION_IMAGE = 6 * 1024 * 1024
LOCAL_VERSION = "resume-local-v19"
CLOUD_PROMPT_REVISION = "+archive-v6"
STRUCTURED_PROFILE_PARSER_VERSION = "resume-structured-v1"
IMAGE_SUFFIXES = {"jpg", "jpeg", "png", "gif", "bmp"}
IMAGE_ENCODING_NOTICE = "图片扩展名与实际编码不同，已按照识别到的图片格式解析。"
WORK_SECTION_HEADINGS = {
    "工作经历": "work",
    "工作经验": "work",
    "工作/实习经历": "work",
    "实习经历": "internship",
    "实习经验": "internship",
    "实践经历": "practice",
    "社会实践": "practice",
    "社会实践经历": "practice",
    "校园经历": "practice",
    "校内经历": "practice",
    "校园实践": "practice",
    "校内实践": "practice",
    "志愿服务经历": "practice",
}
SUPPLEMENTAL_WORK_LABEL = re.compile(
    rf"^(?P<heading>{'|'.join(re.escape(heading) for heading, scope in WORK_SECTION_HEADINGS.items() if scope != 'work')})\s*:\s*(?P<body>\S.*)$"
)
ARCHIVE = b"PK\x03\x04"
OLE = b"\xd0\xcf\x11\xe0\xa1\xb1\x1a\xe1"
HTML_SIGNATURE = re.compile(
    r"<(?:!doctype\s+html|html|body|head|table|div|p|meta|h1)\b", re.IGNORECASE
)
XML_SIGNATURE = re.compile(
    r"^\s*(?:<\?xml\b|<[a-z_][\w.:\-]*(?:\s+[\w:.-]+\s*=|\s*/?>))", re.IGNORECASE
)
DECLARED_CHARSET = re.compile(
    rb'(?:charset|encoding)\s*=\s*["\']?([A-Za-z0-9_.-]{2,32})', re.IGNORECASE
)
TEXT_SUFFIXES = {"txt", "md", "markdown"}
HTML_SUFFIXES = {"html", "htm"}
EMAIL_SUFFIXES = {"mht", "mhtml", "eml"}
OLE_SUFFIXES = {"doc", "xls", "ppt", "msg"}
ZIP_SUFFIXES = {
    "xlsx",
    "pptx",
    "odt",
    "ott",
    "odg",
    "otg",
    "odp",
    "otp",
    "ods",
    "ots",
    "odf",
    "sxc",
    "sxd",
    "sxi",
    "sxw",
    "sxg",
    "stc",
    "sti",
    "stw",
}
LEGACY_SUFFIXES = {"wks", "sam", "dox", "stm", "wpd", "wpf", "ws", "wri", "mbx"}
BLOCKS = {
    "address",
    "article",
    "aside",
    "blockquote",
    "br",
    "dd",
    "div",
    "dl",
    "dt",
    "fieldset",
    "figcaption",
    "footer",
    "form",
    "h1",
    "h2",
    "h3",
    "h4",
    "h5",
    "h6",
    "header",
    "hr",
    "li",
    "main",
    "nav",
    "ol",
    "p",
    "pre",
    "section",
    "table",
    "tr",
    "ul",
}
EMAIL_HINT = re.compile(
    rb"(?im)^(?:MIME-Version:[^\r\n]*|Content-Type:\s*multipart/[^\r\n]*|From:[^\r\n]*)",
)
NO_MARKUP = re.compile(r"[\x00-\x08\x0b\x0c\x0e-\x1f\x7f\ud800-\udfff]")
DATE = re.compile(r"^(\d{4})(?:[年./-](\d{1,2})(?:[月./-](\d{1,2})日?)?月?)?年?$")
SALARY = re.compile(
    r"(?i)(\d+(?:\.\d+)?)\s*([k千w万]?)"
    r"(?:\s*[-~—–至到]\s*(\d+(?:\.\d+)?)\s*([k千w万]?))?"
)
SALARY_MONTHS = re.compile(r"(?i)[·x×*]\s*(\d{1,2})\s*(?:薪|个月|月)")
CLEAN_EVIDENCE_PATH = re.compile(r"^[A-Za-z][A-Za-z0-9_.]{0,159}$")
DO_NOT_PREDICT = {
    "schoolId",
    "companyId",
    "certificateId",
    "currentCityCode",
    "ethnicityCode",
    "majorConceptCode",
    "conceptCode",
    "expectedPositionConceptCode",
    "expectedIndustryConceptCode",
    "expectedFunctionConceptCode",
    "positionConceptCode",
    "industryConceptCode",
    "functionConceptCode",
    "workStartYearInferred",
    "totalWorkMonths",
    "workDurationYears",
    "archiveProficiencyCode",
    "fileId",
    "reportedAge",
}
REVIEW_INVALID_CONTACT = "部分联系方式格式无效，已跳过，请核对原件。"
REVIEW_UNSUPPORTED_FIELDS = "模型返回了不适用的字段，已跳过。"
CONTACT_TYPE = {"phone": 1, "email": 2, "wechat": 3}
EDUCATION = {
    "高中": 1,
    "中专": 1,
    "中技": 1,
    "中专/中技": 1,
    "技校": 1,
    "大专": 2,
    "专科": 2,
    "本科": 3,
    "硕士": 4,
    "博士": 5,
    "其他": 6,
}
LABELS = {
    "name": ("姓名", "候选人姓名", "name"),
    "gender": ("性别", "gender"),
    "ethnicity": ("民族",),
    "birthday": ("出生年月", "出生日期", "生日"),
    "native_place": ("籍贯", "籍贯所在地"),
    "political_status": ("政治面貌", "政治身份"),
    "city": (
        "现居住地",
        "现居地",
        "目前所在地",
        "目前城市",
        "所在地",
        "现居住",
        "居住地",
        "当前城市",
        "现居",
        "current location",
        "current residence",
        "current city",
    ),
    "work_year": (
        "首次工作年份",
        "开始工作年份",
        "首次工作年月",
        "开始工作年月",
        "首次工作时间",
        "开始工作时间",
        "参加工作时间",
    ),
    "phone": (
        "电话号码",
        "手机号码",
        "联系电话",
        "移动电话",
        "手机号",
        "手机",
        "电话",
        "mobile",
        "phone",
    ),
    "email": ("电子邮件", "电子邮箱", "邮箱", "e-mail", "email"),
    "wechat": ("微信号", "微信", "wechat"),
    "school": ("毕业院校", "毕业学校", "院校", "学校"),
    "major": ("所学专业", "专业"),
    "education_level": ("最高学历", "学历", "文化程度"),
    "degree": ("学位", "degree"),
    "coursework": ("主修课程", "核心课程", "主要课程", "相关课程"),
    "education_activities": (
        "在校活动",
        "校园活动",
        "校园经历",
        "校内实践",
        "学习与校园经历",
    ),
    "company": (
        "最近公司",
        "所在公司",
        "任职公司",
        "工作单位",
        "公司名称",
        "公司",
        "单位",
    ),
    "position": (
        "目前职位",
        "最近职位",
        "任职职位",
        "现任职位",
        "职位名称",
        "岗位名称",
        "职位",
        "岗位",
    ),
    "department": ("所在部门", "部门"),
    "work_role": ("工作角色", "任职角色", "角色"),
    "work_team_size": ("团队规模", "团队人数", "团队成员数", "管理人数"),
    "industry": ("所在行业", "公司行业", "所属行业", "行业"),
    "function": ("工作职能", "岗位职能", "职能"),
    "work_city": ("工作城市", "任职城市"),
    "employment_type": ("雇佣类型", "任职类型", "用工性质"),
    "project_company": ("项目公司", "项目所属公司"),
    "project_position": ("项目职位", "项目岗位"),
    "project_industry": ("项目行业",),
    "project_function": ("项目职能",),
    "project_responsibilities": ("项目职责",),
    "project_achievements": ("项目成果", "项目业绩"),
    "expected_function": ("期望职能", "意向职能"),
    "expected_job_type": ("期望工作性质", "求职类型", "意向工作性质"),
    "intent_notice": (
        "到岗时间",
        "到岗周期",
        "到岗所需天数",
        "可到岗时间",
        "最早到岗时间",
    ),
    "intent_available_on": (
        "到岗日期",
        "可到岗日期",
        "最早到岗日期",
        "预计到岗日期",
        "可入职日期",
    ),
    "intent_reported_on": ("求职意向日期", "求职意向披露日期", "意向披露日期"),
    "intent_work_arrangement": ("期望工作安排", "意向工作安排", "工作安排", "工作方式"),
    "intent_travel": (
        "出差意愿",
        "是否接受出差",
        "接受出差",
        "是否可出差",
        "能否出差",
        "每月可出差天数",
        "每月最多可出差天数",
        "每月最多出差天数",
        "willing to travel",
        "willingness to travel",
        "max travel days per month",
    ),
    "intent_preference_note": (
        "求职偏好",
        "求职限制",
        "求职备注",
        "意向偏好",
        "意向限制",
        "意向备注",
    ),
    "primary_intent": ("是否主要意向", "主要意向", "是否主意向"),
    "education_mode": ("就读形式", "学习形式", "学习方式", "培养方式"),
    "education_admission": ("招生方式", "招生类型", "录取方式", "入学方式"),
    "responsibilities": ("岗位职责", "工作职责", "职责"),
    "work_content": ("工作内容",),
    "work_achievements": ("业绩成果", "工作成果", "工作业绩"),
    "work_period": ("工作时间", "任职时间", "在职时间"),
    "education_period": ("在校时间", "就读时间", "学习时间"),
    "project": ("项目名称", "项目"),
    "project_content": ("项目描述", "项目内容"),
    "project_role": ("项目角色",),
    "project_period": ("项目时间",),
    "project_stack": ("项目技术栈", "技术栈"),
    "expected_title": (
        "期望职位",
        "期望岗位",
        "目标职位",
        "求职职位",
        "求职意向",
        "求职目标",
        "求职",
    ),
    "expected_city": ("期望城市", "期望地点", "意向城市", "工作地点"),
    "expected_industry": ("期望行业", "意向行业"),
    "salary": ("期望薪资", "期望工资", "薪资要求", "期望月薪", "期望年薪"),
    "certificate": ("资格证书", "证书名称", "证书", "资质"),
    "award": ("所获荣誉", "获奖情况", "奖项", "荣誉"),
    "language": ("语言能力", "外语水平", "外语", "语言"),
    "skill": ("专业技能", "职业技能", "技能"),
    "tool": ("软件工具", "开发工具", "工具"),
    "strengths": ("个人优势", "优点"),
    "evaluation_summary": (
        "自我评价及总结",
        "自我评价",
        "自我介绍",
        "个人评价",
        "个人总结",
    ),
    "weaknesses": ("缺点",),
    "specialties": ("特长",),
    "hobbies": ("兴趣爱好", "兴趣", "爱好"),
    "link": ("个人主页", "作品集", "GitHub", "个人网站"),
}
ALIAS = {alias.casefold(): key for key, aliases in LABELS.items() for alias in aliases}


def labelled_pattern(aliases):
    tokens = "|".join(
        r"[ \t]*".join(map(re.escape, alias))
        if all(ord(c) >= 0x3400 for c in alias)
        else re.escape(alias)
        for alias in sorted(aliases, key=len, reverse=True)
    )
    return re.compile(r"(?i)(?P<label>" + tokens + r")(?:[ \t]*:[ \t]*|\t+| {2,})")


WECHAT = re.compile(r"^[A-Za-z0-9_-]{5,64}$")
URL = re.compile(r"(?i)^https?://[^\s]+$")
REVIEW_MISSING = "字段信息不足，请核对原件并补录。"
REVIEW_PROOF = "部分字段未通过原文证据校验，请人工核对。"
REVIEW_FALLBACK = "模型未能生成完整档案，已保留原文中可核对的资料。"
REVIEW_HEADER = "姓名由页首排版识别，请对照原件核对姓名和联系方式。"
REVIEW_FILENAME = "文件名与原文中的姓名可能不一致，请核对简历归属。"
FAILURES = {
    "ORIGINAL_MISSING": "简历原件不存在。",
    "UNSUPPORTED_FORMAT": "无法识别或当前不支持此文件格式。请核对后更换文件。",
    "CLOUD_REQUIRED": "该文件需通过百炼提取正文，请启用简历云解析后重试。",
    "FILE_DAMAGED": "文件无法读取或容器已经损坏。请重新获取原件。",
    "FILE_ENCRYPTED": "文件受加密保护。请上传可读取的副本。",
    "FILE_LIMIT": "文件内容超过解析资源上限，请拆分后重新接入。",
    "NOT_RESUME": "无效简历，原件内容被识别为非简历文件。",
    "NO_PROFILE": "无效简历，未提取到可用的简历内容。",
    "TEXT_EMPTY": "原件未提取到可用内容，请核对原件。",
    "STRUCTURE_INVALID": "结构化字段或证据校验失败，请重试解析或人工补录。",
}
ENUM_PROOF = {
    "genderCode": {1: ("男", "male"), 2: ("女", "female"), 3: ("其他",)},
    "educationLevel": {
        code: tuple(name for name, level in EDUCATION.items() if level == code)
        for code in range(1, 7)
    },
    "expectedJobType": {1: ("全职",), 2: ("兼职",), 3: ("实习",), 4: ("不限",)},
    "employmentType": {
        1: ("全职",),
        2: ("兼职",),
        3: ("实习",),
        4: ("外包", "派遣"),
        5: ("自由职业",),
    },
    "skillType": {1: ("技能", "技术"), 2: ("工具", "软件")},
    "proficiencyCode": {
        1: ("入门", "初级", "了解", "基础"),
        2: ("掌握", "熟悉"),
        3: ("熟练",),
        4: ("精通", "专业级"),
        5: ("专家",),
    },
    "linkType": {
        1: ("主页", "个人网站"),
        2: ("github",),
        3: ("作品集",),
        4: ("论文", "专利"),
        5: ("链接",),
    },
}
