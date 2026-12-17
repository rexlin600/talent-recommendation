"""Retrieval-only signals with source locators. Never create matching facts."""

import re
from collections import defaultdict
from functools import lru_cache

from sqlalchemy import or_, select

from app.common.util.project_industry_context import industry_alias_names
from app.common.util.resume_text_util import resume_lookup_key
from app.dao.knowledge.catalog import catalog_table
from app.services.job.portrait.occupational_target import _duties
from app.services.knowledge.skill_mappings import skill_mentions
from app.services.knowledge.work_activities import duty_topics
from app.services.recommendation.kb_projection import catalog, contains_name
from app.services.recommendation.relevance import (
    _CONTEXT,
    _NON_PRACTICE,
    _own_clauses,
    practice_aliases,
)

# These words qualify a product or outlet in a duty. Resolve their category
# against the active vocabulary too; no literal external code is trusted.
_OUTLETS = {
    "便利店": "零售业",
    "商超": "零售业",
    "烟酒店": "零售业",
    "超市": "零售业",
}
_PRODUCTS = {
    "啤酒": "酒类",
    "红酒": "酒类",
    "葡萄酒": "酒类",
    "酒水": "酒类",
    "临期酒": "酒类",
}
_CHANNEL = re.compile(r"渠道|客户|铺货|终端|进店|经销商|分销|拜访|客群")
_PRODUCT = re.compile(
    r"销售|经销|分销|推广|代理|生产|加工|研发|铺货|配送|陈列|回收|采购"
)
_EXCLUDED = re.compile(r"不负责|不涉及|不销售|不从事|未曾|没有|希望|意向|招聘|岗位要求")
_INDIRECT = re.compile(
    r"(?:不|未)(?:会|含|参与|使用|需要|要求|熟悉|考虑|限|做|负责|接触|维护|开发|拜访|执行|承担|开展)|"
    r"无需|无须|从未|并非|非本人|协助|辅助|配合|指导|培训|课程|学习|计划|拟开展|"
    r"团队|同事|公司主营|业务范围|模拟|观摩|旁听|话术|达成率|"
    r"由.{1,8}(?:负责|完成|执行)|"
    r"(?:记录|分析|整理|收集|汇总|检查).{0,8}(?:销售|客户拜访|拜访客户|客户开发)"
)
_INDIRECT_ACTION = re.compile(
    r"报表|统计|方案|(?:拜访|开发|推广|拓展|维护)(?:记录|明细|数据|分析|档案|系统)|"
    r"(?:维护|跟踪|联系)(?:已|原先已)(?:开发|拓展)客户"
)
_GENERIC = {
    "沟通",
    "管理",
    "沟通能力",
    "学习能力",
    "团队合作",
    "执行力",
    "表达能力",
    "办公软件",
}
_GENERIC_HINTS = _GENERIC | {
    "office",
    "microsoft office",
    "word",
    "excel",
    "ppt",
    "powerpoint",
}


@lru_cache(maxsize=4)
def _business_terms(industry):
    """Prefix lookup on the small active industry vocabulary, never on people."""
    terms = {}
    for label, code in industry.names.items():
        if code and re.fullmatch("[㐀-鿿]{2,24}", label):
            for word in industry_alias_names(label):
                if word not in terms:
                    terms[word] = code
                elif terms[word] != code:
                    terms[word] = None
    terms.update({k: v for k, v in industry.names.items() if k in terms})
    for label, canonical in (_PRODUCTS | _OUTLETS).items():
        if code := industry.resolve(canonical):
            terms.setdefault(label, code)
    lengths = defaultdict(set)
    for label, code in terms.items():
        if code:
            lengths[label[0]].add(len(label))
    return terms, {
        initial: sorted(sizes, reverse=True) for initial, sizes in lengths.items()
    }


def _business(industry, clause):
    if not clause or _EXCLUDED.search(clause):
        return
    channel = _CHANNEL.search(clause)
    if not channel and not _PRODUCT.search(clause):
        return
    terms, lengths = _business_terms(industry)
    end = 0
    for start, initial in enumerate(clause):
        if start < end:
            continue
        for size in lengths.get(initial, ()):
            word = clause[start : start + size]
            if len(word) != size or not (code := terms.get(word)):
                continue
            end = start + size
            # A customer's inquiry is an action, not a consulting company.
            if word == "咨询" and not re.match(
                r"(?:企业|公司|行业|机构|客户)", clause[end:]
            ):
                break
            if word in _OUTLETS and not channel:
                break
            kind = "channel" if channel and word not in _PRODUCTS else "product"
            yield kind, code, word
            break


def _source_skills(connection, subject, owners, muted=()):
    """One review sample per owner/code. Never treat this as all evidence."""
    _, skill, _ = catalog_table("skill")
    src, kb = skill_mentions.c, skill.c
    query = (
        select(
            src.subject_id,
            src.source_field,
            src.excerpt,
            src.concept_code,
            kb.concept_name,
            kb.aliases,
            kb.state,
        )
        .select_from(skill_mentions.join(skill, src.concept_code == kb.concept_code))
        .where(
            src.subject_type == subject,
            src.subject_id.in_(owners),
            kb.state.in_((1, 3) if subject == "job" else (3,)),
            or_(kb.state == 3, src.status == "mapped"),
            kb.is_deleted == 0,
            kb.skill_kind.in_(("SKILL", "METHOD", "TOOL", "EXPERIENCE")),
        )
        .order_by(src.subject_id, src.concept_code)
    )
    disabled = {term.get("concept_ref") or term.get("concept_code") for term in muted}
    excluded = _GENERIC_HINTS | {resume_lookup_key(term["label"]) for term in muted}
    by_owner = defaultdict(list)
    for owner, field, excerpt, code, label, aliases, state in connection.execute(query):
        if state == 1:
            by_owner[owner].append(
                {
                    "kind": "skill",
                    "ref": code,
                    "source_field": field,
                    "excerpt": excerpt,
                }
            )
            continue
        names = [
            resume_lookup_key(t)
            for t in (label, *(aliases or ()))
            if isinstance(t, str)
        ]
        if code in disabled or excluded.intersection(names):
            continue
        text = resume_lookup_key(excerpt)
        matched = next(
            (key for key in names if len(key) >= 2 and contains_name(text, key)), None
        )
        if matched:
            by_owner[owner].append(
                {
                    "kind": "skill_hint",
                    "ref": code,
                    "label": label,
                    "source_field": field,
                    "matched": matched,
                }
            )
    return by_owner


def _practices(clause):
    # Only controlled actions with an object, never a title or a pending
    # dictionary entry. Share the matcher's verb/object equivalences.
    if (
        _CONTEXT.search(clause)
        or _NON_PRACTICE.search(clause)
        or _INDIRECT_ACTION.search(clause)
    ):
        return ()
    return (*duty_topics(clause), *practice_aliases(clause)[1])


def _approved_mentions(approved, text, field, index):
    for code, name in approved.mentions(text):
        if name in _GENERIC or resume_lookup_key(approved.labels[code]) in _GENERIC:
            continue
        yield {
            "kind": "skill",
            "ref": code,
            "label": approved.labels[code],
            "matched": name,
            "source_field": field,
            "clause": index,
        }


def _encode(industry, approved, sources, candidates, *, job, muted=(), conditions=()):
    blocked = {term.get("concept_ref") or term.get("concept_code") for term in muted}
    blocked.update(approved.resolve(term["label"]) for term in muted)
    # A muted compound clause cannot source a duty reference. A separate,
    # enabled clause with its own quote may still cite that skill.
    muted_mentions = {
        code for term in muted for code, _ in approved.mentions(term["label"])
    }
    excluded = {label for term in muted for label in _practices(term["label"])}
    business, practices, skills = {}, {}, {}
    pending = defaultdict(list)
    for item in candidates:
        if item["kind"] != "skill_hint":
            continue
        locator = ".".join(item["source_field"].split(".")[:2])
        pending[locator].append(item)
    for field, text in sources.items():
        for ordinal, clause in enumerate(text):
            where = {"source_field": field, "clause": ordinal}
            for kind, code, word in _business(industry, clause):
                ref = f"{kind}:{code}"
                business[ref, field, ordinal] = {
                    "kind": kind,
                    "ref": ref,
                    "label": industry.labels[code],
                    "matched": word,
                    **where,
                }
            if _EXCLUDED.search(clause):
                continue
            indirect = _INDIRECT.search(clause)
            if indirect:
                if not job or indirect[0] != "话术":
                    continue
                # A compliance-script clause can share a JD line with a
                # separate work-order duty. Never relax résumé ownership.
                fragments = [
                    part
                    for part in re.split(r"[，,；;。]", clause)
                    if not _INDIRECT.search(part)
                ]
                labels = (label for part in fragments for label in _practices(part))
            else:
                labels = _practices(clause)
            for label in labels:
                if label not in excluded:
                    ref = f"duty:{label}"
                    practices[ref, field, ordinal] = {
                        "kind": "practice",
                        "ref": ref,
                        "label": label,
                        **where,
                    }
            if indirect:
                continue
            # Recheck all current sources on publication. The review table
            # holds just one example per concept and may cite a different row.
            for item in _approved_mentions(approved, clause, field, ordinal):
                code = item["ref"]
                if code not in blocked and code not in muted_mentions:
                    skills[code, field, ordinal] = item
            for item in pending.get(field, ()):
                if contains_name(resume_lookup_key(clause), item["matched"]):
                    skills[item["ref"], field, ordinal] = dict(item, clause=ordinal)
    for item in conditions:
        if item["ref"] not in blocked:
            skills[item["ref"], item["source_field"], item["clause"]] = item
    return {
        "business_refs": sorted({k[0] for k in business}),
        "practice_refs": sorted({k[0] for k in practices}),
        "skill_hint_refs" if job else "skill_hints": sorted(
            {item["ref"] for item in skills.values() if item["kind"] == "skill_hint"}
        ),
        "kb_evidence": [*business.values(), *skills.values(), *practices.values()],
    }


def _conditions(approved, requirements):
    """Resolve exact skill spans in enabled conditions, including compound terms."""
    for row in requirements:
        if not row.get("enabled", True) or not row.get("use_recall", True):
            continue
        for term in (row.get("rule") or {}).get("terms") or (row,):
            if term["kind"] not in {
                "skill",
                "method",
                "tool",
                "experience",
                "role",
                "function",
            }:
                continue
            names = dict(approved.mentions(term["label"]))
            if not names:
                continue
            for index, proof in enumerate(
                term.get("evidence") or row.get("evidence") or ()
            ):
                text = proof.get("quote") or ""
                if (
                    proof.get("field") == "title"
                    or _EXCLUDED.search(text)
                    or _INDIRECT.search(text)
                ):
                    continue
                field = f"{proof.get('source_table')}.{proof.get('source_id')}.{proof.get('field')}"
                for item in _approved_mentions(
                    approved, text, field, proof.get("line_no") or index
                ):
                    if item["ref"] in names:
                        yield item


def _cited_requirements(approved, candidates, row, muted, scoped):
    """Some imports embed qualifications in a duties field, outside _duties.

    Allow a reviewed, still present quotation to supply just its skill. Do
    not turn the unscoped portion of the advertisement into practice topics.
    """
    fields = {
        f"job_duty.{row.duty_id}.responsibilities": row.responsibilities,
        f"job_work_content.{row.content_id}.content_items": row.content_items,
    }
    excluded = {code for term in muted for code, _ in approved.mentions(term["label"])}
    for item in candidates:
        if item["kind"] != "skill" or item["ref"] in excluded:
            continue
        quote = item["excerpt"]
        if _EXCLUDED.search(quote) or _INDIRECT.search(quote):
            continue
        field = item["source_field"]
        duty_lines = scoped.get(field.rsplit(".", 1)[0], ())
        for index, line in enumerate(fields.get(field) or ()):
            line = str(line)
            if line.strip() in duty_lines or not contains_name(
                resume_lookup_key(line), resume_lookup_key(quote)
            ):
                continue
            if _EXCLUDED.search(line) or _INDIRECT.search(line):
                continue
            for entry in _approved_mentions(approved, quote, field, index):
                if entry["ref"] == item["ref"]:
                    yield entry


def job_hints(connection, job_id, row, requirements, muted):
    title = row.title
    roles = {term["label"] for term in requirements if term["kind"] == "role"} | {title}
    sources = {}
    for name, source, values in (
        ("job_duty", row.duty_id, row.responsibilities),
        ("job_work_content", row.content_id, row.content_items),
    ):
        if source:
            sources[f"{name}.{source}"] = [
                line for _, line in _duties(values, title, roles)
            ]
    approved = catalog(connection, "skill")
    disabled = [
        term
        for requirement in requirements
        if not requirement.get("enabled", True)
        or not requirement.get("use_recall", True)
        for term in ((requirement.get("rule") or {}).get("terms") or (requirement,))
        if term["kind"]
        in {"function", "responsibility_scope", "skill", "experience", "method", "tool"}
        and term not in muted
    ]
    muted = [*muted, *disabled]
    skills = _source_skills(connection, "job", [job_id], muted)
    return _encode(
        catalog(connection, "industry"),
        approved,
        sources,
        skills[job_id],
        job=True,
        muted=muted,
        conditions=(
            *_conditions(approved, requirements),
            *_cited_requirements(approved, skills[job_id], row, muted, sources),
        ),
    )


def talent_hints(connection, portraits):
    industry = catalog(connection, "industry")
    approved = catalog(connection, "skill")
    skills = _source_skills(connection, "talent", portraits.keys())
    for owner, facts in portraits.items():
        sources = {}
        for episode in facts.occupational_facts.experiences:
            source = episode.source
            if episode.historical or source.source_type not in {
                "resume_work_experience",
                "resume_project_experience",
            }:
                continue
            locator = f"{source.source_type}.{source.record_id}"
            sources[locator] = list(_own_clauses(episode))
        yield owner, _encode(industry, approved, sources, skills[owner], job=False)
