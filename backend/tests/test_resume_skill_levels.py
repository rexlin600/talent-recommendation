import json
import unittest

from sqlalchemy import create_engine

from app.common.util.resume_skill_levels import (
    matched_skill_disclosures,
    restore_skill_levels,
)
from app.dao.talent.profile import _freeze_skill_disclosures
from app.schemas.resume.profile import ResumeProfile, Skill
from app.schemas.resume.response import EvidenceItem


def profile(*names):
    return ResumeProfile(
        skills=[Skill(skill_type=2, skill_name=name) for name in names]
    )


def proof(index, quote):
    return EvidenceItem(
        field=f"skills.{index}.skillName", quote=quote, location="第 2 页"
    )


class SkillDisclosureTests(unittest.TestCase):
    def test_applied_task_only_and_later_manual_edits_revoke_snapshot_grading(self):
        line = "熟练 Excel、Word"
        snapshot = {
            "profile": {
                "skills": [s.model_dump() for s in profile("Excel", "Word").skills]
            },
            "evidence": [proof(i, line).model_dump() for i in range(2)],
        }
        rows = [
            s | {"id": i + 100, "sort_no": i, "resume_id": 1}
            for i, s in enumerate(snapshot["profile"]["skills"])
        ]
        other = rows[0] | {"id": 200, "resume_id": 2}
        engine = create_engine("sqlite://")
        with engine.begin() as conn:
            for ddl in (
                "CREATE TABLE resume (id INT, is_deleted INT)",
                "CREATE TABLE resume_archive_state (resume_id INT, confirmed_at DATETIME, profile_parse_task_id INT)",
                (
                    "CREATE TABLE parse_snapshot (id INT, finished_at DATETIME, instance_id INT, "
                    "batch_type INT, status INT, is_deleted INT, has_result INT, parsed_json JSON, raw_text TEXT)"
                ),
                "CREATE TABLE resume_skill (id INT, resume_id INT, updated_at DATETIME, is_deleted INT)",
            ):
                conn.exec_driver_sql(ddl)
            conn.exec_driver_sql("INSERT INTO resume VALUES (1,0)")
            conn.exec_driver_sql(
                "INSERT INTO resume_archive_state VALUES (1,'2026-02-10',49)"
            )
            conn.exec_driver_sql(
                "INSERT INTO resume_skill VALUES (100,1,'2026-02-09',0),(101,1,'2026-02-09',0)"
            )
            for task, end in ((49, "2026-02-10"), (51, "2026-02-11")):
                conn.exec_driver_sql(
                    "INSERT INTO parse_snapshot VALUES (?,?,1,1,3,0,1,?,?)",
                    (task, end, json.dumps(snapshot), line),
                )

            def frozen():
                fresh = [dict(row) for row in [*rows, other]]
                _freeze_skill_disclosures(conn, 1, fresh)
                return [r.get("disclosed_skill") for r in fresh]

            before = frozen()
            self.assertEqual(
                [(49, 3, line), (49, 3, line)],
                [(x["parse_task_id"], x["level"], x["quote"]) for x in before[:2]],
            )
            self.assertIsNone(before[2])
            conn.exec_driver_sql(
                "UPDATE resume_archive_state SET profile_parse_task_id=51"
            )
            self.assertEqual(frozen(), [None] * 3)

            # The applied skill from attempt 52 landed after both existing rows.
            # Attempt 53 fills education only; it cannot replace their provenance.
            extra = profile("AutoCAD").skills[0].model_dump()
            rows.append(extra | {"id": 102, "sort_no": 2, "resume_id": 1})
            conn.exec_driver_sql(
                "INSERT INTO resume_skill VALUES (102,1,'2026-02-12',0)"
            )
            for task, skills, quote, source, previous in (
                (
                    52,
                    [extra],
                    "精通 AutoCAD",
                    {"skills.0.skillName": "skills.2.skillName"},
                    "49",
                ),
                (
                    53,
                    [],
                    "示范大学",
                    {"education.0.schoolName": "education.0.schoolName"},
                    "52",
                ),
            ):
                data = {
                    "profile": {"skills": skills},
                    "evidence": [proof(0, quote).model_dump()] if skills else [],
                    "backfill": {
                        "filled": list(source.values()),
                        "conflicts": [],
                        "paths": source,
                        "previousProfileTaskId": previous,
                    },
                }
                conn.exec_driver_sql(
                    "INSERT INTO parse_snapshot VALUES (?,'2026-02-13',1,1,3,0,1,?,?)",
                    (task, json.dumps(data), quote),
                )
            conn.exec_driver_sql(
                "UPDATE resume_archive_state SET profile_parse_task_id=53"
            )
            restored = frozen()
            self.assertEqual(
                [(x["parse_task_id"], x["level"]) for x in restored[:3]],
                [(49, 3), (49, 3), (52, 4)],
            )
            self.assertIsNone(restored[3])
            conn.exec_driver_sql(
                "UPDATE resume_skill SET updated_at='2026-02-14' WHERE id=102"
            )
            self.assertIsNone(frozen()[2])
            rows.pop()
            conn.exec_driver_sql(
                "UPDATE resume_archive_state SET profile_parse_task_id=49"
            )
            conn.exec_driver_sql(
                "UPDATE resume_skill SET updated_at='2026-02-12' WHERE id=101"
            )
            self.assertEqual(frozen(), [None] * 3)

    def test_changed_order_record_level_or_entity_cannot_use_old_skill_evidence(self):
        line = "熟练 Excel、Word"
        skills = [s.model_dump() for s in profile("Excel", "Word").skills]
        rows = [s | {"id": i + 1, "sort_no": i} for i, s in enumerate(skills)]
        evidence = [proof(i, line).model_dump() for i in range(2)]
        self.assertEqual(
            len(matched_skill_disclosures(rows, skills, evidence, line)), 2
        )
        for changed in (
            rows[::-1],
            rows[:1],
            [rows[0] | {"sort_no": 3}, rows[1]],
            [rows[0] | {"proficiency_code": 1}, rows[1]],
            [rows[0] | {"concept_code": "DIFFERENT"}, rows[1]],
        ):
            self.assertEqual(
                matched_skill_disclosures(changed, skills, evidence, line), {}
            )

    def test_enumerated_tools_get_individual_grade_evidence_and_keep_input_unchanged(
        self,
    ):
        source = "办公技能：熟练掌握 Excel、Word、PPT、PS 等办公软件"
        before = profile("Excel", "Word", "PPT", "PS", "Excel VBA")
        evidence = [proof(i, source) for i in range(5)]
        after, mapped = restore_skill_levels(before, evidence, source)
        self.assertEqual([3, 3, 3, 3, 0], [s.proficiency_code for s in after.skills])
        self.assertEqual([0] * 5, [s.proficiency_code for s in before.skills])
        self.assertEqual(
            [f"skills.{i}.proficiencyCode" for i in range(4)],
            [e.field for e in mapped[5:]],
        )
        self.assertTrue(
            all(e.quote == source and e.location == "第 2 页" for e in mapped[5:])
        )

    def test_separate_clauses_different_grades_and_comma_list(self):
        source = "熟练 Excel，Word，了解 PPT；PS：精通"
        names = ("Excel", "Word", "PPT", "PS")
        evidence = [
            proof(i, "熟练 Excel，Word，了解 PPT" if i < 3 else "PS：精通")
            for i in range(4)
        ]
        after, _ = restore_skill_levels(profile(*names), evidence, source)
        self.assertEqual([3, 3, 1, 4], [s.proficiency_code for s in after.skills])

    def test_partial_quote_cannot_remove_negation_requirements_or_third_party(self):
        for raw in (
            "不熟练 Excel",
            "招聘要求：熟练 Excel",
            "招聘岗位要求：\n熟练 Excel",
            "同事熟练 Excel",
            "希望熟练 Excel",
            "未掌握 Excel",
            "掌握 Excel VBA",
            "要求熟练 Excel，掌握 Word",
            "不可认为我熟练 Excel",
        ):
            with self.subTest(raw=raw):
                quote = "掌握 Excel" if "掌握 Excel" in raw else "熟练 Excel"
                before = profile("Excel", "Word")
                after, e = restore_skill_levels(before, [proof(0, quote)], raw)
                self.assertIs(before, after)
                self.assertEqual(1, len(e))

    def test_bound_field_real_source_unknown_conflict_and_existing_grade(self):
        raw = "熟练 Excel；精通 Excel；了解 PPT"
        before = profile("Excel", "PPT", "PS", "Word")
        before.skills[-1].proficiency_code = 4
        evidence = [
            proof(0, "熟练 Excel"),
            proof(0, "精通 Excel"),
            proof(1, "熟练 Excel"),
            proof(2, "熟练 PS"),
            proof(3, "熟练 Word"),
            proof(99, "了解 PPT"),
            EvidenceItem(field="skills.1.skillType", quote="了解 PPT"),
        ]
        after, entries = restore_skill_levels(before, evidence, raw + "；熟练 Word")
        self.assertIs(after, before)
        self.assertEqual(evidence, entries)

    def test_blank_explicit_grade_is_not_inferred_from_skill_name_alone(self):
        before = profile("Excel")
        recovered, entries = restore_skill_levels(
            before, [proof(0, "Excel")], "熟练 Excel"
        )
        self.assertIs(recovered, before)
        self.assertEqual(1, len(entries))

    def test_existing_field_evidence_and_duplicate_skill_names_remain_unchanged(self):
        source = "熟练 Excel、Word"
        before = profile("Excel", "Word", "Word")
        entries = [
            *[proof(i, source) for i in range(3)],
            EvidenceItem(field="skills.0.proficiencyCode", quote="未提供熟练度"),
        ]
        after, result = restore_skill_levels(before, entries, source)
        self.assertIs(before, after)
        self.assertEqual(entries, result)
