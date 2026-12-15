"""Decide a spelling once. Apply only the senses with a checked target and scope."""

import re
from collections import defaultdict
from dataclasses import dataclass

from app.common.util.resume_text_util import resume_lookup_key as key
from app.services.knowledge.mentions import TRUSTED_SKILLS
from app.services.knowledge.model_review import (
    CUES,
    Verdict,
    adjudicate,
    public_word,
    safe_word,
)
from app.services.knowledge.term_groups import Evidence, Term
from app.services.knowledge.vocabulary import GENERIC, NOISE

# These boundaries describe a business fact. Neither an alias nor a model vote
# can turn a quoted requirement, a negative or a client's sector into an assertion.
INDIRECT = re.compile(
    r"没有.{0,6}经验|未使用|无需|不需要|不会|希望学习|计划学习|团队使用|同事使用"
)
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


def boundary(term, row):
    if row.relation == "hard":
        return "hard"
    if INDIRECT.search(row.context):
        return "indirect"
    if term.catalog == "industry" and re.search("专业|客户|毕业|所学", row.context):
        return "indirect"
    return "ordinary"


def senses(term):
    groups = defaultdict(list)
    for r in term.rows:
        cues = tuple(CUES.findall(r.context)[:16])
        # A compact term can have entirely different uses even inside one field.
        distinction = cues if term.word in AMBIGUOUS or r.relation == "semantic" else ()
        groups[r.qualifiers, boundary(term, r), distinction].append(r)
    return list(groups.values())


def uncertain(i, reason):
    return Verdict(group=i, action="UNCERTAIN", reason=reason)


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
            if (q and target["type"] not in q) or (v.kind and target["type"] != v.kind):
                return uncertain(i, "目标类型不一致")
        if cat in ENTITIES and (collision or cat == "certificate" and not q):
            return uncertain(i, "实体或发证机构尚未唯一确定")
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
        if cat in ENTITIES | {"position"}:
            return uncertain(i, "缺少可写入的标准标识或所属行业")
        if collision or term.word in AMBIGUOUS or len(term.label) > 96:
            return uncertain(i, "同名或简称需要消歧")
        if cat == "skill" and (not v.kind or (q and v.kind not in q)):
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


def decide(settings, term, index, read_role=None):
    results = {}
    choices_by_group = {}
    groups = {}
    contexts = []
    references = {}
    label = term.label.strip()
    for i, rows in enumerate(senses(term), 1):
        q = rows[0].qualifiers
        refs, options, collision = index.retrieve(term.catalog, term.word, q)
        choices_by_group[i] = tuple(options)
        blocked = term.word in index.blocked
        guard = boundary(term, rows[0])

        def take(v, method="rule", *, index=i, evidence=tuple(rows)):
            results[index] = Application(evidence, v, method)

        if guard == "indirect":
            # Never promote this evidence or use it to publish a global synonym.
            take(uncertain(i, "原文有否定或归属冲突"))
            continue
        if term.word in NOISE and guard != "hard":
            take(Verdict(group=i, action="IGNORE", reason="结构标题"))
            continue
        if (
            len(refs) == 1
            and not blocked
            and term.word not in AMBIGUOUS
            and not (term.catalog == "certificate" and not q)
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
        if (
            term.catalog == "position"
            and read_role
            and all(r.source == "resume" and r.path.startswith("work.") for r in rows)
        ):
            labels = {read_role(r.owner, label) for r in rows}
            if len(labels) == 1 and None not in labels:
                targets = index.exact.get(next(iter(labels)), set())
                if len(targets) == 1:
                    take(
                        Verdict(
                            group=i,
                            action="BIND",
                            target=next(iter(targets)),
                            reason="原始文件的独立职位分类",
                        ),
                        "source",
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
        if not public_word(term.catalog, label):
            take(uncertain(i, "原词无法安全提交外部模型"))
            continue
        if (
            not settings.knowledge_model_review_enabled
            or not settings.dashscope_api_key
        ):
            continue
        # Only catalog labels and controlled context cues leave this process.
        choices = [
            {"ref": o["reference"], "label": o["label"], "type": o["qualifier"]}
            for o in options
            if safe_word(o["label"])
            and (not o["qualifier"] or safe_word(o["qualifier"]))
        ]
        choices = [
            o
            for o in choices
            if public_word(term.catalog, o["label"])
            or term.catalog not in ("company", "school")
        ]
        # Do not expose private database identifiers or ask a model to
        # transcribe long hashes. A local reference is scoped to this sense.
        references[i] = {str(n): o["ref"] for n, o in enumerate(choices, 1)}
        choices = [o | {"ref": str(n)} for n, o in enumerate(choices, 1)]
        groups[i] = (rows, choices, collision)
        contexts.append(
            {
                "group": i,
                "types": [v for v in q if safe_word(v)],
                "options": choices,
                "source": sorted({r.source for r in rows}),
                "role": sorted({r.relation for r in rows}),
                "cues": [
                    list(cues)
                    for cues in sorted(
                        {tuple(CUES.findall(r.context)[:16]) for r in rows}
                    )
                ],
                "independent": len({r.independent for r in rows}),
            }
        )
    if contexts:
        answers = adjudicate(
            settings,
            {"catalog": term.catalog, "label": label, "groups": contexts},
            high_impact=len(term.rows) >= 10,
        )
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
    kinds = {a.verdict.kind for a in results.values() if a.verdict.action == "CREATE"}
    shared_edges = {
        a.verdict.related for a in results.values() if a.verdict.action == "CREATE"
    }
    coverage = sum(len(a.rows) for a in results.values()) == len(term.rows)
    for i, a in results.items():
        v = a.verdict
        if v.action == "ALIAS" and (
            not coverage or len(targets) != 1 or None in targets
        ):
            v = v.model_copy(update={"action": "BIND"})
        if v.action == "CREATE" and v.related and len(shared_edges) > 1:
            v = v.model_copy(update={"related": None})
        if v.action == "CREATE" and (
            not coverage
            or any(item.verdict.action != "CREATE" for item in results.values())
            or len(kinds) > 1
            or term.word in index.exact
            or term.word in index.blocked
        ):
            v = uncertain(i, "同名候选的类型或标准词冲突")
        results[i] = Application(a.rows, v, a.method, choices_by_group[i])
    return Decision(term, tuple(results.values()))
