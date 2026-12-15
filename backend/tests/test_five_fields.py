"""Released jobs, historical rows and edits share the five-field policy."""

import unittest

from app.apps.web.main import app
from app.dao.job.requirements import requirement_uses
from app.services.job.portrait.rules import selection_row
from app.services.recommendation.rules import expected_hard_ids, recommendation_criteria
from tests.test_job_requirement_recompile import sourced


class FiveFieldTests(unittest.TestCase):
    def test_no_manual_check_routes_or_historical_veto(self):
        paths = app.openapi()["paths"]
        self.assertFalse(
            any(path.endswith(("/checks", "/verifications")) for path in paths)
        )
        for kind, text in (
            ("experience", "裸露部位不要有纹身"),
            ("other", "试岗3天"),
            ("candidate_stage", "不接受实习生"),
            ("other", "形象良好"),
            ("experience", "介意美团、橘朵朵、信盟内催等经历"),
        ):
            with self.subTest(text=text):
                row = sourced(
                    kind, text, use_gate=True, verifications={"1.2": ["fail", 2, 1, 2]}
                )
                projected = selection_row(row)
                self.assertEqual(projected["evidence"], row["evidence"])
                self.assertEqual(requirement_uses(row), (False, False, False))
                self.assertFalse(expected_hard_ids([row]))
                self.assertEqual(recommendation_criteria([row]), [])

    def test_confirmable_experience_is_ranked_without_a_veto(self):
        for kind, text in (
            ("experience", "汽车直播"),
            ("work_schedule", "必须接受出差"),
            ("major", "计算机科学"),
            ("role", "门店经理"),
            ("skill", "Python"),
        ):
            row = sourced(
                kind, text, use_gate=True, use_rank=False, project_requirement=True
            )
            with self.subTest(kind=kind):
                self.assertFalse(expected_hard_ids([row]))
                self.assertFalse(requirement_uses(row)[0])
                [rule] = recommendation_criteria([row])
                self.assertEqual(
                    (rule.tier, rule.required, rule.use_rank),
                    ("preferred", False, True),
                )
                self.assertFalse(expected_hard_ids([row | {"tier": "required"}]))

    def test_mixed_groups_cannot_smuggle_a_sixth_dimension(self):
        for operator in ("all", "any"):
            row = sourced(
                "education",
                "本科与汽车直播",
                use_gate=True,
                rule={
                    "operator": operator,
                    "same_experience": False,
                    "terms": [
                        {
                            "kind": "education",
                            "label": "本科",
                            "unit": "degree",
                            "min_value": 3,
                        },
                        {"kind": "experience", "label": "汽车直播"},
                    ],
                },
            )
            self.assertFalse(expected_hard_ids([row]))
            self.assertFalse(requirement_uses(row)[0])
            self.assertFalse(any(r.required for r in recommendation_criteria([row])))
