import unittest
from datetime import date
from types import SimpleNamespace

from app.schemas.recommendation.fit import RequirementResult
from app.schemas.talent.occupational_facts import (
    ExperienceIndustry,
    OccupationalExperience,
)
from app.schemas.talent.profile import ProfileEvidence
from app.services.recommendation.job_fit import Criterion, compare_criteria
from app.services.recommendation.relevance import job_title_terms, occupation_relevance
from app.services.recommendation.rules import (
    expected_hard_ids,
    match_order,
    ranking_hits,
    recommendation_criteria,
    summarize_criteria,
)


def profile(**fields):
    source = {
        "resume_id": "1",
        "revision": 2,
        "source_type": "resume_work_experience",
        "record_id": "8",
    }
    episode = OccupationalExperience(
        kind="work", source=source, historical=False, industries=[], skills=[]
    ).model_copy(update=fields)
    return SimpleNamespace(
        feature_groups=[],
        occupational_facts=SimpleNamespace(
            experiences=[episode], credentials=[], industry_durations=[]
        ),
    )


class RecommendationRelevanceTests(unittest.TestCase):
    def test_title_and_bare_answers_are_not_recommendation_conditions(self):
        title = {
            "id": 1,
            "kind": "role",
            "tier": "tag",
            "basis": "explicit",
            "label": "销售岗",
            "use": "recall",
            "use_rank": True,
            "evidence": [
                {
                    "source_table": "job_basic",
                    "source_id": "1",
                    "field": "title",
                    "quote": "销售岗",
                }
            ],
        }
        bare_answer = {
            "id": 2,
            "kind": "business_domain",
            "tier": "tag",
            "basis": "explicit",
            "label": "有",
        }
        preference = {
            "id": 3,
            "kind": "experience",
            "tier": "preferred",
            "basis": "explicit",
            "label": "有车",
        }
        skill = {
            "id": 4,
            "kind": "tool",
            "tier": "tag",
            "basis": "explicit",
            "label": "R",
        }
        duration = title | {"id": 5, "min_value": 2, "unit": "year"}
        explicit_role = title | {
            "id": 6,
            "evidence": [
                *title["evidence"],
                {
                    "source_table": "job_qualification",
                    "source_id": "6",
                    "field": "qualification_text",
                    "quote": "有销售岗任职经历者加分",
                },
            ],
        }
        stray_gate = bare_answer | {"id": 7, "tier": "hard", "label": " ＹＥＳ． "}
        rows = [
            title,
            bare_answer,
            preference,
            skill,
            duration,
            explicit_role,
            stray_gate,
        ]
        criteria = recommendation_criteria(rows)
        self.assertEqual(
            [rule.requirement_id for rule in criteria], ["3", "4", "5", "6"]
        )
        self.assertEqual(expected_hard_ids(rows), set())
        self.assertEqual(summarize_criteria(criteria).preferred, ["有车"])

    @staticmethod
    def experience_rule():
        return {
            "id": 1,
            "kind": "experience",
            "tier": "preferred",
            "basis": "explicit",
            "label": "销售岗任职 或 检测行业经历",
            "facet_code": "EXP.EMPLOYMENT_HISTORY",
            "use": "ranking",
            "use_rank": True,
            "evidence": [
                {
                    "source_table": "job_parse_snapshot",
                    "source_id": "1",
                    "field": "input_text",
                    "quote": "相关岗位/行业经验 有",
                }
            ],
            "rule": {
                "operator": "any",
                "same_experience": False,
                "terms": [
                    {
                        "term_id": 2,
                        "label": "销售岗",
                        "kind": "role",
                        "facet_code": "ROLE.POSITION",
                        "concept_code": "SALES",
                    },
                    {
                        "term_id": 3,
                        "label": "检测",
                        "kind": "industry",
                        "facet_code": "INDUSTRY.EMPLOYER",
                    },
                ],
            },
        }

    def test_related_preference_uses_real_position_and_counts_any_only_once(self):
        rule = self.experience_rule()
        sector = ExperienceIndustry(
            name="检测行业",
            relationship="work_industry",
            origin="resume_field",
            evidence="检测行业",
        )
        criteria = recommendation_criteria([rule])
        for title in (
            "销售 （销售顾问）",
            "销售员",
            "销售督导",
            "区域销售经理",
            "技术销售工程师",
            "销售助理",
        ):
            with self.subTest(title=title):
                portrait = profile(
                    position=title, position_code="SPECIALTY", industries=[sector]
                )
                results = compare_criteria(
                    portrait, criteria, None, date.today(), strict=True
                )
                self.assertEqual(
                    [t.state for t in results[0].terms], ["supported", "supported"]
                )
                self.assertEqual(results[0].terms[0].match_grade, "RELATED")
                self.assertEqual(results[0].evidence[0].snippet, title)
                self.assertEqual(ranking_hits(results)[1:], ([0, 1, 0], [0, 0, 0]))
        for relationship, state in (
            ("work_industry", "supported"),
            ("customer_industry", "unknown"),
        ):
            portrait = profile(
                position="销售数据分析师",
                industries=[sector.model_copy(update={"relationship": relationship})],
            )
            (result,) = compare_criteria(
                portrait, criteria, None, date.today(), strict=True
            )
            self.assertEqual(result.state, state)
            self.assertEqual(result.terms[0].state, "unknown")

    def test_related_practice_is_not_a_title_or_a_qualification(self):
        rule = self.experience_rule()
        portrait = profile(position="导购", responsibilities="负责销售商品")
        results = compare_criteria(
            portrait, recommendation_criteria([rule]), None, date.today(), strict=True
        )
        self.assertEqual(results[0].evidence[0].snippet, "负责销售商品")
        self.assertEqual(
            set(occupation_relevance({"title": "销售岗"}, portrait, results)),
            {"experience"},
        )
        for fields in (
            {"responsibilities": "协助销售团队负责销售商品"},
            {"position": "销售系统开发工程师", "responsibilities": "负责销售数据分析"},
            {"position": "销售经理", "historical": True},
        ):
            (result,) = compare_criteria(
                profile(**fields),
                recommendation_criteria([rule]),
                None,
                date.today(),
                strict=True,
            )
            self.assertNotEqual(result.state, "supported")
        for overrides in (
            {"tier": "hard", "use_gate": True, "use": "qualification"},
            {"rule": rule["rule"] | {"operator": "all"}},
            {
                "rule": rule["rule"]
                | {"terms": [rule["rule"]["terms"][0] | {"label": "销售经理"}]}
            },
            {
                "rule": rule["rule"]
                | {
                    "terms": [
                        rule["rule"]["terms"][0] | {"unit": "year", "min_value": 3}
                    ]
                }
            },
        ):
            (result,) = compare_criteria(
                profile(position="销售顾问", position_code="ADVISOR"),
                recommendation_criteria([rule | overrides]),
                None,
                date.today(),
                strict=True,
            )
            self.assertFalse(result.required)
            if overrides.get("tier") == "hard":
                self.assertEqual(
                    (result.tier, result.state), ("preferred", "supported")
                )
            else:
                self.assertNotEqual(result.state, "supported", overrides)

    def test_inferred_duty_topics_need_personal_actions_and_count_each_topic_once(self):
        examples = {
            "市场开发与客户拓展": "开拓新市场并开发新客户",
            "产品铺货与陈列管理": "负责终端陈列",
            "销售目标达成": "超额完成年度销售目标",
            "客情维护与终端服务": "维护老客户",
            "市场信息与竞品监控": "收集竞品信息",
            "品牌推广与活动执行": "执行门店促销活动",
            "库存与效期管理": "管理商品库存",
        }
        rows = [
            {
                "id": index,
                "kind": "responsibility_scope",
                "tier": "tag",
                "label": heading,
                "basis": "inferred",
                "facet_code": "ROLE.RESPONSIBILITY",
                "use": "recall",
                "use_rank": True,
            }
            for index, heading in enumerate(examples, 1)
        ]
        criteria = recommendation_criteria(rows)
        self.assertEqual(len(criteria), len(examples))
        for heading, clause in examples.items():
            results = compare_criteria(
                profile(responsibilities=clause),
                criteria,
                None,
                date.today(),
                strict=True,
            )
            verified, _, bonus = ranking_hits(results)
            self.assertEqual(bonus, [0, 1, 0], clause)
            self.assertEqual(verified[0].requirement, heading)
            self.assertEqual(verified[0].evidence[0].snippet, clause)
        for text in (
            "完成销售工作",
            "未完成年度销售指标",
            "团队负责开发客户",
            "负责维护客户档案",
            "开发客户管理系统",
            "计划开拓新市场",
            "接受客户开发培训",
            "协助同事执行促销活动",
            "具备市场开拓能力",
            "统计销售目标达成率",
            "希望从事客户开发",
            "不负责终端陈列",
        ):
            results = compare_criteria(
                profile(position="销售顾问", responsibilities=text),
                criteria,
                None,
                date.today(),
                strict=True,
            )
            self.assertEqual(ranking_hits(results)[0], [], text)
        explicit = recommendation_criteria([rows[0] | {"basis": "explicit"}])
        (result,) = compare_criteria(
            profile(responsibilities="开发新客户"),
            explicit,
            None,
            date.today(),
            strict=True,
        )
        self.assertNotEqual(result.state, "supported")

    def test_duty_relevance_and_bonus_use_the_same_personal_activity(self):
        header = {
            "occupational_target": {
                "work_content": [
                    {"label": "客户关系维护"},
                    {"label": "客户开发"},
                    {"label": "活动执行"},
                ]
            }
        }
        bonus = [
            {
                "id": i,
                "tier": "tag",
                "basis": "inferred",
                "kind": "responsibility_scope",
                "label": name,
                "use_rank": True,
                "use": "recall",
            }
            for i, name in enumerate(
                ("客情维护与终端服务", "市场开发与客户拓展", "品牌推广与活动执行"), 4
            )
        ]
        rules = recommendation_criteria([self.experience_rule(), *bonus])
        for clause, duty, preferred in (
            ("负责产品的销售 客户的维护 以及挖掘潜力客户", "客户关系维护", 1),
            ("负责新客户的开发与维护客户订购商品的库存", "客户开发", 0),
            ("活动执行市场推广", "活动执行", 0),
            ("活动落地进行记录备案", None, 0),
            ("深度开发客户消费潜力", None, 0),
            ("辅助同事开发客户", None, 0),
        ):
            candidate = profile(responsibilities=clause)
            results = compare_criteria(
                candidate, rules, None, date.today(), strict=True
            )
            matched, prefs, tags = ranking_hits(results)
            hits = occupation_relevance(header, candidate, results)
            self.assertEqual(sum(prefs), preferred, clause)
            self.assertEqual(sum(tags), int(bool(duty)), clause)
            if duty:
                self.assertEqual(hits["experience"].target, duty, clause)
                self.assertEqual(hits["experience"].evidence, matched[-1].evidence[0])
            else:
                self.assertFalse(hits)

    def test_vehicle_ownership_does_not_mean_work_with_cars(self):
        criteria = recommendation_criteria(
            [
                {
                    "id": 9,
                    "tier": "tag",
                    "basis": "explicit",
                    "kind": "experience",
                    "label": "有车",
                    "use": "recall",
                    "use_rank": True,
                }
            ]
        )
        for clause in (
            "负责制剂车间各工段生产安排",
            "负责销售新车",
            "公司有车",
            "本人没有车",
            "有车险销售经验",
            "有驾驶证",
            "自备车辆",
        ):
            (result,) = compare_criteria(
                profile(responsibilities=clause),
                criteria,
                None,
                date.today(),
                strict=True,
            )
            self.assertEqual(result.state == "supported", clause == "自备车辆", clause)

    def test_sales_title_variants_match_without_a_catalog_code(self):
        for vacancy in ("销售", "BD销售", "销售经理岗", "销售岗", "销售专员-广州"):
            for position in (
                "产品销售",
                "服装导购（服装销售）",
                "区域销售专员",
                "处经理（销售团队经理）",
                "销管（房地产销售总监）",
                "课程销售校园代理",
                "服务员、销售",
            ):
                with self.subTest(vacancy=vacancy, position=position):
                    hits = occupation_relevance(
                        {"title": vacancy}, profile(position=position), []
                    )
                    self.assertEqual(set(hits), {"role_family"})
        self.assertNotIn("销售", job_title_terms("业务代表-无销售性质"))
        self.assertFalse(
            occupation_relevance(
                {"title": "销售经理"}, profile(position="销售系统开发工程师"), []
            )
        )
        self.assertFalse(
            occupation_relevance(
                {"title": "销售经理"},
                profile(position="技术经理", company="汽车销售公司"),
                [],
            )
        )
        self.assertFalse(
            occupation_relevance(
                {"title": "销售"}, profile(position="销售", historical=True), []
            )
        )

    def test_existing_job_preference_or_city_alone_does_not_count_as_practice(self):
        proof = ProfileEvidence(
            resume_id="1",
            revision=1,
            source_type="resume_intent",
            record_id="2",
            snippet="期望销售",
        )
        result = RequirementResult(
            facet_code="INTENT.POSITION",
            required=False,
            state="supported",
            requirement="销售",
            observation="意向一致",
            evidence=[proof],
        )
        self.assertFalse(occupation_relevance({"title": "销售"}, profile(), [result]))
        for phrase in (
            "协助负责销售",
            "负责开发销售系统",
            "负责销售报表",
            "完成销售成功单监听",
            "本人不负责销售",
        ):
            self.assertFalse(
                occupation_relevance(
                    {"title": "销售"}, profile(responsibilities=phrase), []
                ),
                phrase,
            )

    def test_exact_sales_role_beats_adjacent_role_with_more_bonuses(self):
        header = {"title": "销售"}

        def candidate(owner, title, bonuses):
            return {
                "talent_id": owner,
                "score_detail": {
                    "preferred_hits": [0, 1, 0],
                    "tag_hits": [0, bonuses, 0],
                    "occupational_hits": occupation_relevance(
                        header, profile(position=title), []
                    ),
                },
            }

        exact = candidate(1, "销售", 0)
        related = candidate(2, "产品销售", 5)
        self.assertIn("same_position", exact["score_detail"]["occupational_hits"])
        self.assertIn("role_family", related["score_detail"]["occupational_hits"])
        self.assertLess(match_order(exact), match_order(related))
        self.assertLess(match_order(candidate(3, "销售", 5)), match_order(exact))
        self.assertLess(match_order(candidate(3, "销售", 5)), match_order(related))

    def test_equal_totals_prefer_independent_dimensions_then_exact_title(self):
        header = {"title": "销售", "industry_concept_code": "retail"}
        industry = SimpleNamespace(
            relationship="work_industry",
            name="零售",
            concept_code="retail",
            raw_name="零售",
        )
        candidates = [
            profile(industries=[industry]),
            profile(position="产品销售"),
            profile(position="销售"),
            profile(position="产品销售", industries=[industry]),
            profile(
                position="销售",
                responsibilities="负责门店产品销售",
                industries=[industry],
            ),
        ]
        rows = [
            {
                "talent_id": owner,
                "score_detail": {
                    "occupational_hits": occupation_relevance(header, p, []),
                },
            }
            for owner, p in enumerate(candidates)
        ]
        self.assertEqual(
            [row["talent_id"] for row in sorted(rows, key=match_order)], [4, 3, 2, 1, 0]
        )

    def test_position_family_is_relevance_without_proving_a_hard_concept(self):
        header = {
            "title": "销售",
            "title_concept_code": "P1",
            "position_family_codes": {"P2"},
        }
        candidate = profile(position="客户代表", position_code="P2")
        self.assertEqual(
            set(occupation_relevance(header, candidate, [])), {"role_family"}
        )
        rule = Criterion("销售", True, "销售", kind="role", ref="P1")
        (result,) = compare_criteria(candidate, [rule], None, date.today(), strict=True)
        self.assertEqual(result.state, "unknown")

    def test_bare_industry_experience_accepts_the_employer_but_not_its_client(self):
        rules = [
            Criterion("快消品经验", True, "快消品经验", "experience"),
            Criterion("快消品渠道管理经验", True, "快消品渠道管理经验", "experience"),
            Criterion("快消品经验至少两年", True, "快消品经验", "experience", years=2),
        ]
        for relationship, origin, expected in (
            ("work_industry", "resume_field", "supported"),
            ("customer_industry", "resume_statement", "unknown"),
            ("project_context", "resume_statement", "unknown"),
            ("employer_industry", "talent_semantic", "unknown"),
        ):
            industry = SimpleNamespace(
                relationship=relationship,
                origin=origin,
                name="快速消费品",
                raw_name=None,
                evidence="任职行业：快速消费品",
            )
            career = profile(industries=[industry])
            with self.subTest(relationship=relationship, origin=origin):
                checked = compare_criteria(
                    career, rules, None, date.today(), strict=True
                )
                self.assertEqual(
                    [item.state for item in checked], [expected, "unknown", "unknown"]
                )
                if expected == "supported":
                    self.assertEqual(checked[0].evidence[0].record_id, "8")

    def test_similar_duties_require_actual_personal_work_and_cite_the_episode(self):
        header = {
            "title": "区域代表",
            "occupational_target": {
                "work_content": [{"label": "客户开发"}, {"label": "客户拜访"}],
            },
        }
        practicing = profile(
            position="商务顾问",
            responsibilities="独立拓展新客户，定期拜访客户。再次拜访客户。",
        )
        hit = occupation_relevance(header, practicing, [])["experience"]
        self.assertEqual(
            (hit.target, hit.matched, hit.experience_label),
            ("客户开发", "独立拓展新客户", "商务顾问"),
        )
        self.assertEqual(
            (hit.evidence.source_type, hit.evidence.record_id, hit.evidence.revision),
            ("resume_work_experience", "8", 2),
        )
        self.assertEqual([m.target for m in hit.additional_matches], ["客户拜访"])
        for empty in (
            profile(responsibilities="协助团队开拓新客户"),
            profile(responsibilities="熟悉客户开发流程"),
            profile(responsibilities="培训客户开发话术"),
            profile(responsibilities="开发客户开发系统用于管理拜访客户的进度"),
            profile(responsibilities="团队负责开发客户，定期拜访客户"),
            profile(kind="project", activity="项目旨在拓展新客户"),
            profile(tech_stack="客户开发平台"),
        ):
            self.assertFalse(occupation_relevance(header, empty, []), empty)
        partial = profile(responsibilities="独立开拓新客户，配合团队组织拜访客户活动")
        self.assertEqual(
            occupation_relevance(header, partial, [])["experience"].target, "客户开发"
        )

    def test_direct_product_work_is_distinct_from_administering_a_sales_department(
        self,
    ):
        target = {"title": "销售岗"}
        for clause in (
            "负责销售商品",
            "负责销售铸造机械配件等产品",
            "我负责售前组的销售等任务",
        ):
            match = occupation_relevance(target, profile(responsibilities=clause), [])[
                "experience"
            ]
            self.assertEqual(
                (match.work_basis, match.evidence.snippet), ("role_practice", clause)
            )
        for clause in (
            "完成相关的销售合同等存档管理",
            "负责两个渠道的销售资料整理及达成核销",
            "负责销售部日常管理工作",
            "负责销售部所有业务支持工作",
        ):
            self.assertFalse(
                occupation_relevance(target, profile(responsibilities=clause), []),
                clause,
            )
        self.assertFalse(
            occupation_relevance(
                {"title": "店员"},
                profile(responsibilities="负责门店店员的日常工作安排及培养工作"),
                [],
            )
        )

    def test_equivalent_positions_and_industry_entries_retain_their_recorded_wording(
        self,
    ):
        target = {
            "title": "仓管",
            "title_concept_code": "warehouse",
            "position_equivalent_codes": {"keeper"},
        }
        exact = occupation_relevance(
            target, profile(position="仓库管理员", position_code="keeper"), []
        )
        self.assertEqual(exact["same_position"].matched, "仓库管理员")
        self.assertFalse(
            occupation_relevance(
                target, profile(position="订单处理员", position_code="orders"), []
            )
        )
        declared = SimpleNamespace(
            relationship="work_industry",
            name="批发/零售",
            raw_name="批发/零售",
            concept_code=None,
            evidence="行业：批发/零售",
        )
        retail = occupation_relevance(
            {
                "title": "店员",
                "occupational_target": {
                    "positions": [{"label": "店员"}],
                    "industries": [{"label": "零售业"}],
                },
            },
            profile(position="加盟店员", industries=[declared]),
            [],
        )
        self.assertEqual(set(retail), {"role_family", "industry"})
        self.assertEqual(retail["industry"].evidence.snippet, "行业：批发/零售")

    def test_other_positions_in_the_same_recruiting_ad_cannot_add_back_an_unrelated_person(
        self,
    ):
        cashier = profile(position="收银员")
        source = cashier.occupational_facts.experiences[0].source
        proof = ProfileEvidence(
            **source.model_dump(exclude={"snippet"}), snippet="收银员"
        )
        other = RequirementResult(
            facet_code="ROLE.POSITION",
            state="supported",
            required=False,
            requirement="收银员",
            observation="实际任职收银员",
            evidence=[proof],
        )
        scoped = {
            "title": "服务员",
            "occupational_target": {"positions": [{"label": "服务员"}]},
        }
        self.assertFalse(occupation_relevance(scoped, cashier, [other]))
        self.assertFalse(
            occupation_relevance(
                {"title": "收银员", "industry_name": "其他", "occupational_target": {}},
                cashier,
                [other],
            )
        )

    def test_broad_or_adjacent_sector_cannot_be_the_only_proof_for_a_role(self):
        header = {
            "occupational_target": {
                "positions": [{"label": "鲜蛋采销经理"}],
                "industries": [{"label": "互联网", "concept_code": "web"}],
            },
            "industry_neighbors": {"web": {"live"}},
        }
        for name, code in (("互联网", "web"), ("视频直播平台", "live")):
            claim = SimpleNamespace(
                relationship="work_industry",
                name=name,
                raw_name=name,
                concept_code=code,
                evidence=name,
            )
            unrelated = profile(position="平台运营总监", industries=[claim])
            self.assertFalse(occupation_relevance(header, unrelated, []))
            relevant = profile(position="鲜蛋采销经理", industries=[claim])
            hits = occupation_relevance(header, relevant, [])
            self.assertIn("same_position", hits)
            self.assertTrue(any(m.dimension == "industry" for m in hits.values()))

    def test_labour_in_a_neighboring_sector_is_evidence_but_a_client_is_not(self):
        header = {
            "occupational_target": {
                "industries": [{"label": "食品制造", "concept_code": "food"}]
            },
            "industry_neighbors": {"food": {"dairy"}},
        }

        def sector(relation, code):
            return profile(
                industries=[
                    SimpleNamespace(
                        relationship=relation,
                        concept_code=code,
                        raw_name="乳品制造",
                        name="乳品制造",
                        evidence="任职行业：乳品制造",
                    )
                ]
            )

        candidate = sector("work_industry", "dairy")
        hit = occupation_relevance(header, candidate, [])["related_industry"]
        self.assertEqual(
            (hit.target, hit.matched, hit.evidence.snippet),
            ("食品制造", "乳品制造", "任职行业：乳品制造"),
        )
        for other in (
            sector("customer_industry", "food"),
            sector("project_context", "dairy"),
            sector("work_industry", "unrelated"),
        ):
            self.assertFalse(occupation_relevance(header, other, []))

    def test_unrelated_work_cannot_qualify_with_a_shared_office_tool(self):
        other = profile(position="出纳", responsibilities="使用Excel核对上月账务")
        source = other.occupational_facts.experiences[0].source
        proof = ProfileEvidence(
            **source.model_dump(exclude={"snippet"}), snippet="使用Excel核对上月账务"
        )
        tool = RequirementResult(
            facet_code="SKILL.TOOL",
            state="supported",
            required=True,
            requirement="Excel",
            observation="实操 Excel",
            evidence=[proof],
        )
        header = {
            "title": "仓管",
            "occupational_target": {"work_content": [{"label": "库存盘点"}]},
        }
        self.assertFalse(occupation_relevance(header, other, [tool]))

    def test_same_episode_and_distinct_duties_rank_ahead_of_scattered_matches(self):
        header = {
            "title": "市场代表",
            "occupational_target": {
                "positions": [{"label": "市场代表"}],
                "work_content": [{"label": "客户开发"}, {"label": "客户拜访"}],
            },
        }
        separate = profile(position="市场代表")
        episode = profile(
            responsibilities="独立开拓新客户，拜访客户"
        ).occupational_facts.experiences[0]
        separate.occupational_facts.experiences.append(
            episode.model_copy(
                update={"source": episode.source.model_copy(update={"record_id": "15"})}
            )
        )
        same = profile(position="市场代表", responsibilities="独立拓展新客户")
        broader = profile(
            position="市场代表", responsibilities="拓展新客户，拜访客户。开拓新客户。"
        )
        rows = [
            {
                "talent_id": owner,
                "score_detail": {
                    "occupational_hits": occupation_relevance(header, person, [])
                },
            }
            for owner, person in enumerate((separate, same, broader), 1)
        ]
        self.assertEqual(
            [row["talent_id"] for row in sorted(rows, key=match_order)], [3, 2, 1]
        )

    def test_an_unspecified_major_does_not_block_every_candidate(self):
        row = {
            "id": 9,
            "tier": "hard",
            "basis": "explicit",
            "kind": "major",
            "label": "—",
        }
        self.assertEqual(expected_hard_ids([row]), set())
        self.assertEqual(recommendation_criteria([row]), [])
        self.assertEqual(expected_hard_ids([row | {"label": "航空航天"}]), set())

    def test_hard_roles_require_the_named_position_and_grade(self):
        for required, actual, expected in (
            ("产品经理", "高级产品经理", "supported"),
            ("产品经理", "产品经理助理", "unknown"),
            ("高级产品经理", "初级产品经理", "unknown"),
            ("销售主管", "销售专员", "unknown"),
            ("销售经理", "区域销售经理", "supported"),
            ("销售经理", "区域副销售经理", "unknown"),
            ("销售", "销售经理助理", "unknown"),
            ("销售", "服务员（希望销售）", "unknown"),
            ("销售", "区域销售代表", "supported"),
        ):
            with self.subTest(required=required, actual=actual):
                rule = Criterion(required, True, required, kind="role")
                (result,) = compare_criteria(
                    profile(position=actual), [rule], None, date.today(), strict=True
                )
                self.assertEqual(result.state, expected)

    def test_an_occupation_code_does_not_override_a_named_seniority(self):
        rule = Criterion(
            "高级产品经理", True, "高级产品经理", kind="role", ref="product"
        )
        for role, expected in (
            ("初级产品经理", "unknown"),
            ("高级产品经理", "supported"),
        ):
            candidate = profile(position=role, position_code="product")
            (result,) = compare_criteria(
                candidate, [rule], None, date.today(), strict=True
            )
            self.assertEqual(result.state, expected)

    def test_literal_role_does_not_prove_its_duration(self):
        candidate = profile(position="产品销售")
        rules = [
            Criterion("销售经验", True, "销售经验", kind="role"),
            Criterion(
                "销售满12个月",
                True,
                "销售",
                kind="role",
                months_threshold=12,
                facet_code="ROLE.POSITION",
            ),
        ]
        plain, duration = compare_criteria(
            candidate, rules, None, date.today(), strict=True
        )
        self.assertEqual(plain.state, "supported")
        self.assertEqual(plain.evidence[0].record_id, "8")
        self.assertNotEqual(duration.state, "supported")
