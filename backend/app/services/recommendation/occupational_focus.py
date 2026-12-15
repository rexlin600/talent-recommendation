"""Sourced hints for occupational ranking. Never used as qualifying facts.

A title family licenses a small set of comparable actions. Only actions
performed by the candidate in one episode may contribute to that episode's
grade. The same expansion is used by the inverted index and verifier.
"""

import re
from dataclasses import dataclass
from functools import lru_cache

from app.common.util.resume_text_util import resume_compact_key

# Accept a named language as a position title or as a developer qualification
# within that title. Avoid substring pairs such as Java and JavaScript.
_LANGUAGE = r"(?:java|python|php|golang|c\+\+|c#|\.net|javascript|typescript)"
_PROGRAMMER = re.compile(
    rf"(?:高级|资深|初级|中级)?(?:(?P<prefix>{_LANGUAGE})(?:后端|软件|程序|后台)?"
    rf"(?:开发|研发)?(?:工程师|程序员)?|(?:软件|后端|后台|程序)?(?:开发|研发)"
    rf"(?:工程师)?\((?P<suffix>{_LANGUAGE})\))"
)
GRADE_LABELS = {4: "S", 3: "A", 2: "B", 1: "C"}
GRADE_VALUES = {label: value for value, label in GRADE_LABELS.items()}
_SPECIALIST = re.compile(
    r"大数据(?:开发|工程师)|财务实施|贷后运营|(?:^|综合|设备|机电)维修工|运维工程师"
)
_TELECOM = re.compile(r"(?:电信|移动|联通|通信|宽带|运营商)(?:外呼|在线|电话)?客服")
_REPAIR = re.compile(r"(?:综合|设备|机电|水电|物业)?维修(?:工|员|技师|工程师)$")
_REPAIR_ROLES = re.compile(
    r"(?:强电|弱电|水电|维修电|电气安装|电)工(?:程师)?|"
    r"(?:设备|机电|电气)(?:维修|检修|维护|保全)(?:工|员|工程师)|维修钳工"
)
_ROLE_FAMILIES = (
    (
        re.compile(
            r"(?:客户服务|电话客服|客服|呼叫中心坐席|客户服务代表|话务员)(?:专员|经理|人员)?$"
        ),
        "客服",
    ),
    (
        re.compile(r"(?:电信|移动|联通|通信|宽带|运营商)(?:外呼|在线|电话)?客服"),
        "通信客服",
    ),
    (re.compile(r"(?:店员|营业员|门店导购|零售导购|导购员?)$"), "门店零售"),
    (re.compile(r"(?:门店|储备|副|代理)?店长$"), "店长"),
    (re.compile(r"(?:客诉|投诉处理|投诉客服)(?:客服|专员|岗)?$"), "投诉客服"),
    (re.compile(r"(?:服务员|传菜员|餐厅领班)$"), "餐厅服务"),
    (re.compile(r"(?:bd|商务拓展|商务开发)(?:专员|代表|经理)?$"), "商务拓展"),
    (re.compile(r"(?:仓管|仓库管理员|库管员?|仓储管理员)$"), "仓库管理员"),
    (re.compile(r"(?:新媒体|内容|公众号|短视频)运营(?:专员|经理|主管)?$"), "内容运营"),
)
# Phrases that have very different meanings across occupations. Terms that
# describe an unrelated task cannot prove the specialty on their own.
_GENERIC_TASKS = {
    "方案设计",
    "设计方案",
    "问题排查",
    "数据分析",
    "测试报告",
    "实施开发",
    "测试验收",
    "需求分析",
    "性能优化",
    "客户投诉处理",
    "客户关系维护",
    "工单处理",
    "工单记录",
    "客户咨询解答",
    "资料整理",
    "档案整理",
    "活动执行",
}
_DINING_POSITION = re.compile(r"西餐|餐厅|餐饮|酒吧|传菜|日料|火锅|吧台|饭店")
_SUPPORT_ROLE = re.compile(r"行政|助理|内勤|支持|文员|实习")
_STAFFING = re.compile(
    r"(?:岗位|人员|团队|工程师|专员)(?:的)?(?:招聘|培训|面试|考勤|考核)"
)
_REPAIR_HEADING = re.compile(
    r"^(?:[一二三四五六七八九十]+、|\d+[.、])(?:日常)?设备维护与检修$"
)
_MAINTENANCE = ("设备检修", "设备巡检", "水电安装", "维修工单处理")
_COMPLAINT = ("客户投诉处理",)
_COMMUNICATIONS = ("通信业务办理", "通信业务推广")
_ROLE_ACTIONS = (
    (
        "通信业务办理",
        re.compile(
            r"(?:咨询|受理|办理|开通|新增|安装|变更|续约|升级).{0,10}(?:移动营业厅业务|宽带|[45]g套餐|流量套餐)|"
            r"(?:宽带|流量套餐|[45]g套餐)(?:业务)?(?:咨询|受理|新增|办理|开通|变更|续约|升级)"
        ),
    ),
    (
        "通信业务推广",
        re.compile(
            r"(?:推广|推荐|营销|销售).{0,16}(?:移动宽带|联通宽带|电信宽带|宽带业务|流量套餐|[45]g.{0,8}套餐)"
        ),
    ),
    (
        "系统运维",
        re.compile(
            r"(?:平台|系统|桌面|设备|服务器|网络|机房|电站)(?:日常)?运维(?!人员|系统|工程师|岗位|招聘)"
        ),
    ),
    (
        "财税系统支持",
        re.compile(
            r"(?:财务|财税|国税|个税|申报)(?:申报|管理)?(?:软件|系统)(?:使用)?(?:过程当?中)?(?:的)?"
            r"(?:问题解决|配置|部署|实施|技术支持|故障排查)"
        ),
    ),
    (
        "贷后催收",
        re.compile(
            r"(?:贷后|信用卡|贷款|逾期|电话|短信)催收(?!培训|系统|话术|软件|流程|合同|货款|发票)"
        ),
    ),
    (
        "餐厅服务",
        re.compile(
            r"(?:负责|协助顾客|为(?:顾客|客人|客户))(?:点餐|点菜|传菜|上菜|摆台)|"
            r"餐厅(?:点餐|点菜|传菜|上菜|迎宾)|(?:接待|引导)顾客点餐"
        ),
    ),
    (
        "内容运营",
        re.compile(
            r"(?:公众号|短视频|新媒体|小红书|抖音)(?:账号|内容|视频|图文|日常)?(?:文案|运营|编辑|策划)|"
            r"(?:运营|编辑|策划)(?:微信)?(?:公众号|短视频|小红书|抖音)(?:账号|内容)?"
        ),
    ),
    (
        "数据开发",
        re.compile(
            r"(?:数据仓库|数据平台|数仓|数据集市|大数据|etl)(?:系统|流程|任务)?(?:设计|搭建|开发|调优|建模)|"
            r"(?:开发|搭建|设计)(?:数据仓库|数据平台|数仓|数据集市|etl任务)"
        ),
    ),
    (
        "电气设备安装",
        re.compile(
            r"(?:新能源生产线|变压器柜|供电系统|电气元件|配电柜|光伏设备|电气设备).{0,14}安装"
            r"(?!资料|计划|手册|培训)"
        ),
    ),
)
_TECH_ACTION = re.compile(
    rf"(?:使用|通过|采用|基于|运用|用|负责)\s*({_LANGUAGE})(?![a-z])"
    r"(?:\s*ee)?(?:框架)?(?:进行|完成|实现|从事|后端|后台|软件|系统|项目|模块|的|\s){0,5}(?:开发|研发)"
)


@lru_cache(maxsize=4096)
def developer_key(title):
    normalized = resume_compact_key(title or "")
    if match := _PROGRAMMER.fullmatch(normalized):
        return (match["prefix"] or match["suffix"]) + "开发"
    return None


@lru_cache(maxsize=4096)
def family_terms(title):
    name = resume_compact_key(title or "")
    terms = [term for pattern, term in _ROLE_FAMILIES if pattern.search(name)]
    if key := developer_key(name):
        terms.append(key)
    if _REPAIR.fullmatch(name) or _REPAIR_ROLES.fullmatch(name):
        terms.append("设备维修工")
    return tuple(terms)


def specific_activities(clause):
    """Input passed the actor and source checks in relevance._own_clauses."""
    text = resume_compact_key(clause)
    for topic, pattern in _ROLE_ACTIONS:
        if pattern.search(text):
            yield topic
    if language := _TECH_ACTION.search(text):
        yield language[1] + "开发"


@dataclass(frozen=True)
class Focus:
    actions: tuple[str, ...] = ()
    specialist: bool = False
    bank: bool = False
    service: bool = False
    sales: bool = False

    def core(self, match):
        if match.dimension != "work_content":
            return False
        if match.work_basis == "role_practice":
            # “本人从事客服” alone cannot establish complaint handling.
            return not self.actions
        if self.actions:
            # An action whose object was verified in its original episode
            # may have a more specific label than the published duty.
            if getattr(match, "semantic_origin", None):
                if self.bank and match.target == "金融投诉处理":
                    return True
                if self.actions == _MAINTENANCE and match.target == "设备巡检维护":
                    return True
            return match.target in self.actions and match.target != "维修工单处理"
        if self.sales:
            return match.target in {
                "客户开发",
                "客户拜访",
                "渠道开发",
                "销售目标达成",
                "市场开发",
            }
        return not self.specialist or match.target not in _GENERIC_TASKS


@lru_cache(maxsize=2048)
def _focus(title, industries):
    if language := developer_key(title):
        return Focus((language,), specialist=True)
    if _REPAIR.fullmatch(title) and not title.endswith("工程师"):
        return Focus(_MAINTENANCE, specialist=True)
    if _TELECOM.search(title):
        return Focus(_COMMUNICATIONS, service=True)
    if "运维工程师" in title:
        if "制造业" in industries or "电力" in industries:
            return Focus(("设备巡检", "设备检修", "电气设备安装"), specialist=True)
        return Focus(("系统运维",), specialist=True)
    if "财务实施" in title:
        return Focus(("财税系统支持",), specialist=True)
    if "贷后运营" in title or "电话催收" in title:
        return Focus(("贷后催收",), specialist=True)
    if "大数据" in title:
        return Focus(("数据开发",), specialist=True)
    if "服务员" in title and ("餐饮" in industries or "餐厅" in title):
        return Focus(("餐厅服务",))
    if "运营" in title and ("内容运营" in title or "新媒体" in title):
        return Focus(("内容运营",))
    if "客诉" in title or "投诉处理" in title:
        return Focus(
            _COMPLAINT,
            service=True,
            bank="银行" in title or "银行" in industries or "银行业" in industries,
        )
    return Focus(specialist=bool(_SPECIALIST.search(title)), sales="销售" in title)


def occupational_focus(target):
    positions = target.get("positions") or ()
    title = resume_compact_key(positions[0]["label"]) if positions else ""
    if "运营" in title and any(
        "内容运营" in ((item.get("evidence") or {}).get("quote") or "")
        for item in target.get("work_content", ())
    ):
        title = "内容运营"
    return _focus(
        title,
        tuple(item["label"] for item in target.get("industries", ())),
    )


def duty_targets(target, focus):
    duties = list(target.get("work_content") or ())
    actual = {item["label"] for item in duties}
    duties.extend({"label": topic} for topic in focus.actions if topic not in actual)
    return duties


def scope_grade(focus, items):
    """Evaluate only matches originating in the very same work/project record."""
    same = any(m.relation == "same_position" for m in items)
    role = same or any(m.relation == "role_family" for m in items)
    industry = any(m.relation == "industry" for m in items)
    core = any(focus.core(m) and not _STAFFING.search(m.matched) for m in items)
    if (
        focus.sales
        and not core
        and role
        and all(
            _SUPPORT_ROLE.search(m.matched) for m in items if m.dimension == "position"
        )
    ):
        return 1
    if focus.actions == ("餐厅服务",):
        if role and core:
            return 4
        if role and (
            industry
            or any(
                _DINING_POSITION.search(m.matched)
                for m in items
                if m.dimension == "position"
            )
        ):
            return 3
        return 2 if role or core else 1
    if focus.actions == ("内容运营",) and core and role:
        return 4 if same else 3
    if focus.actions == ("内容运营",) and not core:
        return 2 if role else 1
    if focus.specialist and not role:
        # An installation, ticket log, heading or administration of repairs is
        # a related task, but does not establish a hands-on repair position.
        if any(m.target in {"财税系统支持", "电气设备安装"} for m in items):
            return 1
        if core and all(
            m.target == "设备检修"
            and (
                _REPAIR_HEADING.fullmatch(m.matched)
                or _SUPPORT_ROLE.search(m.experience_label or "")
            )
            for m in items
            if focus.core(m)
        ):
            return 1
    if focus.specialist and not (role or core):
        # Following up repair tickets is adjacent experience, not repair work.
        return 1 if any(m.target == "维修工单处理" for m in items) else 0
    if focus.bank:
        bank = any(
            m.relation == "industry" and ("银行" in m.matched or "银行" in m.target)
            for m in items
        )
        if bank and core:
            return 4 if role else 3
        if core or same or (bank and role):
            return 2
        return 1 if role or any(m.dimension == "work_content" for m in items) else 0
    if focus.service:
        if core:
            return 4 if role else 2
        return 2 if same else 1
    if core and (same or role and industry):
        return 4
    if same or (role and (core or industry)) or (core and industry):
        return 3
    if role or core:
        return 2
    return 1
