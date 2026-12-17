"""Edition-specific matching plan. Never stores candidate verdicts or rankings."""

from dataclasses import dataclass

from app.common.enums.recommendation_enums import RecommendationDecision
from app.services.recommendation.es_rank import QualifiedBound
from app.services.recommendation.es_timing import phase
from app.services.recommendation.job_fit import (
    ComparisonFacts,
    CompiledCriteria,
    compare_criteria,
    comparison_facts,
    compile_criteria,
)
from app.services.recommendation.relevance import (
    OccupationPlan,
    _projection_by_source,
    occupation_relevance,
    requirement_signal,
)
from app.services.recommendation.rules import (
    _contributes_to_ranking,
    best_city_rank,
    qualification_decision,
    rank_prefix,
    ranking_hits,
)
from app.services.talent.profile.facet_projection import PublishedMatchFacts


@dataclass(frozen=True, slots=True)
class PreparedFacts:
    facts: PublishedMatchFacts
    comparison: ComparisonFacts
    practice_index: dict | None


def prepare_facts(facts, practices=None):
    """Share typed facts, episode joins and verified practice locators across jobs."""
    return PreparedFacts(
        facts, comparison_facts(facts), _projection_by_source(practices)
    )


def warm(prepared: PreparedFacts) -> None:
    """Build edition-local indexes, without evaluating a single job or criterion."""
    context = prepared.comparison
    # cached_property also builds each index on demand when startup preload is off.
    _ = context.clauses, context.by_kind


def _stage(rule, target):
    if rule.required:
        return 0
    # A soft term may itself establish occupation or improve its grade. This
    # includes group-level proofs for which no individual terms are emitted.
    if (
        rule.use not in {"review", "opportunity"}
        and rule.use_rank is not False
        and any(
            requirement_signal(term.facet_code, term.text, target) is not None
            for term in (rule, *rule.options)
        )
    ):
        return 1
    if rule.tier == "preferred" and _contributes_to_ranking(rule):
        return 2
    return 3


@dataclass(frozen=True, slots=True)
class _Batch:
    slots: tuple[int, ...]
    criteria: CompiledCriteria
    preferred: int
    bonus: int


def _batch(rules, stages, number):
    slots = tuple(i for i, stage in enumerate(stages) if stage == number)
    compiled = compile_criteria(rules[i] for i in slots)
    # All members of a cross-tier same-experience group run together. Count a
    # group at most once per tier, just as the final ranking does.
    maximum = {"preferred": set(), "tag": set()}
    for slot in slots:
        rule = rules[slot]
        if not rule.required and _contributes_to_ranking(rule):
            maximum[rule.tier].add(rule.experience_group or slot)
    return _Batch(slots, compiled, len(maximum["preferred"]), len(maximum["tag"]))


def _compile(header, criteria):
    # Preserve the original live matcher's deduplication boundaries.
    gates = [r for r in criteria if r.required and not r.experience_group]
    if gates and not any(r.required and r.experience_group for r in criteria):
        rest = [r for r in criteria if not r.required]
        rules = compile_criteria(gates).rules + compile_criteria(rest).rules
    else:
        rules = compile_criteria(criteria).rules
    stages = [_stage(r, header.get("occupational_target")) for r in rules]
    first = {}
    for i, rule in enumerate(rules):
        if group := rule.experience_group:
            first[group] = min(first.get(group, stages[i]), stages[i])
    for i, rule in enumerate(rules):
        if rule.experience_group:
            stages[i] = first[rule.experience_group]
    return rules, stages


def _seal(digest, order, stages):
    from app.services.recommendation.es_evidence import fingerprint

    return fingerprint(["match-schedule-v1", digest, order, stages])


def publication_schedule(doc):
    """Store only normalized stage and group order, never any talent identifier."""
    from app.services.job.search.documents import decode_job
    from app.services.recommendation.es_evidence import fingerprint
    from app.services.recommendation.rules import recommendation_criteria

    header, requirements, expansions = decode_job(doc)
    criteria = recommendation_criteria(
        requirements, expansions=expansions, header=header
    )
    rules, stages = _compile(header, criteria)
    positions = {id(rule): i for i, rule in enumerate(criteria)}
    order = [positions[id(rule)] for rule in rules]
    digest = fingerprint([doc[k] for k in ("header", "requirements", "expansions")])
    from app.services.recommendation.plan import extend_schedule

    return extend_schedule(
        doc,
        requirements,
        {"order": order, "stages": stages, "seal": _seal(digest, order, stages)},
    )


class MatchPlan:
    """Evaluate qualification exactly, then prune only provably losing scores.

    All stages are immutable during a search. Per-person intermediate results
    are local to evaluate, including when shards share the same plan.
    """

    def __init__(
        self, header, criteria, expected, *, observe=None, schedule=None, digest=None
    ):
        self.header = header
        self.expected = frozenset(expected)
        self.observe = observe
        self.occupation = OccupationPlan(header)
        # Use only a versioned, digest-bound schedule. A missing or superseded
        # edition simply runs the same compiler on the exact current inputs.
        schedule = schedule if isinstance(schedule, dict) else {}
        order = schedule.get("order")
        stages = schedule.get("stages")
        if (
            digest
            and isinstance(order, list)
            and isinstance(stages, list)
            and len(order) == len(stages)
            and all(type(i) is int and 0 <= i < len(criteria) for i in order)
            and all(type(n) is int and 0 <= n < 4 for n in stages)
            and _seal(digest, order, stages) == schedule.get("seal")
        ):
            rules = tuple(criteria[i] for i in order)
        else:
            rules, stages = _compile(header, criteria)
        self.size = len(rules)
        self.hard, self.signals, self.preferred, self.tail = (
            _batch(rules, stages, n) for n in range(4)
        )

    def evaluate(
        self, prepared, basics, today, leaders=None, *, semantic=(), local_model=None
    ):
        """Return verdict, ordered conditions, and cited occupation evidence.

        An optimistic QualifiedBound with no results means scoring stopped
        before finishing the soft conditions. The caller still counts a seat
        and may reuse the bound only against a strictly better cutoff.
        """
        facts = prepared.facts
        slots = [None] * self.size

        def run(batch):
            if not batch.slots:
                return []
            with phase("conditions"):
                results = compare_criteria(
                    facts,
                    batch.criteria,
                    facts.total_work_months,
                    today,
                    strict=True,
                    work_evidence=facts.work_evidence,
                    job_header=self.header,
                    demographics=basics,
                    practice_index=prepared.practice_index,
                    prepared=prepared.comparison,
                    observe=self.observe,
                )
            for i, result in zip(batch.slots, results, strict=True):
                slots[i] = result
            return results

        # 05.1 includes deferred requirements and intact same-episode groups.
        hard = run(self.hard)
        if (
            qualification_decision(hard, self.expected)
            != RecommendationDecision.ELIGIBLE
        ):
            return "hard", hard, {}
        # 05.2: only cited occupational evidence can authorize a recommendation.
        run(self.signals)
        with phase("occupation"):
            occupational = occupation_relevance(
                self.header,
                facts,
                (result for result in slots if result is not None),
                plan=self.occupation,
                semantic=semantic,
                local_model=local_model,
                practice_index=prepared.practice_index,
                clause_index=prepared.comparison.clauses,
                industry_labels=prepared.comparison.industry_labels
                if self.occupation.industry_queries
                else None,
            )
        if not occupational:
            return "occupation", hard, {}

        # 06: all subsequent shortcuts affect ordering only.
        def cutoff(*remaining):
            with phase("ranking"):
                _, preferred, bonus = ranking_hits(
                    result for result in slots if result is not None
                )
                prefix = rank_prefix(
                    occupational,
                    (sum(preferred) + sum(b.preferred for b in remaining),),
                    (sum(bonus) + sum(b.bonus for b in remaining),),
                    city=best_city_rank(hard),
                )
                return QualifiedBound(prefix) if leaders.below(prefix) else None

        full = leaders is not None and len(leaders.heap) == leaders.capacity
        if (
            full
            and (self.preferred.slots or self.tail.slots)
            and (bound := cutoff(self.preferred, self.tail))
        ):
            return bound, None, occupational
        run(self.preferred)
        if (
            full
            and self.preferred.slots
            and self.tail.slots
            and (bound := cutoff(self.tail))
        ):
            return bound, None, occupational
        run(self.tail)
        if full and (bound := cutoff()):
            return bound, slots, occupational
        return None, slots, occupational
