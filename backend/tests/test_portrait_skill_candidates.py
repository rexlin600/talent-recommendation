"""The extraction keeps provenance and review edits across future publications."""

import os
import unittest
from uuid import uuid4

from sqlalchemy import text

from app.core.config import Settings
from app.core.database.engine import database_engine
from app.dao.knowledge.catalog import current_lexicon_version
from app.schemas.knowledge.skill_candidates import SkillDecision
from app.services.knowledge.skill_candidates import (
    Observation,
    publish_skill_candidates,
)
from app.services.knowledge.skill_review import decide_skill
from app.services.knowledge.skill_terms import extract_skill_terms


class SkillExtractionTests(unittest.TestCase):
    def test_atomic_names_preserve_technical_punctuation_and_chinese_words(self):
        def names(source):
            return [(t.label, t.kind) for t in extract_skill_terms(source)]

        self.assertEqual(
            names("熟练掌握 HTML、CSS、JavaScript等"),
            [("HTML", "skill"), ("CSS", "skill"), ("JavaScript", "skill")],
        )
        self.assertEqual(
            names("熟练使用 ES6+ 进行开发，使用 WMS"),
            [("ES6+", "skill"), ("WMS", "tool")],
        )
        self.assertEqual(names("A/B测试"), [("A/B测试", "method")])
        self.assertEqual(
            names("3年以上软件测试经验")[-1], ("软件测试经验", "experience")
        )
        self.assertEqual(names("需自备车辆"), [("自备车辆", "condition")])
        self.assertEqual(names("1.费用审核"), [("费用审核", "skill")])
        self.assertEqual(names("需求沟通"), [("需求沟通", "skill")])

    def test_rejects_narrative_fragments_and_unrequired_skills(self):
        for source in (
            "包括不仅限于车辆管理",
            "与每月盘点",
            "针对资产运营",
            "工作实践中不断总结经验",
            "流程",
            "无需使用Python",
            "素材审核等宣传整体策划控制",
            "家装设计工装设计软装设计",
        ):
            with self.subTest(source=source):
                self.assertFalse(
                    extract_skill_terms(source, declared=True, kind="skill")
                )


@unittest.skipUnless(
    os.getenv("RESUME_WORKFLOW_TEST_URL"), "Requires isolated migrated MySQL"
)
class SkillPublicationMySQLTests(unittest.TestCase):
    def setUp(self):
        cfg = Settings(database_url=os.environ["RESUME_WORKFLOW_TEST_URL"])
        self.assertNotEqual(
            cfg.require_database_url().database,
            Settings().require_database_url().database,
        )
        self.engine = database_engine(cfg)
        self.addCleanup(self.engine.dispose)
        self.c = self.enterContext(self.engine.connect())
        self.name = "Candidate-" + uuid4().hex[:16]
        self.owner = uuid4().int % (2**56)
        self.actor = "test-skill-publication"

    def publish(self, subject, label=None):
        observations = (
            [Observation(label, "TOOL", "test.source", "使用 " + label)]
            if label
            else []
        )
        publish_skill_candidates(self.c, subject, self.owner, observations, self.actor)

    def reference(self, name):
        return self.c.execute(
            text("SELECT concept_code FROM kb_skill WHERE concept_name=:name"),
            {"name": name},
        ).scalar()

    def test_same_candidate_is_one_reviewable_term_with_two_witnesses(self):
        self.publish("job", self.name)
        code = self.reference(self.name)
        self.publish("talent", self.name)
        self.publish("job", self.name)
        self.assertEqual(
            self.c.execute(
                text(
                    "SELECT count(*) FROM audit_kb_mapping_occurrence WHERE path=CONCAT('mention.',:code) AND is_active=1"
                ),
                {"code": code},
            ).scalar(),
            2,
        )
        self.publish("job")
        self.assertEqual(self.reference(self.name), code)
        self.publish("talent")
        self.assertIsNone(self.reference(self.name))

    def test_review_merge_and_republication_preserve_global_decisions(self):
        before = current_lexicon_version(self.c)
        self.publish("job", self.name)
        self.assertEqual(current_lexicon_version(self.c), before)
        target = self.reference(self.name)
        self.assertEqual(
            decide_skill(
                self.c, target, SkillDecision(action="approve"), self.actor
            ).state,
            1,
        )
        self.assertEqual(current_lexicon_version(self.c), before + 1)
        alias = self.name + " alias"
        self.publish("job", alias)
        draft = self.reference(alias)
        self.assertEqual(
            decide_skill(
                self.c,
                draft,
                SkillDecision(action="merge", target_code=target),
                self.actor,
            ).target_code,
            target,
        )
        self.publish("job", alias)
        self.assertEqual(
            self.c.execute(
                text(
                    "SELECT reference FROM audit_kb_mapping_occurrence WHERE is_active AND path LIKE 'mention.%' AND subject_type='job' AND subject_id=:owner"
                ),
                {"owner": self.owner},
            ).scalar(),
            target,
        )
        self.assertEqual(current_lexicon_version(self.c), before + 2)
        other = self.name + " rejected"
        self.publish("job", other)
        rejected = self.reference(other)
        decide_skill(self.c, rejected, SkillDecision(action="reject"), self.actor)
        self.assertEqual(current_lexicon_version(self.c), before + 2)
        self.publish("job")
        self.publish("job", other)
        self.assertEqual(
            self.c.execute(
                text("SELECT state FROM kb_skill WHERE concept_code=:code"),
                {"code": rejected},
            ).scalar(),
            2,
        )

    def test_approval_republishes_job_binding_and_talent_practice(self):
        from app.dao.job.portrait import JobPortraitDAO
        from app.dao.job.published import read_job_requirements
        from tests.test_recommendation_windows import RecommendationWindowMySQLTests

        desk = RecommendationWindowMySQLTests(
            "test_live_page_recalculates_caps_and_fills_matches_only_for_this_job"
        )
        desk.setUp()
        self.addCleanup(desk.doCleanups)
        # The fixture normally seeds approved tools. Use this new spelling in
        # the actual work responsibilities and in an original job condition.
        self.assertIsNone(self.reference("Figma"))
        desk.names[0] = "Figma"
        person = desk.applicant()
        job = desk.job()

        # Published mentions have no source_resume_id. Clear them with the
        # fixture so the next run can observe a genuinely new candidate.
        def remove_mentions():
            with desk.engine.begin() as conn:
                conn.execute(
                    text("""
                        DELETE FROM audit_kb_mapping_occurrence
                        WHERE (subject_type='job' AND subject_id=:job)
                           OR (subject_type='talent' AND subject_id=:person)
                    """),
                    {"job": job, "person": person},
                )

        self.addCleanup(remove_mentions)
        profile, _, snapshot = desk.jobs[job]
        token = uuid4().hex
        with desk.engine.begin() as conn:
            conn.execute(
                text("UPDATE parse_snapshot SET input_text=:q WHERE id=:i"),
                {"q": "必须掌握 Figma", "i": snapshot},
            )
            evidence = {
                "source_table": "parse_snapshot",
                "source_id": str(snapshot),
                "field": "input_text",
                "quote": "必须掌握 Figma",
            }
            JobPortraitDAO(conn)._publish_conditions(
                profile,
                job,
                token,
                [
                    {
                        "kind": "tool",
                        "label": "Figma",
                        "tier": "hard",
                        "basis": "explicit",
                        "priority": 3,
                        "evidence": [evidence],
                    }
                ],
                self.actor,
            )
            conn.execute(
                text("UPDATE job_portrait SET change_token=:t WHERE id=:i"),
                {"t": token, "i": profile},
            )
            code = conn.scalar(
                text(
                    "SELECT concept_code FROM kb_skill WHERE concept_name='Figma' AND state=3"
                )
            )
            self.assertIsNotNone(code)
            desk.codes.append(code)
            self.assertEqual(
                conn.scalar(
                    text(
                        "SELECT COUNT(*) FROM audit_kb_mapping_occurrence WHERE path=CONCAT('mention.',:c) AND is_active=1"
                    ),
                    {"c": code},
                ),
                2,
            )
        response = desk.client.post(
            f"/v1/knowledge/skill-candidates/{code}/decisions",
            json={"action": "approve"},
        )
        result = desk.envelope(response)
        self.assertEqual((result["jobsUpdated"], result["talentsQueued"]), (1, 1))
        desk.publish(person)
        with desk.engine.connect() as conn:
            _, requirements = read_job_requirements(conn, job)
            self.assertTrue(any(r.get("concept_ref") == code for r in requirements))
            signals = conn.execute(
                text("""
                SELECT s.facet_code, s.details_json->>'$.relationship'
                FROM talent_portrait_signal s JOIN talent_portrait p
                  ON p.id=s.profile_id AND s.profile_version=p.profile_version
                WHERE p.talent_id=:owner AND s.concept_code=:code AND s.signal_type='facet_fact'
            """),
                {"owner": person, "code": code},
            ).all()
            self.assertIn(("SKILL.TOOL", "practiced_skill"), signals)

        def reviewed_sources():
            payload = desk.envelope(
                desk.client.get(
                    "/v1/knowledge/skill-candidates", params={"q": "Figma", "state": 1}
                )
            )
            return next(row for row in payload["list"] if row["code"] == code)

        before = reviewed_sources()
        self.assertEqual((before["jobCount"], before["talentCount"]), (1, 1))
        with desk.engine.begin() as conn:
            conn.execute(
                text(
                    "UPDATE resume_archive_state SET revision=revision+1 WHERE resume_id=:id"
                ),
                {"id": desk.owners[person]},
            )
        stale = reviewed_sources()
        self.assertEqual((stale["jobCount"], stale["talentCount"]), (1, 0))
        self.assertEqual({item["subjectType"] for item in stale["sources"]}, {"job"})
        with desk.engine.begin() as conn:
            conn.execute(
                text("UPDATE job_basic SET status=4 WHERE job_id=:id"), {"id": job}
            )
        self.assertEqual(reviewed_sources()["sources"], [])
