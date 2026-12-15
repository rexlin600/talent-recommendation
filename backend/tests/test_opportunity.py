from datetime import date
from types import SimpleNamespace
from unittest import TestCase

from app.common.facets import facet_for_job_kind
from app.schemas.talent.occupational_facts import OccupationalFacts
from app.services.job.portrait.rules import condition_metadata
from app.services.recommendation.opportunity import assess_opportunities


def _portrait(*choices):
    facts = OccupationalFacts(
        experiences=[],
        credentials=[],
        industry_durations=[],
        job_intent_options=[
            vals
            | {
                "source": {
                    "resumeId": "10",
                    "revision": 2,
                    "sourceType": "resume_intent",
                    "recordId": str(index),
                }
            }
            for index, vals in enumerate(choices, 1)
        ],
    )
    return SimpleNamespace(occupational_facts=facts)


def _condition(identity, kind, label, *, quote=None, **values):
    row = {
        "id": identity,
        "term_id": identity + 100,
        "kind": kind,
        "label": label,
        "facet_code": facet_for_job_kind(kind, label),
        "tier": "tag",
        "basis": "explicit",
        "enabled": True,
        "evidence": [
            {
                "source_table": "job_parse_snapshot",
                "source_id": "60",
                "field": "qualification_text",
                "quote": quote or label,
            }
        ],
        **values,
    }
    return row | condition_metadata(row)


class OpportunityAssessmentTests(TestCase):
    def test_disjoint_intent_options_stay_separate(self):
        portrait = _portrait(
            {"workType": 1, "workArrangement": "远程"},
            {"workType": 2, "workArrangement": "现场"},
        )
        rows = [
            _condition(1, "employment_type", "全职"),
            _condition(2, "work_mode", "现场"),
        ]
        outcome = assess_opportunities(portrait, {}, rows, date(2026, 12, 8))
        self.assertEqual(outcome.status, "different")
        self.assertEqual([rule.state for rule in outcome.results], ["supported", "gap"])
        self.assertEqual(
            {rule.evidence[0].record_id for rule in outcome.results}, {"1"}
        )
        self.assertTrue(
            all(
                rule.use == "opportunity" and not rule.required
                for rule in outcome.results
            )
        )

    def test_shift_travel_and_salary_need_published_supply_and_evidence(self):
        portrait = _portrait(
            {
                "nightShiftAcceptance": False,
                "travelAcceptance": True,
                "maxTravelDaysPerMonth": 7,
                "salary": {"min": 5000, "max": 7000, "currency": "CNY", "period": 1},
            }
        )
        rows = [
            _condition(1, "work_schedule", "夜班"),
            _condition(2, "work_schedule", "需每月出差 10 天"),
            _condition(3, "work_schedule", "需轮班", quote="固定白班"),
            _condition(4, "work_schedule", "可选夜班"),
        ]
        outcome = assess_opportunities(
            portrait,
            {
                "salary_min": 5500,
                "salary_max": 6000,
                "salary_currency": "CNY",
                "salary_period": 1,
            },
            rows,
            date(2026, 12, 8),
        )
        self.assertEqual(
            [(rule.facet_code, rule.state) for rule in outcome.results],
            [("INTENT.SCHEDULE", "gap"), ("INTENT.TRAVEL", "gap")],
        )
        self.assertEqual(outcome.results[1].job_evidence[0].source_id, "60")
