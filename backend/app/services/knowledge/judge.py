"""Decide a spelling once. Apply only the senses with a checked target and scope."""

import re
from collections import defaultdict
from collections.abc import Callable
from dataclasses import asdict, dataclass, field, replace
from itertools import count

from app.common.util.resume_text_util import resume_lookup_key as key
from app.common.util.term_text import is_filler, term_text
from app.services.knowledge.mentions import TRUSTED_SKILLS
from app.services.knowledge.model_review import (
    Verdict,
    adjudicate,
    public_word,
    safe_word,
)
from app.services.knowledge.occupational_terms import (
    adds_scope,
    compatible_skill_name,
    neutral_service_role,
    publishable_role,
    publishable_skill,
    repeated_sector,
    role_label,
    same_skill_spelling,
    term_parts,
)
from app.services.knowledge.review_context import (
    boundary,
    review_hints,
    sense_scope,
    source_field,
)
from app.services.knowledge.term_groups import Evidence, Term
from app.services.knowledge.vocabulary import GENERIC, structural_noise

AMBIGUOUS = GENERIC | {"id", "ai", "ps", "pr", "pm", "cad", "ae", "c", "r", "go"}
ENTITIES = {"company", "school", "certificate", "region"}
TECH_FAMILIES = (
    {"c", "c++", "c#"},
    {"java", "javascript"},
    {"sql", "mysql", "sql server", "postgresql"},
    {"office", "excel", "word", "powerpoint"},
    {"cad", "autocad"},
    {"spring", "spring boot", "spring cloud"},
)


@dataclass(frozen=True)
class Application:
    rows: tuple[Evidence, ...]
    verdict: Verdict
    method: str
    options: tuple = ()


@dataclass(frozen=True)
class Decision:
    term: Term
    results: tuple[Application, ...]
    position_label: str | None = None
    industry_codes: tuple[str, ...] = ()


def _role_sources(term, index):
    """One cleaned spelling. Only current, directly declared industries support publication."""
    if term.catalog != "position" or any(r.relation == "hard" for r in term.rows):
        return term, ()
    names = {
        role_label(
            term.label,
            intent=r.path.startswith("intents."),
            cities=getattr(index, "cities", ()),
            workplace=r.workplace,
        )
        for r in term.rows
    }
    if len(names) != 1:
        return term, ()
    name = names.pop()
    codes = []
    lookup = getattr(index, "industry_names", {})
    for row in term.rows:
        if not row.sector or row.path.startswith("intents."):
            continue
        code, raw = row.sector
        if code in getattr(index, "industry_codes", ()):
            codes.append(code)
            continue
        for label in term_parts(raw, known=lookup):
            matches = lookup.get(key(label), ())
            if len(matches) == 1:
                codes.extend(matches)
    if name and name != term.label and term.word not in index.exact:
        term = replace(term, label=name)
    return term, tuple(dict.fromkeys(codes))


def senses(term, roles=None):
    groups = defaultdict(list)
    for r in term.rows:
        groups[sense_scope(term, r), (roles or {}).get(r.id)].append(r)
    return list(groups.values())


def _source_roles(term, index, read_role):
    if term.catalog != "position" or not read_role:
        return {}
    targets = {}
    for row in term.rows:
        if (
            row.source == "resume"
            and row.path.startswith("work.")
            and boundary(term, row) == "ordinary"
        ):
            role = read_role(row.owner, term.label.strip())
            refs = index.exact.get(role, ())
            if role and len(refs) == 1:
                targets[row.id] = next(iter(refs))
    return targets


def _choice(term, index, option, ref):
    label, kind, target = option["label"], option["qualifier"], option["reference"]
    if not safe_word(label) or (kind and not safe_word(kind)):
        return None
    if term.catalog in ("company", "school") and not public_word(term.catalog, label):
        return None
    match = (
        "name"
        if key(label) == term.word
        else ("alias" if target in index.exact.get(term.word, ()) else "similar")
    )
    if match == "similar" and adds_scope(term.catalog, term.word, label):
        return None
    data = {"ref": ref, "label": label, "type": kind, "match": match}
    parent = getattr(index, "parents", {}).get(target)
    if parent and (entry := index.entries.get(parent)) and safe_word(entry.label):
        data["parent"] = entry.label
    return data


def uncertain(i, reason):
    return Verdict(group=i, action="UNCERTAIN", reason=reason)


def _region_reference(label, index):
    """Require one complete administrative path. Distance is never part of the city."""
    clean = re.sub(
        r"[（(](?:住址)?距工作地[约<>≤≥\d.\s]*(?:km|公里|米)[）)]$",
        "",
        label,
        flags=re.IGNORECASE,
    )
    parts = [key(x) for x in re.split(r"[\s/-]+", clean.strip(" []【】")) if x]
    if not 1 <= len(parts) <= 4:
        return None
    hits = set(index.exact.get(parts[0], ()))
    for name in parts[1:]:
        hits = {
            ref for ref in index.exact.get(name, ()) if index.parents.get(ref) in hits
        }
    return next(iter(hits)) if len(hits) == 1 else None


def _certificate_reference(index, word, qualifiers):
    """Prove a spelling from approved names only. Never fill an issuer on the source."""
    issuers = {key(q) for q in qualifiers}

    def unique(name):
        matches = index.exact.get(key(name), ())
        if issuers:
            matches = [
                ref
                for ref in matches
                if key(index.entries[ref].qualifier or "") in issuers
            ]
        if len(matches) == 1:
            ref = next(iter(matches))
            if (index.entries[ref].qualifier or "").strip():
                return ref
        return None

    # A registered full spelling takes precedence over any decomposition.
    if word in index.exact:
        ref = unique(word)
        if ref and (issuers or key(index.entries[ref].label) == word):
            return ref
        return None
    # The class must be stated and registered with the very same permit.
    if name := re.fullmatch(
        r"(?:机动车)?(?:(c[12])\s*(?:机动车)?(?:驾驶证|驾照|驾驶执照)|(?:驾驶证|驾照|驾驶执照)\s*(c[12]))",
        word,
    ):
        permit = name[1] or name[2]
        target = unique(permit + "驾驶证")
        if (
            target
            and target == unique(permit)
            and permit in key(index.entries[target].label)
        ):
            return target
    # Both the name and the abbreviation must independently select the same ID.
    if parts := re.fullmatch(r"([^()]+)\(([^()]+)\)", word):
        left = unique(parts[1])
        return left if left and unique(parts[2]) == left else None
    # “会计初级职称” and “初级会计职称” retain the exact discipline and rank.
    if rank := re.fullmatch(
        r"([\u3400-\u9fff]{2,16}?)(初级|中级|正高级|副高级|高级)(职称(?:证书)?)", word
    ):
        return unique(rank[2] + rank[1] + rank[3])
    return None


def _check(term, rows, v, options, collision):
    i = v.group
    cat = term.catalog
    q = rows[0].qualifiers
    targets = {o["ref"]: o for o in options}
    if v.action == "UNCERTAIN":
        return uncertain(i, v.reason)
    if cat != "skill" and v.kind:
        return uncertain(i, "非技能词条不能指定技能种类")
    if v.action in ("BIND", "ALIAS"):
        if v.target not in targets or v.related:
            return uncertain(i, "缺少有效目标")
        target = targets[v.target]
        if cat == "skill":
            if any(
                {term.word, key(target["label"])} <= family
                and term.word != key(target["label"])
                for family in TECH_FAMILIES
            ):
                return uncertain(i, "产品或技术范围不同")
            if (
                (q and target["type"] not in q) or (v.kind and target["type"] != v.kind)
            ) and not (
                all(r.draft and r.relation == "mention" for r in rows)
                and compatible_skill_name(term.label, target["type"], q)
                and (not v.kind or v.kind == target["type"])
            ):
                return uncertain(i, "目标类型不一致")
        if cat in ENTITIES and collision:
            return uncertain(i, "同名实体存在冲突，缺少可区分的限定")
        if cat == "certificate" and not q:
            return uncertain(i, "缺少颁发机构，原名也未唯一命中已登记的证书名称或别名")
        if v.action == "ALIAS" and (term.word in AMBIGUOUS or collision):
            return v.model_copy(update={"action": "BIND"})
    elif v.target or (v.related and (v.action != "CREATE" or v.related not in targets)):
        return uncertain(i, "目标引用与审核动作不符")
    if v.action == "CREATE":
        if v.related:
            peer = targets[v.related]
            # A similar spelling across different languages, vendors or a product
            # and its underlying technology does not establish semantic proximity.
            if (cat == "skill" and peer["type"] != v.kind) or any(
                {term.word, key(peer["label"])} <= family for family in TECH_FAMILIES
            ):
                v = v.model_copy(
                    update={
                        "related": None,
                        "reason": "独立标准词，未采纳范围不同的关联建议",
                    }
                )
        if cat in ENTITIES or (cat == "position" and not publishable_role(term.label)):
            return uncertain(i, "缺少可写入的标准标识或所属行业")
        if cat == "skill" and not publishable_skill(term.label):
            return uncertain(i, "描述句、证照或泛称不能直接发布为通用技能")
        if collision or term.word in AMBIGUOUS or len(term.label) > 96:
            return uncertain(i, "同名或简称需要消歧")
        if cat == "skill" and (
            not v.kind
            or (
                q
                and v.kind not in q
                and not (
                    all(r.draft and r.relation == "mention" for r in rows)
                    and compatible_skill_name(term.label, v.kind, q)
                )
            )
        ):
            return uncertain(i, "需确认技能类别")
        if cat == "major" and len(q) != 1:
            return uncertain(i, "缺少专业目录层次")
    if v.action == "IGNORE" and any(r.relation == "hard" for r in rows):
        return uncertain(i, "不能忽略硬性条件")
    if any(r.relation == "hard" for r in rows) and v.action not in (
        "BIND",
        "UNCERTAIN",
    ):
        return uncertain(i, "硬条件仅接受同义绑定")
    if any(r.draft for r in rows) and v.action == "BIND" and not v.target:
        return uncertain(i, "无法解析候选词")
    return v


@dataclass
class BatchIds:
    # Ephemeral across one review, independent of DB keys and row order in a reply.
    groups: count = field(default_factory=lambda: count(1))
    options: count = field(default_factory=lambda: count(1))


@dataclass
class Prepared:
    term: Term
    groups: list[dict]
    expand: Callable[[int, list[str]], bool]
    resolve: Callable[[dict[int, Verdict]], Decision]


def prepare(settings, term, index, read_role=None, ids=None):
    """Resolve rules first. Keep all source objects and actual catalog codes local."""
    ids = ids or BatchIds()
    results = {}
    choices_by_group = {}
    groups = {}
    contexts = []
    references = {}
    original = term
    roles = _source_roles(term, index, read_role)
    term, sectors = _role_sources(term, index)
    cleaned = term
    # An archived field keeps its spelling and hash. A shortened search key
    # may only resolve a local reference, never mint a new catalog entry.
    if (
        term.catalog in {"skill", "industry", "position"}
        and all(row.relation != "hard" for row in term.rows)
        and term.word not in index.exact
        and term.word not in index.blocked
        and (name := term_text(term.label))
        and key(name) != term.word
    ):
        term = replace(term, label=name)
    label = term.label.strip()
    for rows in senses(term, roles):
        i = next(ids.groups)
        q = rows[0].qualifiers
        context, signals = review_hints(term, rows[0])
        refs, options, collision = index.retrieve(
            term.catalog, term.word, q, context + signals
        )
        choices_by_group[i] = tuple(options)
        blocked = term.word in index.blocked
        guard = boundary(term, rows[0])

        def take(v, method="rule", *, index=i, evidence=tuple(rows)):
            results[index] = Application(evidence, v, method)

        if guard == "indirect":
            # Never promote this evidence or use it to publish a global synonym.
            take(uncertain(i, "原文有否定或归属冲突"))
            continue
        if term.catalog == "industry" and rows[0].lookup_label and guard == "ordinary":
            scoped = key(rows[0].lookup_label)
            targets = index.exact.get(scoped, ())
            if len(targets) == 1 and scoped not in index.blocked and not blocked:
                take(
                    Verdict(
                        group=i,
                        action="BIND",
                        target=next(iter(targets)),
                        reason="同一求职方向组合中的完整行业名称唯一命中",
                    )
                )
            else:
                take(uncertain(i, "组合中省略的行业名称没有唯一有效标准词"))
            continue
        if is_filler(original.word):
            if guard == "hard":
                take(uncertain(i, "原文只有语气词，需核对硬性条件"))
            else:
                take(
                    Verdict(
                        group=i, action="IGNORE", reason="原文只有语气词或口头填充词"
                    )
                )
            continue
        if (
            structural_noise(original.catalog, original.word)
            or term.catalog == "position"
            and structural_noise(term.catalog, term.word)
        ) and rows[0].id not in roles:
            if guard == "hard":
                take(uncertain(i, "硬性条件只有标题或占位词，缺少具体要求"))
            else:
                take(
                    Verdict(
                        group=i, action="IGNORE", reason="结构标题或无具体内容的占位词"
                    )
                )
            continue
        if (
            term.catalog == "certificate"
            and guard == "ordinary"
            and not collision
            and (target := _certificate_reference(index, term.word, q))
        ):
            take(
                Verdict(
                    group=i,
                    action="BIND",
                    target=target,
                    reason="证书名称及等级与已登记名称或别名一致，唯一命中同一证书",
                )
            )
            continue
        if term.catalog == "certificate" and not q:
            # No model can establish a missing issuer for an ambiguous name.
            take(
                uncertain(i, "证书名称与别名未能唯一确认证书，需补充颁发机构或完整名称")
            )
            continue
        if term.catalog == "region":
            if target := _region_reference(label, index):
                take(
                    Verdict(
                        group=i,
                        action="BIND",
                        target=target,
                        reason="地区名称与上级行政区划唯一对应",
                    )
                )
            else:
                take(uncertain(i, "缺少唯一且完整的行政区划路径"))
            continue
        if term.catalog in {"company", "school"}:
            # A fuzzy neighbour cannot establish a legal identity. In particular,
            # never attach a branch to its head office or invent a registration code.
            identities = index.compact.get(term.word.replace(" ", ""), ())
            if len(identities) == 1 and not blocked:
                take(
                    Verdict(
                        group=i,
                        action="BIND",
                        target=next(iter(identities)),
                        reason="法人或院校全称、已核准别名唯一匹配",
                    )
                )
            else:
                take(
                    uncertain(
                        i,
                        "主体未唯一匹配，需补统一社会信用代码或核准别名"
                        if term.catalog == "company"
                        else "院校、分校或历史校名缺少唯一身份依据",
                    )
                )
            continue
        if (
            term.catalog == "major"
            and guard == "ordinary"
            and q
            and len(refs) > 1
            and all(key(index.entries[r].label) == term.word for r in refs)
        ):
            # A published major and its identically named category can coexist.
            # Never choose between two levels of education or two leaf nodes.
            leaves = set(refs) - index.groups_with_children
            if (
                len(leaves) == 1
                and len({index.entries[r].qualifier for r in refs}) == 1
            ):
                take(
                    Verdict(
                        group=i,
                        action="BIND",
                        target=next(iter(leaves)),
                        reason="同一学历层次的同名目录中仅有一个具体专业",
                    )
                )
                continue
        if (
            term.catalog == "skill"
            and guard == "ordinary"
            and q
            and term.word not in AMBIGUOUS
            and not blocked
            and not refs
            and all(r.source in ("resume", "talent") or r.draft for r in rows)
            and len(matches := index.exact.get(term.word, ())) == 1
        ):
            ref = next(iter(matches))
            entry = index.entries[ref]
            if same_skill_spelling(term.word, entry.label, entry.qualifier, q):
                take(
                    Verdict(
                        group=i,
                        action="BIND",
                        target=ref,
                        reason="唯一启用的标准名或带厂商前缀的已发布工具别名，保留原始分类",
                    ),
                    "literal",
                )
                continue
        if term.catalog == "skill" and term.word in index.exact and not refs:
            # A wrongly typed exact name cannot justify a similar, more
            # specific skill. Preserve the source type for later correction.
            take(uncertain(i, "同名技能的类别不符，不能改绑其他应用场景"))
            continue
        if (
            len(refs) == 1
            and not blocked
            and term.word not in AMBIGUOUS
            and (
                term.catalog not in ENTITIES
                or key(index.entries[refs[0]].label) == term.word
                or bool(q)
            )
        ):
            take(
                Verdict(
                    group=i,
                    action="BIND",
                    target=refs[0],
                    reason="唯一标准名称或已发布别名",
                )
            )
            continue
        if role_target := roles.get(rows[0].id):
            take(
                Verdict(
                    group=i,
                    action="BIND",
                    target=role_target,
                    reason="原始文件的独立职位分类",
                ),
                "source",
            )
            continue
        if (
            term.catalog == "position"
            and guard == "ordinary"
            and not q
            and not blocked
            and not collision
            and not refs
            and term.word not in index.exact
            and all(
                r.source == "resume"
                and r.path.startswith(("work.", "projects."))
                and r.relation != "hard"
                for r in rows
            )
            and (base := neutral_service_role(term.word))
            and base not in index.blocked
            and len(matches := index.exact.get(base, ())) == 1
            and key(index.entries[target := next(iter(matches))].label) == base
        ):
            take(
                Verdict(
                    group=i,
                    action="BIND",
                    target=target,
                    reason="原职名明确的服务岗位唯一命中通用标准名，业态保留在本段原文",
                )
            )
            continue
        # Previously approved canonical skills plus the curated equivalence list
        # supply deterministic evidence even when the spelling is absent in SQL.
        if (
            term.catalog == "skill"
            and guard == "ordinary"
            and not collision
            and term.word not in AMBIGUOUS
        ):
            proposal = getattr(index, "confirmed_drafts", {}).get(term.word)
            if (
                proposal
                and not refs
                and (not q or proposal["kind"] in q)
                and {
                    r.source
                    for r in term.rows
                    if r.draft == proposal["code"]
                    and r.status == "pending"
                    and boundary(term, r) == "ordinary"
                }
                >= {"job", "talent"}
            ):
                take(
                    Verdict(
                        group=i,
                        action="CREATE",
                        kind=proposal["kind"],
                        reason="受控标准名在当前岗位与人才画像均有原文依据",
                    )
                )
                continue
            for name, (kind, aliases) in TRUSTED_SKILLS.items():
                matches = index.exact.get(key(name), ())
                if (
                    len(matches) == 1
                    and (not q or kind.upper() in q)
                    and term.word in {key(alias) for alias in aliases}
                ):
                    ref = next(iter(matches))
                    if index.entries[ref].qualifier == kind.upper():
                        take(
                            Verdict(
                                group=i,
                                action="ALIAS",
                                target=ref,
                                kind=kind.upper(),
                                reason="已核对标准名称和受控同义写法",
                            )
                        )
                        break
            if i in results:
                continue
        if (
            term.catalog in ("industry", "position")
            and re.search(r"[、，,；;|｜]", label)
        ) or (
            term.catalog == "industry" and "/" in label and term.word not in index.exact
        ):
            take(uncertain(i, "原字段包含多个方向，拆分检索，不能绑定单一标准词"))
            continue
        if not public_word(term.catalog, label) or (
            term is not cleaned
            and not public_word(original.catalog, original.label.strip())
        ):
            take(uncertain(i, "原词无法安全提交外部模型"))
            continue
        if (
            not settings.knowledge_model_review_enabled
            or not settings.dashscope_api_key
        ):
            continue
        choices = []
        references[i] = {}
        for option in options:
            ref = str(next(ids.options))
            if choice := _choice(term, index, option, ref):
                references[i][ref] = option["reference"]
                choices.append(choice)
        groups[i] = (rows, choices, collision)
        contexts.append(
            {
                "group": i,
                "label": label,
                "types": [v for v in q if safe_word(v)],
                "options": choices,
                "source": sorted({r.source for r in rows}),
                "role": sorted({r.relation for r in rows}),
                "field": source_field(rows[0]),
                "cues": [list(context)],
                "signals": list(signals),
                "independent": len({r.independent for r in rows}),
            }
        )

    # Creation affects every sense of a spelling. Avoid paying for a second
    # publication opinion when even one sense already rules it out.
    can_create = (
        term is cleaned
        and not results
        and (
            term.catalog in {"skill", "industry", "major"}
            or (
                term.catalog == "position"
                and 0 < len(sectors) <= 50
                and publishable_role(label)
            )
        )
        and term.word not in AMBIGUOUS
        and term.word not in index.exact
        and term.word not in index.blocked
        and (term.catalog != "skill" or publishable_skill(label))
        and (
            term.catalog != "industry"
            or repeated_sector(label, term.rows)
            or any(
                r.relation == "direction"
                or r.source == "resume"
                and r.path.startswith(("work.", "projects."))
                for r in term.rows
            )
            or (
                len({r.independent for r in term.rows}) >= 2
                and re.search(
                    r"(?:行业|制造业|产业|物流|餐饮|服务业|零售业|制造|批发业|教育|传媒)$",
                    label,
                )
                is not None
                and len(label) >= 3
            )
        )
        and all(r.relation != "hard" for r in term.rows)
        and (term.catalog != "major" or all(len(r.qualifiers) == 1 for r in term.rows))
    )
    for context in contexts:
        context["canCreate"] = can_create

    def expand(i, names):
        # The model can request a local search, never supply a reference.
        rows, choices, _ = groups[i]
        before = len(choices)
        q = {key(v) for v in rows[0].qualifiers}
        for name in names:
            if not public_word(term.catalog, name):
                continue
            matches = [
                target
                for target in index.exact.get(key(name), ())
                if not q or key(index.entries[target].qualifier or "") in q
            ]
            if len(matches) != 1 or matches[0] in references[i].values():
                continue
            target = matches[0]
            option = asdict(index.entries[target])
            ref = str(next(ids.options))
            if choice := _choice(term, index, option, ref):
                references[i][ref] = target
                choices.append(choice)
                choices_by_group[i] += (option,)
        return len(choices) > before

    def resolve(answers):
        for i, v in answers.items():
            rows, choices, collision = groups[i]
            v = _check(term, rows, v, choices, collision)
            if v.target or v.related:
                v = v.model_copy(
                    update={
                        k: references[i][value]
                        for k in ("target", "related")
                        if (value := getattr(v, k))
                    }
                )
            results[i] = Application(tuple(rows), v, "judge")
        # Different senses may bind locally, but an alias is for all future sources.
        targets = {a.verdict.target for a in results.values()}
        kinds = {
            a.verdict.kind for a in results.values() if a.verdict.action == "CREATE"
        }
        shared_edges = {
            a.verdict.related for a in results.values() if a.verdict.action == "CREATE"
        }
        coverage = sum(len(a.rows) for a in results.values()) == len(term.rows)
        for i, a in results.items():
            v = a.verdict
            if term is not cleaned:
                if v.action == "CREATE":
                    v = uncertain(i, "原词含口语修饰，不能按原名新增标准词")
                elif v.action == "ALIAS":
                    v = v.model_copy(update={"action": "BIND"})
            if v.action == "ALIAS" and (
                not coverage or len(targets) != 1 or None in targets
            ):
                v = v.model_copy(update={"action": "BIND"})
            if v.action == "CREATE" and v.related and len(shared_edges) > 1:
                v = v.model_copy(update={"related": None})
            if v.action == "CREATE" and (
                (a.method == "judge" and not can_create)
                or not coverage
                or any(item.verdict.action != "CREATE" for item in results.values())
                or len(kinds) > 1
                or term.word in index.exact
                or term.word in index.blocked
            ):
                v = uncertain(i, "同名候选的类型或标准词冲突")
            results[i] = Application(a.rows, v, a.method, choices_by_group[i])
        return Decision(
            original,
            tuple(results.values()),
            label if term.catalog == "position" else None,
            sectors,
        )

    return Prepared(original, contexts, expand, resolve)


def decide(settings, term, index, read_role=None):
    """Run the same protocol for callers reviewing a single spelling."""
    plan = prepare(settings, term, index, read_role)
    if not plan.groups:
        return plan.resolve({})
    answers = adjudicate(
        settings, {"catalog": term.catalog, "groups": plan.groups}, expand=plan.expand
    )
    return plan.resolve(answers)
