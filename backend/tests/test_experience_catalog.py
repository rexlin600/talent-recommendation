import unittest

from app.common.util.experience_catalog import (
    canonical_catalog_entry,
    catalog_term_index,
    industry_clues,
    industry_pattern,
    position_clues,
)
from app.dao.talent_profile import _add_experience_candidate, _related_industry_codes


class ExperienceCatalogTests(unittest.TestCase):
    def test_title_and_own_role_proof_do_not_equate_parentheses_or_project_name(self):
        row = {
            "position_title": "商务助理（商务专员）",
            "project_name": "行政经理审批系统改造",
            "responsibilities": "负责渗透测试工作。担任安全测试负责人。岗位要求：担任研发经理。",
        }
        clues = list(position_clues(row))
        self.assertIn(
            ("商务助理", "exact"), {(clue.term, clue.match) for clue in clues}
        )
        self.assertIn(
            ("商务专员", "context"), {(clue.term, clue.match) for clue in clues}
        )
        self.assertIn(
            ("安全测试负责人", "role"), {(clue.term, clue.basis) for clue in clues}
        )
        self.assertIn(
            ("渗透测试", "responsibility"), {(clue.term, clue.basis) for clue in clues}
        )
        self.assertFalse(
            any("行政经理" in clue.term or "研发经理" in clue.term for clue in clues)
        )

    def test_compound_platform_category_keeps_its_catalog_spelling(self):
        for title in ("党建管理 （党务/党群）", "党建管理[党务／党群]"):
            with self.subTest(title=title):
                clues = {
                    clue.term: clue
                    for clue in position_clues({"position_title": title})
                }
                self.assertEqual(clues["党建管理"].match, "exact")
                self.assertEqual(clues["党务/党群"].match, "context")
                self.assertEqual(clues["党务/党群"].snippet, title)
                self.assertEqual(clues["党务"].match, "context")
                self.assertEqual(clues["党群"].match, "context")

    def test_sector_clues_distinguish_customers_and_skip_generic_or_negated_phrases(
        self,
    ):
        pattern = industry_pattern(
            {
                name: ["ignored"]
                for name in ("种植", "牙科", "储能", "储能设备", "国有企业", "零售")
            }
        )
        row = {
            "project_name": "储能BMS系统开发",
            "responsibilities": "负责种植治疗。为牙科行业客户交付。本人不在零售行业从事销售。",
            "work_content": "负责储能设备测试，归属国有企业。",
        }
        self.assertEqual(
            [(clue.term, clue.relationship) for clue in industry_clues(row, pattern)],
            [
                ("储能", "possible_context"),
                ("牙科", "customer_industry"),
                ("储能设备", "possible_context"),
            ],
        )

    def test_exact_terms_precede_aliases_and_redirects_remain_enabled_and_finite(self):
        index = catalog_term_index(
            [
                {
                    "concept_code": "P1",
                    "concept_name": "系统工程师",
                    "aliases": ["系统开发"],
                },
                {
                    "concept_code": "P2",
                    "concept_name": "系统开发",
                    "aliases": ["系统岗"],
                },
                {
                    "concept_code": "P3",
                    "concept_name": "业务系统专员",
                    "aliases": ["系统岗"],
                },
            ]
        )
        self.assertEqual(index["系统开发"], ("P2",))
        self.assertEqual(index["系统岗"], ("P2", "P3"))
        entries = {
            "P1": {"reference": "P1", "parent_code": "parent", "standard_code": "P2"},
            "P2": {"reference": "P2", "parent_code": "parent"},
            "P3": {"reference": "P3", "standard_code": "disabled"},
            "P4": {"reference": "P4", "standard_code": "P5"},
            "P5": {"reference": "P5", "standard_code": "P4"},
        }
        self.assertEqual(canonical_catalog_entry("P1", entries), entries["P2"])
        self.assertIsNone(canonical_catalog_entry("P3", entries))
        self.assertIsNone(canonical_catalog_entry("P4", entries))

    def test_broad_compatibility_does_not_emit_arbitrary_industries_and_keeps_via_code(
        self,
    ):
        self.assertEqual(
            _related_industry_codes({"industry_json": ["I1", "I2", "I3"]}, maximum=2),
            (),
        )
        self.assertEqual(
            _related_industry_codes({"industry_json": ["I1", "I1"]}, maximum=2), ("I1",)
        )
        clue = next(position_clues({"position_title": "测试工程师"}))
        output = {}
        for link in ("P1", "P2"):
            _add_experience_candidate(
                output,
                "industry",
                {"label": "软件服务", "reference": "I1"},
                clue,
                via_concept=link,
            )
        self.assertEqual(
            {item["viaConceptCode"] for item in output.values()}, {"P1", "P2"}
        )
        self.assertEqual(
            {item["relationship"] for item in output.values()}, {"possible_context"}
        )
