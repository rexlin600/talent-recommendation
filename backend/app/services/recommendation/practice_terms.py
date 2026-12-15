"""Controlled paraphrases of personal actions, used for relevance and ranking.

Input is one candidate-owned clause. Never infer a job title, tenure or industry
from the resulting activity. A role here denotes *doing* the work, not holding
the position. These terms must never be used to pass a mandatory requirement.
"""

import re
from functools import lru_cache

# Lists of actions in a résumé often start with "工作内容：", a bullet, or a
# frequency. Do not skip arbitrary leading text: that loses the actual actor.
_LEAD = re.compile(
    r"^(?:[\d.、)）\s•-]+)?(?:工作内容|工作职责|岗位职责|主要工作|日常工作)?"
    r"(?:为|是|包括|[:：])?\s*(?:本人|我)?(?:独立|直接|亲自|主要|定期|每日|日常|多次|曾经?)?"
    r"(?:负责|从事|承担|执行|开展|主导|做过)?"
)
_NOT_PRACTICE = re.compile(
    r"协助|辅助|配合|帮忙|帮助|带领|协同|指导|培训|旁听|观摩|模拟|学习|课程|"
    r"同事|团队|招聘|岗位要求|须具备|熟悉|善于|擅长|希望|拟开展|计划|未(?:能|曾|做|完成|达成)|"
    r"不(?:含|做|涉及|参与|承担|负责|从事)|监听|质检|录音|考核|话术|分析|统计|"
    r"系统|软件|台账|报表|明细|审核|核算|存档|目标分解|达成率|支持|文案|数据"
)

# Require a concrete object in either word order, e.g. "会员卡销售" or
# "售卖会员卡". An open-ended .*销售 also matches "分析渠道销售".
_PRODUCT = (
    r"(?:原材料|物料|零部件|配件|机械|汽车|新车|二手车|家电|电器|家具|服装|鞋帽|"
    r"女装|男装|童装|衣服|饰品|珠宝|化妆品|护肤品|食品|甜品|饮料|酒水|啤酒|白酒|"
    r"快消品|会员卡|储值卡|套票|门票|设备|机电设备|日用品|用品|商品|货品|产品)"
)
_SALE = r"(?:销售|推销|售卖)"
_RESULT = (
    r"(?:超额)?(?:达成|完成)(?:个人|本人|公司下达的?)?"
    r"(?:本月|每月|月度?|季度?|年度?)?销售(?:目标|指标|任务)"
)
_LIVE = r"(?:(?:在)?直播间的?(?:直播)?|直播)(?:商品)?成交(?:任务)?"
_OBJECT_PREFIX = r"(?:门店|店内|公司|不同|相关|各类|特色|各类品牌|公司主营)?"
_CLIENT = r"(?:根据(?:顾客|客人|客户)(?:要求|需求)|向(?:顾客|客人|客户)(?:介绍和)?)?"
_END = (
    r"(?=(?:等)?(?:工作|业务|职责)?(?:$|、|以及|及|和|并|与|等|[（(]|"
    r"\s+[\u3400-\u9fff]{0,16}(?:店长|导购|营业员|收银员)$))"
)
_PAIRS = (
    ("销售", _CLIENT + _SALE + _OBJECT_PREFIX + _PRODUCT),
    (
        "销售",
        _CLIENT + r"推销" + _PRODUCT + r"(?:优势|卖点)?(?:促成|达成)(?:合作|签约|交易)",
    ),
    ("销售", _OBJECT_PREFIX + _PRODUCT + r"(?:的)?" + _SALE),
    ("销售", _LIVE),
    ("采购", _OBJECT_PREFIX + _PRODUCT + r"(?:的)?采购"),
    ("采购", r"采购" + _OBJECT_PREFIX + _PRODUCT),
    ("维修", r"(?:机电设备|设备|家电|机械|汽车|电器)(?:的)?维修"),
    ("安装", r"(?:机电设备|设备|家电|机械|电器)(?:的)?安装"),
    ("配送", r"(?:商品|货品|货物|物料|餐品)(?:的)?配送"),
)
_ROLE_PATTERNS = [(role, re.compile(pattern + _END)) for role, pattern in _PAIRS]
_SALES_RESULT = re.compile(_RESULT + _END)
_DUTY_PATTERNS = (
    # A geographic qualifier such as "武汉市的" may separate verb and object.
    (
        "客户拜访",
        re.compile(
            r"(?:走访|拜访)(?:[\u3400-\u9fff]{1,7}(?:市|区|县|镇|省|片区|辖区|区域|地区)的?)?"
            r"(?:各|辖区内|指定的?)?(?:终端门店|门店|终端客户|客户)" + _END
        ),
    ),
    (
        "客户关系维护",
        re.compile(
            r"(?:维护|维系|建立和维持)(?:良好的?|好|长期的?)?"
            r"(?:客情(?:关系)?|(?:新老|现有|老)?客户关系)" + _END
        ),
    ),
    (
        "客户投诉处理",
        re.compile(
            r"(?:受理|跟进|处理|解决)(?:售后|线上|门店)?(?:客户|用户|顾客)"
            r"(?:提交|反馈|提出|发起)的(?:售后)?投诉" + _END
        ),
    ),
    (
        "库存盘点",
        re.compile(
            r"(?:对)?(?:仓库|门店|货架)(?:的)?(?:商品|货品|库存)(?:进行|开展)"
            r"(?:定期|日常|月度)?盘点" + _END
        ),
    ),
)


@lru_cache(maxsize=8192)
def activity_aliases(clause: str) -> tuple[tuple[str, ...], tuple[str, ...]]:
    """Return role practices and comparable duties in source order."""
    if _NOT_PRACTICE.search(clause):
        return (), ()
    roles = {}
    duties = {}
    for part in clause.split("、"):
        text = _LEAD.sub("", part.strip(), count=1).strip()
        if not text:
            continue
        if _SALES_RESULT.match(text):
            roles.setdefault("销售")
            duties.setdefault("销售目标达成")
        for label, pattern in _ROLE_PATTERNS:
            if pattern.match(text):
                roles.setdefault(label)
        for label, pattern in _DUTY_PATTERNS:
            if pattern.match(text):
                duties.setdefault(label)
    return tuple(roles), tuple(duties)
