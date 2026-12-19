"""Shared, source-bound skill extraction. Character offsets are end-exclusive."""

import re
from collections import OrderedDict
from dataclasses import dataclass
from decimal import Decimal
from hashlib import sha256
from threading import Lock

from app.common.util.term_text import before_term, is_question
from app.services.knowledge.skill_terms import (
    _KNOWN,
    CLAUSE_BREAK,
    DENIAL,
    extract_skill_terms,
)

# A small, intentionally conservative seed for automatic alignment. Do not
# include an entire suite as an alias of one product, e.g. Office -> Excel.
# Extraction also accepts a broader vocabulary for human review.
TRUSTED_SKILLS: dict[str, tuple[str, tuple[str, ...]]] = {
    "Microsoft Office": ("tool", ("MS Office",)),
    "Excel": ("tool", ("Microsoft Excel", "MS Excel")),
    "Word": ("tool", ("Microsoft Word", "MS Word")),
    "PowerPoint": ("tool", ("PPT", "Microsoft PowerPoint", "MS PowerPoint")),
    "Power BI": ("tool", ("PowerBI", "Microsoft Power BI")),
    "Photoshop": ("tool", ("Adobe Photoshop",)),
    "Illustrator": ("tool", ("Adobe Illustrator",)),
    "InDesign": ("tool", ("Adobe InDesign",)),
    "Premiere Pro": ("tool", ("Adobe Premiere Pro",)),
    "After Effects": ("tool", ("Adobe After Effects",)),
    "AutoCAD": ("tool", ("Autodesk AutoCAD",)),
    "SolidWorks": ("tool", ()),
    "Figma": ("tool", ()),
    "Tableau": ("tool", ()),
    "SPSS": ("tool", ("IBM SPSS",)),
    "MATLAB": ("tool", ()),
    "MySQL": ("tool", ()),
    "PostgreSQL": ("tool", ("Postgres",)),
    "Redis": ("tool", ()),
    "MongoDB": ("tool", ()),
    "SQL Server": ("tool", ("Microsoft SQL Server",)),
    "Docker": ("tool", ()),
    "Kubernetes": ("tool", ("K8s",)),
    "Git": ("tool", ()),
    "GitHub": ("tool", ()),
    "GitLab": ("tool", ()),
    "Jenkins": ("tool", ()),
    "Jira": ("tool", ()),
    "Visual Studio Code": ("tool", ("VS Code", "VSCode")),
    "Spring Boot": ("tool", ("SpringBoot",)),
    "Spring Cloud": ("tool", ("SpringCloud",)),
    "SQL": ("skill", ()),
    "C++": ("skill", ()),
    "C#": ("skill", ()),
    "JavaScript": ("skill", ()),
    "TypeScript": ("skill", ()),
    "HTML": ("skill", ()),
    "CSS": ("skill", ()),
}
_SPELLINGS = {
    spelling.casefold(): kind
    for name, (kind, aliases) in TRUSTED_SKILLS.items()
    for spelling in (name, *aliases)
}
_TRUSTED = re.compile(
    r"(?<![A-Za-z0-9_])(?:"
    + "|".join(map(re.escape, sorted(_SPELLINGS, key=len, reverse=True)))
    + r")(?![A-Za-z0-9_+#])",
    re.IGNORECASE | re.ASCII,
)
_COMPOSITES = re.compile(
    r"(?<![A-Za-z0-9_])(?:Excel\s+VBA|VBA|Vue\.js|Node\.js|React|Django|"
    r"FastAPI|TensorFlow|PyTorch|Pandas|NumPy)(?![A-Za-z0-9_+#])",
    re.IGNORECASE,
)
_HAS_LATIN = re.compile("[a-zA-Z]")
_SALES = re.compile(
    r"客户投诉处理|客户关系维护|渠道拓展|渠道维护|渠道管理|客户维护|"
    r"客户拜访|客户回访|客户拓展|客户服务|商务谈判|合同谈判|"
    r"经销商开发|经销商管理|市场拓展|竞品分析|销售回款|售后服务"
)
# Same five-point evidence scale as the résumé parser, not the UI buckets.
PROFICIENCY_CODES = {
    "入门": 1,
    "初级": 1,
    "了解": 1,
    "基础": 1,
    "掌握": 2,
    "熟悉": 2,
    "熟练": 3,
    "熟练掌握": 3,
    "精通": 4,
    "专业级": 4,
    "专家": 5,
}
_LEVEL = r"(?P<grade>熟练掌握|入门|初级|了解|基础|掌握|熟悉|熟练|精通|专业级|专家)"
_BEFORE = re.compile(_LEVEL + r"(?:使用|运用|操作|应用|级)?\s*[:：]?\s*$")
_AFTER = re.compile(
    r"^\s*[:：/（(\-]?\s*(?:水平|程度)?\s*(?:为|达到)?"
    + _LEVEL
    + r"(?:级)?(?=$|[）)\s，、；]|及以上|以上|优先)"
)
_DURATION = (
    r"(?<![\d.一二两三四五六七八九十])(?P<n>\d{1,2}(?:\.\d)?|半|"
    r"[一二两三四五六七八九]?十[一二三四五六七八九]?|[一二两三四五六七八九])"
    r"\s*(?P<unit>年|个月)(?:及?以上|\+)?"
)
_MONTHS_PREFIX = re.compile(_DURATION + r"\s*(?:的)?\s*$")
_MONTHS_SUFFIX = re.compile(
    r"^\s*(?:使用|开发|实操)?(?:经验)?\s*[:：/（(]?\s*" + _DURATION
)
_NUMBERS = dict(
    zip("一二三四五六七八九两", (1, 2, 3, 4, 5, 6, 7, 8, 9, 2), strict=True)
)
_REQUIREMENT = re.compile(
    r"任职要求|岗位要求|招聘|岗位职责|要求|需要|必须|应具备|须(?:要|具备|掌握)|需(?:使用|熟练|掌握|精通|具备)"
)
_FIRST = re.compile(r"本人|(?<!自)我(?!们)")
_INDIRECT = re.compile(
    r"团队|组员|小组|公司|同事|他人|部门|下属|客户(?:使用|采用|熟悉|精通|要求)|"
    r"配合|协助|培训|学习|计划|希望|期望|意向|环境|技术栈|了解过|仅接触|不可认为|"
    r"(?:项目|系统|平台)(?:组|使用|采用|运用)|我们|协同|拟(?:使用|采用)|将要"
)
_PRACTICE = re.compile(
    r"(?:使用|运用|应用|采用|利用|借助|操作|实施|执行|开展|负责|从事|承担|完成|编写|参与|进行)\s*(?:了|过)?\s*$"
)
_DISCLOSURE = re.compile(r"(?:熟悉|擅长|会|善于)(?:使用|操作|运用)?\s*$|技能[：:]")
_LIST = re.compile(
    r"\s*(?:[啊呀哦啦嘛呢]*、|/|和|以及|与|及|或者|或|and|or|[，,])\s*", re.IGNORECASE
)
_TAIL_DENIAL = re.compile(
    r"^\s*(?:并)?(?:无要求|不作要求|不做要求|非必需|不熟悉|不会使用|不熟练|未掌握|无经验|经验不限)"
)
_OUTCOME = re.compile(
    r"(?:试点|项目|订单|首批).*交付|(?:金额|总额|超额|指标|销售目标)|\d+\s*(?:[万亿千百]?元|万|亿|家|单|个|次)"
)


@dataclass(frozen=True, slots=True)
class Mention:
    label: str
    kind: str
    start: int
    end: int
    relation: str
    proficiency_code: int | None = None
    proficiency_start: int | None = None
    proficiency_end: int | None = None
    months: int | None = None


def _duration(left, right):
    matched = _MONTHS_PREFIX.search(left) or _MONTHS_SUFFIX.search(right)
    if not matched:
        return None
    # Ranges, upper bounds, recency and dates must go through the rule engine.
    if re.search(
        r"(?:近|不超过|最多|不到|不满|[-~至到])\s*$", matched.string[: matched.start()]
    ) or re.match(r"\s*(?:以下|以内|内|[-~至到]|\d)", matched.string[matched.end() :]):
        return None
    value = matched["n"]
    if "十" in value:
        tens, _, units = value.partition("十")
        n = 10 * _NUMBERS.get(tens, 1) + _NUMBERS.get(units, 0)
    elif value == "半":
        n = Decimal("0.5")
    else:
        n = Decimal(_NUMBERS.get(value, value))
    amount = n * (12 if matched["unit"] == "年" else 1)
    return int(amount) if amount == int(amount) and 0 < amount <= 600 else None


def _literals(text):
    # Prefer longer exact aliases, e.g. SQL Server over SQL. Avoid inferring
    # sales work from the name of a software product or training course.
    if _HAS_LATIN.search(text):
        for found in _TRUSTED.finditer(text):
            yield found.start(), found.end(), _SPELLINGS[found[0].casefold()]
        for found in _COMPOSITES.finditer(text):
            yield found.start(), found.end(), "skill"
    for found in _KNOWN.finditer(text):
        yield found.start(), found.end(), found.lastgroup
    for found in _SALES.finditer(text):
        yield found.start(), found.end(), "skill"


def _terms(text, declared, kind):
    spans = {}
    for start, end, typ in sorted(_literals(text), key=lambda k: (k[0], -k[1])):
        if spans and start < next(reversed(spans))[1]:
            continue
        spans[start, end] = typ
    # Preserve long-tail occupational phrases and declared tool names. A
    # single known alias inside a compound phrase must not mint a second tool.
    for term in extract_skill_terms(text, kind=kind, declared=declared):
        start = text.find(term.label)
        end = start + len(term.label)
        if start < 0 or (start, end) in spans or _OUTCOME.search(term.label):
            continue
        overlaps = any(start < stop and begin < end for begin, stop in spans)
        if not overlaps or term.kind == "experience":
            spans[start, end] = term.kind
    return sorted(spans.items())


def _relation(left, right, declared, graded, inherited):
    if (
        DENIAL.search(left)
        or _TAIL_DENIAL.search(right)
        or re.search(r"(?:无|没有|未用过)\s*$", left)
    ):
        return "negated"
    if _INDIRECT.search(left) or re.match(
        r"^\s*(?:培训|课程|爱好者|(?:系统|平台|软件)(?:项目|开发|研发|设计|测试))",
        right,
    ):
        return "context"
    if _REQUIREMENT.search(left):
        return "requirement"
    if inherited is not None:
        return inherited.relation
    if _FIRST.search(left) and _PRACTICE.search(left):
        return "practiced_skill"
    if graded or _DISCLOSURE.search(left):
        return "self_reported_skill"
    if _PRACTICE.search(left):
        return "practiced_skill"
    return "self_reported_skill" if declared else "context"


def _clause(text, offset, declared, kind, previous, source):
    if is_question(text):
        return
    terms = _terms(text, declared, kind)
    for i, ((start, end), typ) in enumerate(terms):
        left = text[:start]
        actor = list(_FIRST.finditer(left))
        if actor and not (_REQUIREMENT.search(left) or DENIAL.search(left)):
            left = left[actor[-1].start() :]
        right = text[end : terms[i + 1][0][0] if i + 1 < len(terms) else None]
        full_start = offset + start
        left_start = full_start - len(left)
        left = before_term(left)
        # Inherit a prefix only across a contiguous list, never across a
        # changed actor, a new action, a sentence end or a new grade.
        inherited = (
            previous
            if previous and _LIST.fullmatch(source[previous.end : full_start])
            else None
        )
        prefix = _BEFORE.search(left)
        suffix = _AFTER.match(right)
        if suffix and i + 1 < len(terms) and not right[suffix.end() :].strip():
            # "Excel 精通 Python" describes the latter tool only.
            suffix = None
        grade = prefix or suffix
        if grade:
            grade_start = (left_start if prefix else offset + end) + grade.start(
                "grade"
            )
            grade_end = grade_start + len(grade["grade"])
            level = PROFICIENCY_CODES[grade["grade"]]
        elif (
            inherited
            and inherited.proficiency_start is not None
            and inherited.proficiency_start < inherited.start
        ):
            level = inherited.proficiency_code
            grade_start = inherited.proficiency_start
            grade_end = inherited.proficiency_end
        else:
            level = grade_start = grade_end = None
        relation = _relation(left, right, declared, grade is not None, inherited)
        if relation in ("context", "negated"):
            level = grade_start = grade_end = None
        previous = Mention(
            text[start:end],
            typ,
            full_start,
            offset + end,
            relation,
            level,
            grade_start,
            grade_end,
            _duration(left, right) if relation not in ("context", "negated") else None,
        )
        yield previous


def _scan(text, declared, kind):
    start = 0
    previous = None
    for separator in CLAUSE_BREAK.finditer(text):
        if separator.start() > start:
            for item in _clause(
                text[start : separator.start()], start, declared, kind, previous, text
            ):
                previous = item
                yield item
        start = separator.end()
    if start < len(text):
        yield from _clause(text[start:], start, declared, kind, previous, text)


# Keep no raw sentences or résumé identifiers in the cache. The source
# location is relative, so another occurrence still belongs to its own record.
_CACHE: OrderedDict[tuple, tuple[Mention, ...]] = OrderedDict()
_LOCK = Lock()
_LIMIT = 4096


def extract_mentions(text: str, *, declared=False, kind=None) -> tuple[Mention, ...]:
    """Return every located occurrence. Never select a maximum across sources."""
    if not isinstance(text, str) or not text.strip():
        return ()
    kind = kind.lower() if isinstance(kind, str) else None
    if kind not in {"skill", "tool", "experience", "condition", "method"}:
        kind = None
    key = (sha256(text.encode("utf-8")).digest(), declared, kind)
    with _LOCK:
        if key in _CACHE:
            _CACHE.move_to_end(key)
            return _CACHE[key]
    result = tuple(_scan(text, declared, kind))
    if len(result) <= 32:
        with _LOCK:
            _CACHE[key] = result
            _CACHE.move_to_end(key)
            if len(_CACHE) > _LIMIT:
                _CACHE.popitem(last=False)
    return result
