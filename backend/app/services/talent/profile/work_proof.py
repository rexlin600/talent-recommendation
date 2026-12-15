"""Positive, source-local statements. A client, an intention or a team is not the subject."""

import re
from unicodedata import normalize


def compact(value):
    return re.sub(r"\s+", "", normalize("NFKC", value or "")).lower()


def statements(*texts):
    for text in texts:
        for clause in re.split(r"[。！!？?；;\n]", text or ""):
            if clause.strip():
                yield compact(clause)


_DENIED = re.compile(
    r"未曾|未做|没有|无相关|不(?:做|是|曾|负责|涉及|从事|属于)|希望|应聘|求职|意向|目标岗位|拟从事|招聘|要求|培训课程"
)
_MANAGES = re.compile(
    r"监督|安排|指导|考核|督促|培训|管理|带领|组织|协调|团队|下属|员工|人员|班组|流程|系统|软件|开发"
)
_OPERATES = re.compile(
    r"拣货|理货|分拣|上架补货|货架补货|打包发货|补货上架|搬运货物|仓内打包"
)
_SELF = re.compile(
    r"(?:本人|自己|亲自|亲身|独立|具体|直接|日常|每日|每天|负责|从事|参与|实际操作|工作内容[:为])+[了过]*(?:商品|仓库|门店|超市|货物|生鲜|一线)?"
)


def employment_proof(row, company):
    """Only confirmed employer aliases and direct statements about this appointment."""
    title = compact(row.get("position_title"))
    duties = list(
        statements(
            row.get("responsibilities"),
            row.get("work_content"),
            row.get("work_achievements"),
        )
    )
    sides = set()
    operations = []
    if re.fullmatch(r"(?:仓库|超市|门店|生鲜)?(?:拣货|理货|分拣|补货)员", title):
        operations.append(title)
    for clause in [title, *duties]:
        if _DENIED.search(clause):
            continue
        if re.search(
            r"(?:^|[,(，:])(?:本人(?:就职于|属于|为)?|任职于|担任|就职于|作为|我方为|公司为)?(?:甲方(?:自营|直营|自建|直签)?|自营|自建)(?:客服|话务|热线|电销|电话客服|电话销售|呼叫中心|坐席|团队|岗位|端|公司|直签|$|[,):])",
            clause,
        ):
            sides.add("principal")
        if re.search(
            r"(?:^|[,(，:])(?:本人(?:就职于|属于|为)?|任职于|担任|就职于|作为|我方为|公司为)?(?:乙方|外包|劳务派遣|bpo)(?:客服|话务|电销|电话客服|呼叫中心|坐席|团队|岗位|端|公司|人员|员工|$|[,):])",
            clause,
        ):
            sides.add("vendor")
        for action in re.split(r"[,，]", clause):
            if (
                (m := _OPERATES.search(action))
                and not _MANAGES.search(action)
                and (
                    _SELF.fullmatch(action[: m.start()])
                    or re.fullmatch(
                        r"(?:拣货|理货|分拣|补货|打包|上架|、|和|及|与)+", action
                    )
                )
            ):
                operations.append(action[:120])
    aliases = company.get("aliases") or []
    names = [row.get("company_name"), company.get("label")]
    if isinstance(aliases, list):
        names.extend(alias for alias in aliases if isinstance(alias, str))
    return {
        "employmentSide": next(iter(sides))
        if len(sides) == 1
        else ("conflict" if sides else None),
        "directOperations": list(dict.fromkeys(operations))[:6],
        "employerNames": list(
            dict.fromkeys(n.strip() for n in names if n and n.strip())
        ),
    }
