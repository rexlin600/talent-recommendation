import json
import os
import re
import unittest
from datetime import UTC, date, datetime, timedelta
from decimal import Decimal
from email.message import EmailMessage
from io import BytesIO
from time import monotonic, time
from typing import get_args
from unittest.mock import ANY, Mock, patch
from zipfile import ZipFile

import httpx
from PIL import Image
from pydantic import ValidationError
from pypdf import PdfWriter
from pypdf.generic import DecodedStreamObject, DictionaryObject, NameObject
from sqlalchemy import create_engine

from app.common.constants.resume_parser_constants import DO_NOT_PREDICT
from app.common.util.resume_file_util import SourceText, docx_text
from app.common.util.resume_mapping_util import (
    application_header_intent_indexes,
    map_local_profile,
    mapping_instruction,
    validate_mapped_profile,
    validate_structured_mapping,
)
from app.core.config import Settings
from app.exception.resume_errors import CloudError
from app.prompts.resume import ResumePrompt, read_prompt
from app.schemas.resume.parsing import ParseStageConsumption
from app.schemas.resume.profile import ResumeProfile
from app.services.resume.cloud import CloudResume
from app.services.resume.parse_consumption import measure_stage
from app.services.resume.parsing import Parser
from tests.resume_settings import ResumeTestSettings


class ResumeParsingTests(unittest.TestCase):
    def setUp(self):
        self.engine = create_engine("sqlite://")
        self.addCleanup(self.engine.dispose)
        self.parser = Parser(ResumeTestSettings(), self.engine)

    def parse(self, blob, suffix, **record):
        return self.parser.parse({"id": 1, "file_extension": suffix, **record}, 1, blob)

    def test_local_evidence_and_typed_fields_keep_original_precision(self):
        result = self.parse(
            (
                "姓名：合成候选人 性别：女\n手机：+86 138-0013-8000\n"
                "工作时间：2021年—至今\n公司：合成科技\n职位：开发工程师\n"
                "期望薪资：12K–15K 元/月\n证书：合成资质\n语言：英语\n"
            ).encode(),
            "txt",
        )
        profile = result.profile
        self.assertIsNone(result.failure_code)
        self.assertEqual(result.parsing.total_tokens, 0)
        self.assertEqual(result.mapping.total_tokens, 0)
        self.assertLessEqual(result.parsing.started_at, result.parsing.finished_at)
        self.assertLessEqual(result.parsing.finished_at, result.mapping.started_at)
        self.assertLessEqual(result.mapping.started_at, result.mapping.finished_at)
        self.assertEqual(result.warnings, [])
        self.assertEqual(profile.contacts[0].value, "13800138000")
        self.assertEqual(profile.work[0].start_date, date(2021, 1, 1))
        self.assertEqual(profile.work[0].start_precision, 1)
        self.assertTrue(profile.work[0].is_ongoing)
        self.assertIsNone(profile.work[0].end_date)
        intent = profile.intents[0]
        self.assertEqual(
            (intent.salary_min, intent.salary_max), (Decimal(12000), Decimal(15000))
        )
        self.assertEqual((intent.salary_currency, intent.salary_period), ("CNY", 1))
        self.assertTrue(
            all(proof.quote in result.raw_text for proof in result.evidence)
        )
        self.assertEqual(result.evidence[0].location, "第 1 行")

    def test_first_work_month_requires_month_precision_in_source(self):
        raw = "姓名：合成候选人\n首次工作时间：2021年7月"
        result = self.parse(raw.encode(), "txt")
        self.assertEqual(
            (
                result.profile.basic.work_start_year,
                result.profile.basic.work_start_month,
            ),
            (2021, 7),
        )
        self.assertIn("basic.workStartMonth", {item.field for item in result.evidence})
        year_only = self.parse(raw.replace("2021年7月", "2021年").encode(), "txt")
        self.assertEqual(year_only.profile.basic.work_start_year, 2021)
        self.assertIsNone(year_only.profile.basic.work_start_month)

        payload = {
            "profile": {"basic": {"workStartYear": 2021, "workStartMonth": 7}},
            "evidence": [{"field": "basic.workStartYear", "quote": "2021年7月"}],
        }
        cloud_profile, evidence, _ = validate_mapped_profile(
            json.dumps(payload), SourceText(raw)
        )
        self.assertEqual(cloud_profile.basic.work_start_month, 7)
        self.assertIn("basic.workStartMonth", {item.field for item in evidence})

    def test_html_actual_signature_no_attachment_content_or_script(self):
        markup = (
            '<!doctype html><html><head><meta charset="gb18030"><title>Attachment</title></head>'
            "<body><script>姓名：忽略代码</script><p>姓名：<span>合成候选人</span></p>"
            "<table><tr><td>公司</td><td>合成科技</td></tr></table>"
            '<p hidden>应该隐藏</p><iframe src="https://example.invalid/"></iframe></body></html>'
        ).encode("gb18030")
        result = self.parse(markup, "pdf")
        self.assertEqual(result.profile.basic.name, "合成候选人")
        self.assertEqual(result.profile.work[0].company_name, "合成科技")
        self.assertNotIn("忽略代码", result.raw_text)
        self.assertNotIn("应该隐藏", result.raw_text)
        self.assertNotIn("example.invalid", result.raw_text)
        self.assertTrue(any("后缀" in item for item in result.warnings))

    def test_layout_keeps_repeated_organizations_and_original_evidence(self):
        raw = (
            "姓名：合成候选人出⽣年⽉：1996.04性别：⼥\n"
            "求职意向：采购助理行政助理\n期望城市：苏州\n"
            "教育经历\n专科⻔业学院 测试专业 2015-2018\n"
            "专科⻔业学院 另一专业 2018-2020\n"
            "工作经历\n合成科技有限公司 (实习部分) 2020.01–2020.09\n"
            "• 第一段工作\n合成科技有限公司 (交付项目) 2022.01至今\n• 第二段工作\n"
            "自我评价\n我在工作中经常失误，而且很容易分心。\n"
        )
        layout = raw.replace("采购助理行政助理", "采购助理    行政助理")
        profile, evidence, _ = map_local_profile(
            SourceText(raw, layout_lines=layout.splitlines())
        )
        self.assertEqual(
            (profile.basic.name, profile.basic.birth_month, profile.basic.gender_code),
            ("合成候选人", 4, 2),
        )
        self.assertEqual(
            [(item.expected_title, item.expected_city) for item in profile.intents],
            [("采购助理", "苏州"), ("行政助理", "苏州")],
        )
        self.assertEqual(
            [item.start_date.year for item in profile.education], [2015, 2018]
        )
        self.assertEqual(
            [item.work_content for item in profile.work], ["第一段工作", "第二段工作"]
        )
        self.assertEqual(profile.work[0].employment_type, 3)
        self.assertTrue(profile.work[1].is_ongoing)
        self.assertEqual(profile.projects[0].work_index, 1)
        self.assertIsNone(profile.projects[0].start_date)
        self.assertFalse(profile.evaluation and profile.evaluation.strengths)
        self.assertTrue(all(item.quote in raw for item in evidence))

    def test_project_sections_and_standalone_dictionary_lists(self):
        profile, _, _ = map_local_profile(
            SourceText(
                "工作经历\n公司：合成科技有限公司\n职位：后端工程师\n"
                "项目经历\n项目名称：合成项目\n公司：合成项目有限公司\n职位：技术负责人\n"
                "行业：软件开发\n职能：研发\n职责：项目交付\n"
                "技能\nSQL、Python\n工具\nExcel\n语言能力\n英语\n证书\n示例资质\n"
            )
        )
        self.assertEqual(len(profile.work), 1)
        self.assertEqual(
            (
                profile.projects[0].company_name,
                profile.projects[0].position_title,
                profile.projects[0].industry_name,
                profile.projects[0].responsibilities,
            ),
            ("合成项目有限公司", "技术负责人", "软件开发", "项目交付"),
        )
        self.assertEqual(
            [(item.skill_name, item.skill_type) for item in profile.skills],
            [("SQL", 1), ("Python", 1), ("Excel", 2)],
        )
        self.assertEqual(profile.languages[0].language_name, "英语")
        self.assertEqual(profile.certificates[0].certificate_name, "示例资质")

    def test_same_project_name_at_different_companies_does_not_cross_link(self):
        profile, _, _ = map_local_profile(
            SourceText(
                "工作经历\n甲方有限公司 (交付项目) 2020.01–2021.02\n"
                "项目经历\n项目名称：交付项目\n公司：乙方有限公司\n"
            )
        )
        self.assertEqual(
            [
                (project.company_name, project.work_index)
                for project in profile.projects
            ],
            [("乙方有限公司", None), ("甲方有限公司", 0)],
        )

    def test_personal_education_and_evaluation_subsections_keep_their_meaning(self):
        raw = (
            "基本资料\n姓名：林样例出生年月：2000.02.29性别：女\n"
            "政治面貌：样例身份 籍 贯：杭州 上海\n"
            "教育经历\n合成应用学院 专业甲 2018-2022\n"
            "主修课程：课程甲、课程乙\n组织校园合成展演\n"
            "自我评价及总结\n我还在练习演讲，擅⻓于书面沟通。\n"
            "其他信息\n兴趣：游泳\n"
        )
        layout = raw.replace("杭州 上海", "杭州     上海")
        profile, evidence, warnings = map_local_profile(
            SourceText(raw, layout_lines=layout.splitlines())
        )
        self.assertEqual(warnings, [])
        self.assertEqual(
            (
                profile.basic.birth_year,
                profile.basic.birth_month,
                profile.basic.birth_day,
            ),
            (2000, 2, 29),
        )
        self.assertEqual(
            (
                profile.basic.native_place,
                profile.basic.political_status,
                profile.basic.source_location_note,
            ),
            ("杭州", "样例身份", "上海"),
        )
        self.assertIsNone(profile.basic.current_location)
        self.assertEqual(profile.education[0].coursework, "课程甲、课程乙")
        self.assertEqual(profile.education[0].activity_description, "组织校园合成展演")
        self.assertEqual(profile.evaluation.summary, "我还在练习演讲，擅⻓于书面沟通。")
        self.assertEqual(profile.evaluation.specialties, "书面沟通")
        self.assertEqual(profile.evaluation.hobbies, "游泳")
        self.assertIsNone(profile.evaluation.strengths)
        self.assertTrue(all(item.quote in raw for item in evidence))

    def test_mime_selects_body_instead_of_attachments(self):
        msg = EmailMessage()
        msg["Subject"] = "synthetic"
        msg.set_content("姓名：旧文本")
        msg.add_alternative(
            "<html><body><p>姓名：邮件候选人</p></body></html>", subtype="html"
        )
        msg.add_attachment(
            b"marked-attachment", maintype="application", subtype="octet-stream"
        )
        result = self.parse(msg.as_bytes(), "mhtml")
        self.assertEqual(result.profile.basic.name, "邮件候选人")
        self.assertNotIn("marked-attachment", result.raw_text)

    def test_xml_reads_fields_and_declines_doctype(self):
        xml = "<resume><name>合成候选人</name><email>sample@example.invalid</email></resume>"
        result = self.parse(xml.encode(), "xml")
        self.assertEqual(result.profile.basic.name, "合成候选人")
        self.assertEqual(result.profile.contacts[0].value, "sample@example.invalid")
        disallowed = b'<?xml version="1.0"?><!DOCTYPE resume [<!ENTITY placeholder "synthetic">]><resume>&placeholder;</resume>'
        self.assertEqual(self.parse(disallowed, "xml").failure_code, "FILE_DAMAGED")

    def test_docx_signature_and_wordprocessing_text(self):
        stream = BytesIO()
        with ZipFile(stream, mode="w") as document:
            document.writestr(
                "word/document.xml",
                '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
                "<w:body><w:p><w:r><w:t>姓名：</w:t></w:r><w:r><w:t>合成候选人</w:t>"
                "</w:r></w:p></w:body></w:document>",
            )
            document.writestr("word/media/fake.txt", "omit-attachment")
        blob = stream.getvalue()
        self.assertEqual(self.parse(blob, "docx").failure_code, "CLOUD_REQUIRED")
        self.assertEqual(docx_text(blob), "姓名：合成候选人")

    @staticmethod
    def pdf_bytes(*, password=None):
        pdf = PdfWriter()
        page = pdf.add_blank_page(width=612, height=792)
        pdf.add_blank_page(width=612, height=792)
        font = DictionaryObject(
            {
                NameObject("/Type"): NameObject("/Font"),
                NameObject("/Subtype"): NameObject("/Type1"),
                NameObject("/BaseFont"): NameObject("/Helvetica"),
            }
        )
        page[NameObject("/Resources")] = DictionaryObject(
            {NameObject("/Font"): DictionaryObject({NameObject("/F1"): font})}
        )
        stream = DecodedStreamObject()
        stream.set_data(b"BT /F1 12 Tf 20 750 Td (Name: Synthetic PDF) Tj ET")
        page[NameObject("/Contents")] = stream
        if password:
            pdf.encrypt(password)
        output = BytesIO()
        pdf.write(output)
        return output.getvalue()

    def test_pdf_requires_bailian_and_validates_encryption(self):
        result = self.parse(self.pdf_bytes(), "pdf")
        self.assertEqual(result.failure_code, "CLOUD_REQUIRED")
        encrypted = self.parse(self.pdf_bytes(password="synthetic"), "pdf")
        self.assertEqual(encrypted.failure_code, "FILE_ENCRYPTED")

    def test_pdf_no_text_notice_is_not_a_resume_or_reusable_body(self):
        self.parser.settings.resume_parser_cloud_enabled = True
        self.parser.cloud = Mock()
        for text in ("文档无可读文字", " 文档无可读文字。\n", "[[NO_TEXT]]", ""):
            with self.subTest(text=text):
                self.parser.cloud.document.return_value = (text, False)
                result = self.parse(self.pdf_bytes(), "pdf")
                self.assertEqual(result.failure_code, "TEXT_EMPTY")
                self.assertIsNone(result.raw_text)
                self.assertFalse(result.extraction_complete)
        self.parser.cloud.mapping.assert_not_called()

    def test_pdf_sidebar_and_stacked_history_use_the_original_page_lines(self):
        page_one = (
            "林样例\n28 岁 女\n求职意向：产品经理\n"
            "自我评价\n关注客户反馈。\n习惯用数据核对进度。\n"
            "求职意向\n期 望 职 位 产 品 经 理\n期望地点 杭州市\n"
            "期望薪资10000-15000元/\n月\n"
            "教育背景\n合成应用学院 产品设计 ·大专\n2 0 1 6 - 0 9 至 2 0 1 8 - 0 7\n"
            "合成应用学院产 品 设 计 · 中 专\n2013-09至2016-07\n"
            "工作经历\n合成产品有限公司\n项目经理2021——至今\n内容：\n"
            "协调产品交付。\n"
        )
        page_two = (
            "合 成 产 品 有 限 公 司 样 例 分 公 司\n"
            "运营专员2018-10至2020-10\n负责日常运营。\n"
            "业绩：完成区域销售目标。\n"
            "项目经历\n1 校 内 服 务 经 历 2016-09至2018-09\n组织合成活动。"
        )
        raw = page_one + page_two
        layout = [
            "自我评价",
            "关注客户反馈。",
            "求职意向",
            "工作经历",
            "合成产品有限公司",
        ]
        source = SourceText(
            raw,
            pages=[(0, len(page_one), 1), (len(page_one), len(raw), 2)],
            layout_lines=layout,
        )
        profile, evidence, warnings = map_local_profile(source)

        self.assertEqual(warnings, [])
        self.assertEqual(
            (profile.basic.name, profile.basic.reported_age, profile.basic.gender_code),
            ("林样例", 28, 2),
        )
        self.assertIsNone(profile.basic.current_location)
        self.assertEqual(len(profile.intents), 1)
        intent = profile.intents[0]
        self.assertEqual(
            (
                intent.expected_title,
                intent.expected_city,
                intent.salary_text,
                intent.salary_period,
            ),
            ("产品经理", "杭州市", "10000-15000元/月", 1),
        )
        self.assertEqual(
            [
                (row.education_level, row.start_date, row.end_date)
                for row in profile.education
            ],
            [
                (2, date(2016, 9, 1), date(2018, 7, 1)),
                (1, date(2013, 9, 1), date(2016, 7, 1)),
            ],
        )
        self.assertTrue(all(row.degree_name is None for row in profile.education))
        self.assertEqual(len(profile.work), 2)
        self.assertEqual(profile.work[0].position_title, "项目经理")
        self.assertEqual(profile.work[0].start_precision, 1)
        self.assertTrue(profile.work[0].is_ongoing)
        self.assertEqual(profile.work[0].work_content, "协调产品交付。")
        self.assertEqual(profile.work[1].company_name, "合成产品有限公司样例分公司")
        self.assertEqual(profile.work[1].work_content, "负责日常运营。")
        self.assertEqual(profile.work[1].work_achievements, "完成区域销售目标。")
        self.assertEqual(profile.projects[0].project_name, "校内服务经历")
        self.assertEqual(profile.projects[0].project_content, "组织合成活动。")
        self.assertEqual(
            profile.evaluation.summary, "关注客户反馈。\n习惯用数据核对进度。"
        )
        self.assertTrue(all(item.quote in raw for item in evidence))
        locations = {item.field: item.location for item in evidence}
        self.assertEqual(locations["intents.0.salaryPeriod"], "第 1 页")
        self.assertEqual(locations["work.1.companyName"], "第 2 页")
        self.assertEqual(locations["projects.0.projectContent"], "第 2 页")

    def test_pdf_inline_identity_and_sidebar_do_not_mix_with_main_sections(self):
        summary = "乐于沟通，能独立处理现场问题。"
        raw = (
            "联系方式\n13800138000\n求职信息\n期望薪资：6-7K\n"
            "HELLO\n林样例 女 | 22岁\n个人优势\n"
            f"{summary}\n工作经历\n"
            "合成服务有限公司  前台 2020.06-2022.09\n工作内容:\n1. 登记来访人员\n"
            "教育经历\n合成技术学校  中专/中技  2016-2019"
        )
        layout = raw.replace("期望薪资：6-7K\n", "").replace(
            summary, f"{summary}\n期望薪资：6-7K"
        )
        profile, evidence, warnings = map_local_profile(
            SourceText(raw, pages=[(0, len(raw), 1)], layout_lines=layout.splitlines())
        )
        self.assertEqual(warnings, [])
        self.assertEqual(
            (profile.basic.name, profile.basic.gender_code, profile.basic.reported_age),
            ("林样例", 2, 22),
        )
        self.assertEqual(profile.evaluation.summary, summary)
        self.assertEqual(profile.work[0].position_title, "前台")
        self.assertEqual(profile.work[0].work_content, "1. 登记来访人员")
        self.assertEqual(profile.education[0].education_level, 1)
        self.assertIsNone(profile.education[0].major_name)
        self.assertTrue(
            all(item.quote in raw and item.location == "第 1 页" for item in evidence)
        )

    def test_word_export_keeps_candidate_and_stacked_experience(self):
        content = (
            "简历下载于：2026年01月01日\n林样例点击此处联系候选人\n"
            "基本信息\n工作经历\n合成服务有限公司   前台\n"
            "4001-6000元/月   2020.06-2022.09  (2年3个月)\n"
            "工作描述：\n负责访客登记\n教育经历\n合成应用学院   市场营销\n"
            "2017.09 - 2020.06    大专    非全日制    统招"
        )
        profile, proof, _ = map_local_profile(SourceText(content))
        self.assertEqual(profile.basic.name, "林样例")
        self.assertEqual(profile.work[0].position_title, "前台")
        self.assertEqual(profile.work[0].work_content, "负责访客登记")
        self.assertEqual(profile.education[0].education_level, 2)
        self.assertIs(profile.education[0].is_full_time, False)
        self.assertIs(profile.education[0].is_unified_admission, True)
        self.assertEqual(
            {item.field: item.quote for item in proof}[
                "education.0.isUnifiedAdmission"
            ],
            "统招",
        )
        self.assertTrue(all(item.quote in content for item in proof))

    def test_local_education_modes_are_independent_and_conflicts_remain_unknown(self):
        content = (
            "教育经历\n学校：甲学院\n学历：本科（全日制、非统招）\n"
            "学校：乙大学\n学习形式：非全日制\n招生方式：统招\n"
            "学校：丙大学\n学历：普通本科\n"
            "学校：丁学院\n招生方式：统招\n招生方式：非统招\n"
            "工作经历\n公司：合成公司\n招生方式：统招"
        )
        profile, proof, _ = map_local_profile(SourceText(content))
        self.assertEqual(
            [
                (row.school_name, row.is_full_time, row.is_unified_admission)
                for row in profile.education
            ],
            [
                ("甲学院", True, False),
                ("乙大学", False, True),
                ("丙大学", None, None),
                ("丁学院", None, None),
            ],
        )
        self.assertNotIn(
            "education.3.isUnifiedAdmission", {item.field for item in proof}
        )

    def test_html_boss_summary_ignores_comments_and_keeps_row_pairing(self):
        content = (
            '<div class="base-info-single-detial"><!-- comment -->'
            '<span class="name-box">林样例</span><div>27岁</div></div>'
            '<ul class="work-content"><li><span class="time">2021.08-2022.10</span>'
            '<span class="value">合成服务有限公司 · 前台</span></li>'
            '<li><span class="time">2017-2020</span>'
            '<span class="value">合成应用学院 · 市场营销 · 大专</span></li></ul>'
        )
        result = self.parse(content.encode(), "html")
        self.assertIsNone(result.failure_code)
        self.assertEqual(result.profile.basic.name, "林样例")
        self.assertEqual(result.profile.basic.reported_age, 27)
        self.assertEqual(result.profile.work[0].position_title, "前台")
        self.assertEqual(result.profile.work[0].start_date, date(2021, 8, 1))
        self.assertEqual(result.profile.education[0].major_name, "市场营销")

    def test_image_requires_bailian_and_validates_file_integrity(self):
        output = BytesIO()
        Image.new("RGB", (32, 32)).save(output, "PNG")
        self.assertEqual(
            self.parse(output.getvalue(), "png").failure_code, "CLOUD_REQUIRED"
        )
        self.assertEqual(
            self.parse(b"\x89PNG\r\n\x1a\n", "png").failure_code, "FILE_DAMAGED"
        )
        self.assertEqual(self.parse(b"BMW is text", "txt").failure_code, None)

    def test_education_and_practice_sections_in_resume_transcript(self):
        raw = (
            "姓名：林样例\n毕业院校\n"
            "2021.9~2023.6  合成科技学院  计算机应用  本科\n"
            "主要课程：计算机系统结构\n"
            "2018.9~2021.6  合成职业学院  动漫设计  专科\n"
            "主要课程：动画制作\n"
            "实践经历\n校园经历\n2018.10~2019.10\n学生会成员\n"
            "参与校内活动宣传并制作海报。\n"
            "实习经历\n2021.4~2022.7\n合成商贸有限公司\n产品销售\n"
            "负责产品说明和客户沟通。\n"
            "社会实践：协助社区整理物资。\n"
            "<技能证书\n合成证书\n自我评价\n愿意学习。"
        )
        profile, evidence, _ = map_local_profile(
            SourceText(raw, pages=[(0, len(raw), 1)])
        )
        self.assertEqual(
            [
                (row.school_name, row.education_level, row.coursework)
                for row in profile.education
            ],
            [("合成科技学院", 3, "计算机系统结构"), ("合成职业学院", 2, "动画制作")],
        )
        self.assertEqual(len(profile.work), 3)
        self.assertEqual(profile.work[0].position_title, "学生会成员")
        self.assertEqual(profile.work[0].work_content, "参与校内活动宣传并制作海报。")
        self.assertEqual(
            (profile.work[1].position_title, profile.work[1].employment_type),
            ("产品销售", 3),
        )
        self.assertEqual(profile.work[1].start_date, date(2021, 4, 1))
        self.assertEqual(profile.work[1].work_content, "负责产品说明和客户沟通。")
        self.assertEqual(profile.work[2].work_content, "协助社区整理物资。")
        self.assertEqual(profile.evaluation.summary, "愿意学习。")
        self.assertTrue(all(item.quote in raw for item in evidence))

    def test_cloud_source_routes_documents_and_images_before_field_mapping(self):
        self.parser.settings.resume_parser_cloud_enabled = True
        docx = BytesIO()
        with ZipFile(docx, "w") as archive:
            archive.writestr("word/document.xml", "<synthetic />")
        image = BytesIO()
        Image.new("RGB", (32, 32)).save(image, "PNG")
        email = EmailMessage()
        email.set_content("姓名：林样例")
        mail = email.as_bytes()
        cases = (
            ("pdf", self.pdf_bytes(), "document"),
            ("docx", docx.getvalue(), "document"),
            ("eml", mail, "document"),
            ("png", image.getvalue(), "vision"),
            ("mhtml", mail, "local"),
            ("html", "<html><p>姓名：林样例</p></html>".encode(), "local"),
            (
                "xml",
                "<?xml version='1.0'?><resume><name>林样例</name></resume>".encode(),
                "local",
            ),
            ("txt", "姓名：林样例".encode(), "local"),
        )
        for suffix, blob, route in cases:
            with self.subTest(suffix=suffix):
                self.parser.cloud = Mock()
                transcript = "姓名：林样例"
                self.parser.cloud.document.return_value = (transcript, False)
                self.parser.cloud.vision.return_value = (transcript, False)
                self.parser.cloud.mapping.return_value = (
                    json.dumps({"profile": {}, "evidence": []}),
                    False,
                )
                result = self.parse(blob, suffix)
                self.assertIsNone(result.failure_code)
                if route == "document":
                    self.parser.cloud.document.assert_called_once()
                    self.assertEqual(
                        self.parser.cloud.document.call_args.args[2:], (blob, suffix)
                    )
                else:
                    self.parser.cloud.document.assert_not_called()
                if route == "vision":
                    self.parser.cloud.vision.assert_called_once()
                    self.assertEqual(
                        self.parser.cloud.vision.call_args.args[-1], "image/jpeg"
                    )
                else:
                    self.parser.cloud.vision.assert_not_called()
                self.assertEqual(
                    self.parser.cloud.mapping.call_args.args[2], result.raw_text
                )

    def test_ambiguity_empty_failed_and_reusable_raw_paths(self):
        result = self.parse("姓名：甲方\n姓名：乙方".encode(), "txt")
        self.assertTrue(any("多人" in warning for warning in result.warnings))
        self.assertEqual(self.parse(b"", "txt").failure_code, "TEXT_EMPTY")
        self.assertEqual(self.parse(None, "txt").failure_code, "ORIGINAL_MISSING")
        reused = self.parse(
            None,
            "pdf",
            reusable_raw_text="姓名：提取候选人",
            reusable_warnings=["曾部分识别"],
        )
        self.assertEqual(reused.profile.basic.name, "提取候选人")
        self.assertIn("曾部分识别", reused.warnings)

    def test_structured_input_reuses_source_without_cloud(self):
        result = self.parse(
            None,
            None,
            structured_content={
                "basic": {"name": "结构化候选人"},
                "work": [{"companyName": "测试公司"}],
            },
        )
        self.assertEqual(result.profile.basic.name, "结构化候选人")
        self.assertEqual(result.parser_version, "resume-structured-v1")
        self.assertTrue(
            any(item.field == "work.0.companyName" for item in result.evidence)
        )

    def test_cloud_mapping_discards_unproven_data_and_keeps_evidenced_fields(self):
        source = SourceText(
            "姓名：合成候选人\n工作时间：2021年\n期望薪资：12K–15K 元/月"
        )
        response = {
            "profile": {
                "basic": {"name": "合成候选人", "genderCode": 2},
                "work": [{"startDate": "2021年", "companyName": "虚构地点"}],
                "intents": [{"salaryText": "12K–15K 元/月", "salaryMin": "12"}],
            },
            "evidence": [
                {"field": "basic.name", "quote": "姓名：合成候选人"},
                {"field": "basic.genderCode", "quote": "姓名：合成候选人"},
                {"field": "work[0].startDate", "quote": "工作时间：2021年"},
                {"field": "work.0.companyName", "quote": "虚构地点"},
                {"field": "intents.0.salaryText", "quote": "期望薪资：12K–15K 元/月"},
            ],
        }
        profile, evidence, warnings = validate_mapped_profile(
            json.dumps(response), source
        )
        self.assertIsNone(profile.basic.gender_code)
        self.assertIsNone(profile.work[0].company_name)
        self.assertEqual(profile.work[0].start_precision, 1)
        self.assertEqual(profile.intents[0].salary_min, Decimal(12000))
        self.assertTrue(all(proof.quote in source.value for proof in evidence))
        self.assertTrue(warnings)

    def test_cloud_education_modes_require_same_row_and_complete_negative_marker(self):
        source = SourceText(
            "教育经历\n甲学院\n乙学院\n学习方式：非全日制\n招生方式：非统招"
        )
        response = {
            "profile": {
                "education": [
                    {"schoolName": "甲学院", "isFullTime": False},
                    {"schoolName": "乙学院", "isUnifiedAdmission": True},
                ]
            },
            "evidence": [
                {"field": "education.0.schoolName", "quote": "甲学院"},
                {"field": "education.0.isFullTime", "quote": "非全日制"},
                {"field": "education.1.schoolName", "quote": "乙学院"},
                {"field": "education.1.isUnifiedAdmission", "quote": "统招"},
            ],
        }
        profile, _, warnings = validate_mapped_profile(json.dumps(response), source)
        self.assertTrue(warnings)
        self.assertIsNone(profile.education[0].is_full_time)
        self.assertIsNone(profile.education[1].is_unified_admission)

        response["profile"]["education"][1]["isUnifiedAdmission"] = False
        response["evidence"][-1]["quote"] = "非统招"
        profile, _, _ = validate_mapped_profile(json.dumps(response), source)
        self.assertIs(profile.education[1].is_unified_admission, False)

        for phrase, marker, value in (
            ("不是统招", "统招", True),
            ("不属于统招", "统招", True),
            ("并非非统招", "非统招", False),
        ):
            with self.subTest(phrase=phrase):
                source = SourceText(f"教育经历\n乙学院\n招生方式：{phrase}")
                response["profile"]["education"] = [
                    {"schoolName": "乙学院", "isUnifiedAdmission": value}
                ]
                response["evidence"] = [
                    {"field": "education.0.schoolName", "quote": "乙学院"},
                    {"field": "education.0.isUnifiedAdmission", "quote": marker},
                ]
                profile, _, _ = validate_mapped_profile(json.dumps(response), source)
                self.assertIsNone(profile.education[0].is_unified_admission)

    def test_cloud_mapping_keeps_intent_evidence_in_the_candidates_own_option(self):
        applied = "应聘职位：合成航空接待\n应聘企业：合成机场\n工作地点：杭州"
        education = "期望职位：小学教师\n期望行业：学校教育\n工作性质：全职\n可到岗：2027年2月1日"
        front_desk = "期望职位：前台\n期望行业：办公设备\n工作性质：全职"
        source = SourceText(
            f"{applied}\n求职意向\n{education}\n{front_desk}\n教育经历\n专业：小学教育"
        )
        rows = [
            (
                {
                    "expectedTitle": "合成航空接待",
                    "expectedIndustry": "学校教育",
                    "expectedCity": "杭州",
                },
                {
                    "expectedTitle": "合成航空接待",
                    "expectedIndustry": education,
                    "expectedCity": "工作地点：杭州",
                },
            ),
            (
                {
                    "expectedTitle": "小学教师",
                    "expectedIndustry": "学校教育",
                    "expectedJobType": 1,
                    "availableOn": "2027-02-01",
                },
                {
                    "expectedTitle": education,
                    "expectedIndustry": education,
                    "expectedJobType": "工作性质：全职",
                    "availableOn": "可到岗：2027年2月1日",
                },
            ),
            (
                {
                    "expectedTitle": "前台",
                    "expectedIndustry": "办公设备",
                    "expectedJobType": 1,
                    "availableOn": "2027-02-01",
                    "expectedFunction": "小学教育",
                },
                {
                    "expectedTitle": front_desk,
                    "expectedIndustry": front_desk,
                    "expectedJobType": "工作性质：全职",
                    "availableOn": education + "\n" + front_desk,
                    "expectedFunction": "专业：小学教育",
                },
            ),
        ]
        payload = {
            "profile": {"intents": [values for values, _ in rows]},
            "evidence": [
                {"field": f"intents.{index}.{key}", "quote": quote}
                for index, (_, quotes) in enumerate(rows)
                for key, quote in quotes.items()
            ],
        }

        result = validate_structured_mapping(json.dumps(payload), source)

        teacher, reception = result.profile.intents
        self.assertEqual(
            (teacher.expected_title, teacher.expected_industry),
            ("小学教师", "学校教育"),
        )
        self.assertEqual(teacher.available_on, date(2027, 2, 1))
        self.assertEqual(
            (reception.expected_title, reception.expected_industry),
            ("前台", "办公设备"),
        )
        self.assertEqual(
            (teacher.expected_job_type, reception.expected_job_type), (1, 1)
        )
        self.assertIsNone(reception.available_on)
        self.assertNotIn("expectedFunction", reception.model_dump(by_alias=True))
        proof = {item.field: item for item in result.evidence}
        self.assertEqual(proof["intents.0.expectedJobType"].location, "第 7 行")
        self.assertEqual(proof["intents.1.expectedJobType"].location, "第 11 行")
        self.assertNotIn("intents.2.expectedTitle", proof)

    def test_local_mapping_excludes_the_application_header_from_intents(self):
        source = (
            "应聘职位：合成航空接待\n应聘企业：合成机场\n工作地点：杭州\n"
            "求职意向\n期望职位：小学教师\n期望行业：学校教育\n"
            "期望工作性质：全职\n到岗时间：随时到岗"
        )

        profile, evidence, _ = map_local_profile(SourceText(source))

        (intent,) = profile.intents
        self.assertEqual(intent.expected_title, "小学教师")
        self.assertEqual(intent.expected_industry, "学校教育")
        self.assertEqual((intent.expected_job_type, intent.notice_period_days), (1, 0))
        self.assertIsNone(intent.expected_city)
        self.assertNotIn("工作地点：杭州", [item.quote for item in evidence])

    def test_legacy_application_intent_metadata_requires_exact_and_unchanged_proof(
        self,
    ):
        applied = "应聘职位：前台"
        declared = "期望职位：前台"
        body = f"{applied}\n应聘企业：合成机场\n求职意向\n{declared}"
        profile = ResumeProfile.model_validate(
            {"intents": [{"expectedTitle": "前台"}, {"expectedTitle": "前台"}]}
        )
        parsed = {
            "profile": {
                "intents": [{"expected_title": "前台"}, {"expectedTitle": "前台"}]
            },
            "evidence": [
                {"field": "intents.0.expectedTitle", "quote": applied},
                {"field": "intents.1.expectedTitle", "quote": declared},
            ],
        }

        self.assertEqual(application_header_intent_indexes(profile, body, parsed), [0])
        self.assertEqual(len(profile.intents), 2)

        parsed["evidence"][0]["quote"] = "前台"
        self.assertEqual(application_header_intent_indexes(profile, body, parsed), [])
        parsed["evidence"][0]["quote"] = body
        self.assertEqual(application_header_intent_indexes(profile, body, parsed), [])
        parsed["evidence"][0]["quote"] = applied
        profile.intents[0].expected_title = "人工确认的意向"
        self.assertEqual(application_header_intent_indexes(profile, body, parsed), [])

    def test_resume_markdown_prompts_are_loadable(self):
        for name in get_args(ResumePrompt):
            with self.subTest(prompt=name):
                self.assertTrue(read_prompt(name))

    def test_structured_mapping_retains_exact_certificate_and_award_dates(self):
        certificate = "2024年2月3日取得合成培训证书。"
        award = "2024年5月1日获得合成优秀奖。"
        payload = {
            "profile": {
                "certificates": [
                    {"certificateName": "合成培训证书", "issuedOn": "2024-02-03"}
                ],
                "awards": [{"awardName": "合成优秀奖", "awardedOn": "2024-05-01"}],
            },
            "evidence": [
                {"field": "certificates.0.certificateName", "quote": certificate},
                {"field": "certificates.0.issuedOn", "quote": certificate},
                {"field": "awards.0.awardName", "quote": award},
                {"field": "awards.0.awardedOn", "quote": award},
            ],
        }
        result = validate_structured_mapping(
            json.dumps(payload), SourceText(f"{certificate}\n{award}")
        )
        self.assertEqual(result.warnings, [])
        self.assertEqual(result.profile.certificates[0].issued_on, date(2024, 2, 3))
        self.assertEqual(result.profile.awards[0].awarded_on, date(2024, 5, 1))

    def test_non_resume_flag_rejects_even_an_incidental_name(self):
        self.parser.settings.resume_parser_cloud_enabled = True
        self.parser.cloud = Mock()
        self.parser.cloud.mapping.return_value = (
            json.dumps(
                {
                    "profile": {"basic": {"name": "合成联系人"}},
                    "evidence": [{"field": "basic.name", "quote": "合成联系人"}],
                    "notResume": True,
                    "multiplePeople": False,
                }
            ),
            False,
        )
        source = "参展须知，报名请联系合成联系人。"
        result = self.parse(source.encode(), "txt")
        self.parser.cloud.mapping.assert_called_once()
        self.assertEqual(result.failure_code, "NOT_RESUME")
        self.assertIn("非简历", result.failure_reason)
        self.assertIsNone(result.profile)
        self.assertEqual(result.raw_text, source)

    def test_standard_mapping_keeps_explicit_work_facts_in_one_call(self):
        self.parser.settings.resume_parser_cloud_enabled = True
        self.parser.cloud = Mock()
        responsibilities = "本人使用 Excel 处理售后咨询。"
        source = f"姓名：合成候选人\n原职称：销售专员\n{responsibilities}"
        payload = {
            "profile": {
                "basic": {"name": "合成候选人"},
                "work": [
                    {"positionTitle": "销售专员", "responsibilities": responsibilities}
                ],
            },
            "evidence": [
                {"field": "basic.name", "quote": "姓名：合成候选人"},
                {"field": "work.0.positionTitle", "quote": "原职称：销售专员"},
                {"field": "work.0.responsibilities", "quote": responsibilities},
            ],
            "multiplePeople": False,
            "notResume": False,
        }
        self.parser.cloud.mapping.return_value = (json.dumps(payload), False)

        result = self.parse(source.encode(), "txt")

        self.parser.cloud.mapping.assert_called_once()
        self.assertFalse(self.parser.cloud.mapping.call_args.kwargs["repair"])
        self.assertIsNone(result.failure_code)
        self.assertEqual(result.profile.work[0].position_title, "销售专员")
        self.assertEqual(result.profile.work[0].responsibilities, responsibilities)
        self.assertNotIn(
            "functionName", result.profile.work[0].model_dump(by_alias=True)
        )
        self.assertIsNone(result.profile.work[0].industry_name)
        self.assertEqual(
            {(item.field, item.quote) for item in result.evidence},
            {(item["field"], item["quote"]) for item in payload["evidence"]},
        )

    def test_evidence_and_project_link_follow_verified_work_index(self):
        source = SourceText("公司：合成科技\n协助处理客诉。\n为合成科技部署业务系统。")
        payload = {
            "profile": {
                "work": [
                    {"positionTitle": "无证据的岗位"},
                    {"companyName": "合成科技", "responsibilities": "协助处理客诉。"},
                ],
                "projects": [
                    {"projectContent": "为合成科技部署业务系统。", "workIndex": 1},
                ],
            },
            "evidence": [
                {"field": "work.1.companyName", "quote": "公司：合成科技"},
                {"field": "work.1.responsibilities", "quote": "协助处理客诉。"},
                {
                    "field": "projects.0.projectContent",
                    "quote": "为合成科技部署业务系统。",
                },
                {"field": "projects.0.workIndex", "quote": "为合成科技部署业务系统。"},
            ],
        }

        result = validate_structured_mapping(json.dumps(payload), source)

        self.assertEqual(len(result.profile.work), 1)
        self.assertEqual(result.profile.projects[0].work_index, 0)
        self.assertEqual(
            {item.field: item.quote for item in result.evidence},
            {
                "work.0.companyName": "公司：合成科技",
                "work.0.responsibilities": "协助处理客诉。",
                "projects.0.projectContent": "为合成科技部署业务系统。",
                "projects.0.workIndex": "为合成科技部署业务系统。",
            },
        )

    def test_cloud_mapping_keeps_independent_fields_with_invalid_contacts_and_extra_keys(
        self,
    ):
        source = (
            "姓名：合成候选人\n工作经历：合成科技｜开发工程师\n"
            "专业技能：熟练使用 Python\n累计工作月数：24\n"
            "手机：138****8000\n邮箱：格式不完整\n"
            "联系邮箱：candidate@example.com\n联系电话：+86 139-0013-9000"
        )
        response = {
            "profile": {
                "basic": {"name": "合成候选人", "totalWorkMonths": 24},
                "work": [{"companyName": "合成科技", "positionTitle": "开发工程师"}],
                "skills": [
                    {"skillType": 1, "skillName": "Python", "proficiencyText": "熟练"}
                ],
                "contacts": [
                    {"contactType": 1, "value": "138****8000"},
                    {"contactType": 2, "value": "格式不完整"},
                    {"contactType": 2, "value": "candidate@example.com"},
                    {"contactType": 1, "value": "+86 139-0013-9000"},
                ],
            },
            "evidence": [
                {"field": field, "quote": quote}
                for field, quote in (
                    ("basic.name", "姓名：合成候选人"),
                    ("basic.totalWorkMonths", "累计工作月数：24"),
                    ("work.0.companyName", "合成科技"),
                    ("work.0.positionTitle", "开发工程师"),
                    ("skills.0.skillType", "专业技能：熟练使用 Python"),
                    ("skills.0.skillName", "Python"),
                    ("skills.0.proficiencyText", "熟练"),
                    ("contacts.0.value", "手机：138****8000"),
                    ("contacts.1.value", "邮箱：格式不完整"),
                    ("contacts.2.value", "candidate@example.com"),
                    ("contacts[3].value", "+86 139-0013-9000"),
                )
            ],
        }
        self.parser.settings.resume_parser_cloud_enabled = True
        self.parser.cloud = Mock()
        self.parser.cloud.mapping.return_value = (json.dumps(response), False)

        result = self.parse(None, "pdf", reusable_raw_text=source)

        self.assertIsNone(result.failure_code)
        self.assertEqual(result.profile.basic.name, "合成候选人")
        self.assertIsNone(result.profile.basic.total_work_months)
        self.assertEqual(result.profile.work[0].company_name, "合成科技")
        self.assertEqual(result.profile.work[0].position_title, "开发工程师")
        self.assertEqual(result.profile.skills[0].skill_name, "Python")
        self.assertEqual(
            [contact.value for contact in result.profile.contacts],
            ["candidate@example.com", "13900139000"],
        )
        quotes = {item.field: item.quote for item in result.evidence}
        self.assertEqual(quotes["contacts.0.value"], "candidate@example.com")
        self.assertEqual(quotes["contacts.1.value"], "+86 139-0013-9000")
        self.assertNotIn("contacts.2.value", quotes)
        self.assertNotIn("basic.totalWorkMonths", quotes)
        self.assertNotIn("skills.0.proficiencyText", quotes)
        self.assertTrue(all(quote in source for quote in quotes.values()))

    def test_cloud_mapping_sanitization_does_not_reinstate_ungrounded_fields(self):
        source = SourceText("姓名：合成候选人\n技能：熟练使用 Python")
        response = {
            "profile": {
                "basic": {"name": "无证据姓名"},
                "work": [{"companyName": "无证据公司"}],
                "skills": [
                    {"skillType": 1, "skillName": "Python", "proficiencyText": "熟练"}
                ],
            },
            "evidence": [
                {"field": "basic.name", "quote": "姓名：合成候选人"},
                {"field": "work.0.companyName", "quote": "无证据公司"},
                {"field": "skills.0.skillType", "quote": "技能：熟练使用 Python"},
                {"field": "skills.0.skillName", "quote": "Python"},
            ],
        }
        profile, evidence, _ = validate_mapped_profile(json.dumps(response), source)

        self.assertIsNone(profile.basic.name)
        self.assertFalse(profile.work)
        self.assertEqual(profile.skills[0].skill_name, "Python")
        self.assertFalse(
            any(item.field.startswith(("basic.", "work.")) for item in evidence)
        )
        with self.assertRaises(ValidationError):
            ResumeProfile.model_validate({"skills": response["profile"]["skills"]})

    def test_extraction_prompt_examples_pass_profile_and_evidence_validation(self):
        instruction = mapping_instruction()
        self.assertNotIn("{profile_schema}", instruction)
        blocks = re.findall(
            r"^```json\n(.*?)^```$", instruction, re.MULTILINE | re.DOTALL
        )
        self.assertGreaterEqual(len(blocks), 5)
        *examples, schema = blocks
        schema = json.loads(schema)
        manual_schema = ResumeProfile.model_json_schema()
        self.assertIn("totalWorkMonths", manual_schema["$defs"]["Basic"]["properties"])
        self.assertNotIn("totalWorkMonths", schema["$defs"]["Basic"]["properties"])
        for section in manual_schema["$defs"].values():
            for field in DO_NOT_PREDICT:
                section["properties"].pop(field, None)
        # Compare all constraints independently of labels used only in the API.
        # The parser should receive exactly the three field-level extraction hints.
        hints = {
            (section, key): spec["description"]
            for section, model in schema["$defs"].items()
            for key, spec in model["properties"].items()
            if "description" in spec
        }
        expected = {
            ("Basic", "genderCode"),
            ("Education", "isUnifiedAdmission"),
            ("Intent", "expectedCityCode"),
        }
        self.assertEqual(
            hints,
            {
                (section, key): manual_schema["$defs"][section]["properties"][key][
                    "description"
                ]
                for section, key in expected
            },
        )
        for contract in (schema, manual_schema):
            for model in [contract, *contract["$defs"].values()]:
                model.pop("description", None)
                for spec in model["properties"].values():
                    spec.pop("description", None)
        self.assertEqual(schema, manual_schema)

        for request, response in zip(examples[::2], examples[1::2], strict=True):
            source = SourceText(json.loads(request)["sourceText"])
            with self.subTest(source=source.value):
                profile, evidence, warnings = validate_mapped_profile(response, source)
                expected = json.loads(response)
                self.assertEqual(
                    set(expected),
                    {"profile", "evidence", "multiplePeople", "notResume"},
                )
                self.assertEqual(warnings, [])
                self.assertEqual(
                    profile.model_dump(
                        mode="json",
                        by_alias=True,
                        exclude_unset=True,
                        exclude_none=True,
                    ),
                    expected["profile"],
                )
                self.assertEqual(
                    {(item.field, item.quote) for item in evidence},
                    {(item["field"], item["quote"]) for item in expected["evidence"]},
                )

    def test_cloud_repair_and_transient_failure_keep_original_for_retry(self):
        self.parser.settings.resume_parser_cloud_enabled = True
        self.parser.cloud = Mock()
        self.parser.cloud.mapping.side_effect = [
            ("invalid json", False),
            (
                json.dumps(
                    {
                        "profile": {"basic": {"name": "合成候选人"}},
                        "evidence": [
                            {"field": "basic.name", "quote": "姓名：合成候选人"}
                        ],
                    }
                ),
                False,
            ),
        ]
        result = self.parse("姓名：合成候选人".encode(), "txt")
        self.assertEqual(result.profile.basic.name, "合成候选人")
        self.assertTrue(self.parser.cloud.mapping.call_args.kwargs["repair"])
        self.parser.cloud.mapping.side_effect = CloudError("CLOUD_BUSY", transient=True)
        result = self.parse("姓名：合成候选人".encode(), "txt")
        self.assertTrue(result.transient)
        self.assertIsNone(result.profile)
        self.assertEqual(result.raw_text, "姓名：合成候选人")


class ResumeCloudFilesContractTests(unittest.TestCase):
    def cloud(self, handler, *, settings=None):
        engine = create_engine("sqlite://")
        self.addCleanup(engine.dispose)
        if settings is None:
            settings = ResumeTestSettings(dashscope_api_key="synthetic-key")
        return CloudResume(settings, engine, transport=httpx.MockTransport(handler))

    def test_resume_environment_controls_cloud_request_parameters(self):
        environment = {
            "DASHSCOPE_API_KEY": "synthetic-key",
            "DASHSCOPE_COMPATIBLE_BASE_URL": "https://cloud.example.invalid/compatible-mode/v1",
            "RESUME_PARSER_CLOUD_ENABLED": "true",
            "RESUME_VISION_MODEL": "synthetic-vision",
            "RESUME_DOCUMENT_MODEL": "synthetic-document",
            "RESUME_MAPPING_MODEL": "synthetic-mapping",
            "RESUME_VISION_MAX_TOKENS": "101",
            "RESUME_DOCUMENT_MAX_TOKENS": "202",
            "RESUME_MAPPING_MAX_TOKENS": "303",
            "RESUME_MAPPING_TEMPERATURE": "0.4",
            "RESUME_MAPPING_ENABLE_THINKING": "true",
        }
        payloads = []
        elapsed = 0.0

        def handler(request):
            nonlocal elapsed
            if request.url.path.endswith("/chat/completions"):
                self.assertEqual(request.method, "POST")
                payloads.append(json.loads(request.content))
                elapsed += 2
                usage = [
                    {"prompt_tokens": 80, "completion_tokens": 20, "total_tokens": 100},
                    {"total_tokens": 200},
                    {"prompt_tokens": 250, "completion_tokens": 50},
                    {"input_tokens": 200, "output_tokens": 50},
                ][len(payloads) - 1]
                return httpx.Response(
                    200,
                    json={"choices": [{"message": {"content": "{}"}}], "usage": usage},
                )
            if request.method == "POST":
                elapsed += 10
                return httpx.Response(200, json={"id": "file-upload"})
            if request.method == "GET":
                elapsed += 1
                return httpx.Response(200, json={"status": "processed"})
            self.assertEqual(request.method, "DELETE")
            elapsed += 5
            return httpx.Response(200, json={"deleted": True})

        with patch.dict(os.environ, environment, clear=True):
            settings = Settings(_env_file=None)
        self.assertTrue(settings.resume_parser_cloud_enabled)
        cloud = self.cloud(handler, settings=settings)
        parsing = ParseStageConsumption()
        mapping = ParseStageConsumption()
        start = datetime(2026, 12, 11, 4, tzinfo=UTC)
        with (
            patch.object(cloud, "_deadline", return_value=monotonic() + 10),
            patch("app.services.resume.parse_consumption.datetime") as clock,
        ):
            clock.now.side_effect = lambda tz: (
                start + timedelta(seconds=elapsed)
            ).astimezone(tz)
            with measure_stage(parsing):
                cloud.vision(7, b"test image", "image/jpeg")
                cloud.document({"id": 12}, 7, b"test document", "pdf")
            with measure_stage(mapping):
                cloud.mapping(7, "synthetic instruction", "synthetic source")
                cloud.mapping(
                    7, "synthetic instruction", "synthetic source", repair=True
                )

        self.assertEqual(parsing.started_at, start)
        self.assertEqual(parsing.finished_at, start + timedelta(seconds=20))
        self.assertEqual(mapping.started_at, parsing.finished_at)
        self.assertEqual(mapping.finished_at, start + timedelta(seconds=24))
        self.assertEqual(
            parsing.token_usage,
            {"input_tokens": None, "output_tokens": None, "total_tokens": 300},
        )
        self.assertEqual(
            mapping.token_usage,
            {"input_tokens": 450, "output_tokens": 100, "total_tokens": 550},
        )
        self.assertEqual(
            [(payload["model"], payload["max_tokens"]) for payload in payloads],
            [
                ("synthetic-vision", 101),
                ("synthetic-document", 202),
                ("synthetic-mapping", 303),
                ("synthetic-mapping", 303),
            ],
        )
        vision, document, mapping, repair = payloads
        self.assertEqual(vision["messages"][0]["content"][0]["type"], "image_url")
        self.assertEqual(
            vision["messages"][0]["content"][1]["text"], read_prompt("parse_visual")
        )
        self.assertEqual(
            document["messages"],
            [
                {"role": "system", "content": read_prompt("parse_file")},
                {"role": "system", "content": "fileid://file-upload"},
                {"role": "user", "content": "请转写本次附带简历文档的可读原文。"},
            ],
        )
        self.assertEqual(mapping["temperature"], 0.4)
        self.assertIs(mapping["enable_thinking"], True)
        self.assertEqual(mapping["response_format"], {"type": "json_object"})
        self.assertEqual(mapping["messages"][0]["content"], "synthetic instruction")
        self.assertEqual(
            repair["messages"][0]["content"],
            "synthetic instruction\n\n" + read_prompt("struct_mapping_additional"),
        )
        self.assertEqual(repair["messages"][1:], mapping["messages"][1:])

    def test_resume_cloud_timeout_honors_configuration_and_lease(self):
        cases = (
            ({"DASHSCOPE_TIMEOUT_SECONDS": "30"}, 240, 120),
            ({"DASHSCOPE_TIMEOUT_SECONDS": "180"}, 240, 180),
            ({"RESUME_CLOUD_TIMEOUT_SECONDS": "45"}, 240, 45),
            ({"RESUME_CLOUD_TIMEOUT_SECONDS": "120"}, 15, 15),
        )
        for config, remaining, timeout in cases:
            with self.subTest(config=config, remaining=remaining):
                handler = Mock(return_value=httpx.Response(200, json={}))
                with patch.dict(os.environ, config, clear=True):
                    settings = Settings(
                        _env_file=None, dashscope_api_key="synthetic-key"
                    )
                cloud = self.cloud(handler, settings=settings)
                with (
                    patch("app.services.resume.cloud.monotonic", return_value=100),
                    cloud._client() as client,
                ):
                    cloud._request(client, 100 + remaining, "GET", "files")
                request = handler.call_args.args[0]
                self.assertEqual(request.extensions["timeout"]["read"], timeout)

    def test_cloud_request_log_records_timings_without_resume_data(self):
        provider_id = "60fcc51e-1b18-40b2-81bd-df7fd011be80"

        def handler(request):
            trace = request.extensions["trace"]
            for span in (
                "connection.connect_tcp",
                "connection.start_tls",
                "http11.send_request_headers",
                "http11.send_request_body",
                "http11.receive_response_headers",
                "http11.receive_response_body",
            ):
                trace(f"{span}.started", {"request": request})
                trace(f"{span}.complete", {"return_value": "private-trace-value"})
            return httpx.Response(
                200,
                headers={
                    "X-Request-Id": provider_id,
                    "Server-Timing": 'processing;dur=123.4, other;desc="private-timing"',
                    "X-Private-Header": "private-header-value",
                },
                json={
                    "id": "completion-private-id",
                    "choices": [{"message": {"content": "private-model-output"}}],
                },
            )

        cloud = self.cloud(handler)
        mapping = ParseStageConsumption()
        with (
            patch.object(cloud, "_deadline", return_value=monotonic() + 30),
            self.assertLogs("app.services.resume.cloud", level="INFO") as logs,
            measure_stage(mapping),
        ):
            self.assertEqual(
                cloud.mapping(7, "private-instruction", "private-resume-text"),
                ("private-model-output", False),
            )
        self.assertEqual(
            mapping.token_usage,
            {"input_tokens": None, "output_tokens": None, "total_tokens": None},
        )
        self.assertEqual(len(logs.records), 1)
        log = logs.records[0].getMessage()
        for part in (
            "task_id=7",
            "operation=mapping",
            "outcome=success",
            "http_status=200",
            f"provider_request_id={provider_id}",
            "provider_processing_ms=123.4",
        ):
            self.assertIn(part, log)
        for field in (
            "connect_ms",
            "send_ms",
            "wait_headers_ms",
            "read_body_ms",
            "elapsed_ms",
            "timeout_ms",
            "lease_remaining_ms",
        ):
            self.assertRegex(log, rf"\b{field}=\d")
        self.assertNotIn("private-", log)
        self.assertNotIn("synthetic-key", log)

    def test_cloud_client_timeout_log_records_failed_phase_without_payload(self):
        def handler(request):
            trace = request.extensions["trace"]
            phase = "http11.receive_response_headers"
            trace(f"{phase}.started", {"request": request})
            failure = httpx.ReadTimeout("private-remote-error", request=request)
            trace(f"{phase}.failed", {"exception": failure})
            raise failure

        cloud = self.cloud(handler)
        with (
            cloud._client() as client,
            self.assertLogs("app.services.resume.cloud", level="WARNING") as logs,
            self.assertRaises(CloudError) as error,
        ):
            cloud._request(
                client,
                monotonic() + 30,
                "POST",
                "files?api_key=private-query-value",
                task_id=7,
                operation="document_upload",
                files={
                    "file": (
                        "private-original-filename.pdf",
                        b"private-binary-payload",
                        "application/pdf",
                    )
                },
            )
        self.assertEqual(error.exception.code, "CLOUD_TIMEOUT")
        self.assertTrue(error.exception.transient)
        self.assertEqual(len(logs.records), 1)
        log = logs.records[0].getMessage()
        for part in (
            "task_id=7",
            "operation=document_upload",
            "outcome=client_timeout",
            "timeout_phase=wait_headers",
        ):
            self.assertIn(part, log)
        self.assertRegex(log, r"\bwait_headers_ms=\d")
        self.assertNotIn("private-", log)

    def test_cloud_request_log_distinguishes_provider_and_lease_timeout(self):
        provider_id = "442704ca-be72-4da1-8c88-0cdec97db3bb"
        handler = Mock(
            return_value=httpx.Response(
                408,
                headers={"X-Request-Id": "private invalid provider ID"},
                json={"request_id": provider_id, "message": "private error detail"},
            )
        )
        cloud = self.cloud(handler)
        with cloud._client() as client:
            with (
                self.assertLogs("app.services.resume.cloud", level="WARNING") as logs,
                self.assertRaises(CloudError) as error,
            ):
                cloud._request(
                    client,
                    monotonic() + 30,
                    "GET",
                    "files/private-file-id",
                    task_id=7,
                    operation="document_status",
                )
            self.assertEqual(error.exception.code, "CLOUD_TIMEOUT")
            self.assertEqual(error.exception.status, 408)
            log = logs.records[0].getMessage()
            self.assertIn("outcome=provider_timeout", log)
            self.assertIn("http_status=408", log)
            self.assertIn(f"provider_request_id={provider_id}", log)
            self.assertNotIn("private", log)
            with (
                self.assertLogs("app.services.resume.cloud", level="WARNING") as logs,
                self.assertRaises(CloudError) as error,
            ):
                cloud._request(
                    client,
                    monotonic() - 1,
                    "GET",
                    "files/private-file-id",
                    task_id=7,
                    operation="document_status",
                )
            self.assertEqual(error.exception.code, "CLOUD_TIMEOUT")
            self.assertIn("outcome=lease_timeout", logs.records[0].getMessage())
            self.assertEqual(handler.call_count, 1)

    def test_cloud_error_body_log_does_not_change_http_outcome(self):
        body_read_timeouts = []

        class StalledBody(httpx.SyncByteStream):
            def __init__(self, request):
                self.request = request

            def __iter__(self):
                body_read_timeouts.append(self.request.extensions["timeout"]["read"])
                yield b'{"'
                raise httpx.ReadTimeout("private body read detail")

        def handler(request):
            return httpx.Response(
                408,
                headers={"Content-Type": "application/json", "Content-Length": "64"},
                stream=StalledBody(request),
            )

        cloud = self.cloud(handler)
        with (
            cloud._client() as client,
            self.assertLogs("app.services.resume.cloud", level="WARNING") as logs,
            self.assertRaises(CloudError) as error,
        ):
            cloud._request(
                client,
                monotonic() + 30,
                "GET",
                "files/private-file-id",
                task_id=7,
                operation="document_status",
            )
        self.assertEqual(error.exception.code, "CLOUD_TIMEOUT")
        self.assertEqual(error.exception.status, 408)
        self.assertEqual(len(body_read_timeouts), 1)
        self.assertGreater(body_read_timeouts[0], 0)
        self.assertLessEqual(body_read_timeouts[0], 1)
        log = logs.records[0].getMessage()
        self.assertIn("outcome=provider_timeout", log)
        self.assertNotIn("private", log)

    def test_document_retry_preserves_timeout_and_busy_errors(self):
        for status, code in ((408, "CLOUD_TIMEOUT"), (429, "CLOUD_BUSY")):
            with self.subTest(status=status):

                def handler(request, http_status=status):
                    if request.url.path.endswith("/chat/completions"):
                        return httpx.Response(http_status)
                    if request.method == "POST":
                        return httpx.Response(200, json={"id": "file-upload"})
                    if request.method == "GET":
                        return httpx.Response(200, json={"status": "processed"})
                    return httpx.Response(200, json={"deleted": True})

                handler = Mock(side_effect=handler)
                cloud = self.cloud(handler)
                with (
                    patch.object(cloud, "_deadline", return_value=monotonic() + 90),
                    patch("app.services.resume.cloud.sleep"),
                    self.assertRaises(CloudError) as error,
                ):
                    cloud.document({"id": 12}, 7, b"test document", "pdf")
                self.assertEqual(error.exception.code, code)
                self.assertEqual(error.exception.status, status)
                self.assertTrue(error.exception.transient)
                requests = [
                    (call.args[0].method, call.args[0].url.path)
                    for call in handler.call_args_list
                ]
                self.assertGreater(
                    requests.count(("POST", "/compatible-mode/v1/chat/completions")), 1
                )
                self.assertEqual(
                    requests[-1], ("DELETE", "/compatible-mode/v1/files/file-upload")
                )

    def test_document_deletes_file_even_when_transcription_fails(self):
        requests = []

        def handler(request):
            requests.append((request.method, request.url.path))
            if request.method == "POST":
                return httpx.Response(200, json={"id": "file-upload"})
            if request.method == "GET":
                return httpx.Response(200, json={"status": "error"})
            return httpx.Response(200, json={"deleted": True})

        cloud = self.cloud(handler)
        with (
            patch.object(cloud, "_deadline", return_value=monotonic() + 10),
            self.assertRaises(CloudError) as error,
        ):
            cloud.document({"id": 12}, 7, b"test document", "pdf")
        self.assertEqual(error.exception.code, "CLOUD_REJECTED")
        self.assertEqual(
            requests[-1], ("DELETE", "/compatible-mode/v1/files/file-upload")
        )

    def test_upload_timeout_recovers_only_the_exact_remote_name(self):
        filename = ""
        deleted = []
        listed = []

        def handler(request):
            nonlocal filename
            if request.method == "POST":
                filename = re.search(rb'filename="([^"]+)"', request.read())[1].decode(
                    "ascii"
                )
                raise httpx.ReadTimeout("synthetic timeout")
            if request.method == "GET":
                rows = [
                    {
                        "id": "file-other",
                        "filename": filename + ".bak",
                        "purpose": "file-extract",
                    }
                ]
                if listed:
                    rows.append(
                        {
                            "id": "file-match",
                            "filename": filename,
                            "purpose": "file-extract",
                        }
                    )
                listed.append(request.url.path)
                return httpx.Response(200, json={"data": rows, "has_more": False})
            deleted.append(request.url.path.rsplit("/", 1)[1])
            return httpx.Response(200, json={"deleted": True})

        cloud = self.cloud(handler)
        with (
            patch.object(cloud, "_deadline", return_value=monotonic() + 10),
            patch("app.services.resume.cloud.sleep"),
            patch("app.services.resume.cloud.log_job_step") as log_step,
            self.assertRaises(CloudError) as error,
        ):
            cloud.document({"id": 12}, 7, b"test document", "pdf")
        self.assertEqual(error.exception.code, "CLOUD_TIMEOUT")
        self.assertEqual(len(listed), 2)
        self.assertEqual(deleted, ["file-match"])
        log_step.assert_any_call(
            "Bailian resume request task_id=%s operation=%s outcome=%s "
            "http_status=%s elapsed_ms=%d",
            7,
            "document_upload",
            "client_timeout",
            "-",
            ANY,
        )
        log_step.assert_any_call(
            "Bailian resume upload cleanup task_id=%d "
            "operation=document_delete outcome=success elapsed_ms=%d",
            7,
            ANY,
        )
        self.assertNotIn("file-match", str(log_step.call_args_list))
        self.assertNotIn(filename, str(log_step.call_args_list))

    def test_reconciliation_ignores_active_tasks_fresh_uploads_and_other_namespaces(
        self,
    ):
        deleted = []

        def handler(request):
            if request.method == "DELETE":
                deleted.append(request.url.path.rsplit("/", 1)[1])
                return httpx.Response(200, json={"deleted": True})
            return httpx.Response(200, json={"data": rows, "has_more": False})

        cloud = self.cloud(handler)
        now = int(time())
        old = now - 10_000
        token = "a" * 32
        rows = [
            {"id": remote_id, "filename": name, "purpose": "file-extract"}
            for remote_id, name in (
                ("file-expired", f"{cloud._file_prefix}7-{old}-{token}.pdf"),
                ("file-active", f"{cloud._file_prefix}8-{old}-{token}.pdf"),
                ("file-recent", f"{cloud._file_prefix}7-{now}-{token}.pdf"),
                ("file-other", f"resume-{'b' * 24}-7-{old}-{token}.pdf"),
            )
        ]
        with (
            patch.object(cloud, "_active_tasks", return_value={8}) as active,
            patch("app.services.resume.cloud.log_job_step") as log_step,
        ):
            self.assertEqual(cloud.cleanup(10), {"deleted": 1, "deferred": 0})
        active.assert_called_once_with({7, 8})
        self.assertEqual(deleted, ["file-expired"])
        log_step.assert_any_call(
            "Cloud file cleanup filtered files scanned=%d matching_age_and_scope=%d "
            "protected_by_lease=%d selected_for_delete=%d",
            4,
            2,
            1,
            1,
        )
        self.assertNotIn("file-expired", str(log_step.call_args_list))
        self.assertNotIn(cloud._file_prefix, str(log_step.call_args_list))

    def test_exact_name_reconciliation_paginates_and_404_delete_is_complete(self):
        requests = []

        def handler(request):
            requests.append(request)
            if request.method == "DELETE":
                return httpx.Response(404)
            if request.url.params.get("after"):
                return httpx.Response(
                    200,
                    json={
                        "data": [
                            {
                                "id": "file-fe-match",
                                "filename": "synthetic-unique.pdf",
                                "purpose": "file-extract",
                            }
                        ],
                        "has_more": False,
                    },
                )
            return httpx.Response(
                200,
                json={
                    "data": [
                        {
                            "id": "cursor",
                            "filename": "synthetic-unique.pdf.bak",
                            "purpose": "file-extract",
                        }
                    ],
                    "has_more": True,
                },
            )

        engine = create_engine("sqlite://")
        self.addCleanup(engine.dispose)
        cloud = CloudResume(
            ResumeTestSettings(dashscope_api_key="synthetic-key"),
            engine,
            transport=httpx.MockTransport(handler),
        )
        deadline = monotonic() + 10
        with cloud._client() as client:
            ids = cloud._lookup(client, deadline, "synthetic-unique.pdf")
            self.assertEqual(ids, ["file-fe-match"])
            cloud._delete(client, deadline, ids[0])
        self.assertEqual(requests[0].url.params["purpose"], "file-extract")
        self.assertEqual(requests[1].url.params["after"], "cursor")
        self.assertEqual(
            requests[2].url.path, "/compatible-mode/v1/files/file-fe-match"
        )
