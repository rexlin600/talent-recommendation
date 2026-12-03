import unittest
from dataclasses import replace
from unittest.mock import patch

from app.services.resume import portrait_mapping as mapping


class PortraitTermTests(unittest.TestCase):
    def test_exact_alias_qualifier_and_audited_reference_resolution(self):
        term = mapping.PortraitTerm("skill", "Office", "resume_skill", 7, 4)
        entries = [
            {
                "concept_code": "A",
                "concept_name": "Office",
                "skill_kind": "SKILL",
                "aliases": [],
            },
            {
                "concept_code": "B",
                "concept_name": "Microsoft Office",
                "skill_kind": "TOOL",
                "aliases": ["Office", "产品"],
            },
            {
                "concept_code": "C",
                "concept_name": "别的产品",
                "skill_kind": "TOOL",
                "aliases": ["产品"],
            },
        ]
        tool = replace(term, qualifiers=["TOOL"])
        ambiguous = replace(tool, original="产品")
        disabled = replace(ambiguous, original="禁用", reference="D")
        local = replace(tool, original="人工连到工具")
        ignored = replace(tool, original="Microsoft Office")
        previous = {
            t.path: {
                "source_hash": t.source_hash,
                "review_id": 8,
                "status": status,
                "reference": reference,
            }
            for t, status, reference in (
                (local, "mapped", "B"),
                (ignored, "ignored", None),
            )
        }
        with (
            patch.object(mapping, "_previous", return_value=previous),
            patch.object(mapping, "_catalog_entries", return_value=entries) as lookup,
        ):
            self.assertEqual(
                mapping.resolve_portrait_terms(
                    None, 3, [term, tool, ambiguous, disabled, local, ignored]
                ),
                ["A", "B", None, None, "B", None],
            )
            self.assertEqual(lookup.call_count, 1)

    def test_industry_alias_with_suffix_is_found_in_context(self):
        term = mapping.PortraitTerm(
            "industry", "奶制品", "resume_work_experience", 2, 8
        )
        entries = [
            {
                "concept_name": "乳制品",
                "concept_code": "HY000007",
                "aliases": ["奶制品行业"],
            }
        ]
        with (
            patch.object(mapping, "_previous", return_value={}),
            patch.object(mapping, "_catalog_entries", return_value=entries) as lookup,
        ):
            self.assertEqual(
                mapping.resolve_portrait_terms(None, 1, [term]), ["HY000007"]
            )
            self.assertIn("奶制品行业", lookup.call_args.kwargs["names"])
