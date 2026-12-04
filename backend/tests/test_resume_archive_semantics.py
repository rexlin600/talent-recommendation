"""The archive resolves one-pass candidates against the current catalog."""

from unittest import TestCase
from unittest.mock import patch

from sqlalchemy import create_engine

from app.schemas.resume.parsing import SemanticCandidate
from app.schemas.resume.profile import ResumeProfile
from app.services.resume.archive_semantics import (
    bind_reviewed_candidate,
    grounded_parse_candidates,
    resolve_archive_semantics,
)

_TEXT = "为医院交付系统，用 SQL 校对数据，团队使用 Python。可选择 Excel 或 WPS。电话 13800138000"


def candidate(term, catalog, relation, **updates):
    result = {
        "experienceRef": "work.0",
        "catalog": catalog,
        "rawTerm": term,
        "lookupTerm": term,
        "relation": relation,
        "evidence": [
            {"field": "work.0.responsibilities", "quote": _TEXT, "location": "p1"}
        ],
        "basis": "来自这段实际工作",
        "relevance": 0.88,
        "confidence": 0.95,
    }
    if catalog == "skill":
        result.update(skillKind="TOOL", usage="resume_performed", polarity="positive")
    return SemanticCandidate.model_validate(result | updates)


def catalog_row(code, name, *, aliases=None, skill_kind=None):
    return {
        "concept_code": code,
        "concept_name": name,
        "aliases": aliases or [],
        "skill_kind": skill_kind,
    }


class ResumeArchiveSemanticsTest(TestCase):
    def setUp(self):
        self.engine = create_engine("sqlite://")
        self.addCleanup(self.engine.dispose)
        self.profile = ResumeProfile.model_validate(
            {
                "basic": {"name": "测试者"},
                "contacts": [{"contactType": 1, "value": "13800138000"}],
                "work": [{"companyName": "甲公司", "responsibilities": _TEXT}],
            }
        )

    def _resolve(self, candidates, *, catalogs=None, incomplete=False):
        grounded = grounded_parse_candidates(self.profile, candidates)
        with (
            self.engine.connect() as connection,
            patch(
                "app.services.resume.archive_semantics._eligible_entries",
                side_effect=lambda _c, catalog, **_kwargs: (catalogs or {}).get(
                    catalog, {}
                ),
            ) as lookup,
        ):
            result = resolve_archive_semantics(
                connection,
                self.profile,
                grounded,
                model="parse-model",
                prompt_versions={"struct_mapping": "version"},
                incomplete=incomplete,
            )
        if not result:
            return None, lookup
        return result["episodes"]["work.0"], lookup

    def test_links_unique_standard_name_and_keeps_scores_on_unmatched_evidence(self):
        first = candidate("SQL", "skill", "practiced_skill")
        second = candidate(
            "医院", "industry", "customer_industry", lookupTerm="医疗卫生"
        )
        catalogs = {
            "skill": {
                "tool-sql": catalog_row("tool-sql", "SQL", skill_kind="TOOL"),
                "method-sql": catalog_row("method-sql", "SQL", skill_kind="METHOD"),
            },
        }
        episode, _ = self._resolve([first, second], catalogs=catalogs)
        self.assertEqual(episode["status"], "completed")
        (accepted,) = episode["accepted"]
        self.assertEqual(
            (accepted["conceptCode"], accepted["qualifier"]), ("tool-sql", "TOOL")
        )
        self.assertEqual((accepted["relevance"], accepted["confidence"]), (0.88, 0.95))
        self.assertIn("****", accepted["evidence"][0]["snippet"])
        self.assertNotIn("13800138000", str(accepted))
        (unresolved,) = episode["unresolved"]
        self.assertEqual(unresolved["status"], "no_match")
        self.assertEqual(
            (unresolved["relevance"], unresolved["confidence"]), (0.88, 0.95)
        )

    def test_multiple_exact_alias_matches_need_review_and_partial_keeps_results(self):
        signal = candidate("医院", "industry", "customer_industry")
        catalogs = {
            "industry": {
                "HY000001": catalog_row("HY000001", "医院服务", aliases=["医院"]),
                "HY000002": catalog_row("HY000002", "医疗卫生", aliases=["医院"]),
            },
        }
        episode, _ = self._resolve([signal], catalogs=catalogs, incomplete=True)
        self.assertEqual(episode["status"], "partial")
        self.assertEqual(episode["accepted"], [])
        self.assertEqual(episode["unresolved"][0]["status"], "ambiguous_mapping")

    def test_wrong_row_or_invented_quote_cannot_reach_catalog(self):
        for evidence in (
            [{"field": "work.1.responsibilities", "quote": _TEXT}],
            [{"field": "work.0.responsibilities", "quote": "使用 SQL 维护数据库"}],
        ):
            with self.subTest(evidence=evidence):
                signal = candidate("SQL", "skill", "practiced_skill", evidence=evidence)
                episode, lookup = self._resolve([signal])
                self.assertIsNone(episode)
                lookup.assert_not_called()

    def test_unqualified_placeholders_and_disjunctive_skills_stay_diagnostic(self):
        cases = [
            (
                candidate("SQL", "skill", "practiced_skill", confidence=0.5),
                "below_threshold",
            ),
            (
                candidate("SQL", "skill", "practiced_skill", usage="resume_training"),
                "non_practical",
            ),
            (
                candidate("SQL", "skill", "practiced_skill", polarity="negative"),
                "non_practical",
            ),
            (
                candidate("SQL", "skill", "practiced_skill", skillKind="EXPERIENCE"),
                "unsupported_skill_kind",
            ),
            (
                candidate(
                    "Excel",
                    "skill",
                    "practiced_skill",
                    logicQuote="可选择 Excel 或 WPS。",
                ),
                "alternative_group",
            ),
        ]
        for signal, expected in cases:
            with self.subTest(expected=expected):
                episode, lookup = self._resolve([signal])
                self.assertEqual(episode["diagnostics"][0]["status"], expected)
                self.assertEqual(episode["accepted"], [])
                self.assertEqual(episode["unresolved"], [])
                lookup.assert_not_called()

    def test_human_binding_cannot_invent_or_bypass_scores(self):
        item = grounded_parse_candidates(
            self.profile, [candidate("SQL", "skill", "practiced_skill")]
        )["work.0"][0]
        selected = catalog_row("tool-sql", "SQL", skill_kind="TOOL")
        with (
            self.engine.connect() as connection,
            patch(
                "app.services.resume.archive_semantics._eligible_entries",
                return_value={"tool-sql": selected},
            ) as lookup,
        ):
            self.assertEqual(
                bind_reviewed_candidate(
                    connection, {**item, "confidence": None}, "tool-sql", {}
                ),
                ("not_scored", None),
            )
            self.assertEqual(
                bind_reviewed_candidate(
                    connection, item, "tool-sql", {"confidence": 0.96}
                ),
                ("below_threshold", None),
            )
            lookup.assert_not_called()
            status, accepted = bind_reviewed_candidate(connection, item, "tool-sql", {})
            self.assertEqual(status, "scored")
            self.assertEqual(accepted["confidence"], item["confidence"])
