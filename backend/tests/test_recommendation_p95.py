import unittest

from tools.check_recommendation_p95 import summarize


def event(kind, value, status="ok"):
    return {"type": kind, "live": 99, "elapsed": value, "vectorStatus": status}


class ScreenBudgetTests(unittest.TestCase):
    def test_nearest_rank_and_overlapping_first_switch_with_degradation(self):
        samples = [
            {
                "results": [
                    event("entry", 200),
                    event("switch", i),
                    event("click", 120),
                    event("repeat", 1200),
                ]
            }
            for i in range(1, 21)
        ]
        samples[-1]["results"][1] = event("switch", 999, "partial")
        samples[-2]["results"][1] = event("switch", 500, "unavailable")
        result = summarize(samples)
        self.assertTrue(result["firstNavigationToScreen"]["targetMet"])
        first = result["firstSwitchToScreen"]
        self.assertEqual(first["p95Ms"], 500)
        self.assertTrue(first["withinLimit"])
        self.assertFalse(first["targetMet"])
        self.assertEqual(first["degraded"], 2)
        self.assertEqual(result["allSwitchesToScreen"]["n"], 40)
        samples[-2]["results"][1]["elapsed"] = 501
        self.assertFalse(summarize(samples)["firstSwitchToScreen"]["withinLimit"])

    def test_incomplete_run_is_rejected(self):
        with self.assertRaises(ValueError):
            summarize([{"results": [event("entry", 100), event("repeat", 5)]}])
