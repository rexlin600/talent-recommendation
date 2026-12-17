import unittest
from hashlib import sha256
from types import SimpleNamespace
from unittest.mock import MagicMock, patch

from app.common.util.resume_text_util import resume_lookup_key
from app.services.knowledge.mentions import extract_mentions
from app.services.knowledge.skill_candidates import (
    Observation,
    job_skill_observations,
    publish_skill_candidates,
)


class SharedSkillMentionTests(unittest.TestCase):
    def test_original_spans_and_list_scope(self):
        s = "熟练使用 Excel、Word，精通 Python。熟悉 Excel、PPT（专业级）"
        found = extract_mentions(s)
        self.assertEqual(
            [m.label for m in found], ["Excel", "Word", "Python", "Excel", "PPT"]
        )
        self.assertEqual(
            [m.kind for m in found], ["tool", "tool", "skill", "tool", "tool"]
        )
        self.assertEqual([m.proficiency_code for m in found], [3, 3, 4, 2, 4])
        self.assertEqual(
            [s[m.proficiency_start : m.proficiency_end] for m in found],
            ["熟练", "熟练", "精通", "熟悉", "专业级"],
        )
        for m in found:
            self.assertEqual(s[m.start : m.end], m.label)

    def test_grades_require_explicit_evidence(self):
        for i, names in enumerate(
            (
                ("初级", "基础", "入门", "了解"),
                ("熟悉", "掌握"),
                ("熟练", "熟练掌握"),
                ("精通", "专业级"),
                ("专家",),
            ),
            1,
        ):
            for name in names:
                with self.subTest(name=name):
                    self.assertEqual(
                        extract_mentions(f"SQL（{name}）")[0].proficiency_code, i
                    )
        s = "3年渠道开发、半年客户维护、十个月销售谈判、近2年Python"
        found = extract_mentions(s, declared=True)
        self.assertEqual([m.months for m in found], [36, 6, 10, None])
        self.assertTrue(all(m.proficiency_code is None for m in found))

    def test_context_contrast_and_outcomes(self):
        for s in ("完成华东试点交付。", "完成总额3000万元销售"):
            self.assertFalse(extract_mentions(s))
        s = "团队使用Java而我使用SQL。不熟悉Python但精通Excel。岗位要求掌握MySQL"
        self.assertEqual(
            [(m.label, m.relation, m.proficiency_code) for m in extract_mentions(s)],
            [
                ("Java", "context", None),
                ("SQL", "practiced_skill", None),
                ("Python", "negated", None),
                ("Excel", "self_reported_skill", 4),
                ("MySQL", "requirement", 2),
            ],
        )
        self.assertEqual(
            extract_mentions("负责客户关系管理系统开发")[0].relation, "context"
        )

    def test_cache_and_alias_boundaries(self):
        text = "SQL Server、MS Word、JavaScript"
        found = extract_mentions(text)
        self.assertIs(found, extract_mentions(text))
        self.assertEqual(
            [m.label for m in found], ["SQL Server", "MS Word", "JavaScript"]
        )
        self.assertTrue(all(m.relation == "context" for m in found))
        self.assertTrue(
            all(
                m.relation == "self_reported_skill"
                for m in extract_mentions(text, declared=True)
            )
        )

    def test_unsupported_knowledge_labels_do_not_create_witnesses(self):
        for quote in ("无需掌握Java", "精通 JavaScript", "不具备Java经验"):
            item = {"catalog": "skill", "label": "Java", "evidence": [{"quote": quote}]}
            self.assertFalse(list(job_skill_observations([item])))

    @patch("app.services.knowledge.skill_candidates._catalog_entries")
    def test_identical_publication_issues_no_writes(self, lookup):
        lookup.return_value = [
            {"concept_code": "verified", "concept_name": "Excel", "aliases": []}
        ]
        conn = MagicMock()
        conn.execute.return_value.mappings.return_value = [
            {
                "subject_type": "job",
                "subject_id": 7,
                "path": "mention.verified",
                "term_key": resume_lookup_key("Excel"),
                "context": "熟练Excel",
                "source_hash": sha256(
                    "verified\nqualifications\n熟练Excel".encode()
                ).hexdigest(),
                "reference": "verified",
                "review_id": None,
                "status": "mapped",
                "concept_code": "verified",
                "source_field": "qualifications",
                "excerpt": "熟练Excel",
            }
        ]
        conn.execute.return_value.__iter__.return_value = [
            SimpleNamespace(concept_code="verified", state=1)
        ]
        publish_skill_candidates(
            conn,
            "job",
            7,
            [Observation("Excel", "TOOL", "qualifications", "熟练Excel")],
            "tester",
        )
        self.assertEqual(conn.execute.call_count, 2)
        self.assertTrue(
            all(call.args[0].is_select for call in conn.execute.call_args_list)
        )
