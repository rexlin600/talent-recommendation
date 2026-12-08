import json
import unittest
from datetime import date, datetime, time
from decimal import Decimal
from io import BytesIO
from zipfile import ZipFile

from openpyxl import Workbook
from pypdf import PdfWriter
from pypdf.generic import DecodedStreamObject, DictionaryObject, NameObject

from app.common.enums.job_enums import JobQualityStatus
from app.services.job.parsing import (
    JobDocument,
    JobParseError,
    extract_job_documents,
    parse_job_document,
)


class JobParsingTests(unittest.TestCase):
    def test_extracts_only_a_fixed_interval_from_the_work_schedule(self):
        cases = (
            ("早九晚六，不定时工作制，月休4天", (time(9), time(18))),
            ("朝九晚五 周末双休", (time(9), time(17))),
            ("早上 8 点半下午 5 点，双休", (time(8, 30), time(17))),
            ("上六休一，早8点至晚5点", (time(8), time(17))),
            ("周一至五，9点-17:30，12:00-14:00午休", (time(9), time(17, 30))),
            ("上班时间：09:00，下班时间：18:00", (time(9), time(18))),
            ("22:00-次日06:00（固定夜班）", (time(22), time(6))),
            ("轮班制，参考 9:00-18:00", (None, None)),
            ("早九晚六或者晚五", (None, None)),
            ("早班8:30-17:00，晚班10:00-20:00", (None, None)),
            ("早班8:30-17:00，晚班另行安排", (None, None)),
            ("9:00-18:00，弹性半小时", (None, None)),
            ("上班9:00-9:30，下班18:00", (None, None)),
            ("每天8-12小时，随业务安排", (None, None)),
            ("午休：12:00-13:00", (None, None)),
        )
        for description, expected in cases:
            with self.subTest(description=description):
                result = parse_job_document(
                    JobDocument(f"岗位名称：档案管理员\n工作时间说明：{description}")
                )
                [schedule] = result.details["job_work_schedule"]
                self.assertEqual(schedule["schedule_text"], description)
                self.assertEqual(
                    (schedule.get("start_time"), schedule.get("end_time")), expected
                )

    def test_local_jd_produces_typed_profile_and_evidence(self):
        raw = """职位名称：平台工程师
公司：示例科技
招聘人数：２人
预计到岗日期：2026年12月25日
紧急程度：紧急
用工形式：全职
办公方式：混合
月薪：人民币15K–20K，13薪
工作年限：3-5年
最低学历：本科及以上
工作城市：杭州、上海
工作时间：轮班制
岗位职责：
- 维护内部平台
- 支持其他团队
必备技能：Python、SQL
技能：SQL、监控
接受自考：不限
是否接受应届生：否
福利待遇：五险一金、餐补、补充医疗保险
试用期：3个月，按正式薪资
培训安排：2周，不脱产，有薪
入职材料：证件资料
是否需发Offer：是
第1轮面试：视频，2天内反馈
业务代号：计划甲"""
        [document] = extract_job_documents(raw.encode(), "sample.txt")
        result = parse_job_document(document)
        self.assertEqual(result.snapshot["quality_status"], JobQualityStatus.PASSED)
        self.assertEqual(result.snapshot["raw_text"], raw)
        self.assertEqual(result.profile["salary_min"], Decimal(15000))
        self.assertEqual(result.profile["salary_max"], Decimal(20000))
        self.assertEqual(result.profile["salary_currency"], "CNY")
        self.assertEqual(result.profile["salary_period"], 1)
        qualification = result.profile["qualification_text"]
        self.assertIn("工作经验：3-5年", qualification)
        self.assertIn("学历要求：本科及以上", qualification)
        self.assertEqual(result.profile["planned_headcount"], 2)
        self.assertEqual(result.profile["expected_start_date"], date(2026, 12, 25))
        self.assertEqual(
            result.profile["responsibilities"], ["维护内部平台", "支持其他团队"]
        )
        self.assertNotIn("work_city", result.profile)
        self.assertIn("接受自考：不限", qualification)
        self.assertIn("接受应届生：否", qualification)
        self.assertEqual(
            [row["location_text"] for row in result.details["job_work_address"]],
            ["杭州", "上海"],
        )
        self.assertIn("必备技能：Python、SQL", qualification)
        self.assertIn("技能：SQL、监控", qualification)
        self.assertEqual(
            result.profile["benefits"],
            ["社保/提供", "公积金/提供", "餐食/提供", "补充保险/提供"],
        )
        probation, training = result.details["job_employment_plan"]
        self.assertEqual(
            (probation["duration_value"], probation["duration_unit"]),
            (Decimal("3.00"), 4),
        )
        self.assertEqual((training["off_job_training"], training["pay_policy"]), (0, 2))
        self.assertEqual(result.details["job_onboarding"][0]["need_offer"], 1)
        self.assertEqual(result.details["job_interview"][0]["feedback_days"], 2)
        snapshot = result.snapshot["parsed_json"]
        self.assertEqual(
            snapshot["evidence"]["title"][0]["locator"], {"format": "txt", "line": 1}
        )
        self.assertEqual(snapshot["unknownFields"][0]["label"], "业务代号")
        self.assertEqual(
            json.loads(json.dumps(snapshot))["profile"]["expected_start_date"],
            "2026-12-25",
        )

    def test_qualification_keeps_source_wording_and_contact_data_stays_in_original(
        self,
    ):
        result = parse_job_document(
            JobDocument(
                "职位名称：实施顾问\n薪资：人民币20K-15K/月\n工作年限：2个月\n"
                "学历：高中或大专\n预计到岗日期：2026-02-30\n"
                "任职要求：沟通顺畅；年龄18-30岁；男性优先\n"
                "招聘联系人：人事部 13812341234\n培训：2-3周"
            )
        )
        self.assertEqual(result.snapshot["quality_status"], JobQualityStatus.PASSED)
        self.assertEqual(
            {finding["field"] for finding in result.snapshot["quality_findings"]},
            {
                "salary",
                "expected_start_date",
                "training",
            },
        )
        for key in (
            "salary_min",
            "salary_max",
            "work_years_min",
            "education_level_min",
            "expected_start_date",
        ):
            self.assertNotIn(key, result.profile)
        self.assertIn(
            "任职要求：沟通顺畅；年龄18-30岁；男性优先",
            result.profile["qualification_text"],
        )
        self.assertIn("学历要求：高中或大专", result.profile["qualification_text"])
        self.assertNotIn("13812341234", repr(result.profile))
        self.assertNotIn("job_contact", result.details)
        self.assertNotIn("duration_value", result.details["job_employment_plan"][0])
        self.assertIn("13812341234", result.snapshot["raw_text"])
        self.assertIn(
            "年龄18-30岁",
            result.snapshot["parsed_json"]["evidence"]["qualification_text"][-1][
                "quote"
            ],
        )

    def test_no_title_or_multiple_vacancies_in_a_text_document_is_blocked(self):
        for text in (
            "工作内容：维护数据库",
            "职位名称：会计\n岗位名称：开发工程师",
        ):
            with self.subTest(text=text):
                result = parse_job_document(JobDocument(text))
                self.assertEqual(
                    result.snapshot["quality_status"], JobQualityStatus.BLOCKED
                )
                self.assertNotIn("title", result.profile)

    def test_plain_headline_keeps_a_finding_without_blocking_the_profile(self):
        result = parse_job_document(
            JobDocument("数据分析师\n工作年限：不限\n薪资：面议\n学历：无要求")
        )
        self.assertEqual(result.snapshot["quality_status"], JobQualityStatus.PASSED)
        self.assertEqual(
            [finding["field"] for finding in result.snapshot["quality_findings"]],
            ["title"],
        )
        self.assertEqual(result.profile["title"], "数据分析师")
        self.assertEqual(result.profile["salary_notes"], "面议")
        self.assertEqual(result.profile["company_name"], "未提及")
        self.assertEqual(result.profile["employment_type"], 1)
        self.assertEqual(result.profile["work_mode"], 1)
        self.assertNotIn("planned_headcount", result.profile)

    def test_csv_keeps_per_vacancy_locator_and_quoted_multiline_cells(self):
        docs = extract_job_documents(
            '职位名称,岗位职责,招聘人数\n数据工程师,"第一行\n第二行",3\n,文字仍保留,4\n产品经理,管理产品,1\n'.encode(),
            "jobs.csv",
        )
        self.assertEqual([doc.locator["row"] for doc in docs], [2, 3, 4])
        results = [parse_job_document(doc) for doc in docs]
        self.assertEqual(results[0].profile["responsibilities"], ["第一行", "第二行"])
        self.assertEqual(results[0].profile["planned_headcount"], 3)
        self.assertEqual(
            results[1].snapshot["quality_status"], JobQualityStatus.BLOCKED
        )
        self.assertEqual(results[2].profile["title"], "产品经理")
        self.assertEqual(
            results[2].snapshot["parsed_json"]["evidence"]["title"][0]["locator"],
            {"format": "csv", "row": 4},
        )

    def test_xlsx_reads_visible_worksheets_and_keeps_dates_without_evaluating_formula(
        self,
    ):
        workbook = Workbook()
        first = workbook.active
        first.title = "华东"
        first.append(["招聘计划"])
        first.append(
            [
                "岗位名称",
                "招聘人数",
                "到岗时间",
                "最低薪资",
                "最高薪资",
                "币种",
                "计薪周期",
            ]
        )
        first.append(["技术顾问", 2, datetime(2027, 1, 2), 12000, 14000, "CNY", "月"])
        first.append(["实施顾问", "=1+1", None, 10000, 14000, "CNY", "月"])
        workbook.create_sheet("说明").append(["填写说明"])
        second = workbook.create_sheet("华北")
        second.append(["岗位名称", "招聘人数"])
        second.append(["研发工程师", 3])
        hidden = workbook.create_sheet("隐藏")
        hidden.append(["岗位名称"])
        hidden.append(["测试"])
        hidden.sheet_state = "hidden"
        file = BytesIO()
        workbook.save(file)
        docs = extract_job_documents(file.getvalue(), "sample.xlsx")
        self.assertEqual(
            [doc.locator for doc in docs],
            [
                {"format": "xlsx", "sheet": "华东", "row": 3},
                {"format": "xlsx", "sheet": "华东", "row": 4},
                {"format": "xlsx", "sheet": "华北", "row": 2},
            ],
        )
        self.assertEqual(
            parse_job_document(docs[0]).profile["expected_start_date"], date(2027, 1, 2)
        )
        self.assertNotIn("planned_headcount", parse_job_document(docs[1]).profile)
        self.assertEqual(parse_job_document(docs[2]).profile["planned_headcount"], 3)

    def test_xlsx_vertical_export_is_one_vacancy_and_preserves_sheet_rows(self):
        workbook = Workbook()
        sheet = workbook.active
        sheet.title = "职位详情"
        for row in (
            (None, "一、项目信息"),
            (None, "客户", "项目客户"),
            (None, "二、基础及客户信息"),
            (None, "职位编号", "POS-001"),
            (None, "职位名称", "档案管理员"),
            (None, "职位类型", "运营类"),
            (None, "客户", "职位客户示例"),
            (None, "客户负责人"),
            (None, "需求部门", "姓名", "岗位/角色", "手机号", "微信"),
            (
                None,
                "示例部门",
                "示例周主管",
                "负责人",
                "13800001234",
                "only_in_original",
            ),
            (None, "三、岗位职责与工作内容"),
            (None, "岗位职责", "整理档案"),
            (None, "全部工作地址"),
            (None, "省份", "城市", "区县", "详细地址"),
            (None, "浙江省", "杭州市", "西湖区", "档案室"),
            (None, "浙江省", "杭州市", None, "办事处"),
            (),
            (None, "工作时间", "22:00–6:00（夜班）"),
            (None, "四、任职资格与条件"),
            (None, "最低学历", "高中/中专"),
            (None, "工作年限要求", "一年以上"),
            (None, "接受自考学历", "不限"),
            (None, "年龄区间", "18-40"),
            (None, "五、薪酬与福利"),
            (None, "薪资区间", "6000—8000 元"),
            (None, "薪资构成与说明", "底薪、奖金"),
            (None, "六、面试流程"),
            (None, "第 1 轮 · 现场面试"),
            (None, "面试形式", "现场面试"),
            (None, "面试官联系方式", "保留于原件"),
            (None, "面试地点", "档案室"),
            (None, "反馈周期", "当天"),
            (None, "七、入职流程"),
            (None, "是否需要 Offer", "否"),
            (None, "入职需携带资料", "证件"),
            (None, "八、试用期"),
            (None, "试用期", "开"),
            (None, "试用期时长", "2个月"),
            (None, "九、试岗期"),
            (None, "试岗期", "关"),
        ):
            sheet.append(row)
        source = BytesIO()
        workbook.save(source)

        [document] = extract_job_documents(source.getvalue(), "example.xlsx")
        result = parse_job_document(document)
        self.assertEqual(document.locator["row"], 5)
        self.assertEqual(result.profile["title"], "档案管理员")
        self.assertEqual(result.profile["work_city"], "浙江省/杭州市/西湖区")
        self.assertEqual(result.profile["source_job_no"], "POS-001")
        self.assertNotIn("job_category_path", result.profile)
        self.assertEqual(result.profile["company_name"], "职位客户示例")
        self.assertEqual(
            result.details["job_work_schedule"],
            [
                {
                    "schedule_text": "22:00–6:00（夜班）",
                    "start_time": time(22),
                    "end_time": time(6),
                }
            ],
        )
        self.assertEqual(result.profile["employment_type"], 1)
        self.assertIn("学历要求：高中", result.profile["qualification_text"])
        self.assertIn("工作经验：一年以上", result.profile["qualification_text"])
        self.assertEqual(result.profile["salary_currency"], "CNY")
        self.assertEqual(result.profile["salary_min"], Decimal(6000))
        self.assertEqual(result.profile["salary_max"], Decimal(8000))
        self.assertNotIn("salary_period", result.profile)
        self.assertEqual(
            [row["address_detail"] for row in result.details["job_work_address"]],
            ["档案室", "办事处"],
        )
        self.assertEqual(
            result.details["job_interview"],
            [{"round_no": 1, "mode": 1, "location_text": "档案室", "feedback_days": 0}],
        )
        self.assertEqual(
            result.details["job_onboarding"], [{"need_offer": 0, "items": ["携带证件"]}]
        )
        self.assertEqual(
            result.details["job_employment_plan"],
            [{"stage_type": 1, "duration_value": Decimal(2), "duration_unit": 4}],
        )
        self.assertEqual(
            result.details["job_contact"],
            [
                {
                    "sort_order": 1,
                    "contact_type": 1,
                    "name": "示例周主管",
                    "department": "示例部门",
                    "role_name": "负责人",
                }
            ],
        )
        self.assertIn("13800001234", document.raw_text)
        self.assertNotIn("13800001234", repr(result.snapshot["parsed_json"]))
        self.assertNotIn("only_in_original", repr(result.snapshot["parsed_json"]))
        evidence = result.snapshot["parsed_json"]["evidence"]
        self.assertEqual(evidence["work_addresses"][0]["locator"]["row"], 15)
        self.assertEqual(evidence["salary"][0]["locator"]["row"], 25)

    def test_explicit_client_and_recruiting_metadata_keep_distinct_typed_values(self):
        result = parse_job_document(
            JobDocument("""职位名称：夜班仓储岗
所属项目：仓配扩容
客户：仓储集团
集团标签：货运事业群
门店信息：中心仓
C 端是否展示：否
展示客户公司名称：是
职位介绍：负责夜间到货验收。
职位类型：物流 / 仓储 / 操作
职位系数：1.20
绩效系数：1.10
职位用途：项目需求
招聘人数：18 人
当前缺口：12 人
缺口变更备注：两地分批补充
期望到岗日期：2026-12-20
职位关键词：到货、验收、到货
职位备注：优先有夜班经验。
工作时间：8:00-17:00 或 20:00-5:00
午休时间：按排班安排
""")
        )
        self.assertNotIn("job_category_path", result.profile)
        self.assertEqual(result.profile["position_coefficient"], Decimal("1.20"))
        self.assertEqual(result.profile["performance_coefficient"], Decimal("1.10"))
        self.assertEqual(result.profile["planned_headcount"], 18)
        self.assertEqual(result.profile["expected_start_date"], date(2026, 12, 20))
        self.assertNotIn("keywords", result.profile)
        self.assertEqual(
            result.recruiting,
            {"open_headcount": 12, "headcount_change_note": "两地分批补充"},
        )
        self.assertEqual(result.profile["company_name"], "仓储集团")
        self.assertNotIn("job_client", result.details)
        self.assertEqual(
            result.details["job_work_schedule"],
            [
                {
                    "schedule_text": "8:00-17:00 或 20:00-5:00",
                    "break_text": "按排班安排",
                }
            ],
        )

    def test_benefits_keep_alternative_amounts_and_context_is_explicit(self):
        result = parse_job_document(
            JobDocument(
                "岗位名称：技术员\n用人单位：甲公司\n客户：乙公司\n"
                "职责：1. 维护设备；2. 记录故障\n工作环境：高空作业、交通不便\n"
                "福利：底薪5000元、按件提成、全勤/200、社保/最低基数、社保/全额、公积金/全额10%、公积金/最低基数5%"
            )
        )
        self.assertEqual(result.profile["company_name"], "甲公司")
        self.assertEqual(result.profile["responsibilities"], ["维护设备", "记录故障"])
        self.assertEqual(result.profile["work_context"], ["高空作业", "交通不便"])
        self.assertEqual(
            result.profile["benefits"],
            [
                "底薪/5000",
                "提成/按件提成",
                "全勤/200",
                "社保/最低基数",
                "社保/全额",
                "公积金/全额10%",
                "公积金/最低基数5%",
            ],
        )

    def test_docx_and_html_are_extracted_without_scripts(self):
        file = BytesIO()
        with ZipFile(file, "w") as archive:
            archive.writestr(
                "word/document.xml",
                '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
                "<w:body><w:p><w:r><w:t>职位名称：财务专员</w:t></w:r></w:p>"
                "<w:p><w:r><w:t>最低学历：大专</w:t></w:r></w:p></w:body></w:document>",
            )
        [docx] = extract_job_documents(file.getvalue(), "job.docx")
        [html] = extract_job_documents(
            "<html><body><p>职位名称：财务专员</p><p>最低学历：大专</p><script>招聘人数：200人</script></body></html>".encode(),
            "job.html",
        )
        for document in (docx, html):
            with self.subTest(locator=document.locator):
                result = parse_job_document(document)
                self.assertEqual(result.profile["title"], "财务专员")
                self.assertIn("学历要求：大专", result.profile["qualification_text"])
                self.assertNotIn("招聘人数", result.snapshot["raw_text"])

    def test_pdf_native_text_and_page_location(self):
        writer = PdfWriter()
        writer.add_blank_page(200, 200)
        page = writer.add_blank_page(200, 200)
        page[NameObject("/Resources")] = DictionaryObject(
            {
                NameObject("/Font"): DictionaryObject(
                    {
                        NameObject("/F1"): DictionaryObject(
                            {
                                NameObject("/Type"): NameObject("/Font"),
                                NameObject("/Subtype"): NameObject("/Type1"),
                                NameObject("/BaseFont"): NameObject("/Helvetica"),
                            }
                        )
                    }
                )
            }
        )
        stream = DecodedStreamObject()
        stream.set_data(b"BT /F1 12 Tf 20 180 Td (Position: Data Engineer) Tj ET")
        page[NameObject("/Contents")] = stream
        output = BytesIO()
        writer.write(output)
        [document] = extract_job_documents(output.getvalue(), "job.pdf")
        result = parse_job_document(document)
        self.assertEqual(result.profile["title"], "Data Engineer")
        self.assertEqual(result.snapshot["quality_status"], JobQualityStatus.PASSED)
        self.assertEqual(
            [finding["code"] for finding in result.snapshot["quality_findings"]],
            ["EXTRACTION_WARNING"],
        )
        self.assertEqual(
            result.snapshot["parsed_json"]["evidence"]["title"][0]["locator"]["page"], 2
        )

    def test_invalid_table_and_scan_report_actionable_error(self):
        with self.assertRaisesRegex(JobParseError, "岗位名称") as missing:
            extract_job_documents(b"other,column\none,two", "invalid.csv")
        self.assertEqual(missing.exception.code, "TABLE_HEADER_MISSING")
        writer = PdfWriter()
        writer.add_blank_page(200, 200)
        output = BytesIO()
        writer.write(output)
        with self.assertRaisesRegex(JobParseError, "文字版 PDF") as blank:
            extract_job_documents(output.getvalue(), "scan.pdf")
        self.assertEqual(blank.exception.code, "PDF_TEXT_REQUIRED")
