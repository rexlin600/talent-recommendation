"""Recover clearly separated resume sections from a document's visual layout."""

import re
from collections import Counter, defaultdict
from collections.abc import Callable
from dataclasses import dataclass
from itertools import pairwise

from app.common.constants.resume_parser_constants import (
    EDUCATION,
    PDF_WATERMARK,
    SUPPLEMENTAL_WORK_LABEL,
    WORK_SECTION_HEADINGS,
)
from app.common.constants.validation_constants import EMAIL_RE, MOBILE_RE
from app.common.util.resume_demographics import (
    MAX_HEADER_LINES,
    gender_from_text,
    reported_age_from_quote,
)
from app.common.util.resume_education_mode import (
    EDUCATION_MODES,
    education_mode_offset,
    education_modes,
    split_education_mode_suffix,
)
from app.common.util.resume_file_util import SourceText
from app.common.util.resume_study import major_level, study_header
from app.common.util.resume_text_util import (
    resume_compact_key,
    resume_lookup_key,
    resume_text,
)
from app.schemas.resume.response import EvidenceItem

_SECTIONS = {
    "基本资料": "basic",
    "基本信息": "basic",
    "个人资料": "basic",
    "个人信息": "basic",
    "联系方式": "contacts",
    "教育经历": "education",
    "学习经历": "education",
    "教育背景": "education",
    "毕业院校": "education",
    **WORK_SECTION_HEADINGS,
    "项目经历": "projects",
    "项目经验": "projects",
    "自我评价": "evaluation",
    "自我评价及总结": "evaluation",
    "个人总结": "evaluation",
    "自我介绍": "evaluation",
    "个人优势": "evaluation",
    "技能": "other",
    "个人技能": "other",
    "专业技能": "other",
    "相关技能": "other",
    "技能与经验": "other",
    "软件工具": "other",
    "工具": "other",
    "技能证书": "other",
    "证书": "other",
    "证书与资质": "other",
    "所获证书": "other",
    "资格证书": "other",
    "获奖经历": "other",
    "荣誉奖项": "other",
    "语言能力": "other",
    "外语水平": "other",
    "求职意向": "intents",
    "求职信息": "intents",
    "职业意向": "intents",
    "外部链接": "other",
    "其他信息": "other",
    "附加信息": "other",
    "兴趣爱好": "other",
}
_PARTIAL_DATE = r"(?:19\d{2}|20\d{2})(?:[./年-]\d{1,2}(?:[./月-]\d{1,2}日?)?月?)?年?"
_DATE_SPAN = (
    rf"{_PARTIAL_DATE}\s*(?:至今|[-~–—至到]\s*(?:{_PARTIAL_DATE}|至今|现在|Present))"
)
_DATES = re.compile(
    rf"^(?P<name>.+?)\s+(?P<dates>{_DATE_SPAN})\s*$",
    re.IGNORECASE,
)
_DATES_FIRST = re.compile(
    rf"^(?P<dates>{_DATE_SPAN})[ \t]+(?P<name>.+)$", re.IGNORECASE
)
_BULLET = re.compile(r"^[\s\uf0b7•·●▪◆○■✔✓*-]+")
_ORGANIZATION = re.compile(
    r"^(.+?(?:股份有限公司|有限责任公司|有限公司|集团|公司|事务所|委员会|医院|银行|研究院|工作室|"
    r"便利店|Inc\.|Ltd\.|LLC))(?=$|[\s(（])",
    re.IGNORECASE,
)
_PAREN = re.compile(r"\(([^()]+)\)")
_SCHOOL = re.compile(r"^(.+?(?:大学|学院|学校|中学))(?=$|\s)")
_EDUCATION_LABEL = re.compile(
    r"^(?P<label>主修课程|核心课程|主要课程|相关课程|在校活动|校园活动|校园经历|校内实践|学习与校园经历"
    r"|毕业院校|学校|学位|学历|就读时间|专业)\s*[:：]\s*(?P<value>.*)$"
)
_COURSE_LABELS = {"主修课程", "核心课程", "主要课程", "相关课程"}
_ACTIVITY_LABELS = {"在校活动", "校园活动", "校园经历", "校内实践", "学习与校园经历"}
_SPECIALTY = re.compile(r"擅[长⻓⻑長](?:于)?[：:\s]*([^，。；！？,.!?:;\n]{2,80})")
_PROFILE_LINE = re.compile(
    r"^(?:姓名|性别|出生日期|出生年月|电话|手机(?:号|号码)?|电子邮箱|邮箱|微信|籍贯|政治面貌)\s*:"
)
_PDF_NAME = re.compile(r"[\u3400-\u9fff]{2,4}(?:·[\u3400-\u9fff]{1,8})?")
_PDF_AGE_GENDER = re.compile(r"(?P<age>\d{1,3}\s*周?岁)\s*(?P<gender>[男女])")
_PDF_PIPE_AGE_GENDER = re.compile(
    r"(?P<gender>[男女])\s*\|\s*(?P<age>\d{1,3}\s*周?岁)(?P<contact>\s+.*)?"
)
_PDF_INLINE_HEADER = re.compile(
    rf"(?P<name>{_PDF_NAME.pattern})\s+(?P<gender>[男女])\s*\|\s*(?P<age>\d{{1,3}}\s*周?岁)"
)
_PDF_PIPE_SUMMARY = re.compile(
    r"^\d{1,2}\s*年工作经验\s*\|[^|]+\|\s*期望(?:薪资|城市)\s*:"
)
_PDF_TITLE_LINE = re.compile(r"^求职意向\s*:\s*\S")
_PDF_INTENT = re.compile(r"^(期望职位|期望地点|期望城市|期望薪资)\s*:?\s*(.+)$")
_PDF_SCHOOL = re.compile(
    rf"(?P<school>.+?(?:大学|学院|学校|中学|高中|[一二三四五六七八九十]中))"
    rf"\s*(?P<major>[^:·]{{1,192}}?)\s*·\s*(?P<level>{'|'.join(EDUCATION)})$"
)
_PDF_COMPANY = re.compile(r".{2,186}(?:公司|集团|医院|银行|事务所|研究院|工作室)")
_PDF_RANGE = re.compile(
    rf"{_PARTIAL_DATE}(?:[-~–—至到]+(?:{_PARTIAL_DATE}|至今|现在|Present)|至今)$",
    re.IGNORECASE,
)
_PDF_CONTENT_LABEL = re.compile(r"^(?:工作)?(?P<label>内容|业绩)\s*:\s*(?P<body>.*)$")
_PDF_POSITION_COLUMN = re.compile(r"[ \t]{2,}(\S[^():|]*)$")
_EXPERIENCE_TITLE = re.compile(r"[\w /&·()、+\-]{2,48}")
_POSITION_LINE = re.compile(
    r"[\w /&·、+\-]{0,40}(?:经理|主管|店长|总监|负责人|顾问|助理|专员|运营|销售|导购|"
    r"工程师|设计师|研究员|分析师|教师|讲师|助教|教授|辅导员|实习生|店员|客服|会计|"
    r"consultant|assistant|engineer|manager)(?:\s*\([^()]{1,40}\))?",
    re.IGNORECASE,
)
_WORK_FIELD_LABEL = re.compile(
    r"^(?:任职公司|公司名称|公司|职位|岗位|工作时间|在职时间|职责|工作描述|工作内容)\s*:"
)
_MAJOR_LEVEL = re.compile(rf"(.+?)\s*\((?:自考)?({'|'.join(EDUCATION)})\)")
_CANDIDATE_NAME = re.compile(r"[\u3400-\u9fff]{2,6}(?:·[\u3400-\u9fff]{1,12})?")
_NAME_LABEL = re.compile(r"^(?:候选人)?姓[\s·•]*名\s*[:：]?")
_NAME_PROMPT = re.compile(r"(?P<name>[\u3400-\u9fff]{2,6})\s*点击此处联系候选人$")
_PIPE_DEMOGRAPHICS = re.compile(
    r"(?P<gender>[男女])\s*\|\s*(?:年龄\s*:\s*)?(?P<age>\d{1,3}\s*周?岁)"
    r"(?:\s*[|（(]|\s+|$)"
)
_DEMOGRAPHIC_LABEL = re.compile(r"(?:性别|年龄|出生年月|出生日期)\s*:")
_AGE_HINT = re.compile(r"(?:年龄\s*:\s*\d{1,3}|\d{1,3}\s*周?岁)")
_APPLICANT_CONTEXT = re.compile(r"(?:求职意向|意向岗位|意向职位|期望薪资|期望城市)\s*:")
_LEADING_MARK = re.compile(r"^(?:[\s·•●◎○③②\[\]()【】>]+|[xX]\s+|\d{1,2}\s+)+")
_ASCII_DISPLAY_NAME = re.compile(r"[A-Za-z][A-Za-z'-]{1,15}")
_WORD_PERIOD = re.compile(
    rf"(?<![\d./])(?P<dates>{_DATE_SPAN})(?=\s|\(|$)", re.IGNORECASE
)
_CJK_GAP = re.compile(r"(?<=[\u3400-\u9fff])\s+(?=[\u3400-\u9fff])")
_DATE_GAP = re.compile(r"(?<=[\d./年-])\s+(?=[\d./月-]|至)")


@dataclass(frozen=True)
class _Line:
    text: str
    raw: str
    offset: int


def _raw_lines(source: SourceText) -> list[_Line]:
    lines = []
    offset = 0
    for raw in source.value.splitlines(keepends=True):
        stripped = raw.strip()
        if stripped:
            lines.append(
                _Line(
                    resume_text(stripped),
                    stripped,
                    offset + len(raw) - len(raw.lstrip()),
                )
            )
        offset += len(raw)
    return lines


def _source_lines(source: SourceText) -> list[_Line]:
    raw_lines = _raw_lines(source)
    index: dict[str, list[_Line]] = defaultdict(list)
    for line in raw_lines:
        index[resume_compact_key(line.raw)].append(line)
    visually_ordered = []
    for display in source.layout_lines:
        matches = index.get(resume_compact_key(display), [])
        if len(matches) == 1:
            original = matches[0]
            visually_ordered.append(
                _Line(resume_text(display), original.raw, original.offset)
            )
    if not any(_section_key(line) in _SECTIONS for line in visually_ordered):
        return raw_lines
    return visually_ordered


def _section_key(line: _Line) -> str:
    return resume_compact_key(line.text).strip(":()•·<>")


def _sections(lines: list[_Line]) -> dict[str, list[_Line]]:
    sections: dict[str, list[_Line]] = defaultdict(list)
    current = None
    for line in lines:
        heading = _section_key(line)
        if inline := SUPPLEMENTAL_WORK_LABEL.fullmatch(line.text):
            heading = inline["heading"]
            current = _SECTIONS[heading]
            sections[current].extend(
                (
                    _Line(heading, line.raw, line.offset),
                    _Line(inline["body"], line.raw, line.offset),
                )
            )
        elif heading in _SECTIONS:
            current = _SECTIONS[heading]
            if current in {"internship", "practice"}:
                sections[current].append(line)
        elif current == "evaluation" and _PROFILE_LINE.match(
            resume_lookup_key(line.text)
        ):
            current = None
        elif current is not None:
            sections[current].append(line)
    return sections


def _add(
    row: dict,
    values: dict,
    path: str,
    source: SourceText,
    evidence: list[EvidenceItem],
    line: _Line,
) -> None:
    for key, value in values.items():
        if key not in row and value not in (None, ""):
            row[key] = value
            if key in EDUCATION_MODES and (
                span := education_mode_offset(line.raw, key, value)
            ):
                start, end = span
                evidence.append(
                    source.evidence(
                        f"{path}.{key}", line.raw[start:end], line.offset + start
                    )
                )
                continue
            for index in range(0, len(line.raw), 1000):
                evidence.append(
                    source.evidence(
                        f"{path}.{key}",
                        line.raw[index : index + 1000],
                        line.offset + index,
                    )
                )


def _body(lines: list[_Line], source: SourceText) -> _Line | None:
    if not lines:
        return None
    start = lines[0].offset
    end = lines[-1].offset + len(lines[-1].raw)
    observed = source.value[start:end].strip()
    if not observed or [line.raw for line in lines] != [
        raw.strip() for raw in observed.splitlines() if raw.strip()
    ]:
        return None
    return _Line(observed, observed, start)


def _append_or_match(
    rows: list[dict], name: str, term: str, values: dict, limit: int = 100
) -> tuple[int, dict] | None:
    key = resume_lookup_key(term)
    identity = ("startDate", "endDate", "isOngoing", "workIndex", "educationLevel")
    matches = [
        (index, row)
        for index, row in enumerate(rows)
        if resume_lookup_key(row.get(name) or "") == key
        and all(
            field not in row or field not in values or row[field] == values[field]
            for field in identity
        )
        and all(
            not row.get(field)
            or not values.get(field)
            or resume_lookup_key(row[field]) == resume_lookup_key(values[field])
            for field in ("companyName", "majorName", "positionTitle")
        )
    ]
    if len(matches) == 1:
        return matches[0]
    if matches or len(rows) >= limit:
        return None
    rows.append({})
    return len(rows) - 1, rows[-1]


def _pdf_dates(value: str, parse_range: Callable[[str], dict]) -> dict:
    return parse_range(re.sub(r"[-–—~]{2,}", "—", resume_compact_key(value)))


def _add_pdf_body(row, field, path, source, evidence, lines) -> None:
    if not lines or field in row:
        return
    row[field] = "\n".join(line.text for line in lines)[:16000]
    remaining = 16000
    for line in lines:
        for index in range(0, min(len(line.raw), remaining), 1000):
            evidence.append(
                source.evidence(
                    f"{path}.{field}",
                    line.raw[index : min(index + 1000, remaining)],
                    line.offset + index,
                )
            )
        remaining -= len(line.text) + 1
        if remaining <= 0:
            break


def _enrich_pdf_intent(data, lines, source, evidence, parse_salary) -> None:
    fields = {}
    for index, line in enumerate(lines):
        match = _PDF_INTENT.fullmatch(_CJK_GAP.sub("", line.text))
        if not match:
            continue
        label, value = match.groups()
        key = {"期望职位": "title", "期望薪资": "salary"}.get(label, "city")
        if key in fields:
            # The compact sidebar below a duplicated title describes one intent.
            return
        if key == "salary" and value.endswith("/") and index + 1 < len(lines):
            unit = lines[index + 1]
            if unit.text in {"月", "年", "日", "小时"}:
                quote = _body([line, unit], source)
                if quote:
                    line = quote
                    value += unit.text
        fields[key] = (value.strip(), line)
    if "title" not in fields:
        return
    title, line = fields["title"]
    values = {"expectedTitle": title[:192]}
    intents = data.setdefault("intents", [])
    # This block repeats the summary title. Only enrich an unambiguous match.
    if intents and not any(
        resume_lookup_key(row.get("expectedTitle") or "") == resume_lookup_key(title)
        for row in intents
    ):
        return
    if match := _append_or_match(intents, "expectedTitle", title, values, limit=30):
        index, row = match
        path = f"intents.{index}"
        _add(row, values, path, source, evidence, line)
        if "city" in fields:
            city, line = fields["city"]
            _add(row, {"expectedCity": city[:128]}, path, source, evidence, line)
        if "salary" in fields:
            salary, line = fields["salary"]
            _add(row, parse_salary(salary), path, source, evidence, line)


def _inline_pdf_header(lines: list[_Line], page_end: int):
    matches = {}
    for line in lines[:MAX_HEADER_LINES]:
        section = _SECTIONS.get(_section_key(line))
        if line.offset >= page_end or section not in {
            None,
            "basic",
            "contacts",
            "intents",
        }:
            break
        if match := _PDF_INLINE_HEADER.fullmatch(line.text):
            key = match["name"], match["gender"], reported_age_from_quote(match["age"])
            matches.setdefault(key, (line, match))
    if len(matches) == 1:
        return next(iter(matches.values()))
    return None


def candidate_header_name(value: str) -> str | None:
    name = _CJK_GAP.sub("", value.strip().replace("・", "·"))
    if (
        _CANDIDATE_NAME.fullmatch(name)
        and name not in _SECTIONS
        and name not in EDUCATION
        and name not in {"应聘人员", "候选人才", "众人简历"}
        and "简历" not in name
    ):
        return name
    return None


def _identity_names(lines: list[_Line], *, page_layout: bool, source: SourceText):
    for index, line in enumerate(lines):
        value = _LEADING_MARK.sub("", line.text)
        if explicit := _NAME_PROMPT.fullmatch(value):
            yield explicit["name"], line, None, None, True
        if index > 0 and resume_compact_key(lines[index - 1].text) == "姓":
            value_for_label = "姓" + value
        else:
            value_for_label = value
        if label := _NAME_LABEL.match(value_for_label):
            tail = re.split(
                r"\s+(?=性\s*别|出生|年\s*龄|民\s*族|\|)",
                value_for_label[label.end() :],
                maxsplit=1,
            )[0]
            if name := candidate_header_name(tail):
                yield name, line, None, None, True
            elif (
                not tail
                and index + 1 < len(lines)
                and (name := candidate_header_name(lines[index + 1].text.lstrip(": ")))
            ):
                yield name, lines[index + 1], None, None, True
        if not page_layout:
            continue
        if inline := _PDF_INLINE_HEADER.fullmatch(value):
            yield inline["name"], line, line, inline, True
            continue
        # Applicant headers either put the intent beside the name or put
        # age and sex on the next line. Require contact or intent context.
        intent = _APPLICANT_CONTEXT.search(value)
        prefix = value[: intent.start()] if intent else value
        name_line = line
        if (
            index > 0
            and "·" in lines[index - 1].text
            and (joined := candidate_header_name(lines[index - 1].text + prefix))
        ):
            name = joined
            parts = _body(lines[index - 1 : index + 1], source)
            if not parts:
                continue
            name_line = parts
        else:
            name = candidate_header_name(prefix)
        if (
            not name
            and _ASCII_DISPLAY_NAME.fullmatch(prefix)
            and prefix.casefold() not in {"resume", "hello", "name"}
            and index + 1 < len(lines)
            and _PIPE_DEMOGRAPHICS.match(lines[index + 1].text)
        ):
            name = prefix
        if not name:
            continue
        following = lines[index + 1 : index + 9]
        if not following:
            continue
        adjacent = following[0]
        if _section_key(adjacent) == "个人信息" and len(following) > 1:
            adjacent = following[1]
        details = "\n".join(item.text for item in following)
        immediate_contacts = MOBILE_RE.search(adjacent.text) or EMAIL_RE.search(
            adjacent.text
        )
        contextual = (
            MOBILE_RE.search(details)
            or EMAIL_RE.search(details)
            or _APPLICANT_CONTEXT.search(details)
        )
        if not contextual:
            continue
        if demo := _PIPE_DEMOGRAPHICS.match(adjacent.text):
            yield name, name_line, adjacent, demo, False
        elif (
            _DEMOGRAPHIC_LABEL.match(adjacent.text)
            or _AGE_HINT.fullmatch(adjacent.text)
            or intent
            and re.match(r"\s", value[intent.start() - 1 : intent.start()])
            or _APPLICANT_CONTEXT.match(adjacent.text)
            and (MOBILE_RE.search(details) or EMAIL_RE.search(details))
            or (
                index < 6
                and immediate_contacts
                and any(_section_key(item) in _SECTIONS for item in following[1:])
            )
            or (index < 3 and _DEMOGRAPHIC_LABEL.search(details))
        ):
            yield name, name_line, None, None, False


def enrich_document_identity(data, source, evidence) -> None:
    if data.get("basic", {}).get("name"):
        return
    raw = _raw_lines(source)
    limit = source.pages[0][1] if source.pages else len(source.value)
    raw_header = [line for line in raw[:MAX_HEADER_LINES] if line.offset < limit]
    visual_header = (
        [
            line
            for line in _source_lines(source)[:MAX_HEADER_LINES]
            if line.offset < limit
        ]
        if source.layout_lines
        else []
    )
    for header in (raw_header, visual_header):
        names = {}
        for name, line, demographics, match, explicit in _identity_names(
            header,
            page_layout=bool(source.pages) or source.visual_header,
            source=source,
        ):
            if name not in names or explicit:
                names[name] = (line, demographics, match, explicit)
        explicit_names = {key: item for key, item in names.items() if item[3]}
        names = explicit_names or names
        if len(names) != 1:
            if names:
                return
            continue
        name, (line, demographics, match, _) = next(iter(names.items()))
        _add(
            data.setdefault("basic", {}),
            {"name": name},
            "basic",
            source,
            evidence,
            line,
        )
        if match:
            _add_pdf_header(
                data, evidence, source, line, demographics, match, name=name
            )
        return


def _add_pdf_header(
    data, evidence, source, name_line, demographics, match, *, name=None
) -> None:
    name = name or match.groupdict().get("name", name_line.text)
    basic = data.setdefault("basic", {})
    _add(basic, {"name": name}, "basic", source, evidence, name_line)
    if basic.get("name") == name:
        _add(
            basic,
            {
                "reportedAge": reported_age_from_quote(match["age"]),
                "genderCode": gender_from_text(match["gender"]),
            },
            "basic",
            source,
            evidence,
            demographics,
        )


def enrich_pdf_fields(data, source, evidence, parse_range, parse_salary) -> None:
    if not source.pages:
        return
    lines = _raw_lines(source)
    first_page_end = source.pages[0][1]
    if inline := _inline_pdf_header(lines, first_page_end):
        line, match = inline
        _add_pdf_header(data, evidence, source, line, line, match)
        # Read the original section before the visual row ordering mixes
        # evaluation text with the adjacent job-intent sidebar.
        _add_pdf_evaluation(data, _sections(lines)["evaluation"], source, evidence)
        return
    header = [
        line
        for line in lines[:5]
        if line.offset < first_page_end and not PDF_WATERMARK.fullmatch(line.text)
    ]
    if len(header) < 3:
        return
    name, demographics = header[:2]
    if not _PDF_NAME.fullmatch(name.text) or "简历" in name.text:
        return
    sidebar = _PDF_TITLE_LINE.match(header[2].text)
    if sidebar:
        match = _PDF_AGE_GENDER.fullmatch(demographics.text)
        if not match:
            return
    else:
        match = _PDF_PIPE_AGE_GENDER.fullmatch(demographics.text)
        summary = header[2].text
        if len(header) > 3 and MOBILE_RE.search(summary):
            summary = header[3].text
        if (
            not match
            or (match["contact"] and not MOBILE_RE.search(match["contact"]))
            or not _PDF_PIPE_SUMMARY.match(summary)
        ):
            return
    _add_pdf_header(data, evidence, source, name, demographics, match)

    if not sidebar:
        return
    # A PDF layout line can combine the sidebar and body. Partition the original
    # text by its section headings and retain its offsets for the evidence.
    counts = Counter(line.text for line in lines)
    sections = _sections(
        [
            line
            for line in lines
            if counts[line.text] == 1 or not PDF_WATERMARK.fullmatch(line.text)
        ]
    )
    _enrich_pdf_intent(data, sections["intents"], source, evidence, parse_salary)

    _enrich_pdf_education(data, sections["education"], source, evidence, parse_range)
    _enrich_pdf_work(data, sections["work"], source, evidence, parse_range)
    _enrich_pdf_projects(data, sections["projects"], source, evidence, parse_range)
    _add_pdf_evaluation(data, sections["evaluation"], source, evidence)


def _add_pdf_evaluation(data, lines, source, evidence) -> None:
    evaluation = []
    for line in lines:
        if MOBILE_RE.search(line.text) and re.fullmatch(r"[\s□☎+()\d-]+", line.text):
            break
        if EMAIL_RE.fullmatch(line.text):
            break
        evaluation.append(_Line(line.raw, line.raw, line.offset))
    _add_pdf_body(
        data.setdefault("evaluation", {}),
        "summary",
        "evaluation",
        source,
        evidence,
        evaluation,
    )


def _enrich_pdf_education(data, lines, source, evidence, parse_range) -> None:
    education = data.setdefault("education", [])
    for heading, date in pairwise(lines):
        heading_text, modes = split_education_mode_suffix(heading.text)
        school = _PDF_SCHOOL.fullmatch(_CJK_GAP.sub("", heading_text))
        dates = resume_compact_key(date.text)
        if not school or not _PDF_RANGE.fullmatch(dates):
            continue
        period = _pdf_dates(dates, parse_range)
        if "startDate" not in period:
            continue
        values = {
            "schoolName": school["school"][:192],
            "majorName": school["major"].strip(),
            "educationLevel": EDUCATION[school["level"]],
            **modes,
        }
        if item := _append_or_match(
            education, "schoolName", values["schoolName"], values | period
        ):
            index, row = item
            path = f"education.{index}"
            _add(row, values, path, source, evidence, heading)
            _add(row, period, path, source, evidence, date)


def _enrich_pdf_work(data, lines, source, evidence, parse_range) -> None:
    work = data.setdefault("work", [])
    headings = []
    for index, (company, role) in enumerate(pairwise(lines)):
        company_name = _CJK_GAP.sub("", company.text)
        role_text = _DATE_GAP.sub("", _CJK_GAP.sub("", role.text))
        dates = _PDF_RANGE.search(role_text)
        position = role_text[: dates.start()].strip() if dates else ""
        if (
            _PDF_COMPANY.fullmatch(company_name)
            and dates
            and position
            and ":" not in position
        ):
            period = _pdf_dates(dates[0], parse_range)
            if "startDate" in period:
                headings.append((index, company_name, position, period))
    for number, (index, company_name, position, period) in enumerate(headings):
        item = _append_or_match(
            work, "companyName", company_name, period | {"positionTitle": position}
        )
        if item is None:
            continue
        row_index, row = item
        path = f"work.{row_index}"
        _add(row, {"companyName": company_name}, path, source, evidence, lines[index])
        _add(
            row,
            {"positionTitle": position[:192]} | period,
            path,
            source,
            evidence,
            lines[index + 1],
        )
        end = headings[number + 1][0] if number + 1 < len(headings) else len(lines)
        _add_pdf_work_body(row, path, source, evidence, lines[index + 2 : end])


def _enrich_pdf_projects(data, lines, source, evidence, parse_range) -> None:
    projects = data.setdefault("projects", [])
    headings = []
    for index, line in enumerate(lines):
        candidate = _CJK_GAP.sub("", line.text)
        title = re.sub(r"^\d+\s+(?=[\u3400-\u9fff])", "", candidate)
        if (dates := _DATES.fullmatch(title)) and dates["name"].endswith(
            ("经历", "项目", "系统", "平台")
        ):
            period = _pdf_dates(dates["dates"], parse_range)
            if "startDate" in period:
                headings.append((index, dates["name"][:192], period))
    for number, (index, name, period) in enumerate(headings):
        values = {"projectName": name} | period
        if item := _append_or_match(projects, "projectName", name, values):
            row_index, row = item
            path = f"projects.{row_index}"
            _add(row, values, path, source, evidence, lines[index])
            end = headings[number + 1][0] if number + 1 < len(headings) else len(lines)
            _add_pdf_body(
                row, "projectContent", path, source, evidence, lines[index + 1 : end]
            )


def _add_pdf_work_body(row, path, source, evidence, lines) -> None:
    fields = defaultdict(list)
    field = "workContent"
    for line in lines:
        if match := _PDF_CONTENT_LABEL.fullmatch(line.text):
            field = "workAchievements" if match["label"] == "业绩" else "workContent"
            if match["body"]:
                fields[field].append(_Line(match["body"], line.raw, line.offset))
        else:
            fields[field].append(_Line(line.raw, line.raw, line.offset))
    for field, body in fields.items():
        _add_pdf_body(row, field, path, source, evidence, body)


def enrich_word_export(data, source, evidence, parse_range) -> None:
    lines = _raw_lines(source)
    if source.pages or not any(
        _NAME_PROMPT.fullmatch(line.text) for line in lines[:MAX_HEADER_LINES]
    ):
        return
    sections = _sections(lines)
    for section in ("work", "education"):
        rows = data.setdefault(section, [])
        headings = []
        for number, (heading, date_line) in enumerate(pairwise(sections[section])):
            if not (dates := _WORD_PERIOD.search(date_line.text)):
                continue
            period = parse_range(dates["dates"])
            columns = re.split(r"[ \t]{2,}", heading.text, maxsplit=1)
            if "startDate" not in period or len(columns) != 2 or ":" in columns[0]:
                continue
            title = re.sub(r"\s+\([^()]+\)$", "", columns[1]).strip()[:192]
            headings.append((number, columns[0][:192], title, period))
        for idx, (number, name, title, period) in enumerate(headings):
            name_key, title_key = (
                ("companyName", "positionTitle")
                if section == "work"
                else ("schoolName", "majorName")
            )
            values = {name_key: name, title_key: title}
            if not (item := _append_or_match(rows, name_key, name, values | period)):
                continue
            row_idx, row = item
            path = f"{section}.{row_idx}"
            heading, date_line = sections[section][number : number + 2]
            _add(row, values, path, source, evidence, heading)
            if section == "education":
                date_end = _WORD_PERIOD.search(date_line.text).end()
                education_text = date_line.text[date_end:]
                period.update(education_modes(education_text))
                level_text, _ = split_education_mode_suffix(education_text)
                for token in level_text.strip(" ()·|").split():
                    if token in EDUCATION:
                        period["educationLevel"] = EDUCATION[token]
                        break
            _add(row, period, path, source, evidence, date_line)
            if section == "work":
                next_number = (
                    headings[idx + 1][0]
                    if idx + 1 < len(headings)
                    else len(sections[section])
                )
                body = sections[section][number + 2 : next_number]
                if body and body[0].text.rstrip(":") == "工作描述":
                    _add_pdf_work_body(row, path, source, evidence, body[1:])


def _layout_education(line: _Line, source: SourceText, parse_range) -> dict:
    header, trailing_modes = split_education_mode_suffix(line.text)
    dated = _DATES.fullmatch(header) or (
        source.pages and _DATES_FIRST.fullmatch(header)
    )
    school = _SCHOOL.match(dated["name"]) if dated else None
    if not school:
        return {}
    values = {"schoolName": school[1], **parse_range(dated["dates"])}
    major = dated["name"][school.end() :].strip()
    major, major_modes = split_education_mode_suffix(major)
    values.update(
        (field, value)
        for field, value in (trailing_modes | major_modes).items()
        if trailing_modes.get(field, value) == major_modes.get(field, value)
    )
    if source.pages:
        columns = re.split(r"[ \t]{2,}", major)
        if columns[0] in EDUCATION:
            values["educationLevel"] = EDUCATION[columns.pop(0)]
            major = " ".join(columns)
        elif columns[-1] in EDUCATION:
            values["educationLevel"] = EDUCATION[columns.pop()]
            major = " ".join(columns)
        elif qualification := _MAJOR_LEVEL.fullmatch(major):
            major, level = qualification.groups()
            values["educationLevel"] = EDUCATION[level]
    if major and re.fullmatch(r"[\u3400-\u9fffA-Za-z0-9 &·/()-]{2,80}", major):
        values["majorName"] = major
    return values


def enrich_layout_fields(
    data: dict,
    source: SourceText,
    evidence: list[EvidenceItem],
    parse_range: Callable[[str], dict],
) -> None:
    lines = _source_lines(source)
    sections = _sections(lines)
    education = data.setdefault("education", [])
    active_education = (0, education[0]) if len(education) == 1 else None
    dated_schools = {
        line.offset: values
        for line in sections["education"]
        if (values := _layout_education(line, source, parse_range))
    }
    # A dated school cell can have the major and qualification on the next
    # visual line. Keep the latter as a separate, exact evidence excerpt.
    qualifications = {}
    if source.pages:
        for school, detail in pairwise(sections["education"]):
            values = dated_schools.get(school.offset)
            if (
                values
                and not values.get("majorName")
                and (parts := major_level(detail.text))
                and _body([school, detail], source)
            ):
                degree = parts["level"]
                level = EDUCATION.get(degree.removesuffix("研究生"))
                if level:
                    values["educationLevel"] = level
                qualifications[detail.offset] = {
                    "majorName": parts["major"].strip(),
                    **({"educationLevel": level} if level else {"degreeName": degree}),
                }
    level_counts = Counter(
        values.get("educationLevel") for values in dated_schools.values()
    )
    coursework_rows = defaultdict(set)
    for item in evidence:
        if match := re.fullmatch(r"education\.(\d+)\.coursework", item.field):
            coursework_rows[item.quote].add(int(match[1]))
    activity_lines: list[_Line] = []

    def flush_education():
        if active_education and (observed := _body(activity_lines, source)):
            index, row = active_education
            _add(
                row,
                {"activityDescription": observed.raw[:16000]},
                f"education.{index}",
                source,
                evidence,
                observed,
            )
        activity_lines.clear()

    education_lines = sections["education"]
    for number, line in enumerate(education_lines):
        date_match = _DATES.fullmatch(line.text)
        values = dated_schools.get(line.offset)
        if not values:
            if not active_education:
                continue
            index, row = active_education
            if fields := qualifications.get(line.offset):
                _add(row, fields, f"education.{index}", source, evidence, line)
                continue
            if label := _EDUCATION_LABEL.fullmatch(line.raw):
                flush_education()
                field = {
                    "coursework": _COURSE_LABELS,
                    "activityDescription": _ACTIVITY_LABELS,
                }
                values = {
                    key: label["value"][:16000]
                    for key, labels in field.items()
                    if label["label"] in labels
                }
                _add(row, values, f"education.{index}", source, evidence, line)
            elif modes := education_modes(line.text):
                flush_education()
                _add(row, modes, f"education.{index}", source, evidence, line)
            elif not date_match and not _SCHOOL.match(line.text):
                activity_lines.append(line)
            else:
                flush_education()
                active_education = None
            continue
        flush_education()
        level = values.get("educationLevel")
        level_only = [
            (index, row)
            for index, row in enumerate(education)
            if level is not None and row == {"educationLevel": level}
        ]
        next_line = (
            education_lines[number + 1] if number + 1 < len(education_lines) else None
        )
        if (
            next_line
            and len(matches := coursework_rows[next_line.raw]) == 1
            and set(education[index := next(iter(matches))]) == {"coursework"}
        ):
            active_education = (index, education[index])
        elif len(dated_schools) == len(education) == 1 and set(education[0]) <= {
            "coursework",
            "activityDescription",
        }:
            active_education = (0, education[0])
        elif len(level_only) == level_counts[level] == 1:
            active_education = level_only[0]
        else:
            active_education = _append_or_match(
                education, "schoolName", values["schoolName"], values
            )
        if active_education:
            index, row = active_education
            if next_line and next_line.offset in qualifications:
                values.pop("educationLevel", None)
            _add(row, values, f"education.{index}", source, evidence, line)
    flush_education()

    work = data.setdefault("work", [])
    projects = data.setdefault("projects", [])
    active: tuple[int, dict] | None = None
    body_lines = []
    pdf_work_body = False

    def flush():
        if active and (observed := _body(body_lines, source)):
            index, row = active
            path = f"work.{index}"
            if pdf_work_body:
                _add_pdf_work_body(row, path, source, evidence, body_lines)
            else:
                content = "\n".join(
                    _BULLET.sub("", line.raw).strip() for line in body_lines
                )
                _add(
                    row,
                    {"workContent": content[:16000]},
                    path,
                    source,
                    evidence,
                    observed,
                )
        body_lines.clear()

    heading = None
    scope = None
    matched_entry = False
    unstructured_lines = []

    def flush_unstructured():
        if (
            heading
            and not matched_entry
            and unstructured_lines
            and len(work) < 100
            and not any(
                _WORK_FIELD_LABEL.match(item.text) for item in unstructured_lines
            )
            and _body(unstructured_lines, source)
        ):
            row = {}
            path = f"work.{len(work)}"
            work.append(row)
            _add_pdf_body(
                row, "workContent", path, source, evidence, unstructured_lines
            )
            if scope == "internship":
                _add(row, {"employmentType": 3}, path, source, evidence, heading)
        unstructured_lines.clear()

    order = {line.offset: index for index, line in enumerate(lines)}
    work_lines = [
        (kind, line)
        for kind in ("work", "internship", "practice")
        for line in sections[kind]
    ]
    work_lines.sort(key=lambda item: order[item[1].offset])
    stacked_until = -1
    for number, (kind, line) in enumerate(work_lines):
        if number <= stacked_until:
            continue
        supplemental_heading = (
            kind != "work" and _section_key(line) in WORK_SECTION_HEADINGS
        )
        if scope != kind or supplemental_heading:
            flush()
            flush_unstructured()
            active = None
            matched_entry = False
            heading = line if supplemental_heading else None
            scope = kind
            if supplemental_heading:
                continue
        title_line = line
        name, dates = "", ""
        if date_match := _DATES.fullmatch(line.text) or (
            (source.pages or heading) and _DATES_FIRST.fullmatch(line.text)
        ):
            name, dates = date_match["name"], date_match["dates"]
        elif number + 1 < len(work_lines) and work_lines[number + 1][0] == kind:
            following = work_lines[number + 1][1]
            if (
                heading
                and _PDF_RANGE.fullmatch(resume_compact_key(line.text))
                and _section_key(following) not in _SECTIONS
                and (
                    _ORGANIZATION.fullmatch(following.text)
                    or _EXPERIENCE_TITLE.fullmatch(following.text)
                )
            ):
                fragments = [line, following]
                if _ORGANIZATION.fullmatch(following.text) and number + 2 < len(
                    work_lines
                ):
                    role_kind, role = work_lines[number + 2]
                    if (
                        role_kind == kind
                        and _section_key(role) not in _SECTIONS
                        and _EXPERIENCE_TITLE.fullmatch(role.text)
                    ):
                        fragments.append(role)
                if combined := _body(fragments, source):
                    name = "  ".join(item.text for item in fragments[1:])
                    dates = resume_compact_key(line.text)
                    title_line = combined
                    stacked_until = number + len(fragments) - 1
        organization = _ORGANIZATION.match(name)
        # A brand or public institution need not have a legal company suffix.
        # Require a dated heading and an adjacent job title on the same page.
        position_line = None
        if (
            source.pages
            and dates
            and _EXPERIENCE_TITLE.fullmatch(name)
            and number + 1 < len(work_lines)
            and kind == "work"
        ):
            next_kind, following = work_lines[number + 1]
            if (
                next_kind == kind
                and _POSITION_LINE.fullmatch(following.text)
                and not study_header(name, following.text)
                and not _POSITION_LINE.fullmatch(name)
                and _body([line, following], source)
                and not any(
                    line.offset < end <= following.offset for _, end, _ in source.pages
                )
            ):
                position_line = following
                stacked_until = number + 1
        role_only = heading and _EXPERIENCE_TITLE.fullmatch(name)
        if not organization and not role_only and not position_line:
            if active and (
                (pdf_work_body and not PDF_WATERMARK.fullmatch(line.text))
                or _BULLET.match(line.text)
            ):
                body_lines.append(line)
            elif body_lines:
                flush()
            elif (
                heading and not matched_entry and not PDF_WATERMARK.fullmatch(line.text)
            ):
                unstructured_lines.append(line)
            continue
        flush()
        company = name if position_line else organization[1] if organization else None
        tail = name[organization.end() :] if organization else ""
        period = parse_range(dates)
        if role_only and "startDate" not in period:
            active = None
            continue
        anchor = "companyName" if company else "positionTitle"
        term = company or name
        values = {anchor: term}
        pdf_work_body = bool(heading or position_line)
        if (source.pages or heading) and (
            position := _PDF_POSITION_COLUMN.fullmatch(tail)
        ):
            values["positionTitle"] = _CJK_GAP.sub("", position[1].strip())[:192]
            pdf_work_body = "startDate" in period
        active = _append_or_match(work, anchor, term, values | period)
        if active is None:
            continue
        matched_entry = True
        index, row = active
        if position_line:
            _add(
                row,
                {"positionTitle": position_line.raw},
                f"work.{index}",
                source,
                evidence,
                position_line,
            )
        notes = _PAREN.findall(tail)
        if department := next(
            (note for note in notes if note.endswith(("部", "办公室", "中心"))), None
        ):
            values["departmentName"] = department[:128]
        if any(note in {"实习", "实习部分", "实习经历"} for note in notes):
            values["employmentType"] = 3
        _add(row, values, f"work.{index}", source, evidence, title_line)
        _add(row, period, f"work.{index}", source, evidence, line)
        if kind == "internship" and heading:
            _add(
                row,
                {"employmentType": 3},
                f"work.{index}",
                source,
                evidence,
                heading,
            )
        for note in notes:
            values = {"projectName": note, "companyName": company, "workIndex": index}
            if note.endswith("项目") and (
                project := _append_or_match(projects, "projectName", note, values)
            ):
                number, entry = project
                _add(entry, values, f"projects.{number}", source, evidence, line)
    flush()
    flush_unstructured()

    for line in sections["projects"]:
        dates = _DATES.fullmatch(line.text)
        if dates and dates["name"].endswith(("项目", "系统", "平台")):
            values = {"projectName": dates["name"][:192], **parse_range(dates["dates"])}
            if project := _append_or_match(
                projects, "projectName", dates["name"], values
            ):
                index, entry = project
                _add(entry, values, f"projects.{index}", source, evidence, line)

    evaluation = data.setdefault("evaluation", {})
    evaluation_lines = sections["evaluation"]
    if observed := _body(evaluation_lines, source):
        _add(
            evaluation,
            {"summary": observed.raw[:16000]},
            "evaluation",
            source,
            evidence,
            observed,
        )
    else:
        _add_evaluation_lines(evaluation, evaluation_lines, source, evidence)
    for line in evaluation_lines:
        if specialty := _SPECIALTY.search(line.raw):
            _add(
                evaluation,
                {"specialties": specialty[1].strip()},
                "evaluation",
                source,
                evidence,
                line,
            )


def _add_evaluation_lines(row, lines, source, evidence) -> None:
    if "summary" in row or not lines:
        return
    row["summary"] = "\n".join(line.raw for line in lines)[:16000]
    remaining = 16000
    for line in lines:
        if remaining <= 0:
            break
        evidence.append(
            source.evidence(
                "evaluation.summary", line.raw[: min(1000, remaining)], line.offset
            )
        )
        remaining -= len(line.raw) + 1
