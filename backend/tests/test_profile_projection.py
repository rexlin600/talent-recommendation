import unittest

from app.services.talent.profile_projection import collect_projections


class ProjectionTests(unittest.TestCase):
    def test_primary_skill_wins_without_discarding_adopted_source(self):
        def item(historical, source):
            return {
                "projections": [
                    {
                        "kind": "capability",
                        "values": {
                            "capability_type": 1,
                            "capability_name": "SQL",
                            "concept_code": "SK-1",
                            "is_historical": historical,
                            "proficiency_code": 0 if historical else 3,
                        },
                    }
                ],
                "evidence": [source],
            }

        for group in (
            [item(1, "past"), item(0, "current")],
            [item(0, "current"), item(1, "past")],
        ):
            with self.subTest(group=group):
                rows = collect_projections(
                    {"skill_method": group}, {"strengths": [], "risks": []}
                )
                self.assertEqual(len(rows), 1)
                self.assertEqual(rows[0]["values"]["proficiency_code"], 3)
                self.assertCountEqual(rows[0]["evidence"], ["past", "current"])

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
        rows = collect_projections(
            {"credential_language": items}, {"strengths": [], "risks": []}
        )
        self.assertEqual(len(rows), 2)
