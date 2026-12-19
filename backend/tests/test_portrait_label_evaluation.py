import unittest

from tools.evaluate_portrait_labels import evaluate


def records(size):
    rows = []
    for i in range(size):
        rows.append(
            {
                "sha256": f"{i:064x}",
                "adjudicated": True,
                "episodes": {"a": "任职销售，负责家装，运用FB引流", "b": "执行采购"},
                "work": {"a": "负责家装，运用FB引流"},
                "labels": [
                    {
                        "episode": "a",
                        "family": "position",
                        "term": "销售",
                        "quote": "任职销售",
                    },
                    {
                        "episode": "a",
                        "family": "business",
                        "term": "家装",
                        "quote": "负责家装",
                    },
                    {
                        "episode": "a",
                        "family": "skill",
                        "term": "FB",
                        "aliases": ["Facebook"],
                        "critical": True,
                        "quote": "运用FB引流",
                    },
                ],
            }
        )
    return rows


class LabelComparisonTests(unittest.TestCase):
    def test_equal_baselines_and_aliases_are_not_double_counted(self):
        truth, result = records(100), records(100)
        result[0]["labels"].append(result[0]["labels"][2] | {"term": "Facebook"})
        report = evaluate(truth, truth, truth, result)
        self.assertTrue(report["passed"])
        self.assertEqual(report["families"]["skill"]["candidate"]["hits"], 100)

    def test_even_small_single_dimension_regression_fails(self):
        truth, result = records(100), records(100)
        result[0]["labels"][2]["episode"] = "b"
        report = evaluate(truth, truth, truth, result)
        self.assertFalse(report["passed"])
        self.assertEqual(report["quality"]["wrongEpisodeRate"], 1 / 300)
        self.assertIn("skill.recall", report["failures"])
        self.assertIn("skill.precision", report["failures"])
        self.assertIn("criticalMisses", report["failures"])
        self.assertIn("evidenceRate", report["failures"])

    def test_wrong_source_missing_body_and_ambiguous_aliases(self):
        truth, result = records(1), records(1)
        with self.assertRaises(ValueError):
            evaluate(truth, truth, truth, records(2))
        with self.assertRaises(ValueError):
            evaluate(truth, truth, truth, truth + truth)
        result[0]["work"] = {}
        report = evaluate(truth, truth, truth, result)
        self.assertIn("sample_size", report["failures"])
        self.assertIn("workCompleteness", report["failures"])
        truth[0]["labels"].append(
            {"episode": "a", "family": "skill", "term": "Facebook"}
        )
        with self.assertRaises(ValueError):
            evaluate(truth, result, result, result)

    def test_extra_unsupported_terms_cannot_inflate_evidence(self):
        truth, result = records(100), records(100)
        result[0]["labels"].append(
            {
                "episode": "a",
                "family": "business",
                "term": "别墅装修服务",
                "quote": "负责家装",
            }
        )
        report = evaluate(truth, truth, truth, result)
        self.assertIn("business.precision", report["failures"])
        self.assertIn("evidenceRate", report["failures"])
