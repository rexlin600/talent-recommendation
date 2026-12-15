"""Source-level tests. No model, search engine or business database is contacted."""

import json
import unittest
from copy import deepcopy
from unittest.mock import MagicMock, Mock, patch

from app.services.job.portrait.facts import (
    prepare_portrait_inputs,
    validated_conditions,
)
from app.services.job.portrait.knowledge import align_skill_requirements
from app.services.job.portrait.occupational_terms import (
    skill_thresholds,
    typed_qualification,
)
from app.services.job.portrait.service import JobPortraitWorker
from app.services.knowledge.fragments import compile_fields
from app.services.recommendation.job_fit import Criterion, _skill
from app.services.talent.profile import worker as profile_worker
from app.services.talent.profile.assistance import request_payload
from app.services.talent.profile.dimensions import (
    PROJECT,
    WORK,
    generate_dimensions,
    skill_mentions,
)
from app.services.talent.profile.facet_projection import projected_signals
from app.services.talent.profile.findings import summarize
from app.services.talent.profile.occupational_facts import occupational_facts
from tests.test_profile_features import AS_OF, fields, portrait, row


def job_inputs(text):
    return prepare_portrait_inputs(
        {"qualification_text": text},
        {},
        field_source_ids={"job_qualification": 21},
    )


class PortraitSkillReuse(unittest.TestCase):
    def test_compact_payload_preserves_literal_source_spacing(self):
        payload = {
            "experiences": [
                {"quote": "熟练  Power BI，掌握 SQL。", "field": "work_content"}
            ]
        }
        encoded = request_payload(payload)
        self.assertEqual(json.loads(encoded), payload)
        self.assertLess(len(encoded), len(json.dumps(payload, ensure_ascii=False)))

    def test_local_replay_skips_changed_sources_and_unchanged_current_projection(self):
        inputs = {
            "primary_resume_id": 11,
            "sources": [{"resume_id": 11, "revision": 4}],
            "facts": {},
            "knowledge": {},
        }
        profile = {
            "state": profile_worker.ProfileState.AVAILABLE,
            "source_manifest": profile_worker.source_manifest(inputs),
            "generator_version": profile_worker.GENERATOR_VERSION,
            "facet_version": profile_worker.FACET_VERSION,
            "lexicon_version": 5,
            "input_digest": profile_worker.build_digest(
                inputs, AS_OF, assistance="historic"
            ),
            "build_meta": {"skill_projection": 1, "model_signature": "historic"},
        }
        worker = profile_worker.ProfileWorker(MagicMock(), "replay")
        with (
            patch.object(profile_worker, "_lock_profile", return_value=profile),
            patch.object(profile_worker, "freeze_inputs", return_value=inputs),
            patch.object(profile_worker, "current_lexicon_version", return_value=5),
            patch.object(profile_worker, "database_now", return_value=AS_OF),
            patch.object(
                worker, "_generate", side_effect=AssertionError("unexpected generation")
            ),
            patch.object(
                worker, "_write", side_effect=AssertionError("unexpected publication")
            ),
        ):
            self.assertEqual(worker.refresh_skills(19), "reused")
            inputs["sources"] = [{"resume_id": 11, "revision": 5}]
            self.assertEqual(worker.refresh_skills(19), "skipped")
        with self.assertRaises(ValueError):
            profile_worker.ProfileWorker(
                MagicMock(), "replay", assistance=Mock(signature=Mock(return_value={}))
            ).refresh_skills(19)

    def test_an_existing_concept_covers_only_itself(self):
        facts = {
            WORK: [
                row(
                    4,
                    work_content="使用 Python 开发。本人熟练使用 Excel 18个月，精通 SQL。团队使用 Java。未使用 MySQL。",
                )
            ],
            PROJECT: [row(5, project_achievements="本人使用 Git 2年。团队使用 Java。")],
        }
        existing = {
            "catalog": "skill",
            "relation": "practiced_skill",
            "conceptCode": "PY",
            "name": "Python",
        }
        knowledge = {
            "archived_semantics": {f"1/{WORK}/4": [existing], f"1/{PROJECT}/5": []}
        }
        frozen = {
            "facts": facts,
            "knowledge": knowledge,
            "primary_resume_id": 1,
            "skill_fragments": compile_fields(facts, {}),
        }
        with patch(
            "app.services.knowledge.fragments.extract_mentions",
            side_effect=AssertionError("unexpected rescanning"),
        ):
            skills = {
                name: (grade, quote)
                for _, _, name, quote, _, grade in skill_mentions(frozen)
            }
        self.assertIn("Python", skills)
        self.assertIn("Git", skills)
        self.assertEqual(skills["Excel"][0], 3)
        self.assertEqual(skills["SQL"][0], 4)
        self.assertIn("Excel 18个月", skills["Excel"][1])
        self.assertNotIn("Java", skills)
        self.assertNotIn("MySQL", skills)

    def test_practice_and_declared_skill_thresholds_reach_comparator(self):
        groups, _, _ = portrait(
            {
                WORK: [
                    row(
                        2,
                        work_content="本人熟练使用 Excel 18个月，精通 Python。掌握 SQL。团队使用 Java。",
                    )
                ]
            }
        )
        by_name = {item.label: item for item in groups["skill"]}
        self.assertEqual(by_name["Excel"].basis, "skill_practice")
        self.assertEqual(fields(by_name["Excel"])["months"], "18 个月")
        self.assertEqual(fields(by_name["Excel"])["level"], "熟练")
        self.assertEqual(fields(by_name["Python"]), {"level": "精通"})
        self.assertEqual(fields(by_name["SQL"]), {"level": "掌握"})
        self.assertNotIn("Java", by_name)
        criterion = Criterion(
            "熟练 Excel 18个月", True, "Excel", "tool", level=3, months_threshold=18
        )
        self.assertEqual(_skill(criterion, groups["skill"])[0], "supported")
        self.assertEqual(
            _skill(
                Criterion("精通 Excel", True, "Excel", "tool", level=4), groups["skill"]
            )[0],
            "gap",
        )

    def test_thresholds_persist_in_same_edition_as_recommendation_features(self):
        frozen = {
            "primary_resume_id": 1,
            "facts": {
                WORK: [
                    row(
                        2,
                        company_name="测试公司",
                        work_content="本人熟练使用 Excel 18个月。精通 Python。",
                    )
                ]
            },
            "knowledge": {},
            "sources": [{"resume_id": 1, "revision": 1}],
        }
        dims = generate_dimensions(frozen, AS_OF)
        summary = summarize(frozen, dims, AS_OF)
        occupation = occupational_facts(frozen, dims, AS_OF).model_dump(
            mode="json", by_alias=True, exclude_none=True
        )
        signals = list(
            projected_signals(frozen, summary, occupation, {}, dimensions=dims)
        )
        skills = {
            s["details_json"]["value"]: s["details_json"]
            for s, _ in signals
            if s["signal_type"] == "facet_fact" and s.get("catalog_type") == "skill"
        }
        self.assertEqual(skills["Excel"]["relationship"], "practiced_skill")
        self.assertEqual(skills["Excel"]["monthsDisclosed"], 18)
        self.assertEqual(skills["Excel"]["proficiencyCode"], 3)
        self.assertEqual(skills["Python"]["relationship"], "self_reported_skill")
        self.assertEqual(skills["Python"]["proficiencyCode"], 4)
        features = next(
            s["details_json"]["features"]
            for s, _ in signals
            if s["signal_type"] == "match_input"
        )
        items = next(g["items"] for g in features if g["key"] == "skill")
        self.assertEqual(
            {
                i["label"]: next(f["value"] for f in i["fields"] if f["key"] == "level")
                for i in items
            },
            {"Excel": "熟练", "Python": "精通"},
        )

    def test_disclosures_do_not_cross_records_or_conflicting_levels(self):
        groups, _, _ = portrait(
            {
                WORK: [
                    row(1, work_content="本人使用 Python 3年。精通 SQL，了解 SQL。")
                ],
                "resume_self_evaluation": [row(2, strengths="精通 Python。")],
                PROJECT: [
                    row(
                        3,
                        resume_id=2,
                        supplement_id=99,
                        project_content="本人精通 Excel 5年。",
                    )
                ],
            }
        )
        skills = groups["skill"]
        self.assertNotEqual(
            _skill(
                Criterion("精通 Python 3年", True, "Python", "skill", level=4, years=3),
                skills,
            )[0],
            "supported",
        )
        for name in ("SQL", "Excel"):
            feature = next(i for i in skills if i.label == name)
            self.assertNotIn("level", fields(feature))
            self.assertNotIn("years", fields(feature))

    def test_compound_conditions_have_local_levels_and_keep_operator(self):
        inputs = job_inputs("要求精通 Python 或熟练使用 Excel；掌握 SQL 优先")
        records = validated_conditions(inputs, '{"conditions":[]}')
        alternatives = next(i for i in records if i.get("rule"))
        self.assertEqual(
            (alternatives["tier"], alternatives["rule"]["operator"]), ("hard", "any")
        )
        self.assertEqual(
            [
                (t["label"], t.get("min_proficiency_code"))
                for t in alternatives["rule"]["terms"]
            ],
            [("Python", 4), ("Excel", 3)],
        )
        self.assertEqual(
            [
                (i["label"], i["tier"], i.get("min_proficiency_code"))
                for i in records
                if not i.get("rule")
            ],
            [("SQL", "preferred", 2)],
        )
        self.assertEqual(skill_thresholds("SQL", ["精通Python，使用SQL"]), {})
        self.assertEqual(skill_thresholds("SQL", ["精通 SQL", "了解 SQL"]), {})
        self.assertEqual(
            skill_thresholds("Word", ["精通 Excel，熟悉 Word"]),
            {"min_proficiency_code": 2},
        )
        terms, op = typed_qualification("精通 Python 且有3年相关经验", "")
        self.assertEqual(
            (
                op,
                terms[0]["label"],
                terms[0]["min_proficiency_code"],
                terms[0]["min_value"],
            ),
            ("all", "Python", 4, 3),
        )

    def test_source_replay_protects_adjustments_reviews_and_hard_gate_count(self):
        automated = {
            "kind": "skill",
            "label": "精通 Python、熟练 Excel",
            "tier": "preferred",
            "evidence": [{"quote": "精通 Python、熟练 Excel"}],
        }
        untouched = [
            automated | {"adjustment": {"operation": "calibrated"}},
            automated | {"enabled": False},
            automated | {"term_id": "17"},
            automated | {"tier": "hard"},
            automated | {"label": "Python", "min_proficiency_code": 2},
        ]
        baseline = deepcopy(untouched)
        align_skill_requirements([automated, *untouched], {"17"})
        self.assertEqual(untouched, baseline)
        self.assertEqual(automated["tier"], "preferred")
        self.assertEqual(automated["rule"]["operator"], "all")
        self.assertEqual(
            [m["min_proficiency_code"] for m in automated["rule"]["terms"]], [4, 3]
        )
        previous = deepcopy(automated)
        align_skill_requirements([automated])
        self.assertEqual(previous, automated)

    def test_remove_only_fully_covered_skill_lists_from_model_request(self):
        complete = job_inputs("精通 Python、熟练使用 Excel，掌握 SQL")
        self.assertFalse(
            any(json.loads(complete.model_text(unresolved_only=True)).values())
        )
        service = JobPortraitWorker(
            Mock(),
            Mock(),
            generate=Mock(side_effect=AssertionError("unexpected model call")),
        )
        self.assertEqual(
            service._infer(complete, "unused", 0),
            validated_conditions(complete, '{"conditions":[]}'),
        )
        incomplete = job_inputs("精通 Python、熟练使用 Excel，具备跨地域项目管理经验")
        self.assertIn("跨地域项目管理", incomplete.model_text(unresolved_only=True))
