"""Ground comparable occupational conditions in an employer's qualification clause."""

import re
import unicodedata
from decimal import Decimal

from app.common.util.resume_text_util import resume_lookup_key
from app.services.knowledge.mentions import PROFICIENCY_CODES, extract_mentions
from app.services.knowledge.skill_terms import extract_skill_terms
from app.services.knowledge.work_activities import is_standard_work_activity

_FIELD = re.compile(
    r"^(?P<heading>"
    r"(?:所学)?专业要求|(?:从业)?行业要求|(?:从事岗位|职位经验|岗位经验|职能经验)要求|"
    r"(?:必备|必须掌握的|专业)?技能(?:要求)?|工具(?:要求)?|方法(?:要求)?)\s*[:：\t]\s*"
)
_GRADE = re.compile("|".join(sorted(PROFICIENCY_CODES, key=len, reverse=True)))
_PRACTICE = re.compile(
    _GRADE.pattern + r"|能够使用|能(?:够)?操作|会(?:使用|操作)|必须使用"
)
_NEGATIVE = re.compile(r"不限|无需|不需要|不要求|不强制|不熟悉|未(?:用过|掌握)|可无")
_SOFT_SUFFIX = re.compile(r"(?:者)?(?:优先(?:考虑)?|加分|更佳|为佳|优选)[。；;]*$")
_EXAMPLE = re.compile(
    r"例如|比如|包括但不限于|如[：:]?|等(?:主流|开发|基本|相关|多种|常用|构建|工具|技术|软件|框架|平台|系统)"
)
_ANY = re.compile(r"任一|任选|之一|至少一种|其中一种|或(?:者)?|\bor\b", re.IGNORECASE)
DURATION_NUMBER = r"(?:\d{1,2}(?:\.\d{1,2})?|半|[一二两三四五六七八九]?十[一二三四五六七八九]?|[一二两三四五六七八九])"
_YEARS = re.compile(
    rf"(?<![\d一二两三四五六七八九十])(?:至少|不低于|不少于|满)?\s*(?P<n>{DURATION_NUMBER})"
    r"\s*(?P<unit>年|个月)\s*(?:及以上|以上|\+)?(?:的)?"
)
_CHINESE_NUMBER = dict(zip("一二三四五六七八九", range(1, 10))) | {"两": 2}


def duration_amount(token):
    if token == "半":
        return Decimal("0.5")
    if "十" in token:
        tens, units = token.split("十", 1)
        return Decimal(
            _CHINESE_NUMBER.get(tens, 1) * 10 + _CHINESE_NUMBER.get(units, 0)
        )
    return Decimal(_CHINESE_NUMBER.get(token, token))


def stated_duration(match):
    return {
        "min_value": duration_amount(match["n"]),
        "unit": "year" if match["unit"] == "年" else "month",
    }


def mentions_duration(text, amount, unit):
    return any(
        duration_amount(match["n"]) == amount
        and ("year" if match["unit"] == "年" else "month") == unit
        for match in _YEARS.finditer(text)
    )


def conjoined_duration_clauses(text):
    """Each conjunct must independently state both a duration and experience."""
    clauses = re.split(
        rf"(?:以及|并且|且|和|及)\s*(?=(?:至少|不少于|不低于)?\s*{DURATION_NUMBER}\s*(?:年|个月))",
        text,
    )
    return (
        clauses
        if 2 <= len(clauses) <= 8
        and all(
            len(list(_YEARS.finditer(part))) == 1
            and re.search(r"经验|经历", part)
            and not re.search(r"或|任选|同一|同段|其中", part)
            for part in clauses
        )
        else []
    )


_INDUSTRY = re.compile(
    r"^([\u3400-\u9fffA-Za-z]{2,18}?)行业(?:的|相关|从业|工作|任职|背景|经验|经历|出身|者)*$"
)
_ROLE = re.compile(
    r"^([\u3400-\u9fffA-Za-z]{0,14}?(?:经理|工程师|专员|主管|顾问|代表|技师|技工|客服|销售|运营|开发|设计师|仓管|收银员|会计))"
    r"(?:岗位|职位|岗|相关|任职|工作|从业|经验|经历|出身|丰富|者)+$"
)
_PREFIX = re.compile(
    r"^(?:(?:社招|核心|要求|候选人|应聘者|希望|期望|最好|一定要|一定得|一定须|一定需|一定的|"
    r"需要|必须(?:要)?|必备|须|需|具有|具备过?|拥有|曾经|曾在|吃苦耐劳(?:且|并)?(?=有|具备)|有|在|至少|丰富的|实际|纯(?=销售)|从事过?)\s*[:：]?\s*)+"
)
_SPLIT = re.compile(r"[、/]|以及|或(?:者)?")
_GENERIC = {"相关", "本", "同", "同行", "相同", "所属", "指定", "类似", "目标", "同类"}

# In a clause such as 饮料行业门店拜访, both the industry and the activity
# qualify the same experience. Slash-separated activities share that scope.
_FIELD_SALES_ACTIVITY = r"(?:门店拜访|终端(?:路线)?拜访|终端销售)"
_SECTOR_AND_ACTIVITY = re.compile(
    rf"^(?P<sectors>[\u3400-\u9fff、或]{{2,32}}?)"
    rf"(?P<tasks>{_FIELD_SALES_ACTIVITY}(?:[/／或]{_FIELD_SALES_ACTIVITY})*)"
    r"(?:经验|经历)$"
)


def sector_activity_terms(subject, typed):
    if "行业" in subject:
        sector_phrase, _, tasks_phrase = subject.rpartition("行业")
        tasks = re.split(r"[/／或]", re.sub(r"(?:经验|经历)$", "", tasks_phrase))
        if not all(
            is_standard_work_activity(t) or re.fullmatch(_FIELD_SALES_ACTIVITY, t)
            for t in tasks
        ):
            return []
    else:
        match = _SECTOR_AND_ACTIVITY.fullmatch(subject)
        if not match or not re.search(r"、|或", match["sectors"]):
            return []
        sector_phrase = match["sectors"]
        tasks = re.split(r"[/／或]", match["tasks"])
    sectors = re.split(r"、|或", sector_phrase)
    if (
        not all(
            2 <= len(s) <= 16 and not _INDUSTRY_SENTENCE.search(s) and s not in _GENERIC
            for s in sectors
        )
        or len(sectors) * len(tasks) > 8
    ):
        return []
    return [
        {
            "kind": "experience",
            "label": f"{sector.removesuffix('行业')}行业{task}",
            **typed,
        }
        for sector in sectors
        for task in tasks
    ]


def sector_activity_subject(label):
    sector, sep, task = label.rpartition("行业")
    if (
        sep
        and sector
        and (
            is_standard_work_activity(task) or re.fullmatch(_FIELD_SALES_ACTIVITY, task)
        )
    ):
        return sector, task
    return None


_CAREER_KINDS = {
    "experience",
    "project",
    "role",
    "industry",
    "company",
    "business_domain",
    "client_sector",
    "function",
    "responsibility_scope",
}
_PAST_PRACTICE = re.compile(
    r"经验|经历|任职背景|工作背景|从业背景|曾任|曾经?担任|曾(?:经)?负责|"
    r"(?:做|干|从事|负责|参与|主导|担任)过"
)
_CAREER_LEAD = re.compile(
    r"^(?:(?:希望|期望|要求|应聘者|候选人|必须|一定要|最好|需要|须|需|应当|"
    r"具有|具备|拥有|要有|曾经?担任|曾任|曾(?:经)?负责|曾经|曾|从事过|担任过|做过|负责过|参与过|干过|有(?!机|限|色|线|害|效))\s*)+"
)


def career_qualification(kind, statement):
    """Whether the employer names prior work, as distinct from future duties or a skill."""
    return bool(
        kind in _CAREER_KINDS
        and _PAST_PRACTICE.search(statement)
        and not (_AFTER_HIRE.search(statement) or _ATTITUDE.search(statement))
    )


def career_subject(label):
    """Keep the original label for display; compare the actual specialty in the resume."""
    return _CAREER_LEAD.sub("", _SOFT_SUFFIX.sub("", label.strip())).strip()


def _required_skills(text, *, kind=None):
    # A recruiter's wish is a preferred qualification, not a candidate's career intent.
    text = re.sub(
        r"^希望(?:候选人|应聘者|你)?\s*(?=了解|熟练|精通|掌握|熟悉|初级|入门|专家|专业级)",
        "",
        text,
    )
    return extract_mentions(text, declared=True, kind=kind)


def typed_qualification(text, field_text):
    """Return atomic terms and the relationship stated by this clause, or defer to normal parsing."""
    norm = unicodedata.normalize("NFKC", text).strip()
    if _NEGATIVE.search(norm) or _AFTER_HIRE.search(norm) or _ATTITUDE.search(norm):
        return None
    if clauses := conjoined_duration_clauses(norm):
        terms = []
        for clause in clauses:
            parsed = typed_qualification(clause, field_text)
            if not parsed or len(parsed[0]) != 1 or not parsed[0][0].get("min_value"):
                return None
            terms.extend(parsed[0])
        return terms, "all"
    field = _FIELD.match(unicodedata.normalize("NFKC", field_text))
    heading = field["heading"] if field else ""
    field_body = _FIELD.sub("", norm)
    subject = _PREFIX.sub("", _SOFT_SUFFIX.sub("", field_body)).strip()
    years = _YEARS.search(subject)
    value = _PREFIX.sub("", _YEARS.sub("", subject)).strip()
    if years and re.search(r"以内|以下|至多|不超过", subject):
        return None
    typed = stated_duration(years) if years else {}
    if (
        years
        and not heading
        and not re.search(r"近|以内|以下|不超过|不多于|[至~到-]", subject)
    ):
        # A named tool's own duration is a skill constraint. A title such as
        # "Python开发" followed by 经验 still belongs to the occupational path.
        candidates = [
            m
            for m in _required_skills(subject)
            if m.kind in {"skill", "tool", "method"}
            and m.relation not in {"negated", "context"}
            and (re.search("[a-zA-Z]", m.label) or m.kind == "tool")
        ]
        if len(candidates) == 1:
            item = candidates[0]
            remainder = _YEARS.sub("", subject[: item.start] + subject[item.end :])
            if re.fullmatch(
                r"(?:\s|的|至少|熟练|精通|掌握|了解|使用|操作|有|且|相关|年限|经验|经历|实践|实操)*",
                remainder,
            ):
                term = {"kind": item.kind, "label": item.label, **typed}
                if item.proficiency_code:
                    term["min_proficiency_code"] = item.proficiency_code
                return [term], "all"
    if scoped := sector_activity_terms(value, typed):
        return scoped, "any"
    if heading in {"专业要求", "所学专业要求"}:
        majors = [part.strip() for part in _SPLIT.split(value)]
        if len(majors) > 1 and all(
            re.fullmatch(r"[\u3400-\u9fffA-Za-z]{2,18}", part) and "相关" not in part
            for part in majors
        ):
            return [{"kind": "major", "label": part} for part in majors], "any"
    industry, role = _INDUSTRY.fullmatch(value), _ROLE.fullmatch(value)
    if not role and re.search(r"从事过|担任过|曾任|曾(?:经)?担任|做过", norm):
        role = _ROLE.fullmatch(career_subject(field_body) + "任职")
    if (
        industry
        or role
        or heading
        in {
            "行业要求",
            "从业行业要求",
            "从事岗位要求",
            "职位经验要求",
            "岗位经验要求",
            "职能经验要求",
        }
    ):
        kind = "industry" if industry or "行业" in heading else "role"
        atom_source = industry[1] if industry else role[1] if role else value
        atoms = [atom.strip() for atom in _SPLIT.split(atom_source)]
        # A shared role after alternative industries applies in either branch.
        if (
            role
            and len(atoms) > 1
            and (last := re.fullmatch(r".+?行业(.+)", atoms[-1]))
        ):
            atoms = [
                atom + last[1] if atom.endswith("行业") else atom for atom in atoms
            ]
        terms = [
            {"kind": kind, "label": atom, **typed}
            for atom in atoms
            if atom not in _GENERIC
            and not (kind == "industry" and _INDUSTRY_SENTENCE.search(atom))
            and not (
                kind == "role" and re.search(r"经验|经历|同时|[与和及]|具备", atom)
            )
            and re.fullmatch(r"[\u3400-\u9fffA-Za-z0-9]{2,22}", atom)
        ]
        if terms and len(terms) == len(atoms):
            return terms, "any" if _ANY.search(value) or len(terms) > 1 else "all"
    specific = re.fullmatch(
        r"([\u3400-\u9fffA-Za-z0-9]{2,20}(?:测试|开发|运营|管理|设计|维护|审计|销售|采购|服务))经验",
        value,
    )
    if years and specific and not _INDUSTRY_SENTENCE.search(specific[1]):
        return [{"kind": "experience", "label": specific[1], **typed}], "all"
    if years and not re.search(r"近|以内|以下|不超过|不多于|[至~到-]", subject):
        subject_area = re.fullmatch(
            r"([\w]{2,18}?)(?:相关)?(?:实践|实操|工作|从业)?(?:经验|经历)", value
        )
        if (
            subject_area
            and not _INDUSTRY_SENTENCE.search(subject_area[1])
            and subject_area[1]
            not in _GENERIC | {"工作", "累计", "实践", "从业", "任职"}
        ):
            return [{"kind": "experience", "label": subject_area[1], **typed}], "all"
    skill_field = next(
        (
            k
            for name, k in (("技能", "skill"), ("工具", "tool"), ("方法", "method"))
            if name in heading
        ),
        None,
    )
    if not (_PRACTICE.search(norm) or skill_field):
        return None
    if stated := enumerated_skills(norm):
        return [term | typed for term in stated], "all"
    # An illustrative/open list does not require knowing every example; the model
    # can ground its actual general condition or a verified alternative group.
    if _EXAMPLE.search(norm) and _ANY.search(norm):
        return None
    alternatives = re.split(r"或(?:者)?|\bor\b", field_body, flags=re.IGNORECASE)
    terms = []
    mentions = _required_skills(field_body, kind=skill_field)
    for item in mentions:
        if (
            item.kind not in {"skill", "tool", "method"}
            or item.relation in {"negated", "context"}
            or generic_skill_fragment(item.label, field_body)
        ):
            continue
        term = {"kind": item.kind, "label": item.label}
        if item.months and years:
            term.update(
                typed
                if len(mentions) == 1
                else {"min_value": item.months, "unit": "month"}
            )
        elif len(mentions) == 1:
            term.update(typed)
        if item.proficiency_code:
            term["min_proficiency_code"] = item.proficiency_code
        terms.append(term)
    # Never turn a partially recognized alternative into a mandatory gate.
    if len(alternatives) > 1 and any(
        sum(term["label"] in branch for term in terms) != 1 for branch in alternatives
    ):
        return None
    if len(terms) < 2 and _ANY.search(norm):
        return None
    return (terms, "any" if _ANY.search(norm) else "all") if terms else None


_ATTITUDE = re.compile(r"热爱|认同|向往|感兴趣|有兴趣|有热情|成长意愿")
_AFTER_HIRE = re.compile(
    r"(?:到岗|入职|上岗|培训|安排).{0,12}(?:后|期间|内)|(?:能|可|能够)?在.{1,10}(?:天|日|周|月)内(?:熟悉|掌握|了解|学习)"
)
_INDUSTRY_SENTENCE = re.compile(
    r"同时|需|具备|资源|[与和及]|热爱|学习|熟悉|要求|经验|能力|适应|认同|认可|不限"
)
_CURRENT_RESIDENCE = re.compile(r"现居|现住|居住地|居住在|目前居住|当前居住|常驻")
_REGION_ONLY = re.compile(
    r"(?:[\u3400-\u9fff]{2,8}(?:省|自治区|市)(?:以外|以外地区|外地)|外地)(?:的)?人(?:员)?(?:不要|不接受|不考虑)"
)
_EXAMPLE_MARK = re.compile(
    r"(?:例如|比如|包括但不限于|[（(]\s*如(?:[：:]|(?=[\u3400-\u9fffA-Za-z])))"
)
_OPEN_STRENGTH = re.compile(
    r"^(?:(?:要求|能|须|需要|必须|需|熟练|熟悉|精通|掌握|运用|使用|具备|了解|至少一种|一种|主流|常见的|具有|一定的)\s*)+"
)
_CATEGORY = re.compile(
    r"(?:框架|库|工具|方法|特性|软件|能力|知识|技术|基础|语言|平台|系统|原理|协议)$"
)
_EXAMPLE_SPLIT = re.compile(r"[,，、/]|\s*或(?:者)?\s*|以及")
_OPEN_TERM = re.compile(r"^[\w+#.\-]+(?: [\w+#.\-]+){0,3}$")


def generic_skill_fragment(label, quote):
    return (
        label
        in {
            "方法",
            "优化",
            "调试",
            "搭建",
            "部署",
            "排错",
            "基础",
            "熟练",
            "使用",
            "技术",
            "核心",
        }
        and label != quote.strip()
    )


def occupational_misreading(kind, label, quote):
    """Reject claims whose source describes future learning, attitude, or an unspecified sector."""
    if kind in {"skill", "method", "tool"} and (
        generic_skill_fragment(label, quote) or label in {"吃苦耐劳", "能接受日语口号"}
    ):
        return True
    if kind == "current_location":
        return bool(_REGION_ONLY.search(quote)) and not _CURRENT_RESIDENCE.search(quote)
    if kind == "industry":
        return bool(
            _ATTITUDE.search(quote)
            or _INDUSTRY_SENTENCE.search(label.removesuffix("行业"))
        )
    return kind in {
        "skill",
        "tool",
        "method",
        "experience",
        "industry",
        "role",
    } and bool(_AFTER_HIRE.search(quote))


def skill_thresholds(label, quotes):
    """Only the named skill's local, unambiguous modifiers can be inferred."""
    key = resume_lookup_key(label)
    levels = set()
    durations = set()
    for quote in quotes:
        for item in _required_skills(quote):
            if (
                item.relation in {"negated", "context"}
                or resume_lookup_key(item.label) != key
            ):
                continue
            if item.proficiency_code:
                levels.add(item.proficiency_code)
            if item.months and not re.search(
                r"不超过|至多|以下|以内|截止|最近|近\s*\d", quote
            ):
                durations.add(item.months)
    result = {}
    if len(levels) == 1:
        result["min_proficiency_code"] = levels.pop()
    if len(durations) == 1:
        months = durations.pop()
        result.update(
            min_value=months if months % 12 else months // 12,
            unit="month" if months % 12 else "year",
        )
    return result


def enumerated_skills(text):
    """Extract each named skill without deciding the strength of the clause."""
    if _ANY.search(text) or _EXAMPLE_MARK.search(text):
        return []
    # A bare closing ‘等’ extends a list. A generic plural ‘等特性’ still
    # describes the named features. An identified substitutable class such
    # as ‘等前端构建工具’ is handled as an open choice by open_skill_groups.
    enumeration = re.search(
        r"(熟练掌握|熟练使用|熟练|精通|掌握|熟悉|了解)\s*([^，,；;。]+?)\s*等(?:特性|技术|知识|基础|原理)?[。；;]?\s*$",
        text,
    )
    if not enumeration:
        return []
    if _PRACTICE.search(enumeration[2]):
        scoped = [
            m
            for m in _required_skills(text)
            if m.kind in {"tool", "skill", "method"}
            and m.relation not in {"negated", "context"}
        ]
        if len(scoped) < 2:
            return []
        return [
            {"kind": m.kind, "label": m.label}
            | (
                {"min_proficiency_code": m.proficiency_code}
                if m.proficiency_code
                else {}
            )
            for m in scoped
        ]
    names = re.split(r"\s*(?:、|以及|和|及)\s*", enumeration[2])
    if len(names) < 2 or any(
        len(name) > 35
        or not _OPEN_TERM.fullmatch(name)
        or generic_skill_fragment(name, text)
        or re.search(r"公司|候选人|身份证|必须|能够|负责|进行|进入|其他|等等", name)
        for name in names
    ):
        return []
    cue = _GRADE.search(enumeration[1])
    grade = PROFICIENCY_CODES[cue[0]] if cue else None
    terms = []
    for name in dict.fromkeys(names):
        exact = next(
            (
                item
                for item in extract_skill_terms(name, declared=True)
                if item.label == name and item.kind in {"skill", "tool", "method"}
            ),
            None,
        )
        terms.append(
            {"kind": exact.kind if exact else "skill", "label": name}
            | ({"min_proficiency_code": grade} if grade else {})
        )
    return terms


def open_skill_groups(text):
    """Parse category and example clauses before commas can separate them.

    An example can demonstrate the actual class, while an explicit class term
    keeps the condition open to other evidence. Never invent an unnamed class.
    """
    text = text.strip("。；; ")
    if enumerated_skills(text):
        return []
    if not _PRACTICE.search(text) or not (_EXAMPLE_MARK.search(text) or "等" in text):
        return []
    # Independent categories can each carry their own examples in parentheses.
    clauses = re.split(
        r"(?<=[)）])\s*(?:以及|及|和|并掌握|并熟悉)(?=[\u3400-\u9fffA-Za-z])", text
    )
    groups = []
    for clause in clauses:
        branch = clause.strip()
        before = after = ""
        examples = ""
        # 严格划开“例如/如”之前的类别与之后的举例。
        mark = _EXAMPLE_MARK.search(branch)
        if mark:
            before = branch[: mark.start()].strip("（(，, ")
            examples = branch[mark.end() :].strip("）) ，,")
        elif "等" in branch:
            before, after = branch.rsplit("等", 1)
            after = after.strip("，,、 ")
            if after and _CATEGORY.search(after):
                examples, before = before, after
            elif after:
                continue
            else:
                # E.g. 具备后端能力，熟悉 nodejs 等. Recover the stated category.
                pieces = re.split(r"[，,]", before)
                if len(pieces) < 2:
                    continue
                context = re.sub(r"扎实|良好|丰富|深厚", "", pieces[-2]).strip()
                if not _CATEGORY.search(context):
                    continue
                before, examples = context, pieces[-1]
        group_label = re.split(r"[，,；;]", before)[-1].strip()
        group_label = _OPEN_STRENGTH.sub("", group_label).strip()
        if (
            not group_label
            or len(group_label) > 28
            or not _CATEGORY.search(group_label)
        ):
            continue
        labels = []
        for token in _EXAMPLE_SPLIT.split(examples):
            token = _OPEN_STRENGTH.sub("", token.strip()).removeprefix("其他").strip()
            if token and len(token) <= 32 and _OPEN_TERM.fullmatch(token):
                labels.append(token)
        # Joined category names are retained for display, with a normalized
        # general subject (e.g. 构建、工程化工具 -> 工程化工具).
        general = re.split(r"[、]", group_label)[-1]
        kind = (
            "method"
            if "方法" in general
            else "tool"
            if general.endswith(("工具", "软件"))
            else "skill"
        )
        cue = _GRADE.search(branch)
        strength = PROFICIENCY_CODES[cue[0]] if cue else None
        if general in {
            "特性",
            "技术",
            "工具",
            "方法",
            "能力",
            "知识",
            "语言",
            "基础",
            "系统",
            "原理",
        }:
            general = branch.strip()
            group_label = general
        # Different cues inside examples remain local to their own example.
        mixed = len(_GRADE.findall(branch)) > 1
        members = list(dict.fromkeys([general, *labels]))
        if len(members) < 2:
            continue
        terms = []
        for member in members[:8]:
            exact = next(
                (
                    item
                    for item in extract_skill_terms(member, kind=kind, declared=True)
                    if item.label == member and item.kind in {"skill", "tool", "method"}
                ),
                None,
            )
            term = {"kind": exact.kind if exact else kind, "label": member}
            if mixed:
                term.update(skill_thresholds(member, [branch]))
            elif strength:
                term["min_proficiency_code"] = strength
            terms.append(term)
        groups.append((group_label, terms))
    return groups
