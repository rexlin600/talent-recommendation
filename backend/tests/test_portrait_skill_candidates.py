"""The extraction keeps provenance and review edits across future publications."""

import os
import unittest
from types import SimpleNamespace
from uuid import uuid4

from sqlalchemy import text

from app.common.util.knowledge_code import concept_code
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.dao.knowledge.catalog import current_lexicon_version
from app.models.knowledge import CATALOGS
from app.schemas.knowledge.skill_candidates import (
    BatchSkillDecision,
    SkillCandidateQuery,
    SkillDecision,
)
from app.services.knowledge.service import KnowledgeService
from app.services.knowledge.skill_candidates import (
    Observation,
    publish_skill_candidates,
)
from app.services.knowledge.skill_review import decide_skill, skill_candidates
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

    def test_only_the_tool_name_is_published(self):
        self.publish("talent", "嗯嗯")
        self.assertIsNone(self.reference("嗯嗯"))
        original = "那个" + self.name + "呀"
        self.publish("talent", original)
        self.assertIsNotNone(self.reference(self.name))
        self.assertIsNone(self.reference(original))

    def test_unlinked_pending_term_can_be_reviewed_without_propagating_to_profiles(self):
        label = "无来源技能候选" + uuid4().hex[:10]
        code = concept_code("skill", label)
        kb = CATALOGS["skill"].table
        self.c.execute(kb.insert().values(
            concept_code=code, concept_name=label, skill_kind="METHOD", state=3,
            origin=3, created_by=self.actor, updated_by=self.actor,
        ))
        query = SkillCandidateQuery(code=code, includeUnlinked=True)
        page = skill_candidates(self.c, query)
        self.assertEqual(page.total, 1)
        self.assertEqual(page.items[0].sources, [])
        self.assertEqual(skill_candidates(self.c, SkillCandidateQuery(code=code)).total, 0)
        receipt = decide_skill(self.c, code, SkillDecision(action="approve"), self.actor)
        self.assertEqual((receipt.state, receipt.jobs_updated, receipt.talents_queued), (1, 0, 0))
        self.assertEqual(skill_candidates(self.c, query).total, 0)

    def test_batch_only_accepts_explicit_pending_codes_and_preserves_conflicts(self):
        kb = CATALOGS["skill"].table
        labels = [f"批量审核测试{uuid4().hex[:12]}" for _ in range(3)]
        codes = [concept_code("skill", label) for label in labels]
        self.c.execute(kb.insert(), [
            {"concept_code": code, "concept_name": label, "skill_kind": "METHOD",
             "state": state, "origin": 3, "created_by": self.actor, "updated_by": self.actor}
            for code, label, state in zip(codes, labels, (3, 1, 3), strict=True)
        ])
        self.c.commit()
        service = KnowledgeService(self.engine, None, SimpleNamespace(actor=self.actor))
        body = BatchSkillDecision(codes=codes[:2], action="reject")
        result = service.review_skill_batch(body)
        self.assertEqual(result.applied, 1)
        self.assertEqual([conflict.code for conflict in result.conflicts], [codes[1]])
        states = dict(self.c.execute(
            kb.select().with_only_columns(kb.c.concept_code, kb.c.state).where(kb.c.concept_code.in_(codes))
        ).tuples().all())
        self.assertEqual([states[code] for code in codes], [2, 1, 3])
        retried = service.review_skill_batch(body)
        self.assertEqual(retried.applied, 0)

    def test_same_candidate_is_one_reviewable_term_with_two_witnesses(self):
        self.publish("job", self.name)
        code = self.reference(self.name)
        self.publish("talent", self.name)
        self.publish("job", self.name)
        self.assertEqual(
            self.c.execute(
                text(
                    "SELECT count(*) FROM ops_kb_mapping_occurrence WHERE path=CONCAT('mention.',:code) AND is_active=1"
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
                    "SELECT status, reference FROM ops_kb_mapping_occurrence WHERE is_active AND path LIKE 'mention.%' AND subject_type='job' AND subject_id=:owner"
                ),
                {"owner": self.owner},
            ).one(),
            ("pending", None),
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

    def test_approval_keeps_sources_pending_until_explicit_versioned_binding(self):
        from app.dao.job.portrait import JobPortraitDAO
        from app.dao.job.published import read_job_requirements
        from tests.test_recommendation_windows import RecommendationWindowMySQLTests

        desk = RecommendationWindowMySQLTests(
            "test_live_page_recalculates_caps_and_fills_matches_only_for_this_job"
        )
        desk.setUp()
        desk.client.app.state.resume_service.archive = desk.archive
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
                        DELETE FROM ops_kb_mapping_occurrence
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
                        "SELECT COUNT(*) FROM ops_kb_mapping_occurrence WHERE path=CONCAT('mention.',:c) AND is_active=1"
                    ),
                    {"c": code},
                ),
                2,
            )
        # Current drafts have a worker. Only an explicit catalog decision
        # removes them from that path without settling the occurrences.
        for status, count in (("pending", 2), ("manual", 0)):
            page = desk.envelope(desk.client.get(
                "/v1/knowledge/operations/sources",
                params={"catalog": "skill", "status": status, "candidateReference": code},
            ))
            self.assertEqual(page["total"], count)
        common_filters = {"catalog": "skill", "state": 3, "reference": code, "origin": 3}
        evidence_page = desk.envelope(desk.client.get(
            "/v1/knowledge/management/directory",
            params={**common_filters, "evidence": "present"},
        ))
        self.assertEqual([r["reference"] for r in evidence_page["list"]], [code])
        self.assertEqual(desk.envelope(desk.client.get(
            "/v1/knowledge/management/directory",
            params={**common_filters, "evidence": "missing"},
        ))["total"], 0)
        preview_path = "/v1/knowledge/management/candidates/batch-preview"
        filters = {"origin": 3, "reference": code}
        preview_base = {"catalog": "skill", "state": 3, "action": "approve"}
        for evidence, expected in (("missing", 0), ("present", 1)):
            scope = desk.envelope(desk.client.post(preview_path, json={
                **preview_base, "filters": {**filters, "evidence": evidence},
            }))
            self.assertEqual(scope["total"], expected)
        result = desk.envelope(desk.client.post(
            "/v1/knowledge/management/candidates/batch-decisions",
            json={"action": "approve", "catalog": "skill", "token": scope["token"]},
        ))
        self.assertEqual((result["applied"], result["skipped"]), (1, 0))
        with desk.engine.connect() as conn:
            _, requirements = read_job_requirements(conn, job)
            self.assertFalse(any(r.get("concept_ref") == code for r in requirements))
            before_sources = conn.execute(text(
                "SELECT status, reference FROM ops_kb_mapping_occurrence "
                "WHERE path=CONCAT('mention.',:code) AND is_active=1"
            ), {"code": code}).all()
            self.assertEqual(before_sources, [("pending", None), ("pending", None)])

        page = desk.envelope(desk.client.get(
            "/v1/knowledge/operations/sources",
            params={
                "catalog": "skill", "status": "manual", "subjectType": "job",
                "candidateReference": code,
            },
        ))
        self.assertEqual(page["total"], 1)
        item = page["list"][0]
        self.assertEqual(item["sourceVersion"], token)
        body = {
            "requestKey": str(uuid4()), "action": "bind", "catalog": "skill",
            "items": [{k: item[k] for k in ("id", "revision", "sense", "sourceVersion")}],
            "targetReference": code, "reason": "仅审核此岗位画像技能来源", "selectedOnly": True,
        }
        stale_body = {
            **body, "items": [{**body["items"][0], "sourceVersion": uuid4().hex}]
        }
        self.assertEqual(desk.client.post(
            "/v1/knowledge/operations/mappings/decisions", json=stale_body
        ).status_code, 409)
        self.assertEqual(desk.envelope(desk.client.post(
            "/v1/knowledge/operations/mappings/decisions", json=body
        ))["applied"], 1)
        with desk.engine.connect() as conn:
            applied = dict(conn.execute(text(
                "SELECT subject_type, status FROM ops_kb_mapping_occurrence "
                "WHERE path=CONCAT('mention.',:code) AND is_active=1"
            ), {"code": code}).all())
            self.assertEqual(applied, {"job": "mapped", "talent": "pending"})

        def reviewed_sources():
            payload = desk.envelope(
                desk.client.get(
                    "/v1/knowledge/operations/skill-candidates", params={"q": "Figma", "state": 1}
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
            conn.execute(text("UPDATE job SET status=4 WHERE id=:id"), {"id": job})
        self.assertEqual(reviewed_sources()["sources"], [])
