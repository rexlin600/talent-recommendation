"""Safe upper bound on eligible people, before decoding expensive portrait evidence."""

from dataclasses import dataclass, field
from time import perf_counter

from app.common.util.work_duration import possible_work_months
from app.schemas.recommendation.workspace import PrefilterReason, RecommendationFunnel
from app.services.recommendation.demographic_qualification import (
    compare_demographic,
    read_published_demographics_batch,
)
from app.services.recommendation.job_fit import (
    _ACADEMIC,
    norm,
    unrestricted_requirement,
)
from app.services.recommendation.occupational_index import query_tokens
from app.services.recommendation.portrait_recall import (
    current_indexes,
    intersect_postings,
)
from app.services.recommendation.rules import _qualifies
from app.services.talent.profile.visibility import current_publications

# Attribution is a reporting order only. Changing it cannot change admission.
_ORDER = (
    "性别",
    "学历",
    "年龄",
    "工作年限",
    "所在地",
    "工作城市",
    "出差",
    "实习生",
    "应届生",
    "在校生",
)
EXPERIENCE_CHANNELS = ("position", "industry", "work_content")
SUPPLEMENTAL_CHANNELS = ("lexical", "skill", "vector")


def occupation_source(channels):
    """Use occupational hits first, then the combination of supplemental hits."""
    for group in (EXPERIENCE_CHANNELS, SUPPLEMENTAL_CHANNELS):
        if key := "+".join(name for name in group if name in channels):
            return key
    return "fallback"


def reason_order(label):
    return (_ORDER.index(label) if label in _ORDER else len(_ORDER), label)


def basic_reason(rule):
    if rule.demographic:
        return "性别" if rule.demographic.gender else "年龄"
    # Only total-tenure ranges may be split by the basic prefilter.
    return "学历" if rule.kind == "degree" else "工作年限"


@dataclass(frozen=True, slots=True)
class HardRejection:
    """One verified failure, retained with a negative verdict across page reads."""

    label: str
    reason: str = "unverified"

    @classmethod
    def from_result(cls, result):
        # Only a two-source city OR can use this breakdown. A missing field
        # cannot prove a different city, even when the other field conflicts.
        terms = result.terms
        if (
            result.operator == "any"
            and {term.facet_code for term in terms} == {"BASIC.LOCATION", "INTENT.CITY"}
            and not any(term.state == "supported" for term in terms)
        ):
            unclear = {term.facet_code for term in terms if term.state != "gap"}
            if len(unclear) == 2:
                reason = "city_both_unknown"
            elif "BASIC.LOCATION" in unclear:
                reason = "city_location_unknown"
            elif "INTENT.CITY" in unclear:
                reason = "city_intent_unknown"
            else:
                reason = "city_both_mismatch"
        else:
            reason = "mismatch" if result.state == "gap" else "unverified"
        return cls(result.requirement, reason)

    @classmethod
    def from_results(cls, results):
        for result in results:
            if result.required and not _qualifies(
                result.state, result.evidence, result.allow_unknown
            ):
                return cls.from_result(result)
        return cls("硬条件核验结果不完整")


@dataclass
class FunnelCounts:
    empty_proven: bool = False
    unused_prefetch: int = 0
    vector_backend: str = "off"
    vector_status: str = "disabled"
    vector_queries: int = 0
    vector_succeeded: int = 0
    vector_expansions: int = 0
    vector_stale_count: int = 0
    vector_stop: str | None = None
    semantic_scoped: int = 0
    semantic_verified: int = 0
    base: int = 0
    hard_pass: int = 0
    prefilter_hits: dict[str, int] = field(default_factory=dict)
    prefilter_first: dict[str, int] = field(default_factory=dict)
    missed_signals: dict[str, int] = field(default_factory=dict)
    candidates: int = 0
    fallback: int = 0
    qualified: int = 0
    channels: dict[str, int] = field(default_factory=dict)
    eligible_channels: dict[str, int] = field(default_factory=dict)
    exclusive: dict[str, int] = field(default_factory=dict)
    business: int = 0
    direct_industry: int = 0
    supplemental: int = 0
    supplemental_qualified: int = 0
    pending_skills: int = 0
    skill_hint: int = 0
    skill_ready: bool = False
    practice_count: int = 0
    practice_qualified: int = 0
    skill_hint_qualified: int = 0
    practice_ref_count: int = 0
    skill_ref_count: int = 0
    early_hard_count: int = 0
    early_occupation_count: int = 0
    rank_input_count: int = 0
    proof_count: int = 0
    fact_hit_count: int = 0
    early_score_count: int = 0
    bitmap_count: int = 0
    plan_hit_count: int = 0
    scored_count: int = 0
    pre_channels: dict[str, int] = field(default_factory=dict)
    hard_channels: dict[str, int] = field(default_factory=dict)
    occupation_channels: dict[str, int] = field(default_factory=dict)
    hard_rejected: int = 0
    hard_reasons: dict[str, int] = field(default_factory=dict)
    hard_reason_details: dict[str, dict[str, int]] = field(default_factory=dict)
    occupation_rejected: int = 0
    occupation_sources: dict[str, int] = field(default_factory=dict)
    checked: int = 0
    reused: int = 0
    pruned: int = 0

    def reject_hard(self, rejection: HardRejection):
        self.hard_rejected += 1
        label = rejection.label
        self.hard_reasons[label] = self.hard_reasons.get(label, 0) + 1
        details = self.hard_reason_details.setdefault(label, {})
        details[rejection.reason] = details.get(rejection.reason, 0) + 1

    def reject_occupation(self, channels):
        self.occupation_rejected += 1
        key = occupation_source(channels)
        self.occupation_sources[key] = self.occupation_sources.get(key, 0) + 1

    def result(self, started):
        return RecommendationFunnel(
            base_count=self.base,
            hard_pass_count=self.hard_pass,
            prefilter_reasons=[
                PrefilterReason(
                    label=label,
                    count=self.prefilter_hits[label],
                    first_count=self.prefilter_first.get(label, 0),
                )
                for label in sorted(self.prefilter_hits, key=reason_order)
            ],
            candidate_count=self.candidates,
            missed_signals=self.missed_signals,
            fallback_count=self.fallback,
            qualified_count=self.qualified,
            position_count=self.channels.get("position", 0),
            industry_count=self.channels.get("industry", 0),
            work_count=self.channels.get("work_content", 0),
            lexical_count=self.channels.get("lexical", 0),
            skill_count=self.channels.get("skill", 0),
            vector_count=self.channels.get("vector", 0),
            vector_backend=self.vector_backend,
            vector_status=self.vector_status,
            vector_queries=self.vector_queries,
            vector_succeeded=self.vector_succeeded,
            vector_expansions=self.vector_expansions,
            vector_stale_count=self.vector_stale_count,
            vector_stop=self.vector_stop,
            semantic_scoped=self.semantic_scoped,
            semantic_verified=self.semantic_verified,
            business_count=self.business,
            direct_industry_count=self.direct_industry,
            supplemental_count=self.supplemental,
            supplemental_qualified=self.supplemental_qualified,
            pending_skill_count=self.pending_skills,
            skill_hint_count=self.skill_hint,
            skill_ready=self.skill_ready,
            practice_count=self.practice_count,
            practice_qualified=self.practice_qualified,
            skill_hint_qualified=self.skill_hint_qualified,
            practice_ref_count=self.practice_ref_count,
            skill_ref_count=self.skill_ref_count,
            early_hard_count=self.early_hard_count,
            early_occupation_count=self.early_occupation_count,
            rank_input_count=self.rank_input_count,
            proof_count=self.proof_count,
            fact_hit_count=self.fact_hit_count,
            early_score_count=self.early_score_count,
            bitmap_count=self.bitmap_count,
            plan_hit_count=self.plan_hit_count,
            scored_count=self.scored_count,
            pre_channels=self.pre_channels,
            hard_channels=self.hard_channels,
            occupation_channels=self.occupation_channels,
            eligible_channels=self.eligible_channels,
            exclusive_channels=self.exclusive,
            hard_rejected=self.hard_rejected,
            hard_reasons=self.hard_reasons,
            hard_reason_details=self.hard_reason_details,
            occupation_rejected=self.occupation_rejected,
            occupation_sources=self.occupation_sources,
            checked_count=self.checked,
            reused_count=self.reused,
            pruned_count=self.pruned,
            elapsed_ms=round((perf_counter() - started) * 1000),
        )


def _conflict(rule, index, basics, today):
    """Only a proven contradiction can remove someone before full verification."""
    if (
        rule.experience_group
        or rule.same_experience
        or rule.recency_months
        or rule.acceptance_options
    ):
        return False
    if rule.options:
        # Limit early compound evaluation to typed total-tenure ranges. Other
        # combinations need the exact engine's branch and same-episode semantics.
        return (
            rule.operator == "all"
            and all(option.kind == "years" for option in rule.options)
            and any(_conflict(option, index, basics, today) for option in rule.options)
        )
    if unrestricted_requirement(rule.text):
        return False
    if requirement := rule.demographic:
        state, _, _ = compare_demographic(
            rule.kind,
            basics,
            today,
            gender=requirement.gender,
            minimum=requirement.min_age,
            maximum=requirement.max_age,
        )
        return state == "gap"
    if index is None:
        return False
    if rule.kind == "degree" and rule.facet_code in (None, "BASIC.EDU_LEVEL"):
        minimum = _ACADEMIC.get(norm(rule.subject))
        level = index["education_level"]
        return minimum is not None and level is not None and level < minimum
    if rule.kind == "years" and not rule.max_soft:
        months = index["work_months"]
        threshold = rule.months_threshold
        if threshold is None and rule.years is not None:
            threshold = rule.years * 12
        if threshold is not None and months is not None:
            if rule.maximum:
                return months > threshold
            return (
                possible_work_months(months, index.get("ongoing_confirmed_ym"), today)
                < threshold
            )
    return False


@dataclass
class CandidateBatch:
    rows: list
    publications: dict
    basics: dict


class CandidateFunnel:
    """Plan once per job and intersect the postings with bounded slices of active IDs."""

    def __init__(self, header, criteria, channels, scores, *, enabled, counts):
        self.tokens = query_tokens(header, criteria) if enabled else None
        self.gates = [rule for rule in criteria if rule.required] if enabled else []
        self.needs_basics = any(rule.needs_basic_facts for rule in criteria)
        self.channels = channels
        self.scores = scores
        self.counts = counts

    def narrow(self, connection, rows, today):
        publications = current_publications(
            connection, rows, for_directory=True, sources_only=True
        )
        active = [row for row in rows if row["id"] in publications]
        self.counts.base += len(active)
        indexes = current_indexes(connection, active) if self.tokens is not None else {}
        by_resume = (
            read_published_demographics_batch(connection, publications.values())
            if self.needs_basics
            else {}
        )
        basics = {
            owner: by_resume.get(
                (pub["published_resume_id"], pub["published_resume_revision"])
            )
            for owner, pub in publications.items()
        }
        possible = set()
        for row in active:
            owner = row["id"]
            failed = {
                basic_reason(rule)
                for rule in self.gates
                if _conflict(rule, indexes.get(owner), basics[owner], today)
            }
            if not failed:
                possible.add(owner)
                continue
            for label in failed:
                hits = self.counts.prefilter_hits
                hits[label] = hits.get(label, 0) + 1
            first = min(failed, key=reason_order)
            totals = self.counts.prefilter_first
            totals[first] = totals.get(first, 0) + 1
        self.counts.hard_pass += len(possible)
        # If there is no safe query for any one relevance path the entire
        # remaining set must be verified. A missing posting is never a veto.
        fallback = possible.difference(indexes)
        self.counts.fallback += len(fallback)
        selected = set(fallback)
        routes = intersect_postings(
            indexes, possible.intersection(indexes), self.tokens or {}
        )
        for name, hits in (routes | self.channels).items():
            matches = possible.intersection(hits)
            self.counts.channels[name] = self.counts.channels.get(name, 0) + len(
                matches
            )
            selected.update(matches)
        self.counts.candidates += len(selected)
        return CandidateBatch(
            [
                dict(row, recall_score=self.scores.get(row["id"], 0))
                for row in active
                if row["id"] in selected
            ],
            publications,
            basics,
        )
