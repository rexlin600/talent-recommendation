"""Compile adopted job lines into individually editable, source-bound duties."""

import re
from hashlib import sha256
from unicodedata import normalize

from app.schemas.job.scoring import DutyAction, DutyCheck
from app.services.job.portrait.declarations import is_private_condition_text
from app.services.job.portrait.work_actions import default_action, duty_override

ACTION = re.compile(
    r"商务谈判|签约|签署|招商|拓客|回款|搭建|建设|开发|开拓|设计|维护|管理|实施|销售|运营|"
    r"研发|生产|诊断|操作|驾驶|交付|指导|执行|拓展|服务|采购|培训|分析|编写|审核|优化|策划|"
    r"接待|受理|推广|落地|运维|测试|挖掘|招聘|投放|组织|施工|验收|推进|跟进|跟踪|盘点|使用|"
    r"走访|调试|检验|质量控制|巡检|排查|排班|配置|定制|制定|规划|处理|入库|出库|对账|结算|拜访|配送|"
    r"谈判|带领|培养|制作|统筹|引进|整理|编制|编码|装配|安装|清洁|接听|核算|收银|"
    r"标注|分拣|检修|勘测|测量|调解|调研|对接|巡查|跟单|录入|报价|量房|签订|核对|联调|修复|验证|回访|撰写|"
    r"直播(?!间|话术|时长|数据|平台|运营|系统|设备|技术|方案|软件)|开播|讲解|解答|陈列(?!区域|检查)|"
    r"补货|上架|理货|售卖|推销|推荐|拍摄|核销"
)
_PREFIX = re.compile(
    r"^(?:(?:岗位职责|工作内容|主要职责|职责)\s*[:：]|[\s、.．()（）\d一二三四五六七八九十]+[、.．)）]\s*)"
)
_SKIP = re.compile(
    r"^(?:不接受|不考虑|不要求|无需|无须|排除|不得|拒绝|禁止|不招|不具备|任职要求|任职资格|"
    r"上班时间|薪资|薪酬|试用期|周期要求|终试规则|面试安排|公司介绍|公司简介|福利|岗位要求|工作地点|能力优秀)|"
    r"(?:者优先|加分项?)$"
)
_GENERIC = {
    "工作",
    "岗位",
    "相关",
    "不限",
    "负责",
    "独立",
    "完成",
    "优秀",
    "良好",
    "有经验",
    "经验",
    "参与",
    "其他",
    "熟练",
    "能力",
    "进行",
    "主导",
    "协助",
    "表达能力",
    "沟通能力",
    "任务",
    "公司",
    "具有",
}
_NON_OBJECT = {
    "确保",
    "完善",
    "相关问题",
    "问题",
    "及时",
    "日常",
    "涵盖",
    "提升",
    "展示",
    "目标",
    "牵头",
    "情况",
    "进度",
    "真实",
    "专业",
    "模块",
    "体系",
    "制度",
}
_PREFIX_ROLE = re.compile(
    r"^(?:(?:本人|独立|主要|所在项目的|项目现场的|正式|承担|负责|主导|参与|协助|完成|配合|实施|开展|进行|对(?!应)|的|分管|以及|并|和|与|及(?!时)|从事)\s*)+"
)
_SUFFIX = re.compile(
    r"(?:的|及|或|和|与|并|相关|进行|负责|工作|任务|业务|等|以及|完成)+$"
)


def normalized(value):
    return re.sub(r"[\s。，、：；:;,]+", "", normalize("NFKC", value)).casefold()


def invalid_action(text):
    return (
        len(normalized(text)) < 2
        or normalized(text) in _GENERIC
        or _SKIP.search(text)
        or is_private_condition_text(text)
        or re.search(r"^(?:本人)?(?:未|不|没|无(?!障碍|人机|线)|禁止|否认)", text)
    )


_BRACKETS = re.compile(r"（[^（）]*）|\([^()]*\)|【[^【】]*】")
_META = re.compile(
    r"^(?:要求[:：]|任职要求|经验要求|具备|熟练|熟悉|了解|学习|掌握|须有|优先|年龄|学历|工作经验|参加培训|阶段性考核|通过培训|通过考核|应试|.{0,12}阶段性考核|考核|试岗|培训测试|"
    r"应聘|试用|已通过|有.{0,20}经验|入职|通过.{0,6}考核)|(?:通过|完成|参加).{0,6}考核(?:与测试|测试|$)|(?:培训|学习|考核|测试)期间|参加.{0,16}培训|"
    r"服从.{0,6}安排|上级.{0,6}交办|其他.{0,8}任务|未提出|无需|无须|不负责|不参与|不涉及|不要求"
)
_NOUN = re.compile(
    r"^(?:工程师|专员|经理|主管|图纸?|人员|岗位|经验|能力|团队|部门|水平|知识|要求|流程|记录|技术栈|相关经验)$"
)
_HEADING = re.compile(r"^[^，,、。:：]{1,16}[:：]\s*")
_SEPARATORS = re.compile(
    r"[，,、]|以及|(?<!参)与|(?<!涉)及(?!时)|(?:并且|并)(?=独立|主导|承担|负责|参与|协助)"
)
_PREFIX_ACTION = re.compile(
    r"^(?:要求|应当|须要|需|能够|可以|可|能|按时|定期|及时|正式|全面|全程|按要求|依托|做好|有效|逐步|积极|主要|上门|实地)+"
)
_CONSTRAINT = re.compile(
    r"^(?:同一|同时|先后|之后|基于上述|该客户|上述|且需|并完成|并跟进)"
)
_ATOMIC = {
    "商务谈判",
    "量房",
    "调解",
    "拓客",
    "分拣",
    "回款",
    "签约",
    "收银",
    "补货",
    "理货",
}


def _fragments(label):
    """Preserve the original quote. Split only independent actions, outside brackets."""
    shadow = _BRACKETS.sub(lambda m: " " * len(m[0]), label)
    start = 0
    for delimiter in _SEPARATORS.finditer(shadow):
        left = shadow[start : delimiter.start()].strip()
        right = shadow[delimiter.end() :]
        next_break = _SEPARATORS.search(right)
        right = right[: next_break.start()] if next_break else right
        if _CONSTRAINT.search(right.strip()) or not ACTION.search(right):
            continue
        # Lists of business objects and lists of shared-object verbs are one
        # responsibility. Never turn a list of nouns into independent checks.
        if (
            not ACTION.search(left)
            and not _META.search(left)
            and not re.search("正式参与|有明确职责", right)
        ):
            continue
        if delimiter[0] in {"、", "与", "以及", "及"} and (
            len(right.strip()) <= 2 or len(left) <= 2
        ):
            continue
        part = label[start : delimiter.start()].strip()
        if part:
            yield part
        start = delimiter.end()
    if part := label[start:].strip():
        yield part


def _target(text):
    body = _PREFIX_ACTION.sub("", text.strip("，；、。,: "))
    clean = _SUFFIX.sub("", _PREFIX_ROLE.sub("", body)).strip()
    clean = re.sub(r"^(?:店长|主管|经理|同事)(?:进行|完成|开展)", "", clean)
    clean = re.sub(r"^好?(?:日常的|常规的)", "", clean)
    if (
        1 < len(clean) <= 64
        and clean not in _GENERIC
        and clean not in _NON_OBJECT
        and not re.search(
            r"指令将|的直接领导下|保质保量|^包括|^根据|^(?:按照|依据).+规定", clean
        )
        and not _NOUN.fullmatch(clean)
    ):
        return clean


# Stand-alone subject headings or instructions mention an activity without
# making it a responsibility. Keep their original line in the source archive.
_HEADING_ONLY = re.compile(
    r"^(?:[一二三四五六七八九十\d.、 )]*)(?:[\w\s]{1,15})"
    r"(?:规范|标准|准则|规范及质量要求|标准及质量要求|质量要求|考核要求|注意事项|培训内容|任职资格|模块|管理报表等?)$"
)
_SYSTEM_TASK = re.compile(
    r"(?P<subject>[\w]{2,18}(?:系统|平台|模块|软件|应用))(?:的|进行)?"
    r"(?P<verb>设计|开发|测试|验收|维护|配置|实施|调试|运维)(?:工作)?$"
)
_CLOSED_TASK = re.compile(
    r"(?P<subject>出入库|进出库|入库|出库|[\w]{2,15}(?:团队|流程|物业|物料|资料|数据|合同|需求|报表|方案|质量|部门|门店))"
    r"(?:的|进行|日常|常规|日常的|动态|统一)*"
    r"(?P<verb>审核|验收|管理|编制|分析|维护|检查|核对|整理)(?:工作|任务|业务)?$"
)
_JOINED_TASK = re.compile(
    r"[、，,:：]|以及|同时|并|和|与|协助|协同|之后|跟进|参与|及(?!时)"
)

# Equivalent names of the *same* object, scoped to its use. Publish them
# with the editable default rule. A saved check can remove any alternative.
_OBJECT_FORMS = (
    ({"验收", "管理", "核对", "审核", "检查"}, ("出入库", "进出库")),
    ({"录入", "核对", "整理", "管理", "审核", "编制"}, ("库存台账", "库存台帐")),
    ({"处理", "跟进", "跟踪", "受理"}, ("客户投诉", "客诉")),
    ({"撰写", "编制", "编写"}, ("运维报告", "运行维护报告")),
)


def _default_check(label, title):
    special = duty_override(label, title)
    if special is False:
        return None
    check = special or prefill(label, defaults=True)
    if check:
        for action in check["actions"]:
            objects = action["objects"]
            for verbs, forms in _OBJECT_FORMS:
                if action["action"] in verbs and any(t in forms for t in objects):
                    objects.extend(t for t in forms if t not in objects)
    return check


_DOCUMENT_TASK = re.compile(
    r"(?:按要求|定期)?(?P<verb>编制|编写|制定|撰写|审核|整理|核对|录入)"
    r"(?:详细的?|日常的?)?(?P<subject>[\w]{2,15}(?:清单|台[账帐]|方案|报告|计划|用例|记录|报表|合同|档案))"
    r"(?:的?工作)?$"
)
_OBJECT_ACTIONS = re.compile(
    r"(?P<subject>[\w]{2,16}(?:档案|台账|资料|数据|文档|记录|信息|报表|用例))的?"
    r"(?P<first>整理|编辑|收集|核对|录入|设计|编写|审核|维护|更新)"
    r"(?:、|和|与|及|并)(?P<second>完善|更新|校验|核对|审核|归档|维护|整理)(?:工作)?$"
)
_GOAL = re.compile(
    r"^(?:提升|提高|改善|展示|确保|保障|保证).{1,28}(?:完整|准确|效率|口碑|水平|素质|稳定性|安全性|有效性)$"
)
_IMPLEMENTATION = re.compile(
    r"(?:确保|推动|推进)?(?P<subject>设计|[\w]{0,14}(?:方案|计划|项目|体系|流程|策略|制度))的?落地(?:实施)?$"
)
_OPERATIONS = re.compile(
    r"(?:全面)?(?:主持|负责)?(?P<subject>[\w]{0,10}(?:门店|店面|店铺|网点|商城|平台))的?日常运营(?:管理)?(?:工作)?$"
)
_PROCEDURE = re.compile(
    r"^按(?:照)?[\w]{1,16}(?:制度|规定|指引|规范)(?:保质保量|按时|及时)?(?=完成|负责|开展|进行)"
)


def _specific_task(part):
    """Sales data analysis and sales team management do not assert personal sales."""
    value = _PREFIX_ROLE.sub("", part.strip())
    if task := _SYSTEM_TASK.fullmatch(value):
        return DutyAction(action=task["verb"], objects=[task["subject"]])
    if task := _IMPLEMENTATION.fullmatch(value):
        return DutyAction(action="落地", objects=[task["subject"]])
    if task := _OPERATIONS.fullmatch(value):
        return DutyAction(action="运营", objects=[task["subject"]])
    document = _DOCUMENT_TASK.fullmatch(value)
    if document and not _JOINED_TASK.search(document["subject"]):
        return DutyAction(action=document["verb"], objects=[document["subject"]])
    task = _CLOSED_TASK.search(value)
    if not task:
        return None
    if task["subject"] not in {"出入库", "进出库", "入库", "出库"} and (
        task.start() != 0
        or _JOINED_TASK.search(value)
        or (len(list(ACTION.finditer(value))) < 2 and "进行" not in value)
    ):
        return None
    return DutyAction(action=task["verb"], objects=[task["subject"]])


def prefill(text, *, defaults=False):
    """User-authored checks stay literal. Defaults also accept curated equivalents."""
    if invalid_action(text):
        return None
    text = normalize("NFKC", text).strip(" \t\u200b\ufeff")
    if _META.search(text):
        return None
    text = _BRACKETS.sub("", text)
    text = _HEADING.sub("", text)
    if _META.search(text) or (
        _HEADING_ONLY.fullmatch(text)
        and not re.search(
            r"主导|负责|制定|编制|发布|执行|审核|编写|设计|修订|开发|维护|配置|测试",
            text,
        )
    ):
        return None
    role = (
        "independent"
        if "独立" in text
        else (
            "participant"
            if re.search(
                r"参与|配合|协助", re.split(r"[，,]", text, 1)[0] if defaults else text
            )
            else "owner"
        )
    )
    actions = []
    for part in re.split(
        r"[，,]|并且|并(?=完成|负责|跟进|独立|向|对|与|制定|提出)", text
    ):
        part = _PROCEDURE.sub("", part.strip())
        if _GOAL.fullmatch(part) or re.fullmatch(
            r"(?:促使|提升|提高|达成|完成)?(?:销售|营业)(?:业绩|额)?目标(?:达成)?", part
        ):
            continue
        if defaults and (task := default_action(part)):
            if task not in actions:
                actions.append(task)
            continue
        if shared := _OBJECT_ACTIONS.fullmatch(_PREFIX_ROLE.sub("", part)):
            for verb in (shared["first"], shared["second"]):
                action = DutyAction(action=verb, objects=[shared["subject"]])
                if action not in actions:
                    actions.append(action)
            continue
        if task := _specific_task(part):
            if task not in actions:
                actions.append(task)
            continue
        # A verb that only modifies another action's object (设计图纸,
        # 销售数据, 测试用例) is not an additional requirement.
        matches = []
        for candidate in ACTION.finditer(part):
            remainder = part[candidate.end() :]
            if candidate[0] == "直播" and re.search(
                "准备|配合|协助|运营", part[: candidate.start()]
            ):
                continue
            if re.match(
                r"工程师|专员|人员|经理|主管|岗|图(?:纸|等|$)|能力|经验|规范|标准|要求|全过程|全流程|过程记录|案例集|协议$|的?使用量$|目标$|中心经理|模块(?:、|$)",
                remainder,
            ):
                continue
            if matches and (
                re.match(
                    r"报告|用例|数据|方案|任务|记录|环境|需求|标准|过程|工单|团队|部门|计划|流程",
                    remainder,
                )
                or candidate[0] == "回款"
                and matches[-1][0] in {"跟进", "跟踪"}
            ):
                continue
            matches.append(candidate)
        for index, match in enumerate(matches):
            stop = matches[index + 1].start() if index + 1 < len(matches) else len(part)
            tail = _target(part[match.end() : stop])
            head = _target(part[: match.start()]) if index == 0 else None
            target = tail or head
            verb = match[0]
            # Preserve completion requirements; a goal is not a completed result.
            result = None
            if re.search("完成$|达成$", part[: match.start()]):
                result = part[match.start() - 2 : match.end()]
            if verb in {"签约", "签署"} and "完成" in part:
                result = "完成" + verb
            if target and is_private_condition_text(target):
                return None
            if not (target or result or verb in _ATOMIC):
                continue
            if target and (
                len(target) > 24
                or re.search(r"等维度|培训期间|学习|录用|面试|试用期", target)
            ):
                continue
            value = DutyAction(
                action=verb, objects=[target] if target else [], result=result
            )
            if value not in actions:
                actions.append(value)
    if not actions:
        return None
    if len(actions) > 3:
        # A long list is usually an environment, product list or partial sentence.
        # Retain it as a manual item instead of forcing one impossible event.
        return None
    return DutyCheck(actions=actions, responsibility=role).model_dump(mode="json")


def core_rows(duties):
    seen = set()
    for line in duties:
        source = line["duty_id"].rsplit("/", 1)[0]
        for part in (
            part
            for segment in re.split(r"[。；;\n]", line["text"])
            for part in _fragments(segment)
        ):
            label = _PREFIX.sub("", part.strip()).strip("：:，, 、\u200b\ufeff")
            key = normalized(label)
            if (
                not key
                or key in seen
                or invalid_action(label)
                or len(label) > 512
                or _META.search(label)
            ):
                continue
            seen.add(key)
            spec = _default_check(label, line.get("job_title") or "")
            if not spec and not re.search(
                r"负责|独立|主导|承担|协助|参与|执行|开展", label
            ):
                continue
            ref = sha256(f"{source}\0{key}".encode()).hexdigest()[:24]
            yield {
                "id": f"core-{ref}",
                "label": label,
                "tier": "core",
                "kind": "responsibility_scope",
                "basis": "source",
                "use_rank": True,
                "use_recall": True,
                "source": source,
                "check": spec,
                "evidence": [
                    {
                        "source_table": source.split("/")[1],
                        "source_id": source.split("/")[2],
                        "field": source.rsplit("/", 1)[1],
                        "quote": label,
                    }
                ],
            }
