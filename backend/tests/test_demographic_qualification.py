import unittest
from datetime import date

from app.services.recommendation.demographic_qualification import (
    PublishedDemographics,
    compare_demographic,
)


class DemographicQualificationTests(unittest.TestCase):
    @staticmethod
    def facts(**values):
        return PublishedDemographics(resume_id=20, record_id=21, revision=3, **values)

    def test_inclusive_age_range_with_exact_and_partial_birth_dates(self):
        today = date(2026, 12, 12)
        for birth, expected in (
            ((1990, 12, 12), "gap"),
            ((1990, 12, 13), "supported"),
            ((1990, 12, None), "unknown"),
            ((1990, None, None), "unknown"),
            ((1991, None, None), "supported"),
            ((2008, 12, 12), "supported"),
            ((2008, 12, 13), "gap"),
            ((2008, 12, None), "unknown"),
            ((1989, None, None), "gap"),
            ((1992, 2, 29), "supported"),
        ):
            with self.subTest(birth=birth):
                year, month, day = birth
                state, _, evidence = compare_demographic(
                    "age_declaration",
                    self.facts(birth_year=year, birth_month=month, birth_day=day),
                    today,
                    minimum=18,
                    maximum=35,
                )
                self.assertEqual(state, expected)
                self.assertEqual(
                    (evidence[0].record_id, evidence[0].revision), ("21", 3)
                )
                self.assertEqual(evidence[0].source_type, "resume_basic")

    def test_missing_invalid_and_future_birth_dates_stay_unknown(self):
        today = date(2026, 12, 12)
        for facts in (
            None,
            self.facts(),
            self.facts(birth_year=2026, birth_month=12, birth_day=13),
            self.facts(birth_year=1991, birth_month=2, birth_day=29),
            self.facts(birth_year=1991, birth_day=1),
        ):
            state, _, evidence = compare_demographic(
                "age_declaration", facts, today, maximum=35
            )
            self.assertEqual((state, evidence), ("unknown", []))

    def test_confirmed_gender_distinguishes_match_mismatch_and_unknown(self):
        for value, expected in (
            (2, "supported"),
            (1, "gap"),
            (3, "unknown"),
            (None, "unknown"),
        ):
            with self.subTest(value=value):
                state, _, evidence = compare_demographic(
                    "gender_declaration",
                    self.facts(gender_code=value),
                    date(2026, 12, 12),
                    gender="女",
                )
                self.assertEqual(state, expected)
                self.assertEqual(bool(evidence), expected != "unknown")
