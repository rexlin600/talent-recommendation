"""A reusable facts edition must preserve exact original quotes and their order."""

import unittest
from dataclasses import replace
from unittest.mock import patch

from app.services.recommendation import relevance
from app.services.recommendation.compiled_match import MatchPlan, prepare_facts, warm
from app.services.recommendation.job_fit import Criterion, compare_criteria
from tests.test_compiled_match import JOB, ROLE, SQL, TODAY, person, skill
from tests.test_recommendation_experience_proof import work
from tests.test_recommendation_practice import target


class PreparedClausesTests(unittest.TestCase):
    def test_same_clauses_for_ranking_and_relevance_across_jobs(self):
        candidate = person(
            work(
                1, responsibilities="客户负责配送，负责产品销售。本人负责会员卡销售。"
            ),
            work(2, responsibilities="负责门店拜访，负责会员卡销售。"),
        )
        rules = [replace(ROLE, related_role=True)]
        expected = compare_criteria(candidate, rules, 12, TODAY, strict=True)
        headers = (JOB, target("销售岗", "门店拜访"))
        hits = [
            relevance.occupation_relevance(header, candidate, expected)
            for header in headers
        ]
        prepared = prepare_facts(candidate, relevance.practice_projection(candidate))
        with patch.object(
            relevance, "evidence_clauses", wraps=relevance.evidence_clauses
        ) as split:
            warm(prepared)
            self.assertEqual(split.call_count, 2)
            for header, references in zip(headers, hits, strict=True):
                result = MatchPlan(header, rules, set()).evaluate(prepared, None, TODAY)
                self.assertEqual(result, (None, expected, references))
            self.assertEqual(split.call_count, 2)
        self.assertEqual(expected[0].evidence[0].record_id, "1")
        self.assertIn("会员卡销售", expected[0].evidence[0].snippet)

    def test_duplicate_locator_and_identical_profile_key_in_other_edition(self):
        person_a = person(work(1, activity="会员卡销售"), work(1, activity="商品配送"))
        person_b = person(work(1, activity="协助其他同事办理报表"))
        a, b = [
            prepare_facts(p, relevance.practice_projection(p))
            for p in (person_a, person_b)
        ]
        warm(a)
        warm(b)
        for header in (JOB, target("配送岗")):
            expected = relevance.occupation_relevance(header, person_a, [])
            self.assertTrue(expected)
            plan = MatchPlan(header, [], set())
            self.assertEqual(plan.evaluate(a, None, TODAY)[2], expected)
            self.assertEqual(plan.evaluate(b, None, TODAY)[0], "occupation")
        other = person_b.occupational_facts.experiences[0]
        self.assertEqual(
            a.comparison.clauses.read(other), tuple(relevance.evidence_clauses(other))
        )

    def test_stale_projection_never_replaces_original_text(self):
        stale = relevance.practice_projection(person(work(activity="会员卡销售")))
        candidate = person(work(activity="培训材料中列举客户拜访"))
        packet = prepare_facts(candidate, stale)
        warm(packet)
        self.assertEqual(
            MatchPlan(JOB, [], set()).evaluate(packet, None, TODAY)[0], "occupation"
        )

    def test_sector_duration_and_skill_levels_are_evaluated_per_rule(self):
        episode = work(
            role="销售", responsibilities="负责门店拜访。负责快消品销售工作。"
        )
        sector = Criterion(
            "快消品经验",
            False,
            "快消品经验",
            "experience",
            tier="preferred",
            requirement_id="7",
        )
        scope = Criterion(
            "门店拜访", False, "门店拜访", "function", tier="tag", requirement_id="8"
        )
        candidate = person(episode, skills=[skill("熟练")])
        packet = prepare_facts(candidate)
        warm(packet)
        for threshold, months in ((3, None), (5, 48), (3, None)):
            rules = [
                replace(SQL, level=threshold),
                replace(sector, months_threshold=months),
                scope,
            ]
            expected = compare_criteria(candidate, rules, 12, TODAY, strict=True)
            actual = MatchPlan(JOB, rules, set()).evaluate(packet, None, TODAY)[1]
            self.assertEqual(actual, expected)
            self.assertEqual(actual[0].state == "supported", threshold == 3)
