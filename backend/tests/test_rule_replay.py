"""Local-only replay must preserve unknowns and keep personal data out of reports."""

from pathlib import Path
from tempfile import TemporaryDirectory
from unittest import TestCase

from tools.rule_replay.__main__ import _duty_coverage
from tools.rule_replay.source import sample


class ReplayTests(TestCase):
    def test_diagnostic_never_launders_weak_industry_or_exports_source_text(self):
        from collections import Counter

        from tools.rule_window_audit import count_keywords

        stats = Counter()
        count_keywords(
            stats,
            {"position_industry_codes": ["sector"], "position_keywords": ["title"]},
        )
        count_keywords(stats, {"activities": ["private description"]})
        count_keywords(stats, {"project_name": "private project name"})
        self.assertEqual(stats["industry"], 0)
        self.assertEqual(stats["directory_only"], 1)
        self.assertEqual(stats["position_or_action"], 1)
        self.assertEqual(stats["empty"], 2)
        self.assertEqual(stats["unmatched_description"], 1)
        self.assertEqual(stats["no_description"], 1)
        self.assertNotIn("private", str(stats))

    def test_live_audit_counts_only_complete_cited_core_items(self):
        from tools.rule_window_audit import _duty_evidence

        supported = {
            "state": "supported",
            "evidence_refs": [{"passage_id": "local"}],
            "material": "complete",
        }
        items = {
            "primary": supported | {"evidence_refs": []},
            "other": supported | {"material": "incomplete"},
            "bonus": supported,
        }

        def evidence():
            return _duty_evidence({"primary", "other"}, {"primary"}, items)

        self.assertEqual(evidence(), "no_core_evidence")
        items["other"] = supported
        self.assertEqual(evidence(), "nonkey_evidence_only")
        items["primary"] = supported
        self.assertEqual(evidence(), "key_evidence")

    def test_employer_is_masked_without_losing_the_same_sentence_action(self):
        from datetime import datetime

        from app.schemas.resume.profile import ResumeProfile, Work
        from tools.rule_replay import projection

        company = "样本甲乙丙有限公司"
        profile = ResumeProfile(
            work=[
                Work(
                    company_name=company,
                    position_title="库管",
                    work_content=f"在{company}，负责货物进出库的验收工作。",
                )
            ]
        )
        vocab = projection.vocabulary([])
        for extract in (vocab[0], lambda s: s):
            document = projection.talent(
                1, profile, True, (extract, vocab[1]), datetime(2026, 12, 18)
            )
            self.assertNotIn(company, str(document))
            self.assertTrue(
                any(
                    "货物进出库的验收工作" in p["text"]
                    for p in document["evidence_passages"]
                )
            )
        # Keep qualifiers that distinguish doing the work from testing tools
        # or filing reports. Removing either can turn a negative into a hit.
        for phrase in ("测试进出库的验收系统", "归档货物进出库验收报告"):
            self.assertEqual(vocab[0](phrase), phrase)

    def test_adopted_addresses_and_industry_declarations_are_not_silently_ignored(self):
        from types import SimpleNamespace

        from app.services.recommendation.plan import criteria
        from tools.rule_replay import projection

        industry = next(
            name
            for name in projection.local_catalog("industry").labels.values()
            if 2 <= len(name) <= 6
            and "其他" not in name
            and projection.local_catalog("industry").resolve(name)
        )
        parsed = SimpleNamespace(
            profile={
                "title": "店员",
                "work_city": "广州市",
                "responsibilities": ["顾客接待"],
            },
            details={
                "job_work_address": [{"work_city": "广州市"}, {"work_city": "深圳市"}]
            },
            snapshot={
                "parsed_json": {
                    "evidence": {
                        "industry_name": [{"value": industry + "、未归一表述"}]
                    }
                }
            },
        )
        doc = projection.vacancy(1, parsed, "店员，负责顾客接待。")
        _, gates = criteria(doc)
        self.assertTrue(any(rule.kind == "group" for rule in gates))
        self.assertIn(
            projection.local_catalog("industry").resolve(industry),
            doc["execution_plan"]["baseline"]["industries"],
        )
        parsed.details["job_work_address"] = [{"work_city": "北京/北京市"}]
        parsed.profile["work_city"] = "北京/北京市"
        _, gates = criteria(projection.vacancy(1, parsed, "北京，店员，负责顾客接待。"))
        self.assertEqual(
            {(term.kind, term.ref) for group in gates for term in group.options},
            {("current_location", "110000"), ("expected_city", "110000")},
        )

    def test_approved_mentions_are_searchable_without_granting_practice(self):
        from datetime import datetime

        from app.schemas.resume.profile import ResumeProfile, Work
        from tools.rule_replay import projection

        profile = ResumeProfile(
            work=[Work(position_title="工程师", work_content="用 Java 编写系统")]
        )
        document = projection.talent(
            1, profile, True, projection.vocabulary([]), datetime(2026, 12, 18)
        )
        approved = {
            row["ref"] for row in document["kb_evidence"] if row["kind"] == "skill"
        }
        self.assertTrue(approved)
        self.assertTrue(approved.issubset(document["skills"]))
        self.assertEqual(document["practiced_skills"], [])

    def test_industry_stays_on_its_own_work_without_company_identity(self):
        from datetime import datetime
        from unittest.mock import patch

        from app.schemas.resume.profile import ResumeProfile, Work
        from tools.rule_replay import projection

        profile = ResumeProfile(
            work=[
                Work(
                    company_name=name,
                    position_title="销售人员",
                    responsibilities="本人负责维护经销商。",
                )
                for name in ["隐去的企业", "另一家单位"]
            ]
        )
        industry = next(iter(projection.local_catalog("industry").labels))
        with patch.object(
            projection, "employer_codes", side_effect=[(industry,), None]
        ):
            result = projection.talent(
                1, profile, True, projection.vocabulary([]), datetime(2026, 12, 18)
            )
        self.assertNotIn("隐去的企业", str(result))
        self.assertNotIn("另一家单位", str(result))
        self.assertIn("industry", result["coverage_keys"])
        rows = result["experiences"]
        self.assertEqual(rows[0]["employer_industry_codes"], [industry])
        self.assertFalse(rows[1].get("employer_industry_codes"))

    def test_no_personal_text_or_unadmitted_pairs_in_duty_counts(self):
        rows = [
            {
                "requirement_id": str(i),
                "tier": tier,
                "points": points,
                "label": "unexportable evidence",
            }
            for i, (tier, points) in enumerate(
                [("core", 40), ("core", 30), ("preferred", 30), ("core", 0)]
            )
        ]
        doc = {
            "score_policy": {"items": rows},
            "execution_plan": {"key_groups": {"1": ["0"]}},
        }
        result = _duty_coverage(
            doc,
            {
                1: ("insufficient", None, {}),
                2: (
                    "confirmed",
                    "review",
                    {"0": ("unknown", "complete"), "1": ("supported", "complete")},
                ),
                3: (
                    "confirmed",
                    "incomplete",
                    {"0": ("supported", "limited"), "1": ("gap", "complete")},
                ),
                4: (
                    "confirmed",
                    "eligible",
                    {"0": ("supported", "complete"), "1": ("supported", "complete")},
                ),
            },
        )
        self.assertEqual(result["positive_point_core_items"], 2)
        self.assertEqual(result["admitted_pairs"], 3)
        self.assertEqual(result["pairs_with_core_support"], 2)
        self.assertEqual(result["pairs_with_key_support"], 1)
        self.assertEqual(result["pairs_with_nonkey_support_only"], 1)
        self.assertEqual(
            result["key_states"], {"unknown": 1, "incomplete": 1, "supported": 1}
        )
        self.assertEqual(sum(result["core_states"].values()), 6)
        self.assertNotIn("unexportable", str(result))

    def test_hash_order_is_reproducible_and_ignores_symlinks(self):
        with TemporaryDirectory() as folder:
            root = Path(folder)
            for name in ["a.html", "b.html", "c.HTML", ".ignore.html", "~$tmp.html"]:
                (root / name).write_text("local")
            (root / "link.html").symlink_to(root / "a.html")
            initial, _ = sample(root, {"html": 2})
            full, _ = sample(root, {"html": 3})
            self.assertEqual(initial, full[:2])
            self.assertEqual({p.name for p in full}, {"a.html", "b.html", "c.HTML"})
            with self.assertRaises(ValueError):
                sample(root, {"html": 4})
