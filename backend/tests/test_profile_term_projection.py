import unittest
from datetime import datetime
from unittest.mock import patch

from app.services.talent.profile_dimensions import generate_dimensions
from app.services.talent.profile_display import _tag_groups, occupation_preview
from app.services.talent.profile_facts import _experience_signals
from app.services.talent.profile_findings import summarize
from app.services.talent.profile_occupational_facts import occupational_facts
from app.services.talent.profile_terms import resolve_fact_fields


def row(id, **values):
    return {"id": id, "resume_id": 1, **values}


def term(ref, label, **values):
    return {"id": 1, "reference": ref, "label": label, **values}


class ProfileTermProjectionTests(unittest.TestCase):
    def test_grounded_tags_measures_and_statements_after_batch_lookup(self):
        frozen = {
            "talent_id": 8,
            "primary_resume_id": 1,
            "sources": [{"resume_id": 1, "revision": 2}],
            "facts": {
                "resume_basic": [row(1, ethnicity_raw="汉", ethnicity_code="HA")],
                "resume_education": [
                    row(
                        2,
                        school_name="甲大学",
                        school_id=1,
                        major_name="计算机专业",
                        major_concept_code="M",
                        education_level=3,
                    )
                ],
                "resume_work_experience": [
                    row(
                        3,
                        company_name="甲公司",
                        company_id=1,
                        industry_name="新能源汽车",
                        position_title="新能源汽车销售",
                        start_date="2022-01-01",
                        start_precision=2,
                        end_date="2023-12-01",
                        end_precision=2,
                        responsibilities="管理5人团队。使用Office制作月报。",
                    )
                ],
                "resume_self_evaluation": [
                    row(
                        4,
                        specialties="熟练掌握Java、Python等开发语言。",
                        strengths="有汽车行业直播经验。形象气质佳。希望使用Ruby。",
                    )
                ],
                "resume_language": [row(5, language_name="普通话")],
                "resume_certificate": [
                    row(
                        6,
                        certificate_name="CET-4",
                        certificate_id=1,
                        issued_on="2023-06-18",
                    )
                ],
            },
            "knowledge": {
                "ethnicity": {"HA": term("HA", "汉族")},
                "school": {
                    "1": term(
                        "1",
                        "甲大学",
                        is_985=1,
                        is_211=1,
                        listings={
                            "QS_WUR": {
                                "rank_no": 42,
                                "edition_year": 2026,
                                "is_tied": 0,
                                "source_url": "https://topuniversities.com/world-university-rankings",
                            }
                        },
                    )
                },
                "major": {"M": term("M", "计算机科学与技术")},
                "company": {
                    "1": term(
                        "1",
                        "甲公司",
                        listings={
                            "FORTUNE_CN_500": {
                                "rank_no": 99,
                                "listing_name": "中国500强",
                                "edition_year": 2026,
                                "source_url": "https://fortune.com/ranking",
                            }
                        },
                    )
                },
                "skill": {
                    "S": term("S", "Java", qualifier="SKILL"),
                    "T": term("T", "Office", qualifier="TOOL"),
                    "E": term("E", "团队管理经验", qualifier="EXPERIENCE"),
                },
                "certificate": {
                    "1": term(
                        "1", "大学英语四级", qualifier="考试机构", certificate_type=1
                    )
                },
            },
        }
        resolved = {
            "Java": "S",
            "Office": "T",
            "管理经验": "E",
        }
        with (
            patch(
                "app.services.talent.profile_terms.resolve_portrait_terms",
                side_effect=lambda c, i, terms, **_: [
                    resolved.get(t.original) for t in terms
                ],
            ),
            patch(
                "app.services.talent.profile_terms._shared_resume_fields",
                return_value={},
            ),
        ):
            resolve_fact_fields(None, frozen)
        candidates = {entry["original"] for entry in frozen["portrait_terms"]}
        self.assertEqual(candidates, {"管理经验", "Java", "Python", "Office"})
        self.assertNotIn("Ruby", candidates)
        assessment = datetime(2026, 12, 3)
        dimensions = generate_dimensions(frozen, assessment, parallel=True)
        self.assertEqual(dimensions, generate_dimensions(frozen, assessment))
        summary = summarize(frozen, dimensions, assessment)
        preview = occupation_preview(dimensions, summary)
        self.assertEqual(preview["industries"], ["新能源汽车"])
        self.assertEqual(preview["positions"], ["新能源汽车销售"])
        self.assertIn("团队管理经验", preview["profile_role_tags"])
        self.assertNotIn("汉族", preview["profile_role_tags"])
        tags = {
            values["tag_name"]: (values, list(refs.values()))
            for values, refs, _ in _tag_groups(dimensions, summary)
        }
        self.assertTrue(
            {
                "团队管理经验",
                "Python",
                "Office",
                "Java",
                "普通话",
                "大学英语四级",
                "985 工程",
                "211 工程",
                "QS50",
                "中国500强",
                "汉族",
                "计算机科学与技术",
            }
            <= tags.keys()
        )
        self.assertEqual(tags["团队管理经验"][0]["concept_code"], "E")
        self.assertEqual(tags["汉族"][0]["concept_code"], "HA")
        self.assertIsNone(tags["Python"][0]["concept_code"])
        self.assertEqual(tags["计算机科学与技术"][1][0]["snippet"], "计算机专业")
        self.assertEqual(tags["985 工程"][1][0]["source_record_id"], 2)
        skills = {item["label"]: item for item in dimensions["skill_method"]}
        self.assertEqual(
            (
                skills["Java"]["concept_code"],
                skills["Python"]["facts"]["proficiency_code"],
            ),
            ("S", 3),
        )
        occupation = occupational_facts(frozen, dimensions, assessment)
        signals = list(
            _experience_signals(
                occupation.model_dump(mode="json", by_alias=True, exclude_none=True)
            )
        )
        office, office_sources = next(
            (signal, refs) for signal, refs in signals if signal["concept_code"] == "T"
        )
        self.assertEqual(
            (office["relation_type"], office_sources[0]["source_record_id"]),
            ("practiced_skill", 3),
        )
        (qualification,) = occupation.credentials
        self.assertEqual(
            (
                qualification.certificate_id,
                qualification.issued_on.isoformat(),
                qualification.source.record_id,
            ),
            ("1", "2023-06-18", "6"),
        )
        self.assertIsNone(qualification.valid_until)
        titles = " ".join(r["title"] for r in summary["strengths"])
        self.assertIn("具备2年新能源汽车销售工作经验", titles)
        self.assertIn("自述：有汽车行业直播经验", titles)
        self.assertNotIn("形象气质佳", titles)
        self.assertNotIn("Ruby", titles)
        self.assertNotIn("汉族", titles)

        job = frozen["facts"]["resume_work_experience"][0]
        job["position_title"] = "软件销售"
        job["responsibilities"] = "面向新能源汽车行业客户销售财务软件"
        summary = summarize(frozen, generate_dimensions(frozen, assessment), assessment)
        (tenure,) = [
            s for s in summary["strengths"] if s["code"] == "ROLE_EXPERIENCE_DURATION"
        ]
        self.assertIn("具备2年软件销售工作经验", tenure["title"])
        self.assertNotIn("新能源汽车", tenure["detail"])

    def test_project_domains_preserve_clear_unmatched_domain_without_queueing_arbitrary_titles(
        self,
    ):
        frozen = {
            "primary_resume_id": 1,
            "talent_id": 8,
            "knowledge": {},
            "facts": {
                "resume_project_experience": [
                    row(
                        9,
                        project_name="春风计划",
                        project_content="业务领域：新能源汽车。使用SQL、Python。",
                    )
                ],
            },
        }
        with patch(
            "app.services.talent.profile_terms.resolve_portrait_terms",
            side_effect=lambda c, i, terms, **_: [None] * len(terms),
        ):
            resolve_fact_fields(None, frozen)
        self.assertEqual(
            {entry["original"] for entry in frozen["portrait_terms"]},
            {"新能源汽车", "SQL", "Python"},
        )
        dims = generate_dimensions(frozen, datetime(2026, 12, 3))
        self.assertEqual([i["label"] for i in dims["industry_company"]], ["新能源汽车"])
