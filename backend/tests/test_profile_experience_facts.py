import unittest
from datetime import datetime

from app.schemas.talent_occupational_facts import OccupationalFacts
from app.services.talent.profile_assistance import _display_value, _safe_text
from app.services.talent.profile_dimensions import generate_dimensions
from app.services.talent.profile_experience_facts import experience_facts
from app.services.talent.profile_occupational_facts import occupational_facts
from app.services.talent.profile_semantics import (
    prepare_experience_semantics,
    with_talent_semantics,
)

WORK = "resume_work_experience"
PROJECT = "resume_project_experience"
ASSESSED_AT = datetime(2025, 6, 10, 12)


def work(key, **values):
    return {
        "id": key,
        "resume_id": 11,
        "company_name": "示例企业",
        "position_title": "设备工程师",
        "start_date": "2024-01-01",
        "end_date": "2024-12-31",
        "start_precision": 3,
        "end_precision": 3,
        "employment_type": 1,
    } | values


def assess(work_rows, projects=(), knowledge=None):
    frozen = {
        "primary_resume_id": 11,
        "sources": [{"resume_id": 11, "revision": 7}, {"resume_id": 12, "revision": 2}],
        "facts": {WORK: work_rows, PROJECT: projects},
        "knowledge": knowledge or {},
    }
    dimensions = generate_dimensions(frozen, ASSESSED_AT)
    return experience_facts(frozen, dimensions, ASSESSED_AT)


def display_tags(dimensions):
    return {
        projection["values"].get("concept_code")
        for items in dimensions.values()
        for item in items
        for projection in item["projections"]
        if projection["kind"] == "tag"
    }


class ExperienceFactsTests(unittest.TestCase):
    def test_talent_semantics_is_published_without_promoting_team_skills(self):
        quote = "团队使用 Python。本人使用 SQL 核对迁移数据。"
        ref = f"11/{WORK}/1"
        frozen = {
            "primary_resume_id": 11,
            "sources": [{"resume_id": 11, "revision": 7}],
            "facts": {WORK: [work(1, work_content=quote)]},
            "knowledge": {},
        }
        accepted = [
            {
                "catalog": "skill",
                "relation": relation,
                "conceptCode": code,
                "name": label,
                "relevance": 0.93,
                "confidence": 0.91,
                "qualifier": "TOOL",
                "evidence": [{"field": "work_content", "snippet": quote}],
            }
            for relation, code, label in (
                ("team_environment", "tool-python", "Python"),
                ("practiced_skill", "tool-sql", "SQL"),
            )
        ]
        inputs = with_talent_semantics(
            frozen,
            {"experiences": {ref: {"status": "completed", "accepted": accepted}}},
        )
        self.assertEqual(frozen["knowledge"], {})
        dimensions = generate_dimensions(inputs, ASSESSED_AT)
        result = occupational_facts(inputs, dimensions, ASSESSED_AT).experiences[0]
        self.assertEqual({item.name for item in result.skills}, {"SQL"})
        self.assertEqual(
            {item.relationship for item in result.skill_candidates},
            {"team_environment", "practiced_skill"},
        )
        self.assertEqual(
            result.skill_candidates[0].evidence[0].basis, "talent_semantic"
        )
        self.assertNotIn("tool-python", display_tags(dimensions))

    def test_partial_archive_keeps_valid_candidate_and_unchanged_rule_facts(self):
        quote = "为医院上线系统，使用 Python 建模。"
        ref = f"11/{WORK}/1"
        result = assess(
            [work(1, work_content=quote, position_concept_code="ZW000001")],
            knowledge={
                "archived_semantics": {
                    ref: [
                        {
                            "catalog": "industry",
                            "name": "医疗",
                            "conceptCode": "HY000001",
                            "relation": "customer_industry",
                            "relevance": 0.9,
                            "confidence": 0.92,
                            "evidence": [{"field": "work_content", "snippet": quote}],
                        }
                    ]
                },
                "partial_archive_semantics": [ref],
                "position": {
                    "ZW000001": {"reference": "ZW000001", "label": "设备工程师"}
                },
            },
        )
        episode = result["experiences"][0]
        self.assertEqual(episode["industryCandidates"][0]["confidence"], 0.92)
        self.assertEqual(episode["positionCandidates"][0]["conceptCode"], "ZW000001")
        self.assertEqual(episode["skills"][0]["name"], "Python")

    def test_archived_candidates_are_reused_as_scored_and_publish_typed_recall_facts(
        self,
    ):
        quote = "负责为医院上线运营系统，用 SQL 核对客户数据。"
        entry = work(
            1, position_title="项目专员", work_content=quote, tech_stack="Python"
        )

        def candidate(catalog, code, name, relation, relevance, *, qualifier=None):
            return {
                "catalog": catalog,
                "name": name,
                "conceptCode": code,
                "relation": relation,
                "relevance": relevance,
                "confidence": 0.92,
                "qualifier": qualifier,
                "evidence": [{"field": "work_content", "snippet": quote}],
            }

        frozen = {
            "primary_resume_id": 11,
            "sources": [{"resume_id": 11, "revision": 7}],
            "facts": {WORK: [entry]},
            "knowledge": {
                "archived_semantics": {
                    f"11/{WORK}/1": [
                        candidate(
                            "industry", "HY000001", "医疗", "customer_industry", 0.9
                        ),
                        candidate(
                            "industry", "HY000002", "软件", "direct_business", 0.8
                        ),
                        candidate(
                            "position", "ZW000001", "实施顾问", "owned_role", 0.75
                        ),
                        candidate(
                            "function", "00000001", "培训", "assisted_role", 0.76
                        ),
                        candidate(
                            "skill",
                            "tool-sql",
                            "SQL",
                            "practiced_skill",
                            0.93,
                            qualifier="TOOL",
                        ),
                        candidate(
                            "skill",
                            "tool-python",
                            "Python",
                            "team_environment",
                            0.82,
                            qualifier="TOOL",
                        ),
                    ]
                }
            },
        }
        dimensions = generate_dimensions(frozen, ASSESSED_AT)
        occupation = occupational_facts(frozen, dimensions, ASSESSED_AT)
        episode = occupation.experiences[0]
        self.assertEqual(episode.position, "项目专员")
        self.assertEqual(
            [(item.name, item.confidence) for item in episode.industry_candidates],
            [("医疗", 0.92), ("软件", 0.92)],
        )
        self.assertEqual(episode.position_candidates[0].name, "实施顾问")
        self.assertEqual(episode.function_candidates[0].relationship, "assisted_role")
        self.assertEqual(
            episode.skill_candidates[0].evidence[0].source_field, "work_content"
        )
        self.assertEqual({claim.name for claim in episode.industries}, {"医疗", "软件"})
        self.assertEqual(occupation.industry_durations, [])
        recall_codes = display_tags(dimensions)
        self.assertTrue(
            {"HY000001", "HY000002", "ZW000001", "00000001", "tool-sql"} <= recall_codes
        )
        self.assertNotIn("tool-python", recall_codes)
        self.assertEqual(
            prepare_experience_semantics(
                frozen, occupation, safe_text=_safe_text, display_value=_display_value
            ),
            {},
        )

    def test_completed_empty_archive_backfills_classification_from_same_experience(
        self,
    ):
        entry = work(
            1,
            industry_name="轨道交通",
            position_concept_code="ZW000001",
            work_content="本人负责新能源行业，使用 Python 建模",
        )
        result = assess(
            [entry],
            knowledge={
                "archived_semantics": {f"11/{WORK}/1": []},
                "experience_classification": {
                    f"11/{WORK}/1": [
                        {
                            "catalog": "industry",
                            "conceptCode": "HY000001",
                            "basis": "responsibility",
                            "snippet": "本人负责新能源行业",
                        }
                    ]
                },
                "industry": {"HY000001": {"label": "新能源", "reference": "HY000001"}},
                "position": {
                    "ZW000001": {"label": "设备工程师", "reference": "ZW000001"}
                },
            },
        )
        episode = result["experiences"][0]
        self.assertEqual(episode["company"], "示例企业")
        self.assertEqual(episode["position"], "设备工程师")
        self.assertEqual(
            [claim["name"] for claim in episode["industries"]], ["轨道交通"]
        )
        (industry,) = episode["industryCandidates"]
        (position,) = episode["positionCandidates"]
        self.assertEqual((industry["name"], industry["confidence"]), ("新能源", 0.68))
        self.assertEqual(
            (position["name"], position["confidence"]), ("设备工程师", 0.96)
        )
        self.assertEqual(episode["skills"], [])

    def test_completed_archive_can_backfill_industry_from_known_employer(self):
        ref = f"11/{WORK}/1"
        result = assess(
            [work(1, company_id=33)],
            knowledge={
                "archived_semantics": {
                    ref: [
                        {
                            "catalog": "position",
                            "name": "设备工程师",
                            "conceptCode": "ZW000001",
                            "relation": "stated_role",
                            "confidence": 0.94,
                            "evidence": [
                                {"field": "position_title", "snippet": "设备工程师"}
                            ],
                        }
                    ]
                },
                "industry": {"HY000001": {"label": "新能源", "reference": "HY000001"}},
                "company": {
                    "33": {"id": 33, "label": "示例企业", "industry_json": ["HY000001"]}
                },
            },
        )
        episode = result["experiences"][0]
        (industry,) = episode["industryCandidates"]
        self.assertEqual((industry["name"], industry["confidence"]), ("新能源", 0.73))
        self.assertEqual(industry["evidence"][0]["relationship"], "employer_industry")
        self.assertEqual(industry["evidence"][0]["origin"], "company_directory")

    def test_completed_project_archive_uses_mapped_context_from_that_project(self):
        quote = "项目领域：车载仪表外壳"
        result = assess(
            [],
            projects=[
                {
                    "id": 7,
                    "resume_id": 11,
                    "project_name": "仪表改版",
                    "project_content": quote,
                    "context_industry_codes": {"车载仪表外壳": "HY000001"},
                }
            ],
            knowledge={
                "archived_semantics": {f"11/{PROJECT}/7": []},
                "industry": {
                    "HY000001": {"label": "汽车零部件", "reference": "HY000001"}
                },
            },
        )
        episode = result["experiences"][0]
        (industry,) = episode["industryCandidates"]
        self.assertEqual(industry["name"], "汽车零部件")
        self.assertEqual(industry["evidence"][0]["relationship"], "project_context")
        self.assertEqual(industry["evidence"][0]["snippet"], quote)
        self.assertEqual(episode["positionCandidates"], [])

    def test_completed_project_archive_keeps_a_mapped_product_context_as_fallback(self):
        ref = f"11/{PROJECT}/7"
        quote = "作为经典玩法的网络游戏"
        projects = [{"id": 7, "resume_id": 11, "project_content": quote}]
        knowledge = {
            "industry": {"HY000001": {"label": "网络游戏", "reference": "HY000001"}},
            "project_industry_terms": {"网络游戏": "HY000001"},
        }
        ordinary = assess([], projects, knowledge)["experiences"][0]
        archived = assess([], projects, knowledge | {"archived_semantics": {ref: []}})
        episode = archived["experiences"][0]
        (industry,) = episode["industryCandidates"]
        self.assertEqual(industry, ordinary["industryCandidates"][0])
        self.assertEqual((industry["name"], industry["confidence"]), ("网络游戏", 0.76))
        self.assertEqual(industry["evidence"][0]["snippet"], quote)
        self.assertEqual(episode["industries"], [])
        self.assertEqual(archived["industryDurations"], [])

    def test_employer_nature_is_preserved_without_creating_industry_tenure(self):
        entry = work(
            1, industry_name="国有企业", responsibilities="本人负责新能源行业的设备调试"
        )
        frozen = {
            "primary_resume_id": 11,
            "sources": [{"resume_id": 11, "revision": 7}],
            "facts": {WORK: [entry]},
            "knowledge": {},
        }
        dimensions = generate_dimensions(frozen, ASSESSED_AT)
        self.assertNotIn(
            "国有企业", [row["label"] for row in dimensions["industry_company"]]
        )
        self.assertIsNone(dimensions["experience"][0]["facts"]["industry_name"])
        facts = experience_facts(frozen, dimensions, ASSESSED_AT)
        self.assertEqual(facts["experiences"][0]["employerNature"], "国有企业")
        self.assertEqual(
            facts["experiences"][0]["industries"][0]["relationship"], "direct_business"
        )
        self.assertEqual(facts["industryDurations"], [])

    def test_preserves_relations_normalization_business_scope_and_source_revision(self):
        job = work(
            101,
            company_id=33,
            industry_name="设备制造",
            industry_concept_code="industry1",
            position_concept_code="position1",
            function_name="设备运维",
            function_concept_code="function1",
            responsibilities="本人负责新能源行业的现场设备调试；面向医疗行业客户；未曾负责矿业行业的开发",
            work_achievements="调试完成 20 台设备，联系电话 13812345678",
            department_name="工程中心",
            team_size=5,
        )
        project = {
            "id": 201,
            "resume_id": 11,
            "work_experience_id": 101,
            "project_name": "运营系统改造",
            "project_content": "项目领域：光伏；面向物流行业客户",
            "tech_stack": "Python、SQL",
        }
        result = assess(
            [job],
            [project],
            {
                "industry": {
                    "industry1": {"label": "专用设备制造", "reference": "industry1"},
                    "industry2": {"label": "工业制造", "reference": "industry2"},
                    "industry3": {"label": "新能源", "reference": "industry3"},
                },
                "career_industry_terms": {"新能源": "industry3"},
                "company": {
                    "33": {
                        "id": 33,
                        "label": "示例企业",
                        "industry_json": ["industry2"],
                    }
                },
                "position": {
                    "position1": {"label": "设备工程", "reference": "position1"}
                },
                "function": {
                    "function1": {"label": "设备管理", "reference": "function1"}
                },
            },
        )
        appointment, assignment = result["experiences"]
        self.assertEqual(appointment["companyId"], "33")
        self.assertEqual(appointment["position"], "设备工程")
        self.assertEqual(appointment["functionName"], "设备管理")
        self.assertEqual(appointment["source"]["revision"], 7)
        self.assertEqual(appointment["department"], "工程中心")
        self.assertEqual(appointment["teamSize"], 5)
        self.assertIn("20 台", appointment["achievements"])
        self.assertNotIn("13812345678", appointment["achievements"])
        self.assertEqual(assignment["parentWork"], appointment["source"])
        self.assertEqual(
            {item["name"] for item in assignment["skills"]}, {"Python", "SQL"}
        )
        self.assertEqual(
            {
                (claim["relationship"], claim["name"])
                for claim in appointment["industries"]
            },
            {
                ("work_industry", "专用设备制造"),
                ("employer_industry", "工业制造"),
                ("direct_business", "新能源"),
                ("customer_industry", "医疗"),
            },
        )
        self.assertEqual(
            {
                (claim["relationship"], claim["name"])
                for claim in assignment["industries"]
            },
            {("project_context", "光伏"), ("customer_industry", "物流")},
        )
        self.assertEqual(
            {
                (group["relationship"], group["minMonths"])
                for group in result["industryDurations"]
            },
            {("work_industry", 12), ("employer_industry", 12)},
        )

    def test_unions_matching_intervals_without_mixing_employment_types(self):
        first = work(1, industry_name="新能源", end_date="2024-07-31")
        second = work(
            2, industry_name="新能源", start_date="2024-06-01", end_date="2025-03-31"
        )
        internship = work(3, industry_name="新能源", employment_type=3)
        partial = work(4, industry_name="新能源", start_date=None)
        result = assess([first, second, internship, partial])
        groups = {
            group["employmentType"]: group for group in result["industryDurations"]
        }
        self.assertEqual(groups[1]["minMonths"], 15)
        self.assertTrue(groups[1]["partial"])
        self.assertEqual(
            [ref["recordId"] for ref in groups[1]["sources"]], ["1", "2", "4"]
        )
        self.assertEqual(groups[3]["minMonths"], 12)
        self.assertFalse(groups[3]["partial"])

    def test_coarse_and_ongoing_periods_only_use_proven_bounds(self):
        months = work(
            1,
            industry_name="新能源",
            start_precision=2,
            end_precision=2,
            end_date="2025-02-01",
        )
        current = work(
            2,
            industry_name="软件",
            start_date="2025-01-10",
            end_date=None,
            end_precision=None,
            is_ongoing=1,
        )
        historical = current | {
            "id": 3,
            "resume_id": 12,
            "industry_name": "医疗",
            "supplement_id": 15,
        }
        unadopted = work(4, resume_id=12, industry_name="教育")
        result = assess([months, current, historical, unadopted])
        groups = {group["name"]: group for group in result["industryDurations"]}
        self.assertEqual(groups["新能源"]["minMonths"], 12)
        self.assertTrue(groups["新能源"]["partial"])
        self.assertEqual(groups["软件"]["minMonths"], 5)
        self.assertFalse(groups["软件"]["partial"])
        self.assertIsNone(groups["医疗"]["minMonths"])
        self.assertTrue(groups["医疗"]["partial"])
        self.assertNotIn("教育", groups)
        self.assertEqual(result["experiences"][0]["startDate"], "2024-01")
        self.assertEqual(result["experiences"][2]["source"]["supplementId"], "15")
        facts = OccupationalFacts.model_validate(
            result | {"credentials": [], "jobIntentOptions": []}
        )
        published = facts.model_dump(mode="json", by_alias=True, exclude_none=True)
        self.assertEqual(OccupationalFacts.model_validate(published), facts)

    def test_contradictory_dates_do_not_add_months(self):
        original = work(1, industry_name="新能源")
        different = work(
            2,
            resume_id=12,
            industry_name="新能源",
            start_date="2024-03-01",
            supplement_id=3,
        )
        result = assess([original, different])
        group = result["industryDurations"][0]
        self.assertTrue(group["partial"])
        self.assertIsNone(group["minMonths"])

    def test_legacy_ongoing_flag_with_an_end_date_remains_unresolved(self):
        inconsistent = work(1, industry_name="新能源", is_ongoing=1, end_precision=None)
        result = assess([inconsistent])
        group = result["industryDurations"][0]
        self.assertTrue(group["partial"])
        self.assertIsNone(group["minMonths"])

    def test_dated_client_and_project_contexts_carry_no_work_industry_duration(self):
        job = work(1, work_content="面向新能源行业客户")
        project = {
            "id": 2,
            "resume_id": 11,
            "industry_name": "新能源",
            "start_date": "2024-01-01",
            "end_date": "2024-12-31",
            "start_precision": 3,
            "end_precision": 3,
        }
        result = assess([job], [project])
        self.assertEqual(result["industryDurations"], [])
        self.assertEqual(
            result["experiences"][0]["industries"][0]["relationship"],
            "customer_industry",
        )
        self.assertEqual(
            result["experiences"][1]["industries"][0]["relationship"], "project_context"
        )


if __name__ == "__main__":
    unittest.main()
