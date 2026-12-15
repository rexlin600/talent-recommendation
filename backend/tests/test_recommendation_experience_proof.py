"""No database or inferred classifications are required for these admission checks."""

import unittest
from datetime import date
from types import SimpleNamespace

from app.schemas.talent.occupational_facts import (
    ExperienceIndustry,
    OccupationalExperience,
)
from app.services.recommendation.job_fit import (
    Criterion,
    compare_criteria,
    manual_criterion,
)
from app.services.recommendation.rules import recommendation_criteria
from tests.test_portrait_job_fit import fact, portrait_row, source_proof


def work(row=1, *, sector=None, role=None, start="2020", end="2022", **values):
    return OccupationalExperience(
        kind="work",
        historical=False,
        source={
            "resumeId": "1",
            "revision": 1,
            "sourceType": "resume_work_experience",
            "recordId": str(row),
        },
        position=role,
        start_date=start + "-01-01",
        start_precision=3,
        end_date=end + "-12-31",
        end_precision=3,
        industries=[]
        if not sector
        else [
            ExperienceIndustry(
                name=sector,
                evidence="任职行业：" + sector,
                origin="resume_field",
                relationship="work_industry",
            )
        ],
        skills=[],
        **values,
    )


def check(rule, *episodes, items=()):
    profile = SimpleNamespace(
        feature_groups=[SimpleNamespace(items=list(items))],
        occupational_facts=SimpleNamespace(
            experiences=episodes, credentials=[], industry_durations=[]
        ),
    )
    (result,) = compare_criteria(profile, [rule], None, date(2026, 12, 13), strict=True)
    return result


class WorkProof(unittest.TestCase):
    def test_employer_sector_and_direct_practice(self):
        rule = Criterion("快消品经验", True, "快消品经验", "experience")
        for sample in (
            work(role="快消品渠道销售"),
            work(role="FMCG销售 （销售代表）"),
            work(sector="食品/快速消费品"),
            work(responsibilities="负责行业销售快消品"),
            work(activity="负责快消品销售工作"),
            work(activity="该公司属于快消品行业"),
            work(activity="公司主要生产乳饮品、果汁等快消品"),
            work(company="测试食品有限公司", activity="测试食品主要生产果汁等快消品"),
        ):
            answer = check(rule, sample)
            self.assertEqual(answer.state, "supported", sample)
            self.assertTrue(answer.evidence[0].snippet)
            self.assertEqual(answer.evidence[0].record_id, "1")

    def test_do_not_infer_from_clients_projects_or_an_assistant(self):
        rule = Criterion("快消品经验", True, "快消品经验", "experience")
        for sample in (
            work(role="快消品销售经理助理"),
            work(role="快消品销售实习生"),
            work(responsibilities="负责快消品客户行业报表统计"),
            work(responsibilities="负责服务快消品行业客户"),
            work(activity="客户公司属于快消品行业"),
            work(activity="负责对接客户，该公司属于快消品行业"),
            work(activity="协助团队，负责快消品销售"),
            work(activity="客户主要生产饮料等快消品"),
            work(activity="负责培训快消品销售"),
            work(activity="不负责快消品销售"),
            work(role="快消品销售").model_copy(update={"kind": "project"}),
            work(role="快消品销售").model_copy(update={"historical": True}),
        ):
            self.assertEqual(check(rule, sample).state, "unknown", sample)

    def test_employer_industry_uses_same_active_catalog_reference(self):
        rule = Criterion("餐饮行业经验", True, "餐饮行业经验", "industry", ref="food")
        direct = work(sector="餐饮服务")
        direct.industries[0].concept_code = "food"
        self.assertEqual(check(rule, direct).state, "supported")
        direct.industries[0].relationship = "customer_industry"
        self.assertEqual(check(rule, direct).state, "unknown")
        direct.industries[0].relationship = "work_industry"
        direct.industries[0].concept_code = "hospitality"
        self.assertEqual(check(rule, direct).state, "unknown")

    def test_qualification_only_counts_time_dedicated_to_the_specialty(self):
        customer = Criterion("客户服务一年", True, "客户服务", "experience", years=1)
        self.assertEqual(check(customer, work(role="客服专员")).state, "supported")
        self.assertEqual(
            check(customer, work(activity="负责客户服务")).state, "unknown"
        )
        self.assertEqual(
            check(customer, work(activity="全程负责客户服务")).state, "supported"
        )
        face = Criterion("面销经验", True, "面销", "experience")
        self.assertEqual(check(face, work(activity="负责店面销售")).state, "unknown")
        self.assertEqual(check(face, work(activity="负责面销")).state, "supported")

    def test_industry_and_sales_same_episode(self):
        scope = Criterion("珠宝行业销售", True, "珠宝行业销售", "experience", years=2)
        self.assertEqual(
            check(
                scope, work(sector="珠宝", role="出纳"), work(2, role="销售经理")
            ).state,
            "unknown",
        )
        result = check(scope, work(sector="珠宝", role="销售顾问"))
        self.assertEqual(result.state, "supported")
        self.assertIn("珠宝", result.evidence[0].snippet)
        self.assertIn("销售顾问", result.evidence[0].snippet)
        self.assertEqual(check(scope, work(role="珠宝销售专员")).state, "supported")

    def test_specific_role_alternatives_keep_their_own_scope(self):
        for subject, target, distractor in (
            ("4S店销售", "汽车4S店销售顾问", "汽车销售顾问"),
            ("车险销售", "车险销售专员", "人寿保险销售"),
            ("保险销售", "车险营销", "车险理赔"),
            ("服务台", "IT服务台专员", "客户经理"),
            ("行政文秘", "行政秘书", "行政助理"),
            ("驻店延保岗", "驻店延保专员", "店长"),
            ("渠道销售", "渠道销售代表", "销售代表"),
        ):
            criterion = Criterion(subject, True, subject, "experience", years=1)
            with self.subTest(subject=subject):
                self.assertEqual(check(criterion, work(role=target)).state, "supported")
                self.assertEqual(
                    check(criterion, work(role=distractor)).state, "unknown"
                )

    def test_management_scope_requires_the_same_sector_and_period(self):
        term = "客服行业团队管理"
        role = Criterion(term, True, term, "experience", years=3)
        self.assertEqual(check(role, work(role="客服主管")).state, "supported")
        self.assertEqual(
            check(role, work(sector="客服", role="团队经理")).state, "supported"
        )
        self.assertEqual(
            check(
                role, work(1, sector="客服", role="客服专员"), work(2, role="团队经理")
            ).state,
            "unknown",
        )

    def test_specialization_does_not_borrow_the_full_tenure(self):
        general = Criterion("测试四年", True, "软件测试", "experience", years=4)
        specialist = Criterion(
            "AI测试两年", True, "AI产品软件测试", "experience", years=2
        )
        whole = work(
            role="软件测试工程师",
            activity="负责AI产品软件测试",
            start="2017",
            end="2020",
        )
        ai = work(2, role="AI产品软件测试工程师", start="2021", end="2021")
        self.assertEqual(check(general, whole, ai).state, "supported")
        self.assertEqual(check(specialist, whole, ai).state, "unknown")
        self.assertEqual(
            check(
                specialist,
                whole,
                ai,
                work(3, role=ai.position, start="2021", end="2021"),
            ).state,
            "unknown",
        )
        self.assertEqual(
            check(
                specialist,
                whole,
                ai,
                work(3, role=ai.position, start="2022", end="2022"),
            ).state,
            "supported",
        )

    def test_skill_reference_grade_and_months_must_coexist(self):
        criterion = Criterion(
            "熟悉工具一年", True, "PowerPoint", "skill", ref="ppt", level=2, years=1
        )

        def disclosure(grade, months, **values):
            return fact(
                "PPT",
                "skill_practice",
                level=grade,
                months=months,
                refs=[("skill", "ppt")],
                evidence=[source_proof("resume_work_experience", 1, "本人使用 PPT")],
                **values,
            )

        self.assertEqual(
            check(criterion, items=[disclosure("熟悉", "12")]).state, "supported"
        )
        self.assertNotEqual(
            check(
                criterion, items=[disclosure("精通", "6"), disclosure("了解", "18")]
            ).state,
            "supported",
        )
        self.assertNotEqual(
            check(criterion, items=[disclosure("精通", "12", years="0.5年")]).state,
            "supported",
        )
        self.assertEqual(manual_criterion("熟悉 PPT", True).level, 2)

    def test_exclusions_cannot_prevent_eligibility_or_earn_a_preference(self):
        for name, kind in (("不要理科专业", "major"), ("不接受乙方经历", "experience")):
            row = portrait_row(name, kind, id=1)
            self.assertFalse(recommendation_criteria([row]))
            self.assertFalse(
                recommendation_criteria([row | {"min_value": 2, "unit": "year"}])
            )
