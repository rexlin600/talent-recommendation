import json
import unittest
from datetime import time
from decimal import Decimal

from app.common.enums.job_enums import JobQualityStatus
from app.services.job.mapping import JobMappingError, map_job_document
from app.services.job.parsing import JobDocument


def candidate(field, segment, quote, value=None):
    return {
        "field": field,
        "segment": segment,
        "quote": quote,
        "value": quote if value is None else value,
    }


def provider_for(*candidates, summary=None):
    def generate(_instruction, payload):
        assert json.loads(payload)["segments"]
        return json.dumps(
            {"candidates": candidates, "duty_summary": summary}, ensure_ascii=False
        ), False

    return generate


class JobMappingTests(unittest.TestCase):
    def test_freeform_facts_use_backend_types_with_precise_evidence(self):
        raw = (
            "诚聘现场仓储主管。\n本轮还差两位。\n转正后月薪人民币10K–12K。\n"
            "周一至周五上班09:00–18:00。\n试岗两天。\n入职需要携带毕业证原件。\n"
            "第一轮视频面试，当天反馈。\n负责维护台账。\n负责培训库区同事。"
        )
        result = map_job_document(
            JobDocument(raw, locator={"format": "pdf"}, pages=((1, 4, 1), (5, 9, 2))),
            provider_for(
                candidate("title", 1, "诚聘现场仓储主管", "仓储主管"),
                candidate("open_headcount", 2, "本轮还差两位", "两位"),
                candidate("salary", 3, "转正后月薪人民币10K–12K", "月薪人民币10K–12K"),
                candidate("schedule_text", 4, "周一至周五上班09:00–18:00"),
                candidate("trial", 5, "试岗两天"),
                candidate("materials", 6, "入职需要携带毕业证原件", "毕业证原件"),
                candidate("interview_1", 7, "第一轮视频面试，当天反馈"),
                candidate("form_interview_1_mode", 7, "第一轮视频面试", "视频"),
                candidate("responsibilities", 8, "负责维护台账"),
                candidate("responsibilities", 9, "负责培训库区同事"),
                summary="1. 维护台账\n2. 培训库区同事",
            ),
        )
        self.assertEqual(result.profile["title"], "仓储主管")
        self.assertEqual(result.recruiting, {"open_headcount": 2})
        self.assertEqual(result.profile["salary_min"], Decimal(10000))
        self.assertEqual(result.profile["salary_max"], Decimal(12000))
        self.assertEqual(result.profile["salary_period"], 1)
        self.assertEqual(result.profile["salary_currency"], "CNY")
        self.assertEqual(result.details["job_work_time"][0]["start_time"], time(9))
        self.assertEqual(result.details["job_plan"][0]["duration_value"], 2)
        self.assertEqual(result.details["job_onboarding"][0]["items"], ["毕业证原件"])
        self.assertEqual(result.details["job_interview"][0]["feedback_days"], 0)
        self.assertEqual(len(result.details["job_interview"]), 1)
        self.assertEqual(
            result.profile["responsibilities"], ["负责维护台账", "负责培训库区同事"]
        )
        self.assertEqual(result.snapshot["raw_text"], raw)
        self.assertEqual(result.profile["summary_text"], "1. 维护台账\n2. 培训库区同事")
        self.assertEqual(result.snapshot["parsed_json"]["dutySummaryOrigin"], "llm")
        evidence = result.snapshot["parsed_json"]["evidence"]
        self.assertEqual(
            evidence["trial"][0]["locator"], {"format": "pdf", "page": 2, "line": 1}
        )
        self.assertEqual(evidence["salary"][0]["quote"], "转正后月薪人民币10K–12K")

    def test_labeled_sheet_preserves_fields_and_source_rows(self):
        result = map_job_document(
            JobDocument(
                "职位名称\t主管\n项目名称\t2025年度用工\n补记\t实际上班地点为武汉",
                fields={
                    "职位名称 [第 5 行]": "主管",
                    "项目名称 [第 8 行]": "2025年度用工",
                    "补记 [第 18 行]": "实际上班地点为武汉",
                },
                locator={
                    "format": "xlsx",
                    "layout": "detail-form",
                    "sheet": "JD",
                    "row": 5,
                },
            ),
            provider_for(
                candidate("title", 1, "主管"),
                candidate("salary", 2, "2025年度用工", "2025"),
                candidate("work_location", 3, "实际上班地点为武汉", "武汉"),
            ),
        )
        self.assertEqual(result.profile["title"], "主管")
        self.assertNotIn("salary_min", result.profile)
        self.assertNotIn("job_client", result.details)
        self.assertEqual(result.details["job_work_address"][0]["location_text"], "武汉")
        item = result.snapshot["parsed_json"]["evidence"]["work_location"][0]
        self.assertEqual(item["locator"]["row"], 18)
        self.assertEqual(
            result.snapshot["parsed_json"]["mapping"]["rejectedCandidates"], 1
        )

    def test_rejects_split_salary_or_headcount_in_the_wrong_clause(self):
        raw = (
            "诚聘仓储主管。\n计划招三位，实际还差两位。\n月薪15K–20K。\n"
            "项目编号为5000，安排部门经理。\n试用期工资4000元。"
        )
        result = map_job_document(
            JobDocument(raw),
            provider_for(
                candidate("title", 1, "诚聘仓储主管", "仓储主管"),
                candidate("planned_headcount", 2, "计划招三位，实际还差两位", "两位"),
                candidate("open_headcount", 2, "计划招三位，实际还差两位", "三位"),
                candidate("salary", 3, "月薪15K–20K", "月薪15"),
                candidate("salary", 3, "月薪15K–20K", "月薪15K"),
                candidate("salary", 4, "项目编号为5000", "5000"),
                candidate("salary", 5, "试用期工资4000元", "4000元"),
            ),
        )
        self.assertEqual(result.profile["title"], "仓储主管")
        self.assertNotIn("salary_min", result.profile)
        self.assertNotIn("planned_headcount", result.profile)
        self.assertEqual(result.recruiting, {})
        self.assertEqual(
            result.snapshot["parsed_json"]["mapping"]["rejectedCandidates"], 6
        )

    def test_foreign_quote_and_negated_value_are_rejected(self):
        result = map_job_document(
            JobDocument("招聘库区主任。\n表示不接受应届生。\n工作时间每周五天。"),
            provider_for(
                candidate("title", 1, "招聘库区主任", "库区主任"),
                candidate("accepts_fresh_graduates", 2, "表示不接受应届生", "接受"),
                candidate("salary", 3, "月薪10000元", "10000元"),
            ),
        )
        self.assertNotIn("qualifications", result.profile)
        self.assertEqual(
            result.snapshot["parsed_json"]["mapping"]["rejectedCandidates"], 2
        )

    def test_retries_malformed_output_without_changing_source(self):
        calls = []
        document = JobDocument("诚聘库区主任。")

        def generate(instruction, payload):
            calls.append((instruction, payload))
            if len(calls) == 1:
                return "{invalid", False
            return provider_for(candidate("title", 1, "诚聘库区主任", "库区主任"))(
                instruction, payload
            )

        result = map_job_document(document, generate)
        self.assertEqual(result.profile["title"], "库区主任")
        self.assertIn("上次结果", calls[1][0])
        self.assertEqual(calls[0][1], calls[1][1])
        self.assertEqual(result.snapshot["raw_text"], document.raw_text)
        with self.assertRaises(JobMappingError):
            map_job_document(document, lambda *_: ("partial", True))

    def test_ambiguous_title_produces_blocked_snapshot(self):
        result = map_job_document(
            JobDocument("诚聘库区主任。\n还有一个出纳职位。"),
            provider_for(
                candidate("title", 1, "诚聘库区主任", "库区主任"),
                candidate("title", 2, "还有一个出纳职位", "出纳"),
            ),
        )
        self.assertEqual(result.snapshot["quality_status"], JobQualityStatus.BLOCKED)
        self.assertNotIn("title", result.profile)
        self.assertIn(
            "CONFLICTING_VALUES",
            {item["code"] for item in result.snapshot["quality_findings"]},
        )

    def test_native_sheet_recovers_only_verified_columns_after_two_invalid_responses(
        self,
    ):
        document = JobDocument(
            "岗位名称\t店员\n岗位职责\t盘点库存",
            fields={"岗位名称 [第 2 行]": "店员", "岗位职责 [第 4 行]": "盘点库存"},
            locator={"format": "xlsx", "layout": "detail-form", "row": 2},
        )
        outputs = iter([("partial", True), ("{invalid", False)])
        result = map_job_document(document, lambda *_: next(outputs))
        self.assertEqual(list(outputs), [])
        self.assertEqual(result.profile["title"], "店员")
        self.assertEqual(result.profile["responsibilities"], ["盘点库存"])
        self.assertEqual(result.snapshot["quality_status"], JobQualityStatus.PASSED)
        parsed = result.snapshot["parsed_json"]
        self.assertEqual(parsed["mapping"]["strategy"], "spreadsheet_fields")
        self.assertEqual(parsed["mapping"]["fallbackReason"], "STRUCTURE_INVALID")
        self.assertEqual(parsed["evidence"]["responsibilities"][0]["locator"]["row"], 4)
        self.assertEqual(
            result.snapshot["quality_findings"][-1]["code"], "SPREADSHEET_FIELDS_USED"
        )

    def test_damaged_or_ambiguous_or_unanchored_sheets_stay_failed(self):
        valid = {"岗位名称": "仓管", "岗位职责": "盘点库存"}
        for fields, other in (
            ({"岗位名称": "仓管"}, {}),
            ({"岗位职责": "盘点库存"}, {}),
            ({**valid, "职位名称": "销售"}, {}),
            (valid, {"extraction_complete": False}),
            (valid, {"warnings": ["缺少部分字段"]}),
        ):
            document = JobDocument(
                "岗位资料", fields=fields, locator={"format": "xlsx"}, **other
            )
            with (
                self.subTest(fields=fields, other=other),
                self.assertRaises(JobMappingError),
            ):
                map_job_document(document, lambda *_: ("{invalid", False))
