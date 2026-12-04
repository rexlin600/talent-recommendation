import unittest

from app.schemas.talent_occupational_facts import OccupationalExperience
from app.services.talent.profile_experience_classification import (
    experience_classification,
)

REF = "2/resume_work_experience/3"


def term(code, name, *, redirect=None):
    return {"reference": code, "label": name, "standard_code": redirect}


def hit(catalog, code, basis, snippet, *, match="context", raw=None):
    return {
        "catalog": catalog,
        "conceptCode": code,
        "basis": basis,
        "snippet": snippet,
        "rawName": raw,
        "match": match,
    }


def claim(code, name, relationship, origin, quote):
    return {
        "conceptCode": code,
        "name": name,
        "relationship": relationship,
        "origin": origin,
        "evidence": quote,
    }


def classify(knowledge, experience=None, row=None, *, hits=()):
    return experience_classification(
        experience or {},
        row or {},
        knowledge | {"experience_classification": {REF: hits}},
        experience_ref=REF,
    )


class ExperienceClassificationTests(unittest.TestCase):
    def test_orders_actual_work_employer_and_customer_with_their_relationships(self):
        knowledge = {
            "industry": {
                "HY000001": term("HY000001", "新能源汽车"),
                "HY000002": term("HY000002", "软件服务"),
                "HY000003": term("HY000003", "医疗健康"),
                "HY000004": term("HY000004", "商务服务"),
            }
        }
        direct = "本人直接负责新能源汽车售后业务"
        facts = {
            "industries": [
                claim(
                    "HY000003",
                    "医疗健康",
                    "customer_industry",
                    "resume_statement",
                    "服务医疗行业客户",
                ),
                claim(
                    "HY000001",
                    "新能源汽车",
                    "direct_business",
                    "resume_statement",
                    direct,
                ),
                claim(
                    "HY000002",
                    "软件服务",
                    "employer_industry",
                    "company_directory",
                    "甲软件公司",
                ),
            ]
        }
        hypotheses = [
            hit("industry", "HY000001", "responsibility", direct),
            hit("industry", "HY000004", "position_industry", "商务助理"),
            hit("industry", "HY000003", "responsibility", "服务医疗行业客户"),
        ]
        candidates = classify(knowledge, facts, hits=hypotheses)["industryCandidates"]
        self.assertEqual(
            candidates,
            classify(knowledge, facts, hits=list(reversed(hypotheses)))[
                "industryCandidates"
            ],
        )
        self.assertEqual(
            [item["confidence"] for item in candidates], [0.87, 0.73, 0.54, 0.43]
        )
        self.assertEqual(
            [item["evidence"][0]["relationship"] for item in candidates],
            [
                "direct_business",
                "employer_industry",
                "possible_context",
                "customer_industry",
            ],
        )
        self.assertEqual(len(candidates[0]["evidence"]), 1)
        self.assertEqual(len(candidates[-1]["evidence"]), 1)

    def test_primary_title_ranks_over_parenthetical_platform_category(self):
        knowledge = {
            "position": {
                "ZW000001": term("ZW000001", "口腔助理医生"),
                "ZW000002": term("ZW000002", "口腔科医生"),
                "ZW000003": term("ZW000003", "平台口腔职位", redirect="ZW000002"),
            }
        }
        title = "口腔助理医生 （口腔科医生）"
        candidates = classify(
            knowledge,
            {"positionCode": "ZW000003"},
            {"position_title": title},
            hits=[
                hit(
                    "position",
                    "ZW000001",
                    "title",
                    title,
                    raw="口腔助理医生",
                    match="exact",
                ),
                hit("position", "ZW000002", "title", title, raw="口腔科医生"),
            ],
        )["positionCandidates"]
        self.assertEqual(
            [item["conceptCode"] for item in candidates], ["ZW000001", "ZW000002"]
        )
        self.assertEqual([item["confidence"] for item in candidates], [0.92, 0.79])
        self.assertEqual(candidates[1]["evidence"][0]["match"], "context")

    def test_ambiguous_exact_alias_keeps_both_candidates_below_exact_reference(self):
        knowledge = {
            "position": {
                "ZW000002": term("ZW000002", "酒店前台"),
                "ZW000001": term("ZW000001", "前台接待"),
            }
        }
        suggestions = [
            hit("position", code, "title", "接待员", raw="接待员", match="exact")
            for code in reversed(knowledge["position"])
        ]
        candidates = classify(knowledge, hits=suggestions)["positionCandidates"]
        declared = classify(
            knowledge, {"positionCode": "ZW000001"}, {"position_title": "前台接待"}
        )["positionCandidates"]
        self.assertEqual(
            [item["conceptCode"] for item in candidates], ["ZW000001", "ZW000002"]
        )
        self.assertEqual([item["confidence"] for item in candidates], [0.84, 0.84])
        self.assertEqual(declared[0]["confidence"], 0.96)
        self.assertEqual(
            classify(knowledge | {"archived_semantics": {REF: []}}, hits=suggestions)[
                "positionCandidates"
            ],
            [],
        )

    def test_corroboration_requires_different_source_text_and_basis(self):
        knowledge = {"industry": {"HY000001": term("HY000001", "新能源")}}
        declared = "新能源"
        facts = {
            "industries": [
                claim("HY000001", "新能源", "work_industry", "resume_field", declared)
            ]
        }
        candidates = classify(
            knowledge,
            facts,
            hits=[
                hit("industry", "HY000001", "title", declared),
                hit("industry", "HY000001", "responsibility", "调试新能源汽车充电设备"),
                hit(
                    "industry",
                    "HY000001",
                    "responsibility",
                    "跟进新能源汽车充电设备日常维护",
                ),
            ],
        )["industryCandidates"]
        self.assertEqual(candidates[0]["confidence"], 0.96)
        self.assertEqual(len(candidates[0]["evidence"]), 3)

    def test_discards_generic_linked_industries_below_threshold(self):
        terms = {f"HY{i:06}": term(f"HY{i:06}", f"行业{i}") for i in range(11)}
        knowledge = {"industry": terms}
        candidates = classify(
            knowledge,
            hits=[
                hit("industry", code, "position_industry", "商务助理", raw="商务助理")
                | {"viaConceptCode": "ZW000011"}
                for code in reversed(terms)
            ],
        )["industryCandidates"]
        self.assertEqual(candidates, [])

    def test_discards_lexical_customer_context_below_threshold(self):
        knowledge = {"industry": {"HY000001": term("HY000001", "新能源")}}
        customer_hit = hit(
            "industry", "HY000001", "responsibility", "为新能源客户交付系统"
        ) | {"relationship": "customer_industry"}
        candidates = classify(knowledge, hits=[customer_hit])["industryCandidates"]
        self.assertEqual(candidates, [])

    def test_keeps_only_five_supported_candidates_in_rank_order(self):
        terms = {f"HY{i:06}": term(f"HY{i:06}", f"行业{i}") for i in range(11)}
        candidates = classify(
            {"industry": terms},
            hits=[
                hit("industry", code, "responsibility", f"实际职责涉及行业{i}")
                for i, code in enumerate(reversed(terms))
            ],
        )["industryCandidates"]
        self.assertEqual([item["conceptCode"] for item in candidates], list(terms)[:5])
        self.assertTrue(all(item["confidence"] == 0.68 for item in candidates))

    def test_legacy_snapshot_omits_low_scores_but_includes_threshold(self):
        experience = OccupationalExperience.model_validate(
            {
                "kind": "work",
                "source": {
                    "resumeId": "2",
                    "revision": 1,
                    "sourceType": "resume_work_experience",
                    "recordId": "3",
                },
                "historical": False,
                "industries": [],
                "skills": [],
                "industryCandidates": [
                    {
                        "conceptCode": f"HY{i:06}",
                        "name": f"行业{i}",
                        "weight": weight,
                        "evidence": [{"basis": "achievement", "snippet": "任职成果"}],
                    }
                    for i, weight in enumerate([0.92, 0.40, 0.39])
                ],
            }
        )
        self.assertEqual(
            [item.confidence for item in experience.industry_candidates], [0.92, 0.40]
        )

    def test_shared_industry_preserves_both_position_links(self):
        knowledge = {"industry": {"HY000001": term("HY000001", "医疗服务")}}
        links = [
            hit("industry", "HY000001", "position_industry", "口腔科医生（助理）")
            | {"viaConceptCode": code}
            for code in ("ZW000002", "ZW000001")
        ]
        candidate = classify(knowledge, hits=links)["industryCandidates"][0]
        self.assertEqual(candidate["confidence"], 0.54)
        self.assertEqual(
            [item["viaConceptCode"] for item in candidate["evidence"]],
            ["ZW000001", "ZW000002"],
        )

    def test_ignores_unknown_inactive_redirects_ownership_labels_and_other_experiences(
        self,
    ):
        knowledge = {
            "industry": {
                "HY000001": term("HY000001", "国有企业"),
                "HY000002": term("HY000002", "新能源"),
            },
            "position": {
                "ZW000001": term("ZW000001", "旧职位", redirect="ZW000002"),
                "ZW000003": term("ZW000003", "循环别名甲", redirect="ZW000004"),
                "ZW000004": term("ZW000004", "循环别名乙", redirect="ZW000003"),
            },
            "experience_classification": {
                "2/resume_project_experience/3": [
                    hit("industry", "HY000002", "project_title", "新能源项目")
                ],
                REF: [hit("position", "ZW000003", "title", "循环别名甲")],
            },
        }
        experience = {
            "positionCode": "ZW000001",
            "industries": [
                claim(
                    "HY000001", "国有企业", "work_industry", "resume_field", "国有企业"
                ),
                claim(
                    "HY000003",
                    "目录缺失行业",
                    "work_industry",
                    "resume_field",
                    "目录缺失行业",
                ),
            ],
        }
        self.assertEqual(
            experience_classification(
                experience, {"position_title": "旧职位"}, knowledge, experience_ref=REF
            ),
            {"industryCandidates": [], "positionCandidates": []},
        )

    def test_completed_archive_backfills_only_the_lane_without_semantic_candidates(
        self,
    ):
        archived = {
            "catalog": "industry",
            "conceptCode": "HY000001",
            "name": "设备制造",
            "relation": "direct_business",
            "relevance": 0.88,
            "confidence": 0.86,
            "evidence": [{"field": "work_content", "snippet": "负责设备制造。"}],
        }
        knowledge = {
            "archived_semantics": {REF: [archived]},
            "industry": {"HY000002": term("HY000002", "新能源")},
            "position": {
                "ZW000001": term("ZW000001", "设备工程师"),
                "ZW000002": term("ZW000002", "项目经理"),
            },
        }
        result = classify(
            knowledge,
            {"positionCode": "ZW000001"},
            {"position_title": "设备工程师"},
            hits=[
                hit("industry", "HY000002", "responsibility", "承担新能源项目"),
                hit("position", "ZW000002", "role", "担任项目经理"),
            ],
        )
        (industry,) = result["industryCandidates"]
        (position,) = result["positionCandidates"]
        self.assertEqual(
            (industry["conceptCode"], industry["confidence"]), ("HY000001", 0.86)
        )
        self.assertEqual(
            (position["conceptCode"], position["confidence"]), ("ZW000001", 0.96)
        )
        for candidate in (industry, position):
            self.assertFalse({"relevance", "weight"} & candidate.keys())

    def test_completed_archive_does_not_backfill_from_indirect_industry_links(self):
        result = classify(
            {
                "archived_semantics": {REF: []},
                "industry": {"HY000001": term("HY000001", "医疗")},
            },
            hits=[
                hit("industry", "HY000001", "position_industry", "系统工程师"),
                hit("industry", "HY000001", "skill_industry", "用 SQL 整理数据"),
                hit("industry", "HY000001", "responsibility", "面向医疗客户")
                | {"relationship": "customer_industry"},
            ],
        )
        self.assertEqual(result["industryCandidates"], [])
        self.assertEqual(result["positionCandidates"], [])

    def test_model_can_fill_a_completed_archive_gap_without_legacy_score(self):
        result = classify(
            {
                "archived_semantics": {REF: []},
                "talent_semantics": {
                    REF: [
                        {
                            "catalog": "position",
                            "conceptCode": code,
                            "name": name,
                            "relation": "owned_role",
                            "confidence": confidence,
                            "evidence": [{"field": "work_content", "snippet": name}],
                        }
                        for code, name, confidence in (
                            ("ZW000003", "采购专员", 0.84),
                            ("ZW000002", "设备工程师", 0.95),
                            ("ZW000001", "维修员", 0.95),
                        )
                    ]
                },
            },
        )
        self.assertEqual(
            [item["conceptCode"] for item in result["positionCandidates"]],
            ["ZW000001", "ZW000002", "ZW000003"],
        )
