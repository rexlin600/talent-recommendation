import unittest

from app.common.util.resume_file_util import html_source
from app.common.util.resume_mapping_util import apply_html_template_fields


def timeline(*rows, section="工作经历"):
    return html_source(f"""
        <div class="resume-basic__name-wrap">
            <span class="resume-basic__name">合成候选人</span>
        </div>
        <section class="resume-content__section">
            <h2 class="resume-content__title">{section}</h2>
            {"".join(rows)}
        </section>
    """)


def entry(header, *chips, industry="", content=""):
    label = f'<span class="is-mr-16">{industry}</span>' if industry else ""
    tags = " ".join(
        f'<span class="resume-content__chip is-mr-16">{chip}</span>' for chip in chips
    )
    return f"""
        <div class="km-timeline__item">
            <div class="resume-content__main">{header}</div>
            <div class="is-mt-4">{label} {tags}</div>
            <div class="is-pre">{content}</div>
            <span class="is-mt-4"><span>技能标签</span></span>
        </div>
    """


class LegacyTimelineTests(unittest.TestCase):
    def test_employer_and_industry_stay_on_their_own_work_row(self):
        src = timeline(
            entry(
                '<span class="is-mr-16">合成甲公司</span><span>销售</span>',
                "2020.01 - 2021.12",
                "8k-12k/月",
                industry="餐饮",
            ),
            entry(
                '<span class="is-mr-16">合成乙公司</span><span>店员</span>',
                "2022.01 - 至今",
                industry="服装",
            ),
        )
        data, evidence = {}, []
        apply_html_template_fields(data, src, evidence)
        self.assertEqual(
            [(row["companyName"], row["industryName"]) for row in data["work"]],
            [("合成甲公司", "餐饮"), ("合成乙公司", "服装")],
        )
        self.assertEqual(
            [p.quote for p in evidence if p.field.endswith(".industryName")],
            ["餐饮", "服装"],
        )

    def test_header_intents_and_work_do_not_supply_each_others_fields(self):
        from sqlalchemy import create_engine

        from app.core.config import Settings
        from app.services.resume.parsing import Parser

        engine = create_engine("sqlite://")
        self.addCleanup(engine.dispose)
        parser = Parser(
            Settings(_env_file=None, resume_parser_cloud_enabled=False), engine
        )
        header = """
            <div class="resume-basic-tips">
              <div class="resume-basic__name-wrap">
                <span class="resume-basic__name">合成候选人</span>
              </div>
              <span class="resume-basic__chip">女</span>
              <span class="resume-basic__chip">30岁 (1994年5月)</span>
              <span class="resume-basic__chip">高中</span>
              <span class="resume-basic__chip">现居深圳 南山区</span>
              <span class="resume-basic__chip">户籍广州</span>
            </div>
        """

        def intent(role, city, industry):
            return f"""
              <div>
                <div class="resume-content__main">
                  <span>{role}</span><span>5k-6k/月</span>
                </div>
                <span class="resume-content__chip">{city}</span>
                <span class="resume-content__chip">{industry}</span>
                <span class="resume-content__chip">全职</span>
              </div>"""

        body = f"""<html><body>{header}
            <span class="resume-basic__chip">现居杭州</span>
            <section class="resume-content__section">
              <div class="resume-content__title">求职期望</div>
              {intent("导购", "北京", "")}{intent("店员", "上海", "服装")}
            </section>
            </body></html>"""
        outcome = parser.parse({"file_extension": "html"}, 1, body.encode())
        profile = outcome.profile
        self.assertIsNotNone(profile, outcome.failure_code)
        self.assertEqual(profile.basic.current_location, "深圳 南山区")
        self.assertEqual(profile.basic.birth_year, 1994)
        self.assertEqual(profile.basic.birth_month, 5)
        self.assertEqual(profile.basic.gender_code, 2)
        self.assertEqual(
            [
                (i.expected_title, i.expected_city, i.expected_industry)
                for i in profile.intents
            ],
            [("导购", "北京", None), ("店员", "上海", "服装")],
        )
        self.assertFalse(profile.work)
        self.assertEqual(len(profile.education), 1)
        self.assertIsNone(profile.education[0].school_name)
        self.assertIn("现居深圳 南山区", {p.quote for p in outcome.evidence})

    def test_conflicting_homes_and_ambiguous_intent_layout_remain_unassigned(self):
        src = html_source("""
            <div class="resume-basic-tips">
              <div class="resume-basic__name-wrap">
                <span class="resume-basic__name">合成候选人</span>
              </div>
              <span class="resume-basic__chip">现居深圳</span>
              <span class="resume-basic__chip">现居广州</span>
            </div>
            <div class="resume-content__section">
              <div class="resume-content__title">求职期望</div>
              <div><div class="resume-content__main"><span>店员</span></div>
              <span class="resume-content__chip">服装</span></div>
            </div>""")
        self.assertFalse(
            any(
                item.field == "currentLocation" or item.section == "intents"
                for item in src.html_observations
            )
        )

    def test_chips_and_specializations_are_scoped_to_their_own_job(self):
        period = "2022.03 - 至今 (1年 2个月)"
        src = timeline(
            entry(
                '<span class="is-mr-16">甲科技公司</span> '
                "<span>工程师</span> <span>（后端）</span>",
                "8k-12k/月",
                period,
            ),
            entry(
                "<!--空公司--><span>工程师</span> <span>（前端）</span>",
                "2021.10 - 2022.02 (4个月)",
                "6k-8k/月",
            ),
        )
        data, evidence = {}, []
        apply_html_template_fields(data, src, evidence)
        first, second = data["work"]
        self.assertEqual(first["companyName"], "甲科技公司")
        self.assertEqual(first["positionTitle"], "工程师 （后端）")
        self.assertEqual(first["startDate"], "2022-03-01")
        self.assertIs(first["isOngoing"], True)
        self.assertNotIn("companyName", second)
        self.assertEqual(second["positionTitle"], "工程师 （前端）")
        self.assertEqual(second["endDate"], "2022-02-01")
        proof = {item.field: item.quote for item in evidence}
        self.assertEqual(proof["work.0.startDate"], period)
        self.assertEqual(proof["work.1.positionTitle"], "工程师 （前端）")

    def test_salary_alone_or_conflicting_periods_do_not_supply_dates(self):
        src = timeline(
            entry("<span>咨询师</span>", "2000-3000元/月"),
            entry("<span>助理</span>", "2018.01 - 2019.01", "2019.03 - 2020.08"),
        )
        data = {}
        apply_html_template_fields(data, src, [])
        self.assertEqual(
            data["work"], [{"positionTitle": "咨询师"}, {"positionTitle": "助理"}]
        )

    def test_cloud_fills_education_when_the_degree_precedes_the_period(self):
        src = timeline(
            entry(
                "<span>合成学院</span> <span>软件工程</span>",
                "本科",
                "统招",
                "2016.09 - 2020.06",
            ),
            section="教育经历",
        )
        data = {"education": [{"majorName": "软件工程"}]}
        evidence = [src.evidence("education.0.majorName", "软件工程")]
        apply_html_template_fields(data, src, evidence, cloud_result=True)
        (edu,) = data["education"]
        self.assertEqual(edu["schoolName"], "合成学院")
        self.assertEqual(edu["startDate"], "2016-09-01")
        self.assertEqual(edu["educationLevel"], 3)
        self.assertIs(edu["isUnifiedAdmission"], True)

    def test_cloud_completes_repeated_jobs_by_period_without_losing_details(self):
        src = timeline(
            entry(
                '<span class="is-mr-16">甲集团</span> <span>工程师</span>',
                "8k-10k/月",
                "2022.01 - 至今",
                content="设计和维护系统",
            ),
            entry(
                '<span class="is-mr-16">甲集团</span> <span>助理</span>',
                "6k-8k/月",
                "2020.01 - 2021.12",
            ),
        )
        data = {
            "work": [
                {
                    "companyName": "甲集团",
                    "startDate": "2020-01-01",
                    "startPrecision": 2,
                },
                {
                    "positionTitle": "工程师",
                    "startDate": "2022-01-01",
                    "startPrecision": 2,
                    "workContent": "维护系统",
                    "responsibilities": "设计",
                },
            ],
            "projects": [{"workIndex": 1}],
        }
        evidence = [
            src.evidence("work.0.companyName", "甲集团"),
            src.evidence("work.1.positionTitle", "工程师"),
        ]
        apply_html_template_fields(data, src, evidence, cloud_result=True)
        current, prior = data["work"]
        self.assertEqual(current["companyName"], "甲集团")
        self.assertEqual(current["workContent"], "维护系统")
        self.assertEqual(current["responsibilities"], "设计")
        self.assertEqual(prior["positionTitle"], "助理")
        self.assertEqual(prior["endDate"], "2021-12-01")
        self.assertEqual(data["projects"][0]["workIndex"], 0)
        proof = {item.field: item for item in evidence}
        self.assertNotEqual(
            proof["work.0.companyName"].location, proof["work.1.companyName"].location
        )

    def test_cloud_corrects_split_or_misplaced_title_only_with_matching_proof(self):
        title = "客户服务专员 （售后）"
        src = timeline(
            entry(
                "<!--空公司--><span>客户服务专员</span> <span>（售后）</span>",
                "2022.01 - 至今",
            ),
        )
        for company, job in (("客户", "服务专员 （售后）"), (title, None)):
            with self.subTest(split=bool(job)):
                work = {
                    "companyName": company,
                    "startDate": "2022-01-01",
                    "startPrecision": 2,
                    "isOngoing": True,
                }
                evidence = [src.evidence("work.0.companyName", title)]
                if job:
                    work["positionTitle"] = job
                    evidence.append(src.evidence("work.0.positionTitle", title))
                data = {"work": [work]}
                apply_html_template_fields(data, src, evidence, cloud_result=True)
                (result,) = data["work"]
                self.assertNotIn("companyName", result)
                self.assertEqual(result["positionTitle"], title)
                quotes = {item.field: item.quote for item in evidence}
                self.assertNotIn("work.0.companyName", quotes)
                self.assertEqual(quotes["work.0.positionTitle"], title)

    def test_industry_beside_a_short_period_is_not_an_employer(self):
        period = "2022.02 - 2022.02 (不到1个月)"
        src = timeline(
            entry("<span>助理</span>", period, industry="软件服务"),
        )
        data = {
            "work": [
                {
                    "companyName": "软件服务",
                    "positionTitle": "助理",
                    "startDate": "2022-02-01",
                    "startPrecision": 2,
                    "endDate": "2022-02-01",
                    "endPrecision": 2,
                }
            ]
        }
        evidence = [
            src.evidence("work.0.companyName", "软件服务 " + period),
            src.evidence("work.0.positionTitle", "助理"),
        ]
        apply_html_template_fields(data, src, evidence, cloud_result=True)
        (job,) = data["work"]
        self.assertNotIn("companyName", job)
        self.assertEqual(job["industryName"], "软件服务")
        self.assertEqual(job["positionTitle"], "助理")
        self.assertEqual(job["endDate"], "2022-02-01")

    def test_uncertain_or_conflicting_matches_do_not_clear_employer(self):
        row = entry("<span>门店管理</span>", "2022.01 - 至今")
        other = entry("<span>协调员</span>", "2022.01 - 至今")
        for rows, date, proof in (
            ([row, other], "2022-01-01", "门店管理"),
            ([row], "2021-01-01", "门店管理"),
            ([row], "2022-01-01", "合成候选人"),
        ):
            with self.subTest(rows=len(rows), date=date, proof=proof):
                src = timeline(*rows)
                original = {
                    "companyName": "门店管理",
                    "startDate": date,
                    "startPrecision": 2,
                    "isOngoing": True,
                }
                data = {"work": [original]}
                evidence = [src.evidence("work.0.companyName", proof)]
                apply_html_template_fields(data, src, evidence, cloud_result=True)
                self.assertTrue(
                    any(job.get("companyName") == "门店管理" for job in data["work"])
                )
