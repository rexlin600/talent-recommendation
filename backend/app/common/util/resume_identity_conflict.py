"""Check conflicting biographical statements independently of mapped fields."""

import re
from dataclasses import dataclass

from app.common.constants.resume_parser_constants import (
    BIRTH_CONFLICT,
    DEMOGRAPHIC_CONFLICT,
)
from app.common.util.resume_demographics import MAX_HEADER_LINES, html_age_values
from app.common.util.resume_text_util import resume_compact_key, resume_text
from app.schemas.resume.response import ResumeIdentityConflict

_SECTION = re.compile(
    r"^(?:工作经历|教育经历|教育背景|项目经历|自我评价|工作经验|工作履历|实习经历|项目经验)[:：]?$"
)
_UNRELATED = re.compile(
    r"^(?:家庭成员|家庭情况|紧急联系人|证明人|推荐人|家属|联系人信息|聊天记录|沟通记录|简历示例|模板示例)(?:[:：]|$)"
)
_SALUTATION = re.compile(
    r"([\u3400-\u9fff]{1,2}(?:先生|女士|小姐|同学))(?:今日活跃|近期活跃|刚刚活跃|在线)?$"
)
_NAME = re.compile(r"^姓名\s*:\s*([\u3400-\u9fff·]{2,16}?)(?=\s|[,;|、]|性别|出生|$)")
_BIRTH = re.compile(
    r"出生(?:年月|日期|时间)?:((?:19|20)\d{2})[年./-](0?[1-9]|1[0-2])(?!\d)"
)


@dataclass(frozen=True)
class BirthConflict:
    header_line: int
    header_name: str
    header_date: tuple[int, int]
    name_line: int
    body_name: str
    birth_line: int
    body_date: tuple[int, int]

    def describe(self) -> str:
        header = f"（{self.header_name}）" if self.header_name else ""
        body = f"（{self.body_name}）" if self.body_name else ""
        return (
            f"页首第 {self.header_line} 行{header}的出生年月为 {self.header_date[0]} 年 {self.header_date[1]} 月，"
            f"正文第 {self.birth_line} 行{body}为 {self.body_date[0]} 年 {self.body_date[1]} 月。"
        )


def birth_conflict(text: str | None) -> BirthConflict | None:
    """Pair only a headed age/date with a separate, explicitly named biography."""
    if not text or "出生" not in text:
        return None
    lines = text.splitlines()
    header_name = ""
    for i, line in enumerate(lines[:MAX_HEADER_LINES]):
        compact = resume_compact_key(line)
        if _SECTION.fullmatch(compact) or _UNRELATED.match(compact):
            return None
        if match := _SALUTATION.fullmatch(compact):
            header_name = match[1]
        fields = html_age_values(line)
        if "birthYear" in fields:
            header_date = fields["birthYear"], fields["birthMonth"]
            break
    else:
        return None

    unrelated = False
    for j in range(i + 1, len(lines)):
        line = resume_text(lines[j]).strip()
        if _UNRELATED.match(line):
            unrelated = True
        elif _SECTION.fullmatch(line):
            unrelated = False
        if unrelated or not resume_compact_key(line).startswith("姓名:"):
            continue
        # Allow a line break between the name, gender and date. Do not
        # carry a stale name across new sections or unrelated paragraphs.
        name = _NAME.match(line)
        if not name:
            continue
        for k in range(j, min(j + 3, len(lines))):
            part = resume_compact_key(lines[k])
            if k != j and part and not part.startswith(("性别:", "出生")):
                break
            match = _BIRTH.search(part[:160])
            if not match:
                continue
            value = int(match[1]), int(match[2])
            if value != header_date:
                return BirthConflict(
                    i + 1, header_name, header_date, j + 1, name[1], k + 1, value
                )
            break
    return None


def identity_warnings(text, warnings):
    result = list(warnings or ())
    if BIRTH_CONFLICT not in result and birth_conflict(text):
        result.append(BIRTH_CONFLICT)
    return result


def identity_conflict(text, warnings, *, task_id=None):
    """Never send raw lines, arbitrary model warnings, or contacts to the list."""
    if conflict := birth_conflict(text):
        label = "出生年月冲突"
        message = conflict.describe() + "正文中的姓名和任职经历归属尚需核实。"
    elif BIRTH_CONFLICT in warnings:
        label = "出生年月冲突"
        message = "页首和正文中的出生年月不一致。"
    elif any(isinstance(item, str) and "多人" in item for item in warnings):
        label = "疑似多人资料"
        message = "原件可能包含多份个人资料，部分经历可能不属于同一人。"
    elif DEMOGRAPHIC_CONFLICT in warnings:
        label = "基本信息冲突"
        message = DEMOGRAPHIC_CONFLICT
    else:
        return None
    return ResumeIdentityConflict(
        label=label,
        detail=message if task_id else None,
        parse_task_id=str(task_id) if task_id else None,
    )
