"""Read explicitly named activities in structured experience descriptions."""

import re

from app.services.knowledge.work_activities import standard_work_activities

# Résumé editors and document converters preserve these list/paragraph boundaries.
_ENTRY = re.compile(
    r"(?:^|[\n；;。])\s*(?:[•●◆\-]|[（(]?[0-9]{1,2}[、.．)）])?\s*"
    r"(?P<label>[\u3400-\u9fffA-Za-z]{3,18})\s*[:：]\s*"
    r"(?P<action>[^\n；;。]{4,})"
)
# A label names a practice. Generic section titles such as 工作内容 do not.
_ACTIVITY = re.compile(
    r"管理|优化|测试|制定|策划|统筹|谈判|审[查核]|结算|运营|协调|撰写|规划|"
    r"验收|整理|支持|安排|联调|排查|跟进|筛选|拓展|搭建|设计|开发|分析|"
    r"实施|维护|培训|采购|核算|沟通|调试|研发|验证|监测|推广|接待"
)
_NEGATED = re.compile(
    r"未(?:曾|能|负责|参与|掌握)|暂无|不(?:负责|涉及|熟悉|会)|无需|待学习"
)


def generic_activity(name):
    """Section headings and unqualified summaries cannot identify a skill."""
    return bool(
        re.fullmatch(
            r"(?:体系|资源|日常|流程|业务|工作)(?:搭建|维护|推进|执行)|.{1,18}从[零0]到[一1].{0,12}",
            name,
        )
    )


def practice_labels(value: str | None) -> list[tuple[str, str]]:
    """Return a label only alongside the action that the source actually describes."""
    results = []
    for match in _ENTRY.finditer(value or ""):
        label, action = match.group("label", "action")
        if (
            label.endswith(("部分", "部分工作", "工作内容", "相关工作"))
            or not _ACTIVITY.search(label)
            or _NEGATED.search(label + action[:12])
        ):
            continue
        quote = match.group().lstrip("\n；;。 ").strip()
        results.append((label, quote[:500]))
    return results


# An activity phrase is not a tool or a role name. Match explicit actions in
# the candidate's own responsibilities; keep the small verb/object vocabulary
# separate from catalog normalization and preserve the source phrase verbatim.
_ACTION_PREFIX = (
    r"^\s*(?:[•●◆\-]|[（(]?[0-9]{1,2}[、.．)）])?\s*"
    r"(?:(?:本人|我)\s*)?(?:(?:亲自|独立|日常|主要|长期|曾经?)\s*)*"
)
_ACTION_ADVERB = r"(?:及时|准确地?)"
_ACTION_OBJECT = re.compile(
    _ACTION_PREFIX + rf"(?:负责\s*)?(?:{_ACTION_ADVERB}\s*)?"
    r"(?:"
    r"(?:处理|受理|跟进|解决)(?P<cases>客户投诉|售后投诉|客诉|(?:售后|客服|服务)工单)"
    r"|(?:解答|回复|受理|处理|接听)(?P<queries>客户咨询|售前咨询|售后咨询|顾客咨询|用户咨询)"
    r"|(?:开展|进行|执行|完成|核对|负责)(?P<stock>库存盘点|仓库盘点|仓储盘点|物资盘点|商品盘点|货物盘点|盘点)"
    r"|(?:办理|登记|核对|执行|完成|处理|跟进|负责)\s*(?:(?:仓库|库房|仓储)(?:的)?\s*)?"
    r"(?P<movement>(?:货物|商品|物资)?(?:出入库|进出库|入库|出库)(?:管理|登记|手续|单据|记录|台账)?)"
    r"|(?:负责|开展|执行)(?P<service>客户服务|售后服务|售前服务|库存管理|仓储管理|库房管理|仓库管理)"
    r")"
    r"(?=$|\s|[,，。；;、]|(?:工作|业务)$|并(?:及时|持续|协调|跟踪|完成|记录|登记|解决)|及|和|与|等|[0-9]+(?:件|次|单))"
)
_NOT_PERSONAL_PRACTICE = re.compile(
    r"培训(?:课程|讲解|材料|资料|PPT)?|分享|学习|熟悉|了解|意向|目标|招聘|计划|"
    r"团队负责|同事负责|协助|配合|观摩|尚未|没有|并未|未曾|未负责|不涉及|不负责|不属于(?:本人|我的)?职责"
)


# A continuation of a team/third-party list does not become the candidate's action.
_OTHER_ACTOR = re.compile(
    r"(?:^|[:,：、，])\s*(?:由\s*)?(?:公司|团队|小组|项目组|部门|同事|主管|伙伴|客户|他人)"
    rf"\s*(?:(?:共同|主要|统一|具体|{_ACTION_ADVERB})\s*)*"
    r"(?:负责|处理|开展|执行|办理|盘点|跟进|解决|实施|完成|核对|登记)"
)
_ACTIVITY_DELIMITERS = re.compile(r"[,，、:：]")


_COLLABORATION = "协同"
_DUTY_ACTIONS = (
    r"完成|执行|处理|核对|复核|整理|维护|记录|登记|接待|联系|编制|审核|跟进|"
    r"制定|交付|编写|检查|更新|统计|组织|沟通|签收|录入"
)
_OTHER_DUTY = re.compile(
    rf"^(?:(?:本人|日常|主动|独立)\s*)?(?:{_DUTY_ACTIONS})\S{{2,}}"
)
_COMPLETE_COLLABORATION = re.compile(
    rf"^\s*(?:与[^,，、:：]{{1,15}})?协同(?:[^,，、:：]{{0,18}})(?:{_DUTY_ACTIONS})\S{{2,}}"
)


def _separate_from_collaboration(index: int, entries: list[str], label: str) -> bool:
    """Accept only after a visibly separate, completed coordination duty."""
    for other, entry in enumerate(entries):
        if _COLLABORATION not in entry:
            continue
        # A short continuation can still be part of the same (possibly shared)
        # action. Never use an incomplete preamble, a following qualifier, or
        # collaboration with this same object to establish personal ownership.
        if (
            other >= index
            or index - other < 3
            or label in entry
            or not _COMPLETE_COLLABORATION.match(entry)
            or not all(_OTHER_DUTY.match(duty) for duty in entries[other + 1 : index])
        ):
            return False
    return True


def responsibility_practices(value: str | None) -> list[tuple[str, str]]:
    """Extract explicitly performed business activities, never title/stack/intent."""
    practices = []
    for clause in re.split(r"[。！？；;\n]", value or ""):
        clause = clause.strip()
        if (
            not clause
            or _NOT_PERSONAL_PRACTICE.search(clause)
            or _OTHER_ACTOR.search(clause)
        ):
            continue
        entries = [
            part.strip() for part in _ACTIVITY_DELIMITERS.split(clause) if part.strip()
        ]
        for index, entry in enumerate(entries):
            if match := _ACTION_OBJECT.match(entry):
                label = match[match.lastgroup]
                if _separate_from_collaboration(index, entries, label):
                    practices.append((label, entry[:500]))
    return practices


def indexed_practice_labels(value):
    """Project only grounded activity names from personal responsibility clauses."""
    labels = dict.fromkeys(label for label, _ in responsibility_practices(value))
    for clause in re.split(r"[。！？；;\n]", value or ""):
        if (
            _NOT_PERSONAL_PRACTICE.search(clause)
            or _OTHER_ACTOR.search(clause)
            or re.search(
                r"协同|辅助|旁听|课程|手册|需求文档|(?:管理|培训|推广)(?:平台|软件|系统)|(?:开发|设计|维护).{0,14}(?:平台|管理系统|软件系统)",
                clause,
            )
        ):
            continue
        labels.update(dict.fromkeys(standard_work_activities(clause)))
    return list(labels)
