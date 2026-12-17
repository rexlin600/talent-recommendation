"""End-to-end checks on isolated MySQL fixtures, aliases, Redis keys and collections."""

import os
import unittest
from collections import Counter
from time import monotonic, sleep
from unittest.mock import patch
from urllib.parse import urlsplit
from uuid import uuid4

from sqlalchemy import delete, select, update

from app.core.redis.connection import create_redis
from app.core.search.connection import create_elasticsearch
from app.core.search.indices import _publish_aliases
from app.core.vector import VectorStore
from app.exception.errors import BusinessError
from app.models.job import job_duty, job_recommend_policy
from app.models.talent import talent_fact_review
from app.schemas.job.portrait import UpdateJobPortrait
from app.schemas.job.scoring import UpdateScorePolicy
from app.schemas.recommendation.selection import (
    RecommendationPageRequest,
    RecommendationSelectionRequest,
)
from app.schemas.recommendation.workspace import RecommendationFeedbackInput
from app.services.recommendation import (
    decision,
    milvus_live,
    parallel_search,
    run_cache,
)
from app.services.recommendation.es_store import RecommendationStore
from app.services.recommendation.service import RecommendationWorkspace
from app.services.search import es_sync, vector_sync
from tests import test_recommendation_windows as windows


def model(settings, payload, timeout):
    assert all(k not in payload for k in ("score", "rank", "talent_id", "match_points"))
    proof = next(
        p for p in payload["evidence"] if p["section"] == "work" and "月报" in p["text"]
    )
    return {
        "grade": "high",
        "reason": "执行数据整理和月报编制",
        "evidenceRefs": [proof["ref"]],
        "items": [
            {
                "requirementId": c["requirementId"],
                "state": "supported",
                "reason": "本人编制月报",
                "evidenceRefs": [proof["ref"]],
            }
            for c in payload["conditions"]
        ],
        "facts": [{"description": "编制月报", "ref": proof["ref"]}],
    }


def encode(settings, domain, texts):
    return [[1.0] + [0.0] * (settings.dashscope_embedding_dimension - 1) for _ in texts]


@unittest.skipUnless(
    os.getenv("RECOMMENDATION_ES_TEST") == "1"
    and os.getenv("SEARCH_REDIS_TEST") == "1"
    and os.getenv("RESUME_WORKFLOW_TEST_URL"),
    "Requires isolated MySQL, ES and Redis",
)
class ParallelIntegration(unittest.TestCase):
    def setUp(self):
        f = self.source = windows.RecommendationWindowMySQLTests()
        self.addCleanup(f.doCleanups)
        f.setUp()
        self.prefix = "test_parallel_" + uuid4().hex[:18]
        self.cfg = f.settings.model_copy(
            update={
                "recommendation_es_prefix": self.prefix,
                "milvus_talent_collection": self.prefix + "_talent",
                "milvus_job_collection": self.prefix + "_job",
                "vector_index_enabled": False,
                "recommendation_vector_enabled": False,
            }
        )
        self.assertIn(
            urlsplit(self.cfg.elasticsearch_url).hostname,
            ("localhost", "127.0.0.1", "::1"),
        )
        self.assertIn(
            urlsplit(self.cfg.redis_url.get_secret_value()).hostname,
            ("localhost", "127.0.0.1", "::1"),
        )
        self.es = self.enterContext(create_elasticsearch(self.cfg))
        self.redis = self.enterContext(create_redis(self.cfg))
        self.store = RecommendationStore(self.es, self.cfg)
        self.service = RecommendationWorkspace(self.store)
        self.jid = f.job()
        self.addCleanup(self.cleanup)
        self.good = [f.applicant(), f.applicant(practice="separate")]
        self.bad = f.applicant(months=6)
        with f.engine.begin() as conn:
            # Test isolation belongs in source keys, not in the indexed role.
            # UUID digits in role names can be scrubbed as contact details.
            conn.execute(
                update(windows.job_basic)
                .where(windows.job_basic.c.job_id == self.jid)
                .values(title="业务数据专员")
            )
            conn.execute(
                job_duty.insert().values(
                    job_id=self.jid, responsibilities=["整理业务数据", "编制月报"]
                )
            )
        self.view = f.job_service.calibrate_portrait(
            self.jid,
            UpdateJobPortrait(
                expected_change_token=f.job_service.portrait(self.jid).change_token,
                condition={
                    "kind": "other",
                    "tier": "preferred",
                    "label": "本人承担月报编制",
                    "rule_spec": {
                        "purpose": "score",
                        "allow_recall": True,
                        "sections": ["work", "project"],
                        "phrases": ["编制月报"],
                        "experience_query": "负责整理业务数据并编制月报",
                        "evidence_requirement": "由本人承担数据整理与月报编制",
                    },
                },
            ),
        )
        aliases, physical = es_sync._targets(self.store, True)
        _publish_aliases(self.es, dict(zip(aliases, physical, strict=True)))
        self.sync("job")
        self.sync("talent")

    def sync(self, domain):
        owners = [self.jid] if domain == "job" else list(self.source.owners)
        stats = es_sync.sync(self.source.engine, self.cfg, domain=domain, owners=owners)
        self.assertFalse(stats["es_failed"])
        self.es.indices.refresh(index=[self.store.jobs, self.store.talents])

    def cleanup(self):
        milvus_live.close(self.cfg)
        for name in self.es.indices.get(
            index=self.prefix + "_*", allow_no_indices=True
        ):
            if name.startswith(self.prefix + "_"):
                self.es.indices.delete(index=name)
        for key in self.redis.scan_iter(match=self.prefix + ":*"):
            self.redis.delete(key)
        with self.source.engine.begin() as conn:
            conn.execute(delete(job_duty).where(job_duty.c.job_id == self.jid))
            conn.execute(
                delete(job_recommend_policy).where(
                    job_recommend_policy.c.job_id == self.jid
                )
            )
            conn.execute(
                delete(talent_fact_review).where(
                    talent_fact_review.c.talent_id.in_(list(self.source.owners))
                )
            )

    def select(self, mode="auto", **args):
        result = self.service.select_project(
            self.jid, RecommendationSelectionRequest(pageSize=1, mode=mode, **args)
        )
        until = monotonic() + 20
        self.assertFalse(result.sync_pending)
        self.assertTrue(result.calculation, result.policy_state)
        while result.calculation.status == "running" and monotonic() < until:
            sleep(0.04)
            result = self.service.select_project(
                self.jid,
                RecommendationSelectionRequest(
                    pageSize=1, mode="poll", runId=result.calculation.run_id
                ),
            )
        self.assertNotEqual(result.calculation.status, "running")
        return result

    def test_recompute_page_score_only_feedback_and_failure(self):
        with patch.object(decision, "_request", side_effect=model) as count:
            first = self.select()
            self.assertEqual(first.calculation.status, "completed", first.calculation)
            p = first.page
            self.assertEqual((p.total, len(p.items), count.call_count), (2, 1, 2))
            self.assertEqual(p.funnel.overall.recommended, 2)
            self.assertEqual(len(p.funnel.routes), 8)
            self.assertEqual(p.items[0].score_breakdown.label, "高度匹配")
            self.assertIn("月报", p.items[0].score_breakdown.evidence_refs[0].excerpt)
            self.assertEqual(self.select().page.run_id, p.run_id)
            with self.assertRaises(BusinessError):
                self.service.live_page(self.jid, RecommendationPageRequest())
            page2 = self.service.live_page(
                self.jid,
                RecommendationPageRequest(runId=p.run_id, pageNo=2, pageSize=1),
            )
            self.assertNotEqual(page2.id, p.id)
            self.assertEqual(page2.run_id, p.run_id)
            self.assertEqual(
                {int(x.items[0].talent_id) for x in (p, page2)}, set(self.good)
            )
            self.assertEqual(count.call_count, 2)
            # A weight-only write is visible through the incremental projector.
            req = UpdateScorePolicy(
                expected_portrait_token=self.view.change_token,
                expected_policy_version=0,
                request_id=uuid4().hex,
                match_points=60,
                items=[
                    {
                        "requirement_id": x.requirement_id,
                        "points": 40 if index == 0 else 0,
                    }
                    for index, x in enumerate(self.view.score_policy.items)
                ],
            )
            self.source.job_service.save_score_policy(self.jid, req)
            pending = self.service.select_project(
                self.jid,
                RecommendationSelectionRequest(mode="auto", expectedPolicyVersion=1),
            )
            self.assertTrue(pending.sync_pending)
            self.assertIsNone(pending.page)
            self.sync("job")
            reranked = self.select(expectedPolicyVersion=1)
            self.assertNotEqual(p.run_id, reranked.page.run_id)
            self.assertEqual(reranked.page.items[0].score, 91)
            self.assertEqual(count.call_count, 2)
            with self.assertRaises(BusinessError):
                self.service.live_page(
                    self.jid, RecommendationPageRequest(runId=p.run_id)
                )
            self.assertEqual(reranked.calculation.reused, 2)
            request_id = uuid4().hex
            refreshed = self.select("recompute", requestId=request_id)
            self.assertNotEqual(refreshed.page.run_id, reranked.page.run_id)
            self.assertEqual(
                self.select("recompute", requestId=request_id).page.run_id,
                refreshed.page.run_id,
            )
            self.assertEqual(count.call_count, 4)
            target = refreshed.page.items[0].talent_id
            body = RecommendationFeedbackInput(
                request_key=uuid4(), kind="fit", verdict=1, reason="已确认匹配"
            )
            with self.assertRaises(BusinessError):
                self.service.feedback(int(reranked.page.id), int(target), body)
            args = (int(refreshed.page.id), int(target), body)
            self.assertEqual(self.service.feedback(*args), self.service.feedback(*args))
            reduced = self.select()
            self.assertEqual(reduced.page.total, 1)
            self.assertNotEqual(reduced.page.items[0].talent_id, target)
            self.assertEqual(count.call_count, 4)
        with patch.object(decision, "_request", return_value={"grade": "high"}):
            failed = self.select("recompute", requestId=uuid4().hex)
            self.assertEqual(failed.calculation.status, "failed")
            self.assertEqual(failed.page.run_id, reduced.page.run_id)

    @unittest.skipUnless(
        os.getenv("WHOLE_MILVUS_TEST") == "1", "Needs disposable local collections"
    )
    def test_real_milvus_both_query_modes_and_no_false_ownership(self):
        self.cfg = self.cfg.model_copy(
            update={"vector_index_enabled": True, "recommendation_vector_enabled": True}
        )
        self.assertIn(
            urlsplit(self.cfg.milvus_uri).hostname, ("localhost", "127.0.0.1", "::1")
        )
        store = self.store = RecommendationStore(self.es, self.cfg)
        self.service = RecommendationWorkspace(store)
        self.sync("job")
        self.sync("talent")
        vectors = self.enterContext(VectorStore(self.cfg))

        def drop():
            for name in vectors.collections.values():
                if name.startswith(self.prefix + "_") and vectors.client.has_collection(
                    name
                ):
                    vectors.client.drop_collection(name)

        self.addCleanup(drop)
        vectors.ensure()
        with patch("app.core.vector.embedding._encode", side_effect=encode):
            vector_sync._deliver(store, vectors, "job", [self.jid], Counter())
            vector_sync._deliver(
                store, vectors, "talent", list(self.source.owners), Counter()
            )
            doc = store.get(store.jobs, self.jid)
            with parallel_search.snapshot(store) as (pit, _):
                _, _, people, queries, _ = parallel_search.recall(
                    store, doc, pit, {self.good[0]}, "test"
                )
                d2 = [q for q in queries if q.route == "D2"]
                self.assertEqual(len(d2), 2)
                for q in d2:
                    self.assertEqual(q.status, "completed", q.reason)
                    self.assertEqual(list(q.hits), [self.good[1]])
                self.assertEqual(list(people), [self.good[1]])
            # A missing base row may not invalidate the independent query.
            original = milvus_live._resources(self.cfg)[0]
            with patch.object(original, "query", return_value=[]):
                with parallel_search.snapshot(store) as (pit, _):
                    _, _, people, queries, _ = parallel_search.recall(
                        store, doc, pit, set(), "test"
                    )
                d2 = [q for q in queries if q.route == "D2"]
                self.assertEqual([q.status for q in d2], ["failed", "completed"])
                self.assertEqual(set(d2[1].hits), set(self.good))

            # A failing condition encoder must not take down the whole-job search.
            def broken_encoder(*_args):
                raise TimeoutError

            with parallel_search.snapshot(store) as (pit, _):
                _, _, _, queries, _ = parallel_search.recall(
                    store, doc, pit, set(), "new-scope", encode=broken_encoder
                )
            d2 = [q for q in queries if q.route == "D2"]
            self.assertEqual([q.status for q in d2], ["completed", "failed"])
            self.assertEqual(set(d2[0].hits), set(self.good))
            self.assertFalse(d2[1].hits)
            self.assertEqual(len(vectors.query("job", [self.jid])), 1)

    def test_industry_role_scenario_skill_and_text_must_match_the_right_record(self):
        from app.services.recommendation import parallel_queries, plan

        job = self.store.get(self.store.jobs, self.jid)
        base = job["execution_plan"]["baseline"]
        base.update(
            titles=["数据专员"],
            aliases=["报表专员"],
            industries=["retail"],
            nearby=["near"],
            business=["门店"],
            business_codes=["store"],
            business_refs=["hint"],
            roles=["primary"],
            actions=["编制月报"],
            work_tokens=[],
            practice_refs=[],
            skills=["confirmed"],
            terms=["月报"],
        )
        a, b = self.good
        item = lambda **fields: {"kind": "work", "scope_id": "owned", **fields}
        same = item(
            employer_industry_codes=["retail"],
            position="数据专员",
            position_code="near",
            activities="编制月报",
            business_codes=["store"],
        )
        similar = item(
            employer_industry_codes=["retail"],
            position="报表专员",
            position_code="near",
            scope_id="second",
        )
        cases = {
            a: [same, similar],
            b: [
                item(
                    employer_industry_codes=["retail"],
                    position="其他",
                    business_codes=["store"],
                ),
                item(
                    employer_industry_codes=["other"],
                    customer_industry_codes=["retail"],
                    position="数据专员",
                    activities="编制月报",
                    scope_id="different",
                ),
            ],
            self.bad: [same, similar],
        }
        for owner, rows in cases.items():
            self.es.update(
                index=self.store.talents,
                id=str(owner),
                doc={
                    "experiences": rows,
                    "skills": ["confirmed"] if owner != b else [],
                },
            )
        self.es.indices.refresh(index=self.store.talents)
        _, gates = plan.criteria(job)
        hard = parallel_search.filters(job, self.store.today, set(), gates)
        queries = parallel_queries.requests(job, self.store.today)
        pit = self.es.open_point_in_time(index=self.store.talents, keep_alive="30s")
        token = {"id": pit["id"], "keep_alive": "30s"}
        try:
            coverage = parallel_search._search(self.store, token, hard, queries)
            self.assertEqual(coverage["scope"], 2)
            lanes = {q.route: q for q in queries if not q.requirements}
            for route, expected in (
                ("A1", {a}),
                ("A2", {a}),
                ("B1", {a, b}),
                ("B2", {a, b}),
                ("C1", {a}),
                ("C2", {a}),
                ("D1", {a, b}),
            ):
                self.assertEqual(lanes[route].status, "completed", route)
                self.assertEqual(set(lanes[route].hits), expected, route)
            self.assertEqual(lanes["A1"].hits[a]["scope_keys"], ["owned"])
            self.assertEqual(lanes["A2"].hits[a]["scope_keys"], ["second"])
            self.assertTrue(all(self.bad not in q.hits for q in queries))
            # Strip every base signal. Only a positive, previously unknown
            # work activity can independently bring back a person via D1.
            for key in (
                "titles",
                "aliases",
                "industries",
                "nearby",
                "business",
                "business_codes",
                "business_refs",
                "roles",
                "actions",
                "skills",
                "terms",
                "functions",
                "function_codes",
            ):
                base[key] = []
            queries = parallel_queries.requests(job, self.store.today)
            parallel_search._search(self.store, token, hard, queries)
            self.assertFalse(any(q.hits for q in queries if not q.requirements))
            independent = [q for q in queries if q.route == "D1" and q.hits]
            self.assertEqual(len(independent), 1)
            self.assertEqual(set(independent[0].hits), {a, b})
            self.assertTrue(independent[0].hits[a]["passage_ids"])
        finally:
            self.es.close_point_in_time(id=token["id"])

    def test_latest_refresh_only_and_partial_batch_is_not_blended(self):
        with run_cache.connect(self.cfg, self.jid) as cache:
            deps = {"signature": "isolated"}
            first, claimed = cache.claim(deps, "first-actor")
            self.assertTrue(claimed)
            duplicate, claimed = cache.claim(deps, "first-actor")
            self.assertFalse(claimed)
            self.assertEqual(first["seq"], duplicate["seq"])
            second, claimed = cache.claim(deps, "second-actor")
            self.assertTrue(claimed)
            self.assertGreater(second["seq"], first["seq"])
            new = second["progress"]["run_id"]
            older = first["progress"]["run_id"]

            def commit(state, rid):
                return cache.commit(
                    state,
                    {
                        "run_id": rid,
                        "deps": deps,
                        "generated_at": run_cache.now(),
                        "people": {},
                        "complete": True,
                    },
                    {},
                )

            self.assertTrue(commit(second, new))
            self.assertFalse(commit(first, older))
            self.assertEqual(cache.current_id(), new)
            self.assertEqual(cache.status(older)["progress"]["status"], "invalid")
            self.assertIsNone(cache.batch(older))
            with self.assertRaises(BusinessError):
                cache.claim({"signature": "changed"}, "second-actor")

        def partial(settings, payload, timeout):
            return (
                {}
                if len(payload["evidence"]) == 1
                else model(settings, payload, timeout)
            )

        with patch.object(decision, "_request", side_effect=partial):
            state = self.select("recompute", requestId=uuid4().hex)
        self.assertEqual(state.calculation.status, "partial")
        self.assertEqual(state.page.funnel.overall.failed, 1)
        self.assertEqual(state.page.total, 1)
        self.assertFalse(state.page.complete)
        self.assertTrue(state.page.funnel.partial_reasons)
        with run_cache.connect(self.cfg, self.jid) as cache:
            key = cache._key("batch", state.page.run_id)
            self.redis.delete(key)
            with self.assertRaises(BusinessError):
                self.service.live_page(
                    self.jid, RecommendationPageRequest(runId=state.page.run_id)
                )

    def test_withdraw_before_delivery_and_recover_in_active_index(self):
        from types import SimpleNamespace

        from app.core.search import withdrawals
        from app.schemas.talent.fact_review import FactReviewAction
        from app.services.talent.profile import fact_review

        f = self.source
        owner = self.good[0]
        service = SimpleNamespace(
            engine=f.engine,
            resumes=SimpleNamespace(settings=self.cfg),
            actor=self.cfg.resume_actor,
        )
        with f.engine.begin() as conn:
            person, evidence = fact_review._source(conn, [owner])[owner]
            excerpt = next(v for v in evidence.values() if "编制月报" in v["text"])
            self.assertEqual(
                fact_review.propose(
                    conn,
                    person,
                    [{"passage_id": excerpt["passage_id"], "description": "编制月报"}],
                    actor=f.marker,
                    run_id=uuid4().hex,
                    producer="test",
                ),
                1,
            )

        def read(state):
            page = fact_review.list_reviews(
                service, state=state, talent_id=owner, cursor=None, size=1
            )
            self.assertEqual(len(page.items), 1)
            return page.items[0]

        draft = read("pending")
        approve = FactReviewAction(
            action="approve",
            expected_version=draft.row_version,
            evidence_digest=draft.evidence_digest,
            request_id=uuid4().hex,
            reason="核实本人承担月报编制",
            value={"code": "EXP.EMPLOYMENT_HISTORY", "part": "activity", "version": 1},
        )
        rid = int(draft.id)
        service.actor = "forbidden"
        with self.assertRaises(BusinessError):
            fact_review.act(service, rid, approve)
        service.actor = self.cfg.resume_actor
        paused = self.cfg.model_copy(update={"talent_fact_publication_enabled": False})
        service.resumes.settings = paused
        with self.assertRaises(BusinessError):
            fact_review.act(service, rid, approve)
        service.resumes.settings = self.cfg
        self.assertEqual(fact_review.act(service, rid, approve).state, "approved")
        self.assertFalse(self.store.get(self.store.talents, owner).get("active"))
        f.publish(owner)
        self.assertEqual(
            read("approved").profile_version, person["profile_version"] + 1
        )
        es_sync.sync(f.engine, paused, domain="talent", owners=[owner])
        self.assertFalse(self.store.get(self.store.talents, owner)["match_scopes"])
        self.assertEqual(read("approved").state, "approved")
        self.sync("talent")
        reviewed = read("published")
        before = self.store.get(self.store.talents, owner)
        self.assertTrue(before["active"])
        self.assertEqual(reviewed.profile_version, before["profile_version"])
        self.assertEqual(
            before["match_scopes"][0]["values"][0]["evidence_ref"],
            excerpt["passage_id"],
        )
        with patch.object(decision, "_request", side_effect=model):
            old = self.select().page
            self.assertEqual(old.total, 2)
            revoke = FactReviewAction(
                action="revoke",
                expected_version=reviewed.row_version,
                evidence_digest=reviewed.evidence_digest,
                request_id=uuid4().hex,
                reason="撤回已核实事实",
            )
            with patch.object(
                es_sync, "sync", side_effect=es_sync.PublicationBusy("talent")
            ):
                result = fact_review.act(service, rid, revoke)
            self.assertEqual(result.state, "revoked")
            self.assertIsNone(result.evidence)
            self.assertTrue(self.store.get(self.store.talents, owner)["match_scopes"])
            self.assertEqual(withdrawals.blocked(self.cfg), {owner})
            with self.assertRaises(BusinessError):
                self.service.live_page(
                    self.jid, RecommendationPageRequest(runId=old.run_id)
                )
            masked = self.select().page
            self.assertEqual(masked.total, 1)
            self.assertNotEqual(masked.items[0].talent_id, str(owner))
            f.publish(owner)
            self.sync("talent")
            self.assertFalse(withdrawals.blocked(self.cfg))
            self.assertFalse(self.store.get(self.store.talents, owner)["match_scopes"])
            self.assertEqual(self.select().page.total, 2)
            self.assertEqual(
                fact_review.act(service, rid, revoke).row_version, result.row_version
            )

    def test_rollout_controls_do_not_reuse_a_different_query_plan(self):
        job = self.store.get(self.store.jobs, self.jid)
        with patch.object(decision, "_request", side_effect=model) as calls:
            old = self.select().page
            with patch.object(self.cfg, "recommendation_parallel_job_ids", "-"):
                with self.assertRaises(BusinessError):
                    self.select()
                with self.assertRaises(BusinessError):
                    self.service.live_page(
                        self.jid, RecommendationPageRequest(runId=old.run_id)
                    )
            with (
                patch.object(
                    self.cfg, "recommendation_parallel_job_ids", str(self.jid)
                ),
                patch.object(
                    self.cfg, "recommendation_condition_queries_enabled", False
                ),
            ):
                updated = self.select().page
                self.assertNotEqual(updated.run_id, old.run_id)
                self.assertEqual(updated.total, 2)
                self.assertTrue(updated.funnel.condition_queries)
                for request in updated.funnel.condition_queries:
                    self.assertEqual(request.status, "skipped")
                    self.assertIsNone(request.hits)
            with patch.object(
                self.cfg, "recommendation_temporary_vectors_enabled", False
            ):
                with parallel_search.snapshot(self.store) as (pit, _):
                    _, _, _, queries, _ = parallel_search.recall(
                        self.store, job, pit, set(), "test"
                    )
                self.assertTrue(
                    any(
                        q.status == "completed" and q.requirements and q.route == "D1"
                        for q in queries
                    )
                )
                self.assertTrue(
                    any(
                        q.status == "skipped" and q.reason == "临时向量检索已暂停"
                        for q in queries
                    )
                )
            self.assertEqual(calls.call_count, 2)

    def test_reviewed_numeric_fact_reused_in_both_channels_with_stable_mapping(self):
        from app.schemas.talent.fact_review import FactReviewAction
        from app.services.recommendation.parallel_verification import Verifier
        from app.services.talent.profile import fact_review

        f = self.source
        owner = self.good[0]
        text = "本人同期直接管理8家门店"
        record = windows.resume_work_experience
        with f.engine.begin() as conn:
            conn.execute(
                update(record)
                .where(record.c.resume_id == f.owners[owner])
                .values(
                    responsibilities="编制月报。" + text + "。",
                )
            )
            windows.mark_profile_pending(conn, owner, f.marker)
        f.publish(owner)
        self.sync("talent")
        mapping_before = self.es.indices.get_mapping(index=self.store.talents).body

        def publish(minimum):
            current = f.job_service.portrait(self.jid)
            previous = next(
                (x for x in current.conditions if x.label == "同期直管门店数"), None
            )
            view = f.job_service.calibrate_portrait(
                self.jid,
                UpdateJobPortrait(
                    expected_change_token=current.change_token,
                    condition={
                        "condition_id": previous.id if previous else None,
                        "kind": "other",
                        "tier": "preferred",
                        "label": "同期直管门店数",
                        "rule_spec": {
                            "purpose": "score",
                            "allow_recall": True,
                            "phrases": ["直接管理"],
                            "fact_code": "EXP.EMPLOYMENT_HISTORY",
                            "part": "direct_stores",
                            "operator": "range",
                            "unit": "stores",
                            "minimum": minimum,
                            "sections": ["work"],
                        },
                    },
                ),
            )
            self.sync("job")
            return next(t.id for t in view.conditions if t.label == "同期直管门店数")

        def check(key, expected, *, covered=1):
            job = self.store.get(self.store.jobs, self.jid)
            with parallel_search.snapshot(self.store) as (pit, _):
                head, gates, people, queries, _ = parallel_search.recall(
                    self.store, job, pit, set(), "reuse"
                )
            requested = {q.route: q for q in queries if key in q.requirements}
            self.assertIn(owner, requested["D1"].hits)
            for name in ["B1", "B2"]:
                self.assertEqual(requested[name].material_count, covered)
                self.assertEqual(
                    requested[name].status,
                    "completed" if covered else "skipped",
                    requested[name].reason,
                )
                if not covered:
                    self.assertIsNone(requested[name].report()["hit_count"])
                    self.assertIn("待补采", requested[name].reason)
                self.assertEqual(set(requested[name].hits), expected, name)
            facts = Verifier(job, head, gates, self.store.today).verify(people[owner])
            return facts.get(key)

        key = publish(8)
        self.assertIsNone(check(key, set(), covered=0))
        with f.engine.begin() as conn:
            doc, evidence = fact_review._source(conn, [owner])[owner]
            excerpt = next(v for v in evidence.values() if text in v["text"])
            self.assertEqual(
                fact_review.propose(
                    conn,
                    doc,
                    [{"passage_id": excerpt["passage_id"], "description": text}],
                    actor=f.marker,
                    run_id=uuid4().hex,
                    producer="test",
                ),
                1,
            )
            row = (
                conn.execute(
                    select(talent_fact_review).where(
                        talent_fact_review.c.talent_id == owner
                    )
                )
                .mappings()
                .one()
            )

            def confirm(n):
                return fact_review.decide(
                    conn,
                    row["id"],
                    FactReviewAction(
                        action="approve",
                        expected_version=1,
                        evidence_digest=row["source_digest"].hex(),
                        request_id=uuid4().hex,
                        reason="核对本人同期直接管理数量",
                        value={
                            "code": "EXP.EMPLOYMENT_HISTORY",
                            "part": "direct_stores",
                            "version": 1,
                            "value_num": n,
                            "unit": "stores",
                        },
                    ),
                    f.marker,
                )

            with self.assertRaises(BusinessError):
                confirm(9)
            self.assertTrue(confirm(8)[1])
        f.publish(owner)
        self.sync("talent")
        result = check(key, {owner})
        self.assertEqual(result["state"], "supported")
        self.assertEqual(
            result["evidence_refs"][0]["passage_id"], excerpt["passage_id"]
        )
        frozen = self.store.get(self.store.talents, owner)
        self.assertEqual(check(publish(9), set())["state"], "gap")
        self.assertEqual(self.store.get(self.store.talents, owner), frozen)
        self.assertEqual(
            self.es.indices.get_mapping(index=self.store.talents).body, mapping_before
        )

    def test_school_major_and_travel_queries_are_independent_same_record_preferences(
        self,
    ):
        from app.models.knowledge.kb_major import kb_major
        from app.models.knowledge.kb_school import kb_school
        from app.models.resume.resume_education import resume_education
        from app.services.recommendation.parallel_verification import Verifier

        f = self.source
        catalog_key = uuid4().hex
        major = "MA" + catalog_key[:10].upper()
        name = "测试营销" + catalog_key[:6].translate(
            str.maketrans("0123456789", "abcdefghij")
        )
        with f.engine.begin() as db:
            school = windows.inserted(
                db,
                kb_school,
                school_code=catalog_key,
                school_name="测试院校" + catalog_key[:6],
                is_985=0,
                is_211=1,
            )
            windows.inserted(db, kb_major, major_code=major, major_name=name)

        def clean():
            with f.engine.begin() as db:
                db.execute(
                    delete(resume_education).where(
                        resume_education.c.resume_id.in_(list(f.owners.values()))
                    )
                )
                db.execute(delete(kb_school).where(kb_school.c.id == school))
                db.execute(delete(kb_major).where(kb_major.c.major_code == major))

        self.addCleanup(clean)

        def add(**values):
            cur = f.job_service.portrait(self.jid)
            return f.job_service.calibrate_portrait(
                self.jid,
                UpdateJobPortrait(
                    expected_change_token=cur.change_token,
                    condition={"tier": "preferred", **values},
                ),
            )

        add(
            kind="school_tier",
            label="院校和专业",
            rule={
                "operator": "all",
                "terms": [
                    {"kind": "school_tier", "label": "985/211"},
                    {"kind": "major", "label": name},
                ],
            },
        )
        view = add(kind="work_schedule", label="接受每月出差至少8天")
        combined, travel = [
            next(t for t in view.conditions if t.kind == k)
            for k in ("school_tier", "work_schedule")
        ]
        for t in [combined, travel]:
            self.assertTrue(t.use_recall and t.use_rank and not t.use_gate, t.kind)
        self.sync("job")
        job = self.store.get(self.store.jobs, self.jid)
        routes = {
            r["requirement_id"]: r for r in job["execution_plan"]["condition_routes"]
        }
        self.assertTrue(routes[combined.id]["same_record"])
        self.assertEqual(len(routes[combined.id]["predicates"]), 2)
        self.assertTrue(
            {combined.id, travel.id}
            <= {x.requirement_id for x in view.score_policy.items}
        )
        self.assertIn(school, job["condition_context"]["school_groups"]["211"])
        first, second = self.good
        for owner in [first, second, self.bad]:
            rid = f.owners[owner]
            with f.engine.begin() as db:
                windows.inserted(
                    db,
                    windows.resume_intent,
                    resume_id=rid,
                    sort_no=0,
                    travel_acceptance=True,
                    max_travel_days_per_month=7 if owner == first else 8,
                )
                windows.inserted(
                    db,
                    resume_education,
                    resume_id=rid,
                    sort_no=0,
                    school_id=school,
                    school_name="测试院校" + catalog_key[:6],
                    major_name=name if owner != second else "其他专业",
                    major_concept_code=major if owner != second else None,
                )
                if owner == second:
                    windows.inserted(
                        db,
                        resume_education,
                        resume_id=rid,
                        sort_no=1,
                        school_name="其他学校",
                        major_name=name,
                        major_concept_code=major,
                    )
                windows.mark_profile_pending(db, owner, f.marker)
            f.publish(owner)
        self.sync("talent")
        with parallel_search.snapshot(self.store) as (pit, _):
            header, gates, people, queries, _ = parallel_search.recall(
                self.store, job, pit, set(), "attributes"
            )
        for key, expected in [(combined.id, first), (travel.id, second)]:
            lanes = {q.route: q for q in queries if key in q.requirements}
            for name in ["B1", "B2"]:
                self.assertEqual(lanes[name].status, "completed", lanes[name].reason)
                self.assertEqual(
                    lanes[name].material_count, 1 if key == combined.id else 2
                )
                self.assertEqual(set(lanes[name].hits), {expected}, (name, key))
        verifier = Verifier(job, header, gates, self.store.today)
        x, y = [verifier.verify(people[owner]) for owner in [first, second]]
        self.assertEqual(x[combined.id]["state"], "supported")
        self.assertEqual(y[combined.id]["state"], "unknown")
        self.assertEqual(x[travel.id]["state"], "gap")
        self.assertEqual(y[travel.id]["state"], "supported")
        view = add(
            kind="work_schedule",
            label=travel.label,
            condition_id=travel.id,
            rule_spec={
                "purpose": "score",
                "allow_recall": False,
            },
        )
        disabled = next(t for t in view.conditions if t.kind == "work_schedule")
        self.assertTrue(disabled.use_rank)
        self.assertFalse(disabled.use_recall)
        self.sync("job")
        job = self.store.get(self.store.jobs, self.jid)
        route = next(
            r
            for r in job["execution_plan"]["condition_routes"]
            if r["requirement_id"] == disabled.id
        )
        self.assertFalse(route["routes"])
        self.assertTrue(route["predicates"])

    def test_credential_query_requires_same_current_driver_license(self):
        from datetime import date

        from app.models.resume import resume_award
        from app.services.recommendation.parallel_verification import Verifier

        f = self.source

        def clean():
            with f.engine.begin() as conn:
                conn.execute(
                    delete(resume_award).where(
                        resume_award.c.resume_id.in_(list(f.owners.values()))
                    )
                )

        self.addCleanup(clean)
        first, second = self.good
        for owner in [first, second, self.bad]:
            cases = [("C1", 2099)] if owner != second else [("C1", 2010), ("C2", 2099)]
            with f.engine.begin() as conn:
                for index, (license_class, year) in enumerate(cases):
                    windows.inserted(
                        conn,
                        resume_award,
                        kind=2,
                        resume_id=f.owners[owner],
                        sort_no=index,
                        award_name="机动车驾驶证",
                        credential_scope="准驾车型 " + license_class,
                        valid_until=date(year, 1, 1),
                    )
                windows.mark_profile_pending(conn, owner, f.marker)
            f.publish(owner)
        self.sync("talent")
        view = f.job_service.calibrate_portrait(
            self.jid,
            UpdateJobPortrait(
                expected_change_token=self.view.change_token,
                condition={
                    "tier": "preferred",
                    "kind": "other",
                    "label": "持有有效的 C1 驾驶证",
                    "rule_spec": {
                        "purpose": "score",
                        "allow_recall": True,
                        "operator": "in",
                        "values": ["C1"],
                        "fact_code": "CRED.CERTIFICATE",
                        "part": "license_class",
                        "phrases": ["驾驶证", "C1"],
                    },
                },
            ),
        )
        self.sync("job")
        key = next(c.id for c in view.conditions if "C1" in c.label)
        job = self.store.get(self.store.jobs, self.jid)
        with parallel_search.snapshot(self.store) as (pit, _):
            header, gates, people, queries, _ = parallel_search.recall(
                self.store, job, pit, set(), "licenses"
            )
        lanes = {q.route: q for q in queries if key in q.requirements}
        self.assertNotIn("D2", lanes)
        for name in ["B1", "B2"]:
            self.assertEqual(lanes[name].material_count, 2)
            self.assertEqual(set(lanes[name].hits), {first})
        verifier = Verifier(job, header, gates, self.store.today)
        result = verifier.verify(people[first])[key]
        self.assertEqual(result["state"], "supported")
        self.assertIn("resume_certificate", result["evidence_refs"][0]["scope_key"])
        self.assertNotEqual(
            verifier.verify(people[second]).get(key, {}).get("state"), "supported"
        )

        from app.services.talent.profile import fact_review

        with f.engine.connect() as conn:
            current = fact_review._source(conn, [first, second])
        for owner in (first, second):
            doc, proof = current[owner]
            p = next(v for v in proof.values() if "准驾车型 C1" in v["text"])
            value = {"part": "license_class", "value_code": "C1"}
            if owner == first:
                fact_review._bind_credential(doc, p, value, date.today())
                self.assertEqual(value["valid_to"], "2099-01-01")
                with self.assertRaises(BusinessError):
                    fact_review._bind_credential(
                        doc,
                        p,
                        {"part": "valid_until", "value_date": "2099-12-31"},
                        date.today(),
                    )
            else:
                with self.assertRaises(BusinessError):
                    fact_review._bind_credential(doc, p, value, date.today())

    def test_older_publisher_editions_are_repaired_once(self):
        """A legacy metadata stamp must neither mask a stale document nor cause a loop."""
        from app.core.search.indices import document_id
        from app.services.recommendation.plan import valid_plan

        def tick(domain, owner):
            return es_sync.sync(
                self.source.engine, self.cfg, domain=domain, owners=[owner]
            )["es_" + domain + "s"]

        for domain, index, owner, field in [
            ("job", self.store.jobs, self.jid, "execution_plan"),
            ("talent", self.store.talents, self.good[0], "evidence_passages"),
        ]:
            with self.subTest(domain=domain):
                self.assertTrue(index.startswith(self.prefix + "_"))
                key = document_id(owner)
                old = self.es.get(index=index, id=key)["_source"]
                metadata = old["sync_meta"].copy()
                self.assertNotEqual(
                    metadata["recommendation_key"], metadata["observed_key"]
                )
                self.assertTrue(old.pop(field))
                old["sync_meta"] = {
                    "observed_key": metadata["observed_key"],
                    "material_hash": "0" * 64,
                }
                self.es.index(
                    index=index, id=key, document=old, require_alias=True, refresh=True
                )
                self.assertEqual(tick(domain, owner), 1)
                latest = self.store.get(index, owner)
                self.assertTrue(latest[field])
                self.assertEqual(latest["sync_meta"], metadata)
                if domain == "job":
                    self.assertTrue(valid_plan(latest))
                self.assertEqual(tick(domain, owner), 0)
                self.assertEqual(
                    self.store.get(index, owner)["generation"], latest["generation"]
                )
