"""Distinguish a school / major / degree disclosure from an actual campus job."""

import re

from app.common.constants.resume_parser_constants import EDUCATION
from app.common.util.resume_text_util import resume_compact_key, resume_text

_SCHOOL = re.compile(
    r"(?:大学|学院|学校|中学|高中|职校|技校|University|College|School)$", re.IGNORECASE
)
_LEVEL = "|".join(re.escape(key) for key in EDUCATION if key != "其他")
_MAJOR = re.compile(
    rf"^(?:专业\s*[:：]\s*)?(?P<major>[\w &+·./-]{{2,80}}?)"
    rf"(?:\s*[|·/(,-]\s*|\s+)(?:学历\s*:\s*)?(?P<level>{_LEVEL}|学士|硕士研究生|博士研究生)\)?$"
)
_JOB = re.compile(
    r"教师|老师|讲师|助教|教授|实习生|辅导员|研究员|研究助理|教练|顾问|助理|招生专员|"
    r"工程师|主管|负责人|校长|管理员|秘书|经理|主任|馆员|实验员|学徒|教务员|职员|"
    r"博士后|在职|任职|兼职|全职|实习|任课|teacher|professor|intern\b|assistant",
    re.IGNORECASE,
)


def major_level(value):
    return _MAJOR.fullmatch(resume_text(value or "").strip())


def study_header(company, title, schools=(), majors=()):
    employer = resume_compact_key(company or "")
    role = resume_compact_key(title or "")
    campus = bool(employer and (_SCHOOL.search(employer) or employer in schools))
    if not campus and employer:
        return False
    if _JOB.search(role):
        return False
    if degree := major_level(title):
        return campus or resume_compact_key(degree["major"]) in majors or "|" in role
    if role and role in majors and (campus or not employer):
        return True
    return campus and (
        role in EDUCATION
        or role in {"学士", "在读", "本科生", "硕士研究生", "博士研究生", "学生"}
        or role.startswith(("专业:", "主修:", "学历:"))
        or (not role and employer in schools)
    )


def education_misreads(work, education):
    """Return original row indices. Never treat the employer suffix as proof by itself."""

    def value(row, field):
        if not isinstance(row, dict):
            return getattr(row, field, None)
        result = row.get(
            field, row.get(re.sub(r"_(\w)", lambda m: m[1].upper(), field))
        )
        return result if isinstance(result, str) or field == "employment_type" else None

    schools = {
        resume_compact_key(s) for e in education if (s := value(e, "school_name"))
    }
    majors = {resume_compact_key(s) for e in education if (s := value(e, "major_name"))}
    return {
        i
        for i, row in enumerate(work)
        if not any(
            value(row, k)
            for k in (
                "employment_type",
                "department_name",
                "role_name",
                "responsibilities",
                "work_content",
                "work_achievements",
            )
        )
        and study_header(
            value(row, "company_name"), value(row, "position_title"), schools, majors
        )
    }
