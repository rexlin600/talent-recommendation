import unittest

from tools.evaluate_recommendation_quality import evaluate


class RecommendationQualityTests(unittest.TestCase):
    def test_live_list_alone_leaves_undisplayed_labels_unobserved(self):
        truth = {
            "jobs": {
                "J": {
                    "A": {"eligibility": "eligible", "suitable": True},
                    "B": {"eligibility": "eligible", "suitable": True},
                    "C": {"eligibility": "unknown", "suitable": None},
                    "D": {"eligibility": "excluded", "suitable": False},
                }
            }
        }
        for shown in (["A"], []):
            with self.subTest(shown=shown):
                result = evaluate(truth, {"jobs": {"J": {"recommended": shown}}})
                counts = result["counts"]
                self.assertEqual(counts["observed"], len(shown))
                self.assertEqual(counts["unobserved_labelled"], 4 - len(shown))
                self.assertEqual(counts["hard_false_excluded"], 0)
                self.assertEqual(counts["eligible_not_shown_observed"], 0)
                self.assertEqual(
                    result["rates"]["labelled_observation_coverage"], len(shown) / 4
                )
        with self.assertRaises(ValueError):
            evaluate(truth, {"jobs": {"J": {"excluded": ["D"]}}})

    def test_unsafe_admission_and_false_exclusion_have_separate_denominators(self):
        truth = {
            "jobs": {
                "J": {
                    "A": {"eligibility": "eligible", "suitable": True},
                    "B": {"eligibility": "excluded", "suitable": False},
                    "C": {"eligibility": "unknown", "suitable": None},
                    "D": {"eligibility": "eligible", "suitable": True},
                }
            }
        }
        run = {
            "jobs": {
                "J": {"recommended": ["B", "E"], "pending": ["C"], "excluded": ["A"]}
            }
        }
        result = evaluate(truth, run)
        self.assertEqual(result["counts"]["noneligible_in_recommended"], 1)
        self.assertEqual(result["rates"]["unsafe_admission_rate"], 1)
        self.assertEqual(result["rates"]["hard_false_exclusion_rate"], 1)
        self.assertEqual(result["rates"]["labelled_observation_coverage"], 0.75)
        self.assertEqual(result["rates"]["top_k_judgment_coverage"], 0.5)

    def test_no_results_do_not_imply_perfect_precision(self):
        truth = {"jobs": {"J": {"A": {"eligibility": "unknown", "suitable": None}}}}
        run = {"jobs": {"J": {"recommended": [], "pending": ["A"], "excluded": []}}}
        result = evaluate(truth, run)
        self.assertIsNone(result["rates"]["precision_at_k_judged"])
        self.assertEqual(result["rates"]["pending_rate"], 1)

    def test_duplicate_candidates_and_wrong_jobs_are_invalid(self):
        truth = {"jobs": {"J": {"A": {"eligibility": "unknown", "suitable": None}}}}
        for run in (
            {"jobs": {"J": {"recommended": ["A"], "pending": ["A"], "excluded": []}}},
            {"jobs": {"K": {"recommended": [], "pending": ["A"], "excluded": []}}},
        ):
            with self.assertRaises(ValueError):
                evaluate(truth, run)

    def test_eligible_not_shown_counts_as_observed_but_is_not_in_precision(self):
        truth = {
            "jobs": {
                "J": {
                    "A": {"eligibility": "eligible", "suitable": True},
                    "B": {"eligibility": "eligible", "suitable": False},
                }
            }
        }
        run = {
            "jobs": {
                "J": {
                    "recommended": ["A"],
                    "pending": [],
                    "excluded": [],
                    "eligible_not_shown": ["B"],
                }
            }
        }
        result = evaluate(truth, run)
        self.assertEqual(result["rates"]["precision_at_k_judged"], 1)
        self.assertEqual(result["rates"]["top_k_fill_rate"], 0.1)
        self.assertEqual(result["rates"]["labelled_observation_coverage"], 1)
        self.assertEqual(result["counts"]["eligible_not_shown_observed"], 1)
