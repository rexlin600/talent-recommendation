from unittest import TestCase

from app.common.facets import FACETS, RISK_FACETS, aggregate_verdict, facet_for_job_kind
from app.services.talent.profile_facet_projection import (
    FACET_COVERAGE,
    FACET_FACT,
    projected_signals,
)
from app.services.talent.profile_intent_facts import intent_facts
from app.services.talent.profile_risk import RISK_CHECKS


class ProfileFacetProjectionTests(TestCase):
    def test_structured_intent_keeps_confirmed_false_and_day_limit(self):
        frozen = {
            "primary_resume_id": 7,
            "sources": [{"resume_id": 7, "revision": 5}],
            "facts": {
                "resume_intent": [
                    {
                        "id": 21,
                        "resume_id": 7,
                        "night_shift_acceptance": False,
                        "travel_acceptance": True,
                        "max_travel_days_per_month": 6,
                    }
                ]
            },
        }
        rows = intent_facts(frozen)
        self.assertIs(rows[0]["nightShiftAcceptance"], False)
        self.assertEqual(rows[0]["maxTravelDaysPerMonth"], 6)
        self.assertIn("不接受夜班", rows[0]["source"]["snippet"])
        signals = projected_signals(
            frozen,
            {},
            {"jobIntentOptions": rows, "experiences": [], "credentials": []},
            {},
        )
        values = {
            row["facet_code"]: (row, refs)
            for row, refs in signals
            if row["signal_type"] == FACET_FACT
        }
        travel, refs = values["INTENT.TRAVEL"]
        self.assertEqual(
            travel["details_json"]["value"],
            {"travelAcceptance": True, "maxTravelDaysPerMonth": 6},
        )
        self.assertEqual(
            {ref["source_field"] for ref in refs},
            {"travel_acceptance", "max_travel_days_per_month"},
        )

    def test_seven_dimensions_and_risk_rules_use_the_published_catalog(self):
        self.assertEqual(
            dict(RISK_CHECKS), {key: label for key, (_, label) in RISK_FACETS.items()}
        )
        self.assertTrue(
            all(FACETS[code].uses == ("review",) for code, _ in RISK_FACETS.values())
        )
        self.assertEqual(
            facet_for_job_kind("risk", "核对履历空档"), "RISK.EMPLOYMENT_GAP"
        )
        self.assertEqual(
            facet_for_job_kind("education_mode", "统招"), "BASIC.EDU_ADMISSION"
        )
        self.assertEqual(
            facet_for_job_kind("company", "世界500强企业工作经验优先"), "COMPANY.ATTR"
        )
        self.assertEqual(
            facet_for_job_kind("company", "高新技术产业投资集团"), "COMPANY.EMPLOYER"
        )
        self.assertEqual(
            facet_for_job_kind("responsibility_scope", "管理至少５名直属成员"),
            "ROLE.MANAGEMENT",
        )
        self.assertEqual(
            aggregate_verdict(["MET", "UNKNOWN"], operator="ALL"), "PARTIAL"
        )
        self.assertEqual(
            aggregate_verdict(["UNMET", "UNKNOWN"], operator="ANY"), "UNKNOWN"
        )

    def test_education_and_intents_keep_independent_source_scopes(self):
        education = {
            "id": 11,
            "resume_id": 7,
            "education_level": 3,
            "is_full_time": 1,
            "major_name": "计算机科学",
            "major_concept_code": "080901",
        }
        frozen = {
            "primary_resume_id": 7,
            "sources": [{"resume_id": 7, "revision": 5}],
            "facts": {"resume_education": [education]},
        }
        occupation = {
            "experiences": [],
            "industryDurations": [],
            "credentials": [],
            "jobIntentOptions": [
                {
                    "role": {"name": "销售"},
                    "location": {"name": "上海", "code": "310100"},
                    "source": {
                        "resumeId": "7",
                        "recordId": "21",
                        "sourceType": "resume_intent",
                        "revision": 5,
                    },
                },
                {
                    "role": {"name": "运营"},
                    "location": {"name": "杭州", "code": "330100"},
                    "source": {
                        "resumeId": "7",
                        "recordId": "22",
                        "sourceType": "resume_intent",
                        "revision": 5,
                    },
                },
            ],
        }
        rows = list(projected_signals(frozen, {}, occupation, {}))
        facets = {
            row["facet_code"]: row
            for row, _ in rows
            if row["signal_type"] == FACET_FACT
        }
        self.assertEqual(facets["BASIC.EDU_LEVEL"]["method"], "DIRECT")
        self.assertEqual(
            facets["BASIC.EDU_LEVEL"]["scope_key"],
            facets["BASIC.EDU_MAJOR"]["scope_key"],
        )
        intent = {
            (row["scope_key"].split("/")[-1], row["facet_code"]): row["details_json"][
                "value"
            ]["name"]
            for row, _ in rows
            if row["signal_type"] == FACET_FACT and row["scope_type"] == "intent"
        }
        self.assertEqual(
            intent,
            {
                ("21", "INTENT.POSITION"): "销售",
                ("21", "INTENT.CITY"): "上海",
                ("22", "INTENT.POSITION"): "运营",
                ("22", "INTENT.CITY"): "杭州",
            },
        )
        coverage = {
            row["facet_code"]: row["value_code"]
            for row, _ in rows
            if row["signal_type"] == FACET_COVERAGE and row["scope_key"] == "talent"
        }
        self.assertEqual(coverage["EXP.PROJECT"], "EMPTY")
        self.assertEqual(coverage["BASIC.EDU_LEVEL"], "PARTIAL")
