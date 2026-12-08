"""Classify the person-directed action in a published résumé statement."""

import re

PERSON_COUNT = r"[一二两三四五六七八九十百\d]+(?:[-至到～~][一二两三四五六七八九十百\d]+)?\s*(?:余|多)?\s*(?:名|人|位)"
STAFF = r"(?:工程师|设计师|开发人员|技术人员|员工|成员|同事|销售人员|直接下属|直属(?:下属|成员|人员)|下属|实习生|业务员|专员|学员)"
TEAM = r"(?:[\u4e00-\u9fff]{0,5}?(?:团队成员|团队|小组|班组)|下属|部门员工)"
TEAM_RESPONSIBILITY = re.compile(
    rf"^(?:本人|我)?(?:主要|曾|全面)?负责(?P<target>(?:{PERSON_COUNT}的?)?{TEAM})(?:的)?(?:日常|人员|绩效)?管理(?:工作)?(?:$|[，,。])"
)
DIRECT_REPORTS = re.compile(
    rf"^(?:本人|我的)?直接下属[为共约有：:\s]*(?P<count>{PERSON_COUNT})"
)
TEAM_ARTIFACT = re.compile(
    r"^(?:的)?(?:负责人|主管|经理|设备|工具|文件|文档|档案|资料|名单|日程|日历|账号|帐号|邮箱|会议|数据|群聊|经费|预算|资产|考勤记录|招聘需求|管理系统|协作平台)"
)

MANAGEMENT = "团队管理"
MENTORING = "人员带教"

# The action is the author's own predicate. A second occurrence in an object
# such as 工单管理系统 or 指导手册 does not establish a second kind of action.
_ACTION = re.compile(
    r"^(?:本人|我)?(?:曾|独立|直接|全面|主要|牵头|负责|日常)*"
    r"(?P<verb>组建并管理|管理|带领|领导|带教|指导|培训)(?:了|过)?\s*"
)
_PEOPLE = re.compile(
    rf"^(?:{PERSON_COUNT}\s*(?:的?{TEAM}|{STAFF}|新人)?|(?:新入职|新进|新)?{STAFF}|新人|{TEAM})"
)
_JOIN = re.compile(
    r"(?<!组建)(?:并且|同时|并|且|以及)(?=(?:直接|负责)?(?:带教|指导|培训|管理|带领|领导))"
)
_NON_ACTION = re.compile(
    r"^(?:岗位要求|要求|计划|拟|预计|不|未|无|配合|协助|参与|希望)"
)
_ZERO = re.compile(r"^0+(?:[名人位]|$)")


def _action_label(part: str) -> str | None:
    if reports := DIRECT_REPORTS.match(part):
        return None if _ZERO.match(reports["count"]) else MANAGEMENT
    if TEAM_RESPONSIBILITY.fullmatch(part):
        return MANAGEMENT
    verb = _ACTION.match(part)
    if not verb:
        return None
    obj = part[verb.end() :]
    people = _PEOPLE.match(obj)
    if not people or _ZERO.match(obj):
        return None
    target = people.group()
    remainder = obj[people.end() :]
    if (
        target.endswith(("名", "位"))
        or re.search(r"手册|系统|文档|设备|协助|与|以及", target)
        or re.match(
            r"^(?:的|(?:日常|共同)?(?:使用|操作|提交|编制|负责|管理|维护|持有|产生|创建)(?:过)?的)",
            remainder,
        )
        or TEAM_ARTIFACT.match(remainder)
    ):
        return None
    return MENTORING if verb["verb"] in {"指导", "培训", "带教"} else MANAGEMENT


def people_actions(action: str) -> tuple[str, ...]:
    """Read the actor's predicate and its object in a published factual statement."""
    text = (action or "").strip()
    if not text or _NON_ACTION.match(text):
        return ()
    first, *following = _JOIN.split(text)
    label = _action_label(first)
    if not label:
        return ()
    labels = {label, *(_action_label(part) for part in following)}
    return tuple(label for label in (MANAGEMENT, MENTORING) if label in labels)
