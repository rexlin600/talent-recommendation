import unittest

from app.services.talent.profile_coverage import (
    basic_field_count,
    coverage_scores,
    intent_count,
)


class ProfileCoverageTests(unittest.TestCase):
    def test_basic_has_ten_fields_and_unknown_values_do_not_count(self):
        complete = {
            "name": "候选人",
            "gender_code": 1,
            "birth_year": 2000,
            "birth_month": 1,
            "highest_degree_name": None,
            "highest_education_level": 3,
            "graduated_school_name": "某大学",
            "current_location": "上海",
        }
        self.assertEqual(basic_field_count(complete, 3), 10)
        partial = complete | {
            "name": "  ",
            "gender_code": 3,
            "birth_month": None,
            "highest_education_level": 0,
            "current_location": None,
        }
        count = basic_field_count(partial, 1)
        self.assertEqual(count, 3)
        scores = coverage_scores({"coverage_input_counts": {"basic": count}}, {})
        self.assertEqual(
            scores[0],
            {
                "key": "basic",
                "label": "基本信息",
                "count": 3,
                "total": 10,
                "score": 0.3,
            },
        )

    def test_nonempty_distinct_intents_include_secondary_records(self):
        self.assertEqual(
            intent_count(
                [
                    {"title": "工程师", "city": "上海", "days": None},
                    {"title": "工程师  ", "city": "上海", "days": None},
                    {"title": "工程师", "city": "北京", "days": None},
                    {"title": None, "city": None, "days": 0},
                    {"title": " ", "city": None, "days": None},
                ]
            ),
            3,
        )

    def test_scores_at_each_bucket_boundary(self):
        expected = {
            "skill_method": {
                0: 0.0,
                1: 0.3,
                3: 0.3,
                4: 0.6,
                5: 0.6,
                6: 0.8,
                10: 0.8,
                11: 1.0,
            },
            "credential_language": {
                0: 0.0,
                1: 0.2,
                3: 0.2,
                4: 0.5,
                5: 0.5,
                6: 0.7,
                10: 0.7,
                11: 1.0,
            },
            "intent": {0: 0.0, 1: 0.5, 2: 0.7, 3: 0.7, 4: 1.0},
            "industry_company": {0: 0.0, 1: 0.6, 2: 0.8, 3: 0.8, 4: 1.0},
            "position_function": {0: 0.0, 1: 0.6, 2: 0.8, 3: 0.8, 4: 1.0},
            "experience": {0: 0.0, 1: 0.3, 2: 0.5, 3: 0.6, 4: 0.7, 5: 0.8, 6: 1.0},
        }
        for key, buckets in expected.items():
            for count, score in buckets.items():
                with self.subTest(axis=key, count=count):
                    items = [
                        {
                            "label": f"条目{i}",
                            "evidence": [
                                {
                                    "source_type": "resume_work_experience",
                                    "source_resume_id": 1,
                                    "source_record_id": i,
                                }
                            ],
                        }
                        for i in range(count)
                    ]
                    scores = coverage_scores({}, {key: items})
                    result = next(axis for axis in scores if axis["key"] == key)
                    self.assertEqual((result["count"], result["score"]), (count, score))

    def test_multiple_mentions_of_one_skill_do_not_raise_coverage(self):
        skills = [
            {"label": "Python", "kind": "skill", "concept_code": "python"},
            {"label": "Python", "kind": "skill_use", "concept_code": "python"},
            {"label": " ＰＹＴＨＯＮ ", "kind": "skill_use"},
        ]
        axes = coverage_scores({}, {"skill_method": skills})
        self.assertEqual((axes[-1]["count"], axes[-1]["score"]), (1, 0.3))
