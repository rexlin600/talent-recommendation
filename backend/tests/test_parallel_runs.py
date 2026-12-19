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
                    job_id=self.jid, responsibilities=["整理数据", "编制月报"]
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

    def test_sql_windows_recompute_score_change_and_feedback(self):
        self.store.fact_engine = self.source.engine
        self.test_recompute_page_score_only_feedback_and_failure()

    def test_truncated_candidate_is_reread_with_matching_sources_for_scoring_and_display(
        self,
    ):
        from app.services.talent.search import passages, reread

        self.store.fact_engine = self.source.engine
        extra = self.source.applicant()
        with patch.object(passages, "MAX_PASSAGES", 0):
            self.sync("talent")
        before = self.store.get(self.store.talents, extra)
        self.assertEqual(before["evidence_passages"], [])
        self.assertTrue(before["evidence_coverage"]["work"]["limited"])
        with patch.object(
            reread, "adopted_materials", wraps=reread.adopted_materials
        ) as load:
            page = self.select().page
            self.assertEqual(page.total, 3)
            shown = self.service.live_page(
                self.jid, RecommendationPageRequest(runId=page.run_id, pageSize=20)
            )
            self.assertGreaterEqual(load.call_count, 2)
            self.assertTrue(all(set(c.args[1]) == {extra} for c in load.call_args_list))
        person = next(x for x in shown.items if int(x.talent_id) == extra)
        self.assertTrue(
            any(
                "整理数据" in (ref.excerpt or "")
                for i in person.score_breakdown.items
                for ref in i.evidence_refs
            )
        )
        self.assertEqual(
            self.store.get(self.store.talents, extra)["evidence_passages"], []
        )
        with self.source.engine.connect() as conn:
            materials = reread.adopted_materials(conn, {extra: before})[extra]
        materials["archive"]["resume_work_experience"][0]["responsibilities"] = (
            "已被替换的内容"
        )
        reread._extend(before, materials)
        self.assertTrue(before["evidence_coverage"]["work"]["limited"])
        self.assertEqual(before["evidence_passages"], [])
        before["profile_version"] += 1
        # One outdated person cannot suppress a valid neighbour in the same
        # bounded SQL read. The publisher still rejects stale editions.
        other = self.source.applicant()
        with patch.object(passages, "MAX_PASSAGES", 0):
            self.sync("talent")
        current = self.store.get(self.store.talents, other)
        self.assertTrue(current["evidence_coverage"]["work"]["limited"])
        reread.complete(self.source.engine, [before, current])
        self.assertFalse(before["active"])
        self.assertTrue(current["active"])
        self.assertTrue(current["evidence_coverage"]["work"]["reread"])
        self.assertTrue(current["evidence_passages"])

    def test_window_keeps_full_rank_and_promotes_201_without_recall(self):
        self._promote_reserve(withdraw=False)

    def test_withdraw_25_blocks_old_page_and_promotes_201_without_recall(self):
        self._promote_reserve(withdraw=True)

    def _promote_reserve(self, *, withdraw):
        from app.core.search import withdrawals
        from app.models.recommendation import recommend_window as window
        from app.models.recommendation import recommend_window_item as member

        self.store.fact_engine = self.source.engine
        # 200 name the tools. One short, literal match names both duties
        # without naming a tool. C2 and B2 thus cover 201 distinct people.
        self.good.extend(self.source.applicant() for _ in range(198))
        self.good.append(self.source.applicant(practice="duties"))
        self.sync("talent")
        result = self.select()
        self.assertEqual(result.calculation.status, "completed")
        page = result.page
        self.assertEqual((page.total, page.funnel.overall.reserve), (200, 1))
        with self.source.engine.connect() as conn:
            before = conn.execute(
                select(member.c.talent_id, member.c.position)
                .join_from(member, window, member.c.window_id == window.c.id)
                .where(window.c.job_id == self.jid, window.c.request_key == page.run_id)
                .order_by(member.c.full_rank)
            ).all()
        self.assertEqual([x.position for x in before], [*range(1, 201), None])

        def read(window, no):
            return self.service.live_page(
                self.jid,
                RecommendationPageRequest(runId=window.run_id, pageNo=no, pageSize=20),
            ).items

        with patch.object(
            parallel_search,
            "recall",
            side_effect=AssertionError("分页和候补不可重新检索"),
        ):
            shown = [row for no in range(1, 11) for row in read(page, no)]
            self.assertEqual(
                [int(item.talent_id) for item in shown],
                [r.talent_id for r in before[:-1]],
            )
            self.assertEqual(len({x.talent_id for x in shown}), 200)
            self.assertEqual([x.position for x in shown], list(range(1, 201)))
            scores = [item.score for item in shown]
            self.assertEqual(scores, sorted(scores, reverse=True))
            if withdraw:
                removed = before[24].talent_id
                withdrawals.block(
                    self.cfg, {"talent_id": removed, "id": 1, "row_version": 1}
                )
                with self.assertRaises(BusinessError):
                    read(page, 2)
            else:
                removed = before[0].talent_id
                self.service.feedback(
                    int(page.id),
                    removed,
                    RecommendationFeedbackInput(
                        request_key=uuid4(),
                        kind="fit",
                        verdict=1,
                        reason="合成补位验证",
                    ),
                )
            updated = self.select().page
            self.assertEqual(updated.total, 200)
            self.assertEqual(
                [int(r.talent_id) for no in range(1, 11) for r in read(updated, no)],
                [r.talent_id for r in before if r.talent_id != removed],
            )
            self.assertEqual(int(read(updated, 10)[-1].talent_id), before[-1].talent_id)

    def test_materialized_read_receipt_scope_and_redis_loss(self):
        from app.schemas.recommendation.selection import AcknowledgeRecommendations
        from app.schemas.recommendation.workspace import RecommendationProjectSearch

        self.store.fact_engine = self.source.engine
        self.store.reader = "first"
        first = self.select().page
        self.assertEqual(first.total, 2)
        self.assertEqual(first.content_rev, 1)

        def project():
            data, n = self.service.desk_projects(RecommendationProjectSearch())
            self.assertEqual(n, 1)
            return data[0]

        self.assertTrue(project()["has_new"])
        request = AcknowledgeRecommendations(
            run_id=first.run_id, content_rev=first.content_rev
        )
        self.assertTrue(self.service.acknowledge(self.jid, request)["acknowledged"])
        self.assertFalse(project()["has_new"])
        self.store.reader = "second"
        self.assertTrue(project()["has_new"])
        self.store.reader = "first"
        for k in self.redis.scan_iter(match=self.prefix + ":rec:*"):
            self.redis.delete(k)
        with patch.object(
            parallel_search, "recall", side_effect=AssertionError("浏览不能触发检索")
        ):
            self.assertEqual(self.select().page.run_id, first.run_id)
        with patch.object(
            decision, "decide", side_effect=AssertionError("应复用数据库核实结论")
        ):
            again = self.select("recompute", requestId=uuid4().hex)
            self.assertEqual(again.calculation.status, "completed")
            self.assertEqual(again.calculation.reused, 2)
            self.assertNotEqual(again.page.run_id, first.run_id)
            self.assertFalse(
                self.service.acknowledge(self.jid, request)["acknowledged"]
            )
            self.assertEqual(again.page.content_rev, first.content_rev)
            self.assertFalse(project()["has_new"])

    def test_refresh_freezes_2000_jobs_and_resumes_from_a_durable_checkpoint(self):
        from app.core.search.indices import _write
        from app.schemas.recommendation.selection import RefreshRecruitingJobs
        from app.services.recommendation import lifecycle

        self.store.fact_engine = self.source.engine
        status = self.store.get(self.store.jobs, self.jid)["status"]
        jobs = list(range(50001, 52000))
        _write(
            self.es,
            self.store.jobs,
            {n: {"job_id": n, "status": status} for n in jobs}
            | {
                52000: {
                    "job_id": 52000,
                    "status": status,
                    "valid_until": "2020-01-01T00:00:00",
                }
            },
        )
        self.es.indices.refresh(index=self.store.jobs)
        request = RefreshRecruitingJobs(request_id=uuid4().hex)
        with patch.object(lifecycle._BULK, "submit"):
            batch = self.service.refresh_recruiting(request)
        self.assertEqual(batch["total"], 2000)
        bid = batch["batch_id"]
        key = lifecycle._namespace(self.store) + "active"
        self.redis.expire(key, 60)
        # New vacancies arriving after the click belong to the next refresh.
        _write(self.es, self.store.jobs, {52001: {"job_id": 52001, "status": status}})
        self.es.indices.refresh(index=self.store.jobs)
        # Exercise real ES PIT pagination and Redis checkpoints. Individual
        # computations are covered by the other tests, not benchmarked here.
        with patch.object(lifecycle, "_attempt", return_value="unchanged") as work:
            with patch.object(lifecycle, "monotonic", side_effect=[0, 0, 2]):
                lifecycle._drain(self.store, bid, budget_seconds=1)
            self.assertEqual(self.service.refresh_status(bid)["unchanged"], 3)
            self.assertGreater(self.redis.ttl(key), 60)
            lifecycle._drain(self.store, bid)
            self.assertCountEqual(
                [c.args[1] for c in work.call_args_list], [self.jid, *jobs]
            )
        final = self.service.refresh_status(bid)
        self.assertFalse(final["running"])
        self.assertEqual(final["unchanged"], 2000)
        self.assertFalse(self.redis.exists(key))
        self.assertEqual(self.service.refresh_recruiting(request), final)

    def test_foreground_and_vector_permits_are_shared_between_clients(self):
        from contextlib import ExitStack
        from time import perf_counter

        from app.services.recommendation import parallel_engine, parallel_vector

        self.store.fact_engine = self.source.engine
        prefix = self.prefix + ":recommend:capacity:"
        with ExitStack() as stack:
            for _ in range(3):
                stack.enter_context(
                    parallel_engine._permit(self.store, background=True)
                )
            self.assertFalse(self.redis.exists(prefix + "3"))
            with parallel_engine._permit(self.store, background=False):
                self.assertTrue(self.redis.exists(prefix + "3"))
            for n in range(2):
                stack.enter_context(
                    self.redis.lock(prefix + "d2:" + str(n), timeout=10)
                )
            with self.assertRaises(TimeoutError):
                parallel_vector._segments(
                    self.store, None, [], {}, perf_counter() + 0.12, 201
                )
        with patch.object(parallel_vector, "_nearest", return_value=[]) as nearest:
            parallel_vector._segments(self.store, None, [], {}, perf_counter() + 1, 201)
            nearest.assert_called_once()
        self.assertEqual(list(self.redis.scan_iter(match=prefix + "*")), [])

    def test_durable_bulk_refresh_and_retry_only_failed(self):
        from app.schemas.recommendation.selection import RefreshRecruitingJobs
        from app.services.recommendation import lifecycle

        self.store.fact_engine = self.source.engine

        def refresh(**options):
            request = RefreshRecruitingJobs(request_id=uuid4().hex, **options)
            batch = self.service.refresh_recruiting(request)
            self.assertEqual(
                self.service.refresh_recruiting(request)["batch_id"], batch["batch_id"]
            )
            until = monotonic() + 15
            while batch["running"] and monotonic() < until:
                sleep(0.05)
                batch = self.service.refresh_status(batch["batch_id"])
            self.assertFalse(batch["running"])
            self.assertEqual(
                batch["total"], sum(batch[k] for k in lifecycle._CATEGORIES)
            )
            return batch

        first = refresh()
        self.assertEqual(first["completed"], 1, first)
        current = self.select().page
        with patch.object(
            parallel_search,
            "recall",
            side_effect=parallel_search.IncompleteSearch("isolated failure"),
        ):
            failed = refresh()
            self.assertEqual(failed["failed"], 1, failed)
            self.assertEqual(self.select().page.run_id, current.run_id)
        repaired = refresh(retry_batch=failed["batch_id"])
        self.assertEqual(repaired["unchanged"], 1, repaired)
        self.assertEqual(refresh(retry_batch=repaired["batch_id"])["total"], 0)
        self.assertNotEqual(self.select().page.run_id, current.run_id)

    def test_reclaim_only_unreferenced_old_copies_preserving_rollback_and_feedback(
        self,
    ):
        from datetime import datetime, timedelta

        from app.dao.recommendation import windows as dao
        from app.models.recommendation import recommend_match_feedback as fb

        self.store.fact_engine = self.source.engine
        engine = self.source.engine
        scope = bytes.fromhex(run_cache.scope_of(self.cfg))
        oldest = self.select().page.run_id
        middle = self.select("recompute", requestId=uuid4().hex).page.run_id
        fresh = self.select("recompute", requestId=uuid4().hex).page.run_id
        with engine.begin() as conn:
            w = dao.w
            conn.execute(
                update(dao.windows)
                .where(w.scope_hash == scope)
                .values(updated_at=datetime.now() - timedelta(days=10))
            )
            known = dict(
                conn.execute(
                    select(w.request_key, w.id).where(w.scope_hash == scope)
                ).all()
            )
            item = conn.scalar(select(dao.i.id).where(dao.i.window_id == known[oldest]))
            conn.execute(
                fb.insert().values(
                    window_item_id=item,
                    request_key=str(uuid4()),
                    kind="fit",
                    verdict=1,
                    reason="审计",
                    created_by="9527",
                )
            )
        try:
            self.assertEqual(dao.reclaim_members(engine, scope, 0), 0)
            self.assertEqual(dao.reclaim_members(engine, scope, 30), 0)
            self.assertEqual(dao.reclaim_members(engine, scope, 7), 1)
            self.assertEqual(dao.reclaim_members(engine, scope, 7), 0)
            with engine.connect() as conn:
                rows = Counter(
                    conn.scalars(
                        select(dao.i.window_id).where(
                            dao.i.window_id.in_(known.values())
                        )
                    )
                )
                self.assertEqual(
                    rows, {known[oldest]: 1, known[middle]: 2, known[fresh]: 2}
                )
            self.assertEqual(self.select().page.run_id, fresh)
        finally:
            with engine.begin() as conn:
                conn.execute(delete(fb).where(fb.c.window_item_id == item))

    def test_missing_key_still_ranks_and_allows_inspection_of_missing_evidence(self):
        from app.schemas.recommendation.selection import (
            ReviewCandidate,
            ReviewCandidatesRequest,
        )

        self.store.fact_engine = self.source.engine
        policy = self.view.score_policy
        assignments = []
        for item in policy.items:
            row = {"requirement_id": item.requirement_id, "points": item.points}
            if item.check and item.check.key_group:
                row["check"] = item.check.model_copy(
                    update={"responsibility": "independent"}
                )
            assignments.append(row)
        self.source.job_service.save_score_policy(
            self.jid,
            UpdateScorePolicy(
                expected_portrait_token=self.view.change_token,
                expected_policy_version=0,
                request_id=uuid4().hex,
                match_points=policy.match_points,
                items=assignments,
            ),
        )
        self.sync("job")
        result = self.select()
        self.assertEqual(result.calculation.status, "completed")
        self.assertEqual(result.page.total, 2)
        self.assertEqual(result.page.funnel.overall.verified, 2)
        self.assertEqual(result.page.funnel.overall.recommended, 2)
        self.assertEqual(result.page.funnel.overall.missing_core, 2)
        all_people = []
        for n in range(1, 3):
            rows, count = self.service.review_candidates(
                self.jid,
                ReviewCandidatesRequest(pageSize=1, pageNo=n, runId=result.page.run_id),
            )
            self.assertEqual(count, 2)
            self.assertEqual(len(rows), 1)
            card = ReviewCandidate.model_validate(rows[0])
            self.assertEqual(card.status, "review")
            self.assertEqual(len(card.items), 1)
            self.assertEqual(card.items[0].state, "unknown")
            self.assertEqual(card.items[0].earned, 0)
            self.assertTrue(card.items[0].evidence_refs)
            all_people.append(int(card.talent_id))
        self.assertEqual(set(all_people), set(self.good))

    def test_auto_refill_requires_new_progress_and_does_not_advance_on_repricing(self):
        from datetime import datetime, timedelta

        from app.common.constants.database_constants import DATABASE_TIME_ZONE
        from app.services.recommendation import es_jobs, lifecycle, parallel_engine

        self.store.fact_engine = self.source.engine
        original = self.select().page
        self.assertEqual(original.total, 2)

        def target():
            doc = es_jobs.require_job(self.store, self.jid)
            with run_cache.for_store(self.store, doc) as window:
                row = window.dao.lookup()
                self.assertIsNotNone(row)
                return row

        row = target()
        cursor = row["progress"]["covered_progress"]
        self.assertGreater(cursor["es_seq"], 0)
        # A new person outside this job does not expire a well formed list.
        self.source.applicant()
        self.sync("talent")
        with patch.object(
            parallel_search,
            "recall",
            side_effect=AssertionError("不应在浏览或只调分时重新检索"),
        ):
            self.assertEqual(self.select().page.run_id, original.run_id)
            self.source.job_service.save_score_policy(
                self.jid,
                UpdateScorePolicy(
                    expected_portrait_token=self.view.change_token,
                    expected_policy_version=0,
                    match_points=70,
                    request_id=uuid4().hex,
                    items=[
                        {
                            "requirement_id": i.requirement_id,
                            "points": 35 if i.tier == "core" else 30 if n == 2 else 0,
                        }
                        for n, i in enumerate(self.view.score_policy.items)
                    ],
                ),
            )
            self.sync("job")
            state = lifecycle.tick(self.source.engine, self.cfg)
            self.assertEqual(state["completed"] + state["unchanged"], 1, state)
            updated = self.select()
            self.assertEqual(updated.page.total, 2)
            self.assertEqual(updated.calculation.reused, 2)
        snapshot = target()
        self.assertEqual(snapshot["progress"]["covered_progress"], cursor)
        self.assertEqual(
            snapshot["progress"]["recall_covered"], row["progress"]["recall_covered"]
        )
        self.assertEqual(
            snapshot["progress"]["last_searched_at"],
            row["progress"]["last_searched_at"],
        )
        now = datetime.now(DATABASE_TIME_ZONE)
        doc = es_jobs.require_job(self.store, self.jid)
        latest = parallel_engine.current_deps(self.store, doc)["progress"]
        self.assertGreater(latest["es_seq"], cursor["es_seq"])
        self.assertIsNone(lifecycle.due_reason(snapshot, latest, now))
        with self.source.engine.begin() as conn:
            progress = dict(
                snapshot["progress"],
                last_searched_at=(now - timedelta(hours=7)).isoformat(),
            )
            conn.execute(
                update(windows.recommend_window)
                .where(windows.recommend_window.c.id == snapshot["id"])
                .values(
                    progress=progress,
                    next_check_at=now.replace(tzinfo=None) - timedelta(minutes=1),
                )
            )
        due = target()
        self.assertIsNone(lifecycle.due_reason(due, cursor, now))
        self.assertEqual(lifecycle.due_reason(due, latest, now), "refill")
        one_left = dict(due, progress=dict(progress, count=199))
        self.assertEqual(lifecycle.due_reason(one_left, latest, now), "refill")
        self.assertIsNone(lifecycle.due_reason(one_left, cursor, now))
        self.assertIsNone(
            lifecycle.due_reason(
                dict(due, progress=dict(progress, count=200)), latest, now
            )
        )
        with patch.object(
            parallel_search, "recall", wraps=parallel_search.recall
        ) as searches:
            self.assertEqual(
                lifecycle.tick(self.source.engine, self.cfg)["completed"], 1
            )
            self.assertEqual(self.select().page.total, 3)
            self.assertEqual(
                sum(lifecycle.tick(self.source.engine, self.cfg).values()), 0
            )
            self.assertEqual(searches.call_count, 1)
        self.assertEqual(target()["progress"]["covered_progress"], latest)

    def test_sql_stale_lease_cannot_publish_and_partial_preserves_complete(self):
        from app.services.recommendation import es_jobs, parallel_engine

        self.store.fact_engine = self.source.engine
        doc = es_jobs.require_job(self.store, self.jid)
        deps = parallel_engine.current_deps(self.store, doc)
        with run_cache.for_store(self.store, doc) as cache:
            first, claimed = cache.claim(deps, uuid4().hex)
            self.assertTrue(claimed)
            follow, claimed = cache.claim(deps, uuid4().hex)
            self.assertFalse(claimed)
            self.assertEqual(follow, first)
            batch, values, _ = parallel_engine._compute(
                self.store, doc, cache, first, deps, force=True, encode=None
            )
            newer, _ = cache.claim(dict(deps, signature="replaced"), uuid4().hex)
            self.assertFalse(cache.commit(first, batch, values))
            self.assertIsNone(cache.current_id())
            cache.update(newer, status="failed", stage="测试替代已超时批次")
        complete = self.select()
        self.assertEqual(complete.page.total, 2)
        execute = parallel_search.recall

        def partial(*args, **kwargs):
            header, gates, people, queries, coverage = execute(*args, **kwargs)
            next(q for q in queries if q.route == "D2").fail("模拟近邻检索超时")
            return header, gates, people, queries, coverage

        with patch.object(parallel_search, "recall", side_effect=partial):
            again = self.select("recompute", requestId=uuid4().hex)
        self.assertEqual(again.calculation.status, "partial")
        self.assertIn("D2", again.calculation.stage)
        self.assertIn("模拟近邻检索超时", again.calculation.stage)
        self.assertEqual(again.page.run_id, complete.page.run_id)
        self.assertTrue(again.page.complete)
        self.assertEqual(again.page.content_rev, complete.page.content_rev)
        with run_cache.for_store(self.store, doc) as cache:
            row = cache.dao.lookup(again.calculation.run_id)
            self.assertEqual(row["run_state"], "partial")
            self.assertIsNone(row["active_slot"])
            self.assertIsNotNone(row["next_check_at"])

    def test_recompute_page_score_only_feedback_and_failure(self):
        with patch.object(decision, "decide", wraps=decision.decide) as count:
            first = self.select()
            self.assertEqual(first.calculation.status, "completed", first.calculation)
            p = first.page
            self.assertEqual((p.total, len(p.items), count.call_count), (2, 1, 2))
            self.assertEqual(p.funnel.overall.recommended, 2)
            self.assertEqual(len(p.funnel.routes), 6)
            self.assertEqual(p.items[0].score_breakdown.status, "eligible")
            self.assertIn(
                "整理数据", p.items[0].score_breakdown.evidence_refs[0].excerpt
            )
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
                        "points": 30 if x.tier == "core" else 40 if index == 2 else 0,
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
            self.assertEqual(reranked.page.items[0].score, 100)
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
            self.assertEqual(count.call_count, 2)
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
            self.assertEqual(count.call_count, 2)
        with patch.object(
            parallel_search,
            "recall",
            side_effect=parallel_search.IncompleteSearch("isolated failure"),
        ):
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
        store.fact_engine = self.source.engine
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

    def test_all_near_title_bands_have_the_expected_es_order(self):
        from itertools import product

        from app.common.util.search_document import recall_tie
        from app.core.search.indices import _write
        from app.services.recommendation import parallel_queries
        from app.services.talent.search import material_summary

        baseline = {
            "titles": ["渠道负责人"],
            "nearby": ["near"],
            "aliases": ["渠道经理"],
            "industries": ["retail"],
            "key_actions": [{"action": "开发", "objects": ["经销商"]}],
            "other_duties": [
                [{"action": verb}] for verb in ("谈判", "签约", "回款", "指导")
            ],
            "business_codes": ["milk"],
            "business": [],
        }
        # Exercise the ES query itself, including the maximum over repeated
        # episodes, the next three duties and a fourth duty that must not count.
        bands = list(product(range(3), range(2), range(4), range(2)))
        docs = {}
        for i, (core, title, count, scene) in enumerate(bands, 40100):
            hints = [
                "开发经销商" if core == 2 else "开发" if core else "维护",
                "指导",
                *["谈判", "签约", "回款"][:count],
            ]
            episode = {
                "kind": "work",
                "position_code": "near",
                "position": "渠道经理" if title else "业务经理",
                "employer_industry_codes": ["retail"],
                "activities": "。".join(hints),
                "business_codes": ["milk"] if scene else [],
            }
            docs[i] = {
                "talent_id": i,
                "active": True,
                "proof_key": str(i),
                "recall_tie": recall_tie(i),
                "experiences": [episode | {"scope_id": str(k)} for k in range(2)],
            }
            material_summary(docs[i])
        _write(self.es, self.store.talents, docs)
        self.es.indices.refresh(index=self.store.talents)
        q = parallel_queries.Query(
            "A2", "all-bands", 200, body=parallel_queries._industry(baseline, True)
        )
        pit = self.es.open_point_in_time(index=self.store.talents, keep_alive="30s")
        token = {"id": pit["id"], "keep_alive": "30s"}
        try:
            parallel_search._search(
                self.store, token, {"terms": {"talent_id": list(docs)}}, [q]
            )
        finally:
            self.es.close_point_in_time(id=token["id"])
        self.assertEqual(q.status, "completed", q.reason)
        by_band = {band: q.hits[i]["score"] for i, band in enumerate(bands, 40100)}
        self.assertEqual(len(by_band), 48)
        self.assertEqual(by_band[(2, 1, 2, 1)], 64 + 45)
        for a, b in product(bands, repeat=2):
            self.assertEqual(by_band[a] > by_band[b], a > b, (a, b))

    def test_sector_hints_stay_in_one_job_and_follow_explicit_sector(self):
        from app.common.util.search_document import recall_tie
        from app.core.search.indices import _write
        from app.services.recommendation import parallel_queries
        from app.services.talent.search import material_summary

        baseline = {
            "titles": ["渠道负责人"],
            "nearby": ["near"],
            "aliases": [],
            "industries": ["retail"],
            "key_actions": [{"action": "开发", "objects": ["经销商"]}],
            "business_codes": [],
            "business": [],
        }
        sector = {"employer_industry_codes": ["retail"]}
        hint = {"employer_industry_hint_code": "retail", "activities": "开发经销商"}
        exact = {"position": "渠道负责人", "position_hint_code": "near"}
        close = {"position": "区域渠道专员", "position_hint_code": "near"}
        cases = {
            41001: [sector | exact],
            41002: [hint | exact],
            41003: [sector | close],
            41004: [hint | close],
            41005: [hint, exact, close],
            41006: [hint | close | {"kind": "project"}],
        }
        docs = {}
        for i, episodes in cases.items():
            docs[i] = {
                "talent_id": i,
                "active": True,
                "proof_key": str(i),
                "recall_tie": recall_tie(i),
                "experiences": [
                    {"scope_id": str(k), "kind": "work"} | episode
                    for k, episode in enumerate(episodes)
                ],
            }
            material_summary(docs[i])
        _write(self.es, self.store.talents, docs)
        self.es.indices.refresh(index=self.store.talents)
        lanes = [
            parallel_queries.Query(
                name, "hints", 200, body=parallel_queries._industry(baseline, near)
            )
            for name, near in (("A1", False), ("A2", True))
        ]
        pit = self.es.open_point_in_time(index=self.store.talents, keep_alive="30s")
        token = {"id": pit["id"], "keep_alive": "30s"}
        try:
            parallel_search._search(
                self.store, token, {"terms": {"talent_id": list(docs)}}, lanes
            )
        finally:
            self.es.close_point_in_time(id=token["id"])
        for lane, ids in zip(lanes, ([41001, 41002], [41003, 41004]), strict=True):
            self.assertEqual(lane.status, "completed", lane.reason)
            self.assertEqual(list(lane.hits), ids)
            self.assertEqual([hit["score"] for hit in lane.hits.values()], [64, 44])

    def test_es_top_200_is_ranked_per_route_before_fetch_and_repeatable(self):
        from app.common.util.search_document import recall_tie
        from app.core.search.indices import _write
        from app.services.recommendation import parallel_queries

        job = self.store.get(self.store.jobs, self.jid)
        baseline = job["execution_plan"]["baseline"]
        baseline.update(
            titles=["渠道负责人"],
            aliases=["渠道经理"],
            industries=["retail"],
            nearby=["near"],
            business=[],
            business_codes=[],
            actions=["开发"],
            skills=["reports"],
            key_actions=[{"action": "开发", "objects": ["经销商"]}],
            other_actions=[],
            other_duties=[],
            skill_groups=[["reports"], ["excel"], ["tables"]],
        )
        ids = list(range(50001, 50206))
        # Index the six weakest applicants first, forcing the search engine to
        # find and rank higher ids. A different role episode supplies A2.
        tie = ids[:6]
        mid = ids[6]
        strong = ids[7:]
        docs = {}
        for i in ids:
            verb = (
                "开发经销商" if i in strong else "开发渠道" if i == mid else "渠道维护"
            )
            work = {
                "kind": "work",
                "employer_industry_codes": ["retail"],
                "activities": verb,
            }
            docs[i] = {
                "talent_id": i,
                "recall_tie": recall_tie(i),
                "proof_key": f"proof-{i}",
                "active": True,
                "experiences": [
                    work | {"scope_id": "main", "position": "渠道负责人"},
                    work
                    | {
                        "scope_id": "near",
                        "position": "渠道经理" if i in tie else "销售",
                        "position_code": "near",
                    },
                ],
                "skills": ["reports", "excel", "tables"] if i in tie else ["reports"],
                "practiced_skills": [] if i in tie else ["reports"],
            }
        from app.services.talent.search import material_summary

        for row in docs.values():
            material_summary(row)
        _write(self.es, self.store.talents, docs)
        self.es.indices.refresh(index=self.store.talents)

        def search():
            queries = [
                q
                for q in parallel_queries.requests(job, self.store.today)
                if q.route in ("A1", "A2", "B2", "C2")
            ]
            hard = {"terms": {"talent_id": ids}}
            pit = self.es.open_point_in_time(index=self.store.talents, keep_alive="30s")
            token = {"id": pit["id"], "keep_alive": "30s"}
            try:
                coverage = parallel_search._search(self.store, token, hard, queries)
                self.assertEqual(coverage["scope"], 205)
                self.assertTrue(all(q.status == "completed" for q in queries))
                return {q.route: q for q in queries}
            finally:
                self.es.close_point_in_time(id=token["id"])

        first = search()
        self.assertEqual(set(first), {"A1", "A2", "B2", "C2"})
        self.assertEqual(len(first["B2"].hits), 199)
        winners = sorted(tie, key=lambda i: (recall_tie(i), i))
        for name, last, top in (("A1", 64, 96), ("A2", 72, 96), ("C2", 3, 4)):
            lane = first[name]
            self.assertEqual(lane.depth, 201)
            self.assertGreaterEqual(lane.total, 201)
            self.assertTrue(lane.truncated)
            self.assertTrue(lane.boundary["tied"])
            self.assertEqual(lane.boundary["last"], last)
            self.assertEqual(lane.boundary["following"], last)
            self.assertEqual(lane.hits[strong[-1]]["score"], top)
            self.assertEqual(list(lane.hits)[-2:], winners[:2])
            selected = parallel_search.combine([lane])
            self.assertEqual(len(selected), 200)
            self.assertEqual(set(selected), {*strong, mid, winners[0]})
            self.assertEqual(selected[winners[0]]["ranks"][name], 200)
        self.assertEqual(first["A2"].hits[mid]["score"], 64 + 16)
        self.assertEqual(first["A2"].hits[mid]["scope_keys"], ["near"])
        # Same content in a different insertion order has identical cutoff.
        _write(self.es, self.store.talents, dict(reversed(docs.items())))
        self.es.indices.refresh(index=self.store.talents)
        for name, lane in search().items():
            self.assertEqual(list(first[name].hits), list(lane.hits), name)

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
            skill_groups=[["confirmed"]],
            key_actions=[],
            other_actions=[],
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
                ("B2", {a, b}),
                ("C2", {a}),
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
                "skill_groups",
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

        original = decision.decide
        seen = 0

        def partial(template, findings):
            nonlocal seen
            seen += 1
            if seen == 2:
                raise ValueError("synthetic material error")
            return original(template, findings)

        with patch.object(decision, "decide", side_effect=partial):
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
        with patch.object(decision, "decide", wraps=decision.decide):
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
        with patch.object(decision, "decide", wraps=decision.decide) as calls:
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

    def test_reviewed_numeric_fact_and_raw_clue_share_d1_and_stable_mapping(self):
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
            self.assertEqual(set(requested), {"D1"})
            task = requested["D1"]
            self.assertEqual(task.material_count, covered)
            # A literal passage is a retrieval clue even when the structured comparison fails.
            self.assertEqual(task.status, "completed", task.reason)
            self.assertEqual(set(task.hits), expected | {owner})
            facts = Verifier(job, head, gates, self.store.today).verify(people[owner])
            return facts.get(key)

        key = publish(8)
        self.assertEqual(check(key, set(), covered=0)["state"], "supported")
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
            for name in ["D1"]:
                self.assertEqual(lanes[name].status, "completed", lanes[name].reason)
                self.assertEqual(
                    lanes[name].material_count, 1 if key == combined.id else 2
                )
                self.assertIn(expected, lanes[name].hits)
                # The exact structured match precedes any raw-only clues.
                self.assertEqual(lanes[name].hits[expected]["rank"], 1, (name, key))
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
        for name in ["D1"]:
            self.assertEqual(lanes[name].material_count, 2)
            self.assertEqual(set(lanes[name].hits), {first, second})
            self.assertLess(
                lanes[name].hits[first]["rank"], lanes[name].hits[second]["rank"]
            )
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
