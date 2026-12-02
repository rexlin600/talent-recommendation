import unittest
from datetime import date

from app.common.util.resume_profile_util import derive_resume_work_duration
from app.schemas.resume.profile import Basic, ResumeProfile, Work


class ResumeWorkDurationTests(unittest.TestCase):
    as_of = date(2025, 5, 15)

    def derive(self, *work, basic=None):
        profile = ResumeProfile(basic=basic or Basic(), work=list(work))
        return derive_resume_work_duration(profile, self.as_of).basic

    def test_combines_overlaps_and_uses_period_end_for_imprecise_dates(self):
        values = self.derive(
            Work(
                start_date=date(2019, 11, 1),
                start_precision=2,
                end_date=date(2020, 2, 1),
                end_precision=2,
            ),
            Work(
                start_date=date(2020, 1, 1),
                start_precision=2,
                end_date=date(2020, 3, 1),
                end_precision=2,
            ),
            Work(
                start_date=date(2022, 1, 1),
                start_precision=1,
                end_date=date(2022, 1, 1),
                end_precision=1,
            ),
        )
        self.assertEqual(values.work_start_year, 2019)
        self.assertEqual(values.work_start_month, 11)
        self.assertIs(values.work_start_year_inferred, True)
        self.assertEqual(values.total_work_months, 17)

    def test_counts_whole_months_through_today_and_caps_future_ends(self):
        ongoing = Work(
            start_date=date(2025, 1, 16),
            start_precision=3,
            is_ongoing=True,
        )
        scheduled_end = Work(
            start_date=date(2025, 1, 16),
            start_precision=3,
            end_date=date(2025, 12, 1),
            end_precision=2,
        )
        self.assertEqual(self.derive(ongoing).total_work_months, 4)
        self.assertEqual(self.derive(scheduled_end).total_work_months, 4)
        self.assertEqual(
            self.derive(
                Work(start_date=date(2025, 5, 1), start_precision=2, is_ongoing=True)
            ).total_work_months,
            0,
        )

    def test_unknown_end_contributes_only_start_year(self):
        values = self.derive(
            Work(start_date=date(2021, 3, 1), start_precision=2),
            Work(start_date=date(2026, 1, 1), start_precision=1, is_ongoing=True),
            basic=Basic(total_work_months=240),
        )
        self.assertEqual(values.work_start_year, 2021)
        self.assertEqual(values.work_start_month, 3)
        self.assertIsNone(values.total_work_months)
        empty = self.derive()
        self.assertIsNone(empty.work_start_year)
        self.assertIsNone(empty.work_start_month)
        self.assertIsNone(empty.work_start_year_inferred)
        self.assertIsNone(empty.total_work_months)

    def test_recomputes_inferred_start_but_keeps_valid_explicit_start(self):
        work = Work(start_date=date(2021, 6, 1), start_precision=2, is_ongoing=True)
        inferred = self.derive(
            work, basic=Basic(work_start_year=2019, work_start_year_inferred=True)
        )
        self.assertEqual(inferred.work_start_year, 2021)
        self.assertEqual(inferred.work_start_month, 6)
        self.assertIs(inferred.work_start_year_inferred, True)
        explicit = self.derive(work, basic=Basic(work_start_year=2019))
        self.assertEqual(explicit.work_start_year, 2019)
        self.assertEqual(explicit.work_start_month, 1)
        self.assertIs(explicit.work_start_year_inferred, False)
        self.assertEqual(
            self.derive(work, basic=Basic(work_start_year=2026)).work_start_year,
            2021,
        )

    def test_earliest_known_month_wins_and_a_matching_explicit_month_keeps_provenance(
        self,
    ):
        work = Work(start_date=date(2021, 6, 11), start_precision=3, is_ongoing=True)
        for explicit_month, expected_month, inferred in (
            (5, 5, False),
            (6, 6, False),
            (7, 6, True),
        ):
            with self.subTest(explicit_month=explicit_month):
                values = self.derive(
                    work,
                    basic=Basic(work_start_year=2021, work_start_month=explicit_month),
                )
                self.assertEqual(values.work_start_month, expected_month)
                self.assertIs(values.work_start_year_inferred, inferred)


if __name__ == "__main__":
    unittest.main()
