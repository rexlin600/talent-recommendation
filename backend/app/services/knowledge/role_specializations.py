"""One-way, source-checked specializations for broad employment requirements."""

import re

from app.services.knowledge.concepts import concept_expansions, concept_labels

# Siblings of '客服' include reception desks and management. Family membership
# alone is never a positive qualification. A specific requirement never widens.
_SERVICE = re.compile(
    r"(?:电话|热线|语音|网络|在线|线上|售前|售后|电商|淘宝|京东|天猫(?:京东)?|"
    r"企业|呼入|外呼|移动(?:呼入|外呼)?|投诉|客诉|呼叫中心)?(?:客服|客户服务)"
    r"(?:专员|人员|代表|坐席|岗)?"
)
_SALES = re.compile(
    r"(?:渠道|终端|区域|门店|产品|汽车|新车|电话|网络|大客户|服装|零售|线上|线下)?"
    r"销售(?:专员|顾问|人员|代表|员|岗)?"
)
BROAD_ROLES = {"客服": _SERVICE, "客户服务": _SERVICE, "销售": _SALES}


def attach_specializations(connection, version, requirements):
    """Bind candidate codes once when publishing or reading the job, not per person."""
    terms = [
        term
        for row in requirements
        if row.get("enabled", True)
        for term in ((row.get("rule") or {}).get("terms") or [row])
        if term["kind"] == "role"
        and term["label"] in BROAD_ROLES
        and term.get("concept_code")
    ]
    if not terms:
        return
    refs = {("position", term["concept_code"]) for term in terms}
    relations = concept_expansions(connection, version, refs)
    parents = {
        ref: {
            (cat, code)
            for cat, code, grade, _ in relatives
            if cat == "position" and grade == "BROADER"
        }
        for ref, relatives in relations.items()
    }
    narrower = concept_expansions(
        connection, version, {p for values in parents.values() for p in values}
    )
    children = {
        parent: {
            (cat, code)
            for cat, code, grade, allowed in relatives
            if cat == "position" and grade == "NARROWER" and allowed
        }
        for parent, relatives in narrower.items()
    }
    if not children:
        return
    labels = concept_labels(connection, refs.union(*children.values()))
    for term in terms:
        ref = "position", term["concept_code"]
        subject = term["label"]
        if labels.get(ref) != subject:
            continue
        # A published direct relationship (including a non-gating RELATED
        # edge) takes precedence over derived title specialization.
        direct = {r[1] for r in relations.get(ref, ()) if r[0] == "position"}
        codes = {
            code
            for parent in parents.get(ref, ())
            for cat, code in children.get(parent, ())
            if code != ref[1]
            and code not in direct
            and BROAD_ROLES[subject].fullmatch(labels.get((cat, code), ""))
        }
        if codes:
            term["role_specializations"] = sorted(codes)


# A same-episode title and a personal service/sales activity are both required.
# Never infer tenure from isolated duties on a different post.
_SERVICE_ACTION = re.compile(
    r"(?:解答|答复|回复|受理|解决|跟进|处理|接待|接听|回访|对接|回应).{0,12}"
    r"(?:来电|热线|咨询|疑问|投诉|诉求|售后|客诉|工单|客户|顾客|用户|买家)|"
    r"(?:客户|顾客|用户|买家).{0,7}(?:咨询|投诉|疑问|问题|来电|诉求).{0,4}(?:处理|回复|解答|受理|接听)|"
    r"(?:担任|从事|负责)(?:在线|语音|售后|电话|热线)?(?:客服|客户服务)"
)
_SALES_ACTION = re.compile(
    r"(?:销售|推广|推销|售卖|促成|签订|完成).{0,8}(?:产品|商品|签约|订单|销售任务|销售业绩|销售额|销售目标|成交)|"
    r"(?:销售|售卖|签约|成交)(?:了|共)?[0-9]+|"
    r"(?:产品|商品|汽车|保险|服装|新车|渠道).{0,3}(?:销售|售卖)|"
    r"(?:开发|拓展|开拓|跟进|拜访|挖掘).{0,5}(?:客户|客源)|"
    r"(?:负责|从事|担任).{0,6}销售"
)
_INDIRECT = re.compile(
    r"没有|不是|不曾|不负责|不参与|不涉及|无需|从未|未曾|未负责|未做|未接触|"
    r"协助|配合|代为|团队|同事|他人|培训|学习|招聘|设计|研发|测试|数据统计|报表|统计|核算|话术"
)


def confirmed_practice(subject, position, clauses):
    matcher = BROAD_ROLES.get(subject)
    if matcher is None or not position:
        return None
    # A repeated alias or a change in channel can describe the same role.
    # Mixed roles ("销售/客服"), supporting roles and internships cannot.
    names = [p for p in re.split(r"[|/、()]", position) if p]
    if not names or not all(
        matcher.fullmatch(re.sub(r"^(?:高级|资深|中级|初级)", "", label))
        for label in names
    ):
        return None
    action = _SALES_ACTION if subject == "销售" else _SERVICE_ACTION
    return next(
        (
            clause
            for _, clause in clauses
            if not _INDIRECT.search(clause) and action.search(clause)
        ),
        None,
    )
