import unittest
from datetime import date
from unittest.mock import patch

from app.common.util.resume_file_util import (
    SourceText,
    html_source,
    html_text,
    source_text,
)
from app.common.util.resume_html_mapping import HtmlObservation, apply_html_mapping
from app.core.config import Settings
from app.schemas.resume.profile import ResumeProfile
from app.services.resume.parsing import Parser
from sqlalchemy import create_engine


class ResumeHTMLMappingTests(unittest.TestCase):
    def setUp(self):
        engine = create_engine("sqlite://")
        self.addCleanup(engine.dispose)
        self.parser = Parser(Settings(_env_file=None), engine)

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
      <span>计算机应用</span><span>大专</span><span>全日制</span>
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
            [(r.language_name, r.ability_name, r.proficiency_text, r.proficiency_code)
             for r in result.profile.languages],
            [("英语", "读写能力", "熟练", 3), ("英语", "听说能力", "良好", 0),
             ("英语", None, "CET-6", 0), ("日语", None, "JLPT N2", 0)],
        )
        evidence = {item.field: " ".join(item.quote.split()) for item in result.evidence}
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
            {"languages": [{"languageName": "英语", "proficiencyText": "读写能力 熟练 听说能力 良好"}]}
        )
        with (
            patch.object(self.parser.settings, "resume_parser_cloud_enabled", True),
            patch.object(self.parser, "_map_cloud", return_value=(cloud_profile, [], [])),
        ):
            result = self.parse(markup)
        self.assertEqual(
            [(r.ability_name, r.proficiency_text) for r in result.profile.languages],
            [("读写能力", "熟练"), ("听说能力", "良好")],
        )
        self.assertIn("languages.1.abilityName", [item.field for item in result.evidence])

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
