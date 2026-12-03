import unittest
from datetime import datetime

from app.models.talent.profile_versioning import DIMENSION_TABLES
from app.services.talent.profile_dimensions import PROJECT, WORK, generate_dimension
from app.services.talent.profile_findings import summarize

AS_OF = datetime(2024, 12, 15)


def job(ident, company, start, end, **more):
    return {
        "id": ident,
        "resume_id": 1,
        "company_name": company,
        "position_title": "经理",
        "start_date": start,
        "end_date": end,
        "start_precision": 2,
        "end_precision": 2,
    } | more


def assess(rows=(), *, projects=(), knowledge=None, assessed=AS_OF):
    frozen = {
        "primary_resume_id": 1,
        "facts": {WORK: rows, PROJECT: projects},
        "knowledge": knowledge or {},
    }
    dimensions = {
        key: generate_dimension(key, frozen, assessed) for key in DIMENSION_TABLES
    }
    published = summarize(frozen, dimensions, assessed)["risk_assessment"]
    assert published["assessed_on"] == assessed.date().isoformat()
    return {check["key"]: check for check in published["checks"]}


class CareerRiskTests(unittest.TestCase):
    def test_gaps_are_complete_uncovered_months_and_recompute_on_adoption(self):
        first = job(1, "A", "2023-01-01", "2024-03-01")
        second = job(2, "B", "2024-10-01", "2024-12-01")
        six = assess([first, second])["employment_gap"]
        self.assertEqual(six["status"], "triggered")
        self.assertIn("6 个完整", six["items"][0]["detail"])
        self.assertEqual(
            [r["source_record_id"] for r in six["items"][0]["evidence"]], [1, 2]
        )
        five = assess([first, second | {"start_date": "2024-09-01"}])
        self.assertEqual(five["employment_gap"]["status"], "not_triggered")
        filler = job(
            3,
            "C",
            "2024-06-30",
            "2024-06-30",
            resume_id=2,
            start_precision=3,
            end_precision=3,
            supplement_id=5,
        )
        self.assertEqual(
            assess([first, second, filler])["employment_gap"]["status"], "not_triggered"
        )
        self.assertEqual(
            assess([first, second, filler | {"supplement_id": None}])["employment_gap"][
                "status"
            ],
            "triggered",
        )

    def test_lower_bound_unknown_coverage_and_future_starts(self):
        first = job(1, "A", "2022-01-01", "2023-01-01", end_precision=1)
        current = job(2, "B", "2024-07-01", None, is_ongoing=1)
        self.assertIn(
            "6 个完整", assess([first, current])["employment_gap"]["items"][0]["detail"]
        )
        unknown = job(3, "C", None, "2024-07-01")
        self.assertEqual(
            assess([first, current, unknown])["employment_gap"]["status"],
            "insufficient",
        )
        future = job(2, "B", "2025-01-01", "2025-07-01")
        self.assertFalse(assess([first, future])["employment_gap"]["items"])
        self.assertTrue(all(c["status"] == "insufficient" for c in assess().values()))

    def test_reconciles_date_precision_same_appointment_and_parallel_contracts(self):
        base = job(1, "A", "2021-09-01", "2023-05-01")
        alternative = base | {"id": 2, "resume_id": 2, "supplement_id": 10}
        compatible = alternative | {"start_date": "2021-01-01", "start_precision": 1}
        self.assertFalse(assess([base, compatible])["date_conflict"]["items"])
        mismatch = alternative | {"start_date": "2022-09-01"}
        different_contract = mismatch | {"employment_type": 2}
        self.assertFalse(
            assess([base | {"employment_type": 1}, different_contract])[
                "date_conflict"
            ]["items"]
        )
        rehire = job(3, "A", "2023-09-01", "2024-01-01", resume_id=2, supplement_id=10)
        self.assertFalse(assess([base, rehire])["date_conflict"]["items"])
        conflicts = assess(
            [base, mismatch], projects=[job(4, "P", "2024-09-01", "2024-02-01")]
        )["date_conflict"]
        self.assertEqual(
            {f["code"] for f in conflicts["items"]},
            {"APPOINTMENT_DATE_CONFLICT", "PERIOD_ORDER"},
        )

    def test_rolling_windows_cover_prior_and_parallel_appointments(self):
        first = job(1, "A", "2023-10-01", "2024-02-01", employment_type=1)
        second = job(2, "B", "2024-03-01", None, is_ongoing=1, employment_type=2)
        out = assess([first, second])["frequent_moves"]["items"][0]
        self.assertIn("2024-01 至 2024-12 有 2 段", out["title"])
        self.assertIn("兼职", out["detail"])
        self.assertNotIn("有并行", out["detail"])
        parallel = assess([first | {"end_date": "2024-12-01"}, second])[
            "frequent_moves"
        ]
        self.assertEqual(parallel["status"], "triggered")
        self.assertIn("并行任职", parallel["items"][0]["detail"])
        old = job(3, "C", "2022-01-01", "2023-01-01")
        later = job(4, "D", "2024-01-01", "2024-10-01")
        self.assertEqual(
            assess([old, later])["frequent_moves"]["status"], "not_triggered"
        )

    def test_promotions_projects_duplicate_resumes_and_rehires(self):
        first = job(1, "A", "2023-10-01", "2024-02-01")
        promoted = job(2, "A", "2024-03-01", "2024-12-01", position_title="总监")
        duplicate = first | {"id": 3, "resume_id": 2, "supplement_id": 7}
        self.assertEqual(
            assess(
                [first, promoted, duplicate],
                projects=[job(4, "客户", "2024-05-01", "2024-09-01")],
            )["frequent_moves"]["status"],
            "not_triggered",
        )
        rehire = promoted | {"start_date": "2024-06-01"}
        self.assertEqual(
            assess([first, rehire])["frequent_moves"]["status"], "triggered"
        )

    def test_industry_lanes_compare_only_same_level_and_have_customer_context(self):
        sectors = ["乳品", "软件", "零售", "医疗", "汽车", "银行"]
        kb = {
            "industry": {
                s: {"id": i, "label": s, "reference": s, "level_no": 1}
                for i, s in enumerate(sectors)
            },
            "company": {
                str(i): {
                    "id": i,
                    "label": s,
                    "reference": str(i),
                    "industry_json": [sectors[i - 1]],
                }
                for i, s in ((1, "A"), (2, "B"))
            },
            "career_industry_terms": {s: s for s in sectors},
        }
        first = job(
            1,
            "A",
            "2022-01-01",
            "2023-04-01",
            company_id=1,
            responsibilities="负责零售业务。服务汽车行业客户。",
        )
        second = job(
            2,
            "B",
            "2023-05-01",
            "2024-02-01",
            company_id=2,
            responsibilities="负责医疗业务。服务银行客户。",
        )
        result = assess([first, second], knowledge=kb)["industry_change"]
        self.assertEqual(
            {i["code"] for i in result["items"]},
            {"EMPLOYER_INDUSTRY_CHANGE", "BUSINESS_INDUSTRY_CHANGE"},
        )
        self.assertEqual(
            [i["code"] for i in result["context_items"]], ["CLIENT_INDUSTRY_CHANGE"]
        )
        kb["industry"]["软件"]["level_no"] = 2
        result = assess([first, second], knowledge=kb)["industry_change"]
        self.assertEqual(
            [i["code"] for i in result["items"]], ["BUSINESS_INDUSTRY_CHANGE"]
        )
        clients = [
            first | {"company_id": None, "responsibilities": "面向汽车客户。"},
            second | {"company_id": None, "responsibilities": "负责银行客户。"},
        ]
        result = assess(clients, knowledge=kb)["industry_change"]
        self.assertNotEqual(result["status"], "triggered")
        self.assertEqual(len(result["context_items"]), 1)
        same_period = [clients[0], clients[1] | {"start_date": "2022-02-01"}]
        self.assertEqual(
            assess(same_period, knowledge=kb)["industry_change"]["context_items"], []
        )

    def test_single_bound_proves_overlap_only_in_its_own_window(self):
        later = job(2, "B", "2024-07-01", "2024-11-01")
        for start, end in (("2024-06-01", None), (None, "2024-06-01")):
            with self.subTest(start=start, end=end):
                row = job(1, "A", start, end)
                checks = assess([row, later])
                self.assertIn(
                    "评估月窗口", checks["frequent_moves"]["items"][0]["title"]
                )
                self.assertEqual(checks["employment_gap"]["status"], "insufficient")
        distant_start = job(1, "A", "2018-06-01", None)
        result = assess([distant_start, later])["frequent_moves"]
        self.assertEqual(result["status"], "insufficient")
        self.assertFalse(result["items"])

    def test_current_window_and_a_stronger_historical_window_both_visible(self):
        jobs = [
            job(1, "A", "2020-01-01", "2020-03-01"),
            job(2, "B", "2020-04-01", "2020-06-01"),
            job(3, "C", "2020-07-01", "2020-09-01"),
            job(4, "D", "2024-01-01", "2024-03-01"),
            job(5, "E", "2024-11-01", "2024-12-01"),
        ]
        now, historic = assess(jobs)["frequent_moves"]["items"]
        self.assertIn("评估月窗口", now["title"])
        self.assertIn("2 段", now["title"])
        self.assertIn("历史窗口", historic["title"])
        self.assertIn("3 段", historic["title"])

    def test_old_inverted_dates_do_not_hide_independent_gaps(self):
        jobs = [
            job(1, "A", "2000-09-01", "2000-03-01"),
            job(2, "B", "2023-01-01", "2024-01-01"),
            job(3, "C", "2024-08-01", "2024-10-01"),
        ]
        gap = assess(jobs)["employment_gap"]
        self.assertIn("2024-02 至 2024-07", gap["items"][0]["title"])
        jobs[0] = job(1, "A", "2024-06-01", "2024-02-01")
        self.assertFalse(assess(jobs)["employment_gap"]["items"])

    def test_unclassified_role_leaves_untested_industry_path(self):
        kb = {
            "industry": {
                "零售": {"id": 1, "label": "零售", "reference": "零售", "level_no": 1}
            },
            "career_industry_terms": {"零售": "零售"},
        }
        jobs = [
            job(1, "A", "2021-01-01", "2021-12-01", responsibilities="负责零售业务"),
            job(2, "B", "2022-01-01", "2022-12-01", responsibilities="负责零售业务"),
        ]
        self.assertEqual(
            assess(jobs, knowledge=kb)["industry_change"]["status"], "not_triggered"
        )
        jobs.append(job(3, "C", "2023-01-01", "2023-12-01"))
        self.assertEqual(
            assess(jobs, knowledge=kb)["industry_change"]["status"], "insufficient"
        )

    def test_ongoing_and_separate_full_date_contracts(self):
        first = job(1, "A", "2024-01-01", None, is_ongoing=1, start_precision=1)
        second = job(2, "B", "2024-03-01", None, is_ongoing=1)
        result = assess([first, second], assessed=datetime(2024, 5, 15))[
            "frequent_moves"
        ]
        self.assertTrue(result["items"])
        self.assertIn("并行", result["items"][0]["detail"])
        first = job(
            1, "A", "2023-08-09", "2024-01-02", start_precision=3, end_precision=3
        )
        second = job(
            2,
            "A",
            "2024-02-29",
            None,
            start_precision=3,
            is_ongoing=1,
            responsibilities="离职后重新入职，另签项目合同。",
        )
        self.assertIn(
            "2 段", assess([first, second])["frequent_moves"]["items"][0]["title"]
        )

    def test_historical_ongoing_and_nonpersonal_industry_phrases(self):
        historic = job(
            1, "A", "2016-01-01", None, resume_id=2, supplement_id=8, is_ongoing=1
        )
        current = job(2, "B", "2024-06-01", None, is_ongoing=1)
        self.assertFalse(assess([historic, current])["frequent_moves"]["items"])
        from app.common.util.project_industry_context import career_industry_contexts

        for quote in (
            "团队负责医疗业务。",
            "未负责医疗行业运营。",
            "岗位要求：负责医疗业务。",
        ):
            self.assertEqual(
                list(career_industry_contexts({"responsibilities": quote})), []
            )
        self.assertEqual(
            list(career_industry_contexts({"project_content": "负责医疗业务。"})), []
        )
        self.assertEqual(
            list(career_industry_contexts({"project_content": "本人负责医疗业务。"})),
            [("business", "本人负责医疗业务", "医疗")],
        )
