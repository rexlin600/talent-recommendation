"""Canonical job-side actions. The segment, not its job title, must say both halves."""

import re
import unicodedata

# Use bounded object/action gaps and do not cross sentences to invent a duty.
_DUTIES = (
    (
        "商业物业招商招租",
        r"商业资产|商业地产|写字楼|商铺|商场|商业物业|商业街|商办|商业综合体",
        r"招商|招租|出租",
    ),
    ("商品分拣", r"订单|仓库|商品|快递|货品|包裹|货物|货架", r"分拣|拣货|拣选"),
    ("资产权证管理", r"资产权证|产权证|不动产权证", r"管理|办理|移交|核对"),
    ("公文处理", r"公文|请示报告", r"收发|撰写|拟写|审核|起草|流转|归档"),
    ("数据标注", r"图像|文本|数据|视频|图文|音频", r"标注|打标"),
    (
        "仓储上架",
        r"货物|货品|商品|到货|快递",
        r"扫码入库|上架|入库登记|放入.{0,4}指定位置",
    ),
    ("数据仓库建设", r"数据仓库|数仓", r"搭建|建模|设计|开发|建设"),
    ("光伏电站运维", r"光伏电站|光伏场站", r"运维|巡检|检修|运行维护"),
)
CORE_DUTIES = frozenset(label for label, *_ in _DUTIES)
_PATTERNS = tuple(
    (
        label,
        re.compile(rf"(?:{obj}).{{0,18}}?(?:{verb})|(?:{verb}).{{0,18}}?(?:{obj})"),
    )
    for label, obj, verb in _DUTIES
)
_IGNORE = re.compile(
    r"无需|不负责|不承担|不参与|不涉及|不包括|不要求|不做|无须|未从事|"
    r"优先|加分|经验|有意向|岗位要求|了解|熟悉|团队成员|培训课程|系统开发|软件开发|平台研发"
)


def core_duties(line):
    for clause in re.split(r"[。！？；;\n，,]", unicodedata.normalize("NFKC", line)):
        if _IGNORE.search(clause):
            continue
        for label, pattern in _PATTERNS:
            if pattern.search(clause):
                yield label
