"""Occupational relevance is verified on published experience, independently of eligibility."""

import re
from collections import defaultdict
from functools import lru_cache

from app.common.util.credential_privacy import mask_credential_identifiers
from app.common.util.project_industry_context import employer_nature_label
from app.common.util.resume_contact_mask import ResumeContactMask
from app.common.util.resume_text_util import resume_lookup_key
from app.schemas.recommendation.fit import (
    OccupationalMatch,
    OccupationalMatchEvidence,
)
from app.schemas.talent.profile import ProfileEvidence
from app.services.knowledge.work_activities import (
    ranking_activities,
    work_activity_terms,
)
from app.services.recommendation.occupational_focus import (
    GRADE_LABELS,
    GRADE_VALUES,
    developer_key,
    duty_targets,
    family_terms,
    occupational_focus,
    scope_grade,
    specific_activities,
)
from app.services.recommendation.practice_terms import activity_aliases
from app.services.talent.profile.practice_labels import responsibility_practices

# Remove level and title suffixes only in a job-title field. A shared level such
# as "经理" says nothing about the occupation of two people.
_LEVEL = re.compile(r"^(?:(?:高级|资深|初级|中级|见习)\s*)+")
_SUFFIX = re.compile(
    r"(?:团队经理|团队主管|校园代理|经理|主管|总监|工程师|专员|代表|顾问|人员|实习生|助理|岗位|一职|岗)$"
)
_UNSPECIFIED = {
    "未知",
    "不详",
    "不限",
    "其他",
    "其它",
    "未提及",
    "未填写",
    "未披露",
    "未说明",
    "暂无",
    "待确认",
    "未分类",
    "unknown",
    "n/a",
    "--",
    "——",
}
_GENERIC = {
    *_UNSPECIFIED,
    "经理",
    "主管",
    "总监",
    "专员",
    "工程师",
    "顾问",
    "助理",
    "人员",
    "岗位",
    "职位",
    "工作",
    "人才",
    "实习生",
    "全职",
    "兼职",
    "不限",
    "业务",
    "管理",
    "区域",
    "部门",
    "技术",
    "产品",
    "公司",
}
# These productive occupation heads also occur after a product or channel, e.g.
# 服装销售 and 渠道销售. Anchor at the end to distinguish 销售数据分析师.
_OCCUPATION_HEAD = re.compile(
    r"(?:销售|运营|采购|客服|会计|审计|招聘|运维|测试|设计|研发)$"
)
_NEGATIVE = re.compile(
    r"不从事|不涉及|不负责|无须|无需|没有|希望|期望|想做|意向|非销售|无销售|无业绩要求"
)
_SPLIT_TITLE = re.compile(r"[()【】\[\]|/、,;·—–]|(?<![a-zA-Z])-(?![a-zA-Z])")
_OWN_ACTIVITY = re.compile(
    r"^(?:[\d.、)\s•-]+)?(?:本人|我)?(?:独立|主要|直接)?"
    r"(?:负责|从事|承担|执行|开展|主导|担任|完成)"
)
_NOT_OWN_ACTIVITY = re.compile(
    r"协助|配合|对接|未曾|不负责|未负责|不涉及|没有|计划|希望|"
    r"招聘要求|岗位要求|培训对象"
)
# In "销售成功单监听" the performed task is quality inspection. Distinguish
# an object modified by a role from personal practice of that role.
_INDIRECT_TASK = re.compile(
    r"^(?:部门?|团队|系统|软件|平台|资料|流程|合同|档案|台账|数据|报表|凭证|票据|"
    r"人员招聘|团队招聘|话术|岗位培训|内勤|支持|相关文档|相关资料)|"
    r"^[^和及与]{0,16}(?:监听|质检|抽检|录音审核|话术审核|薪酬核算|报表统计|档案管理|存档)"
)
_ACTUAL_PRACTICE_TAIL = re.compile(
    r"^(?:$|[并及和与、]|等(?:实际|日常)?(?:工作|业务|任务|职责)|"
    r"(?:工作|业务|任务|指标|业绩|目标|额)(?:$|[和及与并、]|的?达成|超额|达到|[0-9]))"
)
_TRADE_ACTION = re.compile(r"(?:销售|采购|生产|维修|研发|制造|安装|配送|检验)$")
_TRADE_OBJECT = re.compile(
    r"^[\u3400-\u9fffA-Za-z0-9]{0,16}?(?:商品|产品|货品|货物|设备|配件|器材|"
    r"原材料|材料|零部件|用品|饰品|食品|饮料|服装|机械|家具|家电|软件产品)(?:等|[和及与]|$)"
)
_MASK = ResumeContactMask([])
_EXPERIENCE_TABLES = {"resume_work_experience", "resume_project_experience"}


@lru_cache(maxsize=4096)
def job_title_terms(title: str | None) -> tuple[str, ...]:
    """Keep the primary role and recognized role alternatives in a title field."""
    clean_title = mask_credential_identifiers(_MASK.text(title or ""))
    terms = []
    for index, part in enumerate(_SPLIT_TITLE.split(resume_lookup_key(clean_title))):
        part = part.strip()
        if not part or _NEGATIVE.search(part):
            continue
        stem = _LEVEL.sub("", part)
        variants = [part, stem]
        while (shorter := _SUFFIX.sub("", stem)) != stem and len(shorter) >= 2:
            variants.append(shorter)
            stem = shorter
        head = _OCCUPATION_HEAD.search(stem)
        # A second role is commonly written as "服装导购（服装销售）" or
        # "服务员、销售". Skip locations and non-occupational qualifiers.
        if index and not (head or _SUFFIX.search(part)):
            continue
        terms.extend(variants)
        if head:
            terms.append(head.group())
    return tuple(
        dict.fromkeys(
            term
            for term in terms
            if len(term) >= 2 and term not in _GENERIC and "*" not in term
        )
    )


_INDUSTRY_NAMES = {"快消品": "快速消费品", "fmcg": "快速消费品"}


def industry_name_key(label):
    name = resume_lookup_key(label or "").removesuffix("行业")
    return (
        ""
        if name in _UNSPECIFIED or employer_nature_label(name)
        else _INDUSTRY_NAMES.get(name, name)
    )


def literal_position_covers(required, actual):
    """A broad literal role can cover a stated specialization in the same field."""
    subject = resume_lookup_key(required or "")
    if not subject:
        return False
    actual = resume_lookup_key(actual or "")
    if subject == actual:
        return True
    for part in _SPLIT_TITLE.split(actual):
        part = part.strip()
        if not part or _NEGATIVE.search(part):
            continue
        if subject == part or subject == part.removesuffix("岗位").removesuffix("岗"):
            return True
        # A director's assistant is not the director. Keep seniority and named
        # positions intact when deciding a mandatory condition. Broad occupational
        # names can still be proved by a directly stated specialization.
        if "助理" in part or part.endswith(("实习生", "见习生", "学徒", "培训生")):
            continue
        if subject == _LEVEL.sub("", part):
            return True
        if (
            len(subject) > 2
            and part.endswith(subject)
            and not part.removesuffix(subject).endswith(("副", "代理", "实习", "见习"))
        ):
            return True
        if not _SUFFIX.search(subject) and subject in job_title_terms(part):
            return True
    return False


def _clean(value, limit=192):
    return mask_credential_identifiers(_MASK.text(value))[:limit]


def experience_proof(episode, quote):
    return ProfileEvidence(
        **episode.source.model_dump(exclude={"snippet"}), snippet=_clean(quote, 500)
    )


def _source_key(evidence):
    return (
        evidence.resume_id,
        evidence.revision,
        evidence.source_type,
        evidence.record_id,
    )


def _match(relation, target, matched, episode, quote, *, work_basis=None):
    dimension = {
        "same_position": "position",
        "role_family": "position",
        "industry": "industry",
        "related_industry": "industry",
        "experience": "work_content",
    }[relation]
    context = (
        (episode.project or episode.role)
        if episode.kind == "project"
        else episode.position
    )
    return OccupationalMatch(
        dimension=dimension,
        relation=relation,
        work_basis=work_basis or ("job_duty" if dimension == "work_content" else None),
        target=_clean(target),
        matched=_clean(matched),
        evidence=experience_proof(episode, quote),
        experience_label=_clean(context) if context else None,
    )


@lru_cache(maxsize=4096)
def related_title_terms(title):
    """Include occupational variants only for similarity, not literal gates."""
    terms = list(job_title_terms(title))
    for term in tuple(terms):
        base = re.sub(r"(?:员|督导)$", "", term)
        if base != term and (head := _OCCUPATION_HEAD.search(base)):
            terms.extend((base, head.group()))
    if terms:
        terms.extend(family_terms(title))
    return tuple(dict.fromkeys(terms))


def _position_hits(target, episode, family, equivalents):
    code, title = target.get("concept_code"), target["label"]
    terms = related_title_terms(title)
    for label, actual_code in (
        (episode.position, episode.position_code),
        (episode.role, None),
        (episode.function_name, episode.function_code),
    ):
        if not label:
            continue
        candidate = related_title_terms(label)
        if not candidate:
            continue
        if (
            (actual_code and (actual_code == code or actual_code in equivalents))
            or (
                terms
                and candidate[0].removesuffix("岗位").removesuffix("岗")
                == terms[0].removesuffix("岗位").removesuffix("岗")
            )
            or (developer_key(title) and developer_key(title) == developer_key(label))
        ):
            yield _match("same_position", title, label, episode, label)
        elif (
            set(terms).intersection(candidate)
            or (
                terms
                and (candidate[0].endswith(terms[0]) or terms[0].endswith(candidate[0]))
            )
            or (actual_code and actual_code in family)
        ):
            yield _match("role_family", title, label, episode, label)
    # A vetted practice can establish a related function even if the résumé used
    # an unfamiliar title. Do not promote an inferred function to an exact job.
    for item in (*episode.position_candidates, *episode.function_candidates):
        if (
            item.relationship not in {"owned_role", "stated_role"}
            or not item.concept_code
        ):
            continue
        if not (
            item.concept_code == code
            or item.concept_code in equivalents
            or item.concept_code in family
            or set(terms).intersection(job_title_terms(item.name))
        ):
            continue
        proof = next(
            (
                ref
                for ref in item.evidence
                if ref.basis in {"archive_semantic", "talent_semantic"}
                and ref.relationship in {"owned_role", "stated_role"}
                and ref.snippet
            ),
            None,
        )
        if proof:
            yield _match("role_family", title, item.name, episode, proof.snippet)


def _industry_labels(value):
    """A multi-select source such as ‘批发/零售’ attests to each explicitly listed sector."""
    if not value or _NEGATIVE.search(value):
        return frozenset()
    names = re.split(r"[/／、，,|；;]", re.split(r"[（(]", value)[0])
    normalized = {industry_name_key(name.strip()) for name in names} - {""}
    return frozenset(normalized) | {
        name[:-1] for name in normalized if len(name) >= 3 and name.endswith("业")
    }


def _industry_hits(target, episode, neighbors, names, labels):
    code, label = target.get("concept_code"), target["label"]
    for claim in episode.industries:
        if claim.relationship not in {
            "work_industry",
            "employer_industry",
            "direct_business",
        }:
            continue
        actual_code = getattr(claim, "concept_code", None)
        if (code and actual_code == code) or (
            names & (labels(claim.name) | labels(claim.raw_name))
        ):
            relation = "industry"
        elif actual_code and actual_code in neighbors:
            relation = "related_industry"
        else:
            continue
        yield _match(
            relation,
            label,
            claim.name,
            episode,
            getattr(claim, "evidence", None) or claim.name,
        )


# A PDF line ending after a conjunction preserves the same grammatical actor
# and object. Keep the actual newline in the citation, never join list items.
_SENTENCE = re.compile(r"[。！？；;]|(?<![和及与、])\n|\n(?=\s*[•●◆\d])")
_UNOWNED = re.compile(
    r"没有|并非|非本人|未(?:曾|能|做过|从事|负责|参与)|不(?:做|负责|涉及|熟悉|会|参与)|"
    r"意向|希望|计划从事|计划学习|学习如何|熟悉|掌握|擅长|曾接受.+培训|课程内容|培训对象|培训.+(?:话术|流程)|招聘要求|岗位要求|"
    r"协助|辅助|配合|观摩|(?:(?:由|交由|帮助|协助)?(?:团队|小组|同事|部门|他人|客户|公司|项目组))"
    r"(?:主要|共同|具体)?(?:负责|开展|执行|完成|开发|维护|解决|处理)|团队工作包括|公司主营"
)
# "客户开发" in a duty list means acquiring customers. Keep the actor guard
# for "由客户开发", "客户开发了…" and other sentences with a different subject.
_CUSTOMER_OBJECT = re.compile(
    r"^(?:[\d.、)）\s•-]+)?(?:本人|我)?(?:主要|独立)?(?:负责|开展|承担)?"
    r"(?:新老|新|老|大|潜在|渠道|目标|重点)?客户(?:开发|维护)"
    r"(?:[及和与、](?:新老|新|老|大|潜在|渠道|目标|重点)?(?:客户)?(?:开发|维护))?(?:工作)?$"
)
# Project background describes what the product can do. Only a participant's
# work can prove a similar task; names of systems, courses and work queues cannot.
_CONTEXT = re.compile(
    r"(?:系统|平台|软件|课程|教材|手册|工具|模块)(?:用于|用以|提供|实现|支持|可|功能|旨在)|"
    r"(?:功能|培训内容|学习内容|项目背景|系统介绍|服务对象|招聘岗位)[：:]|"
    r"(?:系统|平台|软件|课程|培训|培训材料|话术模板|话术|手册|模块)(?:的(?:开发|设计|维护|介绍|优化|建设|培训|功能|业务接口)|(?:开发|设计|维护|测试)?[。；;，,、\s]*$)|"
    r"(?:岗位|专员|工程师)(?:的)?(?:人员)?(?:招聘|简历筛选|面试|培训)|招聘.+(?:岗位|专员|工程师)"
)
_ARTIFACT_WORK = re.compile(
    r"(?:系统|平台|软件|模块|课程|手册|工具).{0,4}(?:开发|维护|测试|设计|实施|配置|编写|搭建)$"
)
_PROJECT_ACTION = re.compile(
    r"本人|亲自|独立|负责|主导|承担|开展|执行|完成|设计并|编写|实施|我(?:在|的|负责)|项目职责|个人职责"
)


def _own_clauses(episode):
    for field in ("responsibilities", "activity", "achievements"):
        for sentence in _SENTENCE.split(getattr(episode, field) or ""):
            if not sentence.strip():
                continue
            if (
                episode.kind == "project"
                and field == "activity"
                and not _PROJECT_ACTION.search(sentence)
            ):
                continue
            # Keep the quote verbatim but split coordinated Chinese clauses before
            # extraction so unrelated actions do not become a new verb/object pair.
            other_actor = False
            for fragment in re.split(r"[，,]", sentence):
                clause = fragment.strip()
                if not clause:
                    continue
                if _UNOWNED.search(clause) and not _CUSTOMER_OBJECT.fullmatch(clause):
                    other_actor = True
                    continue
                if re.match(r"^(?:而|但)?(?:本人|我|独立|亲自)", clause):
                    other_actor = False
                if not other_actor:
                    yield clause


_NON_PRACTICE = re.compile(
    r"计划(?:开展|开发|拓展|开拓|维护|执行|达成|完成)|拟开展|接受.{0,20}培训|"
    r"招聘.{0,16}(?:专员|经理|人员)|(?:岗位|任职|招聘)要求|需要|具备.{0,30}能力|"
    r"未(?:达成|完成|开展|执行|开发|维护)|"
    r"不(?:做|承担|执行|开发|维护)|(?:团队|公司|部门|同事)(?:已|超额)?(?:完成|达成)|"
    r"达成率|目标分解|报表统计|情况分析|话术审核|模拟(?:拜访|销售|完成)|"
    r"(?:帮助|督促|指导|培训).{0,12}(?:拜访|销售|完成|达成)|"
    r"(?:销售目标|销售任务|销售业绩|客户拜访)(?:完成|达成)?(?:情况|数据|分析|统计|报表|记录|培训)"
)


@lru_cache(maxsize=8192)
def _personal_activities(clause):
    if _NON_PRACTICE.search(clause):
        return ()
    activities = ranking_activities(clause)
    if _CONTEXT.search(clause):
        return tuple(label for label in activities if _ARTIFACT_WORK.search(label))
    return (*activities, *specific_activities(clause))


def practice_aliases(clause):
    if _NON_PRACTICE.search(clause) or _CONTEXT.search(clause):
        return (), ()
    return activity_aliases(clause)


def practice_projection(portrait):
    """Compile activities once per edition, preserving the original clause locator.

    The clause number is local to a source record/revision. No extra copy of
    résumé text or contact data is needed. Empty clauses have no posting.
    """
    rows = []
    for episode in portrait.occupational_facts.experiences:
        if episode.historical or episode.source.source_type not in _EXPERIENCE_TABLES:
            continue
        source = episode.source
        for ordinal, clause in enumerate(_own_clauses(episode)):
            activities = _personal_activities(clause)
            roles, aliases = practice_aliases(clause)
            has_task = bool(practice_task(clause))
            if activities or roles or aliases or has_task:
                rows.append(
                    {
                        "resume_id": source.resume_id,
                        "revision": source.revision,
                        "source_type": source.source_type,
                        "record_id": source.record_id,
                        "clause": ordinal,
                        "has_task": has_task,
                        "activities": list(activities),
                        "roles": list(roles),
                        "aliases": list(aliases),
                    }
                )
    return rows


def _projection_by_source(practices):
    # A prior edition omitted clauses containing only a literal task. An
    # empty list also has no edition marker. In either case inspect originals.
    if not practices:
        return None
    grouped = defaultdict(dict)
    for item in practices:
        if "has_task" not in item:
            return None
        key = (
            item["resume_id"],
            item["revision"],
            item["source_type"],
            item["record_id"],
        )
        # An imported record can occur twice. Never let one projection mask
        # another source clause with the same ordinal; verify both in full.
        if item["clause"] in grouped[key]:
            return None
        grouped[key][item["clause"]] = item
    return grouped


# Some imports prepend a run of unseparated skill tags to a second copy
# of the actual duty text. Keep the header searchable, but require evidence
# in the body (or another source). Do not renumber projected clause locators.
_TAG_RUN = re.compile(
    r"(?!.*(?:本人|负责|承担|执行|完成|以及|并且|和|与|及))"
    r"(?:[一-龥]{2,4}(?:考核|控制|处理|管理|维护|核算|运营|销售|接待|培训|服务|跟进)){3,6}"
)


def evidence_clauses(episode):
    raw = getattr(episode, "responsibilities", None) or ""
    body = getattr(episode, "activity", None) or ""
    header = None
    if episode.kind == "work" and body and "\n" in raw:
        first, _, rest = raw.partition("\n")
        if rest.strip() == body.strip() and _TAG_RUN.fullmatch(first.strip()):
            header = first.strip()
    for ordinal, clause in enumerate(_own_clauses(episode)):
        if ordinal or clause != header:
            yield ordinal, clause


class EpisodeClauses:
    """Bound to one immutable facts packet. Equal record IDs may have distinct text."""

    def __init__(self, episodes):
        # Keep a strong reference alongside each identity. A duplicate source
        # key, or an episode from a different packet, must use its own text.
        self.rows = {id(e): (e, tuple(evidence_clauses(e))) for e in episodes}
        self.task = lru_cache(maxsize=256)(practice_task)
        self.aliases = lru_cache(maxsize=256)(practice_aliases)

    def read(self, episode):
        if (row := self.rows.get(id(episode))) and row[0] is episode:
            return row[1]
        return tuple(evidence_clauses(episode))


def duty_practice(topics, experiences, projection=None, *, clauses=None):
    """Match one actual action to one inferred topic, with its own source."""
    for episode in experiences:
        if episode.historical or episode.source.source_type not in _EXPERIENCE_TABLES:
            continue
        # Reuse clause locators across conditions. A posting only saves a
        # negative scan, the original text still has to prove a positive.
        if projection is not None:
            rows = projection.get(_source_key(episode.source), {})
            possible = {
                n
                for n, row in rows.items()
                if any(t in row["activities"] or t in row["aliases"] for t in topics)
            }
            if not possible:
                continue
        originals = clauses.read(episode) if clauses else evidence_clauses(episode)
        aliases = clauses.aliases if clauses else practice_aliases
        for ordinal, clause in originals:
            if projection is not None and ordinal not in possible:
                continue
            actual = (*_personal_activities(clause), *aliases(clause)[1])
            for topic in topics:
                if topic in actual:
                    return topic, experience_proof(episode, clause)
    return None


_PRACTICE_PREFIX = r"[\u4e00-\u9fff]{0,8}(?:产品|渠道|区域|门店|业务|的)"


def practice_task(clause):
    """The same normalized task must feed both recall and exact verification."""
    action = _OWN_ACTIVITY.match(clause)
    if (
        action
        and not _NOT_OWN_ACTIVITY.search(clause)
        and not _NON_PRACTICE.search(clause)
    ):
        return resume_lookup_key(clause[action.end() :])
    return ""


@lru_cache(maxsize=512)
def _role_pattern(term):
    boundary = r"(?![a-z0-9])" if term[-1].isascii() else ""
    return re.compile(rf"(?:{_PRACTICE_PREFIX})?{re.escape(term)}{boundary}")


def _stated_activity(clauses, terms, projection=None, *, index=None):
    aliases = index.aliases if index else practice_aliases
    task_of = index.task if index else practice_task
    for ordinal, clause in clauses:
        # Independently verify the action and object from that specific
        # episode. A search score or the title of a project is not evidence.
        if projection is None or projection.get(ordinal, {}).get("roles"):
            roles, _ = aliases(clause)
            if any(term in roles for term in terms):
                return clause
        task = task_of(clause)
        if not task:
            continue
        for term in terms:
            match = _role_pattern(term).match(task)
            if not match:
                continue
            tail = task[match.end() :]
            if _INDIRECT_TASK.search(tail.strip()) or _CONTEXT.search(clause):
                continue
            if (
                _ACTUAL_PRACTICE_TAIL.match(tail)
                or tail.startswith(" ")
                and _personal_activities(tail.strip())
                or _TRADE_ACTION.search(term)
                and _TRADE_OBJECT.match(tail)
            ):
                return clause
    return None


def related_role_practice(subject, experiences, *, clauses=None):
    """An explicitly related-role preference can be proved by direct practice."""
    if subject:
        for episode in experiences:
            if (
                episode.kind != "work"
                or episode.source.source_type != "resume_work_experience"
            ):
                continue
            originals = clauses.read(episode) if clauses else evidence_clauses(episode)
            if clause := _stated_activity(originals, (subject,), index=clauses):
                return experience_proof(episode, clause)
    return None


def _work_hits(plan, episode, projection=None, *, index=None):
    targets = plan.duties
    if projection is not None:
        # A negative result is safe only after checking every possible path,
        # including a verb + literal job name absent from the action catalog.
        duties, roles = plan.duty_labels, plan.role_terms
        if not any(
            duties.intersection(row["activities"])
            or duties.intersection(row["aliases"])
            or roles.intersection(row["roles"])
            or (roles and row["has_task"])
            for row in projection.values()
        ):
            return
    clauses = index.read(episode) if index else tuple(evidence_clauses(episode))
    aliases = index.aliases if index else practice_aliases
    specific = False
    for ordinal, clause in clauses if targets else ():
        if projection is not None:
            entry = projection.get(ordinal)
            if not entry or not any(
                target["label"] in entry["activities"]
                or target["label"] in entry["aliases"]
                for target in targets
            ):
                continue
        # Projected labels only skip comparisons. The cited clause must still
        # independently support the activity even if a stale posting matched.
        practiced = set(_personal_activities(clause))
        practiced.update(aliases(clause)[1])
        for target in targets:
            key = target["label"]
            if key in practiced:
                specific = True
                yield _match("experience", key, clause, episode, clause)
    # "负责产品销售" proves selling even for an older job without separate duties.
    # Use it only if this episode has no more specific supported duty.
    if specific:
        return
    for target, terms in plan.practice_queries:
        if clause := _stated_activity(clauses, terms, projection, index=index):
            yield _match(
                "experience",
                target["label"],
                "本人从事" + (terms[-1] if terms else target["label"]),
                episode,
                clause,
                work_basis="role_practice",
            )
            return


# Sector names from broad employer classifications can corroborate an
# occupation, but by themselves do not show what the person did.
_BROAD_SECTORS = frozenset(
    {
        "互联网",
        "移动互联网",
        "互联网服务",
        "互联网平台",
        "计算机软件",
        "计算机服务",
        "软件和信息技术服务业",
        "信息技术服务",
        "企业服务",
        "电子商务",
    }
)


def _standalone_industry(match):
    label = resume_lookup_key(match.target).removesuffix("行业")
    return match.relation == "industry" and label not in _BROAD_SECTORS


def _select_matches(matches, focus, *, has_occupation=False):
    if not matches:
        return {}
    scopes = defaultdict(list)
    for item in matches:
        scopes[_source_key(item.evidence)].append(item)
    if has_occupation:
        # An unrelated episode must not strengthen the ranking or act as
        # occupational proof. Preserve narrow exact sectors and explicit
        # industry-only searches, and assess each experience independently.
        scopes = {
            key: items
            for key, items in scopes.items()
            if any(m.dimension != "industry" or _standalone_industry(m) for m in items)
        }
    grades = {key: scope_grade(focus, items) for key, items in scopes.items()}
    scopes = {key: items for key, items in scopes.items() if grades[key]}
    if not scopes:
        return {}

    def scope_quality(items):
        return (
            len({m.dimension for m in items}),
            any(m.relation == "same_position" for m in items),
            len({m.target for m in items if m.dimension == "work_content"}),
            any(m.relation == "industry" for m in items),
        )

    anchor = max(scopes, key=lambda key: (grades[key], scope_quality(scopes[key])))

    def quality(item):
        return (
            _source_key(item.evidence) == anchor,
            focus.core(item),
            item.relation in {"same_position", "industry"},
        )

    grouped = defaultdict(list)
    eligible = (item for items in scopes.values() for item in items)
    for item in sorted(eligible, key=quality, reverse=True):
        grouped[item.dimension].append(item)
    selected = {}
    for dimension in ("position", "industry", "work_content"):
        if dimension not in grouped:
            continue
        primary, *others = grouped[dimension]
        if dimension == "work_content":
            distinct = {primary.target}
            for other in others:
                if other.target not in distinct:
                    distinct.add(other.target)
                    primary.additional_matches.append(
                        OccupationalMatchEvidence(
                            target=other.target,
                            matched=other.matched,
                            evidence=other.evidence,
                            experience_label=other.experience_label,
                        )
                    )
        # The grade describes the candidate's strongest one-record proof.
        # Other cited episodes can explain a dimension but never lift it.
        primary.relevance_grade = GRADE_LABELS[grades[anchor]]
        selected[primary.relation] = primary
    return selected


def _performed_method(requirement, episode, proof, index=None):
    # Methods can describe work itself ("处理客户投诉"). A shared tool or a
    # technology listed in a project stack says nothing about performed duties.
    named = resume_lookup_key(requirement)
    actions = set(work_activity_terms(requirement))
    for _, clause in index.read(episode) if index else evidence_clauses(episode):
        if (
            _CONTEXT.search(clause)
            or _NON_PRACTICE.search(clause)
            or not (clause in proof.snippet or proof.snippet in clause)
        ):
            continue
        if actions.intersection(work_activity_terms(clause)) or any(
            resume_lookup_key(label) in named
            for label, _ in responsibility_practices(clause)
        ):
            return clause
    return None


_VERIFIED_DIMENSIONS = {
    "ROLE.POSITION": ("role_family", "positions"),
    "ROLE.FUNCTION": ("role_family", "positions"),
    "INDUSTRY.EMPLOYER": ("industry", "industries"),
    "INDUSTRY.BUSINESS": ("industry", "industries"),
    "SKILL.METHOD": ("experience", "work_content"),
}


def requirement_signal(facet_code, declared, target):
    """Scope the extra match path identically in the query and in verification."""
    if facet_code not in _VERIFIED_DIMENSIONS:
        return None
    relation, dimension = _VERIFIED_DIMENSIONS[facet_code]
    if target is None:
        return relation, declared
    labels = {resume_lookup_key(declared)}
    if dimension == "work_content":
        labels.update(
            resume_lookup_key(action) for action in work_activity_terms(declared)
        )
    for item in target.get(dimension, ()):
        if resume_lookup_key(item["label"]) in labels:
            return relation, item["label"]
    return None


def _verified_requirement_matches(results, episodes, target, index=None):
    # A recruiter may add a narrower occupation or sector after publishing the
    # job. Require a supported comparison against one of the current episodes.
    for result in results:
        if result.state != "supported" or result.use in {"opportunity", "review"}:
            continue
        if not result.required and result.use_rank is False:
            continue
        for term in result.terms or [result]:
            if term.state != "supported":
                continue
            # Title similarity and direct practice are already assessed by
            # _position_hits and _work_hits. Never turn a duty into a held title.
            if term.facet_code == "ROLE.POSITION" and term.match_grade == "RELATED":
                continue
            signal = requirement_signal(term.facet_code, term.requirement, target)
            if signal is None:
                continue
            relation, declared = signal
            for proof in term.evidence:
                episode = episodes.get(_source_key(proof))
                if episode is None:
                    continue
                if relation == "experience":
                    if clause := _performed_method(
                        term.requirement, episode, proof, index
                    ):
                        yield _match("experience", declared, clause, episode, clause)
                        break
                else:
                    yield _match(
                        relation,
                        declared,
                        term.observation,
                        episode,
                        proof.snippet,
                    )
                    break


def occupation_target(header):
    target = header.get("occupational_target")
    if target is None:
        # Older callers may still supply only the published archive header.
        target = {"positions": [], "industries": [], "work_content": []}
        if header.get("title"):
            target["positions"].append(
                {
                    "label": header["title"],
                    "concept_code": header.get("title_concept_code"),
                }
            )
        if sector := header.get("industry_name") or header.get("industry_concept_code"):
            target["industries"].append(
                {"label": sector, "concept_code": header.get("industry_concept_code")}
            )
    return target


def position_neighbors(header, position):
    code = position.get("concept_code")
    if code != header.get("title_concept_code"):
        return (), ()
    return (
        header.get("position_family_codes", ()) if code else (),
        header.get("position_equivalent_codes", ()),
    )


class OccupationPlan:
    """Resolve the same job's focus, duties and KB neighbors once per edition."""

    def __init__(self, header):
        target = occupation_target(header)
        self.focus = occupational_focus(target)
        self.duties = duty_targets(target, self.focus)
        self.positions = target.get("positions", ())
        self.duty_labels = frozenset(item["label"] for item in self.duties)
        self.practice_queries = tuple(
            (item, job_title_terms(item["label"])) for item in self.positions
        )
        self.role_terms = frozenset(
            term for _, terms in self.practice_queries for term in terms
        )
        self.position_queries = tuple(
            (item, *position_neighbors(header, item)) for item in self.positions
        )
        neighbors = header.get("industry_neighbors") or {}
        self.industry_queries = tuple(
            (
                item,
                neighbors.get(item.get("concept_code"), ()),
                _industry_labels(item["label"]),
            )
            for item in target.get("industries", ())
        )


_COUNTER_SALES = re.compile(
    r"门店|店铺|店员|店长|营业厅|营业员|导购|柜台|专柜|零售店|商超|商场|超市|"
    r"卖场|到店|实体店|线下零售|化妆品|美妆|香化"
)
_STORE_SALES = re.compile(
    _COUNTER_SALES.pattern + r"|餐饮|餐厅|饭店|快消|经销商|(?<!店)铺货|酒类|酒水|白酒|"
    r"红酒|啤酒|葡萄酒|酒业|酒吧|酒馆"
)
_COMMUNICATIONS_SERVICE = re.compile(
    r"客服|话务员|呼叫中心|客户服务|通信业务|运营商|电信|移动营业厅|联通|宽带|流量套餐"
)
_TRANSFERABLE_SALES = frozenset(
    {
        "客户开发",
        "客户关系维护",
        "客户意见收集",
        "活动执行",
        "促销活动执行",
        "客户拜访",
        "竞品监测",
        "市场信息与竞品监控",
    }
)


def _context_supported(plan, match, episodes, index):
    """A broad alternate title or shared sales task needs context in its own episode."""
    primary = plan.positions[0]["label"] if plan.positions else ""
    if (
        "导购" in primary
        and match.relation == "role_family"
        and match.target != primary
        and "销售" in match.target
    ):
        pattern = _COUNTER_SALES
    elif match.dimension != "work_content" or match.target not in _TRANSFERABLE_SALES:
        return True
    elif "通信业务办理" in plan.focus.actions:
        pattern = _COMMUNICATIONS_SERVICE
    elif "店长" in primary and "网店" not in primary:
        pattern = _STORE_SALES
    else:
        return True
    episode = episodes.get(_source_key(match.evidence))
    if episode is None:
        return False
    for role in (episode.position, episode.role, episode.function_name):
        if role and not _NEGATIVE.search(role) and pattern.search(role):
            return True
    clauses = index.read(episode) if index is not None else evidence_clauses(episode)
    return any(pattern.search(text) for _, text in clauses)


_FOOD_STORE = re.compile(
    r"(?:餐饮|餐厅|酒吧|酒馆|茶饮|咖啡|饭店|餐馆).{0,8}(?:店长|门店经理|餐厅经理)"
)
_FOOD_OPERATIONS = re.compile(
    r"(?:餐厅|餐饮门店|酒馆|酒吧|茶饮店|咖啡店)(?:的)?(?:日常|整体|正常|全面|现场)?(?:运营|营运|经营|排班|成本控制)"
)
_NOT_MANAGEMENT = re.compile(
    r"学习|了解|培训|招聘|监管平台|软件|协助|配合|指导|计划|未参与|其他门店"
)


def _management_duties(matches, episodes, clauses):
    """Enrich an existing store-role match, never admit a new pair by this path."""
    for item in matches:
        if item.dimension != "position" or not _FOOD_STORE.search(item.target):
            continue
        episode = episodes[_source_key(item.evidence)]
        if episode.kind != "work" or not re.search(
            r"(?:店长|餐厅经理|门店经理)$", episode.position or ""
        ):
            continue
        rows = clauses.read(episode) if clauses else evidence_clauses(episode)
        for _, text in rows:
            if (
                _FOOD_OPERATIONS.search(text)
                and not _NON_PRACTICE.search(text)
                and not _NOT_MANAGEMENT.search(text)
                and not _NEGATIVE.search(text)
                and not _CONTEXT.search(text)
            ):
                yield _match("experience", "餐饮门店运营", text, episode, text)
                break


def occupation_relevance(
    header,
    portrait,
    results,
    *,
    practices=None,
    plan=None,
    practice_index=None,
    industry_labels=_industry_labels,
    clause_index=None,
    semantic=(),
    local_model=None,
):
    """Return independent, cited comparisons against the job's occupational targets."""
    plan = plan or OccupationPlan(header)
    occupation = getattr(portrait, "occupational_facts", None)
    projection = (
        _projection_by_source(practices) if practices is not None else practice_index
    )
    matches = []
    episodes = {}
    for episode in occupation.experiences if occupation else ():
        if episode.historical or episode.source.source_type not in _EXPERIENCE_TABLES:
            continue
        episodes[_source_key(episode.source)] = episode
        for position, family, equivalents in plan.position_queries:
            matches.extend(_position_hits(position, episode, family, equivalents))
        for industry, family, names in plan.industry_queries:
            matches.extend(
                _industry_hits(industry, episode, family, names, industry_labels)
            )
        evidence = (
            projection.get(_source_key(episode.source), {})
            if projection is not None
            else None
        )
        matches.extend(_work_hits(plan, episode, evidence, index=clause_index))
    matches.extend(
        _verified_requirement_matches(
            results, episodes, header.get("occupational_target"), clause_index
        )
    )
    matches = [
        m for m in matches if _context_supported(plan, m, episodes, clause_index)
    ]
    specific_duties = plan.duty_labels
    if any(
        m.dimension == "work_content" and m.target in specific_duties for m in matches
    ):
        matches = [
            m
            for m in matches
            if m.dimension != "work_content" or m.target in specific_duties
        ]
    if matches:
        matches = [*matches, *_management_duties(matches, episodes, clause_index)]
    verified = _select_matches(
        matches, plan.focus, has_occupation=bool(plan.positions or plan.duties)
    )
    if verified or not semantic:
        return verified
    from app.services.recommendation.es_timing import phase
    from app.services.recommendation.semantic_match import verify_episode

    with phase("semantic_verify"):
        match = verify_episode(
            header.get("title"),
            episodes.values(),
            semantic,
            clause_index,
            model=local_model,
        )
    if match is None:
        return {}
    return _select_matches([match], plan.focus)


def occupational_rank(hits):
    grade = int(bool(hits))
    same_role = 2 if "same_position" in hits else int("role_family" in hits)
    scopes = defaultdict(set)
    work_count = 0
    for item in hits.values():
        if isinstance(item, str):
            continue  # Older persisted matches retained just the reason string.
        if isinstance(item, OccupationalMatch):
            grade = max(grade, GRADE_VALUES.get(item.relevance_grade, 0))
            if item.dimension == "work_content" and item.work_basis != "role_practice":
                work_count = len(item.additional_matches) + 1
            for proof in (item, *item.additional_matches):
                scopes[_source_key(proof.evidence)].add(item.dimension)
            continue
        data = item
        grade = max(grade, GRADE_VALUES.get(data.get("relevanceGrade"), 0))
        dimension = data["dimension"]
        proofs = (data, *data.get("additionalMatches", ()))
        if dimension == "work_content" and data.get("workBasis") != "role_practice":
            work_count = len(proofs)
        for proof in proofs:
            ref = proof["evidence"]
            key = ref["resumeId"], ref["revision"], ref["sourceType"], ref["recordId"]
            scopes[key].add(dimension)
    return (
        grade,
        len(hits),
        max(map(len, scopes.values()), default=0),
        same_role,
        work_count,
        int("industry" in hits),
    )
