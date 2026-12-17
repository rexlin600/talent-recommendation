"""Source excerpts and separately attributable catalog suggestions for retrieval."""

import re
from dataclasses import dataclass
from hashlib import sha256

from app.common.util.search_document import semantic_state, text_key
from app.core.vector.schema import CONTENT_VERSION, MAX_EXPANSION_BYTES, MAX_TEXT_BYTES
from app.services.job.portrait.declarations import is_private_condition_text
from app.services.knowledge.work_activities import (
    ARTIFACT_WORK,
    PRODUCT_FEATURE,
    is_standard_work_activity,
)
from app.services.recommendation.relevance import (
    _CONTEXT,
    _CUSTOMER_OBJECT,
    _UNOWNED,
    _personal_activities,
)

# Match requirements, not occupational objects such as 薪酬核算 or 学历认证系统.
_CONDITION = re.compile(
    r"学历(?!认证)|(?:本科|大专|硕士|博士|高中|中专)(?:及?以上|学历|毕业|优先|起步|起)|"
    r"^(?:本科|大专|硕士|博士|高中|中专|男|女)$|[(（][男女][）)]|"
    r"(?:\d+(?:\.\d+)?|[一二三四五六七八九十两半]+)\s*个?(?:年|月)(?:以[上下]|及以上|起|经验|工作经验)|"
    r"工作经验不限|经验不限|薪酬面议|薪资面议|到岗要求|年龄不限|学历不限|"
    r"工作年限|工作地点|工作城市|工作地址|现居|所在地|期望城市|"
    r"五险|双休|包吃|包住|福利待遇|薪资待遇|薪酬待遇|月薪|底薪|年薪|薪资[：:]|"
    r"\d+\s*(?:[kK](?![a-zA-Z])|元/月)|入职时间|到岗时间|招聘人数|"
    r"接受(?:应届生|实习生|自考)|(?:工资|待遇|上班时间|试岗|试用期|面试安排|工作时间)[：:\t]"
)
_NEGATIVE = re.compile(
    r"从未|并非|不曾|没有|无需|无须|无相关|不需|不接受|不要求|不考虑|不包含|不招|不录用|不要|排除(?![^，,]{0,8}(?:故障|隐患|异常))|无经验|未做|"
    r"(?:不|未)(?:再|曾|直接|实际|独立)?(?:负责|具备|承担|涉及|从事|参与|处理|受理|接触|使用|做过|开展|执行|开发|维护|销售|完成|熟悉|协助|辅助|配合)|"
    r"无.{0,12}(?:工作经验|相关经验|经验要求)|\b(?:never|did not|not responsible)\b",
    re.IGNORECASE,
)
_NOISE = re.compile(
    r"领导交办|上级安排的其他|(?:完成|处理)?其[他它]工作|沟通能力|执行力强|团队合作精神|"
    r"性格开朗|适应能力强|工作态度|认真负责|语言表达能力|"
    r"吃苦耐劳|责任心强|抗压能力|能力强|^(?:个人)?技能[：:]|^(?:相关|工作|项目|行业|类似)?(?:经验|经历|职责|任务|工作|内容|事项)$"
)
_BACKGROUND = re.compile(
    r"^(?:该|本)?(?:团队|小组|同事|部门|公司|他人|项目组|系统|平台|产品|项目)(?:已|共|主要|共同|由|负责|完成|承担|实现|旨在|支持|提供|用于|包含|采用|使用|包括|可|总计)|"
    r"^(?:技术栈|技术环境|项目介绍|项目背景|系统功能|团队成果|服务对象|培训内容|课程[：:]|求职意向)|"
    r"^(?:本人|我)?(?:仅|只)?(?:查看|查阅|汇总|统计).{0,24}(?:处理|回访|开发|维护)(?:数据|记录|情况)|"
    r"^(?:累计|总)?(?:营业额|销售额|销售业绩|业绩|达成率|完成率|营收)[:：\d ]|"
    r"参加.{0,10}培训|接受.{0,10}培训|^(?:仅)?(?:学习|意向|希望|计划|拟|旁听|观摩)|"
    r"^(?:the )?(?:team|system|project|platform)\b",
    re.IGNORECASE,
)
_BULLET = re.compile(r"^(?:[·•●◆-]\s*|[（(]?\d{1,2}[、.．)）]\s*)")
_SENTENCES = re.compile(r"[^。！？；;\r\n]+[。！？；;]*")
_DURATION = re.compile(
    r"(?:^|[，,])\s*(?:至少|具有|具备|要求|需要|有)?\s*(?:\d{1,2}(?:\.\d+)?|[一二三四五六七八九十两半]+)"
    r"(?:\s*[-~至到]\s*\d+)?\s*个?(?:年|月)(?:及?以上|及?以下|以内|起)?\s*"
)
_RESET_ACTOR = re.compile(r"^(?:而|但)?(?:本人|我|独立|亲自|只负责|仅负责|只|仅)")
# An explicit supporting role can occur mid-list. Ignore the qualifier only
# when checking the actor, never in the original wording or its expansions.
_ASSIST = re.compile(
    r"(?:^|[、及并])\s*(?:本人|我)?(?:主动|积极)?(?:协助|辅助|配合)"
    r"(?:团队|小组|同事|部门|他人|客户|公司|项目组)?"
)
_PROFICIENCY = re.compile(r"^(?:仅)?(?:熟悉|了解|掌握|擅长)")
_OWN_TASK = re.compile(r"^(?:主要|直接)?(?:负责|承担|主导|独立完成|亲自|本人|我)")
# A tool list alone does not state what the author did. Unfamiliar work
# descriptions are accepted without testing membership in a verb dictionary.
_TOOL_LIST = re.compile(
    r"[a-zA-Z][a-zA-Z0-9.+#/_-]*(?:\s*[、,，]\s*[a-zA-Z][a-zA-Z0-9.+#/_-]*)*"
)
_GENERIC = {
    "工作内容",
    "工作职责",
    "岗位职责",
    "项目内容",
    "项目描述",
    "工作经验",
    "相关经验",
    "相关工作经验",
    "经验丰富",
    "熟悉",
    "熟练",
    "管理",
    "沟通",
    "执行力",
    "无",
    "不限",
    "无要求",
    "其他",
    "等",
}


@dataclass(frozen=True, slots=True)
class Item:
    text: str
    path: str


def clean(value):
    """Check the source without rewriting its spelling, figures or punctuation."""
    value = (value or "").strip()
    body = _BULLET.sub("", value).strip(" ；;。！？:：")
    if (
        not body
        or body in _GENERIC
        or _CONDITION.search(body)
        or _NEGATIVE.search(body)
        or _NOISE.search(body)
        or is_private_condition_text(body)
    ):
        return ""
    return value if any(ch.isalpha() for ch in body) else ""


def clause_spans(sentence, keep, *, split_list=False):
    """Return literal runs, including original separators and thousands commas."""
    start = end = None
    pattern = (
        r"(?:[^，,、]|(?<=\d),(?=\d{3}(?!\d)))+"
        if split_list
        else r"(?:[^，,]|(?<=\d),(?=\d{3}(?!\d)))+"
    )
    for match in re.finditer(pattern, sentence):
        if keep(match[0].strip()):
            if start is None:
                start = match.start()
            end = match.end()
        elif start is not None:
            yield sentence[start:end].strip()
            start = end = None
    if start is not None:
        yield sentence[start:end].strip()


def _clauses(sentence, personal):
    """An unsafe actor/negation scopes the rest of a list until an explicit reset."""
    blocked = False
    skill_list = False

    def keep(part):
        nonlocal blocked, skill_list
        raw = _BULLET.sub("", part)
        if _RESET_ACTOR.match(raw):
            blocked = False
        if personal and _PROFICIENCY.match(raw):
            skill_list = True
        elif _OWN_TASK.match(raw):
            skill_list = False
        if (
            _NEGATIVE.search(raw)
            or _BACKGROUND.search(raw)
            or PRODUCT_FEATURE.search(raw)
        ):
            blocked = True
        if skill_list:
            return False
        if (
            personal
            and _UNOWNED.search(_ASSIST.sub("", raw))
            and not _CUSTOMER_OBJECT.fullmatch(raw)
        ):
            blocked = True
        return not blocked and clean(raw)

    yield from clause_spans(sentence, keep)


def requirement_spans(value, muted):
    """Preserve skill/experience quotes even beside separate hard conditions."""

    def keep(part):
        return clean(part) and not any(mentions(part, term) for term in muted)

    for sentence in _SENTENCES.findall(value):
        # Do not turn a negated list or a muted duration-qualified phrase
        # into a positive requirement by stripping the qualifier first.
        if not _NEGATIVE.search(sentence) and not any(
            mentions(sentence, term)
            for term in muted
            if _DURATION.match(term) or "、" in term
        ):
            for fragment in _DURATION.split(sentence):
                yield from clause_spans(
                    fragment, keep, split_list=bool(_NOISE.search(fragment))
                )


def sentences(value, *, personal=False):
    for sentence in _SENTENCES.findall(value):
        for line in _clauses(sentence, personal):
            body = _BULLET.sub("", line).strip(" ；;。！？")
            if _TOOL_LIST.fullmatch(body) or len(body.replace("****", "")) < 2:
                continue
            if _CONTEXT.search(body) and not (
                ARTIFACT_WORK.search(body)
                or re.match(
                    r"^(?:本人|我)?(?:搭建|操作|部署|使用|配置|负责|设计|维护|管理|开发|测试|编写|交付|建设|优化|对接)",
                    body,
                )
            ):
                continue
            yield line


def activities(line):
    """Suggest standard terms separately, never as personal qualifications."""
    for clause in re.split("[，,]", line):
        if (
            len(clause) > 256
            or ARTIFACT_WORK.search(clause)
            or _CONTEXT.search(clause)
            or re.search(r"协助|配合|辅助|参与", clause)
        ):
            continue
        for label in _personal_activities(clause):
            if is_standard_work_activity(label):
                yield label


def mentions(text, term):
    # Do not collapse Java into JavaScript or C into C++.
    key = text_key(term)
    if key.isascii():
        return bool(
            re.search(
                r"(?<![a-z0-9+#])" + re.escape(key) + r"(?![a-z0-9+#])", text_key(text)
            )
        )
    return key in text_key(text)


class Passage:
    """Select complete source spans. Give each primary section a chance before filling."""

    def __init__(self, headers, sections, context=(), *, allow_title=False):
        self.expansions = {}
        self.omitted = 0
        self.selected = []
        self.mode = "source"
        seen = set()

        def unique(items):
            for item in items:
                key = text_key(item.text)
                if key and key not in seen:
                    seen.add(key)
                    yield item

        headings = list(unique(headers))
        groups = [list(unique(items)) for items in sections]
        groups = [items for items in groups if items]
        extras = list(unique(context))
        if not groups and not (allow_title and headings):
            return

        # Charge for every newline. Reserve one complete piece of primary
        # evidence even when the heading and that sentence cannot fit together.
        remaining = MAX_TEXT_BYTES + 1
        picked = set()

        def cost(item):
            return len(item.text.encode("utf-8")) + 1

        def take(item):
            nonlocal remaining
            if cost(item) > remaining:
                return False
            picked.add(item)
            remaining -= cost(item)
            return True

        if not groups:
            # A precise, explicitly enabled title is useful even without duties.
            groups = [headings]
            headings = []
            self.mode = "title_only"
        smallest = min((item for group in groups for item in group), key=cost)
        if cost(smallest) > remaining:
            # Leave semantic_state to distinguish too_long from insufficient.
            self.selected = [smallest]
            return
        for item in headings:
            if cost(item) + cost(smallest) <= remaining:
                take(item)
        for group in groups:
            for item in group:
                if take(item):
                    break
        ordered = [*headings, *(item for group in groups for item in group), *extras]
        for item in ordered:
            if item in picked or take(item):
                self.selected.append(item)
            else:
                self.omitted += 1
        if self.mode == "title_only" and len(self.selected) > 1:
            self.mode = "title_context"

    def text(self):
        return "\n".join(item.text for item in self.selected)

    def add_activities(self, fields, muted=()):
        """Keep a separate, bounded ES locator for each normalized term."""
        terms = {}
        for item in self.selected:
            if not item.path.startswith(fields):
                continue
            for term in activities(item.text):
                if term not in muted and not mentions(item.text, term):
                    terms.setdefault(term, {"term": term, "path": item.path})
        if terms:
            self.expansions["activities"] = list(terms.values())

    def expanded_text(self):
        lines = []
        remaining = MAX_EXPANSION_BYTES + 1
        if position := self.expansions.get("position"):
            lines.append(position["quote"])
            remaining -= len(lines[0].encode()) + 1
        for item in self.expansions.get("activities", ()):
            size = len(item["term"].encode()) + 1
            if size <= remaining:
                lines.append(item["term"])
                remaining -= size
        return "\n".join(lines)

    def sources(self, unit):
        # Bind the masked original to its owner separately from input_hash.
        original = unit["source_content"].encode("utf-8")
        scope = unit.get("scope_id", "").encode("utf-8")
        return {
            "version": CONTENT_VERSION,
            "mode": self.mode,
            "paths": list(dict.fromkeys(item.path for item in self.selected)),
            "omitted_count": self.omitted,
            "source_bytes": len(original),
            "source_hash": sha256(scope + b"\0" + original).hexdigest(),
        }

    def publish(self, unit, enabled, source_content=""):
        semantic_state(unit, self.text(), enabled)
        unit.pop("source_content", None)
        unit.pop("semantic_sources", None)
        unit.pop("semantic_expansions", None)
        if unit["input_state"] == "eligible":
            unit["source_content"] = source_content
            unit["semantic_sources"] = self.sources(unit)
            if self.expansions:
                unit["semantic_expansions"] = self.expansions
