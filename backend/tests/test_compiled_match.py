"""Compiled scoring must not change qualifications, citations, or tie handling."""

import unittest
from dataclasses import replace
from datetime import date
from types import SimpleNamespace

from app.services.recommendation.compiled_match import MatchPlan, prepare_facts
from app.services.recommendation.es_rank import Checked, Leaders, QualifiedBound
from app.services.recommendation.job_fit import Criterion, compare_criteria
from app.services.recommendation.relevance import (
    occupation_relevance,
    occupational_rank,
    practice_projection,
)
from app.services.recommendation.rules import ranking_hits
from tests.test_portrait_job_fit import fact, source_proof
from tests.test_recommendation_experience_proof import work

TODAY = date(2026, 12, 13)
JOB = {"title": "销售岗"}
SQL = Criterion(
    "SQL · 熟练",
    False,
    "SQL",
    "skill",
    3,
    ref="S1",
    tier="preferred",
    requirement_id="1",
)
ROLE = Criterion(
    "销售",
    False,
    "销售",
    "role",
    tier="tag",
    facet_code="ROLE.POSITION",
    requirement_id="2",
)
SECTOR = Criterion(
    "快消品经验", True, "快消品经验", "experience", tier="hard", requirement_id="3"
)
CERTIFICATE = Criterion(
    "健康证", False, "健康证", "certificate", tier="tag", requirement_id="4"
)


def person(*episodes, skills=()):
    return SimpleNamespace(
        occupational_facts=SimpleNamespace(
            experiences=episodes or [work(role="销售", sector="快消品")],
            job_intent_options=[],
            industry_durations=[],
            credentials=[],
        ),
        feature_groups=[SimpleNamespace(items=skills)],
        total_work_months=12,
        work_evidence=[],
    )


def skill(level="熟练"):
    return fact(
        "SQL",
        "skill_declared",
        refs=[("skill", "S1")],
        level=level,
        evidence=[source_proof("resume_skill", 2, level + " SQL")],
    )


def cutoff(facts, preferred=1, bonus=0):
    leaders = Leaders(1, 1)
    row = {
        "talent_id": 9,
        "score_detail": {
            "preferred_hits": [0, preferred, 0],
            "tag_hits": [0, bonus, 0],
            "occupational_hits": {
                name: hit.model_dump(by_alias=True)
                for name, hit in occupation_relevance(JOB, facts, []).items()
            },
        },
    }
    leaders.offer(row, Checked.pack(row), 0)
    return leaders


class CompiledMatchingTests(unittest.TestCase):
    def test_only_relevant_sources_are_projected_and_original_order_survives(self):
        rules = [CERTIFICATE, SQL, ROLE, SECTOR, SQL]
        plan = MatchPlan(JOB, rules, {"3"})
        for level in ["了解", "熟练", "精通"]:
            facts = person(
                skills=[skill(level), fact("SQL", "skill_practice", historical=True)]
            )
            prepared = prepare_facts(facts, practice_projection(facts))
            expected = compare_criteria(facts, rules, 12, TODAY, strict=True)
            status, results, hits = plan.evaluate(prepared, None, TODAY)
            self.assertIsNone(status)
            self.assertEqual(expected, results)
            self.assertEqual(sum(ranking_hits(results)[1]), int(level != "了解"))
            self.assertEqual(hits, occupation_relevance(JOB, facts, expected))
            self.assertEqual(
                occupational_rank(hits),
                occupational_rank(
                    {k: h.model_dump(by_alias=True) for k, h in hits.items()}
                ),
            )
            self.assertEqual(
                plan.evaluate(prepared, None, TODAY), (status, results, hits)
            )

    def test_mandatory_and_soft_same_episode_members_are_not_split(self):
        rules = [replace(r, experience_group="g") for r in (SECTOR, ROLE, SQL)]
        plan = MatchPlan(JOB, rules, {"3"})
        self.assertEqual(plan.hard.slots, (0, 1, 2))
        facts = person(work(1, role="销售"), work(2, sector="快消品", role="会计"))
        expected = compare_criteria(facts, rules, 12, TODAY, strict=True)
        status, results, hits = plan.evaluate(prepare_facts(facts), None, TODAY)
        self.assertIsNone(status)
        self.assertEqual(results, expected)
        self.assertEqual(occupation_relevance(JOB, facts, expected), hits)
        self.assertEqual(sum(ranking_hits(results)[2]), 0)

    def test_all_possible_requirement_occupation_paths_are_evaluated(self):
        composite = Criterion(
            "至少一项", False, "", "group", options=(SQL, ROLE), tier="tag"
        )
        self.assertEqual(MatchPlan(JOB, [composite], set()).signals.slots, (0,))
        unrelated = {"occupational_target": {"positions": [{"label": "会计"}]}}
        self.assertFalse(MatchPlan(unrelated, [composite], set()).signals.slots)
        facts = person(work(role="会计"))
        self.assertEqual(
            MatchPlan(JOB, [SQL], set()).evaluate(prepare_facts(facts), None, TODAY)[0],
            "occupation",
        )

    def test_soft_rules_are_skipped_only_on_strictly_losing_upper_bound(self):
        observed = []
        plan = MatchPlan(
            JOB,
            [SQL, CERTIFICATE],
            set(),
            observe=lambda rule, result, ms: observed.append((rule, result, ms)),
        )
        facts = person()
        prepared = prepare_facts(facts)
        # At most one preferred point remains. Skip both scores.
        bound, results, _ = plan.evaluate(prepared, None, TODAY, cutoff(facts, 2))
        self.assertIsInstance(bound, QualifiedBound)
        self.assertIsNone(results)
        self.assertFalse(observed)
        # A possible tie needs the actual SQL match. Failure now excludes
        # promotion over the incumbent regardless of the certificate.
        bound, results, _ = plan.evaluate(prepared, None, TODAY, cutoff(facts))
        self.assertIsInstance(bound, QualifiedBound)
        self.assertIsNone(results)
        self.assertEqual([row[0] for row in observed], [SQL])
        self.assertGreaterEqual(observed[0][2], 0)
        # This candidate actually ties. No cutoff on equal leading fields.
        facts = person(skills=[skill()])
        status, results, _ = plan.evaluate(
            prepare_facts(facts), None, TODAY, cutoff(facts)
        )
        self.assertIsNone(status)
        self.assertEqual(len(results), 2)
        self.assertEqual(sum(ranking_hits(results)[1]), 1)

    def test_unknown_stage_still_allowed_and_missing_required_ids_fail_closed(self):
        rule = Criterion(
            "不接受实习生",
            True,
            "不接受实习生",
            "candidate_stage",
            requirement_id="8",
            tier="hard",
        )
        prepared = prepare_facts(person())
        status, results, _ = MatchPlan(JOB, [rule], {"8"}).evaluate(
            prepared, None, TODAY
        )
        self.assertEqual(results[0].state, "unknown")
        self.assertIsNone(status)
        self.assertEqual(
            MatchPlan(JOB, [rule], {"8", "9"}).evaluate(prepared, None, TODAY)[0],
            "hard",
        )

    def test_occupation_normalization_is_scoped_and_any_preserves_other_terms(self):
        position = replace(ROLE, term_id="1")
        sector = Criterion(
            "快消品",
            False,
            "快消品",
            "industry",
            tier="preferred",
            facet_code="INDUSTRY.EMPLOYER",
            term_id="2",
        )
        any_rule = Criterion(
            "销售或快消",
            False,
            "",
            "group",
            options=(position, sector),
            operator="any",
            facet_code="EXP.EMPLOYMENT_HISTORY",
            tier="preferred",
        )
        header = {"title": "销售", "industry_name": "快消品"}
        plan = MatchPlan(header, [any_rule], set())
        editions = []
        for text in (
            "食品/快速消费品",
            "快消品行业",
            "客户快消品",
            "非主营快速消费品",
            "日化快消品",
        ):
            facts = person(work(role="销售", sector=text))
            prepared = prepare_facts(facts)
            expected = compare_criteria(facts, [any_rule], 12, TODAY, strict=True)
            for _ in range(2):
                status, results, hits = plan.evaluate(prepared, None, TODAY)
                self.assertIsNone(status)
                self.assertEqual(results, expected)
                self.assertEqual(len(results[0].terms), 2)
                self.assertEqual(hits, occupation_relevance(header, facts, expected))
            self.assertGreater(prepared.comparison.employer_names.cache_info().hits, 0)
            self.assertGreater(prepared.comparison.industry_labels.cache_info().hits, 0)
            self.assertGreater(prepared.comparison.title_covers.cache_info().hits, 0)
            editions.append(prepared.comparison)
        self.assertIsNot(editions[0].employer_names, editions[1].employer_names)
        for index in range(100):
            editions[0].title_covers("销售", f"销售{index}")
        self.assertLessEqual(editions[0].title_covers.cache_info().currsize, 64)
