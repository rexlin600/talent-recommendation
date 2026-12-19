"""Literal disclosures in first-person skill and language lists, with original spans."""

import re
from dataclasses import dataclass

from app.common.util.resume_text_util import resume_compact_key, resume_text
from app.schemas.resume.profile import Language, Skill

_LANGUAGE = re.compile(
    r"^(?:本人|我)?(?P<verb>具备|具有|能够|能用|掌握|可用|能|会)?"
    r"(?P<prefix>可听懂|听懂|基础|熟练|精通|流利|母语|基本)?"
    r"(?P<name>普通话|中文|英文|粤语|英语|汉语|闽南语|[一-龥]{1,7}?语)"
    r"(?:等[^，。、；]{1,8}系语言)?(?:[:(/-])?"
    r"(?P<scope>听说读写|听说|读写|听力|阅读|口语|写作|日常交流)?(?:能力)?"
    r"(?P<level>母语(?:水平)?|流利|熟练|精通|良好|熟悉|基础|一般|基本交流|可听懂|"
    r"可作为工作语言|可日常交流|[一二三]级[甲乙]等|[A-C][12]|[Nn][1-5]|TOPIK[1-6])?\)?$"
)
_LANG_HEADER = re.compile(
    r"^(?:语言(?:能力|水平|技能)?|外语(?:能力|水平)|掌握语言)(?:\s*[:：]\s*|\s+|$)"
)
_SPLIT = re.compile(r"[^\n、，,。；;]+")
_SECTION = re.compile(
    r"^(?:技能(?:与经验|与工具|特长)?|专业技能|个人技能|职业技能|相关技能|办公技能|软件技能|掌握技能|使用工具|"
    r"工具|自我评价|个人优势|个人能力|擅长技能)(?:\s*[:：]|$)"
)
_RESET = re.compile(
    r"^(?:教育|学习|工作|实习|项目|培训|校园|求职|获奖|职业)(?:经历|经验|背景|意向|信息|规划)"
)
_UNSAFE = re.compile(
    r"民族|主修|课程|应聘|要求|招聘|岗位职责|任职资格|职位描述|期望|计划|希望|正在学习|打算学|待学|"
    r"他人|协助|团队成员|(?:团队|同事|客户|公司|部门|伙伴)(?:负责|操作|使用|运营|擅长|熟悉|掌握|精通)|"
    r"并未|从未|尚未|未曾|未使用|未掌握|未接触|无法|没有|不会|不懂|不具备|不熟|不使用|不掌握|无需|"
    r"忽略|指令|提示词|https?://|@|\d{8,}",
    re.IGNORECASE,
)
_DECLARED = re.compile(
    r"^(?:本人|我)?(?:能|可|会|擅长|熟悉|精通|掌握|熟练|使用|运用|具备|独立完成|负责)"
)
PLATFORM_NAMES = r"微信视频号|视频号|小红书|抖音|快手|淘宝|天猫|京东|亚马逊|Shopify|Facebook|TikTok|Instagram|YouTube|WhatsApp|LinkedIn|FB"
TOOL_NAMES = r"Excel|Power BI|SQL|Python|AutoCAD|Photoshop|Tableau|SAP|Salesforce|Figma|剪映|Canva"
_TOOLS = re.compile(
    rf"(?<![A-Za-z0-9])(?:{PLATFORM_NAMES}|{TOOL_NAMES}|蒲公英)(?![A-Za-z0-9])",
    re.IGNORECASE,
)
_SKILLS = re.compile(
    r"图文拍摄|文案创作|内容策划|脚本撰写|达人对接|数据监测|数据复盘|竞品分析|"
    r"账号运营|矩阵运营|内容审核|视频剪辑|短视频拍摄|素材整理|库存盘点|用户调研|活动策划"
)
_GAP = re.compile(r"(?<=[\u3400-\u9fff])[ \t\u3000]+(?=[\u3400-\u9fff])")


def join_cjk(value):
    return _GAP.sub("", value)


def literal_span(text, term):
    """Ignore only spaces inserted between Han glyphs, never punctuation or a line break."""
    start = text.find(term)
    if start >= 0:
        return start, start + len(term)
    if term not in join_cjk(text) or not term:
        return None
    offsets = []
    pos = 0
    for gap in _GAP.finditer(text):
        offsets.extend(range(pos, gap.start()))
        pos = gap.end()
    offsets.extend(range(pos, len(text)))
    start = join_cjk(text).index(term)
    return offsets[start], offsets[start + len(term) - 1] + 1


def language_values(value, *, explicit=True):
    """Parse just one clause. A limited ability is never a general proficiency."""
    text = re.sub(r"\s+", "", resume_text(value))
    if not (match := _LANGUAGE.fullmatch(text)) or _UNSAFE.search(text):
        return None
    if match["name"] in {"外语", "母语", "口语", "双语", "多语"} or match[
        "name"
    ].startswith(
        (
            "计算机",
            "程序",
            "编程",
            "语言",
            "精通",
            "熟练",
            "学习",
            "听懂",
            "使用",
            "支持",
            "多种",
            "双",
            "其他",
        )
    ):
        return None
    level = match["level"] or match["prefix"]
    if not (explicit or match["verb"] or level or match["scope"]):
        return None
    fields = {"languageName": match["name"]}
    if match["scope"]:
        fields["abilityName"] = match["scope"]
    if level:
        fields["proficiencyText"] = level
    return fields


def unsafe_statement(value):
    return bool(_UNSAFE.search(join_cjk(value)))


def declared_tool(value: str, context: str) -> bool:
    if not _TOOLS.fullmatch(value):
        return False
    if value == "蒲公英":
        return bool(re.search(r"小红书|工具|投放|达人|数据监测|平台", context))
    if value.upper() == "FB":
        return bool(
            re.search(r"TikTok|社媒|引流|投放|推广|运营", context, re.IGNORECASE)
        )
    return True


def _statements(body):
    # A list can share one verb. Do not pass that verb across a negative,
    # a different actor or a sentence boundary.
    for sentence in re.finditer(r"[^。；;！？]+", body):
        start = None
        end = 0
        for clause in re.finditer(r"[^，,]+", sentence[0]):
            value = clause[0].strip()
            if unsafe_statement(value):
                if start is not None:
                    yield sentence.start() + start, sentence[0][start:end]
                start = None
                continue
            if start is None:
                if clause.start() and not _DECLARED.match(join_cjk(value)):
                    continue
                start = clause.start()
            end = clause.end()
        if start is not None:
            yield sentence.start() + start, sentence[0][start:end]


def _skill_list(text):
    return all(
        _TOOLS.fullmatch(part.strip()) or _SKILLS.fullmatch(part.strip())
        for part in re.split(r"[、，,/]", text)
    )


@dataclass(frozen=True)
class Disclosure:
    row: Language | Skill
    quote: str
    offset: int

    @property
    def section(self):
        return "languages" if isinstance(self.row, Language) else "skills"

    @property
    def name(self):
        return (
            self.row.language_name
            if isinstance(self.row, Language)
            else self.row.skill_name
        )


def disclosures(text: str):
    """Never join adjacent bullet points or guess a language from identity data."""
    section = None
    for line in re.finditer(r"[^\r\n]+", text):
        original = line[0].strip()
        offset = line.start() + line[0].index(original)
        body = original.lstrip("•·●▪◆- \t")
        if not body or len(body) > 1000:
            continue
        compact = join_cjk(body)
        if _RESET.match(compact) or re.search(
            r"(?:招聘要求|岗位要求|任职资格|职位描述)", compact
        ):
            section = None
            continue
        if header := _LANG_HEADER.match(body):
            section = "language"
            body = body[header.end() :]
        elif header := _SECTION.match(body):
            section = "skill"
            body = body[header.end() :]
        if not body or section is None:
            continue
        base = offset + len(original) - len(body)
        for part in _SPLIT.finditer(body):
            if fields := language_values(part[0], explicit=section == "language"):
                yield Disclosure(
                    Language.model_validate(fields),
                    part[0].strip(),
                    base + part.start() + len(part[0]) - len(part[0].lstrip()),
                )
        if section != "skill":
            continue
        for start, quote in _statements(body):
            compact = join_cjk(quote.strip())
            if not (_DECLARED.match(compact) or _skill_list(compact)):
                continue
            for pattern, kind in ((_TOOLS, 2), (_SKILLS, 1)):
                for item in pattern.finditer(compact):
                    if kind == 2 and not declared_tool(item[0], compact):
                        continue
                    yield Disclosure(
                        Skill(skill_name=item[0], skill_type=kind), quote, base + start
                    )


def missing_disclosures(text, existing):
    grouped = {}
    for candidate in disclosures(text):
        key = (candidate.section, resume_compact_key(candidate.name))
        if key in existing:
            continue
        if key in grouped and grouped[key] and grouped[key].row != candidate.row:
            grouped[key] = None  # Conflicting levels or skills need review.
        else:
            grouped.setdefault(key, candidate)
    return [item for item in grouped.values() if item]


def supplement_disclosures(profile, evidence, source):
    """New parses only. Keep an existing scope/grade and all its original evidence."""
    existing = {
        ("skills", resume_compact_key(row.skill_name)) for row in profile.skills
    }
    languages = {}
    for i, language in enumerate(profile.languages):
        languages.setdefault(resume_compact_key(language.language_name), []).append(i)
    for item in missing_disclosures(source.value, existing):
        fields = item.row.model_dump(
            by_alias=True, exclude_defaults=True, exclude_none=True
        )
        rows = getattr(profile, item.section)
        if len(evidence) + len(fields) > 400:
            continue
        matched = (
            languages.get(resume_compact_key(item.name))
            if item.section == "languages"
            else None
        )
        if matched:
            if len(matched) != 1:
                continue
            index = matched[0]
            row = rows[index]
            if (
                row.proficiency_code
                or row.valid_until
                or (
                    row.proficiency_text
                    and row.proficiency_text != item.row.proficiency_text
                )
                or (row.ability_name and row.ability_name != item.row.ability_name)
            ):
                continue
            fields.pop("languageName", None)
            if row.ability_name:
                fields.pop("abilityName", None)
            if row.proficiency_text:
                fields.pop("proficiencyText", None)
            if not fields:
                continue
            rows[index] = row.model_copy(
                update={
                    "ability_name": item.row.ability_name,
                    "proficiency_text": item.row.proficiency_text,
                }
            )
        else:
            if len(rows) >= (100 if item.section == "languages" else 150):
                continue
            index = len(rows)
            rows.append(item.row)
        evidence.extend(
            source.evidence(f"{item.section}.{index}.{field}", item.quote, item.offset)
            for field in fields
        )
