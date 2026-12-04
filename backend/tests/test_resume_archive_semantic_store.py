from unittest import TestCase

from app.services.resume.archive_semantics import episode_source_hash
from app.services.resume.archive_semantics_store import bind_semantic_experiences

WORK = "resume_work_experience"


def inferred(row):
    return {
        "episodes": {
            "work.0": {
                "sourceHash": episode_source_hash("work", row),
                "status": "completed",
                "accepted": [
                    {
                        "catalog": "position",
                        "conceptCode": code,
                        "name": name,
                        "relation": "owned_role",
                        "relevance": relevance,
                        "confidence": 0.9,
                        "evidence": [
                            {"field": "responsibilities", "snippet": "上线及培训"}
                        ],
                    }
                    for code, name, relevance in (
                        ("ZW000001", "实施交付", 0.91),
                        ("ZW000002", "培训", 0.89),
                    )
                ],
                "unresolved": [],
            }
        },
        "model": "test",
        "prompt_versions": {},
        "catalog_digest": "test",
        "thresholds": {"relevance": 0.65, "confidence": 0.75},
    }


class ArchiveSemanticStoreTests(TestCase):
    def test_keeps_scored_candidates_on_committed_unchanged_rows(self):
        row = {"id": 321, "responsibilities": "上线及培训"}
        store = bind_semantic_experiences({WORK: [row]}, None, inferred(row))
        (experience,) = store["experiences"]
        self.assertEqual(experience["sourceRowId"], "321")
        self.assertEqual(
            [candidate["conceptCode"] for candidate in experience["candidates"]],
            ["ZW000001", "ZW000002"],
        )
        self.assertEqual(
            experience["thresholds"], {"relevance": 0.65, "confidence": 0.75}
        )
        self.assertEqual(bind_semantic_experiences({WORK: [row]}, store, None), store)

    def test_partial_reparse_preserves_valid_scores_for_an_unchanged_row(self):
        row = {"id": 7, "responsibilities": "上线及培训"}
        saved = bind_semantic_experiences({WORK: [row]}, None, inferred(row))
        retry = inferred(row)
        retry["episodes"]["work.0"].update(status="partial", accepted=[])
        refreshed = bind_semantic_experiences({WORK: [row]}, saved, retry)
        self.assertEqual(refreshed, saved)

    def test_complete_reparse_can_refresh_scores_for_an_unchanged_row(self):
        row = {"id": 7, "responsibilities": "上线及培训"}
        saved = bind_semantic_experiences({WORK: [row]}, None, inferred(row))
        refreshed_result = inferred(row)
        refreshed_result["episodes"]["work.0"]["accepted"][0]["confidence"] = 0.95
        refreshed = bind_semantic_experiences({WORK: [row]}, saved, refreshed_result)
        self.assertEqual(
            refreshed["experiences"][0]["candidates"][0]["confidence"], 0.95
        )

    def test_retired_source_does_not_carry_score_or_quote_to_its_replacement(self):
        previous_row = {"id": 1, "responsibilities": "上线及培训"}
        new_row = {"id": 1, "responsibilities": "预算审批"}
        draft = inferred(previous_row)
        previous = bind_semantic_experiences({WORK: [previous_row]}, None, draft)
        self.assertIsNone(bind_semantic_experiences({WORK: [new_row]}, previous, draft))

    def test_experience_shift_requires_unique_content_before_rebinding(self):
        source = {"id": 321, "responsibilities": "上线及培训"}
        other = {"id": 100, "responsibilities": "预算审批"}
        same_content = {**source, "id": 322}
        store = bind_semantic_experiences(
            {WORK: [other, same_content]}, None, inferred(source)
        )
        self.assertEqual(store["experiences"][0]["sourceRowId"], "322")
        self.assertIsNone(
            bind_semantic_experiences(
                {WORK: [other, same_content, source]}, None, inferred(source)
            )
        )
