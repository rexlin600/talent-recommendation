import json
import unittest
from datetime import date
from unittest.mock import patch

from sqlalchemy import create_engine

from app.common.util.resume_file_util import (
    SourceText,
    html_source,
    html_text,
    source_text,
)
from app.common.util.resume_html_mapping import HtmlObservation, apply_html_mapping
from app.schemas.resume.parsing import ParseOutcome
from app.schemas.resume.profile import ResumeProfile
from app.services.resume.parsing import Parser
from tests.resume_settings import ResumeTestSettings


class ResumeHTMLMappingTests(unittest.TestCase):
    def setUp(self):
        engine = create_engine("sqlite://")
        self.addCleanup(engine.dispose)
        self.parser = Parser(ResumeTestSettings(), engine)

    def parse(self, markup):
        source = html_source(markup)
        result = self.parser.parse(
            {"id": 1, "file_extension": "html"}, 1, markup.encode()
        )
        self.assertEqual(source.value, source_text(html_text(markup)).value)
        self.assertEqual(source.value, result.raw_text)
        self.assertIsNone(result.failure_code)
        self.assertTrue(all(item.quote in source.value for item in result.evidence))
        return result

    def parse_cloud(self, markup, profile, quotes):
        payload = {
            "profile": profile,
            "evidence": [
                {"field": path, "quote": text} for path, text in quotes.items()
            ],
            "semanticCandidates": [],
        }
        with (
            patch.object(self.parser.settings, "resume_parser_cloud_enabled", True),
            patch.object(
                self.parser.cloud, "mapping", return_value=(json.dumps(payload), False)
            ),
        ):
            return self.parse(markup)

    def test_row_classes_keep_school_work_and_intent_fields_together(self):
        result = self.parse("""
<html><body>
  <span class="extra resume-basic-new__name">合成候选人</span>
  <span class="resume-basic-new__meta-item">现居：合成市</span>
  <span class="resume-basic-new__name" hidden>隐藏复制</span>
  <div class="new-resume-purposes__item">
    <span class="new-resume-purposes__item-job">行政助理</span>
    <span class="new-resume-purposes__item-city">杭州</span>
    <span class="new-resume-purposes__item-type">全职</span>
    <span class="new-resume-purposes__item-salary">10K–15K 元/月</span>
  </div>
  <div class="new-resume-purposes__item">
    <span class="new-resume-purposes__item-job">采购助理</span>
    <span class="new-resume-purposes__item-city">苏州</span>
  </div>
  <div class="new-resume-purposes-print__item">
    <span class="new-resume-purposes-print__item-job">行政助理</span>
  </div>
  <div class="new-education-experiences__item">
    <span class="new-education-experiences__item-name">合成学院</span>
    <span class="new-education-experiences__item-time">2015-2018</span>
    <div class="new-education-experiences__item-bottom">
      <span>计算机应用</span><span>大专</span><span>全日制</span><span>非统招</span>
    </div>
  </div>
  <div class="new-work-experiences__item">
    <span class="new-work-experiences__work-name">甲科技有限公司</span>
    <span class="new-work-experiences__work-job-title">行政专员</span>
    <span class="new-work-experiences__work-time">2018.03—2022.06（4年 3个月）</span>
    <div class="new-work-experiences__desc"><p>处理</p><p>周报汇总</p></div>
  </div>
  <div class="new-work-experiences__item">
    <span class="new-work-experiences__work-name">乙科技有限公司</span>
    <span class="new-work-experiences__work-job-title">运营专员</span>
    <span class="new-work-experiences__work-time">2022.06—至今</span>
  </div>
  <span class="resume-section-self-evaluation">擅长系统维护，愿意做跨团队沟通。</span>
</body></html>
""")
        p = result.profile
        self.assertEqual(
            (p.basic.name, p.basic.current_location), ("合成候选人", "合成市")
        )
        self.assertIsNone(p.basic.birth_year)
        self.assertEqual(
            [(row.expected_title, row.expected_city) for row in p.intents],
            [("行政助理", "杭州"), ("采购助理", "苏州")],
        )
        self.assertEqual(
            (p.intents[0].expected_job_type, p.intents[0].salary_min), (1, 10000)
        )
        ed = p.education[0]
        self.assertEqual(
            (ed.school_name, ed.major_name, ed.education_level, ed.is_full_time),
            ("合成学院", "计算机应用", 2, True),
        )
        self.assertIsNone(ed.degree_name)
        self.assertIs(ed.is_unified_admission, False)
        self.assertIn(
            ("education.0.isUnifiedAdmission", "非统招"),
            {(item.field, item.quote) for item in result.evidence},
        )
        self.assertEqual(ed.start_precision, 1)
        self.assertEqual(
            [entry.position_title for entry in p.work], ["行政专员", "运营专员"]
        )
        self.assertEqual(p.work[0].start_date, date(2018, 3, 1))
        self.assertEqual(p.work[0].end_date, date(2022, 6, 1))
        self.assertTrue(p.work[1].is_ongoing)
        self.assertEqual(p.work[0].work_content, "处理\n周报汇总")
        self.assertTrue(p.evaluation.summary)
        self.assertIsNone(p.evaluation.strengths)
        self.assertNotIn("隐藏复制", result.raw_text)

    def test_print_variant_and_collection_types_preserve_uncertainty(self):
        result = self.parse("""
<html><body>
  <span class="resume-basic-new__name">合成候选人</span>
  <div class="new-language-skills-print__itemprintlang">
    <span class="new-language-skills-print__itemprintlang-name">英语</span>
    <span class="new-language-skills-print__itemprintlang-content">读写较好，听说一般</span>
  </div>
  <div class="new-resume-certificates-print__item">
    <span class="new-resume-certificates-print__item-name">示例资质</span>
  </div>
  <div class="new-professional-skills-print__itemprint">
    <span class="new-professional-skills-print__itemprint-name">合成技能</span>
    <span class="new-professional-skills-print__itemprint-label">3.5 年</span>
    <span class="new-professional-skills-print__itemprint-tag">掌握</span>
  </div>
  <div class="new-project-experiences-print__item">
    <span class="new-project-experiences-print__item-name">协作项目</span>
    <span class="new-project-experiences-print__item-timeprint">2020–2021</span>
    <span class="new-project-experiences-print__item-descprint">负责数据导入。</span>
  </div>
</body></html>
""")
        p = result.profile
        self.assertEqual(p.languages[0].proficiency_text, "读写较好，听说一般")
        self.assertEqual(p.languages[0].proficiency_code, 0)
        self.assertEqual(p.certificates[0].certificate_name, "示例资质")
        self.assertIsNone(p.certificates[0].issuer_name)
        self.assertEqual(p.skills[0].proficiency_code, 2)
        self.assertEqual(str(p.skills[0].years_of_experience), "3.5")
        self.assertEqual(p.projects[0].project_content, "负责数据导入。")
        self.assertIsNone(p.projects[0].work_index)

    def test_repeated_intent_fields_point_to_their_own_html_rows(self):
        result = self.parse("""
<html><body>
  <span class="resume-basic-new__name">合成候选人</span>
  <div class="new-resume-purposes__item" style="display:none">
    <div class="new-resume-purposes__item-job"><span class="new-resume-purposes__item-city">[深圳]</span> 外贸业务员</div>
    <div class="new-resume-purposes__item-salary">8千-1万/月</div>
    <div class="new-resume-purposes__item-industry">零售/批发</div>
  </div>
  <div class="new-resume-purposes__item" style="display:none">
    <div class="new-resume-purposes__item-job"><span class="new-resume-purposes__item-city">[深圳]</span> 外贸业务员</div>
    <div class="new-resume-purposes__item-salary">8千-1万/月</div>
    <div class="new-resume-purposes__item-industry">汽车零部件、新能源</div>
    <span>展开&#127;候选项</span>
  </div>
</body></html>
""")
        self.assertEqual(
            [row.expected_industry for row in result.profile.intents],
            ["零售/批发", "汽车零部件、新能源"],
        )
        raw = result.raw_text.splitlines()
        proof = {item.field: int(item.location.split()[1]) for item in result.evidence}
        for index, industry in enumerate(("零售/批发", "汽车零部件、新能源")):
            line = raw.index(industry) + 1
            self.assertEqual(proof[f"intents.{index}.expectedTitle"], line - 2)
            self.assertEqual(proof[f"intents.{index}.expectedCity"], line - 2)
            self.assertEqual(proof[f"intents.{index}.salaryText"], line - 1)

    def test_language_abilities_preserve_order_and_individual_evidence(self):
        result = self.parse("""
<html><body>
  <span class="resume-basic-new__name">合成候选人</span>
  <div class="new-language-skills__item">
    <span class="new-language-skills__item-name">英语</span>
    <div class="new-language-skills__item-content">
      <div class="new-language-skills__item-label"><span>读写能力</span> <span class="new-language-skills__item-tag">熟练</span></div>
      <div class="new-language-skills__item-label"><span>听说能力</span> <span class="new-language-skills__item-tag">良好</span></div>
      <div class="new-language-skills__item-label">CET-6</div>
    </div>
  </div>
  <div class="new-language-skills__item">
    <span class="new-language-skills__item-name">日语</span>
    <span class="new-language-skills__item-content">JLPT N2</span>
  </div>
</body></html>
""")
        self.assertEqual(
            [
                (
                    r.language_name,
                    r.ability_name,
                    r.proficiency_text,
                    r.proficiency_code,
                )
                for r in result.profile.languages
            ],
            [
                ("英语", "读写能力", "熟练", 3),
                ("英语", "听说能力", "良好", 0),
                ("英语", None, "CET-6", 0),
                ("日语", None, "JLPT N2", 0),
            ],
        )
        evidence = {
            item.field: " ".join(item.quote.split()) for item in result.evidence
        }
        for index, quote in enumerate(("读写能力 熟练", "听说能力 良好")):
            self.assertEqual(evidence[f"languages.{index}.abilityName"], quote)
            self.assertEqual(evidence[f"languages.{index}.proficiencyText"], quote)

    def test_print_language_abilities_ignore_template_separator(self):
        result = self.parse("""
<html><body>
  <span class="resume-basic-new__name">合成候选人</span>
  <div class="new-language-skills-print__itemprintlang">
    <span class="new-language-skills-print__itemprintlang-name">英语</span>
    <div class="new-language-skills-print__itemprintlang-content">
      <div class="new-language-skills-print__itemprintlang-label"><span>读写能力：</span> <span>熟练</span></div>
      <div class="print-line-languages">|</div>
      <div class="new-language-skills-print__itemprintlang-label"><span>听说能力：</span> <span>良好</span></div>
      <div class="print-line-languages">|</div>
      <div class="new-language-skills-print__itemprintlang-label"><span>CET-4</span><span class="print-line-languages">|</span></div>
    </div>
  </div>
</body></html>
""")
        self.assertEqual(
            [(r.ability_name, r.proficiency_text) for r in result.profile.languages],
            [("读写能力", "熟练"), ("听说能力", "良好"), (None, "CET-4")],
        )

    def test_cloud_mapping_keeps_explicit_html_language_abilities(self):
        markup = """
<span class="resume-basic-new__name">合成候选人</span>
<div class="new-language-skills__item">
  <span class="new-language-skills__item-name">英语</span>
  <div class="new-language-skills__item-content">
    <div class="new-language-skills__item-label">读写能力 <span class="new-language-skills__item-tag">熟练</span></div>
    <div class="new-language-skills__item-label">听说能力 <span class="new-language-skills__item-tag">良好</span></div>
  </div>
</div>
"""
        cloud_profile = ResumeProfile.model_validate(
            {
                "languages": [
                    {
                        "languageName": "英语",
                        "proficiencyText": "读写能力 熟练 听说能力 良好",
                    }
                ]
            }
        )
        with (
            patch.object(self.parser.settings, "resume_parser_cloud_enabled", True),
            patch.object(
                self.parser,
                "_map_cloud",
                return_value=ParseOutcome(profile=cloud_profile),
            ),
        ):
            result = self.parse(markup)
        self.assertEqual(
            [(r.ability_name, r.proficiency_text) for r in result.profile.languages],
            [("读写能力", "熟练"), ("听说能力", "良好")],
        )
        self.assertIn(
            "languages.1.abilityName", [item.field for item in result.evidence]
        )

    def test_missing_employer_keeps_job_without_using_contact_update_as_work_date(self):
        markup = """
<span class="resume-basic-new__name">合成候选人</span>
<div class="resume-basic-new__contacts-tip">虚拟号码将在2025.03.03 21:34后更新</div>
<div class="new-work-experiences__item">
  <div class="new-work-experiences__work-name no-name">未填写公司名称</div>
  <span class="new-work-experiences__work-job-title">仓管员</span>
</div>"""
        job = {"companyName": "未填写公司名称", "positionTitle": "仓管员"}
        for cloud in (False, True):
            with self.subTest(cloud=cloud):
                result = (
                    self.parse_cloud(
                        markup,
                        {"work": [job]},
                        {f"work.0.{key}": value for key, value in job.items()},
                    )
                    if cloud
                    else self.parse(markup)
                )
                (row,) = result.profile.work
                self.assertIsNone(row.company_name)
                self.assertEqual(row.position_title, "仓管员")
                self.assertIsNone(row.start_date)
                self.assertIsNone(row.start_precision)
                self.assertIsNone(row.end_date)
                self.assertIsNone(row.end_precision)
                self.assertIsNone(row.is_ongoing)
                self.assertIsNone(result.profile.basic.total_work_months)
                proof = {item.field: item.quote for item in result.evidence}
                self.assertEqual(proof["work.0.positionTitle"], "仓管员")
                self.assertNotIn("work.0.companyName", proof)
                for item in result.evidence:
                    self.assertNotIn("未填写公司名称", item.quote)

    def test_cloud_cannot_cite_contact_refresh_date_as_employment(self):
        tip = "将在2025.03.03 21:34后更新"
        markup = f"""
<span class="resume-basic-new__name">合成候选人</span>
<span class="resume-basic-new__contacts-tip">{tip}</span>
<div class="new-work-experiences__item">
  <div class="new-work-experiences__work-name no-name">未填写公司名称</div>
  <span class="new-work-experiences__work-job-title">仓管员</span>
</div>"""
        job = {
            "positionTitle": "仓管员",
            "startDate": "2025-03-03",
            "startPrecision": 3,
        }
        for quote in ("2025.03.03", tip):
            with self.subTest(quote=quote):
                result = self.parse_cloud(
                    markup,
                    {"work": [job], "basic": {"workStartYear": 2025}},
                    {
                        "work.0.positionTitle": "仓管员",
                        "work.0.startDate": quote,
                        "basic.workStartYear": quote,
                    },
                )
                self.assertIsNone(result.profile.work[0].start_date)
                self.assertIsNone(result.profile.basic.work_start_year)
                self.assertNotIn(
                    "work.0.startDate", {item.field for item in result.evidence}
                )
        result = self.parse_cloud(
            markup + "<p>入职日期：2025.03.03</p>",
            {"work": [job]},
            {"work.0.positionTitle": "仓管员", "work.0.startDate": "2025.03.03"},
        )
        self.assertEqual(result.profile.work[0].start_date, date(2025, 3, 3))
        proof = next(
            item for item in result.evidence if item.field == "work.0.startDate"
        )
        self.assertEqual(proof.location, f"第 {len(result.raw_text.splitlines())} 行")

    def test_identical_print_copy_cannot_create_another_job(self):
        markup = """
<span class="resume-basic-new__name">合成候选人</span>
<div class="new-work-experiences__item">
  <div class="new-work-experiences__work-name no-name">未填写公司名称</div>
  <div class="new-work-experiences__work-job">
    <span class="new-work-experiences__work-job-title">专员</span>
    <span class="new-work-experiences__work-job-subtitle">（运营）</span>
  </div>
  <div class="new-work-experiences__work-time">工作1年</div>
</div>
<div class="new-work-experiences-print__item">
  <div>未填写公司名称</div><div>专员</div><div>运营</div><div>· 工作1年</div>
</div>"""
        result = self.parse_cloud(
            markup,
            {"work": [{"positionTitle": "专员\n运营"}]},
            {"work.0.positionTitle": "专员\n运营"},
        )
        (row,) = result.profile.work
        self.assertIsNone(row.company_name)
        self.assertIn("专员", row.position_title)
        self.assertIn("运营", row.position_title)
        self.assertIsNone(row.start_date)
        self.assertIsNone(row.end_date)

    def test_work_duties_end_before_the_next_company_slot(self):
        markup = """
<span class="resume-basic-new__name">合成候选人</span>
<div class="new-work-experiences__item">
  <div class="new-work-experiences__work-name">甲公司</div>
  <span class="new-work-experiences__work-job-title">店员</span>
  <div class="new-work-experiences__desc">整理货架</div>
</div>
<div class="new-work-experiences__item">
  <div class="new-work-experiences__work-name no-name">未填写公司名称</div>
  <span class="new-work-experiences__work-job-title">仓管员</span>
</div>"""
        raw = html_text(markup)
        quote = raw[raw.index("整理货架") : raw.index("未填写公司名称") + 7]
        result = self.parse_cloud(
            markup,
            {
                "work": [
                    {
                        "companyName": "甲公司",
                        "responsibilities": "整理货架未填写公司名称",
                    }
                ]
            },
            {"work.0.companyName": "甲公司", "work.0.responsibilities": quote},
        )
        first, second = result.profile.work
        self.assertEqual(first.responsibilities, "整理货架")
        self.assertEqual(second.position_title, "仓管员")
        proof = {item.field: item.quote for item in result.evidence}
        self.assertEqual(proof["work.0.responsibilities"], "整理货架")

    def test_missing_employer_keeps_dated_job_separate_from_named_employer(self):
        markup = """
<span class="resume-basic-new__name">合成候选人</span>
<div class="new-work-experiences__item">
  <div class="new-work-experiences__work-name no-name">未填写公司名称</div>
  <span class="new-work-experiences__work-job-title">行政专员</span>
  <span class="new-work-experiences__work-time">2022.06—2024.09</span>
</div>
<div class="new-work-experiences__item">
  <div class="new-work-experiences__work-name">甲科技有限公司</div>
  <span class="new-work-experiences__work-job-title">商务助理</span>
  <span class="new-work-experiences__work-time">2019—2021</span>
</div>"""
        for cloud in (False, True):
            with self.subTest(cloud=cloud):
                result = (
                    self.parse_cloud(
                        markup,
                        {"work": [{"positionTitle": "行政专员"}]},
                        {"work.0.positionTitle": "行政专员"},
                    )
                    if cloud
                    else self.parse(markup)
                )
                first, second = result.profile.work
                self.assertIsNone(first.company_name)
                self.assertEqual(first.position_title, "行政专员")
                self.assertEqual(
                    (first.start_date, first.end_date),
                    (date(2022, 6, 1), date(2024, 9, 1)),
                )
                self.assertEqual((first.start_precision, first.end_precision), (2, 2))
                self.assertEqual(
                    (second.company_name, second.position_title),
                    ("甲科技有限公司", "商务助理"),
                )
                self.assertEqual(
                    (second.start_date, second.end_date),
                    (date(2019, 1, 1), date(2021, 1, 1)),
                )
                self.assertEqual((second.start_precision, second.end_precision), (1, 1))
                proof = {item.field: item.quote for item in result.evidence}
                self.assertNotIn("work.0.companyName", proof)
                self.assertEqual(proof["work.0.positionTitle"], "行政专员")
                self.assertEqual(proof["work.0.startDate"], "2022.06—2024.09")
                self.assertEqual(proof["work.1.companyName"], "甲科技有限公司")
                self.assertEqual(proof["work.1.startDate"], "2019—2021")
                for item in result.evidence:
                    self.assertNotIn("未填写公司名称", item.quote)

    def test_cloud_mapping_recovers_education_and_work_from_screen_and_print_copies(
        self,
    ):
        jobs = (
            (
                "甲科技有限公司",
                "销售经理",
                "销售工程师",
                "2022.06 - 至今",
                "协调售后服务。",
            ),
            (
                "乙商贸有限公司",
                "商务助理",
                "商务专员",
                "2020.09 - 2022.05",
                "跟进客户订单。",
            ),
        )
        screen, printed = [], []
        work, quotes = [], {}
        for index, (company, title, subtitle, period, content) in enumerate(jobs):
            screen.append(f"""
<div class="new-work-experiences__item">
  <div class="new-work-experiences__work-name"><span title="{company}">{company}</span>
    <div class="zhi-ma-strength-label"><span>科技型中小企业</span></div>
  </div>
  <div class="new-work-experiences__work-job"><span class="new-work-experiences__work-job-title">{title}</span> <span class="new-work-experiences__work-job-subtitle">（{subtitle}）</span></div>
  <div class="new-work-experiences__work-time">{period}</div>
  <div class="new-work-experiences__desc">{content}</div>
</div>""")
            printed.append(f"""
<div class="new-work-experiences-print__item">
  <div class="new-work-experiences-print__workprint-title">{company}</div>
  <div class="new-work-experiences-print__workprint-jobp-title">{title}</div>
  <div class="new-work-experiences-print__workprint-jobp-subtitle">{subtitle}</div>
  <div class="new-work-experiences-print__workprint-timeprint">{period}</div>
  <div class="new-work-experiences-print__descprint">{content}</div>
</div>""")
            row = {
                "companyName": company,
                "positionTitle": f"{title} （{subtitle}）",
                "workContent": content,
            }
            work.append(row)
            quotes.update(
                {f"work.{index}.{field}": value for field, value in row.items()}
            )

        markup = (
            '<span class="resume-basic-new__name">合成候选人</span>'
            + "".join(screen + printed)
            + """
<div class="new-education-experiences__item">
  <span class="new-education-experiences__item-name">甲学院</span>
  <span class="new-education-experiences__item-time">2016.09 - 2020.06</span>
  <div class="new-education-experiences__item-bottom"><span>市场营销</span> <span>本科</span> <span>统招</span></div>
</div>
<div class="new-education-experiences-print__itemprintedu">
  <span class="new-education-experiences-print__itemprintedu-name">甲学院</span>
  <span class="new-education-experiences-print__itemprintedu-time">2016.09 - 2020.06</span>
  <div class="new-education-experiences-print__itemprintedu-topp-bottom"><span>市场营销</span> · <span>本科</span> · <span>统招</span></div>
</div>"""
        )
        quotes["education.0.schoolName"] = "甲学院"
        result = self.parse_cloud(
            markup, {"work": work, "education": [{"schoolName": "甲学院"}]}, quotes
        )

        self.assertEqual(len(result.profile.education), 1)
        education = result.profile.education[0]
        self.assertIsNone(education.is_full_time)
        self.assertIs(education.is_unified_admission, True)
        self.assertEqual(
            (
                education.school_name,
                education.major_name,
                education.education_level,
                education.start_date,
                education.end_date,
            ),
            ("甲学院", "市场营销", 3, date(2016, 9, 1), date(2020, 6, 1)),
        )
        self.assertEqual(
            [
                (row.company_name, row.position_title, row.work_content)
                for row in result.profile.work
            ],
            [
                (row["companyName"], row["positionTitle"], row["workContent"])
                for row in work
            ],
        )
        first, second = result.profile.work
        self.assertEqual(
            (first.start_date, first.start_precision, first.is_ongoing),
            (date(2022, 6, 1), 2, True),
        )
        self.assertEqual(
            (second.start_date, second.end_date, second.end_precision),
            (date(2020, 9, 1), date(2022, 5, 1), 2),
        )
        evidence = {item.field: item.quote for item in result.evidence}
        for index, row in enumerate(work):
            for field, value in row.items():
                path = f"work.{index}.{field}"
                self.assertIn(value, evidence[path])
            self.assertIn(jobs[index][3], evidence[f"work.{index}.startDate"])
        self.assertIn("市场营销", evidence["education.0.majorName"])
        self.assertIn("2016.09", evidence["education.0.startDate"])

    def test_cloud_extra_fields_and_project_links_follow_unique_work_rows(self):
        for ambiguous in (False, True):
            with self.subTest(ambiguous=ambiguous):
                first_company = "乙软件公司" if ambiguous else "甲集团"
                markup = f"""
<span class="resume-basic-new__name">合成候选人</span>
<div class="new-work-experiences__item">
  <span class="new-work-experiences__work-name">{first_company}</span>
  <span class="new-work-experiences__work-time">2021-2024</span>
</div>
<div class="new-work-experiences__item">
  <span class="new-work-experiences__work-name">乙软件公司</span>
  <span class="new-work-experiences__work-time">2018-2020</span>
</div>
<div>曾在乙软件公司交付部参与协作项目</div>"""
                note = "曾在乙软件公司交付部参与协作项目"
                result = self.parse_cloud(
                    markup,
                    {
                        "work": [
                            {"companyName": "乙软件公司", "departmentName": "交付部"}
                        ],
                        "projects": [{"projectName": "协作项目", "workIndex": 0}],
                    },
                    dict.fromkeys(
                        (
                            "work.0.companyName",
                            "work.0.departmentName",
                            "projects.0.projectName",
                            "projects.0.workIndex",
                        ),
                        note,
                    ),
                )
                dated = {
                    row.start_date: row for row in result.profile.work if row.start_date
                }
                self.assertEqual(set(dated), {date(2021, 1, 1), date(2018, 1, 1)})
                self.assertIsNone(dated[date(2021, 1, 1)].department_name)
                project = result.profile.projects[0]
                evidence = {item.field: item.quote for item in result.evidence}
                if ambiguous:
                    self.assertIsNone(dated[date(2018, 1, 1)].department_name)
                    independent = [
                        i
                        for i, row in enumerate(result.profile.work)
                        if row.department_name == "交付部" and row.start_date is None
                    ]
                    self.assertEqual(len(independent), 1)
                    self.assertEqual(
                        evidence[f"work.{independent[0]}.departmentName"], note
                    )
                    company_lines = [
                        f"第 {number} 行"
                        for number, line in enumerate(result.raw_text.splitlines(), 1)
                        if line.strip() == first_company
                    ]
                    paths = {item.field: item.location for item in result.evidence}
                    self.assertEqual(
                        [
                            paths[f"work.{i}.companyName"]
                            for i, row in enumerate(result.profile.work)
                            if row.start_date
                        ],
                        company_lines,
                    )
                    if project.work_index is not None:
                        self.assertIsNone(
                            result.profile.work[project.work_index].start_date
                        )
                    else:
                        self.assertNotIn("projects.0.workIndex", evidence)
                else:
                    self.assertEqual(len(result.profile.work), 2)
                    self.assertEqual(
                        result.profile.work[project.work_index], dated[date(2018, 1, 1)]
                    )
                    self.assertEqual(dated[date(2018, 1, 1)].department_name, "交付部")
                    self.assertEqual(
                        evidence[f"work.{project.work_index}.departmentName"], note
                    )
                    self.assertEqual(evidence["projects.0.workIndex"], note)

    def test_cloud_primary_title_and_html_subtitle_describe_one_job(self):
        markup = """
<span class="resume-basic-new__name">合成候选人</span>
<div class="new-work-experiences__item">
  <span class="new-work-experiences__work-name">甲集团</span>
  <div class="new-work-experiences__work-job"><span class="new-work-experiences__work-job-title">销售经理</span> <span class="new-work-experiences__work-job-subtitle">（大客户）</span></div>
  <span class="new-work-experiences__work-time">2019-2020</span>
</div>"""
        result = self.parse_cloud(
            markup,
            {"work": [{"companyName": "甲集团", "positionTitle": "销售经理"}]},
            {"work.0.companyName": "甲集团", "work.0.positionTitle": "销售经理"},
        )
        self.assertEqual(len(result.profile.work), 1)
        job = result.profile.work[0]
        self.assertEqual(
            (job.position_title, job.start_date),
            ("销售经理 （大客户）", date(2019, 1, 1)),
        )
        proof = {item.field: item.quote for item in result.evidence}
        self.assertIn(job.position_title, proof["work.0.positionTitle"])

    def test_cloud_exact_enrolment_date_survives_template_year(self):
        for start in (date(2019, 1, 1), date(2019, 6, 15)):
            with self.subTest(start=start):
                note = f"入读甲学院的准确日期为{start.year}年{start.month}月{start.day}日。"
                markup = f"""
<span class="resume-basic-new__name">合成候选人</span>
<div class="new-education-experiences__item">
  <span class="new-education-experiences__item-name">甲学院</span>
  <span class="new-education-experiences__item-time">2019-2023</span>
</div><div>{note}</div>"""
                education = {
                    "schoolName": "甲学院",
                    "startDate": start.isoformat(),
                    "startPrecision": 3,
                }
                result = self.parse_cloud(
                    markup,
                    {"education": [education]},
                    {f"education.0.{key}": note for key in education},
                )
                self.assertEqual(len(result.profile.education), 1)
                row = result.profile.education[0]
                self.assertEqual((row.start_date, row.start_precision), (start, 3))
                self.assertEqual(
                    (row.end_date, row.end_precision), (date(2023, 1, 1), 1)
                )
                proof = {item.field: item.quote for item in result.evidence}
                self.assertEqual(proof["education.0.startDate"], note)
                self.assertEqual(proof["education.0.startPrecision"], note)

    def test_cloud_departure_and_later_template_start_stay_in_separate_jobs(self):
        note = "曾于2020年离开甲集团。"
        markup = f"""
<span class="resume-basic-new__name">合成候选人</span>
<div class="new-work-experiences__item">
  <span class="new-work-experiences__work-name">甲集团</span>
  <span class="new-work-experiences__work-time">2023</span>
</div><div>{note}</div>"""
        work = {"companyName": "甲集团", "endDate": "2020-01-01", "endPrecision": 1}
        result = self.parse_cloud(
            markup, {"work": [work]}, {f"work.0.{key}": note for key in work}
        )
        self.assertCountEqual(
            [
                (job.company_name, job.start_date, job.end_date)
                for job in result.profile.work
            ],
            [("甲集团", date(2023, 1, 1), None), ("甲集团", None, date(2020, 1, 1))],
        )
        old_index = next(i for i, row in enumerate(result.profile.work) if row.end_date)
        proof = {item.field: item.quote for item in result.evidence}
        self.assertEqual(proof[f"work.{old_index}.endDate"], note)

    def test_generic_html_keeps_fallback_and_rejects_ambiguous_names(self):
        src = "<html><body><h2>姓名：合成候选人</h2><script>不得执行的正文</script></body></html>"
        self.assertEqual(self.parse(src).profile.basic.name, "合成候选人")
        no_hints = """
<html><body><span class="resume-basic-new__name">甲同学</span>
<span class="resume-basic-new__name">乙同学</span></body></html>
"""
        self.assertEqual(html_source(no_hints).html_observations, ())

    def test_mixed_template_keeps_unique_labelled_entries_without_cross_linking(self):
        result = self.parse("""
<html><body>
  <span class="resume-basic-new__name">合成候选人</span>
  <div>工作经历</div>
  <div class="new-work-experiences__item">
    <span class="new-work-experiences__work-name">甲科技有限公司</span>
    <span class="new-work-experiences__work-time">2020-2022</span>
  </div>
  <div class="new-work-experiences__item">
    <span class="new-work-experiences__work-name">甲科技有限公司</span>
    <span class="new-work-experiences__work-time">2023-2025</span>
  </div>
  <div>公司：甲科技有限公司</div><div>部门：无法定位的部门</div>
  <div>公司：乙科技有限公司</div><div>部门：交付部</div>
  <div class="new-education-experiences__item">
    <span class="new-education-experiences__item-name">甲学院</span>
  </div>
  <div>教育经历</div><div>院校：乙学院</div><div>专业：统计</div>
  <div class="new-resume-certificates__item">
    <span class="new-resume-certificates__item-name">合成资质</span>
  </div>
  <div>证书：另一资质</div><div>颁发机构：样例组织</div>
</body></html>
""")
        profile = result.profile
        self.assertEqual(
            [row.company_name for row in profile.work],
            ["甲科技有限公司", "甲科技有限公司", "乙科技有限公司"],
        )
        self.assertEqual(
            [row.department_name for row in profile.work], [None, None, "交付部"]
        )
        self.assertEqual(
            [(row.school_name, row.major_name) for row in profile.education],
            [("甲学院", None), ("乙学院", "统计")],
        )
        self.assertEqual(
            [(row.certificate_name, row.issuer_name) for row in profile.certificates],
            [("合成资质", None), ("另一资质", "样例组织")],
        )
        paths = {item.field: item.quote for item in result.evidence}
        self.assertEqual(paths["work.2.departmentName"], "部门：交付部")
        self.assertNotIn("work.0.departmentName", paths)

    def test_project_evidence_remains_only_when_work_row_can_be_uniquely_relocated(
        self,
    ):
        work_name = "甲科技有限公司"
        association = f"{work_name} (协作项目)"
        raw = f"乙科技有限公司\n{work_name}\n{association}"
        observed = [
            HtmlObservation(
                "work", 0, "companyName", "乙科技有限公司", "乙科技有限公司"
            ),
            HtmlObservation("work", 1, "companyName", work_name, work_name),
        ]
        for duplicate in (False, True):
            with self.subTest(duplicate=duplicate):
                items = observed + (
                    [HtmlObservation("work", 2, "companyName", work_name, work_name)]
                    if duplicate
                    else []
                )
                source = SourceText(raw, html_observations=tuple(items))
                data = {
                    "work": [{"companyName": work_name}],
                    "projects": [{"projectName": "协作项目", "workIndex": 0}],
                }
                evidence = [source.evidence("projects.0.workIndex", association)]

                def empty(_):
                    return {}

                apply_html_mapping(
                    data,
                    source,
                    evidence,
                    parse_range=empty,
                    parse_salary=empty,
                    parse_education=empty,
                    parse_job_type=empty,
                )
                self.assertEqual(
                    data["projects"][0].get("workIndex"), None if duplicate else 1
                )
                self.assertEqual(
                    any(item.field == "projects.0.workIndex" for item in evidence),
                    not duplicate,
                )
