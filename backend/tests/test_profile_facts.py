import unittest

from app.services.talent.profile.facts import (
    _Evidence,
    _experience_signals,
    _findings,
    _recall_signals,
)


class FactsTests(unittest.TestCase):
    def test_recall_labels_keep_the_adopted_experience_scope(self):
        work = {
            "source_type": "resume_work_experience",
            "source_resume_id": 1,
            "source_record_id": 3,
            "snippet": "现场实施工程师",
        }
        project = work | {
            "source_type": "resume_project_experience",
            "source_resume_id": 2,
            "source_record_id": 5,
        }
        dimensions = {
            "position_function": [
                {
                    "evidence": [ref],
                    "projections": [
                        {
                            "kind": "tag",
                            "values": {
                                "tag_type": 2,
                                "tag_name": "现场实施工程师",
                                "concept_code": None,
                            },
                        }
                    ],
                }
                for ref in (work, project)
            ]
        }
        rows = list(_recall_signals(dimensions, {}))
        self.assertEqual(
            [(row["scope_key"], evidence) for row, evidence in rows],
            [
                ("1/resume_work_experience/3", [work]),
                ("2/resume_project_experience/5", [project]),
            ],
        )
        for row, _ in rows:
            self.assertEqual(row["signal_type"], "recall_label")
            self.assertEqual(row["relation_type"], "source_label")
            self.assertEqual(row["catalog_type"], "position")
            self.assertIsNone(row["concept_code"])
        self.assertNotEqual(rows[0][0]["signal_key"], rows[1][0]["signal_key"])

    def test_experience_signals_keep_relationship_and_episode(self):
        def episode(record, relation):
            return {
                "source": {
                    "resumeId": "1",
                    "sourceType": "resume_work_experience",
                    "recordId": str(record),
                    "revision": 2,
                },
                "industryCandidates": [
                    {
                        "conceptCode": "HY000123",
                        "name": "医疗",
                        "confidence": 0.8,
                        "evidence": [
                            {
                                "basis": "responsibility",
                                "relationship": relation,
                                "snippet": "医院业务",
                            }
                        ],
                    }
                ],
            }

        rows = list(
            _experience_signals(
                {
                    "experiences": [
                        episode(1, "customer_industry"),
                        episode(2, "employer_industry"),
                    ]
                }
            )
        )
        self.assertEqual(
            [row[0]["relation_type"] for row in rows],
            ["customer_industry", "employer_industry"],
        )
        self.assertNotEqual(rows[0][0]["signal_key"], rows[1][0]["signal_key"])
        self.assertEqual([row[0]["confidence"] for row in rows], [0.8, 0.8])
        self.assertNotIn("relevance", rows[0][0])
        self.assertEqual([row[1][0]["source_record_id"] for row in rows], [1, 2])

    def test_evidence_requires_the_current_revision_and_preserves_multiple_locators(
        self,
    ):
        evidence = _Evidence(
            {
                "sources": [{"resume_id": 1, "revision": 2}],
                "facts": {
                    "resume_skill": [{"resume_id": 1, "id": 3, "skill_name": "Python"}]
                },
            }
        )
        ref = {
            "source_type": "resume_skill",
            "source_resume_id": 1,
            "source_record_id": 3,
            "source_revision": 2,
            "snippet": "Python",
        }
        rows = list(
            evidence.build(
                [ref | {"source_locator": "第1页"}, ref | {"source_locator": "第2页"}]
            )
        )
        self.assertEqual(len(rows), 2)
        self.assertEqual(rows[0]["source_content_hash"], rows[1]["source_content_hash"])
        with self.assertRaises(ValueError):
            evidence.build([ref | {"source_revision": 1}])

    def test_findings_record_item_and_verdict_separately(self):
        item = {"code": "GAP", "title": "空档", "detail": "核对履历", "evidence": []}
        summary = {
            "strengths": [],
            "risks": [],
            "risk_assessment": {
                "checks": [
                    {
                        "key": "employment_gap",
                        "label": "空档",
                        "basis": "日期",
                        "status": "triggered",
                        "items": [item],
                    },
                    {
                        "key": "date_conflict",
                        "label": "冲突",
                        "basis": "日期",
                        "status": "insufficient",
                        "items": [],
                    },
                ]
            },
        }
        rows = [values for values, _ in _findings(summary, None)]
        self.assertEqual(
            [
                (row["finding_type"], row["finding_code"], row["verdict"])
                for row in rows
            ],
            [
                (2, "GAP", "employment_gap"),
                (3, "employment_gap", "triggered"),
                (3, "date_conflict", "insufficient"),
            ],
        )
