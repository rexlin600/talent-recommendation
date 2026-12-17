"""Service boundary tests for V4 publication; only disposable fixtures are changed."""

import os
import unittest
from datetime import date
from uuid import uuid4

from pydantic import ValidationError
from sqlalchemy import delete, select, update

from app.common.util.search_document import Redactor
from app.exception.errors import BusinessError
from app.models.job import job_portrait_requirement as requirements
from app.models.job import job_recommend_policy as policies
from app.models.talent import talent_fact_review as reviews
from app.schemas.job.scoring import (
    ConditionRuleSpec,
    ConfirmMigration,
    UpdateScorePolicy,
)
from app.schemas.talent.fact_review import FactReviewAction
from app.services.job.portrait.scoring import score_policy
from app.services.job.search.documents import job_document
from app.services.job.service import JobService
from app.services.recommendation.plan import valid_plan
from app.services.talent.profile import fact_review
from app.services.talent.search.passages import passages
from tests import test_job_portrait as jobs
from tests import test_recommendation_windows as windows


class ProjectionTests(unittest.TestCase):
    def test_non_vectorizable_records_are_independent_and_redacted(self):
        work = {
            "resume_id": 7,
            "source_revision": 2,
            "id": 4,
            "work_content": "在华南铺设销售网点。电话13900000000。主导开店。",
            "credential_no": "PRIVATE",
        }
        source = {
            "resume_work_experience": [work],
            "resume_intent": [
                {
                    "id": 5,
                    "resume_id": 7,
                    "source_revision": 2,
                    "preference_note": "本人每月可接受出差三天。",
                }
            ],
        }
        data, stats = passages(source, Redactor([]))
        self.assertEqual({v["section"] for v in data}, {"work", "intent"})
        self.assertNotIn("PRIVATE", str(data))
        self.assertNotIn("13900000000", str(data))
        self.assertEqual(stats["work"]["covered"], 1)
        self.assertFalse(passages(source, Redactor([]), active=False)[0])
        before = data[0]["passage_id"]
        work["source_revision"] = 3
        self.assertNotEqual(passages(source, Redactor([]))[0][0]["passage_id"], before)

    def test_score_binding_with_groups_duplicates_and_semantic_change(self):
        def item(i, layer, label):
            return {
                "id": i,
                "kind": "other",
                "tier": layer,
                "label": label,
                "use_rank": True,
                "enabled": True,
            }

        rows = [item(1, "preferred", "渠道建设"), item(2, "tag", "实际驾驶")]
        p = score_policy(rows)
        self.assertEqual(
            (p["match_points"], p["preferred_points"], p["bonus_points"]), (70, 20, 10)
        )
        q = score_policy(rows, assignments={"1": 25, "2": 15}, match_points=60)
        previous = dict(policy_version=1, policy_mode="custom", **q)
        copies = [dict(rows[1], id=8), dict(rows[0], id=9)]
        active = score_policy(copies, previous)
        self.assertEqual(active["state"], "active")
        self.assertEqual(
            {i["requirement_id"]: i["points"] for i in active["items"]},
            {"8": 15, "9": 25},
        )
        self.assertEqual(
            score_policy(copies + [dict(copies[1], id=10)], previous)["state"],
            "pending",
        )
        self.assertEqual(
            score_policy([dict(rows[0], label="维护渠道"), rows[1]], previous)["state"],
            "pending",
        )
        self.assertEqual(score_policy([])["match_points"], 100)
        with self.assertRaises(ValidationError):
            ConditionRuleSpec(
                fact_code="EXP.EMPLOYMENT_HISTORY",
                part="direct_stores",
                operator="range",
                unit="day",
                minimum=3,
            )
        with self.assertRaises(ValidationError):
            ConditionRuleSpec(
                fact_code="CUSTOM.NEVER", part="unknown", operator="evidence"
            )


@unittest.skipUnless(
    os.environ.get("RESUME_WORKFLOW_TEST_URL"), "Needs isolated workflow DB"
)
class PublicationTests(unittest.TestCase):
    def source(self, cls):
        source = cls()
        self.addCleanup(source.doCleanups)
        source.setUp()
        return source

    def remove(self, engine, statement):
        with engine.begin() as conn:
            conn.execute(statement)

    def test_save_optimistic_request_and_read_side(self):
        f = self.source(jobs.JobPortraitMySQLTests)
        f.prepare_fact()
        f.enqueue()
        self.addCleanup(
            self.remove, f.engine, delete(policies).where(policies.c.job_id == f.job_id)
        )
        jobs.JobPortraitWorker(
            f.engine,
            f.settings,
            generate=lambda _m, _p, payload, _t: jobs._response(payload, tier="tag"),
        ).dispatch(1, job_id=f.job_id)
        service = JobService(f.engine, f.settings, intake=object())
        first = service.portrait(f.job_id)
        self.assertIsNotNone(first.score_policy)
        items = first.score_policy.items
        self.assertTrue(items)
        req = UpdateScorePolicy(
            expected_portrait_token=first.change_token,
            expected_policy_version=0,
            request_id=uuid4().hex,
            match_points=61,
            items=[
                {"requirement_id": i.requirement_id, "points": 39 if k == 0 else 0}
                for k, i in enumerate(items)
            ],
        )
        with f.engine.connect() as c:
            baseline = job_document(c, f.job_id, date.today())
        saved = service.save_score_policy(f.job_id, req)
        self.assertEqual(saved.score_policy.match_points, 61)
        self.assertEqual(
            service.save_score_policy(f.job_id, req).score_policy.version, 1
        )
        with self.assertRaises(BusinessError):
            service.save_score_policy(
                f.job_id, req.model_copy(update={"request_id": uuid4().hex})
            )
        with self.assertRaises(BusinessError):
            JobService(
                f.engine,
                f.settings.model_copy(update={"recommendation_score_actors": ""}),
                intake=object(),
            ).save_score_policy(f.job_id, req)
        with f.engine.connect() as c:
            updated = job_document(c, f.job_id, date.today())
        self.assertEqual(updated["policy_digest"], saved.score_policy.policy_digest)
        self.assertEqual(
            updated["execution_plan"]["plan_digest"],
            baseline["execution_plan"]["plan_digest"],
        )
        self.assertTrue(valid_plan(updated))
        updated["score_policy"]["match_points"] = 75
        self.assertFalse(valid_plan(updated))

    def test_review_replay_withdraw_and_do_not_resurrect(self):
        f = self.source(windows.RecommendationWindowMySQLTests)
        owner = f.applicant()
        self.addCleanup(
            self.remove, f.engine, delete(reviews).where(reviews.c.talent_id == owner)
        )
        with f.engine.begin() as conn:
            doc, evidence = fact_review._source(conn, [owner])[owner]
            excerpt = next(v for v in evidence.values() if "编制月报" in v["text"])
            proposals = [
                {"passage_id": excerpt["passage_id"], "description": "编制月报"}
            ]

            def propose(texts):
                return fact_review.propose(
                    conn,
                    doc,
                    texts,
                    actor=f.marker,
                    run_id=uuid4().hex,
                    producer="test",
                )

            self.assertEqual(
                propose([dict(proposals[0], description="符合岗位要求")]), 0
            )
            self.assertEqual(propose(proposals), 1)
            self.assertEqual(propose(proposals), 0)
            row = (
                conn.execute(select(reviews).where(reviews.c.talent_id == owner))
                .mappings()
                .one()
            )
        req = FactReviewAction(
            action="approve",
            expected_version=1,
            evidence_digest=row["source_digest"].hex(),
            request_id=uuid4().hex,
            reason="核实本人承担月报编制",
            value={"code": "EXP.EMPLOYMENT_HISTORY", "part": "activity", "version": 1},
        )
        with f.engine.begin() as conn:
            self.assertTrue(fact_review.decide(conn, row["id"], req, f.marker)[1])
            self.assertFalse(fact_review.decide(conn, row["id"], req, f.marker)[1])
            self.assertFalse(fact_review._source(conn, [owner]))
        f.publish(owner)
        with f.engine.begin() as conn:
            docs = fact_review.talent_documents(conn, [owner], date.today())
            projection = fact_review.project_many(conn, docs)[owner]
            self.assertEqual(
                projection["match_scopes"][0]["values"][0]["evidence_ref"],
                excerpt["passage_id"],
            )
            updated = (
                conn.execute(select(reviews).where(reviews.c.id == row["id"]))
                .mappings()
                .one()
            )
            self.assertEqual(updated["state"], "approved")
            self.assertEqual(
                updated["published_profile_version"], doc["profile_version"] + 1
            )
            revoke = FactReviewAction(
                action="revoke",
                expected_version=updated["row_version"],
                evidence_digest=req.evidence_digest,
                request_id=uuid4().hex,
                reason="撤回原有事实",
            )
            self.assertTrue(fact_review.decide(conn, row["id"], revoke, f.marker)[1])
        f.publish(owner)
        with f.engine.connect() as conn:
            docs = fact_review.talent_documents(conn, [owner], date.today())
            self.assertFalse(
                fact_review.project_many(conn, docs)[owner]["match_scopes"]
            )

    def test_legacy_hard_requirements_need_a_versioned_and_authorized_confirmation(
        self,
    ):
        f = self.source(windows.RecommendationWindowMySQLTests)
        job_id = f.job(manual_hard="不接受应届生")
        self.addCleanup(
            self.remove, f.engine, delete(policies).where(policies.c.job_id == job_id)
        )
        profile_id = f.jobs[job_id][0]
        # Simulate a publication made by the old compiler with the old gate flags.
        r = requirements.c
        with f.engine.begin() as c:
            c.execute(
                update(requirements)
                .where(
                    r.job_profile_id == profile_id,
                    r.kind.in_(["tool", "candidate_stage"]),
                )
                .values(
                    tier="hard", strength="MUST", use_gate=1, use_recall=0, use_rank=0
                )
            )
            old = job_document(c, job_id, date.today())
        self.assertEqual(old["policy_state"], "migration")
        self.assertFalse(valid_plan(old))
        service = f.job_service
        preview = service.portrait(job_id)
        review = preview.migration_review
        changes = {
            int(item.requirement_id): item.proposed_use for item in review.changes
        }
        self.assertEqual(list(changes.values()).count("preferred"), len(f.codes))
        self.assertEqual(list(changes.values()).count("review"), 1)
        req = ConfirmMigration(
            expected_change_token=preview.change_token,
            expected_policy_version=0,
            migration_digest=review.digest,
        )
        for diff in [{"migration_digest": "0" * 64}, {"expected_policy_version": 1}]:
            with self.assertRaises(BusinessError):
                service.calibrate_portrait(job_id, req.model_copy(update=diff))
        with self.assertRaises(BusinessError):
            JobService(
                f.engine,
                f.settings.model_copy(update={"recommendation_score_actors": ""}),
                intake=object(),
            ).calibrate_portrait(job_id, req)
        self.assertEqual(service.portrait(job_id).change_token, preview.change_token)
        saved = service.calibrate_portrait(job_id, req)
        self.assertNotEqual(saved.change_token, preview.change_token)
        self.assertIsNone(saved.migration_review)
        with self.assertRaises(BusinessError):
            service.calibrate_portrait(job_id, req)
        self.assertEqual(
            [item.kind for item in saved.conditions if item.use_gate], ["work_years"]
        )
        checks = [item for item in saved.conditions if item.kind == "candidate_stage"]
        self.assertEqual(len(checks), 1)
        self.assertFalse(checks[0].use_rank or checks[0].use_recall)
        tools = [item for item in saved.conditions if item.kind == "tool"]
        self.assertEqual(len(tools), len(f.codes))
        self.assertTrue(
            all(
                item.tier == "preferred" and item.use_rank and item.use_recall
                for item in tools
            )
        )
        self.assertEqual(len(saved.score_policy.items), len(tools))
        with f.engine.connect() as c:
            new = job_document(c, job_id, date.today())
            self.assertTrue(valid_plan(new))
            self.assertTrue(
                all(c.execute(select(r.use_gate).where(r.id.in_(changes))).scalars())
            )
            links = set(
                c.execute(
                    select(r.legacy_id).where(
                        r.job_profile_id == profile_id,
                        r.legacy_table == "job_portrait_requirement",
                    )
                ).scalars()
            )
            self.assertEqual(links, set(changes))

    def test_portrait_token_survives_contact_scrubbing_when_it_contains_phone_like_digits(
        self,
    ):
        from unittest.mock import patch
        from uuid import UUID

        from app.common.util.search_document import plain
        from app.schemas.job.portrait import UpdateJobPortrait
        from app.services.job.search import archive

        f = self.source(windows.RecommendationWindowMySQLTests)
        jid = f.job()
        self.addCleanup(
            self.remove, f.engine, delete(policies).where(policies.c.job_id == jid)
        )
        token = UUID(hex="a" * 10 + "13900000000" + "b" * 11)
        self.assertNotEqual(plain(token.hex), token.hex)
        with patch("app.dao.job.portrait.uuid4", return_value=token):
            result = f.job_service.calibrate_portrait(
                jid,
                UpdateJobPortrait(
                    expected_change_token=f.job_service.portrait(jid).change_token,
                    condition={
                        "kind": "work_schedule",
                        "label": "接受出差",
                        "tier": "preferred",
                    },
                ),
            )
        self.assertEqual(result.change_token, token.hex)
        with f.engine.connect() as c:
            doc = job_document(c, jid, date.today())
            data = archive.load(c, {jid: doc})[jid]
        self.assertEqual(data["publication"]["change_token"], token.hex)
        self.assertEqual(doc["portrait_token"], token.hex)
        self.assertTrue(valid_plan(doc))

    def test_retired_standard_value_is_withheld_from_reuse_and_scoring(self):
        from app.models.knowledge.kb_skill import kb_skill
        from app.schemas.job.portrait import UpdateJobPortrait
        from app.services.talent.search import project_many

        f = self.source(windows.RecommendationWindowMySQLTests)
        jid = f.job()
        owner = f.applicant()
        self.addCleanup(
            self.remove, f.engine, delete(reviews).where(reviews.c.talent_id == owner)
        )
        self.addCleanup(
            self.remove, f.engine, delete(policies).where(policies.c.job_id == jid)
        )

        def save(code):
            return f.job_service.calibrate_portrait(
                jid,
                UpdateJobPortrait(
                    expected_change_token=f.job_service.portrait(jid).change_token,
                    condition={
                        "tier": "preferred",
                        "label": "曾实际用过报表工具",
                        "kind": "other",
                        "rule_spec": {
                            "purpose": "score",
                            "fact_code": "SKILL.USED",
                            "part": "skill_code",
                            "operator": "in",
                            "values": [code],
                        },
                    },
                ),
            )

        invalid = "SKXXXXXXXXXX"
        with self.assertRaises(BusinessError):
            save(invalid)
        with f.engine.begin() as c:
            doc, evidence = fact_review._source(c, [owner])[owner]
            ref = next(p for p in evidence.values() if "编制月报" in p["text"])
            self.assertEqual(
                fact_review.propose(
                    c,
                    doc,
                    [{"passage_id": ref["passage_id"], "description": "编制月报"}],
                    actor=f.marker,
                    run_id=uuid4().hex,
                    producer="test",
                ),
                1,
            )
            row = (
                c.execute(select(reviews).where(reviews.c.talent_id == owner))
                .mappings()
                .one()
            )

            def approve(code):
                return fact_review.decide(
                    c,
                    row["id"],
                    FactReviewAction(
                        action="approve",
                        expected_version=1,
                        request_id=uuid4().hex,
                        reason="核实实际使用工具编制月报",
                        evidence_digest=row["source_digest"].hex(),
                        value={
                            "code": "SKILL.USED",
                            "part": "skill_code",
                            "version": 1,
                            "value_code": code,
                        },
                    ),
                    f.marker,
                )

            with self.assertRaises(BusinessError):
                approve(invalid)
            approve(f.codes[1])
        f.publish(owner)
        view = save(f.codes[1])
        key = next(item.id for item in view.conditions if item.rule_spec)

        def read():
            with f.engine.connect() as c:
                docs = fact_review.talent_documents(c, [owner], date.today())
                scopes = project_many(c, docs)[owner]["match_scopes"]
                job = job_document(c, jid, date.today())
                return scopes, next(
                    item
                    for item in job["execution_plan"]["condition_routes"]
                    if item["requirement_id"] == key
                )

        scopes, condition = read()
        self.assertTrue(scopes)
        self.assertIn("B1", condition["routes"])
        with f.engine.begin() as c:
            c.execute(
                update(kb_skill)
                .where(kb_skill.c.concept_code == f.codes[1])
                .values(state=2)
            )
        scopes, condition = read()
        self.assertFalse(scopes)
        self.assertTrue(condition["reference_inactive"])
        self.assertFalse(condition["routes"])
        self.assertIn("停用", condition["reason"])

        with f.engine.connect() as c:
            current = fact_review._source(c, [owner])
            review = (
                c.execute(select(reviews).where(reviews.c.talent_id == owner))
                .mappings()
                .one()
            )
            retired = fact_review.inactive(c, [review["candidate_json"]])
            view = fact_review._view(review, current, retired, date.today())
            self.assertEqual(view.state, "invalid")
            self.assertIsNone(view.value)
            self.assertIsNone(view.evidence)
