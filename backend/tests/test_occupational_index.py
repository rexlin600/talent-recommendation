"""Every positive path through occupation_relevance must survive the inverted index."""

import unittest
from collections import Counter
from dataclasses import replace
from datetime import date
from types import SimpleNamespace

from app.schemas.talent.occupational_facts import (
    OccupationalExperience,
    OccupationalFacts,
)
from app.schemas.talent.profile import ProfileFeatureGroup
from app.services.recommendation.job_fit import Criterion, compare_criteria
from app.services.recommendation.occupational_index import posting_tokens, query_tokens
from app.services.recommendation.relevance import occupation_relevance
from tools.audit_recommendation_coverage import _evaluate, _failed, _Plan


def profile(*, project=False, features=(), **fields):
    source = {
        "resume_id": "1",
        "revision": 1,
        "source_type": "resume_project_experience"
        if project
        else "resume_work_experience",
        "record_id": "1",
    }
    item = OccupationalExperience.model_validate(
        {
            "source": source,
            "kind": "project" if project else "work",
            "historical": False,
            "skills": [],
            "industries": [],
        }
        | fields
    )
    groups = []
    for key, basis, label, quote, refs in features:
        groups.append(
            ProfileFeatureGroup(
                key=key,
                label=label,
                items=[
                    {
                        "group_key": key,
                        "label": label,
                        "value": label,
                        "basis": basis,
                        "historical": False,
                        "fields": [],
                        "evidence": [dict(source, snippet=quote)],
                        "catalog_refs": [
                            {"catalog": catalog, "reference": code, "label": label}
                            for catalog, code in refs
                        ],
                    }
                ],
            )
        )
    return SimpleNamespace(
        occupational_facts=OccupationalFacts(
            experiences=[item],
            industry_durations=[],
            credentials=[],
            job_intent_options=[],
        ),
        feature_groups=groups,
    )


def recalled(header, candidate, rules=()):
    query = query_tokens(header, rules)
    posts = posting_tokens(candidate)
    if query is None:
        return None
    return {name for name, tokens in query.items() if tokens & posts[name]}


class OccupationalIndexTests(unittest.TestCase):
    def assert_covered(self, dimension, header, candidate, rules=()):
        results = compare_criteria(
            candidate, rules, None, date(2026, 12, 12), strict=True
        )
        exact = occupation_relevance(header, candidate, results)
        self.assertIn(dimension, {hit.dimension for hit in exact.values()})
        self.assertIn(dimension, recalled(header, candidate, rules))

    def test_alternate_positions_codes_suffix_in_both_directions_and_other_languages(
        self,
    ):
        for title, actual in (
            ("销售岗", "产品销售员"),
            ("普通车工", "车工"),
            ("车工", "普通车工"),
            ("Sales", "Regional Sales"),
            ("QA", "ＳＣＭ／ＱＡ工程师"),
        ):
            with self.subTest(title=title, actual=actual):
                self.assert_covered(
                    "position", {"title": title}, profile(position=actual)
                )
        header = {
            "title": "库管",
            "title_concept_code": "K",
            "position_family_codes": ["F"],
            "position_equivalent_codes": ["E"],
        }
        self.assert_covered(
            "position", header, profile(position="分拣", position_code="F")
        )
        self.assert_covered(
            "position", header, profile(function_name="入库", function_code="E")
        )
        self.assert_covered(
            "position",
            header,
            profile(
                function_candidates=[
                    {
                        "name": "库存专员",
                        "concept_code": "F",
                        "relationship": "owned_role",
                        "weight": 0.9,
                        "confidence": 0.9,
                        "evidence": [
                            {
                                "basis": "archive_semantic",
                                "relationship": "owned_role",
                                "snippet": "管理入库",
                            }
                        ],
                    }
                ],
            ),
        )
        self.assertFalse(recalled({"title": "配送经理"}, profile(position="财务经理")))

    def test_industry_names_aliases_and_neighbor_codes(self):
        source = {
            "name": "制造",
            "relationship": "work_industry",
            "origin": "resume_field",
            "evidence": "制造",
        }
        self.assert_covered(
            "industry",
            {"industry_name": "FMCG"},
            profile(
                industries=[dict(source, raw_name="快消品/零售业")],
            ),
        )
        self.assert_covered(
            "industry",
            {"industry_name": "零售"},
            profile(
                industries=[dict(source, raw_name="快消品/零售业")],
            ),
        )
        header = {
            "industry_concept_code": "food",
            "industry_neighbors": {"food": ["dairy"]},
        }
        self.assert_covered(
            "industry", header, profile(industries=[dict(source, concept_code="dairy")])
        )
        self.assertFalse(
            recalled(
                header,
                profile(
                    industries=[
                        dict(
                            source,
                            concept_code="dairy",
                            relationship="customer_industry",
                        )
                    ]
                ),
            )
        )

    def test_tail_relaxation_only_adds_candidates_and_does_not_prove_practice(self):
        header = {"title": "销售岗"}
        for sentence in (
            "负责销售产品",
            "我负责售前组的销售等任务",
            "负责本地渠道产品销售工作",
        ):
            self.assert_covered(
                "work_content", header, profile(responsibilities=sentence)
            )
        indirect = profile(responsibilities="负责销售报表")
        self.assertEqual(recalled(header, indirect), {"work_content"})
        self.assertFalse(occupation_relevance(header, indirect, []))
        self.assertFalse(recalled(header, profile(position="销售", historical=True)))
        self.assertFalse(
            recalled(header, profile(position="出纳", responsibilities="核算本月薪资"))
        )
        self.assert_covered(
            "work_content",
            {"occupational_target": {"work_content": [{"label": "客户开发"}]}},
            profile(project=True, activity="负责拓展新客户"),
        )

    def test_typed_condition_source_can_prove_an_occupation_absent_from_episode_fields(
        self,
    ):
        for dimension, facet, kind, key, basis, catalog in (
            ("position", "ROLE.POSITION", "role", "role", "role_record", "position"),
            (
                "industry",
                "INDUSTRY.EMPLOYER",
                "industry",
                "industry",
                "company_directory",
                "industry",
            ),
        ):
            with self.subTest(facet=facet):
                topic = "零售业务"
                candidate = profile(
                    features=[(key, basis, "旧名称", "旧名称", [(catalog, "retail")])]
                )
                requirement = Criterion(
                    topic,
                    False,
                    topic,
                    kind,
                    ref="trade",
                    facet_code=facet,
                    expansions=(("retail", "NARROWER", True),),
                )
                rules = [
                    Criterion(
                        "任选", False, "任选", kind="group", options=(requirement,)
                    )
                ]
                header = {
                    "occupational_target": {
                        "positions" if dimension == "position" else "industries": [
                            {"label": topic}
                        ],
                    }
                }
                self.assertFalse(occupation_relevance(header, candidate, []))
                self.assert_covered(dimension, header, candidate, rules)
                self.assertFalse(
                    recalled({"occupational_target": {}}, candidate, rules)
                )

    def test_non_ranking_rules_keep_direct_targets_required_and_grouped_evidence(self):
        header = {"occupational_target": {"positions": [{"label": "技术服务"}]}}
        candidate = profile(
            features=[("role", "role_record", "旧称", "旧称", [("position", "P")])]
        )
        rule = Criterion(
            "技术服务",
            True,
            "技术服务",
            kind="role",
            facet_code="ROLE.POSITION",
            ref="P",
            use_rank=False,
        )
        self.assert_covered("position", header, candidate, [rule])
        soft = replace(rule, required=False)
        results = compare_criteria(
            candidate, [soft], None, date(2026, 12, 12), strict=True
        )
        self.assertFalse(occupation_relevance(header, candidate, results))
        self.assertFalse(recalled(header, candidate, [soft]))
        self.assert_covered("position", header, profile(position="技术服务"), [soft])
        group = Criterion("任选", False, "任选", kind="group", options=(soft,))
        self.assert_covered("position", header, candidate, [group])

    def test_role_qualified_by_sector_keeps_literal_role_from_the_same_job(self):
        title = "工程行业技术协调"
        header = {"occupational_target": {"positions": [{"label": title}]}}
        candidate = profile(
            position="兼任技术协调",
            industries=[
                {
                    "name": "工程",
                    "relationship": "work_industry",
                    "origin": "resume_field",
                    "evidence": "工程",
                }
            ],
        )
        rule = Criterion(
            title,
            True,
            title,
            "role",
            facet_code="ROLE.POSITION",
            experience_group="same-job",
        )
        self.assertFalse(recalled(header, candidate))
        self.assert_covered("position", header, candidate, [rule])

    def test_only_a_verified_method_may_add_a_work_hit(self):
        for topic, clause in (
            ("客户服务帮助", "负责客户服务"),
            ("办理货物出库", "办理货物出库"),
        ):
            with self.subTest(topic=topic):
                candidate = profile(
                    responsibilities=clause,
                    features=[
                        ("skill", "skill_practice", topic, clause, []),
                    ],
                )
                header = {"occupational_target": {"work_content": [{"label": topic}]}}
                self.assertFalse(occupation_relevance(header, candidate, []))
                method = Criterion(
                    topic, False, topic, "skill", facet_code="SKILL.METHOD"
                )
                self.assert_covered("work_content", header, candidate, [method])

    def test_unresolved_function_retaining_inferred_duties_uses_work_route(self):
        header = {"occupational_target": {"positions": [{"label": "渠道协调"}]}}
        candidate = profile(responsibilities="负责拓展新客户")
        rule = Criterion(
            "渠道协调",
            False,
            "渠道协调",
            "unresolved",
            facet_code="ROLE.FUNCTION",
            tier="preferred",
            inferred_duties=("客户开发",),
        )
        results = compare_criteria(
            candidate, [rule], None, date(2026, 12, 12), strict=True
        )
        self.assertIn("role_family", occupation_relevance(header, candidate, results))
        self.assertEqual(recalled(header, candidate, [rule]), {"work_content"})

    def test_free_text_function_keeps_possible_statements_and_unknown_rules_fail_open(
        self,
    ):
        title = "区域业务协调"
        header = {"occupational_target": {"positions": [{"label": title}]}}
        candidate = profile(responsibilities="本人处理区域业务协调等事项")
        self.assertFalse(occupation_relevance(header, candidate, []))
        condition = Criterion(
            title, False, title, "function", facet_code="ROLE.FUNCTION"
        )
        self.assert_covered("position", header, candidate, [condition])
        unknown = Criterion(title, True, title, "new_rule", facet_code="ROLE.FUNCTION")
        self.assertIsNone(query_tokens(header, [unknown]))
        self.assertFalse(recalled(header, profile(position="前台文员"), [condition]))

    def test_sales_window_occupational_paths_form_a_union_not_a_top_k(self):
        header = {
            "occupational_target": {
                "positions": [{"label": "销售岗"}],
                "industries": [{"label": "检测"}],
                "work_content": [{"label": "客户拜访"}],
            }
        }
        postings = [
            profile(position="销售顾问"),
            profile(
                industries=[
                    {
                        "name": "检测",
                        "origin": "resume_field",
                        "relationship": "work_industry",
                        "evidence": "检测",
                    }
                ]
            ),
            profile(responsibilities="拜访门店"),
        ]
        for seed, dimension in zip(
            postings, ("position", "industry", "work_content"), strict=True
        ):
            self.assert_covered(dimension, header, seed)
        self.assertFalse(recalled(header, profile(position="审计专员")))


class CoverageAuditTests(unittest.TestCase):
    def test_each_gate_can_independently_fail_the_audit(self):
        person = profile(position="销售")
        person.total_work_months = None
        for hard, occupational in ((True, False), (False, True), (True, True)):
            with self.subTest(hard=hard, occupational=occupational):
                plan = _Plan(
                    {"title": "销售岗"},
                    [],
                    set(),
                    {1},
                    {1} if hard else set(),
                    {1} if occupational else set(),
                )
                counts = _evaluate(date(2026, 12, 12), {1: (person, None)}, [plan])
                self.assertEqual(counts["recommendable"], 1)
                self.assertEqual(counts["hard_misses"], int(not hard))
                self.assertEqual(counts["occupational_misses"], int(not occupational))
                self.assertEqual(
                    counts["recommendation_misses"], int(not (hard and occupational))
                )
                self.assertEqual(_failed(counts), not (hard and occupational))

    def test_audit_needs_verifiable_pairs_and_live_postings(self):
        self.assertTrue(_failed(Counter()))
        self.assertTrue(_failed(Counter(pairs=1, missing_facts=1)))
        self.assertTrue(_failed(Counter(pairs=1, fallback_pairs=1)))
