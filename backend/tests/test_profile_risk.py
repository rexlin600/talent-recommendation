import unittest
from datetime import datetime

from sqlalchemy import create_engine

from app.common.constants.talent_constants import DIMENSION_KEYS
from app.dao.talent_profile import _knowledge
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


def assess(rows=(), *, projects=(), intents=(), knowledge=None, assessed=AS_OF):
    frozen = {
        "primary_resume_id": 1,
        "facts": {WORK: rows, PROJECT: projects, "resume_intent": intents},
        "knowledge": knowledge or {},
    }
    dimensions = {
        key: generate_dimension(key, frozen, assessed) for key in DIMENSION_KEYS
    }
    published = summarize(frozen, dimensions, assessed)["risk_assessment"]
    assert published["assessed_on"] == assessed.date().isoformat()
    return {check["key"]: check for check in published["checks"]}


class CareerRiskTests(unittest.TestCase):
    def test_snapshot_includes_enabled_ancestor_and_canonical_families(self):
        engine = create_engine("sqlite://")
        self.addCleanup(engine.dispose)
        with engine.begin() as connection:
            connection.exec_driver_sql(
                "CREATE TABLE kb_position (id INTEGER, concept_code TEXT, concept_name TEXT, "
                "state INTEGER,is_deleted INTEGER,level_no INTEGER,parent_code TEXT,standard_code TEXT)"
            )
            connection.exec_driver_sql(
                "INSERT INTO kb_position VALUES (1,'F','财务',1,0,1,NULL,NULL),"
                "(2,'R','会计',1,0,2,'F',NULL),(3,'A','别名',1,0,2,'X','R'),"
                "(4,'X','已停用',2,0,1,NULL,NULL)"
            )
            frozen = _knowledge(
                connection, {"resume_intent": [{"expected_position_concept_code": "A"}]}
            )
            self.assertEqual(set(frozen["position"]), {"A", "R", "F"})
            self.assertEqual(frozen["position"]["R"]["parent_code"], "F")
            self.assertEqual(frozen["position"]["A"]["standard_code"], "R")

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

    def test_disputed_appointments_may_cover_but_cannot_establish_a_gap(self):
        first = job(1, "甲", "2020-01-01", "2022-01-01")
        second = first | {
            "id": 2,
            "resume_id": 2,
            "supplement_id": 14,
            "end_date": "2023-01-01",
        }
        last = job(3, "乙", "2024-02-01", "2024-11-01")
        checks = assess([first, second, last])
        self.assertEqual(checks["date_conflict"]["status"], "triggered")
        self.assertEqual(checks["employment_gap"]["status"], "insufficient")
        year_only = [
            first | {"start_precision": 1},
            second | {"start_precision": 1},
            last,
        ]
        self.assertFalse(assess(year_only)["date_conflict"]["items"])
        self.assertFalse(assess(year_only)["employment_gap"]["items"])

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

    def test_short_full_time_departures_require_two_confirmed_employer_handoffs(self):
        first = job(1, "甲公司", "2023-06-01", "2023-11-01", employment_type=1)
        second = job(2, "乙公司", "2023-12-01", "2024-07-01", employment_type=1)
        third = job(3, "丙公司", "2024-08-01", None, is_ongoing=1, employment_type=1)
        all_jobs = [first, second, third]
        check = assess(all_jobs)["frequent_moves"]
        (item,) = check["items"]
        self.assertEqual(
            (check["label"], item["code"]), ("频繁跳槽", "CONFIRMED_SHORT_TENURES")
        )
        self.assertIn("2 段", item["title"])
        self.assertEqual([r["source_record_id"] for r in item["evidence"]], [1, 2, 3])
        for rows in (
            [first, second],
            [
                first | {"start_date": "2022-12-01"},
                second,
                third,
            ],  # exactly twelve months
            [first | {"end_date": "2023-08-01"}, second, third],  # no adjacent handover
            [first, second | {"employment_type": 2}, third],
            [first, second | {"employment_type": 3}, third],
            [first, second | {"employment_type": None}, third],
            [first, second | {"start_date": None}, third],
            [
                first,
                second | {"end_date": "2024-08-01"},
                third,
            ],  # ambiguous boundary month
            [first, second, third | {"company_name": "乙公司上海事业部"}],
            [first, second | {"company_name": "甲公司"}, third],  # internal move
            [first, second, third | {"start_date": "2025-08-01"}],
            [
                *all_jobs,
                job(5, "兼任机构", "2024-02-01", "2024-09-01", employment_type=1),
            ],
        ):
            with self.subTest(rows=rows):
                self.assertFalse(assess(rows)["frequent_moves"]["items"])
        duplicate = first | {"id": 8, "resume_id": 2, "supplement_id": 7}
        part_time = job(9, "兼职机构", "2023-06-01", "2024-09-01", employment_type=2)
        self.assertEqual(
            len(assess([*all_jobs, duplicate, part_time])["frequent_moves"]["items"]), 1
        )

    def test_only_guaranteed_parallel_full_time_employment_is_a_time_conflict(self):
        a = job(1, "甲公司", "2024-01-01", "2024-06-01", employment_type=1)
        b = job(2, "乙公司", "2024-04-01", "2024-09-01", employment_type=1)
        checks = assess([a, b])
        (item,) = checks["date_conflict"]["items"]
        self.assertEqual(item["code"], "OVERLAPPING_FULL_TIME")
        self.assertIn("2024-04-30 至 2024-06-01", item["detail"])
        self.assertEqual(len(item["evidence"]), 2)
        self.assertFalse(checks["frequent_moves"]["items"])
        for row in (
            b | {"start_date": "2024-06-01"},
            b | {"start_precision": 1},
            b | {"employment_type": 2},
            b | {"employment_type": 3},
            b | {"employment_type": None},
            b | {"company_name": "甲公司"},
            b | {"resume_id": 2, "supplement_id": 1, "end_date": None, "is_ongoing": 1},
        ):
            with self.subTest(row=row):
                self.assertFalse(assess([a, row])["date_conflict"]["items"])
        self.assertFalse(assess([a], projects=[b])["date_conflict"]["items"])

    def test_target_risk_uses_active_top_level_families_and_only_a_confirmed_primary_target(
        self,
    ):
        def term(code, name, parent=None, standard=None):
            return {
                "reference": code,
                "label": name,
                "level_no": 2 if parent else 1,
                "parent_code": parent,
                "standard_code": standard,
            }

        kb = {
            "position": {
                "finance": term("finance", "财务"),
                "media": term("media", "新媒体"),
                "other": term("other", "其他"),
                "accountant": term("accountant", "会计", "finance"),
                "audit": term("audit", "审计", "finance"),
                "editor": term("editor", "内容运营", "media"),
                "channel": term("channel", "渠道别名", "other", "audit"),
            },
            "industry": {
                "bank": term("bank", "银行"),
                "retail": term("retail", "零售"),
            },
        }
        present = job(
            1,
            "甲公司",
            "2022-03-01",
            None,
            is_ongoing=1,
            position_title="会计",
            position_concept_code="accountant",
            industry_name="银行",
            industry_concept_code="bank",
        )
        earlier = job(
            2,
            "乙公司",
            "2017-03-01",
            "2020-04-01",
            position_concept_code="editor",
            industry_concept_code="retail",
        )
        intent = {
            "id": 7,
            "resume_id": 1,
            "is_primary": 1,
            "expected_title": "内容运营",
            "expected_position_concept_code": "editor",
            "expected_industry": "零售",
            "expected_industry_concept_code": "retail",
        }

        def compare(target, rows=(earlier, present), catalogs=kb):
            return assess(rows, intents=target, knowledge=catalogs)["industry_change"]

        check = compare([intent])
        self.assertEqual(check["label"], "跨行/跨岗")
        self.assertEqual(
            {i["code"] for i in check["items"]},
            {"ROLE_TARGET_MISMATCH", "INDUSTRY_TARGET_MISMATCH"},
        )
        self.assertTrue(
            all(
                any(r["source_type"] == "resume_intent" for r in item["evidence"])
                for item in check["items"]
            )
        )
        self.assertFalse(
            compare(
                [
                    intent
                    | {
                        "expected_position_concept_code": "channel",
                        "expected_industry_concept_code": "bank",
                    }
                ]
            )["items"]
        )
        for excluded in (
            [],
            [intent | {"is_primary": 0}],
            [intent | {"resume_id": 2}],
            [intent, intent | {"id": 8}],
        ):
            self.assertEqual(compare(excluded)["status"], "insufficient")
        self.assertEqual(
            compare(
                [intent], rows=[present, present | {"id": 3, "company_name": "乙公司"}]
            )["status"],
            "insufficient",
        )
        self.assertEqual(compare([intent], catalogs={})["status"], "insufficient")
        cyclic = {
            "position": {
                "accountant": term("accountant", "会计", "accountant"),
                "editor": kb["position"]["editor"],
            }
        }
        self.assertEqual(compare([intent], catalogs=cyclic)["status"], "insufficient")
        # A project for a banking client does not establish the candidate's career industry.
        client = present | {
            "industry_name": None,
            "industry_concept_code": None,
            "responsibilities": "服务银行客户",
        }
        self.assertFalse(
            compare(
                [intent | {"expected_position_concept_code": None}],
                rows=[client],
                catalogs=kb | {"career_industry_terms": {"银行": "bank"}},
            )["items"]
        )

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
