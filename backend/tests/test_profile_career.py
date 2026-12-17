import unittest
from datetime import date
from decimal import Decimal

from app.common.util.work_duration import ongoing_confirmed_ym
from app.services.talent.profile.career import career_metrics


def role(key, company, start, end, title="工程师", **values):
    return {
        "id": key,
        "resume_id": 1,
        "company_name": company,
        "position_title": title,
        "start_date": start,
        "end_date": end,
        "start_precision": 2,
        "end_precision": 2,
    } | values


def assess(rows, actions=(), archived_months=None):
    return career_metrics(
        {
            "primary_resume_id": 1,
            "facts": {
                "resume_work_experience": rows,
                "resume_basic": [
                    {"resume_id": 1, "total_work_months": archived_months}
                ],
            },
        },
        {
            "feature_groups": [
                {
                    "key": "management",
                    "items": [
                        {
                            "basis": "people_management",
                            "value": value,
                            "evidence": [
                                {
                                    "source_type": "resume_work_experience",
                                    "source_resume_id": 1,
                                    "source_record_id": i,
                                }
                            ],
                        }
                        for i, value in actions
                    ],
                }
            ]
        },
        date(2025, 1, 31),
    )


class CareerMetricTests(unittest.TestCase):
    def test_rebuilding_an_old_portrait_never_advances_work(self):
        current = role(3, "乙", "2024-01-01", None, is_ongoing=1, end_precision=None)
        rows = [
            role(1, "甲", "2021-01-01", "2022-12-01"),
            role(2, "乙", "2024-02-01", "2024-04-01"),
            current,
        ]
        frozen = {
            "primary_resume_id": 1,
            "work_confirmed_on": "2024-06-30",
            "facts": {"resume_work_experience": rows},
        }
        self.assertEqual(ongoing_confirmed_ym(frozen), 202406)
        for day in (date(2024, 6, 30), date(2030, 6, 30)):
            self.assertEqual(career_metrics(frozen, {}, day)["total_work_months"], 30)
        frozen["work_confirmed_on"] = "2025-06-30"
        self.assertEqual(
            career_metrics(frozen, {}, date(2030, 6, 30))["total_work_months"], 42
        )
        current.update(end_date="2024-06-01", end_precision=2, is_ongoing=0)
        self.assertIsNone(ongoing_confirmed_ym(frozen))
        self.assertEqual(
            career_metrics(frozen, {}, date(2030, 6, 30))["total_work_months"], 30
        )

    def test_internal_moves_parallel_management_and_return_to_former_employer(self):
        rows = [
            role(1, "甲", "2019-01-01", "2019-12-01"),
            role(2, "甲", "2019-07-01", "2020-12-01"),
            role(3, "乙", "2021-01-01", "2021-12-01"),
            role(4, "甲", "2022-01-01", "2023-12-01", "高级工程师"),
        ]
        result = assess(
            rows, [(1, "管理5名工程师"), (2, "负责研发团队的日常管理"), (4, "指导新人")]
        )
        self.assertEqual(
            result,
            {
                "seniority_level": 3,
                "total_work_months": 60,
                "total_work_basis": "MERGED_PERIODS",
                "management_months": 24,
                "avg_tenure_months": 20,
                "job_change_count": 2,
            },
        )

    def test_concurrent_employers_and_unknown_dates_do_not_imply_a_job_change(self):
        rows = [
            role(1, "甲", "2023-01-01", "2023-06-01"),
            role(2, "乙", "2023-02-01", "2023-06-01"),
        ]
        result = assess(rows)
        self.assertIsNone(result["job_change_count"])
        self.assertIsNone(result["management_months"])
        self.assertEqual(result["avg_tenure_months"], Decimal("5.5"))
        self.assertEqual(result["total_work_months"], 6)
        self.assertIsNone(
            assess([rows[0] | {"start_precision": 1}])["avg_tenure_months"]
        )

    def test_same_month_handover_between_two_ordered_appointments_counts(self):
        rows = [
            role(1, "甲", "2021-10-01", "2022-06-01"),
            role(2, "乙", "2022-06-01", "2023-01-01"),
            role(3, "丙", "2023-02-01", None, is_ongoing=1),
        ]
        self.assertEqual(assess(rows)["job_change_count"], 2)

    def test_same_month_with_proven_or_indeterminate_overlap_is_not_a_handover(self):
        first = role(1, "甲", "2022-01-01", "2022-06-15", end_precision=3)
        second = role(2, "乙", "2022-06-10", "2023-01-01", start_precision=3)
        self.assertIsNone(assess([first, second])["job_change_count"])
        self.assertEqual(
            assess([first, second | {"start_date": "2022-06-15"}])["job_change_count"],
            1,
        )
        self.assertIsNone(
            assess([first | {"start_date": "2022-06-01"}, second])["job_change_count"]
        )
        still_employed = first | {
            "end_date": None,
            "end_precision": None,
            "is_ongoing": 1,
        }
        this_month = second | {
            "start_date": "2025-01-01",
            "end_date": None,
            "is_ongoing": 1,
        }
        self.assertIsNone(assess([still_employed, this_month])["job_change_count"])

    def test_one_dated_ongoing_role_and_undated_management(self):
        row = role(1, "甲", "2024-02-01", None, is_ongoing=1)
        actions = [(1, "直接下属5人")]
        self.assertEqual(
            assess([row], actions),
            {
                "seniority_level": 5,
                "management_months": 12,
                "avg_tenure_months": 12,
                "total_work_months": 12,
                "total_work_basis": "MERGED_PERIODS",
                "job_change_count": 0,
            },
        )
        self.assertIsNone(
            assess([row | {"start_date": None}], actions)["management_months"]
        )

    def test_primary_archive_fallback_preserves_months_without_inventing_dates(self):
        partial = role(1, "甲", "2024-01-01", None)
        result = assess([partial], archived_months=17)
        self.assertEqual(result["total_work_months"], 17)
        self.assertEqual(result["total_work_basis"], "RESUME_ARCHIVE")
        self.assertIsNone(assess([partial])["total_work_basis"])
