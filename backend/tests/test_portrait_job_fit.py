import unittest
from datetime import date
from types import SimpleNamespace
from unittest.mock import MagicMock, patch

from pydantic import ValidationError

from app.exception.errors import BusinessError
from app.schemas.portrait_fit import CatalogTarget, ManualTarget
from app.schemas.talent_occupational_facts import OccupationalFacts
from app.schemas.talent_profile import ProfileEvidence
from app.services.talent.job_fit import (
    Criterion,
    assess,
    catalog_criteria,
    compare_criteria,
    compare_job,
    manual_criterion,
)
from app.services.talent.recommendation import _fit_intent, _search_input


def fact(label, basis, historical=False, refs=(), evidence=(), **fields):
    return SimpleNamespace(
        label=label,
        basis=basis,
        historical=historical,
        value=label,
        fields=[SimpleNamespace(key=k, value=v) for k, v in fields.items()],
        catalog_refs=[SimpleNamespace(catalog=c, reference=r) for c, r in refs],
        evidence=list(evidence),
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


def portrait_row(name, kind, *, tier="required", **fields):
    return {
        "label": name,
        "kind": kind,
        "tier": tier,
        "basis": "explicit",
        "concept_code": None,
        "certificate_id": None,
        "min_proficiency_code": None,
        "min_value": None,
        "max_value": None,
        "unit": None,
        "experience_group": None,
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

    def test_unrestricted_slots_and_opportunity_terms_do_not_make_filters(self):
        rows = [
            portrait_row("学历要求：不限", "education", tier="hard"),
            portrait_row("工作经验不限", "work_years"),
            portrait_row("No prior experience required", "experience"),
            portrait_row("上海", "work_city", tier="hard"),
            portrait_row("早晚班轮换", "work_schedule"),
            portrait_row("最低 0 年工作经验", "work_years", min_value=0, unit="year"),
            portrait_row("具备相关项目经验优先", "project", tier="preferred"),
        ]
        criteria = list(catalog_criteria({"portrait_id": 1}, rows))
        self.assertEqual([rule.text for rule in criteria], ["具备相关项目经验优先"])
        self.assertFalse(criteria[0].required)

    def test_simple_alternative_matches_one_branch_without_combining_conjunction(self):
        rows = [
            portrait_row("Excel 或 Python", "tool"),
            portrait_row("Excel 或 Python 且能带队", "tool"),
            portrait_row("本科及以上或大专", "education", tier="hard"),
        ]
        criteria = list(catalog_criteria({"portrait_id": 1}, rows))
        portrait = SimpleNamespace(
            feature_groups=[SimpleNamespace(items=self.facts)], occupational_facts=None
        )
        results = compare_criteria(
            portrait, criteria, None, date(2026, 12, 5), strict=True
        )
        self.assertEqual(
            [item.state for item in results], ["supported", "unknown", "supported"]
        )
        self.assertTrue(all(item.required for item in results))

    def test_education_mode_and_language_grade_require_same_comparable_disclosure(self):
        rules = list(
            catalog_criteria(
                {"portrait_id": 1},
                [
                    portrait_row("全日制本科", "education_mode"),
                    portrait_row("熟练英语", "language", min_proficiency_code=3),
                ],
            )
        )
        facts = [
            fact("本科", "education_record", degree="本科", studyMode="非全日制"),
            fact("大专", "education_record", degree="大专", studyMode="全日制"),
            fact("英语", "language_record", ability="阅读", level="精通"),
            fact("英语", "language_record", level="CET-6"),
        ]
        self.assertEqual(
            [assess(rule, facts, None, date(2026, 12, 5))[0] for rule in rules],
            ["unknown", "unknown"],
        )
        facts += [
            fact("本科", "education_record", degree="本科", studyMode="全日制"),
            fact("英语", "language_record", level="熟练"),
        ]
        self.assertEqual(
            [assess(rule, facts, None, date(2026, 12, 5))[0] for rule in rules],
            ["supported", "supported"],
        )

    def test_business_client_employer_and_project_facts_stay_distinct(self):
        work = {
            "kind": "work",
            "company": "市民软件",
            "source": {
                "resumeId": "10",
                "revision": 1,
                "sourceType": "resume_work_experience",
                "recordId": "20",
            },
            "historical": False,
            "industries": [
                {
                    "relationship": "direct_business",
                    "origin": "resume_statement",
                    "name": "SaaS",
                    "evidence": "本人负责 SaaS 软件销售",
                },
                {
                    "relationship": "customer_industry",
                    "origin": "resume_statement",
                    "name": "乳制品",
                    "evidence": "为乳制品企业交付系统",
                },
            ],
            "skills": [],
        }
        project = {
            **work,
            "kind": "project",
            "project": "门店上线",
            "source": {
                **work["source"],
                "sourceType": "resume_project_experience",
                "recordId": "21",
            },
        }
        facts = OccupationalFacts(
            experiences=[work, project],
            industry_durations=[],
            credentials=[],
            job_intent_options=[],
        )
        rules = list(
            catalog_criteria(
                {"portrait_id": 1},
                [
                    portrait_row("市民软件任职经验", "company"),
                    portrait_row("SaaS 业务经验", "business_domain"),
                    portrait_row("乳制品业务经验", "business_domain"),
                    portrait_row("乳制品客户经验", "client_sector"),
                    portrait_row("门店上线项目经验", "project"),
                ],
            )
        )
        portrait = SimpleNamespace(feature_groups=[], occupational_facts=facts)
        rows = compare_criteria(portrait, rules, None, date(2026, 12, 5), strict=True)
        self.assertEqual(
            [row.state for row in rows],
            ["supported", "supported", "unknown", "supported", "supported"],
        )
        self.assertEqual(rows[-1].evidence[0].record_id, "21")

    def test_recall_preserves_distinct_condition_dimensions(self):
        terms, references, vector_terms = _search_input(
            [
                portrait_row("岗位经验不限", "experience", dimension="experience"),
                portrait_row("工作经验不限", "experience", dimension="experience"),
                portrait_row(
                    "Excel", "tool", concept_code="EXCEL", dimension="capability"
                ),
                portrait_row("SQL", "skill", dimension="capability"),
                portrait_row(
                    "英语", "language", concept_code="EN", dimension="credentials"
                ),
                portrait_row(
                    "客户经理", "role", concept_code="TITLE", dimension="occupation"
                ),
                portrait_row(
                    "银行客户经验",
                    "client_sector",
                    concept_code="BANK",
                    dimension="industry",
                ),
            ]
        )
        self.assertNotIn("工作经验不限", terms)
        self.assertNotIn("岗位经验不限", terms)
        self.assertEqual(
            vector_terms[:4], ["Excel", "英语", "客户经理", "银行客户经验"]
        )
        self.assertEqual(
            references,
            {
                "skill:EXCEL",
                "language:EN",
                "position:TITLE",
                "function:TITLE",
                "industry:BANK",
            },
        )

    def test_industry_experience_uses_supported_lower_bound_only(self):
        proofs = [
            {
                "resumeId": "10",
                "revision": 1,
                "sourceType": "resume_work_experience",
                "recordId": "20",
            }
        ]
        facts = OccupationalFacts(
            experiences=[],
            industry_durations=[
                {
                    "name": "医药",
                    "conceptCode": "MED",
                    "relationship": "work_industry",
                    "minMonths": 24,
                    "partial": True,
                    "sources": proofs,
                }
            ],
            credentials=[],
            job_intent_options=[],
        )
        criteria = list(
            catalog_criteria(
                {"portrait_id": 1},
                [
                    portrait_row(
                        "至少2年医药行业经验", "industry", min_value=2, unit="year"
                    ),
                    portrait_row(
                        "至少3年医药行业经验", "industry", min_value=3, unit="year"
                    ),
                    portrait_row(
                        "至少2年医药项目经验",
                        "industry",
                        concept_code="MED",
                        min_value=2,
                        unit="year",
                    ),
                ],
            )
        )
        portrait = SimpleNamespace(feature_groups=[], occupational_facts=facts)
        results = compare_criteria(
            portrait, criteria, None, date(2026, 12, 5), strict=True
        )
        self.assertEqual(
            [row.state for row in results], ["supported", "unknown", "unknown"]
        )
        self.assertEqual(results[0].evidence[0].record_id, "20")

    def test_opportunity_alignment_keeps_each_candidate_intent_option_intact(self):
        source = {
            "resumeId": "10",
            "recordId": "20",
            "revision": 1,
            "sourceType": "resume_intent",
        }
        facts = OccupationalFacts(
            experiences=[],
            industry_durations=[],
            credentials=[],
            job_intent_options=[
                {"workType": 1, "workArrangement": "远程办公", "source": source},
                {
                    "workType": 2,
                    "workArrangement": "现场办公",
                    "source": {**source, "recordId": "21"},
                },
            ],
        )
        portrait = SimpleNamespace(occupational_facts=facts)
        header = {
            "title_concept_code": None,
            "work_city_code": None,
            "industry_concept_code": None,
            "employment_type": 1,
            "work_mode": 1,
        }
        today = date(2026, 12, 5)
        self.assertEqual(_fit_intent(portrait, header, today)[0], "different")
        header["work_mode"] = 3
        state, fields, matched = _fit_intent(portrait, header, today)
        self.assertEqual(
            (state, fields, matched.record_id),
            ("aligned", ["用工类型", "办公方式"], "20"),
        )

    def test_grouped_mandatory_requirements_share_the_same_source_episode(self):
        today = date(2026, 12, 3)
        proof = ProfileEvidence(
            resume_id="3",
            record_id="11",
            revision=1,
            source_type="resume_work_experience",
            snippet="医院信息化项目使用 SQL",
        )
        other = proof.model_copy(update={"record_id": "12"})
        industry = fact(
            "医疗行业",
            "resume_industry",
            refs=[("industry", "HY000123")],
            evidence=[proof],
        )
        skill = fact("SQL", "skill_practice", refs=[("skill", "S1")], evidence=[other])
        portrait = SimpleNamespace(
            feature_groups=[SimpleNamespace(items=[industry, skill])]
        )
        criteria = list(
            catalog_criteria(
                {},
                [
                    catalog_row(
                        "医疗行业",
                        requirement_type=6,
                        concept_code="HY000123",
                        experience_group="clinical",
                    ),
                    catalog_row("SQL", concept_code="S1", experience_group="clinical"),
                ],
            )
        )
        partial = compare_criteria(portrait, criteria, None, today)
        self.assertEqual([item.state for item in partial], ["unknown", "unknown"])
        self.assertTrue(all(item.experience_group == "clinical" for item in partial))
        skill.evidence = [proof]
        complete = compare_criteria(portrait, criteria, None, today)
        self.assertEqual([item.state for item in complete], ["supported", "supported"])
        self.assertEqual(
            [item.evidence[0].record_id for item in complete], ["11", "11"]
        )

    def test_model_skill_supports_preference_only_with_personal_practice(self):
        today = date(2026, 12, 3)
        record = {
            "resumeId": "3",
            "revision": 1,
            "sourceType": "resume_project_experience",
            "recordId": "11",
        }

        def comparison(relation, required):
            occupation = OccupationalFacts.model_validate(
                {
                    "experiences": [
                        {
                            "kind": "project",
                            "source": record,
                            "historical": False,
                            "industries": [],
                            "skills": [],
                            "skillCandidates": [
                                {
                                    "conceptCode": "S1",
                                    "name": "SQL",
                                    "weight": 0.9,
                                    "relevance": 0.9,
                                    "confidence": 0.9,
                                    "relationship": relation,
                                    "evidence": [
                                        {
                                            "basis": "talent_semantic",
                                            "snippet": "SQL 查订单",
                                        }
                                    ],
                                }
                            ],
                        }
                    ],
                    "industryDurations": [],
                    "credentials": [],
                    "jobIntentOptions": [],
                }
            )
            portrait = SimpleNamespace(feature_groups=[], occupational_facts=occupation)
            rule = Criterion(
                "SQL", required, "SQL", "skill", ref="S1", experience_group="data"
            )
            return compare_criteria(portrait, [rule], None, today)[0]

        self.assertEqual(comparison("team_environment", False).state, "unknown")
        self.assertEqual(comparison("practiced_skill", True).state, "unknown")
        positive = comparison("practiced_skill", False)
        self.assertEqual(
            (positive.state, positive.evidence[0].record_id), ("supported", "11")
        )

    def test_industry_preference_uses_semantic_confidence_and_relationship(self):
        def comparison(basis, relation):
            occupation = OccupationalFacts.model_validate(
                {
                    "experiences": [
                        {
                            "kind": "work",
                            "source": {
                                "resumeId": "3",
                                "revision": 1,
                                "sourceType": "resume_work_experience",
                                "recordId": "11",
                            },
                            "historical": False,
                            "industries": [],
                            "skills": [],
                            "industryCandidates": [
                                {
                                    "conceptCode": "DAIRY",
                                    "name": "乳制品",
                                    "confidence": 0.88,
                                    "relationship": relation,
                                    "evidence": [{"basis": basis, "snippet": "乳制品"}],
                                }
                            ],
                        }
                    ],
                    "industryDurations": [],
                    "credentials": [],
                    "jobIntentOptions": [],
                }
            )
            portrait = SimpleNamespace(feature_groups=[], occupational_facts=occupation)
            rule = Criterion(
                "乳制品行业经验", False, "乳制品行业经验", "industry", ref="DAIRY"
            )
            return compare_criteria(portrait, [rule], None, date(2026, 12, 3))[0]

        self.assertEqual(comparison("industry_claim", "work_industry").state, "unknown")
        self.assertEqual(
            comparison("talent_semantic", "customer_industry").state, "unknown"
        )
        semantic = comparison("talent_semantic", "work_industry")
        self.assertEqual(
            (semantic.state, semantic.evidence[0].confidence), ("supported", 0.88)
        )

    def test_strict_does_not_equate_driving_practice_with_title_or_certificate(self):
        proof = ProfileEvidence(
            resume_id="3",
            revision=1,
            record_id="11",
            source_type="resume_work_experience",
            snippet="配送驾驶员",
        )
        occupation = fact(
            "配送驾驶员",
            "work_record",
            evidence=[proof],
            responsibilities="培训司机驾驶厢式货车",
        )
        documents = SimpleNamespace(
            feature_groups=[SimpleNamespace(items=[occupation])]
        )
        rule = Criterion("驾驶实操", True, "驾驶实操", "experience")
        today = date(2026, 12, 3)
        self.assertEqual(
            compare_criteria(documents, [rule], None, today, strict=True)[0].state,
            "unknown",
        )
        occupation.fields[0].value = "持有驾驶证并开展车辆巡视"
        self.assertEqual(
            compare_criteria(documents, [rule], None, today, strict=True)[0].state,
            "unknown",
        )
        occupation.fields[0].value = "独立驾驶厢式货车完成配送"
        result = compare_criteria(documents, [rule], None, today, strict=True)[0]
        self.assertEqual(
            (result.state, result.evidence[0].snippet),
            ("supported", "独立驾驶厢式货车完成配送"),
        )

    def test_strict_valid_license_requires_validity_evidence_and_correct_class(self):
        credential = {
            "family": "driver_license",
            "name": "机动车驾驶证 C1",
            "licenseClasses": ["C1"],
            "possessionStatus": "reported",
            "validityStatus": "unknown",
            "verificationStatus": "unverified",
            "source": {
                "resumeId": "3",
                "revision": 1,
                "recordId": "8",
                "sourceType": "resume_certificate",
                "snippet": "机动车驾驶证 C1",
            },
        }
        rule = Criterion("有效C1驾照", True, "有效C1驾照", "certificate")
        today = date(2026, 12, 3)

        def comparison(**changes):
            occupation = OccupationalFacts.model_validate(
                {
                    "experiences": [],
                    "industryDurations": [],
                    "jobIntentOptions": [],
                    "credentials": [credential | changes],
                }
            )
            docs = SimpleNamespace(feature_groups=[], occupational_facts=occupation)
            return compare_criteria(docs, [rule], None, today, strict=True)[0]

        self.assertEqual(comparison().state, "unknown")
        self.assertEqual(comparison(validUntil="2025-01-01").state, "gap")
        self.assertEqual(
            comparison(validUntil="2028-01-01", licenseClasses=["C2"]).state, "unknown"
        )
        valid = comparison(validUntil="2028-01-01")
        self.assertEqual(valid.state, "supported")
        self.assertIn("2028-01-01", valid.evidence[0].snippet)

    def test_strict_scoped_practice_is_distinct_from_disclosed_skill_grade(self):
        item = fact("SQL", "skill_declared", refs=[("skill", "S1")], level="熟练")
        docs = SimpleNamespace(feature_groups=[SimpleNamespace(items=[item])])
        today = date(2026, 12, 3)
        grade = Criterion("熟练SQL", True, "SQL", "skill", level=3, ref="S1")
        practice = Criterion("SQL实操", True, "SQL实操", "skill", ref="S1")
        self.assertEqual(
            compare_criteria(docs, [grade], None, today, strict=True)[0].state,
            "supported",
        )
        self.assertEqual(
            compare_criteria(docs, [practice], None, today, strict=True)[0].state,
            "unknown",
        )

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

    def test_high_school_minimum_does_not_accept_ambiguous_education_bucket(self):
        criterion = next(catalog_criteria({"education_level_min": 1}, []))
        self.assertEqual(criterion.text, "高中及以上")
        for education, expected in (
            ("高中及以下", "unknown"),
            ("初中", "gap"),
            ("普通高中", "supported"),
            ("大专", "supported"),
        ):
            with self.subTest(education=education):
                evidence = [fact("第一段教育", "education_record", degree=education)]
                self.assertEqual(
                    assess(criterion, evidence, None, date.today())[0], expected
                )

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
        target = CatalogTarget(kind="catalog", expected_profile_version=2, job_id="3")
        for order in ((False, True), (True, False)):
            rows = [catalog_row("Excel", required=value) for value in order]
            rows.append(catalog_row("Excel", required=False, min_proficiency_code=3))
            jobs.return_value = ({"title": "测试岗位"}, rows)
            with self.subTest(order=order):
                result = compare_job(MagicMock(), 1, target)
                self.assertEqual(result.title, "测试岗位")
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
