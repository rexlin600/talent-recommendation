import unittest
from datetime import date
from types import SimpleNamespace
from unittest.mock import MagicMock, patch

from app.exception.errors import BusinessError
from app.schemas.portrait_fit import CatalogTarget, ManualTarget
from app.services.talent.job_fit import (
    Criterion,
    assess,
    catalog_criteria,
    compare_job,
    manual_criterion,
)
from pydantic import ValidationError


def fact(label, basis, historical=False, refs=(), **fields):
    return SimpleNamespace(
        label=label,
        basis=basis,
        historical=historical,
        value=label,
        fields=[SimpleNamespace(key=k, value=v) for k, v in fields.items()],
        catalog_refs=[SimpleNamespace(catalog=c, reference=r) for c, r in refs],
    )


def catalog_row(name, required=True, **fields):
    return {
        "requirement_name": name,
        "effective_must_have": required,
        "requirement_type": 1,
        "evidence_origin": 1,
        "min_proficiency_code": 0,
        "min_years": None,
        "concept_code": "EXCEL",
        "certificate_id": None,
        **fields,
    }


class JobFitRules(unittest.TestCase):
    def setUp(self):
        self.facts = [
            fact("Excel", "skill_declared", level="熟练"),
            fact("普通话", "language_record", level="二级甲等"),
            fact("大学英语四级", "exam_certificate", name="大学英语四级"),
            fact("资质证书", "credential", name="资质证书", validUntil="2025-01-01"),
            fact("院校", "education_record", degree="大专", major="学前教育"),
            fact("学校", "school_directory", schoolAttributes="985 工程、双一流"),
            fact("游戏行业", "project_context"),
            fact("带队实践", "people_management", action="带领团队分配任务"),
            fact("游戏测试", "role_record", rawRole="游戏测试"),
        ]

    def result(self, text, months=None):
        return assess(
            manual_criterion(text, True), self.facts, months, date(2026, 12, 3)
        )[0]

    def test_current_self_report_level_and_compound_or_negated_qualifiers(self):
        for text in ("Excel", "熟练使用 Excel", "Excel / 熟练"):
            self.assertEqual(self.result(text), "supported", text)
        self.assertEqual(self.result("精通 Excel"), "gap")
        for text in (
            "不要求 Excel",
            "熟练 Excel 并掌握 SQL",
            "Excel 经验超过 3 年",
            "Excel 或 Python",
            "熟悉 Excel 宏",
        ):
            self.assertEqual(self.result(text), "unknown", text)

    def test_education_school_background_and_duration_criteria(self):
        self.assertEqual(self.result("本科及以上"), "gap")
        self.assertEqual(self.result("大专学历"), "supported")
        self.assertEqual(self.result("985"), "supported")
        self.assertEqual(self.result("211"), "unknown")
        self.assertEqual(self.result("QS100"), "unknown")
        self.assertEqual(self.result("3年以上工作经验", 35), "gap")
        self.assertEqual(self.result("3年以上工作经验", 36), "supported")
        self.assertEqual(self.result("3年以上工作经验"), "unknown")
        self.assertEqual(self.result("学前教育专业"), "supported")
        self.assertEqual(self.result("5年乳制品行业经验", 120), "unknown")

    def test_explicit_language_and_management_distinguished_from_project_context(self):
        for need in (
            "普通话二级甲等",
            "普通话二乙",
            "CET-4",
            "游戏测试经验",
            "带队经验",
            "游戏项目经验",
        ):
            self.assertEqual(self.result(need), "supported", need)
        self.assertEqual(self.result("普通话一级甲等"), "gap")
        for need in (
            "TEM-4",
            "CET-6",
            "资质证书",
            "游戏行业经验",
            "5人团队管理经验",
            "专业",
        ):
            self.assertEqual(self.result(need), "unknown", need)
        self.facts = [
            fact("统筹进度", "project_lead"),
            fact("团队规模", "team_context"),
        ]
        self.assertEqual(self.result("管理经验"), "unknown")

    def test_mentoring_and_team_management_require_their_own_action(self):
        for action, mentoring, management in (
            ("带教新员工使用系统", "supported", "unknown"),
            ("带领团队分配任务", "unknown", "supported"),
            ("指导三人使用工单管理系统", "supported", "unknown"),
            ("指导三名员工使用工单管理系统", "supported", "unknown"),
            ("带领三人团队编制项目指导手册", "unknown", "supported"),
            ("培训新员工使用客户管理软件", "supported", "unknown"),
            ("管理团队的档案", "unknown", "unknown"),
            ("管理三人使用的设备", "unknown", "unknown"),
            ("学习并管理团队", "unknown", "unknown"),
            ("协助经理指导团队", "unknown", "unknown"),
            ("管理系统", "unknown", "unknown"),
            ("指导", "unknown", "unknown"),
            ("直接管理三人并带教新员工", "supported", "supported"),
        ):
            with self.subTest(action=action):
                self.facts = [fact("人员管理记录", "people_management", action=action)]
                self.assertEqual(self.result("带教经验"), mentoring)
                self.assertEqual(self.result("团队管理经验"), management)

    def test_combined_skill_gates_need_same_record_and_bound_catalog(self):
        rule = Criterion("SQL · 熟练 · 2年", True, "SQL", "skill", 3, 2, ref="S1")
        baseline = [
            fact("SQL", "skill_declared", refs=[("skill", "S1")], level="熟练"),
            fact(
                "SQL",
                "skill_declared",
                refs=[("skill", "S2")],
                years="4 年",
                level="精通",
            ),
        ]
        self.assertEqual(assess(rule, baseline, None, date.today())[0], "unknown")
        baseline.append(
            fact(
                "SQL",
                "skill_declared",
                refs=[("skill", "S1")],
                level="熟练",
                years="2 年",
            )
        )
        self.assertEqual(assess(rule, baseline, None, date.today())[0], "supported")
        text = list(
            catalog_criteria(
                {"education_level_min": 3, "work_years_min": 2, "work_years_max": 5}, []
            )
        )
        self.assertEqual(len(text), 3)
        self.assertEqual(assess(text[-1], [], 70, date.today())[0], "gap")

    def test_request_requires_at_least_one_non_blank_condition(self):
        for rows in ([], [" "]):
            with self.assertRaises(ValidationError):
                ManualTarget(
                    kind="manual",
                    expected_profile_version=1,
                    title="教师",
                    required=rows,
                )

    def test_qs_top_100_requires_an_exact_rank_and_an_edition_on_the_same_record(self):
        def school(
            rank="",
            edition="",
            source="https://www.topuniversities.com/qs-world-university-rankings",
        ):
            return fact(
                "院校",
                "school_directory",
                qsRank=rank,
                qsEdition=edition,
                qsSource=source,
            )

        for facts, expected in (
            ([school("=99", "2026")], "supported"),
            ([school("100", "2026")], "supported"),
            ([school("101", "2026")], "unknown"),
            ([school("483", "2026")], "unknown"),
            ([school("99–103", "2026")], "unknown"),
            ([school("0", "2026")], "unknown"),
            ([school("36", "届次待核实")], "unknown"),
            ([school("36"), school(edition="2026")], "unknown"),
        ):
            self.facts = facts
            with self.subTest(facts=facts):
                self.assertEqual(self.result("QS100"), expected)

    def test_annual_listings_need_a_citable_source(self):
        self.facts = [
            fact("院校", "school_directory", qsRank="第 36 名", qsEdition="2027"),
            fact(
                "公司",
                "employer_distinction",
                company="公司",
                listing="上榜",
                listingYear="2026",
            ),
        ]
        self.assertEqual(self.result("QS100"), "unknown")
        self.assertEqual(self.result("名企背景"), "unknown")
        self.facts = [
            fact(
                "公司",
                "employer_distinction",
                company="公司",
                listing="榜单",
                listingYear="2026",
                listingSource="https://www.fortunechina.com/fortune500/",
            )
        ]
        self.assertEqual(self.result("名企背景"), "supported")

    def test_credentials_must_be_obtained_and_valid_on_the_assessment_date(self):
        for requirement, evidence_name in (
            ("CET-4", "大学英语四级"),
            ("普通话二级甲等", "普通话水平测试二级甲等证书"),
            ("教师资格证", "教师资格证"),
        ):
            for fields, expected in (
                ({"issuedOn": "2026-12-04"}, "unknown"),
                ({"issuedOn": "待核实"}, "unknown"),
                ({"validFrom": "2026-12-04"}, "unknown"),
                ({"validUntil": "2026-12-02"}, "unknown"),
                ({"issuedOn": "2026-12-03", "validUntil": "2026-12-03"}, "supported"),
            ):
                with self.subTest(requirement=requirement, dates=fields):
                    self.facts = [
                        fact(evidence_name, "credential", name=evidence_name, **fields)
                    ]
                    self.assertEqual(self.result(requirement), expected)

    def test_unmapped_education_cannot_prove_an_applicant_is_below_minimum(self):
        self.facts = [
            fact("第一段教育", "education_record", degree="大专"),
            fact("第二段教育", "education_record", degree="硕士在读"),
        ]
        self.assertEqual(self.result("本科及以上"), "unknown")
        self.assertEqual(self.result("大专及以上"), "supported")
        self.facts = self.facts[:1]
        self.assertEqual(self.result("本科及以上"), "gap")

    def test_industry_employment_and_project_context_are_not_interchangeable(self):
        for basis in ("project_context", "resume_industry", "company_directory"):
            self.facts = [fact("乳制品行业", basis, refs=[("industry", "DAIRY")])]
            for term, project in (("乳制品行业经验", False), ("乳制品项目经验", True)):
                expected = (
                    "supported"
                    if (basis == "project_context") == project
                    else "unknown"
                )
                row = catalog_row(term, requirement_type=6, concept_code="DAIRY")
                rule = next(catalog_criteria({}, [row]))
                with self.subTest(basis=basis, term=term):
                    self.assertEqual(self.result(term), expected)
                    self.assertEqual(
                        assess(rule, self.facts, None, date.today())[0], expected
                    )
            self.assertEqual(self.result("5年乳制品行业经验", months=120), "unknown")

    def test_catalog_concept_preserves_text_qualifiers_and_stricter_grade(self):
        evidence = [
            fact("Excel", "skill_declared", refs=[("skill", "EXCEL")], level="熟练")
        ]
        for name, grade, expected in (
            ("不要求Excel", 0, "unknown"),
            ("精通Excel并熟练SQL", 0, "unknown"),
            ("Excel 至少3年", 0, "unknown"),
            ("Excel 或 SQL", 0, "unknown"),
            ("熟练Excel", 2, "supported"),
            ("精通Excel", 2, "gap"),
            ("熟练Excel", 4, "gap"),
        ):
            row = catalog_row(name, min_proficiency_code=grade)
            rule = next(catalog_criteria({}, [row]))
            with self.subTest(name=name, grade=grade):
                self.assertEqual(
                    assess(rule, evidence, None, date.today())[0], expected
                )

    @patch("app.services.talent.job_fit.read_job_requirements")
    @patch("app.services.talent.job_fit.read_current_profile")
    def test_catalog_duplicates_keep_required_and_distinct_thresholds(self, read, jobs):
        read.return_value = SimpleNamespace(
            state=2,
            profile_version=2,
            primary_resume_id="1",
            feature_groups=[SimpleNamespace(items=[])],
        )
        target = CatalogTarget(
            kind="catalog", expected_profile_version=2, job_id="3", job_version=1
        )
        for order in ((False, True), (True, False)):
            rows = [catalog_row("Excel", required=value) for value in order]
            rows.append(catalog_row("Excel", required=False, min_proficiency_code=3))
            jobs.return_value = ({"title": "测试岗位"}, rows)
            with self.subTest(order=order):
                result = compare_job(MagicMock(), 1, target)
                self.assertEqual(result.job_version, 1)
                self.assertEqual(
                    [(r.requirement, r.required) for r in result.results],
                    [("Excel", True), ("Excel · 熟练", False)],
                )

    @patch("app.services.talent.job_fit.read_current_profile")
    def test_stale_unpublished_and_historical_facts_cannot_confirm_a_requirement(
        self, read
    ):
        target = ManualTarget(
            kind="manual",
            expected_profile_version=2,
            title="教师",
            required=["教师资格证", "Excel"],
            preferred=["Excel"],
        )
        engine = MagicMock()
        engine.connect.return_value.__enter__.return_value.scalar.return_value = None
        portrait = SimpleNamespace(
            state=2,
            profile_version=2,
            primary_resume_id="1",
            feature_groups=[
                SimpleNamespace(
                    items=self.facts
                    + [
                        fact(
                            "教师资格证",
                            "credential",
                            historical=True,
                            name="教师资格证",
                        )
                    ]
                )
            ],
        )
        read.return_value = portrait
        comparison = compare_job(engine, 1, target)
        self.assertEqual(
            [(r.state, r.required) for r in comparison.results],
            [("unknown", True), ("supported", True)],
        )
        for state, version in ((2, 3), (3, 2), (6, 2)):
            portrait.state, portrait.profile_version = state, version
            with self.assertRaises(BusinessError):
                compare_job(engine, 1, target)
