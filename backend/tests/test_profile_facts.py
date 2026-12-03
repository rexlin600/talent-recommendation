import unittest
from datetime import date, datetime

from app.services.talent.profile_facts import collect_facts


def item(kind, label, code, evidence, values=None):
    return {
        "kind": kind,
        "label": label,
        "detail": "",
        "facts": {},
        "evidence": [
            {
                "source_type": "resume_skill",
                "source_resume_id": 1,
                "source_record_id": code or 1,
                "snippet": evidence,
            }
        ],
        "projections": [{"kind": "capability", "values": values or {}}],
    }


class FactsTests(unittest.TestCase):
    def test_primary_skill_wins_without_discarding_adopted_source(self):
        def capability(historical, name):
            return {
                "projections": [
                    {
                        "kind": "capability",
                        "values": {
                            "capability_type": 1,
                            "capability_name": name,
                            "concept_code": "SK-1",
                            "is_historical": historical,
                            "proficiency_code": 0 if historical else 3,
                        },
                    }
                ],
                "evidence": [f"evidence-{name}"],
            }

        for group in (
            [capability(1, "past"), capability(0, "current")],
            [capability(0, "current"), capability(1, "past")],
        ):
            with self.subTest(group=group):
                rows = collect_facts(
                    {"skill_method": group}, {"strengths": [], "risks": []}
                )
                self.assertEqual(len(rows), 1)
                self.assertEqual(rows[0]["values"]["proficiency_code"], 3)
                self.assertCountEqual(
                    rows[0]["evidence"], ["evidence-past", "evidence-current"]
                )

    def test_distinct_expiry_dates_are_independent_qualifications(self):
        items = [
            {
                "projections": [
                    {
                        "kind": "qualification",
                        "values": {
                            "qualification_type": 2,
                            "qualification_name": "合成证书",
                            "valid_until": end,
                        },
                    }
                ],
                "evidence": [{"snippet": end}],
            }
            for end in ("2026-07-01", "2029-07-01")
        ]
        rows = collect_facts(
            {"credential_language": items}, {"strengths": [], "risks": []}
        )
        self.assertEqual(len(rows), 2)

    def test_strengths_risks_and_triggered_rules_become_findings(self):
        summary = {
            "strengths": [
                {"code": "A", "title": "优势甲", "detail": "d", "evidence": ["s1"]}
            ],
            "risks": [
                {"code": "B", "title": "待核实乙", "detail": "d", "evidence": ["r1"]}
            ],
            "risk_assessment": {
                "checks": [
                    {
                        "key": "employment_gap",
                        "status": "triggered",
                        "items": [
                            {
                                "code": "GAP",
                                "title": "空档",
                                "detail": "d",
                                "evidence": ["g1"],
                            }
                        ],
                    },
                    {"key": "date_conflict", "status": "not_triggered", "items": []},
                    {"key": "industry_change", "status": "insufficient", "items": []},
                ]
            },
        }
        rows = collect_facts({}, summary)
        self.assertEqual(
            [(r["values"]["finding_type"], r["values"]["finding_code"]) for r in rows],
            [(1, "A"), (2, "B"), (2, "GAP")],
        )
