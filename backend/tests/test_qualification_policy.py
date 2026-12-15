import unittest
from dataclasses import replace

from app.services.recommendation.job_fit import Criterion, manual_criterion
from app.services.recommendation.rule_policy import (
    permits_unknown,
    policy_for,
    unknown_ids,
)
from app.services.recommendation.rules import cached_qualification_is_supported


class PolicyTests(unittest.TestCase):
    stage = Criterion(
        "不接受实习生", True, "不接受实习生", "candidate_stage", requirement_id="13"
    )

    def test_only_independent_explicit_exclusions_allow_unknown(self):
        self.assertTrue(permits_unknown(self.stage))
        for overrides in (
            {"kind": "review"},
            {"kind": "degree"},
            {"required": False},
            {"subject": "仅限实习生"},
            {"subject": "实习生经历优先"},
            {"same_experience": True},
            {"recency_months": 12},
            {"experience_group": "linked"},
            {"options": (self.stage,)},
        ):
            with self.subTest(**overrides):
                self.assertFalse(permits_unknown(replace(self.stage, **overrides)))

    def test_manual_comparison_uses_the_same_closed_exclusions(self):
        for text in ("不接收应届毕业生", "不接受实习生", "理科不考虑"):
            rule = manual_criterion(text, True)
            self.assertTrue(permits_unknown(rule))
            self.assertEqual(policy_for(rule).operator, "exclude")
            self.assertFalse(permits_unknown(manual_criterion(text, False)))
        self.assertFalse(permits_unknown(manual_criterion("必须有实习经历", True)))

    def test_policy_remains_bound_to_executable_rule(self):
        rule = Criterion("熟练使用 Excel", True, "Excel", "skill", level=3, ref="1")
        policy = policy_for(rule)
        self.assertEqual(policy.operator, "minimum_level")
        self.assertEqual(policy.match_mode, "knowledge")
        self.assertEqual(policy.unknown_policy, "require_proof")
        self.assertEqual(
            policy_for(replace(rule, recency_months=6)).evidence_scope, "recent"
        )
        self.assertEqual(
            policy_for(replace(rule, experience_group="g")).match_mode,
            "same_experience",
        )
        missing = replace(rule, kind="review")
        group = replace(rule, kind="group", options=(rule, missing))
        self.assertFalse(policy_for(missing).executable)
        self.assertTrue(policy_for(group).executable)
        self.assertFalse(policy_for(replace(group, operator="all")).executable)

    def test_receipt_cannot_authorize_its_own_exception(self):
        row = {
            "requirementId": "13",
            "state": "unknown",
            "required": True,
            "allowUnknown": True,
            "evidence": [],
        }

        def check(item, criteria):
            return cached_qualification_is_supported(
                {"requirements": [item]}, {"13"}, allowed_unknown=unknown_ids(criteria)
            )

        self.assertTrue(check(row, [self.stage]))
        self.assertFalse(check(row, [replace(self.stage, kind="skill")]))
        self.assertFalse(check(row | {"allowUnknown": False}, [self.stage]))
        for state in ("gap", "partial", "supported"):
            self.assertFalse(check(row | {"state": state}, [self.stage]))
