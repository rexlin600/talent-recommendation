"""Worksheet layout and file formats used by resume exports."""

import re

XLSX_MEDIA_TYPE = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
EXPORT_ZIP_COMPRESSION_LEVEL = 3
INVALID_CELL_CHARS = re.compile(r"[\x00-\x08\x0B\x0C\x0E-\x1F]")
RESUME_WORKSHEETS = {
    "basic": ("基本信息", "Basic"),
    "contacts": ("联系方式", "Contact"),
    "education": ("教育经历", "Education"),
    "intents": ("求职意向", "Intent"),
    "work": ("工作经历", "Work"),
    "projects": ("项目经历", "Project"),
    "certificates": ("证书", "Certificate"),
    "awards": ("荣誉", "Award"),
    "languages": ("语言", "Language"),
    "skills": ("技能", "Skill"),
    "evaluation": ("自我评价", "Evaluation"),
    "links": ("链接", "Link"),
}
