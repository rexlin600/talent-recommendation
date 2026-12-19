import unittest
from datetime import date

from app.common.util.resume_file_util import html_source
from app.common.util.resume_mapping_util import (
    _employment_date_source,
    apply_html_template_fields,
    map_local_profile,
)
from app.common.util.resume_recovery import validate_extracted_profile


def summary(work, periods, school="乙中学 · 初中及以下"):
    icon = '<svg class="icon shool"><text>不可采用的图标文字</text></svg>'

    def rows(values, css):
        return "".join(
            f'<li>{icon if i == len(values) - 1 else ""}<span class="{css}">{v}</span></li>'
            for i, v in enumerate(values)
        )

    return html_source(f"""
    <div class="base-info-single-detial"><span class="name-box">合成姓名</span></div>
    <div>
      <div class="time-list"><ul class="time-content">{rows(periods, "time")}</ul></div>
      <div class="detail-list"><ul class="work-content">{rows([*work, school], "value")}</ul></div>
    </div>""")


def job(company, position, subtitle="", content="", tags="", period=""):
    return f"""
    <div class="new-work-experiences__item">
      <span class="new-work-experiences__work-name">{company}</span>
      <div class="new-work-experiences__work-job">
        <span class="new-work-experiences__work-job-title">{position}</span>
        <span class="new-work-experiences__work-job-subtitle">{subtitle}</span>
        <span class="salary-dot">4K-6K/月</span>
      </div>
      <span class="new-work-experiences__work-time">{period}</span>
      <div class="new-resume-detail-skill-tags">{tags}</div>
      <div class="new-work-experiences__desc">{content}</div>
    </div>"""


def screen(*rows):
    return html_source(
        '<span class="resume-basic-new__name">合成姓名</span>' + "".join(rows)
    )


class SummaryMappingTests(unittest.TestCase):
    def cloud(self, source, data, proof=None):
        evidence = list(proof or [])
        apply_html_template_fields(data, source, evidence, cloud_result=True)
        validated = validate_extracted_profile(data)
        validated.retain(evidence)
        self.assertTrue(all(item.quote in source.value for item in evidence))
        return validated.profile

    def test_separate_columns_restore_work_and_keep_two_cell_school_out_of_work(self):
        source = summary(
            ["甲公司 · 文员", "乙公司 · 店员"],
            ["2021.02-2024.05", "2015.10-2018.01", "2012-2015"],
        )
        self.assertNotIn("不可采用", source.value)
        self.assertNotIn("2012-2015", _employment_date_source(source))
        self.assertIn("2015.10-2018.01", _employment_date_source(source))
        local, evidence, _ = map_local_profile(source)
        self.assertTrue(all(item.quote in source.value for item in evidence))
        cloud = self.cloud(
            source, {"work": [{"companyName": "乙公司"}, {"companyName": "甲公司"}]}
        )
        for result in (local, cloud):
            self.assertEqual(
                [w.company_name for w in result.work], ["甲公司", "乙公司"]
            )
            self.assertEqual(
                [w.start_date for w in result.work],
                [date(2021, 2, 1), date(2015, 10, 1)],
            )
            (edu,) = result.education
            self.assertEqual(
                (edu.school_name, edu.major_name, edu.education_level),
                ("乙中学", None, 1),
            )
            self.assertEqual(edu.start_date, date(2012, 1, 1))

    def test_misaligned_columns_never_shift_dates(self):
        source = summary(["甲公司 · 客服", "乙公司 · 财务"], ["2010-2011", "2012-2014"])
        local, _, _ = map_local_profile(source)
        self.assertEqual(len(local.work), 2)
        self.assertTrue(all(not w.start_date for w in local.work))

    def test_empty_slot_has_no_tenure_and_repeated_degree_is_not_a_school(self):
        source = summary(
            ["未填写工作经历"], ["工作经历", "1998-2002"], "中专/中技 · 中专/中技"
        )
        local, _, _ = map_local_profile(source)
        cloud = self.cloud(
            source,
            {
                "work": [
                    {
                        "companyName": "未填写工作经历",
                        "startDate": "1998-01-01",
                        "startPrecision": 1,
                    }
                ],
                "education": [{"schoolName": "中专/中技", "majorName": "中专/中技"}],
            },
        )
        for result in (cloud, local):
            self.assertFalse(result.work)
            (edu,) = result.education
            self.assertEqual(
                (edu.school_name, edu.major_name, edu.education_level, edu.start_date),
                (None, None, 1, date(1998, 1, 1)),
            )

    def test_epoch_before_birth_removed_without_erasing_real_1970(self):
        for birth in (1950, 1989):
            data = {
                "basic": {"birthYear": birth},
                "education": [
                    {
                        "schoolName": "乙中学",
                        "startDate": "1970-01-01",
                        "startPrecision": 2,
                        "isOngoing": True,
                    }
                ],
            }
            result = validate_extracted_profile(data)
            (edu,) = result.profile.education
            self.assertEqual(edu.school_name, "乙中学")
            self.assertEqual(edu.is_ongoing, True if birth == 1950 else None)
            self.assertEqual(
                edu.start_date, date(1970, 1, 1) if birth == 1950 else None
            )
            if birth == 1989:
                self.assertIsNone(result.path("education.0.startDate"))

    def test_screen_subtitle_and_skills_cannot_create_extra_jobs(self):
        source = screen(
            job("甲公司", "店员", "（销售）", "负责门店运营", "客户管理", "2020-2022")
        )
        result = self.cloud(
            source,
            {
                "work": [
                    {"positionTitle": "销售"},
                    {"companyName": "甲公司", "positionTitle": "客户管理"},
                ],
                "projects": [{"projectName": "甲项目", "workIndex": 1}],
            },
        )
        (work,) = result.work
        self.assertEqual("".join(work.position_title.split()), "店员（销售）")
        self.assertEqual(work.work_content, "负责门店运营")
        self.assertEqual(result.projects[0].work_index, 0)

    def test_duplicate_rows_retain_independent_evidence_and_distinct_periods(self):
        source = screen(
            job("甲公司", "客服", period="2017-2020"),
            job("甲公司", "客服", period="2022-2023"),
        )
        result = self.cloud(
            source,
            {
                "work": [
                    {
                        "companyName": "甲公司",
                        "positionTitle": "客服",
                        "startDate": "2014-01-01",
                        "startPrecision": 1,
                    }
                ]
            },
        )
        self.assertEqual({w.start_date.year for w in result.work}, {2014, 2017, 2022})

    def test_conflicting_embedded_company_list_does_not_reuse_another_tenure(self):
        note = "乙公司 销售 丙公司 2019-2021 会计"
        source = screen(
            job("甲公司", "文员", content=note),
            job("乙公司", "销售", period="2021-2023"),
            job("丙公司", "会计", period="2019-2021"),
        )
        old = {
            "companyName": "乙公司",
            "positionTitle": "销售",
            "startDate": "2019-01-01",
            "startPrecision": 1,
            "endDate": "2021-01-01",
            "endPrecision": 1,
        }
        proof = [source.evidence("work.0." + field, note) for field in old]
        result = self.cloud(source, {"work": [old]}, proof)
        self.assertEqual(len(result.work), 3)
        self.assertEqual(result.work[0].work_content, note)
        self.assertEqual(result.work[1].start_date.year, 2021)

    def test_school_screen_and_print_copies_preserve_degree_and_major(self):
        source = screen("""
        <div class="new-education-experiences__item">
          <div class="new-education-experiences__item-name">甲大学</div>
          <div class="new-education-experiences__item-time">2011-2015</div>
          <div class="new-education-experiences__item-bottom"><span>数学</span><span>本科</span></div>
        </div>""")
        first = {"schoolName": "甲大学", "majorName": "数学"}
        result = self.cloud(
            source, {"education": [first, first | {"degreeName": "本科"}]}
        )
        (edu,) = result.education
        self.assertEqual(
            (edu.degree_name, edu.major_name, edu.start_date),
            ("本科", "数学", date(2011, 1, 1)),
        )

    def test_duplicate_project_heading_keeps_full_record_and_evidence(self):
        source = screen("""
        <div class="new-project-experiences__item">
          <span class="new-project-experiences__item-name">平台项目</span>
          <span class="new-project-experiences__item-time">2021-2022</span>
          <div class="new-project-experiences__item-desc">服务端架构设计</div>
        </div>""")
        first = {
            "projectName": "平台项目",
            "startDate": "2021-01-01",
            "startPrecision": 1,
            "endDate": "2022-01-01",
            "endPrecision": 1,
        }
        later = first | {"startDate": "2022-01-01"}
        full = first | {"projectContent": "服务端架构设计"}
        data = {"projects": [first, full, later]}
        proof = [source.evidence("projects.1.projectContent", "服务端架构设计")]
        apply_html_template_fields(data, source, proof, cloud_result=True)
        self.assertEqual(data["projects"], [full, later])
        self.assertEqual(proof[0].field, "projects.0.projectContent")

    def test_empty_project_list_is_filled_from_template(self):
        source = screen("""
        <div class="new-project-experiences__item">
          <span class="new-project-experiences__item-name">平台项目</span>
          <span class="new-project-experiences__item-time">2021-2022</span>
          <div class="new-project-experiences__item-desc">服务端架构设计</div>
        </div>""")
        result = self.cloud(source, {"projects": []})
        (project,) = result.projects
        self.assertEqual(project.project_name, "平台项目")
        self.assertEqual(project.start_date, date(2021, 1, 1))
