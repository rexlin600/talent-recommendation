"""Deterministic checks on source-bound events. Retrieval scores are never evidence."""

import re
from collections import defaultdict
from datetime import date
from unicodedata import normalize

from app.common.evidence_checks import disclosed_values, driving
from app.services.job.portrait.duties import ACTION
from app.services.recommendation.parallel_verification import _compare, cite, finding

_LEVEL = {"unknown": 0, "participant": 1, "owner": 2, "independent": 3}
_OPERATOR = re.compile(r"使用|采用|运用|用|基于|通过|借助")
_PRACTICE = re.compile(
    r"开发|实现|编写|构建|搭建|完成|部署|调试|设计|接入|排查|实施|维护|运维|交付|重构|优化|测试|制作|分析|编制|处理|整理|核对|对账|配置|统计|计算"
)


def _term(text):
    return re.sub(r"\s+", "", normalize("NFKC", text)).casefold()


def _month(value, precision, high):
    day = date.fromisoformat(value[:10])
    return day.year * 12 + ((12 if high else 1) if precision == 1 else day.month)


def _proved_months(unit, event, today, spec):
    """Only count calendar months explicitly covered by this action."""
    current = today.year * 12 + today.month
    first = current - (spec.get("recency_months") or 1200) + 1
    if event["time"] and not spec.get("min_months"):
        for token in event["time"]:
            numbers = re.findall(r"\d+", token)
            start = int(numbers[0]) * 12 + (int(numbers[1]) if len(numbers) > 1 else 1)
            stop = start if len(numbers) > 1 else start + 11
            if first <= start <= stop <= current:
                return {start}
        # A dated event outside the requested interval cannot inherit the
        # date of a newer ongoing job. Year-only precision is conservative.
        return set()
    if not unit.get("start_date") or not (unit.get("end_date") or unit.get("ongoing")):
        return set()
    start = _month(unit["start_date"], unit.get("start_precision"), True)
    stop = (
        current
        if unit.get("ongoing")
        else min(current, _month(unit["end_date"], unit.get("end_precision"), False))
    )
    if not event["whole_period"]:
        if (
            not spec.get("min_months")
            and first
            <= _month(unit["start_date"], unit.get("start_precision"), False)
            <= stop
        ):
            return {start}
        return set()
    return set(range(max(start, first), stop + 1))


_STOCK_MOVEMENT = {"出入库", "进出库"}
_STOCK_LINK = re.compile(
    r"(?:的|时的?|环节的?|过程中?的?|进行|时进行|时负责|相关的?|现场的?)?"
    r"(?:(?:货物|物料|货品|商品|原料|成品|产品)(?:的|进行)?)?"
)


def _stock_acceptance(text, verb, obj, middle):
    """A stock-system acceptance test or filing its report is not goods inspection."""
    if not _STOCK_LINK.fullmatch(middle):
        return False
    prefix = text[: min(verb.start(), obj.start())]
    suffix = text[max(verb.end(), obj.end()) :]
    return not (
        re.search(
            r"(?:编制|记录|统计|收集|整理|开发|测试|归档|分析|设计|维护)(?:货物|物料|商品|产品|关于)?$",
            prefix,
        )
        or re.match(
            r"(?:的)?(?:系统|软件|平台|模块|功能|工具|流程|制度|标准|规范|记录|报告|数据|资料|单据|文件|清单|结果|表格|方案|培训|测试|程序|审批)",
            suffix,
        )
    )


_COMMERCIAL_OBJECT = re.compile(
    r"(?:(?:新|区域|海外|目标|渠道)?(?:市场|渠道|客户|经销商|门店|代理商)|新客)$"
)
_INDIRECT_OBJECT = re.compile(
    r"(?:的|工作)?(?:调研|报告|名单|调查|研究|需求|数据|分析|规划|方案|计划|培训|课程|资料|流程|制度|工具|技巧|考核|指标|目标|教材|指导|支持|协助|对接|统计|报表|"
    r"[\w]{0,10}(?:系统|平台|软件|应用|模块|程序|工具|app))"
)


def _commercial_action(text, verb, obj):
    # In '开发客户管理平台', the client is part of the name of the product.
    prefix = text[: min(verb.start(), obj.start())]
    suffix = text[max(verb.end(), obj.end()) :]
    return not (
        _INDIRECT_OBJECT.match(suffix)
        or verb[0] == "开发"
        and text.startswith("商", verb.end())
        and not text.startswith(("商业", "商务", "商超"), verb.end())
        or re.search(
            r"(?:维护|跟进|接管|服务|统计|整理|分析|培训|指导|制定|设计|监督|安排)(?:新|已|已新|销售)?$",
            prefix,
        )
        or re.search(
            r"^(?:的|所需|要求|需要|使用|定制)*.{0,6}(?:产品|功能|系统|软件|程序|接口|报表|工具)",
            suffix,
        )
        or re.search(
            r"(?:管理|维护|分析|运营|数据|系统|软件|技术|模块|程序|平台|报告|资料|产品|调研|流程|方案)",
            text[min(verb.end(), obj.end()) : max(verb.start(), obj.start())],
        )
        or re.match(r"(?:项目|产品|软件|系统|平台)的", text[verb.end() : obj.start()])
    )


_LIVE_ACTION = re.compile(
    r"出镜|上镜|本人(?:亲自|独立)?(?:开播|直播)|独立(?:进行|完成)?直播|"
    r"负责(?:日常|日常的|每日|每天)?直播(?:工作|带货|讲解|卖货|销售|$)|"
    r"(?:从未|从来没|未曾有过)(?:负责|参与|进行|亲自|独立)?(?:开播|直播)|"
    r"(?:担任|作为|从事)(?:带货|电商|直播间)?主播|"
    r"直播(?:带货|卖货|讲解|销售|介绍)|(?:每天|每日|定期|按排期)(?:开播|直播)"
)
_LIVE_SUPPORT = re.compile(
    r"助播|场控人员|中控|协助|配合|辅助|安排|招募|培训|指导|拍摄主播|负责主播|"
    r"(?:直播|开播)(?:间|带货|销售|讲解|工作)?(?:平台|系统|软件|技术|设备|运营|后台|策划|数据|复盘|投流|脚本|话术|预告|通知|准备|培训|排期|人员|团队|计划|支持|管理|搭建|选品|跟播|场控|助理|助播|协调|监督|招聘|客服|推广|剪辑|测试|维护|分析)|"
    r"(?:开发|测试|搭建|维护|运营|推广|剪辑|分析|策划).{0,12}直播"
)
_INDIRECT_WORK = re.compile(
    r"(?:的)?(?:流程|培训|数据|情况|明细|统计|报表|记录|方案|计划|制度|规范|材料|系统|软件|平台|工具|机器|设备|考核|指标|目标|技巧)"
)


def _direct_work(text, verb, obj=None):
    """Reject a mention of someone else's task or a tool for that task."""
    if verb[0] in {"开播", "直播"} and (
        _LIVE_SUPPORT.search(text) or not _LIVE_ACTION.search(text)
    ):
        return False
    if verb[0] not in {
        "收银",
        "接待",
        "销售",
        "售卖",
        "陈列",
        "拜访",
        "走访",
        "推荐",
        "介绍",
        "推销",
        "讲解",
        "解答",
        "回答",
        "对账",
    }:
        return True
    left = min(verb.start(), obj.start()) if obj else verb.start()
    right = max(verb.end(), obj.end()) if obj else verb.end()
    if _INDIRECT_WORK.match(text[right:]) or re.search(
        r"(?:整理|记录|分析|审核|统计|制定|编写|设计|开发|培训|监督|管理|指导|安排|协助).{0,5}$",
        text[:left],
    ):
        return False
    if verb[0] == "收银" and re.match(r"员|台|机|岗|管理|对接", text[right:]):
        return False
    if obj and verb[0] in {"回答", "解答"} and obj[0] == "顾客":
        return bool(re.search(r"顾客的?(?:咨询|疑问|问题)", text))
    if (
        verb[0] == "推荐"
        and obj
        and obj[0] in {"货品", "商品", "产品"}
        and (
            re.search("推荐(?:系统|服务|算法|引擎|模型|策略|功能|接口|工具)", text)
            or re.search("算法|系统|页面|机器|后台|软件|用户画像|搜索引擎", text[:left])
        )
    ):
        return False
    if obj and verb[0] in {"推荐", "介绍"} and obj[0] == "顾客":
        return bool(
            re.search(
                r"(?:向|为|给)顾客.{0,10}(?:推荐|介绍).{0,6}(?:商品|货品|产品|服务)",
                text,
            )
        )
    return True


def _linked(middle, name, rule, others, object_first):
    """Disallow a second action unless the two verbs explicitly share one object."""
    if len(middle) > 12 or re.fullmatch("以及|并且|[、和与及并]", middle):
        return False
    if (
        not object_first
        and middle == "销售"
        and name == "渠道"
        and rule["action"] in {"开发", "拓展", "开拓"}
    ):
        return True
    another = bool(ACTION.search(middle))
    for other in others:
        if other is rule:
            continue
        for term in [other["action"], *other.get("aliases", ())]:
            if _term(term) not in middle:
                continue
            another = True
            if name not in other.get("objects", ()):
                continue
            word = re.escape(_term(term))
            pattern = (
                rf"的?{word}[、和与及并]" if object_first else rf"[、和与及并]{word}的?"
            )
            if re.fullmatch(pattern, middle):
                return True
    return not another


def _matched_action(raw, rule, others=()):
    """Return linked configured terms and their spans within one normalised clause."""
    text = _term(raw)
    if rule.get("result") and _term(rule["result"]) not in text:
        return None
    for word in [rule["action"], *rule.get("aliases", ())]:
        verb = _term(word)
        if verb not in text:
            continue
        # Another verb in the intervening phrase breaks the action/object link.
        for v in re.finditer(re.escape(verb), text):
            if re.match(
                r"经理|专员|岗位|团队|部门|记录|统计|报表|明细|数据分析|培训课程|工作计划|目标|资料归档|合同归档|培训资料|记录归档|规范|标准|要求|全过程|物业.{0,4}管理",
                text[v.end() :],
            ):
                continue
            if not rule.get("objects"):
                if _direct_work(text, v):
                    return word, None, None
                continue
            for name in rule["objects"]:
                for obj in re.finditer(re.escape(_term(name)), text):
                    if v.start() < obj.end() and obj.start() < v.end():
                        continue
                    middle = text[min(v.end(), obj.end()) : max(v.start(), obj.start())]
                    if not _linked(middle, name, rule, others, obj.start() < v.start()):
                        continue
                    if not _direct_work(text, v, obj):
                        continue
                    if (
                        verb == "验收"
                        and name in _STOCK_MOVEMENT
                        and not _stock_acceptance(text, v, obj, middle)
                    ):
                        continue
                    if (
                        verb in {"开发", "开拓", "拓展"}
                        and _COMMERCIAL_OBJECT.fullmatch(name)
                        and not _commercial_action(text, v, obj)
                    ):
                        continue
                    return word, name, (*v.span(), *obj.span())
    return None


def _contains_action(raw, rule):
    return _matched_action(raw, rule) is not None


def _practice(text, skill):
    # A named stack, training and a proficiency self-rating are clues only.
    name = re.escape(_term(skill))
    if not name:
        return False
    token = rf"(?<![a-z0-9]){name}(?![a-z0-9])"
    raw = _term(text)
    return any(
        _OPERATOR.search(raw[max(0, m.start() - 8) : m.start()])
        and _PRACTICE.search(raw[m.end() :])
        for m in re.finditer(token, raw)
    )


def _incomplete(item, person):
    coverage = person.get("evidence_coverage") or {}
    return any(
        not (section := coverage.get(s))
        or section.get("limited")
        or section.get("missing_revision")
        or section.get("failed")
        or section.get("incomplete")
        for s in item["sections"]
    )


def _unique(refs):
    return list(
        {
            (
                r["source_ref"],
                r.get("passage_id"),
                r.get("clause_start"),
                r.get("clause_end"),
            ): r
            for r in refs
        }.values()
    )


def _clause(passage, event):
    """Keep just the locator. Resolve the authorized quote on the requested page."""
    return cite(passage) | {"clause_start": event["start"], "clause_end": event["end"]}


class EventChecks:
    def __init__(self, person, day):
        self.person = person
        self.today = day
        self.events = []
        self.missing = set()
        self.proposals = {}
        self.passages = {
            p["passage_id"]: p for p in person.get("evidence_passages", ())
        }
        versions = {
            str(r["resume_id"]): r["revision"] for r in person.get("resume_sources", ())
        }
        for unit in person.get("experiences", ()):
            scope = unit["scope_id"]
            adopted = set()
            if "events" not in unit:
                self.missing.add(unit["kind"])
            events = unit.get("events", ())
            for event in sorted(
                events, key=lambda event: event.get("context") == "source_content"
            ):
                p = self.passages.get(event["passage_id"])
                if (
                    not p
                    or p["scope_key"] != scope
                    or p["section"] != unit["kind"]
                    or versions.get(scope.split("/")[0]) != p["revision"]
                    or not 0 <= event["start"] < event["end"] <= len(p["text"])
                ):
                    self.missing.add(unit["kind"])
                    continue
                text = p["text"][event["start"] : event["end"]]
                # The excerpt of the original may repeat a clause already
                # published from a structured field. Keep its primary locator.
                # Never merge other records, opposite assertions or different roles.
                signature = (
                    p["revision"],
                    _term(text),
                    event["actor"],
                    event["responsibility"],
                    event["polarity"],
                )
                if p["source_ref"].endswith("/source_content"):
                    if signature in adopted:
                        continue
                else:
                    adopted.add(signature)
                self.events.append((unit, event, p, text))

    def work(self, item):
        spec = item.get("check") or {}
        rules = spec.get("actions") or []
        predicate = next(iter(item.get("predicates", ())), {})
        part = predicate.get("part")
        numeric = part == "direct_stores"
        driver = part == "driving" or (
            not rules
            and re.fullmatch(
                r"(?:本人|有|具有|具备|需要|具备实际|有实际|本人有)?(?:实际)?(?:驾驶经历|驾驶经验|驾车经验|开车经验)(?:优先|加分)?",
                item["label"],
            )
        )
        skill = item["kind"] in {"skill", "method", "tool"} or part == "skill_code"
        if numeric:
            # A numeric assertion must be unambiguous in its original source.
            # A standalone data point below the threshold is not proof of a lifetime maximum.
            return self.store_count(item, predicate)
        needed = len(rules) or 1
        grouped = defaultdict(lambda: defaultdict(list))
        negatives, limitations = [], []
        unknown_hints = []
        for unit, event, p, text in self.events:
            if p["section"] not in item["sections"]:
                continue
            links = {}
            if rules:
                links = {
                    i: terms
                    for i, rule in enumerate(rules)
                    if (terms := _matched_action(text, rule, rules)) is not None
                }
                matches = set(links)
            elif driver:
                matches = {0} if driving(text) else set()
            elif skill:
                matches = {0} if _practice(text, item["label"]) else set()
            else:
                # A free-text query has no approved equivalences. Keep literal clues
                # for human review instead of automatically turning them into points.
                if any(_term(w) in _term(text) for w in item.get("phrases", ())):
                    unknown_hints.append(_clause(p, event))
                    if (
                        event["actor"] == "self"
                        and event["polarity"] == "positive"
                        and event["actions"]
                        and 4 <= len(text) <= 200
                        and len(self.proposals) < 3
                    ):
                        self.proposals[event["event_id"]] = {
                            **{
                                k: p[k]
                                for k in (
                                    "passage_id",
                                    "scope_key",
                                    "revision",
                                    "source_ref",
                                    "source_hash",
                                )
                                if k in p
                            },
                            "description": text,
                        }
                continue
            if not matches:
                continue
            ref = _clause(p, event)
            if event["polarity"] == "negative" or driver and driving(text) == {False}:
                if event["global_negative"] and event["actor"] == "self":
                    negatives.append((matches, ref))
                else:
                    limitations.append(ref)
                continue
            if (
                event["actor"] != "self"
                or event["polarity"] != "positive"
                or _LEVEL[event["responsibility"]]
                < _LEVEL[spec.get("responsibility", "owner")]
                or any(_term(t) in _term(text) for t in spec.get("exclusions", ()))
            ):
                limitations.append(ref)
                continue
            group = (
                unit["scope_id"] if spec.get("scope") == "record" else event["event_id"]
            )
            months = set()
            if spec.get("min_months") or spec.get("recency_months"):
                months = _proved_months(unit, event, self.today, spec)
                if not months:
                    limitations.append(ref)
                    continue
            for index in matches:
                grouped[group][index].append((ref, months, links.get(index)))
        all_of = spec.get("operator", "all") == "all"
        accepted = []
        span = None
        reasons = {}
        months = set()
        for actions in grouped.values():
            if all_of and len(actions) != needed:
                unknown_hints.extend(
                    ref for values in actions.values() for ref, _, _ in values
                )
                continue
            sets = []
            for index, values in actions.items():
                accepted.extend(r for r, _, _ in values)
                if rules and index not in reasons:
                    verb, obj, span = values[0][2]
                    reasons[index] = f"「{verb}」" + (f"与「{obj}」" if obj else "")
                sets.append(set().union(*(m for _, m, _ in values)))
            months.update(set.intersection(*sets) if all_of else set.union(*sets))
        if accepted and len(months) < (spec.get("min_months") or 0):
            return finding(
                "unknown",
                "缺少去重后达到期限的明确覆盖月份",
                _unique(accepted + limitations),
            )
        denied = set().union(*(indices for indices, _ in negatives))
        negative = [ref for _, ref in negatives]
        contradiction = bool(denied) if all_of else len(denied) == needed
        if contradiction and accepted:
            return finding(
                "conflict",
                "本人有效经历与明确的整体否定并存，请核对双方出处",
                _unique([negative[0], *accepted]),
            )
        if accepted:
            reason = "同版来源明确支持本人动作、对象和责任范围"
            if reasons:
                role = {
                    "participant": "参与",
                    "owner": "负责",
                    "independent": "独立承担",
                }[spec.get("responsibility", "owner")]
                reason = f"本人{role}的依据已核实，命中" + "、".join(reasons.values())
            result = finding(
                "supported",
                reason,
                _unique(accepted),
            )
            # Only a single occurrence of a single configured action is
            # comparable. Different records and composite claims stay separate.
            if item.get("tier") == "core" and span and len(rules) == len(accepted) == 1:
                result["_action_span"] = span
            return result
        if contradiction:
            return finding("gap", "本人已明确否认该项经历", _unique(negative))
        return finding(
            "unknown",
            "仅有部分线索、他人动作或局部限定，缺少可核实的本人依据"
            if limitations or unknown_hints
            else "材料未披露足够依据，请补充或人工核实",
            _unique(negative + limitations + unknown_hints),
        )

    def store_count(self, item, predicate):
        values = defaultdict(list)
        for unit, event, p, text in self.events:
            if (
                p["section"] not in item["sections"]
                or event["actor"] != "self"
                or event["polarity"] != "positive"
                or event["responsibility"] not in {"owner", "independent"}
            ):
                continue
            counts = disclosed_values("direct_stores", text)
            if (
                not counts
                or disclosed_values("direct_stores", p["text"]) != counts
                or len(counts) != 1
            ):
                continue
            values[unit["scope_id"]].append((next(iter(counts)), _clause(p, event)))
        for claims in values.values():
            if len({v for v, _ in claims}) == 1 and _compare(predicate, claims[0][0]):
                return finding(
                    "supported",
                    "有同一时期由本人直接管理的明确门店数量",
                    [claims[0][1]],
                )
        return finding(
            "unknown",
            "未披露符合范围的同期直管数量，累计数量或团队规模不能替代",
            [ref for group in values.values() for _, ref in group],
        )

    def check(self, item, structured):
        sections = item.get("sections", ())
        missing = bool(self.missing.intersection(sections)) or _incomplete(
            item, self.person
        )
        if missing:
            return finding(
                "unknown",
                "来源缺失、截断或修订不一致，需补齐同版材料",
                material="incomplete",
            )
        if structured and structured["state"] != "unknown":
            return structured
        if (
            {"work", "project"}.intersection(sections)
            and not item.get("scoped_years")
            and not item.get("reference_inactive")
        ):
            return self.work(item)
        return structured or finding("unknown", "尚无适用且可核实的直接证据")
