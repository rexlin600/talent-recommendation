"""A vector locates a published episode. Only an action on the right object can qualify it."""

import math
import re
from dataclasses import dataclass
from functools import lru_cache
from typing import Protocol

from app.services.knowledge.work_activities import ARTIFACT_WORK, PRODUCT_FEATURE


@dataclass(frozen=True, slots=True)
class ScopeVote:
    scope: str
    query: str
    kind: str
    rank: int
    score: float
    job_segment_id: str | None = None
    talent_segment_id: str | None = None


@dataclass(frozen=True, slots=True)
class TextScope:
    """A published text record. There is no similarity, rank or vector vote."""

    scope: str


class RecallScores(dict):
    """Per-PIT hints (including owners outside the RRF head), never persisted in the index."""

    def __init__(self, scores, scopes, traces=None):
        super().__init__(scores)
        self.scopes = scopes
        self.traces = traces or {}


class LocalExperienceModel(Protocol):
    """Optional, local-only tie breaker between independently substantiated passages."""

    def score(self, query: str, passage: str) -> float: ...


@dataclass(frozen=True, slots=True)
class Task:
    label: str
    position: re.Pattern
    action: re.Pattern
    context: re.Pattern
    reject: re.Pattern


def _task(label, position, action, context, reject=r"(?!)"):
    return Task(
        label,
        *(re.compile(p, re.IGNORECASE) for p in (position, action, context, reject)),
    )


# The position authorizes the task, not the reverse. A literal skill, a project
# introduction, or the employer's industry alone is insufficient.
_TASKS = (
    _task(
        "金融投诉处理",
        r"银行.*(?:客诉|投诉)|信用卡.*(?:客诉|投诉)",
        r"(?:受理|处理|回访|跟进|解决|调解).{0,8}(?:投诉|客诉)|(?:投诉|客诉).{0,6}(?:处理|回访|调解|办结)",
        r"银行|信用卡|银行卡|借记卡|持卡人|银保监|银行业",
        r"对接银行|银行对接|支付接口|投诉银行|协助|配合",
    ),
    _task(
        "产品需求交付",
        r"产品经理|产品策划",
        r"撰写|编写|设计|制定|主导|输出|迭代",
        r"产品原型|需求文档|产品需求|产品路线图|产品迭代|\bPRD\b",
        r"协助|配合|培训|销售话术",
    ),
    _task(
        "党务宣传",
        r"党建宣传|党群工作|党务专员",
        r"组织|策划|撰写|编发|宣传|筹备",
        r"主题党日|党建活动|党务工作|三会一课|党建宣传",
        r"参加|参与培训",
    ),
    _task(
        "工单流转",
        r"工单管理|工单运营",
        r"工单(?:派发|流转|审核|处理|分派|质检)|(?:派发|分派|审核|跟进|处理|闭环).{0,4}工单",
        r"客服|售后|投诉|工单系统|客户反馈|客户服务|工单管理",
        r"维修工单|施工单|生产工单",
    ),
    _task(
        "设备巡检维护",
        r"综合维修工|运维技术员|设备维修",
        r"检修|排查|维护|故障处理|抢修|维修|更换",
        r"水电|电路|配电箱|空调|水泵|供电|机电设备|电气设备|给排水",
        r"受理维修|转交|报修|派单|安排维修|委托|联系师傅|监督维修|协助",
    ),
    _task(
        "经营数据分析",
        r"^(?:BI|商业智能|数据分析师?)$",
        r"搭建|编写|开发|制作|设计|构建",
        r"经营看板|数据看板|BI报表|指标体系|数据仓库|可视化报表",
        r"查阅|查看|使用报表",
    ),
    _task(
        "商品分拣",
        r"分拣|拣货|配货",
        r"分拣|拣货|拣选|按单配货",
        r"入库|上架|出库|商品|订单|快递|货品|货物|包裹|扫描|仓库|物流",
        r"垃圾|废品|分拣机",
    ),
    _task(
        "商业物业招商招租",
        r"(?:资产|物业|商业|商场|园区|商铺|写字楼)招商|招租",
        r"招租|招商|租赁(?:接待|洽谈|签约)|商户入驻|租户引进",
        r"写字楼|商场|商铺|商户|商业地产|园区|物业|商业街|铺位|门面|购物中心|商办",
        r"加盟|直播|平台招商|供货商|医药|代理商|住宅中介",
    ),
    _task(
        "仓储出入库",
        r"仓管|库管|仓库管理|仓储管理",
        r"入库|出库|盘点|收发货|验收入仓",
        r"仓库|库房|库存|货品|物料|仓储|货物|库位",
        r"数据仓库|数据库",
    ),
    _task(
        "公文流转",
        r"行政文秘|行政内勤|行政文员|行政专员|行政管理|综合文秘",
        r"撰写|拟写|起草|收发|签批|流转|归档",
        r"公文|请示|发文|文件|行政文书|印章",
    ),
    _task(
        "安保巡查",
        r"秩序|安保|保安",
        r"巡逻|巡查|值守|门岗|应急处置",
        r"安保|保安|物业|秩序|门禁|治安|消防",
    ),
    _task(
        "语料标注",
        r"标注|数据清洗",
        r"标注|语料校对|语料审核|数据清洗",
        r"语料|音频|文本|语音|图像|数据集|视频|训练数据|图文",
        r"地图标注|尺寸标注",
    ),
    _task(
        "软件测试",
        r"软件测试|测试工程师|自动化测试",
        r"编写|执行|复现|回归测试|接口测试|自动化测试",
        r"测试用例|缺陷|软件测试|接口|脚本|功能测试|bug",
        r"硬件测试|产线",
    ),
    _task(
        "数据开发",
        r"大数据|数据开发|数仓",
        r"开发|搭建|调优|构建|建模|清洗",
        r"数据仓库|数仓|\bETL\b|离线计算|数据管道|\bHive\b|\bSpark\b|\bFlink\b",
    ),
    _task(
        "资产盘点",
        r"资产管理|资产运营|固定资产",
        r"清查|盘点|核对|登记|处置|权证办理",
        r"房产|资产台账|固定资产|商铺|物业资产|不动产|产权证",
        r"金融资产",
    ),
    _task(
        "人才招聘",
        r"招聘|猎头",
        r"寻访|招聘|面试邀约|简历筛选|人才搜寻|候选人推荐",
        r"岗位需求|候选人|简历|人才库|入职|面试|招聘渠道",
        r"求职面试|参加面试",
    ),
    _task(
        "订单履约",
        r"订单处理|订单管理|电商物流|电商客服",
        r"跟单|审核|核对|发货|退款|退换货|订单处理",
        r"订单|电商|买家|网店|售后",
    ),
    _task(
        "到店导购",
        r"导购|门店店员|营业员",
        r"导购|接待顾客|商品推荐|产品推荐|门店销售",
        r"门店|专柜|柜台|卖场|商场|导购|到店|实体店",
        r"线上引流|直播间",
    ),
    _task(
        "内容运营",
        r"短视频|新媒体|内容运营|视频编导",
        r"拍摄|剪辑|选题|策划|脚本撰写|制作",
        r"短视频|视频号|短片|抖音|小红书",
    ),
    _task(
        "门店运营",
        r"店长|门店主管|门店管理",
        r"管理|带店|排班|业绩分解|人员调配",
        r"门店|店员|店铺|分店|卖场|直营店",
        r"网店|电商店铺",
    ),
)
# A brokerage "store" is an office for property transactions. Its branch
# management alone does not establish consumer retail or food service.
_PROPERTY_BRANCH = re.compile(
    r"二手房|房产中介|地产中介|房地产|房产销售|房屋租赁|房产经纪|置业顾问"
)
_DENY = re.compile(
    r"从未|尚未|没有|不曾|无需|并非|未做|未参与|未负责|不负责|不涉及|无关|"
    r"他人|培训课程|旁观|了解|旁听|学习|希望|有意向|系统功能|招聘要求|任职要求|招聘广告|"
    r"(?:招募|招聘|培训|指导|督促|考核).{0,12}(?:员|岗|工人|师|专员|主管)|"
    r"(?:团队|同事|部门|公司)(?:负责|进行|承担|完成|开展|主要)"
)


@lru_cache(maxsize=1024)
def targets(title):
    return tuple(t for t in _TASKS if t.position.search(title or ""))


def scope_votes(doc, rows, owners):
    """Keep typed, version-checked episodes. Never promote a talent or industry hit alone."""
    if not targets(doc.get("title") or (doc.get("header") or {}).get("title")):
        return {}
    votes = {}
    for entry in rows:
        owner = entry["talent_id"]
        kind, scope = entry.get("query_type"), entry.get("scope_id")
        if (
            owner not in owners
            or kind not in {"position", "work", "project"}
            or not scope
            or scope == "talent"
            or not entry.get("query_text")
            or not entry.get("segment_id")
            or not entry.get("job_segment_id")
        ):
            continue
        vote = ScopeVote(
            scope,
            entry["query_text"],
            kind,
            entry["rank"],
            entry["score"],
            entry["job_segment_id"],
            entry["segment_id"],
        )
        by_scope = votes.setdefault(owner, {})
        prev = by_scope.get(scope)
        if prev is None or (vote.rank, -vote.score) < (prev.rank, -prev.score):
            by_scope[scope] = vote
    return {owner: tuple(hits.values()) for owner, hits in votes.items()}


def matching_text_scope(title, prepared, seen):
    """Find one cited action in published text outside the completed vector reads."""
    occupation = prepared.facts.occupational_facts
    if not occupation:
        return None
    for episode in occupation.experiences:
        if episode.historical or episode.kind not in {"work", "project"}:
            continue
        src = episode.source
        key = f"{src.resume_id}/{src.source_type}/{src.record_id}"
        if key in seen:
            continue
        candidate = TextScope(key)
        if verify_episode(title, (episode,), (candidate,), prepared.comparison.clauses):
            return candidate
    return None


def verify_episode(
    title, episodes, votes, clauses, *, model: LocalExperienceModel | None = None
):
    """Return a cited action. Local model failure falls back to the same verified passages."""
    from app.services.recommendation.relevance import (
        _NON_PRACTICE,
        _match,
        evidence_clauses,
    )

    indexed = {
        f"{e.source.resume_id}/{e.source.source_type}/{e.source.record_id}": e
        for e in episodes
        if not e.historical and e.kind in {"work", "project"}
    }
    best = None
    for vote in votes:
        text_only = isinstance(vote, TextScope)
        e = indexed.get(vote.scope)
        if e is None:
            continue
        role = (e.position or "") if e.kind == "work" else (e.role or "")
        if _DENY.search(role):
            continue
        rows = clauses.read(e) if clauses else tuple(evidence_clauses(e))
        for task in targets(title):
            consumer_store = task.label in {
                "门店运营",
                "到店导购",
            } and not _PROPERTY_BRANCH.search(title or "")
            if task.reject.search(role) or (
                consumer_store and _PROPERTY_BRANCH.search(role)
            ):
                continue
            for _, text in rows:
                if (
                    _DENY.search(text)
                    or PRODUCT_FEATURE.search(text)
                    or (
                        task.label in {"金融投诉处理", "工单流转"}
                        and ARTIFACT_WORK.search(text)
                    )
                    or _NON_PRACTICE.search(text)
                    or task.reject.search(text)
                    or (consumer_store and _PROPERTY_BRANCH.search(text))
                ):
                    continue
                # Both cues must occur in the same personal clause, or one
                # in the actual role and the other in that clause.
                action = task.action.search(text)
                context = task.context.search(text)
                if not (
                    (action and (context or task.context.search(role)))
                    or (context and task.action.search(role))
                ):
                    continue
                if action and context and abs(action.start() - context.start()) > 40:
                    continue
                snippet = f"{role} · {text}" if role else text
                confidence = 0.0
                if model is not None and not text_only:
                    try:
                        value = model.score(vote.query, snippet)
                        confidence = float(value) if math.isfinite(value) else 0.0
                    except (RuntimeError, TimeoutError, ValueError, TypeError, OSError):
                        pass
                # Prefer a fully verified live read. Text recovery never
                # manufactures a similarity score or a simulated ANN rank.
                order = (not text_only, confidence, bool(action and context))
                if not text_only:
                    order += (-vote.rank, vote.score)
                if best is None or order > best[0]:
                    hit = _match("experience", task.label, text, e, snippet)
                    if not text_only:
                        hit.semantic_origin = vote.kind
                        hit.semantic_rank = vote.rank
                        hit.semantic_score = vote.score
                        hit.semantic_job_segment_id = vote.job_segment_id
                        hit.semantic_talent_segment_id = vote.talent_segment_id
                    best = order, hit
                break
    return best[1] if best else None
