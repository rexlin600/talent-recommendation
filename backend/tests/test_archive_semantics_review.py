import unittest
from copy import deepcopy
from types import SimpleNamespace
from unittest.mock import Mock, patch

from app.common.enums.resume_enums import ResumeStatus
from app.models.knowledge import RESUME_MAPPING_SUBJECT
from app.services.knowledge.mapping_review import MappingReviewService
from app.services.resume import archive_semantics_review as reviews


def archived():
    return {
        "version": 1,
        "experiences": [
            {
                "sourceTable": "resume_work_experience",
                "sourceRowId": "14",
                "sourceHash": "original-experience",
                "status": "completed",
                "candidates": [],
                "unresolved": [
                    {
                        "catalog": "industry",
                        "rawTerm": None,
                        "lookupTerm": "医院信息系统",
                        "relation": "customer_industry",
                        "evidence": [
                            {
                                "field": "responsibilities",
                                "snippet": "为医院部署 HIS 系统",
                            }
                        ],
                        "status": "no_match",
                        "qualifiers": [],
                        "relevance": 0.91,
                        "confidence": 0.85,
                    }
                ],
            }
        ],
    }


def scored(**changes):
    return {
        "catalog": "industry",
        "conceptCode": "HY000094",
        "name": "医疗卫生",
        "relevance": 0.91,
        "confidence": 0.85,
        "relation": "customer_industry",
        "evidence": archived()["experiences"][0]["unresolved"][0]["evidence"],
        "status": "scored",
        **changes,
    }


class ArchiveSemanticReviewTests(unittest.TestCase):
    def test_unmatched_path_and_hash_capture_separate_relationships_and_evidence(self):
        semantic = archived()
        experience = semantic["experiences"][0]
        duplicate = experience["unresolved"][0]
        experience["unresolved"].extend(
            [
                deepcopy(duplicate),
                {**duplicate, "relation": "project_context"},
                {**duplicate, "status": "below_threshold"},
            ]
        )
        rows = [field for _, _, field in reviews._occurrence_rows(semantic)]
        self.assertEqual(len(rows), 2)
        self.assertNotEqual(rows[0]["path"], rows[1]["path"])
        self.assertTrue(
            rows[0]["path"].startswith("semantic.resume_work_experience.14.")
        )
        self.assertEqual(
            rows[0]["source_field"], "resume_work_experience.14.responsibilities"
        )
        self.assertEqual(rows[0]["context"], "为医院部署 HIS 系统")
        self.assertEqual(rows[0]["original"], "医院信息系统")

        duplicate["evidence"] = [
            {"field": "responsibilities", "snippet": "协助试用 HIS"}
        ]
        changed = next(reviews._occurrence_rows(semantic))[2]
        self.assertEqual(rows[0]["path"], changed["path"])
        self.assertNotEqual(rows[0]["source_hash"], changed["source_hash"])

    def test_reviewed_occurrence_is_kept_until_evidence_changes(self):
        semantic = archived()
        field = next(reviews._occurrence_rows(semantic))[2]
        prior = {
            **field,
            "id": 50,
            "review_id": 91,
            "parse_task_id": 73,
            "candidate_name": "",
            "status": "deferred",
        }
        connection = Mock()
        connection.execute.return_value.mappings.return_value = [prior]
        added = reviews.sync_archive_semantic_occurrences(
            connection, 301, semantic, parse_task_id=73
        )
        self.assertEqual(added, 0)
        self.assertEqual(connection.execute.call_count, 1)

        semantic["experiences"][0]["sourceHash"] = "revised-experience"
        connection.reset_mock()
        with (
            patch.object(reviews, "sync_operations") as retire,
            patch("app.services.knowledge.locators.sync_operations") as publish,
        ):
            added = reviews.sync_archive_semantic_occurrences(
                connection, 301, semantic, parse_task_id=81
            )
        retire.assert_called_once_with(connection, ids=[50])
        self.assertEqual(publish.call_args.kwargs["subjects"], {("resume", 301)})
        self.assertEqual(added, 1)
        _, retirement, insertion = connection.execute.call_args_list
        self.assertFalse(retirement.args[0].compile().params["is_active"])
        self.assertEqual(insertion.args[1][0]["status"], "pending")
        self.assertEqual(insertion.args[1][0]["parse_task_id"], 81)

    def test_matching_review_reuses_scores_and_changed_evidence_drops_them(self):
        prior = archived()
        field = next(reviews._occurrence_rows(prior))[2]
        candidate = scored()
        candidate.pop("status")
        prior["reviewResults"] = {
            field["path"]: {
                "status": "scored",
                "sourceHash": field["source_hash"],
                "candidate": candidate,
            }
        }
        current = reviews.carry_archive_semantic_reviews(prior, archived())
        self.assertEqual(current["experiences"][0]["candidates"], [candidate])
        self.assertIn(field["path"], current["reviewResults"])

        revised = archived()
        revised["experiences"][0]["sourceHash"] = "new-version"
        reviews.carry_archive_semantic_reviews(prior, revised)
        self.assertEqual(revised["experiences"][0]["candidates"], [])
        self.assertNotIn("reviewResults", revised)

    def test_applying_semantic_review_binds_queue_without_editing_archive_fields(self):
        semantic = archived()
        field = next(reviews._occurrence_rows(semantic))[2]
        item = {**field, "id": 42, "subject_type": RESUME_MAPPING_SUBJECT}
        connection = Mock()
        archive = Mock(actor="reviewer")
        item["subject_id"] = 301
        with patch(
            "app.services.knowledge.mapping_review.apply_archive_semantic_review"
        ) as apply:
            result = MappingReviewService(archive)._apply(
                connection,
                SimpleNamespace(action="bind", reason="核验原文"),
                78,
                {"id": 301, "revision": 7},
                None,
                [item],
                "HY000094",
            )
        apply.assert_called_once_with(
            connection,
            item | {"reference": "HY000094", "review_id": 78, "revision": 7},
            "reviewer",
        )
        archive.write_profile.assert_not_called()
        archive._advance.assert_not_called()
        archive._log.assert_called_once()
        self.assertEqual(result, {"resumeId": "301", "revision": 7})
        values = connection.execute.call_args.args[0].compile().params
        self.assertEqual(
            (values["status"], values["reference"], values["review_id"]),
            ("mapped", "HY000094", 78),
        )

    def _writeback(self, *, current_revision=7, scores=None, catalog=True):
        semantic = archived()
        experience = semantic["experiences"][0]
        if scores is not None:
            experience["unresolved"][0].update(scores)
        field = next(reviews._occurrence_rows(semantic))[2]
        job = {
            **field,
            "id": 42,
            "subject_id": 301,
            "revision": 7,
            "review_id": 78,
            "reference": "HY000094",
            "is_active": True,
            "status": "mapped",
        }
        document = {
            "id": 301,
            "revision": current_revision,
            "confirmed_at": "confirmed",
            "status": ResumeStatus.PARSED,
            "portrait_knowledge_snapshot": {"semantic": semantic},
        }
        conn = Mock()
        entries = (
            {"HY000094": {"concept_code": "HY000094", "concept_name": "医疗卫生"}}
            if catalog
            else {}
        )
        with (
            patch.object(reviews, "ResumeDAO") as dao,
            patch.object(reviews, "one", return_value=job),
            patch.object(reviews, "current_binding", return_value=None),
            patch.object(reviews, "mark_revised_source_pending") as mark,
            patch(
                "app.services.resume.archive_semantics._eligible_entries",
                return_value=entries,
            ),
        ):
            dao.return_value.get.return_value = document
            outcome = reviews.apply_archive_semantic_review(conn, job, "reviewer")
        return semantic, field["path"], outcome, conn, mark

    def test_reviewer_binding_publishes_only_captured_double_score(self):
        semantic, path, outcome, conn, mark = self._writeback()
        self.assertEqual(outcome, "scored")
        result = semantic["reviewResults"][path]
        self.assertEqual(result["status"], "scored")
        self.assertEqual(result["candidate"]["confidence"], 0.85)
        self.assertEqual(result["candidate"]["relevance"], 0.91)
        self.assertEqual(
            semantic["experiences"][0]["candidates"], [result["candidate"]]
        )
        mark.assert_called_once_with(conn, 301, "reviewer")

    def test_legacy_no_scores_and_disabled_catalog_close_without_publishing(self):
        for options, expected in (
            ({"scores": {"confidence": None}}, "not_scored"),
            ({"catalog": False}, "no_match"),
        ):
            with self.subTest(expected=expected):
                semantic, path, outcome, _, mark = self._writeback(**options)
                self.assertEqual(outcome, "closed")
                self.assertEqual(semantic["experiences"][0]["candidates"], [])
                self.assertEqual(semantic["reviewResults"][path]["status"], expected)
                mark.assert_not_called()

    def test_below_threshold_cannot_be_promoted_by_operator_binding(self):
        semantic, path, outcome, _, mark = self._writeback(scores={"confidence": 0.1})
        self.assertEqual(outcome, "closed")
        self.assertEqual(semantic["experiences"][0]["candidates"], [])
        self.assertEqual(semantic["reviewResults"][path]["status"], "below_threshold")
        mark.assert_not_called()

    def test_writeback_is_discarded_if_resume_revision_is_stale(self):
        semantic, _, outcome, conn, mark = self._writeback(current_revision=8)
        self.assertEqual(outcome, "skipped")
        self.assertNotIn("reviewResults", semantic)
        conn.execute.assert_not_called()
        mark.assert_not_called()
