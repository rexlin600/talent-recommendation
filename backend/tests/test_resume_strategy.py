"""Model-free regression checks for local résumé routing and evidence recovery."""

import json
import unittest
from types import SimpleNamespace
from unittest.mock import MagicMock

from app.common.constants.resume_parser_constants import LOCAL_VERSION, REVIEW_PROOF
from app.common.util.resume_file_util import SourceText
from app.common.util.resume_mapping_util import _mapping_schema, mapping_instruction
from app.common.util.resume_skill_levels import restore_skill_levels
from app.schemas.resume.profile import ResumeProfile, Skill
from app.services.resume.local_mapping import (
    EvidenceRepair,
    _compact,
    compact_mapping_instruction,
    initial_instruction,
    try_local_mapping,
    useful_layout,
)
from app.services.resume.parsing import Parser
from app.services.resume.skill_supplement import supplement_skills
from tools.audit_resume_mapping_cost import summarize, token_stats

_LABELLED = (
    "姓名：测试甲\n邮箱：example@example.com\n工作经历\n公司：测试公司\n职位：工程师"
)
_RAW = _LABELLED + "\n项目经历\n负责测试流程，编写用例。\n专业技能：掌握 Python"
_ANSWER = {
    "profile": {
        "basic": {"name": "测试甲"},
        "work": [{"companyName": "测试公司", "positionTitle": "工程师"}],
    },
    "evidence": [
        {"field": "basic.name", "quote": "姓名：测试甲"},
        {"field": "work.0.companyName", "quote": "公司：测试公司"},
    ],
}


def _parser():
    settings = SimpleNamespace(
        object_store_bucket="unit",
        resume_object_prefix="test",
        resume_parser_cloud_enabled=True,
        resume_mapping_model="fake",
        resume_mapping_max_tokens=8000,
    )
    parser = Parser(settings, MagicMock())
    parser.cloud._client = MagicMock()
    parser.cloud._chat = MagicMock()
    parser.cloud._deadline = MagicMock(return_value=1)
    return parser


class Routing(unittest.TestCase):
    def test_explicit_complete_record_does_not_send_data(self):
        parser = _parser()
        result = parser.parse(
            {"reusable_raw_text": _LABELLED + "\n技能：精通 Python、Java"}, 1, None
        )
        self.assertEqual(LOCAL_VERSION, result.parser_version)
        self.assertEqual("测试公司", result.profile.work[0].company_name)
        self.assertEqual(
            [("Python", 4), ("Java", 4)],
            [(s.skill_name, s.proficiency_code) for s in result.profile.skills],
        )
        parser.cloud._client.assert_not_called()
        self.assertFalse(result.warnings)

    def test_never_bypass_full_extraction_on_partial_records(self):
        for source in (
            SourceText(_RAW),
            SourceText(_LABELLED, layout_lines=["其他经历"]),
            SourceText(_LABELLED, warnings=["内容残缺"]),
            SourceText(_LABELLED, visual_header=True),
            SourceText(_LABELLED, extraction_complete=False),
            SourceText(_LABELLED + "\n姓名：测试乙"),
            SourceText(_LABELLED + "\n公司：测试公司"),
            SourceText("姓名：测试甲\n公司：测试公司 13800000000"),
        ):
            self.assertIsNone(try_local_mapping(source))

    def test_compact_prompt_keeps_contract_and_avoids_duplicate_layout(self):
        original = _mapping_schema()
        compact = _compact(original)
        for name, section in original["$defs"].items():
            self.assertEqual(
                set(section.get("properties", {})),
                set(compact["$defs"][name].get("properties", {})),
            )
        instruction = initial_instruction(SourceText(_RAW))
        self.assertEqual(compact_mapping_instruction(), instruction)
        self.assertEqual(
            mapping_instruction(), initial_instruction(SourceText(_LABELLED))
        )
        self.assertLess(len(instruction), len(mapping_instruction()))
        self.assertIn("proficiencyCode", instruction)
        self.assertIn("熟悉", instruction)
        self.assertIn("团队技术栈", instruction)
        self.assertNotIn("{profile_schema}", instruction)
        self.assertIsNone(
            useful_layout(SourceText(_RAW, layout_lines=_RAW.splitlines()))
        )
        self.assertEqual(
            ["版面"], useful_layout(SourceText(_RAW, layout_lines=["版面"]))
        )

    def test_patch_only_requests_missing_field_and_rechecks_original_profile(self):
        parser = _parser()
        patch = {
            "profile": {"basic": {"name": "改写者"}},
            "evidence": [{"field": "work.0.positionTitle", "quote": "职位：工程师"}],
        }
        parser.cloud._chat.side_effect = [
            (json.dumps(item), False) for item in (_ANSWER, patch)
        ]
        result = parser._map_cloud(1, SourceText(_RAW))
        self.assertEqual(result.profile.basic.name, "测试甲")
        self.assertEqual(result.profile.work[0].position_title, "工程师")
        self.assertNotIn(REVIEW_PROOF, result.warnings)
        retry = parser.cloud._chat.call_args_list[-1]
        self.assertEqual("mapping_repair", retry.kwargs["operation"])
        messages = retry.args[3]
        request = json.loads(json.loads(messages[1]["content"])["sourceText"])
        self.assertEqual({"work.0.positionTitle": "工程师"}, request["fields"])
        self.assertNotIn("example@", str(request))
        self.assertNotIn("Python", str(request))
        self.assertNotIn("profile_schema", messages[0]["content"])

    def test_bad_schema_retries_full_mapping_once(self):
        parser = _parser()
        parser.cloud._chat.side_effect = [
            ("not JSON", False),
            (json.dumps(_ANSWER), False),
        ]
        recovered = parser._map_cloud(1, SourceText(_RAW))
        self.assertEqual("测试甲", recovered.profile.basic.name)
        self.assertIn(REVIEW_PROOF, recovered.warnings)
        self.assertEqual(parser.cloud._chat.call_count, 2)
        messages = parser.cloud._chat.call_args.args[3]
        self.assertIn("最小示例输入", messages[0]["content"])
        self.assertEqual(_RAW, json.loads(messages[1]["content"])["sourceText"])

    def test_patch_rejects_scope_and_level_mismatch(self):
        field = "skills.0.proficiencyCode"
        line = "专业技能：熟练 Excel，精通 Python"
        patch = EvidenceRepair(
            {"profile": {"skills": [{"skillName": "Excel"}]}, "evidence": []},
            {field: 4},
            {field: (line,)},
        )
        for item in (
            {"field": field, "quote": line},
            {"field": field, "quote": "精通 Excel"},
            {"field": "skills.1.proficiencyCode", "quote": line},
        ):
            with self.assertRaises(ValueError):
                patch.merge(json.dumps({"evidence": [item]}))


class SkillRecovery(unittest.TestCase):
    def test_literal_evidence_and_location(self):
        raw = "技能：熟练使用 Excel、Word，精通 Python\n工具：Git\n我熟悉 SQL"
        source = SourceText(raw, pages=[(0, len(raw), 2)])
        profile, evidence = supplement_skills(ResumeProfile(), [], raw, source=source)
        self.assertEqual(
            [
                ("Excel", 2, 3),
                ("Word", 2, 3),
                ("Python", 1, 4),
                ("Git", 2, 0),
                ("SQL", 1, 2),
            ],
            [(s.skill_name, s.skill_type, s.proficiency_code) for s in profile.skills],
        )
        self.assertTrue(
            all(e.quote in raw and e.location == "第 2 页" for e in evidence)
        )
        self.assertNotIn("skills.3.proficiencyCode", {e.field for e in evidence})
        self.assertEqual((profile, evidence), supplement_skills(profile, evidence, raw))

    def test_negation_team_requirements_and_conflicting_levels(self):
        raw = "专业技能：不熟悉Java，但精通Python\n掌握 Python\n团队成员精通 SQL\n招聘要求\n熟练 Excel"
        profile, evidence = supplement_skills(ResumeProfile(), [], raw)
        restored, _ = restore_skill_levels(profile, evidence, raw)
        self.assertEqual(
            [("Python", 0)],
            [(s.skill_name, s.proficiency_code) for s in restored.skills],
        )
        self.assertNotIn("skills.0.proficiencyCode", {e.field for e in evidence})

    def test_archived_skill_and_manual_choices_are_preserved(self):
        raw = "专业技能：熟练 Excel，精通 Python"
        existing = Skill(
            skill_name="Excel",
            skill_type=2,
            proficiency_code=1,
            archive_proficiency_code=2,
        )
        old = ResumeProfile(skills=[existing])
        evidence = [SourceText(raw).evidence("skills.0.skillName", raw)]
        revised, proof = supplement_skills(old, evidence, raw, historical=True)
        self.assertEqual(existing, revised.skills[0])
        self.assertEqual(evidence[0], proof[0])
        self.assertEqual("Python", revised.skills[1].skill_name)
        self.assertEqual([existing], old.skills)
        self.assertEqual(1, len(evidence))

    def test_local_invalid_declaration_removal_keeps_proof_indexes(self):
        parser = _parser()
        result = parser.parse(
            {"reusable_raw_text": _LABELLED + "\n技能：不熟悉Java，精通Python"}, 1, None
        )
        self.assertEqual(
            [("Python", 4)],
            [(s.skill_name, s.proficiency_code) for s in result.profile.skills],
        )
        fields = {e.field for e in result.evidence if e.field.startswith("skills.")}
        self.assertEqual(
            {
                "skills.0." + key
                for key in ("skillName", "skillType", "proficiencyCode")
            },
            fields,
        )


class CostAudit(unittest.TestCase):
    def test_missing_usage_is_unknown_and_recorded_zero_counts(self):
        missing = token_stats(
            {"parse_token_usage": {"total_tokens": 1}, "mapping_token_usage": None}
        )
        self.assertEqual(0, missing["both_stages_known"])
        self.assertNotIn("total_tokens_paired", missing)
        known = token_stats(
            {
                "parse_token_usage": {"total_tokens": 0},
                "mapping_token_usage": {"total_tokens": 11},
            }
        )
        self.assertEqual(1, known["both_stages_known"])
        self.assertEqual(11, known["total_tokens_paired"])

    def test_duplicate_attempts_and_confidential_output(self):
        row = {
            "raw_text": _LABELLED + "\n技能：精通 Python",
            "structured": False,
            "parser_version": "v_test",
            "input_id": 876543,
        }
        report = summarize([row, row, dict(row, structured=True)])
        self.assertEqual(3, report["observed"]["successful_snapshots"])
        self.assertEqual(2, report["text_only_replay"]["local_complete"])
        stats = report["distinct_text_skill_replay"]
        self.assertEqual(1, stats["skill_snapshots_replayed"])
        self.assertEqual(1, stats["after_literal_grade_matches"])
        encoded = json.dumps(report, ensure_ascii=False)
        for field in ("测试甲", "example@", "Python", "876543"):
            self.assertNotIn(field, encoded)
