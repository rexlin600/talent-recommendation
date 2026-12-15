"""Positive evidence for specialized preferences. Missing facts never earn a hit."""

import re

from app.services.talent.profile.career import _months
from app.services.talent.profile.work_proof import compact, statements

_UNRELIABLE = re.compile(
    r"不涉及|不属于|非本人|未从事|没有|无相关|不负责|未做|求职|应聘|拟从事|期望|希望|意向|目标岗位|课程|实训|教学|招聘|培训|模拟|计划从事"
)
_CLIENT = re.compile(
    r"服务于|服务客户|客户为|对接|客户是|合作方|供应商|技术支持|提供软件|提供系统|系统开发|为.+提供"
)
_PHONE = re.compile("电销|电话销售|电话客服|话务员|客服热线|热线客服")
_MANAGED = re.compile(
    "指导|管理团队|负责团队|培训|督导|带领|招募|团队管理|运营主播|直播运营"
)
_DUTY = re.compile(
    r"负责|从事|担任|开展|完成|本人|独立|执行|主要工作|协助|参与|日常工作|工作内容|为业主"
)


def _work(item):
    title = compact(item.position or item.role)
    clauses = [
        text
        for text in statements(item.responsibilities, item.activity, item.achievements)
        if not _UNRELIABLE.search(text) and not _CLIENT.search(text)
    ]
    return title, clauses


def _school(facts, rule):
    negative, missing = [], False
    for item in facts:
        if item.basis != "school_directory" or item.historical:
            continue
        fields = {f.key: f.value for f in item.fields}
        if rule.check.minimum and "本科" not in fields.get("schoolDegree", ""):
            continue
        source = fields.get("ownershipSource")
        kind = fields.get("schoolOwnership")
        if not source or not kind or not item.evidence:
            missing = True
            continue
        if rule.check.key == "admission":
            if kind == "公办" and fields.get("schoolAdmission") == "统招":
                return "supported", f"同段公办本科及统招 · {source}", item.evidence
            if fields.get("schoolAdmission") == "非统招":
                negative.extend(item.evidence)
            else:
                missing = True
            continue
        if kind == "公办":
            return "supported", f"公办 · {source}", item.evidence
        if kind == "民办":
            negative.extend(item.evidence)
    if negative and not missing:
        known = {(x.resume_id, x.record_id) for x in negative}
        if all(
            (x.resume_id, x.record_id) in known
            for i in facts
            if i.basis == "education_record"
            for x in i.evidence
        ):
            return (
                "gap",
                (
                    "对应本科为非统招"
                    if rule.check.key == "admission"
                    else "已核对的就读院校均为民办"
                ),
                negative,
            )
    if rule.check.key == "admission":
        return "unknown", "缺少同段公办本科和统招记录", []
    return "unknown", "缺少对应学历院校的有效办学性质证据", []


def _branch_matches(item, sector, activity):
    title, duties = _work(item)
    if _MANAGED.search(title) or _UNRELIABLE.search(title) or _CLIENT.search(title):
        return False
    primary = [
        title,
        *[d for d in duties if _DUTY.search(d) and not _MANAGED.search(d)],
    ]
    if not any(re.search(activity, t) for t in primary):
        return False
    industries = [
        i.name
        for i in item.industries
        if i.relationship in {"work_industry", "employer_industry", "direct_business"}
        and i.origin in {"resume_field", "resume_statement", "company_directory"}
    ]
    # No client industries, past projects or undated cross-job joins.
    return bool(
        any(re.search(sector, compact(s)) for s in [title, *industries])
        or any(re.search(sector, d) and re.search(activity, d) for d in primary)
    )


def _duration(check, work, today, proof, bounds):
    evidence, observations, gaps = [], [], []
    for sector, activity in check.branches:
        lower, upper, refs = [], [], []
        incomplete = False
        for item in work:
            if not _branch_matches(item, sector, activity):
                continue
            refs.append(proof(item))
            start = bounds(item.start_date, item.start_precision)
            end = (
                (today, today)
                if item.ongoing
                else bounds(item.end_date, item.end_precision)
            )
            if (
                not start
                or not end
                or (item.ongoing and item.end_date)
                or start[1] > min(end[0], today)
                or start[0] > today
            ):
                incomplete = True
                continue
            lower.append((start[1], min(end[0], today)))
            upper.append((start[0], min(end[1], today)))
        guaranteed, possible = _months(lower), _months(upper)
        if refs:
            evidence.extend(refs)
            observations.append(
                f"可证实 {guaranteed} 个月"
                + ("，日期有缺失" if incomplete else f"，最多 {possible} 个月")
            )
        if check.maximum is not None and guaranteed > check.maximum:
            gaps.append(True)
            continue
        if (
            guaranteed >= check.minimum
            and refs
            and (
                check.maximum is None or (not incomplete and possible <= check.maximum)
            )
        ):
            return (
                "supported",
                f"同段品类与职能匹配，去重后可证实 {guaranteed} 个月",
                refs,
            )
    if gaps and len(gaps) == len(check.branches):
        return "gap", "所有替代分支的可证实年限均超过上限", evidence
    return (
        "unknown",
        "；".join(observations) or "缺少同段品类、职能与任职日期证据",
        evidence,
    )


def _automatic(rule, facts, work, today, proof, bounds):
    check = rule.check
    if check.key in {"public", "admission"}:
        return _school(facts, rule)
    if check.branches:
        return _duration(check, work, today, proof, bounds)
    for item in work:
        title, duties = _work(item)
        duties = [d for d in duties if _DUTY.search(d)]
        role = [
            x
            for x in [title, *duties]
            if not _CLIENT.search(x) and not _UNRELIABLE.search(x)
        ]
        joined = " ".join(role)
        if check.key == "operations" and item.direct_operations:
            return (
                "supported",
                "本人一线作业 · " + item.direct_operations[0],
                [proof(item)],
            )
        if (
            check.key == "principal"
            and item.employment_side == "principal"
            and any(_PHONE.search(d) and not _MANAGED.search(d) for d in role)
        ):
            return "supported", "甲方身份及电话岗位有同段任职证据", [proof(item)]
        if check.key == "pharmacy":
            if re.search("见习|实习|学生|学徒|兼职|志愿者|短期工", title):
                continue
            where = re.search(
                "中药房|代煎中心", joined + " " + compact(item.department)
            )
            doing = re.search(
                "调剂|审方|煎药|代煎(?!中心)|药师|中药士|配药|发药|抓药|中药饮片",
                joined,
            )
            if where and doing:
                return (
                    "supported",
                    "同段任职包含中药房或代煎中心及相关工作",
                    [proof(item)],
                )
        if check.key in {"construction", "design"}:
            if not (
                re.search("旧改|局改|旧房改造|局部改造|老房翻新", joined)
                and re.search("家装|家居|住宅|旧房|老房|家庭装修", joined)
            ):
                continue
            if check.key == "construction" and re.search(
                "施工管理|管理施工|施工现场管理|现场施工管理", joined
            ):
                return "supported", "同段家装改造和施工管理", [proof(item)]
            if (
                check.key == "design"
                and re.search("设计师|设计方案|方案设计|室内设计|家装设计", joined)
                and re.search("toc|to-c|2c|业主|个人客户|家庭客户|消费者", joined)
            ):
                return "supported", "同段家装改造设计和个人客户服务", [proof(item)]
    return "unknown", check.guidance, []


def verify(rule, facts, experiences, today, make_proof, bounds):
    def proof(item):
        text = " · ".join(
            filter(
                None,
                (
                    item.company,
                    item.position,
                    item.department,
                    item.responsibilities,
                    item.activity,
                    item.achievements,
                    item.source.snippet,
                ),
            )
        )
        return make_proof(item, text or item.source.snippet)

    work = [i for i in experiences if i.kind == "work" and not i.historical]
    return _automatic(rule, facts, work, today, proof, bounds)
