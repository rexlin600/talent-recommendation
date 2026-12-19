"""Scope personal actions to an adopted passage and a single clause, not a résumé."""

import re
from hashlib import sha256

from app.services.job.portrait.duties import ACTION

EVENTS_VERSION = "clauses-4"

_CLAUSE = re.compile(r"[^。；;，,\n！？!?]+")
_BULLET = re.compile(
    r"^(?:[·•●◆▪\-]|[（(]?(?:\d{1,2}|[一二三四五六七八九十]{1,3})[.．、)）])\s*"
)
_OTHER = re.compile(
    r"由(?:其他|同事|主管|司机|专人)|他人|别人|司机(?:驾车|开车|驾驶)|非本人|(?:同事|上级|同伴|其他员工|前任)(?:负责|主导|完成|从未|未曾|没有|独立|自行|直接|不曾|未|不)"
)
_TEAM = re.compile(r"团队|部门|本公司|我们|公司(?:负责|主导|完成|开发|销售)|项目组")
_SELF = re.compile(r"本人|我(?!们)|个人|亲自|独立|单独|直接负责")
_OWNER = re.compile(
    r"负责|主导|担任|承担|主管|执行|直接|直管|完成|自行|使用|采用|运用|操控|实际|通过|从事|任职期间|任内|^(?:用|基于)"
)
_NEG = re.compile(
    r"从未|未曾|没有|本人无(?:实际|任何)?(?:驾驶|驾车|开车)|未能|并未|不曾|不会|不承担|不负责|不参与|未(?:参与|直接|实际|独立|负责|做过|使用|接触|涉及|从事|承担)|从来没|"
    r"(?:^|本人|我|尚|暂|本人也|并|实际|至今)(?:不|无|未)(?!但|仅|光|限|论|断|懈|障碍|人机|线|锡)"
)
_NOT_PROOF = re.compile(
    r"技术栈|培训课程|(?:参加|接受|参加过|接受过).{0,16}培训|要求候选人|仅负责.{0,8}归档|公司要求|上级要求|岗位要求|职位要求|仅培训|只学|学习过|了解|计划|预计|打算|目标|有待|意向|未来|拟定目标|负责监督|熟悉"
)
_SUPPORT = re.compile(r"参与|配合|协助|辅助|协同|支持同事")
_WHOLE = re.compile(r"任职期间一直|全程|整个任期|自入职以来一直|始终负责|整个项目期间")
_TIME = re.compile(r"(?<!\d)(?:19|20)\d{2}(?:[年./-](?:1[0-2]|0?[1-9])月?)?")
_RESULT = re.compile(r"(?:成功|已完成|完成|实现|达成|签下|提升|降低).+")

# A short work-list entry can put its object before the verb. A project
# description, company profile, target or course cannot assign that work.
_WORK_ITEM = re.compile(
    r"^(?:日常|主要|定期)?(?:"
    r"(?:新老|新|老|到店|进店|入店|来访|门店)?(?:顾客|客户|客人|用户)(?:的)?(?:接待|拜访|走访|回访|维护)|"
    r"回答顾客的?(?:咨询|疑问|问题)|"
    r"(?:新|销售|终端|区域)?(?:市场|渠道|客户|经销商)的?(?:开发|开拓|拓展)|"
    r"(?:商品|货品)(?:的)?(?:陈列|上架|销售|整理|盘点)|"
    r"(?:为|向)顾客(?:提供.{0,6}咨询和推荐服务|推荐(?:商品|产品))|"
    r"(?:出镜|上镜)(?:直播|带货)|担任(?:带货|电商)?主播"
    r")(?:工作|业务)?(?:$|[、及和与](?!.*(?:系统|分析|资料|报表|记录|方案|计划)))"
)


def _who(text, field):
    if _OTHER.search(text):
        return "other", "unknown"
    if (
        re.search(
            r"(?:团队|部门|公司|项目组)(?:独立|负责|主导|完成|销售|开发|签约|共|已)",
            text,
        )
        or _TEAM.search(text)
        and not _SELF.search(text)
        and not re.match(
            r"^(?:主要)?(?:负责|管理|领导|带领|组建|搭建|招聘|培训).{0,12}(?:团队|部门|项目组)",
            text,
        )
    ):
        return "team", "unknown"
    if (
        _NOT_PROOF.search(text)
        or field == "tech_stack"
        or re.search(
            r"旁听|观摩|仅参加|拟开展|考核指标|(?:统计|分析|整理|记录).{0,18}(?:销售|回款|签约)(?:数据|情况|记录|进度|报表|明细)",
            text,
        )
    ):
        return "unspecified", "unknown"
    if _SUPPORT.search(text):
        return "self", "participant"
    if re.search("独立|自行|单独", text):
        return "self", "independent"
    if (
        _SELF.search(text)
        or _OWNER.search(text)
        or (
            field in {"work_content", "responsibilities"}
            and (ACTION.match(text) or _WORK_ITEM.match(text))
        )
    ):
        return "self", "owner"
    return "unspecified", "unknown"


def extract(p):
    if p["section"] not in {"work", "project"}:
        return
    field = p["source_ref"].rsplit("/", 1)[-1]
    for sentence in _CLAUSE.finditer(p["text"]):
        for match in re.finditer(
            r"(?:(?!但是|(?<!不)但|然而|而本人|不过|随后|后来).)+", sentence[0]
        ):
            raw = match[0].strip()
            if len(raw) < 2:
                continue
            start = (
                sentence.start()
                + match.start()
                + len(match[0])
                - len(match[0].lstrip())
            )
            # Classify the clause after its list marker. Offsets and evidence
            # must still locate the literal quote including the marker.
            clause = _BULLET.sub("", raw)
            actor, degree = _who(clause, field)
            negative = _NEG.search(clause)
            verbs = list(ACTION.finditer(raw))
            result = _RESULT.search(raw)
            yield {
                "event_id": sha256(
                    f"{p['passage_id']}/{start}/{len(raw)}".encode()
                ).hexdigest()[:24],
                "passage_id": p["passage_id"],
                "start": start,
                "end": start + len(raw),
                "actor": actor,
                "responsibility": degree,
                "actions": [v[0] for v in verbs],
                "objects": [
                    raw[v.end() : verbs[i + 1].start() if i + 1 < len(verbs) else None][
                        :48
                    ]
                    for i, v in enumerate(verbs)
                ],
                "context": field,
                "result": result[0][:64] if result else None,
                "polarity": "negative"
                if negative
                else "limited"
                if _NOT_PROOF.search(raw)
                else "positive",
                "global_negative": bool(
                    re.search(
                        r"从未|从来没|未曾有过|本人无(?:实际|任何)?(?:驾驶|驾车|开车)经[历验]",
                        raw,
                    )
                ),
                "time": _TIME.findall(raw),
                "whole_period": bool(_WHOLE.search(raw)),
            }


def attach_events(units, materials):
    for unit in units.values():
        unit["events"] = []
    for p in materials["evidence_passages"]:
        unit = units.get(p["scope_key"])
        if unit is not None:
            unit["events"].extend(extract(p))
