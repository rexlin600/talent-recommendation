"""Read explicit work-pattern clauses without inferring availability from free text."""

import re
import unicodedata

_UNCERTAIN = re.compile(r"或|任选|可选|视情况|如需|若|如果|按需|优先")
_HEADING = re.compile(
    r"^(?:工作时间|工作安排|班次|工作班次|任职要求|出差安排|驻场安排)[:：]"
)
_START = r"(?:(?:必须|须|需(?:要)?|要求|岗位需要|岗位涉及|能|能够)?(?:适应|配合|接受|承担|上|进行|安排)?(?:固定|经常|长期|定期)?)"
_PATTERNS = {
    "night_shift": re.compile(_START + r"(?:含夜班|夜班)(?:制|工作)?"),
    "rotating_shift": re.compile(
        _START + r"(?:倒班|轮班|两班倒|三班倒|早晚班轮班|早晚轮班)(?:制|工作)?"
    ),
    "travel": re.compile(
        r"(?:必须|须|需(?:要)?|要求|岗位需要|岗位涉及|接受|配合|适应|能接受|定期|经常)+出差"
    ),
    "assignment": re.compile(
        r"(?:必须|须|需(?:要)?|要求|岗位需要|岗位涉及|接受|配合|适应|能接受|长期)+驻场(?:工作)?"
    ),
}
_TRAVEL_DAYS = re.compile(
    r"(?:需(?:要)?|必须|要求)?每月(?:需(?:要)?|须)?出差(?:至少|不少于)?(?P<days>\d{1,2})天"
)
_TRAVEL_MINIMUM = re.compile(
    r"(?:(?:应聘者|候选人|本人)?(?:必须|需(?:要)?|须|要求|一定要)?"
    r"(?:能够|能|可以|可|愿意)?(?:接受|适应|配合)?出差[,，]每月(?:至少|不少于)|"
    r"(?:必须|需(?:要)?|须|要求|一定要)?(?:能够|能|可以|可)?(?:接受|适应)?每月(?:至少|不少于)出差)"
    r"(?P<days>\d{1,2})天"
)
_TRAVEL_EN = re.compile(
    r"(?:(?:candidate[s]?\s+)?must\s+(?:be\s+(?:willing|able)\s+to\s+)?travel|"
    r"(?:business\s+)?travel\s+(?:is\s+)?required|(?:be\s+)?willing(?:ness)?\s+to\s+travel(?:\s+preferred)?)"
    r"(?:\s+(?:at\s+least\s+)?(?P<days>\d{1,2})\s+days?\s+per\s+month)?[.]?",
    re.IGNORECASE,
)
_OVERNIGHT = re.compile(
    r"(?P<start>1[89]|2[0-3]):[0-5]\d(?::[0-5]\d)?(?:至|到|[–—-])"
    r"(?:次日)?(?P<end>0?\d|1[01]):[0-5]\d(?::[0-5]\d)?"
)


def stated_work_pattern(text: str) -> dict[str, int | bool]:
    text = re.sub(r"[\t ]+", "", unicodedata.normalize("NFKC", text))
    if _UNCERTAIN.search(text):
        return {}
    result = {}
    for part in re.split(r"[，,。；;、\n()]", _HEADING.sub("", text)):
        if _OVERNIGHT.fullmatch(part):
            result["night_shift"] = True
        for key, pattern in _PATTERNS.items():
            if pattern.fullmatch(part):
                result[key] = True
        if (match := _TRAVEL_DAYS.fullmatch(part)) and 0 < (
            days := int(match["days"])
        ) <= 31:
            result["travel"] = True
            result["travel_days"] = max(result.get("travel_days", 0), days)
    return result


_ACCEPTANCE_LEAD = re.compile(
    r"^(?:(?:希望|期望|建议|最好|优先考虑|要求)?(?:应聘者|候选人|应聘人员|求职者|本人)?)"
    r"(?:(?:必须|须|需要|需|应当|要求|一定要|务必)(?:能够|能|可以|可)?(?:接受|适应|配合|承担|进行|上)?|"
    r"(?:能够|能|可以|可)?(?:接受|适应|配合))"
)
_ARRANGEMENT_NAME = re.compile(r"夜班|轮班|倒班|两班倒|三班倒|出差|驻场")
_DIRECT_ARRANGEMENT = re.compile(
    r"^(?:每[周月年]|定期|经常|长期|短期|偶尔|频繁|高频|夜班|轮班|倒班|两班倒|三班倒|出差|驻场|(?:在|到).{1,12}驻场)"
)
_NOT_ACCEPTANCE = re.compile(
    r"不要求|无需|无须|不必|不一定|不需要|不接受|不适应|不强制|非必需|非必须|不限|经验|经历|补贴|报销|报告|审批|"
    r"(?:夜班|轮班|倒班|出差|驻场)(?:人员|员工|司机|同事|记录|报表|培训|调度|调配)"
)
_ACCEPTANCE_SUFFIX = re.compile(
    r"(?:者?(?:优先(?:考虑)?|加分|为佳|更佳)|(?:均可|即可|二选一|任选其一))$"
)
_BRANCH_OR = re.compile(r"或者?|任选其一")
_BRANCH_AND = re.compile(r"以及|并且|且|和|与|及|、")
_MODIFIER = r"(?:定期|经常|长期|短期|偶尔|频繁|高频|固定|下乡|区域内|全国|异地|外地|跨省|省内|省外|国内|海外|每[周月年次][\d一二三四五六七八九十]{0,3}[天周月次]?)"
_LOCATION = r"[\u4e00-\u9fff]{2,12}"
_QUALIFIED_ARRANGEMENT = re.compile(
    rf"(?:{_MODIFIER}|(?:在|到|赴|前往){_LOCATION})*"
    r"(?P<name>夜班|轮班|倒班|两班倒|三班倒|出差|驻场)"
    rf"(?:工作)?(?:{_MODIFIER}|(?:在|到|至|于)?{_LOCATION}|[，,（(].+)?"
)


def work_acceptance_options(
    label: str,
) -> tuple[str, list[dict[str, bool | int] | None]] | None:
    """Read the candidate's required arrangements, preserving alternatives and unencoded limits."""
    original = unicodedata.normalize("NFKC", label).strip(" 。；;")
    text = re.sub(r"\s+", "", original)
    if match := _TRAVEL_EN.fullmatch(original) or _TRAVEL_MINIMUM.fullmatch(text):
        if match["days"] is None:
            return "all", [{"travel": True}]
        days = int(match["days"])
        return "all", [
            {"travel": True, "travel_days": days} if 0 < days <= 31 else None
        ]
    if re.fullmatch(r"(?:可|能|可以|能够|愿意)出差(?:者?优先|加分)?", text):
        return "all", [{"travel": True}]
    lead = _ACCEPTANCE_LEAD.match(text)
    if not lead or _NOT_ACCEPTANCE.search(text) or not _ARRANGEMENT_NAME.search(text):
        return None
    body = _ACCEPTANCE_SUFFIX.sub("", text[lead.end() :])
    if not re.search(
        r"接受|适应|配合|承担|进行|上$", lead[0]
    ) and not _DIRECT_ARRANGEMENT.match(body):
        return None
    choice_suffix = re.search(r"(?:二选一|任选其一|均可)$", text)
    if _BRANCH_OR.search(body) and _BRANCH_AND.search(body):
        return "all", [None]
    has_or = _BRANCH_OR.search(body)
    operator = "any" if has_or or choice_suffix else "all"
    branches = (_BRANCH_OR if has_or else _BRANCH_AND).split(body)
    values = []
    for branch in branches:
        branch = _ACCEPTANCE_LEAD.sub("", branch, count=1)
        # Every character must belong to a supported bound. In particular,
        # willingness to travel does not cover an unknown location or frequency.
        if _TRAVEL_DAYS.fullmatch(branch):
            value = stated_work_pattern(branch)
        elif simple := re.fullmatch(
            r"(夜班|轮班|倒班|两班倒|三班倒|出差|驻场)(?:制|工作|安排)?", branch
        ):
            value = stated_work_pattern("接受" + simple[1])
        elif (
            len(_ARRANGEMENT_NAME.findall(branch)) == 1
            and not re.search(
                r"安排|人员|员工|司机|同事|陪同|不含|除外|视情况|可能|如需|如果|调度|调配|计划|管理",
                branch,
            )
            and (qualified := _QUALIFIED_ARRANGEMENT.fullmatch(branch))
        ):
            # The generic arrangement is necessary, but accepting it alone
            # cannot establish the requested location, duration or frequency.
            value = stated_work_pattern("接受" + qualified["name"]) | {
                "unresolved": True
            }
        else:
            value = {}
        values.append(value or None)
    return operator, values


def is_simple_travel_condition(label: str) -> bool:
    """Only editable when the complete requirement has a structured equivalent."""
    parsed = work_acceptance_options(label)
    if not parsed:
        return False
    _, branches = parsed
    return bool(
        len(branches) == 1
        and branches[0]
        and "travel" in branches[0]
        and "unresolved" not in branches[0]
    )


_TRAVEL_ANSWER = re.compile(
    r"(?:出差意愿|是否接受出差|接受出差|是否可出差|能否出差|willing(?:ness)?totravel):"
    r"(?P<answer>是|否|可|可以|能|愿意|(?:可以|可|能|能够|愿意)?接受|不能|不愿意|不接受|yes|no)(?:出差)?"
)
_TRAVEL_CAP = re.compile(
    r"(?:每月(?:最多)?(?:可)?出差天数:|maxtraveldayspermonth:|"
    r"每月(?:最多可|可最多|可接受最多|最多能)出差|"
    r"(?P<accepted>(?:可|能|愿意)?接受出差),每月最多(?:可出差)?)"
    r"(?P<days>\d{1,2})(?:天|days?)?"
)


def resume_travel_declaration(quote: str) -> dict[str, bool | int]:
    """Only the applicant's complete, present-tense answer can establish consent."""
    text = (
        re.sub(r"\s+", "", unicodedata.normalize("NFKC", quote)).strip("。.").casefold()
    )
    if match := _TRAVEL_ANSWER.fullmatch(text):
        return {
            "travelAcceptance": match["answer"]
            not in {"否", "不能", "不愿意", "不接受", "no"}
        }
    if match := _TRAVEL_CAP.fullmatch(text):
        days = int(match["days"])
        if days > 31 or (not days and match["accepted"]):
            return {}
        return {"maxTravelDaysPerMonth": days} | (
            {"travelAcceptance": True} if match["accepted"] else {}
        )
    if re.fullmatch(
        r"(?:本人)?(?:(?:可|能|可以|能够|愿意)(?:接受)?|接受)出差|willingtotravel", text
    ):
        return {"travelAcceptance": True}
    if re.fullmatch(
        r"(?:本人)?(?:不接受|不能|无法|不愿意|拒绝)出差|(?:notwilling|unable)totravel",
        text,
    ):
        return {"travelAcceptance": False}
    return {}
