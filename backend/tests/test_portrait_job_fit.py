import unittest
from dataclasses import replace
from datetime import date, datetime
from types import SimpleNamespace
from unittest.mock import MagicMock, patch

from pydantic import ValidationError

from app.exception.errors import BusinessError
from app.schemas.recommendation.fit import CatalogTarget, ManualTarget
from app.schemas.talent.occupational_facts import OccupationalFacts
from app.schemas.talent.profile import ProfileEvidence
from app.services.recommendation.job_comparison import compare_job
from app.services.recommendation.job_fit import (
    Criterion,
    _skill_duration,
    assess,
    catalog_criteria,
    compare_criteria,
    manual_criterion,
)
from app.services.recommendation.windows import _fit_intent, _search_input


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


def source_proof(kind, record, snippet):
    return ProfileEvidence(
        resume_id="1",
        revision=1,
        source_type=kind,
        record_id=str(record),
        snippet=snippet,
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


def portrait_row(name, kind, *, tier="hard", **fields):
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
    def test_scoped_tenure_summary_includes_the_bound_without_changing_its_subject(
        self,
    ):
        row = portrait_row("前端", "experience", unit="year", min_value=2)
        (rule,) = catalog_criteria({"portrait_token": "active"}, [row])
        self.assertEqual(
            (rule.text, rule.subject), ("前端（至少 2 年工作经验）", "前端")
        )

    def test_industry_activity_and_duration_must_be_evidenced_by_the_same_work(self):
        src = {"resumeId": "1", "revision": 1, "sourceType": "resume_work_experience"}

        def work(idx, sector, duty, start):
            return {
                "kind": "work",
                "historical": False,
                "position": "销售专员",
                "responsibilities": duty,
                "startDate": start,
                "endDate": "2025-12-31",
                "startPrecision": 3,
                "endPrecision": 3,
                "industries": [
                    {
                        "relationship": "employer_industry",
                        "origin": "resume_field",
                        "name": sector,
                        "evidence": sector,
                    }
                ],
                "skills": [],
                "source": src | {"recordId": str(idx)},
            }

        split = [
            work(1, "饮料", "核算工资", "2020-01-01"),
            work(2, "医疗", "日常负责门店拜访", "2020-01-01"),
            work(3, "饮料", "协助同事整理门店拜访记录", "2020-01-01"),
        ]
        recent = work(4, "饮料", "日常负责门店拜访", "2025-07-01")
        previous = work(5, "饮料", "长期负责走访终端门店", "2024-01-01")
        rules = [
            Criterion(
                f"行业拜访 {m or 0} 个月",
                False,
                "饮料行业门店拜访",
                "experience",
                facet_code="EXP.EMPLOYMENT_HISTORY",
                months_threshold=m,
            )
            for m in (None, 12)
        ]

        def evaluate(work_items):
            occupational = OccupationalFacts.model_validate(
                {
                    "experiences": work_items,
                    "industryDurations": [],
                    "credentials": [],
                    "jobIntentOptions": [],
                }
            )
            profile = SimpleNamespace(
                feature_groups=[], occupational_facts=occupational
            )
            return compare_criteria(profile, rules, None, date(2026, 1, 1), strict=True)

        self.assertEqual([r.state for r in evaluate(split)], ["unknown", "unknown"])
        stated, duration = evaluate(split + [recent])
        self.assertEqual((stated.state, duration.state), ("supported", "partial"))
        self.assertEqual([p.record_id for p in duration.evidence], ["4"])
        self.assertEqual(
            [r.state for r in evaluate(split + [previous])], ["supported", "supported"]
        )
        single = work(6, "饮料", "参加过一次门店拜访", "2020-01-01")
        self.assertEqual(evaluate([single])[1].state, "partial")

    def test_required_arrangements_use_the_whole_clause_and_current_explicit_answers(
        self,
    ):
        header = {"portrait_token": "v", "title": "销售", "work_city_code": "610100"}
        source = {
            "sourceType": "resume_intent",
            "recordId": "5",
            "resumeId": "1",
            "revision": 2,
        }
        today = date(2026, 12, 12)

        def evaluate(label, *options, tier="hard"):
            row = portrait_row(
                label,
                "work_schedule",
                id=7,
                tier=tier,
                use_rank=tier != "hard",
                evidence=[
                    {
                        "source_table": "job_qualification",
                        "source_id": 8,
                        "field": "qualification_text",
                        "quote": label,
                    }
                ],
            )
            rules = list(catalog_criteria(header, [row], enforce_published_hard=True))
            occupation = OccupationalFacts(
                experiences=[],
                industry_durations=[],
                credentials=[],
                job_intent_options=[dict(option, source=source) for option in options],
            )
            portrait = SimpleNamespace(feature_groups=[], occupational_facts=occupation)
            return compare_criteria(
                portrait, rules, None, today, strict=True, job_header=header
            )[0]

        yes = {"nightShiftAcceptance": True}
        no = {"nightShiftAcceptance": False}
        self.assertEqual(evaluate("必须接受夜班", yes).evidence[0].record_id, "5")
        self.assertEqual(
            evaluate("必须接受夜班", yes | {"role": {"name": "销售"}}).state,
            "supported",
        )
        self.assertEqual(evaluate("必须接受夜班", no).state, "gap")
        self.assertEqual(evaluate("必须接受夜班", {}).state, "unknown")
        self.assertEqual(evaluate("必须接受夜班", yes, no).state, "unknown")
        self.assertEqual(
            evaluate("必须接受夜班", no | {"role": {"name": "程序员"}}).state, "unknown"
        )
        self.assertEqual(
            evaluate("必须接受夜班", yes | {"location": {"code": "110100"}}).state,
            "unknown",
        )
        self.assertEqual(
            evaluate("必须接受夜班", yes | {"reportedOn": "2027-01-01"}).state,
            "unknown",
        )
        self.assertEqual(evaluate("必须接受夜班和轮班", yes).state, "partial")
        self.assertEqual(evaluate("必须接受夜班或轮班", no).state, "unknown")
        self.assertEqual(
            evaluate(
                "必须接受夜班或轮班", no | {"rotatingShiftAcceptance": True}
            ).state,
            "supported",
        )
        self.assertEqual(
            evaluate(
                "必须接受长期驻场西安", {"onSiteAssignmentAcceptance": True}
            ).state,
            "unknown",
        )
        self.assertEqual(
            evaluate(
                "必须接受长期驻场西安", {"onSiteAssignmentAcceptance": False}
            ).state,
            "gap",
        )
        self.assertEqual(
            evaluate("必须接受长期出差", {"travelAcceptance": True}).state, "unknown"
        )
        self.assertEqual(
            evaluate("必须接受长期出差", {"travelAcceptance": False}).state, "gap"
        )
        self.assertEqual(
            evaluate("必须接受长期出差", {"maxTravelDaysPerMonth": 0}).state, "gap"
        )
        self.assertEqual(
            evaluate(
                "必须接受每月出差至少8天",
                {"travelAcceptance": True, "maxTravelDaysPerMonth": 5},
            ).state,
            "gap",
        )
        preferred = evaluate("能够接受夜班者优先", yes, tier="preferred")
        self.assertEqual(
            (preferred.state, preferred.required, preferred.use_rank),
            ("supported", False, True),
        )

    def test_stage_restrictions_never_change_recommendations(self):
        rows = [
            portrait_row(label, "candidate_stage")
            for label in ("不接受实习生", "不接受应届生", "不接受在校生")
        ]
        for strict in (True, False):
            self.assertEqual(
                list(
                    catalog_criteria(
                        {"portrait_token": "v"},
                        rows,
                        enforce_published_hard=strict,
                    )
                ),
                [],
            )

    def test_education_permission_is_neither_a_gate_nor_a_preference(self):
        from app.dao.job.requirements import requirement_uses
        from app.services.recommendation.job_fit import published_hard_requirement

        for label in ("接受自考学历", "自考学历亦可接受", "学习方式不限"):
            for tier in ("hard", "preferred", "tag"):
                with self.subTest(label=label, tier=tier):
                    row = portrait_row(
                        label,
                        "education_mode",
                        tier=tier,
                        facet_code="EDU.MODE",
                        use_gate=True,
                        use_rank=True,
                    )
                    self.assertFalse(published_hard_requirement(row))
                    self.assertEqual(requirement_uses(row), (False, False, False))
                    self.assertEqual(
                        list(
                            catalog_criteria(
                                {"portrait_token": "v"},
                                [row],
                                enforce_published_hard=True,
                            )
                        ),
                        [],
                    )

        for label in ("只接受全日制", "不接受自考学历", "接受自考学历，但必须全日制"):
            with self.subTest(restriction=label):
                self.assertFalse(
                    published_hard_requirement(portrait_row(label, "education_mode"))
                )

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

    def test_explicit_degree_is_separate_from_academic_level_and_in_progress_records(
        self,
    ):
        rule = Criterion(
            "工学学士学位",
            True,
            "工学学士学位",
            "education",
            facet_code="BASIC.EDU_DEGREE",
        )
        as_of = date(2026, 12, 8)
        facts = [
            fact("本科", "education_record", degree="本科"),
            fact("文学学士", "education_record", degreeName="文学学士"),
            fact(
                "工学学士",
                "education_record",
                degreeName="工学学士",
                educationStatus="在读",
            ),
        ]
        self.assertEqual(assess(rule, facts, None, as_of)[0], "unknown")
        facts.append(fact("工学学士", "education_record", degreeName="工学学士"))
        self.assertEqual(assess(rule, facts, None, as_of)[0], "supported")

    def test_direct_management_keeps_headcount_and_time_on_one_management_fact(self):
        as_of = date(2026, 12, 8)
        rule = Criterion(
            "直接管理至少5名直属成员满12个月",
            True,
            "直接管理至少5名直属成员满12个月",
            "responsibility_scope",
            facet_code="ROLE.MANAGEMENT",
        )
        team = fact("项目组有8人", "team_context", teamSize="8")
        coordination = fact("协调8名成员交付", "collaboration")
        self.assertEqual(assess(rule, [team, coordination], None, as_of)[0], "unknown")
        count = fact("本人直接管理8名直属成员", "people_management")
        duration = fact("本人直接管理4名直属成员满12个月", "people_management")
        self.assertEqual(assess(rule, [count, duration], None, as_of)[0], "partial")
        direct = fact("本人直接管理8名直属成员，累计12个月", "people_management")
        self.assertEqual(
            assess(rule, [team, coordination, count, duration, direct], None, as_of)[0],
            "supported",
        )

    def test_achievement_requires_personal_result_and_same_unit_and_window(self):
        as_of = date(2026, 12, 8)
        rule = Criterion(
            "一年内签约至少20家经销商",
            True,
            "一年内签约至少20家经销商",
            "achievement",
            facet_code="EXP.ACHIEVEMENT",
        )
        facts = [
            fact("团队一年内签约35家经销商", "outcome"),
            fact("本人一年内签约25项经销商", "outcome"),
        ]
        self.assertEqual(assess(rule, facts, None, as_of)[0], "unknown")
        facts.append(fact("本人签约30家经销商", "outcome"))
        self.assertEqual(assess(rule, facts, None, as_of)[0], "partial")
        facts.append(fact("本人12个月内签约25家经销商", "outcome"))
        self.assertEqual(assess(rule, facts, None, as_of)[0], "supported")

    def test_scoped_role_duration_merges_overlap_as_a_lower_bound(self):
        as_of = date(2026, 12, 8)
        occupation = OccupationalFacts.model_validate(
            {
                "experiences": [
                    {
                        "kind": "work",
                        "historical": False,
                        "position": "工程师",
                        "positionCode": "ZW000001",
                        "startDate": start,
                        "startPrecision": 3 if len(start) == 10 else 2,
                        "endDate": end,
                        "endPrecision": 3 if len(end) == 10 else 2,
                        "industries": [],
                        "skills": [],
                        "source": {
                            "resumeId": "1",
                            "revision": 1,
                            "sourceType": "resume_work_experience",
                            "recordId": str(index),
                        },
                    }
                    for index, (start, end) in enumerate(
                        (
                            ("2025-01-01", "2025-06-30"),
                            ("2025-04-01", "2025-09-30"),
                            ("2025-07", "2025-09"),
                        ),
                        1,
                    )
                ],
                "industryDurations": [],
                "credentials": [],
                "jobIntentOptions": [],
            }
        )
        profile = SimpleNamespace(feature_groups=[], occupational_facts=occupation)
        target = Criterion(
            "工程师任职满12个月",
            True,
            "工程师",
            "role",
            ref="ZW000001",
            facet_code="ROLE.POSITION",
            months_threshold=12,
        )
        (item,) = compare_criteria(profile, [target], None, as_of)
        self.assertEqual(item.state, "partial")
        self.assertIn("至少 9 个月", item.observation)
        self.assertEqual(len(item.evidence), 3)

    def test_industry_tenure_cannot_be_borrowed_from_a_different_role_or_industry(self):
        source = {
            "resumeId": "1",
            "revision": 1,
            "sourceType": "resume_work_experience",
        }
        rows = [
            ("汽车", "销售代表", "2025-01-01", "2025-06-30"),
            ("汽车", "软件开发", "2019-01-01", "2022-01-01"),
            ("零售", "销售代表", "2022-01-01", "2024-01-01"),
        ]
        work = [
            {
                "kind": "work",
                "historical": False,
                "position": role,
                "startDate": start,
                "endDate": end,
                "startPrecision": 3,
                "endPrecision": 3,
                "industries": [
                    {
                        "relationship": "employer_industry",
                        "origin": "resume_field",
                        "name": industry,
                        "evidence": industry,
                    }
                ],
                "skills": [],
                "source": source | {"recordId": str(i)},
            }
            for i, (industry, role, start, end) in enumerate(rows, 1)
        ]
        facts = OccupationalFacts.model_validate(
            {
                "experiences": work,
                "industryDurations": [],
                "credentials": [],
                "jobIntentOptions": [],
            }
        )
        rules = [
            Criterion(
                f"汽车行业销售满{n}个月",
                True,
                "汽车行业销售",
                "role",
                facet_code="ROLE.POSITION",
                months_threshold=n,
            )
            for n in (6, 12)
        ]
        assessed = compare_criteria(
            SimpleNamespace(feature_groups=[], occupational_facts=facts),
            rules,
            None,
            date(2026, 1, 1),
            strict=True,
        )
        self.assertEqual([r.state for r in assessed], ["supported", "partial"])
        self.assertTrue(
            all([e.record_id for e in r.evidence] == ["1"] for r in assessed)
        )

    def test_skill_span_needs_explicit_continuous_use_before_counting_period(self):
        as_of = date(2026, 12, 8)
        occupation = OccupationalFacts.model_validate(
            {
                "experiences": [
                    {
                        "kind": "project",
                        "historical": False,
                        "startDate": start,
                        "startPrecision": 3,
                        "endDate": end,
                        "endPrecision": 3,
                        "industries": [],
                        "skills": [
                            {"name": "SQL", "conceptCode": "SK.SQL", "evidence": quote}
                        ],
                        "source": {
                            "resumeId": "1",
                            "revision": 1,
                            "sourceType": "resume_project_experience",
                            "recordId": str(index),
                        },
                    }
                    for index, (start, end, quote) in enumerate(
                        (
                            ("2025-01-01", "2025-06-30", "本人全程使用 SQL 查询"),
                            ("2025-04-01", "2025-09-30", "本人全程使用 SQL 生成报表"),
                            ("2025-08-01", "2025-12-31", "本人使用 SQL 查询一次"),
                        ),
                        1,
                    )
                ],
                "industryDurations": [],
                "credentials": [],
                "jobIntentOptions": [],
            }
        )
        target = Criterion(
            "SQL 12个月",
            True,
            "SQL",
            "skill",
            ref="SK.SQL",
            facet_code="SKILL.USED",
            months_threshold=12,
        )
        state, note, evidence = _skill_duration(target, occupation.experiences, as_of)
        self.assertEqual(state, "partial")
        self.assertIn("至少 9 个月", note)
        self.assertEqual(len(evidence), 3)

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

    def test_school_bonus_and_hard_residence_use_distinct_published_facts(self):
        rows = [
            portrait_row(
                "北京市朝阳区", "current_location", tier="hard", concept_code="110105"
            ),
            portrait_row("985/211优先", "school_tier", tier="bonus"),
        ]
        location_source = OccupationalFacts.model_validate(
            {
                "experiences": [],
                "industryDurations": [],
                "credentials": [],
                "jobIntentOptions": [],
                "currentLocation": {
                    "code": "110105",
                    "label": "北京/北京市/朝阳区",
                    "source": {
                        "resumeId": "1",
                        "revision": 2,
                        "sourceType": "resume_basic",
                        "recordId": "3",
                        "snippet": "北京/北京市/朝阳区",
                    },
                },
            }
        )
        portrait = SimpleNamespace(
            occupational_facts=location_source,
            feature_groups=[SimpleNamespace(items=self.facts)],
        )
        criteria = list(catalog_criteria({"portrait_token": "current"}, rows))
        for code, expected in (
            ("110105", "supported"),
            ("110108", "unknown"),
            ("110000", "unknown"),
        ):
            with self.subTest(code=code):
                location_source.current_location.code = code
                hard, bonus = compare_criteria(
                    portrait, criteria, None, date.today(), strict=True
                )
                self.assertEqual((hard.required, hard.state), (True, expected))
                self.assertEqual((bonus.required, bonus.state), (False, "supported"))
                self.assertEqual(bonus.tier, "preferred")
                if expected == "supported":
                    self.assertEqual(hard.evidence[0].source_type, "resume_basic")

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
        criteria = list(catalog_criteria({"portrait_token": "current"}, rows))
        self.assertEqual([rule.text for rule in criteria], ["具备相关项目经验优先"])
        self.assertFalse(criteria[0].required)

    def test_portrait_tiers_apply_independently_of_the_business_dimension(self):
        rows = [
            portrait_row(
                "至少1年工作经验",
                "work_years",
                tier="required",
                min_value=1,
                unit="year",
            ),
            portrait_row("普通话", "language", tier="preferred"),
            portrait_row("普通话", "language", tier="tag", priority=3),
            portrait_row("Excel", "tool", tier="requirement"),
            portrait_row("高风险", "risk", tier="hard"),
            portrait_row("不接受应届生", "candidate_stage", tier="hard"),
            portrait_row("现场办公", "work_mode", tier="hard"),
            portrait_row("普通话", "language", tier="required", basis="inferred"),
        ]
        portrait = SimpleNamespace(feature_groups=[SimpleNamespace(items=self.facts)])
        criteria = list(catalog_criteria({"portrait_token": "current"}, rows))
        results = compare_criteria(
            portrait,
            criteria,
            6,
            date.today(),
            strict=True,
            work_evidence=[source_proof("resume_basic", 1, "归档工作经验 6 个月")],
        )
        self.assertEqual(
            [(row.tier, row.required, row.state) for row in results],
            [
                ("hard", True, "gap"),
                ("preferred", False, "supported"),
                ("tag", False, "supported"),
            ],
        )
        self.assertEqual(results[1].requirement, "普通话")
        self.assertEqual(results[2].requirement, "Excel")

    def test_strict_gate_rejects_unproven_support_and_unproven_contradiction(self):
        today = date(2026, 12, 8)
        profile = SimpleNamespace(feature_groups=[])
        rule = Criterion(
            "至少一年",
            True,
            "工作经验",
            "years",
            years=1,
            facet_code="BASIC.WORK_MONTHS",
        )
        for duration in (9, 20):
            with self.subTest(duration=duration):
                self.assertEqual(
                    compare_criteria(profile, [rule], duration, today, strict=True)[
                        0
                    ].state,
                    "unknown",
                )
        blank = [source_proof("resume_basic", 1, "  ")]
        self.assertEqual(
            compare_criteria(
                profile, [rule], 20, today, strict=True, work_evidence=blank
            )[0].state,
            "unknown",
        )
        proof = [source_proof("resume_basic", 1, "归档总工龄 20 个月")]
        self.assertEqual(
            compare_criteria(
                profile, [rule], 20, today, strict=True, work_evidence=proof
            )[0].state,
            "supported",
        )

    def test_unproven_subterm_cannot_make_group_pass(self):
        profile = SimpleNamespace(
            feature_groups=[
                SimpleNamespace(
                    items=[
                        fact("Excel", "skill_declared", level="熟练"),  # no source
                        fact(
                            "Python",
                            "skill_declared",
                            level="熟练",
                            evidence=[source_proof("resume_skill", 2, "熟练 Python")],
                        ),
                    ]
                )
            ]
        )
        excel = Criterion("Excel", True, "Excel", "skill", term_id="1")
        python = Criterion("Python", True, "Python", "skill", term_id="2")
        rules = [
            Criterion(
                operator,
                True,
                operator,
                "group",
                options=(excel, python),
                operator=operator,
                facet_code="SKILL.TOOL",
            )
            for operator in ("all", "any")
        ]
        conjunction, choice = compare_criteria(
            profile, rules, None, date(2026, 12, 8), strict=True
        )
        self.assertEqual((conjunction.state, choice.state), ("partial", "supported"))
        self.assertEqual(
            [term.state for term in choice.terms], ["unknown", "supported"]
        )
        self.assertEqual([ref.record_id for ref in choice.evidence], ["2"])

    def test_simple_alternative_matches_one_branch_without_combining_conjunction(self):
        rows = [
            portrait_row("Excel 或 Python", "tool", tier="preferred"),
            portrait_row("Excel 或 Python 且能带队", "tool", tier="preferred"),
            portrait_row("本科及以上或大专", "education", tier="hard"),
        ]
        criteria = list(catalog_criteria({"portrait_token": "current"}, rows))
        portrait = SimpleNamespace(
            feature_groups=[
                SimpleNamespace(
                    items=[
                        fact(
                            "Excel",
                            "skill_declared",
                            level="熟练",
                            evidence=[source_proof("resume_skill", 2, "熟练 Excel")],
                        ),
                        fact(
                            "大专",
                            "education_record",
                            degree="大专",
                            evidence=[source_proof("resume_education", 3, "大专学历")],
                        ),
                    ]
                )
            ],
            occupational_facts=None,
        )
        results = compare_criteria(
            portrait, criteria, None, date(2026, 12, 5), strict=True
        )
        self.assertEqual(
            [item.state for item in results], ["supported", "supported", "unknown"]
        )
        self.assertEqual([item.required for item in results], [True, False, False])

    def test_education_mode_and_language_grade_require_same_comparable_disclosure(self):
        rules = list(
            catalog_criteria(
                {"portrait_token": "current"},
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
                {"portrait_token": "current"},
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

    def test_role_and_function_records_keep_their_catalogs(self):
        rules = list(
            catalog_criteria(
                {"portrait_token": "current"},
                [
                    portrait_row("设备运维", "role", concept_code="OPERATIONS"),
                    portrait_row("设备运维", "function", concept_code="OPERATIONS"),
                    portrait_row("设备运维", "role"),
                    portrait_row("设备运维", "function"),
                ],
            )
        )
        legacy = next(
            catalog_criteria(
                {},
                [
                    catalog_row(
                        "设备运维", requirement_type=7, concept_code="OPERATIONS"
                    )
                ],
            )
        )
        today = date(2026, 12, 5)
        for refs, expected in (
            (
                [("position", "OPERATIONS")],
                ["supported", "unknown", "supported", "unknown"],
            ),
            (
                [("function", "OPERATIONS")],
                ["unknown", "supported", "unknown", "supported"],
            ),
            ([], ["unknown"] * 4),
        ):
            with self.subTest(refs=refs):
                features = [
                    fact("设备运维", "role_record", refs=refs, rawRole="设备运维")
                ]
                self.assertEqual(
                    [assess(rule, features, None, today)[0] for rule in rules], expected
                )
                if refs:
                    self.assertEqual(
                        assess(legacy, features, None, today)[0], "supported"
                    )

    def test_role_and_function_text_comes_from_its_own_episode_fields(self):
        rules = [
            Criterion("设备运维", True, "设备运维", kind)
            for kind in ("role", "function")
        ]
        for field, expected in (
            ("position", ["supported", "unknown"]),
            ("role", ["supported", "unknown"]),
            ("functionName", ["unknown", "supported"]),
            ("responsibilities", ["unknown", "supported"]),
        ):
            with self.subTest(field=field):
                occupation = self.occupation(
                    "work",
                    **{
                        field: "负责设备运维"
                        if field == "responsibilities"
                        else "设备运维"
                    },
                )
                results = compare_criteria(
                    occupation, rules, None, date.today(), strict=True
                )
                self.assertEqual([row.state for row in results], expected)
                self.assertEqual(
                    next(row.evidence[0].record_id for row in results if row.evidence),
                    "23",
                )

    def test_strict_responsibility_needs_affirmed_personal_performance(self):
        rule = Criterion(
            "仓库出入库复核", True, "仓库出入库复核", "responsibility_scope"
        )
        for responsibility, expected in (
            ("本人未独立负责仓库出入库复核", "unknown"),
            ("本人不负责仓库出入库复核", "unknown"),
            ("本人并未实际执行仓库出入库复核", "unknown"),
            ("本人独立负责仓库出入库复核", "supported"),
        ):
            with self.subTest(responsibility=responsibility):
                profile = self.occupation("work", responsibilities=responsibility)
                item = compare_criteria(
                    profile, [rule], None, date(2026, 12, 8), strict=True
                )[0]
                self.assertEqual(item.state, expected)
                self.assertEqual(bool(item.evidence), expected == "supported")

    def test_function_semantics_support_only_function_preferences(self):
        occupation = self.occupation(
            "work",
            functionCandidates=[
                {
                    "conceptCode": "OPERATIONS",
                    "name": "设备运维",
                    "weight": 0.9,
                    "relevance": 0.9,
                    "confidence": 0.9,
                    "relationship": "owned_role",
                    "evidence": [
                        {"basis": "talent_semantic", "snippet": "本人负责设备运维"}
                    ],
                }
            ],
        )
        rules = [
            Criterion("设备运维", False, "设备运维", kind, ref="OPERATIONS")
            for kind in ("role", "function")
        ]
        results = compare_criteria(occupation, rules, None, date.today(), strict=True)
        self.assertEqual([row.state for row in results], ["unknown", "supported"])
        mandatory = Criterion(
            "设备运维", True, "设备运维", "function", ref="OPERATIONS"
        )
        self.assertEqual(
            compare_criteria(occupation, [mandatory], None, date.today(), strict=True)[
                0
            ].state,
            "unknown",
        )

    def test_project_experience_needs_a_matching_project_record(self):
        title = "工商业屋顶分布式项目"
        rules = [
            Criterion(label, required, label, kind)
            for label, required, kind in (
                (title + "经验", False, "experience"),
                (title + "经历", True, "project"),
            )
        ]
        for kind, fields, expected in (
            ("project", {"project": title}, "supported"),
            ("project", {"project": title.removesuffix("项目")}, "supported"),
            ("work", {"position": title, "responsibilities": title}, "unknown"),
            (
                "project",
                {"project": "户用屋顶分布式项目", "position": title},
                "unknown",
            ),
        ):
            with self.subTest(kind=kind, fields=fields):
                portrait = self.occupation(kind, **fields)
                results = compare_criteria(
                    portrait, rules, None, date.today(), strict=True
                )
                self.assertEqual([row.state for row in results], [expected, expected])
                if expected == "supported":
                    self.assertEqual(results[0].evidence[0].record_id, "23")

    def occupation(self, kind, **fields):
        experience = {
            "kind": kind,
            "source": {
                "resumeId": "3",
                "revision": 1,
                "sourceType": f"resume_{kind}_experience",
                "recordId": "23",
            },
            "historical": False,
            "industries": [],
            "skills": [],
            **fields,
        }
        return SimpleNamespace(
            feature_groups=[],
            occupational_facts=OccupationalFacts(
                experiences=[experience],
                industry_durations=[],
                credentials=[],
                job_intent_options=[],
            ),
        )

    def test_specialty_service_duration_requires_dated_dedicated_work(self):
        rule = Criterion(
            "客服工作满一年",
            True,
            "客户服务",
            "experience",
            facet_code="EXP.EMPLOYMENT_HISTORY",
            months_threshold=12,
        )
        for title, expected in (
            ("手机部客服 （客服专员）", "supported"),
            ("语音客服 | 投诉客服", "supported"),
            ("网络客服", "supported"),
            ("网络客服实习生", "unknown"),
            ("招聘客服", "unknown"),
            ("网络客服助理", "unknown"),
            ("客服 （信用卡销售）", "unknown"),
            ("客服系统开发", "unknown"),
        ):
            with self.subTest(title=title):
                portrait = self.occupation(
                    "work",
                    position=title,
                    startDate="2019-01-01",
                    startPrecision=3,
                    endDate="2021-12-31",
                    endPrecision=3,
                    responsibilities="协助处理客户咨询",
                )
                (result,) = compare_criteria(
                    portrait, [rule], 120, date(2026, 1, 1), strict=True
                )
                self.assertEqual(result.state, expected)

    def test_uncoded_work_titles_can_prove_a_role_and_dated_specialty(self):
        as_of = date(2026, 12, 12)
        role = Criterion(
            "客服经验满一年",
            True,
            "客服",
            "role",
            ref="CS",
            facet_code="ROLE.POSITION",
            months_threshold=12,
        )
        dates = {"startDate": "2020-01-01", "startPrecision": 3, "endPrecision": 3}
        for title, code, end, expected in [
            ("客服", None, "2021-12-31", "supported"),
            ("客服", None, "2020-06-30", "partial"),
            ("客服", "CONFLICTING", "2021-12-31", "unknown"),
            ("客服经理助理", None, "2021-12-31", "unknown"),
        ]:
            with self.subTest(title=title, code=code, end=end):
                person = self.occupation(
                    "work", position=title, positionCode=code, endDate=end, **dates
                )
                (row,) = compare_criteria(person, [role], 100, as_of, strict=True)
                self.assertEqual(row.state, expected)
                self.assertEqual(
                    [proof.record_id for proof in row.evidence],
                    [] if expected == "unknown" else ["23"],
                )

        specialty = Criterion(
            "风电运维相关经验",
            True,
            "风电运维相关经验",
            "experience",
            facet_code="EXP.EMPLOYMENT_HISTORY",
        )
        for title, note, expected in [
            ("风电运维工程师", "", "supported"),
            ("风电运维经理助理", "未曾负责风电运维", "unknown"),
            ("人事专员", "同事负责风电运维", "unknown"),
        ]:
            with self.subTest(title=title, note=note):
                person = self.occupation("work", position=title, responsibilities=note)
                (row,) = compare_criteria(person, [specialty], 100, as_of, strict=True)
                self.assertEqual(row.state, expected)

    def test_recall_preserves_distinct_condition_dimensions(self):
        terms, references = _search_input(
            [
                portrait_row("岗位经验不限", "experience", dimension="industry_role"),
                portrait_row("工作经验不限", "experience", dimension="industry_role"),
                portrait_row(
                    "Excel", "tool", concept_code="EXCEL", dimension="skill_method"
                ),
                portrait_row("SQL", "skill", dimension="skill_method"),
                portrait_row(
                    "英语", "language", concept_code="EN", dimension="language"
                ),
                portrait_row(
                    "客户经理", "role", concept_code="TITLE", dimension="industry_role"
                ),
                portrait_row(
                    "客户管理",
                    "function",
                    concept_code="DUTY",
                    dimension="industry_role",
                ),
                portrait_row(
                    "银行客户经验",
                    "client_sector",
                    tier="tag",
                    concept_code="BANK",
                    dimension="industry_role",
                ),
                portrait_row(
                    "高压电工证",
                    "certificate",
                    tier="tag",
                    certificate_id="15",
                    dimension="certificate",
                ),
                portrait_row("重大风险", "risk", tier="tag", dimension="risk"),
            ]
        )
        self.assertNotIn("工作经验不限", terms)
        self.assertNotIn("岗位经验不限", terms)
        self.assertNotIn("重大风险", terms)
        self.assertTrue({"Excel", "英语", "客户经理", "高压电工证"}.issubset(terms))
        self.assertEqual(
            references,
            {
                "certificate:15",
                "skill:EXCEL",
                "language:EN",
                "position:TITLE",
                "function:DUTY",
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
                {"portrait_token": "current"},
                [
                    portrait_row(
                        "至少2年医药行业经验",
                        "industry",
                        tier="preferred",
                        min_value=2,
                        unit="year",
                    ),
                    portrait_row(
                        "至少3年医药行业经验",
                        "industry",
                        tier="preferred",
                        min_value=3,
                        unit="year",
                    ),
                    portrait_row(
                        "至少2年医药项目经验",
                        "industry",
                        tier="preferred",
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
            [row.state for row in results], ["supported", "partial", "unknown"]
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
        optional = compare_criteria(portrait, criteria, None, today)
        self.assertTrue(all(not item.required for item in optional))
        self.assertCountEqual(
            [item.state for item in optional], ["supported", "unknown"]
        )
        # Exercise the low-level all-required episode check separately from catalog policy.
        criteria = [replace(rule, required=True, tier="hard") for rule in criteria]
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
        item = fact(
            "SQL",
            "skill_declared",
            refs=[("skill", "S1")],
            level="熟练",
            evidence=[source_proof("resume_skill", 2, "技能：熟练 SQL")],
        )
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

    def test_catalog_references_support_rankings_without_external_links(self):
        self.facts = [
            fact(
                "院校",
                "school_directory",
                refs=[("school", "3")],
                qsRank="并列第 36 名",
                qsEdition="2027",
            ),
            fact(
                "公司",
                "employer_distinction",
                refs=[("company", "7")],
                company="公司",
                listing="《财富》中国500强",
                listingYear="2026",
                listingRank="26",
            ),
        ]
        self.assertEqual(self.result("QS100"), "supported")
        self.assertEqual(self.result("名企背景"), "supported")
        self.facts[0].catalog_refs[0].catalog = "major"
        self.facts[1].catalog_refs[0].catalog = "industry"
        self.assertEqual(self.result("QS100"), "unknown")
        self.assertEqual(self.result("名企背景"), "unknown")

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

    def test_employer_listings_require_the_requested_scope_and_edition(self):
        work = self.occupation("work", company="精工自动化")
        listing = fact(
            "精工自动化",
            "employer_distinction",
            company="精工自动化",
            listing="《财富》中国500强",
            listingBand="中国500强",
            listingYear="2025",
            listingSource="https://www.fortunechina.com/ranking",
            evidence=[
                ProfileEvidence(
                    resume_id="3",
                    revision=1,
                    source_type="resume_work_experience",
                    record_id="23",
                    snippet="精工自动化",
                )
            ],
        )
        work.feature_groups = [SimpleNamespace(items=[listing])]
        rows = [
            portrait_row(name, "company", tier="preferred")
            for name in (
                "名企背景",
                "具有《财富》中国500强企业工作经验优先",
                "2025年中国500强企业工作经历",
                "2026年中国500强企业工作经历",
                "世界500强任职经验",
                "头部企业",
                "精工自动化任职经验",
            )
        ]
        rules = list(catalog_criteria({"portrait_token": "current"}, rows))
        results = compare_criteria(work, rules, None, date.today(), strict=True)
        self.assertEqual(
            [row.state for row in results],
            [
                "supported",
                "supported",
                "supported",
                "unknown",
                "unknown",
                "unknown",
                "supported",
            ],
        )
        self.assertEqual(results[1].evidence[0].record_id, "23")
        self.assertIn("2025 年《财富》中国500强", results[1].observation)

        country_listing = next(
            field for field in listing.fields if field.key == "listing"
        )
        country_listing.value = "《财富》世界500强"
        scope = next(field for field in listing.fields if field.key == "listingBand")
        scope.value = "世界500强"
        results = compare_criteria(work, rules, None, date.today(), strict=True)
        self.assertEqual(
            [results[index].state for index in (1, 4)], ["unknown", "supported"]
        )

        unverified = self.occupation("work", company="头部企业")
        result = compare_criteria(
            unverified, [rules[-2]], None, date.today(), strict=True
        )
        self.assertEqual(result[0].state, "unknown")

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

    @patch("app.services.recommendation.job_comparison.read_job_requirements")
    @patch("app.services.recommendation.job_comparison.read_published_match_facts")
    @patch(
        "app.services.recommendation.job_comparison.current_publications",
        return_value={1: {"profile_id": 1, "profile_version": 2}},
    )
    @patch(
        "app.services.recommendation.job_comparison.database_now",
        return_value=datetime(2026, 12, 8),
    )
    def test_catalog_comparison_exposes_current_occupational_targets_and_source(
        self, clock, publications, snapshot, jobs
    ):
        proof = {
            "source_table": "job_basic",
            "source_id": "3",
            "field": "title",
            "quote": "仓库管理员",
        }
        signal = {"label": "仓库管理员", "concept_code": None, "evidence": proof}
        jobs.return_value = (
            {"title": "仓库管理员", "occupational_target": {"positions": [signal]}},
            [],
        )
        person = self.occupation("work", position="仓库管理员")
        person.total_work_months, person.work_evidence = None, []
        snapshot.return_value = person
        job = CatalogTarget(kind="catalog", expected_profile_version=2, job_id="3")
        compared = compare_job(MagicMock(), 1, job)
        self.assertEqual(
            compared.occupational_target.positions[0].evidence.quote, "仓库管理员"
        )
        self.assertEqual(
            [
                (m.dimension, m.matched, m.evidence.record_id)
                for m in compared.occupational_matches
            ],
            [("position", "仓库管理员", "23")],
        )
        other = self.occupation("work", position="医生")
        other.total_work_months, other.work_evidence = None, []
        snapshot.return_value = other
        self.assertEqual(compare_job(MagicMock(), 1, job).occupational_matches, [])
        manual = ManualTarget(
            kind="manual",
            title="仓库管理员",
            expected_profile_version=2,
            required=["Excel"],
        )
        self.assertIsNone(compare_job(MagicMock(), 1, manual).occupational_target)
        optional = ManualTarget(
            kind="manual",
            title="仓库管理员",
            expected_profile_version=2,
            required=[],
            bonus=["熟练使用 Excel"],
        )
        result = compare_job(MagicMock(), 1, optional).results
        self.assertEqual([(row.required, row.tier) for row in result], [(False, "tag")])

    @patch("app.services.recommendation.job_comparison.read_job_requirements")
    @patch("app.services.recommendation.job_comparison.read_current_profile")
    @patch(
        "app.services.recommendation.job_comparison.read_published_match_facts",
        return_value=None,
    )
    @patch(
        "app.services.recommendation.job_comparison.current_publications",
        return_value={1: {"profile_id": 1, "profile_version": 2}},
    )
    @patch(
        "app.services.recommendation.job_comparison.database_now",
        return_value=datetime(2026, 12, 8),
    )
    def test_legacy_skill_duplicates_are_preferences_with_distinct_thresholds(
        self, clock, publications, snapshot, read, jobs
    ):
        read.return_value = SimpleNamespace(
            state=2,
            profile_version=2,
            primary_resume_id="1",
            feature_groups=[SimpleNamespace(items=[])],
            occupational_facts=None,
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
                    [("Excel", False), ("Excel · 熟练", False)],
                )

    @patch("app.services.recommendation.job_comparison.read_current_profile")
    @patch(
        "app.services.recommendation.job_comparison.read_published_match_facts",
        return_value=None,
    )
    @patch(
        "app.services.recommendation.job_comparison.current_publications",
        return_value={1: {"profile_id": 1, "profile_version": 2}},
    )
    @patch(
        "app.services.recommendation.job_comparison.database_now",
        return_value=datetime(2026, 12, 8),
    )
    def test_stale_unpublished_and_historical_facts_cannot_confirm_a_requirement(
        self, clock, publications, snapshot, read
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
            [("unknown", False), ("supported", False)],
        )
        for state, version in ((2, 3), (3, 2), (6, 2)):
            portrait.state, portrait.profile_version = state, version
            with self.assertRaises(BusinessError):
                compare_job(engine, 1, target)
