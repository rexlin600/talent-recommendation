"""Editable defaults for directly observable work, grounded in an adopted duty.

A title can prioritize an existing check. It never supplies missing actions.
The verifier uses the resulting public DutyCheck, including any user edits.
"""

import re

from app.schemas.job.scoring import DutyAction, DutyCheck

_PREFIX = re.compile(
    r"^(?:本人|主要|日常|负责|定期|独立|进行|承担|参与|协助|配合|做好|从事|按排期|按计划)+"
)
_SHOPPERS = (
    "顾客",
    "到店客户",
    "进店客户",
    "门店客户",
    "门店用户",
    "零售客户",
    "进店客人",
    "到店客人",
)
_GOODS = ("货品", "商品")
_ACQUIRE = ("开发", "开拓", "拓展")
_PROSPECT = ("新客户", "新客")
_HOST = ("直播", "开播")
# Only work lines with a specific action can become scored items. KPI labels,
# prescribed steps and job titles stay searchable in the original document.
_OBJECTIVE = re.compile(
    r"^(?:促使|提升|提高|促进|达成|完成|确保|保证)?(?:月度|季度|年度)?(?:销售|营业|直播)(?:额|业绩|量|指标|目标|时长(?:未|不)?达标)(?:目标|指标|达成|的?提升|的?增长|的?完成|工作)*$|"
    r"^(?:严格)?执行.{1,12}(?:步骤|守则|规章制度)$|"
    r"^(?:按(?:照)?|根据).{1,22}考核|^(?:跟进.{0,4}情况|(?:确保|保障).{1,12}正常(?:运营|运转))$"
)


def _action(verb, objects=(), aliases=()):
    return DutyAction(action=verb, aliases=list(aliases), objects=list(objects))


def _retail(text):
    if re.fullmatch(
        r"(?:(?:门店|到店|进店)?(?:用户|顾客|客户)的?(?:咨询、)?接待|接待(?:、引导)?(?:进店|到店)?顾客)(?:工作)?",
        text,
    ) and ("顾客" in text or re.search("门店|到店|进店", text)):
        return _action("接待", _SHOPPERS)
    if re.fullmatch(
        r"(?:(?:货品|商品|产品)(?:的)?陈列|陈列(?:货品|商品|产品))(?:工作)?", text
    ):
        return _action("陈列", (*_GOODS, "产品"))
    if re.fullmatch(r"(?:(?:货品|商品)的?销售|销售(?:货品|商品))(?:工作)?", text):
        return _action("销售", _GOODS, ("售卖", "推销"))
    if re.fullmatch(r"向顾客(?:介绍|介绍推荐|推荐)(?:货品|商品|产品)", text):
        return _action("推荐", ("顾客",), ("介绍",))
    if re.fullmatch(r"推荐(?:合适的?|适合的?)?(?:货品|产品|商品)", text):
        return _action("推荐", (*_GOODS, "产品"))
    if re.fullmatch(r"(?:解答|回答)顾客的?(?:咨询|问题|疑问)", text):
        return _action("解答", ("顾客",), ("回答",))
    if re.fullmatch(r"(?:店内|门店|前台)?收银(?:结算)?(?:工作)?", text):
        return _action("收银")
    return None


def _commercial(text):
    if re.fullmatch(
        r"(?:完成)?(?:客户的?(?:拜访|走访)|(?:拜访|走访)客户)(?:工作)?", text
    ):
        return _action("拜访", ("客户",), ("走访",))
    match = re.fullmatch(
        r"(?:(开发|开拓|拓展)((?:新|渠道)?客户|市场|渠道|经销商)|"
        r"((?:新|渠道)?客户|市场|渠道|经销商)的?(开发|开拓|拓展))(?:工作)?",
        text,
    )
    if match:
        verb = match[1] or match[4]
        target = match[2] or match[3]
        objects = _PROSPECT if target == "新客户" else (target,)
        return _action(verb, objects, [v for v in _ACQUIRE if v != verb])
    return None


def _broadcast(text):
    if re.fullmatch(
        r"(?:进行)?(?:直播|开播|直播带货|带货直播|出镜直播)(?:工作)?", text
    ):
        if "带货" in text:
            return _action("直播", ("带货",))
        return _action("直播", aliases=("开播",))
    if re.fullmatch(r"讲解(?:产品|商品)(?:卖点)?(?:、控场互动)?", text):
        return _action("讲解", ("产品", "商品"))
    return None


def default_action(text):
    """Keep the original sentence as the source of every generated alternative."""
    clean = _PREFIX.sub("", text)
    return _commercial(clean) or _retail(clean) or _broadcast(clean)


def duty_override(label, title):
    """Handle shared actions and measurement qualifiers before generic splitting."""
    if _OBJECTIVE.search(label):
        return False
    if "主播" in title and re.fullmatch(
        r"(?:每?[日周月])?直播时长(?:[（(][^()（）]{1,30}[)）])?", label
    ):
        # A duration KPI establishes the work being hired for, never a minimum
        # proven duration for a candidate. Operations roles cannot inherit it.
        return DutyCheck(actions=[_action("直播", aliases=("开播",))]).model_dump(
            mode="json"
        )
    if re.fullmatch(r"(?:负责)?收银对账(?:工作)?", label):
        return DutyCheck(
            actions=[_action("收银"), _action("对账")], scope="record"
        ).model_dump(mode="json")
    return None


def _primary_kind(title):
    # A management or support vacancy must not inherit a front-line shortcut.
    if not title or re.search(
        r"助理|运营|支持|内勤|培训|技术|系统|数据|管理|总监|主管|经理|助播|客服|教练|开发",
        title,
    ):
        return None
    role = re.split(r"[-—·（(]", title, 1)[0].strip()
    if role.endswith("主播"):
        return "broadcast"
    if re.search(r"(?:店员|导购员?|营业员|收银员)$", role):
        return "retail"
    if re.search(
        r"(?:销售(?:岗|人员|专员|顾问|代表)?|业务员|业务代表|拓客专员)$", role
    ):
        return "sales"


def _direct_duty(check, kind):
    if (
        check["responsibility"] != "owner"
        or check.get("min_months")
        or check.get("recency_months")
        or check.get("exclusions")
        or any(a.get("result") for a in check["actions"])
    ):
        return False
    if len(check["actions"]) != 1:
        # A cash desk that also requires reconciliation needs both records.
        return kind == "retail" and [a["action"] for a in check["actions"]] == [
            "收银",
            "对账",
        ]
    action = check["actions"][0]
    verb = action["action"]
    targets = set(action["objects"])
    if kind == "broadcast":
        return verb in _HOST and targets in (set(), {"带货"})
    if kind == "retail":
        if verb == "收银":
            return not targets
        return (
            verb in {"接待", "陈列", "销售", "推荐", "解答"}
            and bool(targets)
            and targets <= {*_SHOPPERS, *_GOODS, "产品"}
        )
    if kind == "sales":
        if verb == "拓客":
            return not targets
        return (
            verb in {*_ACQUIRE, "拜访"}
            and bool(targets)
            and targets <= {"市场", "渠道", "客户", "客户路线"}
        )
    return False


def primary_checks(items, title):
    """Group alternative, explicitly stated primary tasks of a general vacancy.

    Keep the first executable check intact if it requires a particular client,
    product, degree of ownership, compound action or explicit result.
    """
    executable = [item for item in items if item.get("check")]
    if not executable:
        return []
    kind = _primary_kind(title)
    first = executable[0]
    if not kind or not _direct_duty(first["check"], kind):
        return [first]
    if len(first["check"]["actions"]) != 1 or (
        kind == "broadcast" and first["check"]["actions"][0]["objects"]
    ):
        return [first]
    return [item for item in executable if _direct_duty(item["check"], kind)][:4]
