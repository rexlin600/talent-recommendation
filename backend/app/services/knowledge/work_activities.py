"""Comparable professional activities grounded in the supplied sentence."""

import re
import unicodedata
from functools import lru_cache

from app.common.util.term_text import term_text
from app.services.job.portrait.declarations import is_private_condition_text
from app.services.knowledge.skill_terms import extract_skill_terms

# Equate different ways of naming the same business activity. Each pattern names
# both the action and its object. A tool, an employer or a bare verb is not a task.
_ACTIVITY_NAMES = {
    "客户开发": r"(?:客户|客源)(?:开发|拓展|开拓)|(?:开拓|拓展|开发)(?:新|潜在|目标|渠道|大)?客户|拓客|(?<!收)(?<!赢)获客(?!户)|获取(?:新|潜在|目标)客户",
    "渠道开发": r"(?:拓展|开发|开拓)(?:新)?渠道|渠道(?:拓展|开发|开拓)",
    "客户拜访": r"(?:走访|拜访)(?:终端|门店|客户)|(?:门店|终端|客户)(?:路线)?拜访",
    "客户关系维护": r"(?:维护|维系)(?:现有|已有|老)?客户(?:关系)?|(?:终端)?客情(?:关系)?(?:维护|维系)|客户关系维护",
    "餐台清洁": r"(?:餐台|餐桌|吧台)(?:的)?(?:环境卫生|卫生清洁|清洁消毒|清洁)",
    "商品陈列": r"(?:货架|终端|门店|商品|货品|产品|堆头|冰柜)(?:的)?陈列|陈列(?:商品|货品)|(?:上架陈列|陈列摆放)",
    "终端补货": r"陈列补货|(?:门店|终端|商品|货架)补货|补充货架(?:商品|库存)",
    "销售回访": r"(?:电话|售后|定期)回访客户|客户回访",
    "竞品监测": r"(?:监控|收集|监测)(?:竞品|竞品价格)|竞品(?:动态|价格)(?:监测|监控)",
    "前端性能优化": r"前端(?:性能|技术)优化|优化前端性能",
    "用户体验改进": r"(?:产品易用性|用户体验)(?:改进|优化)|优化(?:产品易用性|用户体验)",
    "技术调研": r"(?:前沿|新)?技术(?:调研|研究)|调研(?:前沿|新)技术",
    "商品铺货": r"(?:渠道|门店|商品|产品|品类|终端)铺货|完成铺货",
    "促销活动执行": r"(?:开展|执行|实施|组织)(?:门店|商品|节庆|终端)?促销(?:活动)?|促销活动(?:执行|落地)",
    "销售回款": r"(?:跟进|追踪|催收|跟踪)回款|货款(?:回笼|催收)|销售回款",
    "客户投诉处理": (
        r"(?:处理|解决|跟进|受理|承接|接收|协调)(?:客户|顾客|用户|售后)?(?:升级)?(?:投诉|客诉)|"
        r"(?:投诉|客诉)(?:处理|受理)|"
        # OCR can insert a couple of extra glyphs before 客户. Require an
        # explicit object and conjunction; never join independent tasks.
        r"(?:处理|受理|承接|解决)(?![^，。]{0,2}(?:同事|他人|不|未))[㐀-鿿]{0,2}"
        r"(?:客户|顾客|用户)(?:的)?(?:意见|咨询|建议|异议)(?:和|及|与)\s*(?:投诉|客诉)"
    ),
    "套餐变更": r"套餐(?:迁转|升级|变更|变更办理)|(?:升级|变更|迁转)(?:电信|移动|用户)?套餐",
    "客户权益服务": r"(?:客户|会员|用户)?权益(?:讲解|服务|办理|发放)",
    "客户咨询解答": r"(?:解答|回复|接听|受理)(?:客户|顾客|用户|售前|售后)(?:咨询|疑问|问题)|(?:客户|顾客|用户)咨询(?:解答|回复)|(?:用户|客户)(?:问题|疑问)(?:解答|答复)|(?:解答|答复)(?:用户|客户)(?:问题|疑问)",
    "工单处理": r"(?:登记|录入|受理|跟进|处理|对接)(?:服务|客服|售后)?工单|工单(?:流转|处理|跟进|录入)|工单系统录入",
    "工单记录": r"(?:记录|登记|录入|填写)(?:服务|客服|售后)?工单|工单(?:记录|登记|录入)",
    "库存盘点": r"(?:库存|货品|仓库|商品|物资|货物)盘点|盘点(?:库存|商品|货物|物资)",
    "出入库管理": r"(?:货物|物资|商品|仓库)?(?:出入库|进出库)(?:管理|登记|办理|台账)|办理(?:商品|货物)?出入库",
    "收银结算": r"收银(?:结算|对账)|(?:收银台|柜台)收款",
    "前端开发": r"(?:web\s*)?前端(?:功能|页面|组件|系统)?(?:开发|实现)|(?:开发|实现)(?:web\s*)?前端(?:页面|组件|功能)",
    "测试用例设计": r"(?:编写|编制|设计)(?:并执行)?(?:功能|软件|自动化)?测试用例|测试用例(?:设计|编写)",
    "自动化测试": r"(?:自动化测试|测试自动化)(?!岗位)|(?:编写|开发)(?:自动化)?测试脚本",
    "性能测试": r"性能测试|测试(?:软件|系统)性能",
    "需求分析": r"(?:产品|项目|业务|软件|用户)需求分析|分析(?:项目|软件|系统)需求",
    "薪酬核算": r"(?:月度)?(?:薪酬|薪资|工资)核算|核算(?:员工)?(?:工资|薪酬|薪资)",
    "考勤管理": r"考勤管理|核对(?:员工)?考勤(?:记录|数据)?|(?:统计|汇总)(?:员工)?考勤",
    "应收账款核对": r"(?:核对|核算|管理)应收账款|应收账款(?:核对|对账)",
    "短视频剪辑": r"(?:短)?视频(?:素材)?(?:剪辑|剪辑制作)|剪辑(?:短)?视频",
    "广告投放": r"(?:广告|信息流)(?:投放|投流)|投放(?:信息流)?广告",
    "设备检修": (
        r"(?:维护检修|检修|维修|保养)(?:生产|机电|机械)?设备|"
        r"设备(?:的|进行)?(?:故障|日常|定期)?(?:检修|维修|维护|保全|保养)(?!方式|计划|资料|记录|手册)"
    ),
    "设备巡检": r"(?:设备|配电(?:房|室|系统)?)(?:的|进行)?(?:日常|定期)?(?:巡检|巡查|巡视)|(?:巡检|巡视|巡查)(?:设施|配电|机电)?设备",
    "水电安装": r"(?:水电(?:设施)?安装|安装水电设施)",
    "维修工单处理": r"(?:处理|对接|跟进)(?:前台|工程)?(?:维修工单|工单维修|维修单)|(?:工程维修单|维修工单)(?:处理|跟进|台账)",
}
_ACTIVITY_PATTERNS = [
    (label, re.compile(pattern, re.IGNORECASE))
    for label, pattern in _ACTIVITY_NAMES.items()
]
_ACTION = re.compile(
    r"开发|拜访|巡检|巡查|巡逻|监控|维护|核算|分析|设计|研发|检测|诊断|测试|调试|检修|"
    r"加工|拍摄|剪辑|排查|安装|收银|结算|采购|盘点|接待|分拣|拣货|打包|接听|受理|回访|"
    r"研究|调研|优化|改进|催收|核对|执行|绘制|施工|测量|策划|制作|运营|投放|陈列|结账|审核|焊接|配送|报关|标注"
)
_PREFIX = re.compile(
    r"^(?:[（(]?[\d一二三四五六七八九十]+[、.)）．]|[•●◆\s-]|本人|主要|独立|日常|负责|从事|开展|完成|执行|进行|承担|做好|定期)+"
)
_NOT_ACTIVITY = re.compile(
    r"薪资待遇|五险|假期|工资待遇|上班时间|学历|身份[证份]|领导交办|其他工作|以[上下]学历|优先|任职要求|加分|(?:经验|能力)要求|意向|感兴趣|熟悉|了解|学习|希望|不(?:负责|涉及|从事)|无需|没有|未曾|未负责|"
    r"(?:不|未)(?:直接|实际|独立)?(?:处理|受理|接收|承接|解决|检修|巡检|维护|记录|录入|登记)"
)
_NOT_LABEL = re.compile(
    r"公司|集团|具备|能够|可以|保证|确保|需要|较强|上级|各种|其他|过程|高效|落实|实现|推进|严格|^(?:按|与|依|以|将|对|解决|跟进|涵盖|配合)|步骤|等维度|目标达成|团队合作|沟通协调|及时反馈|日常工作|经验$|经历$|经验丰富|配合|协助|\d{3}|[：:（）()]"
)
_BUILT_ARTIFACT = re.compile(
    r"(?:开发|设计|搭建|维护|优化)(?P<object>[\u3400-\u9fffA-Za-z]{2,15}(?:系统|平台|培训课程|模块|接口))"
)
# A software feature and the business activity it supports have different actors.
PRODUCT_FEATURE = re.compile(
    r"(?:系统|平台|软件|模块|工具|项目|产品)(?:用于|主要用于|提供|实现|支持|可以|可用于|功能[：:]|旨在|采用|包含)"
)
ARTIFACT_WORK = re.compile(
    r"(?:开发|设计|搭建|维护|优化|构建|编写|测试|实现|迭代|建设|对接)[^，,。；;]{0,36}"
    r"(?:系统|平台|软件|网站|模块|接口|程序|工具|手册|课程|脚本|报表|看板)|"
    r"(?:系统|平台|软件|模块|接口|工具|课程|手册)(?:的)?(?:开发|设计|建设|维护|测试|编写)"
)
# Keep unfamiliar, specific action/object pairs comparable in either Chinese
# word order (整理订单资料 / 订单资料的整理). Do not generalize a generic noun.
_PAIR_VERBS = r"核对|排班|办理|统筹|跟进|整理|维护|审核|查询|管理|修订|演练|监督|验收|分拣|开具|核算|结算|谈判|调度|引导|清洗|录入|检查|盘点|编制|刻字|调研|分析|开发|销售|设计|回收|接待|制作|收集"
_LEADING_PAIR = re.compile(
    rf"^(?P<verb>{_PAIR_VERBS})(?P<object>[\u3400-\u9fffA-Za-z]{{2,10}})$"
)
_TRAILING_PAIR = re.compile(
    rf"^(?P<object>[\u3400-\u9fffA-Za-z]{{2,10}}?)(?:的)?(?P<verb>{_PAIR_VERBS})(?:工作)?$"
)
_NON_OBJECT = re.compile(
    r"^(?:各项|相关|各种|其他|公司|根据|确保|能|按)|[及与并将的]|^(?:工作|任务|问题|人员|部门|系统|产品|业务|数据|项目|资料|方案|用户|客户|团队|其他事务)$"
)


def _specific_action(clause):
    clause = re.sub(r"(?:等)?(?:日常)?工作$", "", clause)
    if _NOT_LABEL.search(clause):
        return None
    match = _TRAILING_PAIR.fullmatch(clause) or _LEADING_PAIR.fullmatch(clause)
    if match and not _NON_OBJECT.search(match["object"]):
        return match["object"] + match["verb"]
    return None


_CLAUSES = re.compile(r"[\n。；;！？，,：:]+")
_CUSTOMER_LIST = re.compile(
    r"(?:开发|拓展|开拓)[^，。；]{2,45}、[^，。；]{1,35}(?:等|类)(?:渠道|行业|终端)?客户"
)


def _clean(text):
    return unicodedata.normalize("NFKC", str(text or "")).replace("\u200b", "").strip()


@lru_cache(maxsize=8192)
def work_activity_terms(text: str) -> tuple[str, ...]:
    """Name comparable duties; preserve specific source wording outside the synonym map."""
    labels = {}
    clauses = []
    normalized = _clean(text)
    # Recover only a missing shared verb/suffix. Original quotes and line
    # locators are kept separately by callers; a list of nouns is insufficient.
    normalized = re.sub(r"(?<=[和及与])\s*\n\s*(?=(?:客诉|投诉))", "", normalized)
    normalized = re.sub(
        r"(做好|完成|负责)(?:客服)?工单、(?:业务)?数据记录",
        r"\1工单记录、数据记录",
        normalized,
    )
    for sentence in _CLAUSES.split(normalized):
        if _CUSTOMER_LIST.search(sentence) and not _NOT_ACTIVITY.search(sentence):
            labels.setdefault("客户开发")
        else:
            clauses.extend(sentence.split("、"))
    for raw in clauses:
        clause = term_text(_PREFIX.sub("", term_text(raw)).strip(" -"))
        if not clause or _NOT_ACTIVITY.search(raw) or is_private_condition_text(raw):
            continue
        # Developing a customer management system is engineering work. Its users'
        # occupational activities are not duties of the person who built it.
        if PRODUCT_FEATURE.search(clause):
            continue
        if built := _BUILT_ARTIFACT.search(clause):
            labels.setdefault(built[0])
            continue
        if ARTIFACT_WORK.search(clause) and re.search(r"客户|客诉|投诉|工单", clause):
            continue
        named = [label for label, pattern in _ACTIVITY_PATTERNS if pattern.search(raw)]
        if named:
            labels.update(dict.fromkeys(named))
            continue
        if pair := _specific_action(clause):
            labels.setdefault(pair)
            continue
        if not _ACTION.search(clause) or _NOT_LABEL.search(clause):
            continue
        parts = [
            term.label
            for term in extract_skill_terms(clause, declared=True)
            if term.kind in {"experience", "skill", "method"}
            and _ACTION.search(term.label)
        ]
        if not parts and 4 <= len(clause) <= 24:
            parts = [clause]
        for part in parts:
            if 4 <= len(part) <= 24 and not _NOT_LABEL.search(part):
                labels.setdefault(part)
    return tuple(labels)


def standard_work_activities(text):
    """Only these controlled occupational labels are projected out of a résumé sentence."""
    return [label for label in work_activity_terms(text) if label in _ACTIVITY_NAMES]


def is_standard_work_activity(label):
    return label in _ACTIVITY_NAMES


# A duty heading can summarize several practices. Share the aliases between
# related work and ranking inferred topics, never widen explicit qualifications.
_DUTY_TOPICS = {
    "市场开发": r"市场(?:开发|开拓|拓展)|(?:开发|开拓|拓展)(?:区域|新)?市场",
    "客户开发": r"(?:开拓|开发|拓展)(?:新老|新的|意向|企业|个人|新大)客户|客户的(?:开拓|开发|拓展)",
    "客户关系维护": r"(?:客户|客情)(?:关系)?(?:的)?(?:维护|维系)|(?:维护|维系)(?:新老|现有的|已有的)客户",
    "商品陈列": r"陈列管理|(?:整理|维护)(?:门店|商品|产品)陈列",
    "竞品监测": r"竞品(?:信息|动态|价格)?(?:的)?(?:监控|跟踪|监测|收集)|(?:跟踪|调研)竞品",
    "品牌推广": r"品牌推广|推广(?:公司|产品)?品牌",
    "活动执行": r"活动(?:执行|落地)|(?:执行|落地|组织|开展)(?:促销|推广|营销|品牌|市场)活动",
    "库存管理": r"库存管理|管理(?:门店|仓库|商品)?库存",
    "效期管理": r"效期管理|(?:检查|管理|监控)(?:商品|产品|药品)?(?:有)?效期",
    "销售目标达成": r"(?:达成|完成)(?:个人|公司下达的?|月度|年度|季度|每月的?)?销售(?:目标|指标|任务)|销售(?:目标|指标|任务)(?:已|超额)?达成(?!率|情况|分析|跟踪)",
}
_TOPIC_PATTERNS = [(key, re.compile(pattern)) for key, pattern in _DUTY_TOPICS.items()]
_INDIRECT_OBJECT = re.compile(
    r"开发客户(?:消费潜力|管理系统|端)|维护客户(?:订购|购买|使用|信息|数据|资料|档案|系统)|"
    r"活动(?:落地|执行)(?:进行|的)?(?:记录|备案|报表|审核)"
)


@lru_cache(maxsize=8192)
def ranking_activities(text: str) -> tuple[str, ...]:
    """Comparable actions for a soft duty topic or one personal work clause."""
    if (
        _BUILT_ARTIFACT.search(text)
        or _NOT_ACTIVITY.search(text)
        or is_private_condition_text(text)
    ):
        return work_activity_terms(text)
    # “维护客户档案” describes records, not customer relationships. Keep
    # independent actions in the same clause eligible.
    text = _INDIRECT_OBJECT.sub(" ", text)
    labels = dict.fromkeys(work_activity_terms(text))
    for label, pattern in _TOPIC_PATTERNS:
        if pattern.search(text):
            labels.setdefault(label)
    if "促销活动执行" in labels:
        labels.setdefault("活动执行")
    return tuple(labels)


def duty_topics(heading: str) -> tuple[str, ...]:
    # Restore a shared suffix in headings like “库存与效期管理”. Only accept
    # recognized action/object pairs, never arbitrary fragments of a title.
    labels = dict.fromkeys(ranking_activities(heading))
    if shared := re.fullmatch(
        r"(.{2,8})[与及和](.{2,8})(管理|维护|开发|执行|监测)", heading
    ):
        labels.update(dict.fromkeys(ranking_activities(shared[1] + shared[3])))
    return tuple(
        label
        for label in labels
        if label in _DUTY_TOPICS or is_standard_work_activity(label)
    )
