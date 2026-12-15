from collections import Counter
from types import SimpleNamespace as Row
from unittest import TestCase
from unittest.mock import Mock

from app.common.util.knowledge_code import concept_code
from app.services.knowledge.alignment import Option, Vocabulary
from app.services.knowledge.fragments import compile_fields, experience_mentions
from app.services.knowledge.governance import trusted_groups
from app.services.knowledge.metering import consumption
from app.services.recommendation.job_fit import _skill


class KnowledgeProjectionTests(TestCase):
    def test_proposal_must_be_trusted_unique_and_independently_observed(self):
        code = concept_code("skill", "excel")
        row = {
            "concept_name": "Excel",
            "concept_code": code,
            "origin": 3,
            "state": 3,
            "aliases": [],
            "skill_kind": "TOOL",
            "created_by": "bot",
            "updated_by": "bot",
        }
        proof = {code: {"job", "talent"}}
        self.assertEqual([v["name"] for v in trusted_groups([row], proof)], ["Excel"])
        self.assertFalse(list(trusted_groups([row], {code: {"job"}})))
        for change in (
            {"updated_by": "person"},
            {"state": 2},
            {"skill_kind": "METHOD"},
            {"concept_name": "Office"},
        ):
            self.assertFalse(list(trusted_groups([row | change], proof)))
        duplicate = row | {
            "concept_code": concept_code("skill", "other"),
            "aliases": ["MS Excel"],
        }
        self.assertFalse(list(trusted_groups([row, duplicate], proof)))

    def test_advisory_model_cannot_invent_an_id_or_mix_qualifiers(self):
        a = Option("a", "数据分析", "METHOD")
        b = Option("b", "数据分析", "TOOL")
        vocab = Vocabulary([(a, ()), (b, ())])
        local = Mock()
        self.assertEqual(
            vocab.nearest("skill", "数据分析能力", ["METHOD"], model=local), a
        )
        local.rank.assert_not_called()
        local.rank.return_value = ("other", "b")
        self.assertIsNone(vocab.nearest("skill", "数据分析能力", model=local))
        local.rank.return_value = ("b", "a")
        self.assertEqual(vocab.nearest("skill", "数据分析能力", model=local), b)
        local.rank.side_effect = ValueError()
        self.assertIsNone(vocab.nearest("skill", "数据分析能力", model=local))

    def test_activity_only_points_to_a_unique_approved_direction(self):
        vocabulary = Vocabulary([(Option("a", "客户服务"), ())])
        self.assertEqual(vocabulary.nearest("function", "客户投诉处理").reference, "a")
        self.assertIsNone(vocabulary.nearest("skill", "客户投诉处理"))
        ambiguous = Vocabulary(
            [(Option("a", "客户服务"), ()), (Option("b", "客户服务"), ())]
        )
        self.assertIsNone(ambiguous.nearest("function", "客户投诉处理"))

    def test_only_unchanged_field_is_reused_and_secrets_are_not_indexed(self):
        table = "resume_work_experience"
        row = {"id": 4, "work_content": "熟练使用SQL", "responsibilities": "使用Excel"}
        facts = {table: [row]}
        fields = compile_fields(facts, {})
        counts = Counter()
        row["work_content"] = "了解SQL"
        changed = compile_fields(facts, fields, metrics=counts)
        self.assertEqual(counts, Counter(reused_fields=1, extracted_fields=1))
        self.assertEqual(
            changed[table + ".4.work_content"]["spans"][0]["proficiency_code"], 1
        )
        self.assertEqual(
            experience_mentions(
                {"skill_fragments": fields}, table, row, "work_content"
            )[0].proficiency_code,
            1,
        )
        private = compile_fields(facts, fields, secrets=("Excel",))
        self.assertFalse(private[table + ".4.responsibilities"]["spans"])

    def test_no_cross_row_fusion_of_level_and_duration(self):
        rule = Row(
            subject="SQL",
            level=3,
            maximum=False,
            months_threshold=18,
            ref="",
            metric_unit="",
            facet_code="skill",
        )

        def skill(level, months):
            return Row(
                label="SQL",
                basis="skill_practice",
                fields=[Row(key="level", value=level), Row(key="months", value=months)],
            )

        self.assertNotEqual(
            _skill(rule, [skill("精通", "6个月"), skill("了解", "24 个月")])[0],
            "supported",
        )
        self.assertEqual(_skill(rule, [skill("熟练", "18 个月")])[0], "supported")
        self.assertNotEqual(_skill(rule, [skill("", "18 个月")])[0], "supported")

    def test_usage_distinguishes_unknown_and_zero(self):
        self.assertIsNone(consumption({})["total_tokens"])
        self.assertIsNone(consumption({"total_tokens": False})["total_tokens"])
        self.assertEqual(consumption({"total_tokens": 0})["total_tokens"], 0)
        self.assertEqual(
            consumption({"prompt_tokens": 2, "completion_tokens": 3})["total_tokens"], 5
        )
