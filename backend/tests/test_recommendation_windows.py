import os
import unittest
from datetime import datetime
from hashlib import sha256
from unittest.mock import Mock, patch
from uuid import uuid4

from cryptography.fernet import Fernet
from fastapi.testclient import TestClient
from sqlalchemy import delete, select, text, update

from app.common.enums.recommendation_enums import RecommendationDecision
from app.common.enums.resume_enums import ResumeStatus
from app.common.util.database_util import database_now, inserted
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.dao.job.portrait import JobPortraitDAO
from app.dao.talent.construction import mark_profile_pending
from app.dao.talent.profile import refresh_resume_portrait_knowledge
from app.models.job import (
    job as job_table,
)
from app.models.job import (
    job_basic,
    job_portrait,
    job_portrait_requirement,
    job_portrait_requirement_evidence,
    job_portrait_requirement_term,
    job_qualification,
    job_work_address,
)
from app.models.knowledge import ops_kb_mapping_occurrence
from app.models.recommendation import (
    recommend_match,
    recommend_match_feedback,
    recommend_match_item,
    recommend_window,
    recommend_window_item,
)
from app.models.resume import (
    resume,
    resume_archive_state,
    resume_basic,
    resume_education,
    resume_intent,
    resume_work_experience,
)
from app.models.system import sys_operation_log
from app.models.talent import (
    talent,
    talent_contact_preference,
    talent_portrait,
    talent_portrait_evidence,
    talent_portrait_finding,
    talent_portrait_signal,
    talent_resume,
)
from app.schemas.recommendation.fit import RequirementResult
from app.schemas.talent.profile import ProfileEvidence
from app.services.job.service import JobService
from app.services.knowledge.skill_candidates import (
    Observation,
    publish_skill_candidates,
)
from app.services.recommendation import windows as recommendation
from app.services.recommendation.search_projection import candidate_rows
from app.services.resume.archive import ArchiveService
from app.services.talent.profile.worker import ProfileWorker
from tests.recommendation_reference import reference_app


class RecommendationOrderingTests(unittest.TestCase):
    def test_verified_totals_precede_priority_buckets_and_intent(self):
        def result(label, tier, priority, *, proof=True, group=None):
            return RequirementResult(
                requirement=label,
                required=tier == "hard",
                tier=tier,
                priority=priority,
                experience_group=group,
                state="supported",
                observation=label,
                evidence=[
                    ProfileEvidence(
                        source_type="resume_work_experience",
                        resume_id="1",
                        revision=1,
                        record_id="3",
                        snippet=label,
                    )
                ]
                if proof
                else [],
            )

        def candidate(talent_id, intent, results):
            _, preferred, tags = recommendation._ranking_hits(results)
            return {
                "talent_id": talent_id,
                "score_detail": {
                    "preferred_hits": preferred,
                    "tag_hits": tags,
                    "intent_status": intent,
                },
            }

        hard = result("学位", "hard", 3)
        lower = result("仓储规划", "preferred", 1)
        another = result("安全作业", "preferred", 1)
        higher = result("扫码设备", "preferred", 3)
        tags = [result(f"关键词{i}", "tag", 3) for i in range(5)]
        rows = [
            candidate(1, "aligned", [hard, *tags]),
            candidate(2, "unknown", [hard, higher, *tags]),
            candidate(3, "aligned", [hard, higher]),
            candidate(4, "aligned", [hard, higher, tags[0]]),
            candidate(5, "different", [hard, lower, another]),
            candidate(6, "aligned", [hard, lower, *tags]),
            candidate(
                7,
                "different",
                [hard, higher, result("一", "tag", 1), result("二", "tag", 1)],
            ),
        ]
        self.assertEqual(
            [row["talent_id"] for row in sorted(rows, key=recommendation._match_order)],
            [5, 2, 6, 7, 4, 3, 1],
        )
        other_hard = result("工作年限", "hard", 2)
        for state, proof, expected in (
            ("supported", True, RecommendationDecision.ELIGIBLE),
            ("supported", False, RecommendationDecision.UNKNOWN),
            ("partial", True, RecommendationDecision.UNKNOWN),
            ("unknown", False, RecommendationDecision.UNKNOWN),
            ("gap", True, RecommendationDecision.EXCLUDED),
            ("gap", False, RecommendationDecision.UNKNOWN),
        ):
            with self.subTest(state=state, proof=proof):
                self.assertEqual(
                    recommendation._qualification_decision(
                        [
                            hard,
                            other_hard.model_copy(
                                update={
                                    "state": state,
                                    "evidence": other_hard.evidence if proof else [],
                                }
                            ),
                            higher,
                            *tags,
                        ]
                    ),
                    expected,
                )
        verified, preferred, tag_hits = recommendation._ranking_hits(
            [
                result("自动补全", "preferred", 3, proof=False),
                result("仓储规划", "preferred", 1, group="same-episode"),
                result("安全作业", "preferred", 2, group="same-episode"),
                result("补充线索", "tag", 3, proof=False, group="same-episode"),
            ]
        )
        self.assertEqual(
            [item.requirement for item in verified], ["仓储规划", "安全作业"]
        )
        self.assertEqual((preferred, tag_hits), ([0, 1, 0], [0, 0, 0]))

    def test_ranked_pages_select_the_global_top_200_before_slicing_and_refilling(self):
        # Alternate strong and weak candidates across batches, with the best last.
        pool = [
            {
                "talent_id": owner,
                "score_detail": {
                    "preferred_hits": [0, owner % 3, 0],
                    "tag_hits": [0, 0, owner % 5],
                    "occupational_hits": {
                        "same_position" if owner % 2 else "role_family": "销售"
                    },
                },
            }
            for owner in range(1, 502)
        ]
        pool[-1]["score_detail"]["preferred_hits"] = [0, 3, 0]
        expected = sorted(
            range(1, 501),
            key=lambda owner: (-(owner % 3), -(owner % 5), -(owner % 2), owner),
        )
        expected.insert(0, 501)
        for matched in (None, 501):
            actual = []
            for number in range(1, 5):
                page = recommendation._RankedPage(number, 50)
                for row in pool:
                    if row["talent_id"] != matched:
                        page.add(row)
                page_no, items = page.page()
                self.assertEqual((page_no, page.total), (number, 200))
                actual.extend((item["position"], item["talent_id"]) for item in items)
            top = expected[:200] if matched is None else expected[1:201]
            self.assertEqual(actual, list(enumerate(top, start=1)))

    def test_tied_hits_use_intent_then_fusion_then_id(self):
        def candidate(owner, intent, fusion):
            return {
                "talent_id": owner,
                "score_detail": {"intent_status": intent},
                "recall_score": fusion,
            }

        rows = [
            candidate(1, "unknown", 0.1),
            candidate(2, "aligned", 0),
            candidate(4, "aligned", 0.05),
            candidate(3, "aligned", 0.05),
        ]
        self.assertEqual(
            [row["talent_id"] for row in sorted(rows, key=recommendation._match_order)],
            [3, 4, 2, 1],
        )

    def test_missing_or_unverified_cached_hard_rows_cannot_fill_a_seat(self):
        self.assertEqual(
            recommendation._qualification_decision([], {"11"}),
            RecommendationDecision.UNKNOWN,
        )
        valid = {
            "requirementId": "11",
            "state": "supported",
            "required": True,
            "evidence": [{"sourceType": "resume_basic", "snippet": "工作 36 个月"}],
        }
        for detail in (
            {},
            {"requirements": []},
            {"requirements": [valid | {"required": False}]},
            {"requirements": [valid | {"state": "partial"}]},
            {"requirements": [valid | {"evidence": []}]},
            {"requirements": [valid | {"evidence": [{"sourceType": "resume_basic"}]}]},
            {"requirements": [valid | {"evidence": [{"snippet": "  "}]}]},
            {"requirements": [valid | {"requirementId": "12"}]},
        ):
            with self.subTest(detail=detail):
                self.assertFalse(
                    recommendation._cached_qualification_is_supported(detail, {"11"})
                )
        self.assertTrue(
            recommendation._cached_qualification_is_supported(
                {"requirements": [valid]}, {"11"}
            )
        )
        self.assertTrue(
            recommendation._cached_qualification_is_supported(
                {"requirements": []}, set()
            )
        )


@unittest.skipUnless(
    os.getenv("RESUME_WORKFLOW_TEST_URL"), "Requires an isolated migrated MySQL schema"
)
class RecommendationWindowMySQLTests(unittest.TestCase):
    def setUp(self):
        settings = Settings(
            database_url=os.environ["RESUME_WORKFLOW_TEST_URL"],
            # Search integration tests opt in with their own prefix.
            recommendation_es_prefix=None,
            recommendation_vector_enabled=True,
            recommendation_funnel_enabled=True,
            resume_data_key=Fernet.generate_key().decode(),
        )
        self.settings = settings
        url = settings.require_database_url()
        self.assertIn(url.host, {"127.0.0.1", "localhost", "::1"})
        self.assertNotEqual(url.database, Settings().require_database_url().database)
        self.engine = database_engine(settings)
        self.addCleanup(self.engine.dispose)
        self.marker = f"window-test-{uuid4().hex}"
        # Synthetic skill names must not look like private phone numbers.
        alphabet = str.maketrans("0123456789", "ghijklmnop")
        self.names = [
            prefix + uuid4().hex[:10].translate(alphabet)
            for prefix in ("ProofTool", "ExtraTool")
        ]
        self.codes = [f"SK{uuid4().hex[:10].upper()}" for _ in self.names]
        self.owners = {}
        self.jobs = {}
        self.addCleanup(self.remove_fixtures)
        self.worker = ProfileWorker(self.engine, self.marker)
        self.archive = ArchiveService(self.engine, settings, self.marker)
        job_service = self.job_service = JobService(
            self.engine, settings, intake=object()
        )
        self.client = self.enterContext(
            TestClient(
                reference_app(
                    Mock(
                        engine=self.engine,
                        settings=settings,
                        save_profile=self.archive.save_profile,
                    ),
                    job_service=job_service,
                )
            )
        )
        self.lexical = self.enterContext(
            patch.object(recommendation, "lexical_candidates", return_value=[])
        )

        # Exercise the real query and pipeline without processing rows other fixtures own.
        def scoped_candidates(connection, today, *, owners=None, **kwargs):
            allowed = (
                set(self.owners)
                if owners is None
                else set(self.owners).intersection(owners)
            )
            return (
                candidate_rows(connection, today, owners=allowed, **kwargs)
                if allowed
                else []
            )

        self.enterContext(
            patch.object(
                recommendation, "candidate_rows", side_effect=scoped_candidates
            )
        )
        with self.engine.begin() as c:
            c.execute(
                text(
                    "INSERT INTO kb_skill(concept_code,concept_name,skill_kind) VALUES (:code,:name,'TOOL')"
                ),
                [
                    {"code": code, "name": name}
                    for code, name in zip(self.codes, self.names, strict=True)
                ],
            )

    def remove_fixtures(self):
        with self.engine.begin() as c:
            i, w, m = recommend_window_item.c, recommend_window.c, recommend_match.c
            windows = select(w.id).where(w.job_id.in_(self.jobs))
            items = select(i.id).where(i.window_id.in_(windows))
            for table in (recommend_match_feedback, recommend_match_item):
                c.execute(delete(table).where(table.c.window_item_id.in_(items)))
            c.execute(delete(recommend_window_item).where(i.window_id.in_(windows)))
            c.execute(delete(recommend_window).where(w.job_id.in_(self.jobs)))
            c.execute(delete(recommend_match).where(m.job_id.in_(self.jobs)))
            for job, (profile, task, snapshot) in self.jobs.items():
                for table in (job_basic, job_qualification, job_work_address):
                    c.execute(delete(table).where(table.c.job_id == job))
                requirements = select(job_portrait_requirement.c.id).where(
                    job_portrait_requirement.c.job_profile_id == profile
                )
                for table in (
                    job_portrait_requirement_evidence,
                    job_portrait_requirement_term,
                ):
                    c.execute(
                        delete(table).where(table.c.requirement_id.in_(requirements))
                    )
                c.execute(
                    delete(job_portrait_requirement).where(
                        job_portrait_requirement.c.job_profile_id == profile
                    )
                )
                c.execute(
                    text("DELETE FROM job_portrait WHERE id=:id"), {"id": profile}
                )
                c.execute(
                    text("DELETE FROM parse_snapshot WHERE batch_type=2 AND id=:id"),
                    {"id": snapshot},
                )
                c.execute(
                    text("DELETE FROM parse_task WHERE batch_type=2 AND id=:id"),
                    {"id": task},
                )
                c.execute(text("DELETE FROM job WHERE id=:id"), {"id": job})
            profiles = select(talent_portrait.c.id).where(
                talent_portrait.c.talent_id.in_(list(self.owners))
            )
            for table in (
                talent_portrait_evidence,
                talent_portrait_signal,
                talent_portrait_finding,
            ):
                c.execute(delete(table).where(table.c.profile_id.in_(profiles)))
            c.execute(
                delete(talent_portrait).where(
                    talent_portrait.c.talent_id.in_(list(self.owners))
                )
            )
            c.execute(
                delete(talent_resume).where(
                    talent_resume.c.talent_id.in_(list(self.owners))
                )
            )
            c.execute(
                delete(sys_operation_log).where(
                    sys_operation_log.c.domain == "talent",
                    sys_operation_log.c.subject_id.in_(list(self.owners)),
                )
            )
            c.execute(
                delete(ops_kb_mapping_occurrence).where(
                    ops_kb_mapping_occurrence.c.source_resume_id.in_(
                        list(self.owners.values())
                    )
                )
            )
            for table in (
                resume_archive_state,
                resume_basic,
                resume_intent,
                resume_work_experience,
            ):
                c.execute(
                    delete(table).where(
                        table.c.resume_id.in_(list(self.owners.values()))
                    )
                )
            c.execute(
                delete(talent_contact_preference).where(
                    talent_contact_preference.c.talent_id.in_(list(self.owners))
                )
            )
            c.execute(delete(talent).where(talent.c.id.in_(list(self.owners))))
            c.execute(delete(resume).where(resume.c.id.in_(list(self.owners.values()))))
            c.execute(
                text("DELETE FROM kb_skill WHERE concept_code=:code"),
                [{"code": code} for code in self.codes],
            )

    def applicant(
        self,
        *,
        months=36,
        practice="together",
        industry=None,
        position="业务数据专员",
        department_name=None,
        demographics=None,
    ):
        source = uuid4().hex
        with self.engine.begin() as c:
            doc = inserted(
                c,
                resume,
                channel_code=100,
                source_key=source,
                sha256=sha256(source.encode()).hexdigest(),
                status=ResumeStatus.PARSED,
                fetched_at=datetime(2024, 1, 1),
            )
            c.execute(
                resume_archive_state.insert().values(
                    resume_id=doc,
                    confirmed_at=datetime(2024, 1, 1),
                    revision=1,
                )
            )
            owner = inserted(c, talent, resume_primary_id=doc)
            self.owners[owner] = doc
            inserted(
                c,
                talent_resume,
                talent_id=owner,
                resume_id=doc,
                bind_method=1,
                bind_reason={},
            )
            inserted(
                c,
                resume_basic,
                resume_id=doc,
                name="推荐用合成候选人",
                total_work_months=months,
                **(demographics or {}),
            )
            if practice != "none":
                quotes = [f"使用{self.names[0]}整理数据。"]
                if practice == "duties":
                    quotes = ["负责整理数据。负责编制月报。"]
                elif practice == "together":
                    quotes[0] += f"使用{self.names[1]}编制月报。"
                elif practice == "separate":
                    quotes.append(f"使用{self.names[1]}编制月报。")
                for index, responsibilities in enumerate(quotes):
                    inserted(
                        c,
                        resume_work_experience,
                        resume_id=doc,
                        sort_no=index,
                        company_name=f"合成任职{index}",
                        industry_name=industry,
                        position_title=position,
                        department_name=department_name,
                        responsibilities=responsibilities,
                    )
            refresh_resume_portrait_knowledge(c, doc)
            mark_profile_pending(c, owner, self.marker)
        self.publish(owner)
        return owner

    def publish(self, owner):
        status, staged = self.worker._stage(owner)
        self.assertEqual(status, "staged")
        self.assertEqual(
            self.worker._publish(staged, self.worker._generate(staged)), "published"
        )

    def test_parallel_first_windows_do_not_lock_other_jobs_and_one_job_has_one_lease(
        self,
    ):
        from concurrent.futures import ThreadPoolExecutor
        from threading import Barrier

        from sqlalchemy import event

        from app.dao.recommendation.windows import WindowDAO

        scope = bytes.fromhex(uuid4().hex * 2)
        jobs = [self.job() for _ in range(3)]
        with self.engine.connect() as conn:
            docs = {
                jid: {
                    "job_id": jid,
                    "title": "并行刷新",
                    "facts_token": 1,
                    "portrait_token": conn.scalar(
                        text("SELECT change_token FROM job_portrait WHERE job_id=:id"),
                        {"id": jid},
                    ),
                    "policy_version": 0,
                    "rules_version": "test",
                }
                for jid in jobs
            }

        def claim(jid):
            run = uuid4().hex
            data = {
                "actor": "test",
                "state": {"signature": "same", "progress": {"run_id": run}},
                "limit": 200,
            }
            return WindowDAO(self.engine, scope, docs[jid]).claim(
                data, run, seconds=60, manual=True
            )

        # All three first claims have read an empty target range. With default
        # InnoDB next-key locking these inserts used to deadlock one another.
        ready = Barrier(len(jobs), timeout=8)
        arrivals = []

        def rendezvous(conn, cursor, statement, parameters, context, many):
            if statement.startswith("INSERT INTO recommend_window "):
                arrivals.append(ready.wait())

        with ThreadPoolExecutor(max_workers=3) as pool:
            event.listen(self.engine, "before_cursor_execute", rendezvous)
            try:
                first = list(pool.map(claim, jobs))
            finally:
                event.remove(self.engine, "before_cursor_execute", rendezvous)
            self.assertCountEqual(arrivals, range(len(jobs)))
            self.assertTrue(all(created for _, created in first))
            same = list(pool.map(claim, [jobs[0]] * 3))
            self.assertEqual(same, [(first[0][0], False)] * 3)

    def job(
        self,
        *,
        title="业务数据专员",
        min_years=2,
        skill_kind="tool",
        manual_hard=None,
        editable_review=False,
        demographic_labels=(),
    ):
        with self.engine.begin() as c:
            job = c.execute(
                text("""
                INSERT INTO job(source_system,source_job_key,facts_token,confirmed_at,status)
                VALUES (:marker,:key,1,CURRENT_TIMESTAMP,2)
                """),
                {
                    "marker": self.marker,
                    "key": uuid4().hex,
                },
            ).lastrowid
            c.execute(
                job_basic.insert().values(job_id=job, title=f"{title}（{self.marker}）")
            )
            if min_years is not None:
                c.execute(
                    job_qualification.insert().values(
                        job_id=job, qualifications=[f"{min_years} 年以上工作经验"]
                    )
                )
            task = c.execute(
                text("""
                INSERT INTO parse_task(batch_type, submitted_at, total_count, succeeded_count, batch_status)
                VALUES (2,CURRENT_TIMESTAMP,1,1,3)
            """),
            ).lastrowid
            snapshot = c.execute(
                text("""
                INSERT INTO parse_snapshot(
                    batch_type, parse_task_id, instance_id, input_id, source_version, ingest_method, input_text,
                    sha256, attempt_no, status, parser_version, parsed_json, quality_status
                ) VALUES (2,:task,:job,:job,'1',1,'模拟岗位要求',:digest,1,3,'recommendation-fixture',JSON_OBJECT(),1)
            """),
                {
                    "task": task,
                    "job": job,
                    "digest": sha256(self.marker.encode()).hexdigest(),
                },
            ).lastrowid
            profile = c.execute(
                text("INSERT INTO job_portrait(job_id) VALUES (:job)"),
                {"job": job},
            ).lastrowid
            self.jobs[job] = profile, task, snapshot
            c.execute(
                text("UPDATE job SET parse_snapshot_id=:snapshot WHERE id=:job"),
                {"job": job, "snapshot": snapshot},
            )
            self.publish_job_portrait(
                c,
                job,
                profile,
                1,
                min_years=min_years,
                skill_kind=skill_kind,
                manual_hard=manual_hard,
                editable_review=editable_review,
                demographic_labels=demographic_labels,
            )
        return job

    def publish_job_portrait(
        self,
        conn,
        job,
        profile,
        facts_token,
        *,
        min_years=2,
        skill_kind="tool",
        manual_hard=None,
        editable_review=False,
        demographic_labels=(),
    ):
        change_token = uuid4().hex
        proof = [
            {
                "source_table": "job",
                "source_id": str(job),
                "field": "title",
                "quote": "测试依据",
            }
        ]
        rows = [
            {
                "tier": "hard" if index == 0 else "preferred",
                "dimension": "skill_method",
                "kind": skill_kind,
                "label": name,
                "concept_code": code,
                "experience_group": "same-delivery",
                "basis": "explicit",
                "evidence": proof,
            }
            for index, (code, name) in enumerate(
                zip(self.codes, self.names, strict=True)
            )
        ]
        if min_years is not None:
            rows.append(
                {
                    "tier": "hard",
                    "dimension": "basic",
                    "kind": "work_years",
                    "label": "工作经验",
                    "min_value": min_years,
                    "unit": "year",
                    "basis": "explicit",
                    "evidence": proof,
                }
            )
        if manual_hard:
            rows.append(
                {
                    "tier": "hard",
                    "dimension": "basic",
                    "kind": "candidate_stage",
                    "label": manual_hard,
                    "basis": "explicit",
                    "evidence": proof,
                }
            )
        if editable_review:
            rows.append(
                {
                    "tier": "tag",
                    "dimension": "experience_project",
                    "kind": "experience",
                    "label": "客户投诉或退款处理经验",
                    "basis": "explicit",
                    "evidence": proof,
                }
            )
            rows.append(
                {
                    "tier": "tag",
                    "dimension": "basic",
                    "kind": "school_tier",
                    "label": "双一流",
                    "basis": "explicit",
                    "evidence": proof,
                }
            )
        rows.extend(
            {
                "tier": "preferred",
                "dimension": "risk",
                "kind": kind,
                "label": label,
                "basis": "explicit",
                "evidence": [proof[0] | {"quote": label}],
            }
            for kind, label in demographic_labels
        )
        versions = JobPortraitDAO(conn)._publish_conditions(
            profile,
            job,
            change_token,
            rows,
            self.marker,
            resolve=False,
        )
        conn.execute(
            update(job_portrait)
            .where(job_portrait.c.id == profile)
            .values(
                facts_token=facts_token,
                change_token=change_token,
                input_digest=sha256(change_token.encode()).digest(),
                model_version="fixture",
                producer_version="fixture",
                published_producer_version="fixture",
                state=3,
                **versions,
            )
        )
        return change_token

    def open(self, job, size=2):
        return self.client.post(
            f"/v1/recommendations/jobs/{job}/windows",
            json={"size": size},
        )

    def envelope(self, response):
        self.assertEqual(response.status_code, 200, response.text)
        return response.json()["data"]

    def match_rows(self, job):
        with self.engine.connect() as c:
            return {
                row["talent_id"]: row
                for row in c.execute(
                    select(recommend_match).where(recommend_match.c.job_id == job)
                ).mappings()
            }

    def seat_rows(self, window_id):
        with self.engine.connect() as connection:
            item = recommend_window_item.c
            return (
                connection.execute(
                    select(
                        item.talent_id, item.decision, item.position, item.match_id
                    ).where(item.window_id == int(window_id))
                )
                .mappings()
                .all()
            )

    def assert_no_review_payload(self, window):
        for candidate in window["items"]:
            self.assertNotIn("missingRequirements", candidate)
            for requirement in candidate["requirements"]:
                self.assertNotIn("reviewQuestion", requirement)
        self.assertFalse(
            {
                "unknownCount",
                "excludedCount",
                "pending",
                "exclusionReasons",
                "pendingConditions",
            }
            & window.keys()
        )

    def test_hard_unknown_gap_and_stable_refill_from_the_frozen_pool(self):
        job = self.job()
        unknown = self.applicant(months=None)
        gap = self.applicant(months=12)
        first = self.applicant()
        keep = self.applicant(practice="separate")
        next_one = self.applicant(practice="separate")
        last = self.applicant(practice="separate")
        opening = self.envelope(self.open(job))
        window = f"/v1/recommendations/windows/{opening['id']}"
        self.assert_no_review_payload(opening)
        seats = self.seat_rows(opening["id"])
        self.assertEqual(
            {row["talent_id"] for row in seats}, {first, keep, next_one, last}
        )
        self.assertTrue(
            all(row["decision"] == "eligible" and row["match_id"] for row in seats)
        )
        self.assertEqual(
            [int(item["talentId"]) for item in opening["items"]], [first, keep]
        )
        results = opening["items"][0]["requirements"]
        self.assertTrue(results[0]["required"] and results[0]["evidence"])
        grouped = [
            item for item in results if item["experienceGroup"] == "same-delivery"
        ]
        self.assertEqual(
            [item["state"] for item in grouped], ["supported", "supported"]
        )
        self.assertTrue(all(item["evidence"] for item in grouped))
        self.assertEqual(
            len({ref["recordId"] for item in grouped for ref in item["evidence"]}), 1
        )
        retained = opening["items"][1]
        self.assertEqual(retained["requirements"][-1]["state"], "unknown")
        before = self.match_rows(job)
        self.assertNotIn(unknown, before)
        self.assertNotIn(gap, before)
        self.assertIsNone(before[next_one]["first_recommended_at"])
        late = self.applicant()
        with self.engine.begin() as c:
            c.execute(
                update(talent_resume)
                .where(talent_resume.c.talent_id == first)
                .values(is_deleted=talent_resume.c.id)
            )
        self.assertEqual(self.envelope(self.client.get(window))["items"], [retained])
        refill = self.envelope(self.client.post(f"{window}/refill"))
        self.assertEqual(refill["items"][0], retained)
        self.assertEqual(
            (int(refill["items"][1]["talentId"]), refill["items"][1]["position"]),
            (next_one, 3),
        )
        self.assertEqual(
            self.match_rows(job)[keep]["first_recommended_at"],
            before[keep]["first_recommended_at"],
        )
        self.assertIsNotNone(self.match_rows(job)[next_one]["first_recommended_at"])
        with self.engine.begin() as c:
            c.execute(
                update(resume_archive_state)
                .where(resume_archive_state.c.resume_id == self.owners[keep])
                .values(revision=2)
            )
            mark_profile_pending(c, keep, self.marker)
        self.publish(keep)
        again = self.envelope(self.client.post(f"{window}/refill"))
        self.assertEqual(
            [(int(item["talentId"]), item["position"]) for item in again["items"]],
            [(next_one, 3), (last, 4)],
        )
        self.assertNotIn(late, self.match_rows(job))
        self.assertEqual(self.envelope(self.client.get(window)), again)

    def test_late_best_match_wins_at_open_and_refill_preserves_admission_positions(
        self,
    ):
        job = self.job()
        withdrawn = self.applicant(practice="separate")
        retained = self.applicant(practice="separate")
        strong = self.applicant()
        with patch.object(recommendation, "_BATCH_SIZE", 2):
            opened = self.envelope(self.open(job))
            self.assertEqual(
                [item["talentId"] for item in opened["items"]],
                [str(strong), str(withdrawn)],
            )
            url = f"/v1/recommendations/windows/{opened['id']}"
            with self.engine.begin() as connection:
                connection.execute(
                    update(talent)
                    .where(talent.c.id == withdrawn)
                    .values(do_not_contact=1)
                )
            refilled = self.envelope(self.client.post(url + "/refill"))
        self.assertEqual(
            [(item["talentId"], item["position"]) for item in refilled["items"]],
            [(str(strong), 1), (str(retained), 3)],
        )
        history = self.envelope(self.client.get(url, params={"historical": "true"}))
        self.assertEqual(
            [item["talentId"] for item in history["items"]],
            [str(strong), str(retained)],
        )

    def test_no_effective_requirements_stays_empty_and_skips_all_recall(
        self,
    ):
        job = self.job(min_years=None)
        self.applicant(months=None)
        profile = self.jobs[job][0]
        with self.engine.begin() as c:
            c.execute(
                update(job_basic).where(job_basic.c.job_id == job).values(title="岗位")
            )
            token = uuid4().hex
            versions = JobPortraitDAO(c)._publish_conditions(
                profile,
                job,
                token,
                [
                    {
                        "tier": "hard",
                        "dimension": "experience",
                        "kind": "experience",
                        "label": "工作经验不限",
                        "basis": "explicit",
                        "evidence": [],
                    }
                ],
                self.marker,
                resolve=False,
            )
            c.execute(
                update(job_portrait)
                .where(job_portrait.c.id == profile)
                .values(change_token=token, **versions)
            )
        with patch.object(
            recommendation,
            "candidate_rows",
            side_effect=AssertionError("unexpected candidate scan"),
        ):
            response = self.envelope(self.open(job))
        self.assert_no_review_payload(response)
        self.assertFalse(response["hasEffectiveCriteria"])
        self.assertFalse(response["hasQualificationRules"])
        self.assertTrue(response["scanComplete"])
        self.assertFalse(response["hasMore"])
        self.assertFalse(response["canRefill"])
        self.assertEqual(response["items"], [])
        self.assertFalse(self.seat_rows(response["id"]))
        self.assertFalse(self.match_rows(job))
        self.lexical.assert_not_called()

    def test_soft_only_job_requires_evidence_of_relevant_work(self):
        job = self.job(min_years=None)
        unmatched = self.applicant(months=None, practice="none")
        preferred = self.applicant(months=None)
        profile = self.jobs[job][0]
        with self.engine.begin() as connection:
            token = uuid4().hex
            versions = JobPortraitDAO(connection)._publish_conditions(
                profile,
                job,
                token,
                [
                    {
                        "tier": "preferred",
                        "dimension": "skill_method",
                        "kind": "tool",
                        "label": self.names[0],
                        "concept_code": self.codes[0],
                        "basis": "explicit",
                        "evidence": [],
                    }
                ],
                self.marker,
                resolve=False,
            )
            connection.execute(
                update(job_portrait)
                .where(job_portrait.c.id == profile)
                .values(change_token=token, **versions)
            )
        opened = self.envelope(self.open(job))
        self.assertTrue(opened["hasEffectiveCriteria"])
        self.assertFalse(opened["hasQualificationRules"])
        self.assertEqual(
            [int(item["talentId"]) for item in opened["items"]],
            [preferred],
        )
        self.assertTrue(sum(opened["items"][0]["preferredHits"]))
        self.assertNotIn(unmatched, self.match_rows(job))

    def test_inline_talent_metadata_and_primary_resume_guard(self):
        owner = self.applicant()
        other = self.applicant()
        url = f"/v1/talents/{owner}"
        record = self.envelope(self.client.get(url))
        native = {
            "expectedVersion": record["version"],
            "reason": "运营测试",
            "jobSearchStatus": 2,
        }
        edited = self.envelope(self.client.patch(url, json=native))
        self.assertEqual(
            (edited["jobSearchStatus"], edited["jobSearchStatusSource"]), (2, 2)
        )
        self.assertIsNotNone(edited["jobSearchStatusAt"])
        self.assertEqual(edited["contactConsentStatus"], record["contactConsentStatus"])
        self.assertEqual(self.client.patch(url, json=native).status_code, 409)
        self.assertEqual(
            self.client.patch(
                url,
                json=native
                | {
                    "expectedVersion": edited["version"],
                    "contactConsentStatus": 1,
                },
            ).status_code,
            422,
        )
        resume_id, other_id = str(self.owners[owner]), str(self.owners[other])
        source = self.archive.detail(resume_id)
        profile = source.profile.model_dump(mode="json", by_alias=True)
        profile["basic"]["name"] = "核对后名字"
        payload = {
            "profile": profile,
            "reason": "核对主简历",
            "resumeId": resume_id,
            "confirmWork": True,
            "expectedRevision": source.revision,
            "expectedTalentVersion": edited["version"],
        }
        self.assertEqual(
            self.client.patch(url, json=payload | {"resumeId": other_id}).status_code,
            409,
        )
        self.assertEqual(
            self.client.patch(
                url,
                json=payload | {"expectedTalentVersion": record["version"]},
            ).status_code,
            409,
        )
        changed = self.envelope(self.client.patch(url, json=payload))
        self.assertEqual(changed["name"], "核对后名字")
        self.assertEqual(self.archive.detail(resume_id).revision, source.revision + 1)
        self.assertEqual(self.archive.detail(other_id).name, "推荐用合成候选人")
        now = self.envelope(self.client.get(url))
        self.assertEqual(now["name"], "核对后名字")
        self.assertNotEqual(now["profileState"], 2)
        self.assertEqual(self.client.patch(url, json=payload).status_code, 409)
        disabled = self.envelope(
            self.client.patch(
                url,
                json={
                    "expectedVersion": now["version"],
                    "reason": "按运营流程停用",
                    "state": 2,
                    "doNotContact": True,
                },
            )
        )
        self.assertTrue(disabled["doNotContact"])
        self.assertEqual(disabled["state"], 2)
        self.assertEqual(
            disabled["contactConsentStatus"], record["contactConsentStatus"]
        )

    def test_work_area_upgrade_preserves_existing_rules_and_filters_live_results(self):
        job = self.job()
        profile = self.jobs[job][0]
        local = self.applicant(
            demographics={
                "current_location_raw": "成都市武侯区",
                "current_city_code": "510107",
            }
        )
        other = self.applicant(
            demographics={
                "current_location_raw": "绵阳市",
                "current_city_code": "510700",
            }
        )
        missing = self.applicant()

        def live():
            page = self.envelope(
                self.client.post(
                    f"/v1/recommendations/jobs/{job}/live",
                    json={"pageNo": 1, "pageSize": 20},
                )
            )
            return [int(row["talentId"]) for row in page["items"]]

        self.assertCountEqual(live(), [local, other, missing])
        with self.engine.begin() as conn:
            inserted(
                conn,
                job_work_address,
                job_id=job,
                sort_order=1,
                work_city="四川省/成都市/锦江区",
                city_code="510100",
                district_code="510104",
            )
            conn.execute(
                update(job_portrait)
                .where(job_portrait.c.id == profile)
                .values(
                    producer_version="job-portrait-v26",
                    published_producer_version="job-portrait-v26",
                )
            )
            # A historical recall decision must not be recompiled on a location-only upgrade.
            requirements = job_portrait_requirement.c
            conn.execute(
                update(job_portrait_requirement)
                .where(
                    requirements.job_profile_id == profile,
                    requirements.kind == "work_years",
                )
                .values(use_recall=1)
            )
            dao = JobPortraitDAO(conn)
            old = dao.current(job)
            updated = dao.enqueue(job, 1, "fixture", self.marker)
            self.assertNotEqual(old["change_token"], updated["change_token"])
            self.assertEqual(
                conn.scalar(
                    select(requirements.use_recall).where(
                        requirements.job_profile_id == profile,
                        requirements.portrait_token == updated["change_token"],
                        requirements.kind == "work_years",
                    )
                ),
                1,
            )
            self.assertEqual(
                dao.enqueue(job, 1, "fixture", self.marker)["change_token"],
                updated["change_token"],
            )
        current = self.envelope(self.client.get(f"/v1/job-portraits/{job}"))
        fields = {row["kind"]: row["entries"] for row in current["basicRequirements"]}
        [area] = fields["current_location"]
        self.assertEqual(
            (area["label"], area["use"]), ("四川省/成都市", "qualification")
        )
        self.assertFalse(fields["expected_city"])
        self.assertTrue(
            set(self.names).issubset({r["label"] for r in current["conditions"]})
        )
        self.assertEqual(live(), [local])

    def test_live_expected_city_calibration_accepts_either_source(self):
        job = self.job()
        path = f"/v1/job-portraits/{job}"
        live_path = f"/v1/recommendations/jobs/{job}/live"

        def live():
            page = self.envelope(
                self.client.post(live_path, json={"pageNo": 1, "pageSize": 20})
            )
            return [int(row["talentId"]) for row in page["items"]]

        local = self.applicant(demographics={"current_location_raw": "上海市"})
        relocating = self.applicant(demographics={"current_location_raw": "成都市"})
        with self.engine.begin() as conn:
            inserted(
                conn,
                resume_intent,
                resume_id=self.owners[relocating],
                sort_no=0,
                expected_city_raw="上海市",
            )
            mark_profile_pending(conn, relocating, self.marker)
        self.publish(relocating)
        self.assertCountEqual(live(), [local, relocating])
        current = self.envelope(self.client.get(path))
        updated = self.envelope(
            self.client.put(
                path,
                json={
                    "expectedChangeToken": current["changeToken"],
                    "condition": {
                        "kind": "expected_city",
                        "label": "上海市",
                        "tier": "hard",
                    },
                },
            )
        )
        basic = {row["kind"]: row["entries"] for row in updated["basicRequirements"]}
        self.assertEqual(basic["current_location"][0]["use"], "qualification")
        self.assertEqual(basic["expected_city"], [])
        self.assertNotIn("travel", basic)
        self.assertCountEqual(live(), [local, relocating])

    def test_live_residence_and_travel_calibration_uses_confirmed_evidence(self):
        job = self.job()
        path = f"/v1/job-portraits/{job}"
        live_path = f"/v1/recommendations/jobs/{job}/live"
        current = self.envelope(self.client.get(path))

        def calibrate(**condition):
            return self.envelope(
                self.client.put(
                    path,
                    json={
                        "expectedChangeToken": current["changeToken"],
                        "condition": condition,
                    },
                )
            )

        def live():
            listing = self.envelope(
                self.client.post(live_path, json={"pageNo": 1, "pageSize": 20})
            )
            return [int(row["talentId"]) for row in listing["items"]]

        def participant(city, days):
            owner = self.applicant(demographics={"current_location_raw": city})
            if days is not None:
                with self.engine.begin() as conn:
                    inserted(
                        conn,
                        resume_intent,
                        resume_id=self.owners[owner],
                        sort_no=0,
                        travel_acceptance=days > 0,
                        max_travel_days_per_month=days,
                    )
                    mark_profile_pending(conn, owner, self.marker)
                self.publish(owner)
            return owner

        insufficient = participant("Paris, France", 7)
        participant("Paris, Texas", 10)
        participant(None, 8)
        missing = participant("Paris, France", None)
        exact = participant("PARIS, FRANCE", 8)
        current = calibrate(kind="current_location", label="Paris, France", tier="hard")
        self.assertCountEqual(live(), [exact, insufficient, missing])
        rejected = self.client.put(
            path,
            json={
                "expectedChangeToken": current["changeToken"],
                "condition": {
                    "kind": "work_schedule",
                    "label": "接受每月出差至少8天",
                    "tier": "hard",
                },
            },
        )
        self.assertEqual(rejected.status_code, 422)
        current = calibrate(
            kind="work_schedule", label="接受每月出差至少8天", tier="preferred"
        )
        self.assertCountEqual(live(), [exact, insufficient, missing])
        basic = {row["kind"]: row["entries"] for row in current["basicRequirements"]}
        for kind in ("travel", "current_location"):
            [entry] = basic[kind]
            self.assertEqual(
                entry["use"], "ranking" if kind == "travel" else "qualification"
            )
            self.assertTrue(entry["adjusted"])
        for tier in ("tag", "preferred"):
            travel = next(
                c for c in current["conditions"] if c["kind"] == "work_schedule"
            )
            current = calibrate(
                conditionId=travel["id"],
                kind="work_schedule",
                label="接受每月出差至少8天",
                tier=tier,
            )
            ranked = live()
            self.assertEqual(ranked[0], exact)
            self.assertCountEqual(ranked, [exact, insufficient, missing])

    def test_position_and_industry_preferences_use_actual_career_fields(
        self,
    ):
        job = self.job()
        other_industry = self.applicant(industry="酒店业", position="门店运营专员")
        preferred = self.applicant(industry="零售业", position="门店运营专员")
        unproven = self.applicant(industry="零售业", position=None)
        path = f"/v1/job-portraits/{job}"

        def calibrate(current, condition):
            return self.envelope(
                self.client.put(
                    path,
                    json={
                        "expectedChangeToken": current["changeToken"],
                        "condition": condition,
                    },
                )
            )

        initial = self.envelope(self.client.get(path))
        with_industry = calibrate(
            initial, {"kind": "industry", "label": "零售业", "tier": "preferred"}
        )
        calibrate(
            with_industry,
            {"kind": "role", "label": "门店运营专员", "tier": "preferred"},
        )
        window = self.envelope(self.open(job))
        self.assertEqual(
            [str(preferred), str(other_industry)],
            [row["talentId"] for row in window["items"]],
        )
        self.assert_no_review_payload(window)
        reserve = next(
            row for row in self.seat_rows(window["id"]) if row["talent_id"] == unproven
        )
        self.assertIsNone(reserve["position"])
        preferred_rules = window["items"][0]["requirements"]
        role = next(
            rule for rule in preferred_rules if rule["facetCode"] == "ROLE.POSITION"
        )
        industry = next(
            rule for rule in preferred_rules if rule["facetCode"] == "INDUSTRY.EMPLOYER"
        )
        self.assertTrue(not role["required"] and role["evidence"])
        self.assertFalse(industry["required"])
        self.assertEqual((role["state"], industry["state"]), ("supported", "supported"))
        hits = window["items"][0]["occupationalMatches"]
        self.assertEqual([item["dimension"] for item in hits], ["position", "industry"])
        archive = self.envelope(
            self.client.get(
                f"/v1/recommendations/windows/{window['id']}",
                params={"historical": "true"},
            )
        )
        self.assertEqual(archive["items"][0]["occupationalMatches"], hits)

    def test_a_window_rebuilds_when_its_ranking_model_changes(self):
        job = self.job()
        candidate = self.applicant()
        with patch.object(recommendation, "MODEL_VERSION", "legacy-ordering"):
            original = self.envelope(self.open(job))
        path = f"/v1/recommendations/windows/{original['id']}"
        current = self.envelope(self.client.get(path))
        self.assertNotEqual(current["id"], original["id"])
        self.assertEqual(
            [int(row["talentId"]) for row in current["items"]], [candidate]
        )
        self.assertEqual(self.envelope(self.client.get(path)), current)
        with self.engine.connect() as conn:
            windows = recommend_window.c
            revisions = conn.execute(
                select(windows.job_portrait_token, windows.model_version)
                .where(windows.id.in_((int(original["id"]), int(current["id"]))))
                .order_by(windows.id)
            ).all()
            self.assertEqual(
                revisions[0].job_portrait_token, revisions[1].job_portrait_token
            )
            self.assertEqual(revisions[1].model_version, recommendation.MODEL_VERSION)

    def test_manual_only_requirement_no_longer_blocks_live_or_old_seats(
        self,
    ):
        job = self.job(manual_hard="仅接受应届生")
        candidate = self.applicant()
        criterion = recommendation._recommendation_criteria
        with (
            patch.object(recommendation, "MODEL_VERSION", "facet-match-v3"),
            patch.object(recommendation, "_expected_hard_ids", return_value=set()),
            patch.object(
                recommendation,
                "_recommendation_criteria",
                side_effect=lambda *args, **kwargs: [
                    rule
                    for rule in criterion(*args, **kwargs)
                    if rule.kind not in {"review", "candidate_stage"}
                ],
            ),
        ):
            original = self.envelope(self.open(job))
        self.assertEqual(
            [int(row["talentId"]) for row in original["items"]], [candidate]
        )

        prefix = f"/v1/recommendations/windows/{original['id']}"
        current = self.envelope(self.client.get(prefix))
        self.assertNotEqual(current["id"], original["id"])
        self.assertTrue(current["hasQualificationRules"])
        self.assertEqual(
            [int(row["talentId"]) for row in current["items"]], [candidate]
        )
        self.assert_no_review_payload(current)
        self.assertTrue(self.seat_rows(current["id"]))
        refilled = self.envelope(self.client.post(f"{prefix}/refill"))
        self.assertEqual(
            [int(row["talentId"]) for row in refilled["items"]], [candidate]
        )

        historical = self.envelope(self.client.get(f"{prefix}?historical=true"))
        self.assertTrue(historical["archived"])
        self.assertEqual(
            [int(row["talentId"]) for row in historical["items"]], [candidate]
        )
        self.assertIsNone(historical["items"][0]["displayName"])

    def test_remove_and_restore_source_only_requirement_requalifies_new_windows(self):
        job = self.job(manual_hard="不接受应届生")
        candidate = self.applicant()
        path = f"/v1/job-portraits/{job}"
        old = self.envelope(self.client.get(path))
        source = next(
            row for row in old["conditions"] if row["kind"] == "candidate_stage"
        )
        original_window = self.envelope(self.open(job))
        self.assertIsNone(source["policy"])
        self.assertFalse(source["useGate"])
        self.assertEqual(
            [int(row["talentId"]) for row in original_window["items"]], [candidate]
        )
        self.assertTrue(self.seat_rows(original_window["id"]))

        delete_path = f"{path}/conditions/{source['id']}"
        self.assertEqual(self.client.delete(delete_path).status_code, 422)
        removed = self.envelope(
            self.client.delete(
                delete_path, params={"expectedChangeToken": old["changeToken"]}
            )
        )
        self.assertNotEqual(removed["changeToken"], old["changeToken"])
        self.assertEqual(
            self.client.delete(
                delete_path, params={"expectedChangeToken": old["changeToken"]}
            ).status_code,
            409,
        )
        tombstone = next(
            row for row in removed["conditions"] if row["kind"] == "candidate_stage"
        )
        self.assertFalse(tombstone["enabled"])
        self.assertEqual(tombstone["evidence"], source["evidence"])
        self.assertEqual(tombstone["adjustment"]["operation"], "disabled")
        self.assertFalse(tombstone["useGate"])
        old_row = job_portrait_requirement.c
        with self.engine.connect() as conn:
            self.assertTrue(
                conn.scalar(
                    select(old_row.enabled).where(old_row.id == int(source["id"]))
                )
            )

        candidate_url = f"/v1/recommendations/windows/{original_window['id']}"
        reopened = self.envelope(self.client.get(candidate_url))
        self.assertEqual(
            [int(row["talentId"]) for row in reopened["items"]], [candidate]
        )
        restored = self.job_service.set_portrait_condition_enabled(
            int(job), int(tombstone["id"]), removed["changeToken"], enabled=True
        ).model_dump(by_alias=True, mode="json")
        active = next(
            row for row in restored["conditions"] if row["kind"] == "candidate_stage"
        )
        self.assertTrue(active["enabled"])
        self.assertEqual(active["tier"], "tag")
        self.assertEqual(active["use"], "review")
        strict_again = self.envelope(self.client.get(candidate_url))
        self.assertNotEqual(strict_again["id"], reopened["id"])
        self.assertEqual(
            [int(row["talentId"]) for row in strict_again["items"]], [candidate]
        )
        self.assertNotIn(
            "不接受应届生",
            [r["requirement"] for r in strict_again["items"][0]["requirements"]],
        )
        self.assertTrue(self.seat_rows(strict_again["id"]))

    def test_normal_portrait_edit_calibrates_comparable_notes_and_keeps_allowance_out(
        self,
    ):
        job = self.job(editable_review=True)
        path = f"/v1/job-portraits/{job}"
        current = self.envelope(self.client.get(path))
        review = next(
            row for row in current["conditions"] if row["kind"] == "experience"
        )

        def save(condition):
            return self.envelope(
                self.client.put(
                    path,
                    json={
                        "expectedChangeToken": current["changeToken"],
                        "condition": condition,
                    },
                )
            )

        current = save(
            {
                "conditionId": review["id"],
                "kind": "skill",
                "label": "客户投诉处理",
                "tier": "preferred",
            }
        )
        calibrated = next(
            row for row in current["conditions"] if row["label"] == "客户投诉处理"
        )
        self.assertTrue(calibrated["useRank"])
        self.assertFalse(calibrated["useGate"])
        self.assertEqual(calibrated["evidence"], review["evidence"])
        current = save(
            {
                "kind": "education_mode",
                "label": "接受自考学历",
                "tier": "tag",
            }
        )
        allowance = next(
            row for row in current["conditions"] if row["label"] == "接受自考学历"
        )
        self.assertTrue(allowance["educationAllowance"])
        self.assertFalse(allowance["useGate"])
        self.assertFalse(allowance["useRank"])
        self.assertFalse(allowance["useRecall"])
        self.assertFalse(allowance["canConvert"])

    def test_convert_review_condition_only_when_the_target_has_a_real_matcher(self):
        job = self.job(editable_review=True)
        path = f"/v1/job-portraits/{job}"
        current = self.envelope(self.client.get(path))
        review = next(
            row for row in current["conditions"] if row["kind"] == "experience"
        )
        self.assertEqual(
            (review["use"], review["label"]), ("review", "客户投诉或退款处理经验")
        )
        self.assertTrue(review["canConvert"])
        locked = next(
            row for row in current["conditions"] if row["kind"] == "school_tier"
        )
        self.assertEqual(locked["use"], "review")
        self.assertFalse(locked["canConvert"])
        for extra in ({}, {"targetUse": "ranking"}):
            with self.subTest(extra=extra):
                rejected = self.client.put(
                    path,
                    json={
                        "expectedChangeToken": current["changeToken"],
                        "condition": {
                            "conditionId": locked["id"],
                            "kind": "skill",
                            "label": "客户投诉处理",
                            "tier": "tag",
                        },
                    }
                    | extra,
                )
                self.assertEqual(rejected.status_code, 422, rejected.text)
        for target, tier in (
            ("qualification", "hard"),
            ("ranking", "preferred"),
            ("ranking", "tag"),
        ):
            with self.subTest(target=target, tier=tier):
                result = self.client.put(
                    path,
                    json={
                        "expectedChangeToken": current["changeToken"],
                        "targetUse": target,
                        "condition": {
                            "conditionId": review["id"],
                            "kind": review["kind"],
                            "label": review["label"],
                            "tier": tier,
                        },
                    },
                )
                self.assertEqual(result.status_code, 422, result.text)
        self.assertEqual(
            self.envelope(self.client.get(path))["changeToken"], current["changeToken"]
        )

        for target, tier in (
            ("ranking", "preferred"),
            ("ranking", "tag"),
        ):
            with self.subTest(target=target, tier=tier):
                current = self.envelope(
                    self.client.put(
                        path,
                        json={
                            "expectedChangeToken": current["changeToken"],
                            "targetUse": target,
                            "condition": {
                                "conditionId": review["id"],
                                "kind": "skill",
                                "label": "客户投诉处理",
                                "tier": tier,
                            },
                        },
                    )
                )
                converted = next(
                    row
                    for row in current["conditions"]
                    if row["label"] == "客户投诉处理"
                )
                self.assertEqual(converted["tier"], tier)
                self.assertEqual(converted["useGate"], target == "qualification")
                self.assertEqual(converted["useRank"], target == "ranking")
                self.assertEqual(converted["evidence"], review["evidence"])
                review = converted

        created = self.envelope(
            self.client.put(
                path,
                json={
                    "expectedChangeToken": current["changeToken"],
                    "targetUse": "ranking",
                    "condition": {"kind": "skill", "label": "人员排班", "tier": "tag"},
                },
            )
        )
        manual = next(
            row for row in created["conditions"] if row["label"] == "人员排班"
        )
        self.assertEqual(manual["adjustment"]["operation"], "added")
        removed = self.envelope(
            self.client.delete(
                f"{path}/conditions/{manual['id']}",
                params={"expectedChangeToken": created["changeToken"]},
            )
        )
        disabled = next(
            row for row in removed["conditions"] if row["label"] == "人员排班"
        )
        self.assertFalse(disabled["enabled"])
        self.assertEqual(disabled["adjustment"]["operation"], "disabled")

    def test_indexed_funnel_excludes_only_proven_gaps_and_recovers_partial_editions(
        self,
    ):
        job = self.job()
        strong = self.applicant()
        stale = self.applicant()
        unindexed = self.applicant()
        unrelated = self.applicant(position="调酒师")
        self.applicant(months=12)
        self.enterContext(
            patch.object(recommendation, "_job_skill_lane", return_value=[])
        )

        def live():
            return self.envelope(
                self.client.post(
                    f"/v1/recommendations/jobs/{job}/live",
                    json={"pageNo": 1, "pageSize": 20},
                )
            )

        def counts(page):
            return [
                page["funnel"][key]
                for key in (
                    "baseCount",
                    "hardPassCount",
                    "candidateCount",
                    "fallbackCount",
                    "qualifiedCount",
                )
            ]

        # All external lanes are empty. No candidate should depend on their top K.
        page = live()
        self.assertEqual(counts(page), [5, 4, 3, 0, 3])
        self.assertEqual(
            {int(x["talentId"]) for x in page["items"]}, {strong, stale, unindexed}
        )
        with patch(
            "app.services.recommendation.funnel.current_indexes", return_value={}
        ):
            recovered = live()
        self.assertEqual(counts(recovered), [5, 5, 5, 5, 3])
        self.assertEqual(recovered["items"], page["items"])
        with patch(
            "app.services.recommendation.funnel.query_tokens", return_value=None
        ):
            unsupported = live()
        self.assertEqual(counts(unsupported), [5, 5, 5, 5, 3])
        self.assertEqual(unsupported["items"], page["items"])
        with patch.object(self.settings, "recommendation_funnel_enabled", False):
            reference = live()
        self.assertEqual(counts(reference), [5, 5, 5, 5, 3])
        self.assertEqual(reference["items"], page["items"])
        self.assertNotIn(unrelated, self.match_rows(job))

    def test_recall_deduplicates_and_rejects_old_generation_and_profile_version(self):
        job = self.job()
        base = self.applicant()
        current = self.applicant()
        old_generation = self.applicant()
        old_profile = self.applicant()
        vector_lag = self.applicant()
        with self.engine.begin() as c:
            c.execute(
                update(talent)
                .where(talent.c.id.in_(list(self.owners)))
                .values(version=10)
            )

        def record(owner, generation=10, version=1, channel="lexical"):
            return {
                "talent_id": owner,
                "generation": generation,
                "profile_version": version,
                "channel": channel,
                "resume_id": self.owners[owner],
                "source_resume_id": self.owners[owner],
                "resume_revision": 1,
            }

        self.lexical.return_value = [
            record(old_generation, generation=9),
            record(current),
            record(current),
            record(old_profile, version=0),
        ]
        vector_hits = [
            record(old_profile, channel="vector") | {"resume_revision": 0},
            record(vector_lag, generation=9, channel="vector"),
            record(current, channel="vector"),
        ]
        with patch.object(recommendation, "_BATCH_SIZE", 1):
            opening = self.envelope(self.open(job))

        def top_two(window):
            return [int(item["talentId"]) for item in window["items"][:2]]

        # Only the verified lexical and vector hits should break this tie.
        self.assertEqual(top_two(opening), [current, base])
        live = self.envelope(
            self.client.post(
                f"/v1/recommendations/jobs/{job}/live",
                json={"pageNo": 1, "pageSize": 20},
            )
        )
        self.assertEqual(top_two(live), [current, base])
        with self.engine.connect() as conn:
            today = database_now(conn).date()
            recalled = recommendation._verified_recall(
                conn, [self.lexical.return_value, vector_hits], today, max(self.owners)
            )
        self.assertEqual([row["id"] for row in recalled], [current])
        self.assertAlmostEqual(recalled[0]["recall_score"], 1 / 22 + 1 / 23)
        self.assertEqual(set(self.match_rows(job)), set(self.owners))
        c = recommend_window_item.c
        with self.engine.connect() as conn:
            owners = conn.scalars(
                select(c.talent_id).where(c.window_id == int(opening["id"]))
            ).all()
        self.assertCountEqual(owners, self.owners)

        # A same-day query can reuse the match but must keep its own fusion scores.
        self.lexical.return_value = [record(base)]
        self.assertEqual(top_two(self.envelope(self.open(job))), [base, current])
        original = self.envelope(
            self.client.get(f"/v1/recommendations/windows/{opening['id']}")
        )
        self.assertEqual(top_two(original), [current, base])

    def test_current_seats_can_identify_people_without_leaking_contacts_or_historical_names(
        self,
    ):
        job = self.job()
        owner = self.applicant(department_name="合成原部门")
        contactlike = self.applicant()
        with self.engine.begin() as conn:
            conn.execute(
                update(resume_basic)
                .where(resume_basic.c.resume_id == self.owners[contactlike])
                .values(name="person@example.test", gender_code=3)
            )
            today = database_now(conn).date()
            conn.execute(
                update(resume_basic)
                .where(resume_basic.c.resume_id == self.owners[owner])
                .values(
                    gender_code=2, birth_year=today.year - 32, birth_month=today.month
                )
            )
            inserted(
                conn,
                resume_education,
                resume_id=self.owners[owner],
                sort_no=0,
                school_name="示例大学",
                major_name="管理学 person@example.test",
                education_level=3,
                is_ongoing=0,
            )
            inserted(
                conn,
                resume_intent,
                resume_id=self.owners[owner],
                sort_no=0,
                is_primary=1,
                expected_title="运营主管",
                expected_city="成都",
                expected_industry="互联网",
            )
            inserted(
                conn,
                resume_work_experience,
                resume_id=self.owners[owner],
                sort_no=0,
                is_ongoing=1,
                company_name="示例企业 person@example.test",
                position_title="运营专员",
                industry_name="零售",
                department_name="门店运营 person@example.test",
            )
        current = self.envelope(self.open(job))
        names = {
            int(item["talentId"]): item["displayName"] for item in current["items"]
        }
        self.assertEqual(names, {owner: "推荐用合成候选人", contactlike: None})
        summary = next(
            item["profileSummary"]
            for item in current["items"]
            if item["talentId"] == str(owner)
        )
        self.assertEqual(summary["recentPosition"], "运营专员")
        self.assertEqual(summary["recentCompany"], "示例企业 ****")
        self.assertEqual(summary["totalWorkMonths"], 36)
        self.assertEqual(summary["genderCode"], 2)
        self.assertEqual((summary["age"], summary["ageReported"]), (32, False))
        self.assertEqual(
            (
                summary["educationLevel"],
                summary["schoolName"],
                summary["educationStatus"],
            ),
            (3, "示例大学", "ended"),
        )
        self.assertEqual(summary["expectedTitle"], "运营主管")
        self.assertEqual(summary["expectedCity"], "成都")
        self.assertEqual(summary["expectedIndustry"], "互联网")
        self.assertEqual(summary["majorName"], "管理学 ****")
        self.assertIn("零售", summary["industries"])
        self.assertEqual(summary["companies"], ["合成任职0", "示例企业 ****"])
        self.assertIn("运营专员", summary["positions"])
        self.assertNotIn("functions", summary)
        unknown = next(
            item["profileSummary"]
            for item in current["items"]
            if item["talentId"] == str(contactlike)
        )
        self.assertIsNone(unknown["genderCode"])
        self.assertIsNone(unknown["schoolName"])
        self.assertIsNone(unknown["majorName"])
        self.assertIsNone(unknown["expectedTitle"])
        url = f"/v1/recommendations/windows/{current['id']}"
        archived = self.envelope(self.client.get(url, params={"historical": "true"}))
        self.assertTrue(archived["archived"])
        self.assertTrue(all(item["displayName"] is None for item in archived["items"]))
        self.assertTrue(
            all(item["profileSummary"] is None for item in archived["items"])
        )
        with self.engine.begin() as conn:
            conn.execute(
                update(talent).where(talent.c.id == owner).values(do_not_contact=1)
            )
        active = self.envelope(self.client.get(url))
        self.assertNotIn(str(owner), [item["talentId"] for item in active["items"]])

    def test_recommendation_uses_direct_practice_and_does_not_reuse_old_projection(
        self,
    ):
        self.names = ["客户投诉", "库存管理"]
        with self.engine.begin() as conn:
            conn.execute(
                text(
                    "UPDATE kb_skill SET concept_name=:label,skill_kind='METHOD' WHERE concept_code=:code"
                ),
                [
                    {"code": c, "label": n}
                    for c, n in zip(self.codes, self.names, strict=True)
                ],
            )
        job = self.job(min_years=None, skill_kind="method", title="客户投诉专员")

        def owner_with(responsibilities):
            owner = self.applicant(practice="none")
            with self.engine.begin() as conn:
                doc = self.owners[owner]
                inserted(
                    conn,
                    resume_work_experience,
                    resume_id=doc,
                    sort_no=0,
                    company_name="合成企业",
                    position_title="客户投诉专员",
                    responsibilities=responsibilities,
                )
                refresh_resume_portrait_knowledge(conn, doc)
                mark_profile_pending(conn, owner, self.marker)
            self.publish(owner)
            return owner

        best = owner_with(
            "工作职责：接待顾客、处理客户投诉，记录运营工单。主要负责库存管理工作。"
        )
        eligible = owner_with("独立处理客户投诉。")
        uncertain = owner_with("团队负责接待、处理客户投诉。本人协助库存管理。")
        with self.engine.begin() as conn:
            conn.execute(
                update(talent_portrait)
                .where(talent_portrait.c.talent_id == best)
                .values(generator_version="portrait-rules-26")
            )
        self.publish(best)
        window = self.envelope(self.open(job))
        self.assertFalse(window["hasQualificationRules"])
        self.assertTrue(window["hasEffectiveCriteria"])
        self.assertEqual(
            [int(item["talentId"]) for item in window["items"]], [best, eligible]
        )
        self.assert_no_review_payload(window)
        reserve = next(
            row for row in self.seat_rows(window["id"]) if row["talent_id"] == uncertain
        )
        self.assertIsNone(reserve["position"])
        self.assertTrue(window["items"][0]["requirements"][0]["evidence"][0]["snippet"])
        self.assertGreater(
            sum(window["items"][0]["preferredHits"]),
            sum(window["items"][1]["preferredHits"]),
        )

    def test_legacy_review_items_stay_preserved_but_never_reappear_or_accept_feedback(
        self,
    ):
        job = self.job()
        missing_evidence = self.applicant(months=None)
        rejected = self.applicant(months=1)
        eligible = self.applicant()
        opening = self.envelope(self.open(job, size=1))
        self.assert_no_review_payload(opening)
        self.assertTrue(opening["scanComplete"])
        self.assertFalse(opening["canRefill"])
        self.assertEqual(int(opening["items"][0]["talentId"]), eligible)
        self.assertEqual(
            [row["talent_id"] for row in self.seat_rows(opening["id"])], [eligible]
        )

        window_id = int(opening["id"])
        match_id = int(opening["items"][0]["matchId"])
        with self.engine.begin() as connection:
            for index, (owner, decision) in enumerate(
                ((missing_evidence, "unknown"), (rejected, "excluded")), 2
            ):
                # Model an old persisted evaluation, including a legacy record
                # that may have had a non-null seat or a match pointer.
                inserted(
                    connection,
                    recommend_window_item,
                    window_id=window_id,
                    talent_id=owner,
                    match_id=match_id,
                    profile_version=1,
                    decision=decision,
                    position=index,
                )
        path = f"/v1/recommendations/windows/{window_id}"
        for historical in (False, True):
            response = self.envelope(
                self.client.get(path, params={"historical": historical})
            )
            self.assert_no_review_payload(response)
            self.assertEqual(
                [int(row["talentId"]) for row in response["items"]], [eligible]
            )
        self.assertEqual(self.client.get(path + "/reviews").status_code, 404)
        self.assertEqual(self.client.get(path + "/exclusions/1").status_code, 404)
        feedback = {
            "requestKey": str(uuid4()),
            "kind": "fit",
            "verdict": 1,
            "reason": "已核实符合岗位职责。",
        }
        self.assertEqual(
            self.client.post(
                f"{path}/candidates/{missing_evidence}/feedback", json=feedback
            ).status_code,
            404,
        )
        self.assertEqual(
            self.envelope(
                self.client.post(
                    f"{path}/candidates/{eligible}/feedback", json=feedback
                )
            )["kind"],
            "fit",
        )
        self.assertEqual(
            {row["decision"] for row in self.seat_rows(window_id)},
            {"eligible", "unknown", "excluded"},
        )

    def test_history_discovery_survives_close_and_keeps_candidate_data_private(self):
        job = self.job()
        self.applicant()
        first = self.envelope(self.open(job))
        second = self.envelope(self.open(job))
        with self.engine.begin() as conn:
            conn.execute(
                update(job_table).where(job_table.c.id == job).values(status=4)
            )
        path = "/v1/recommendations/history"
        params = {"jobId": str(job), "search": self.marker, "pageSize": 1}
        page = self.envelope(self.client.get(path, params=params))
        self.assertEqual(page["total"], 2)
        entry = page["list"][0]
        self.assertEqual(
            set(entry),
            {"id", "jobId", "title", "createdAt", "recruiting", "replacementWindowId"},
        )
        self.assertEqual(entry["id"], second["id"])
        self.assertFalse(entry["recruiting"])
        self.assertEqual(
            self.envelope(self.client.get(path, params={**params, "pageNo": 2}))[
                "list"
            ][0]["id"],
            first["id"],
        )
        with self.engine.begin() as conn:
            conn.execute(text("UPDATE job SET is_deleted=1 WHERE id=:id"), {"id": job})
        self.assertEqual(
            self.envelope(self.client.get(path, params=params))["total"], 0
        )

    def test_workspace_readiness_and_last_window_follow_published_basis(self):
        job = self.job()
        path = f"/v1/recommendations/projects/{job}"

        def project():
            detail = self.envelope(self.client.get(path))
            criteria = detail.pop("criteria")
            listed = self.envelope(
                self.client.get(
                    "/v1/recommendations/projects", params={"search": self.marker}
                )
            )
            self.assertEqual(listed["list"], [detail])
            self.assertEqual(criteria is not None, detail["ready"])
            return detail["ready"], detail["latestWindowId"]

        self.assertEqual(project(), (True, None))
        first = self.envelope(self.open(job))
        self.assertEqual(
            first["criteria"], self.envelope(self.client.get(path))["criteria"]
        )
        self.assertEqual(project(), (True, first["id"]))
        # A newer failed build does not erase the last published portrait.
        with self.engine.begin() as c:
            c.execute(
                update(job_portrait).where(job_portrait.c.job_id == job).values(state=4)
            )
        self.assertEqual(project(), (True, first["id"]))
        self.assertEqual(
            self.envelope(
                self.client.get(f"/v1/recommendations/windows/{first['id']}")
            )["jobId"],
            str(job),
        )
        # A new facts revision, however, makes both the old portrait and old window ineligible.
        with self.engine.begin() as c:
            c.execute(text("UPDATE job SET facts_token=2 WHERE id=:id"), {"id": job})
        self.assertEqual(project(), (False, None))
        self.assertEqual(self.open(job).status_code, 409)
        with self.engine.begin() as c:
            self.publish_job_portrait(c, job, self.jobs[job][0], 2)
        self.assertEqual(project(), (True, None))
        second = self.envelope(self.open(job))
        self.assertEqual(project(), (True, second["id"]))
        self.assertNotEqual(first["id"], second["id"])
        with self.engine.begin() as c:
            c.execute(update(job_table).where(job_table.c.id == job).values(status=3))
        self.assertEqual(self.client.get(path).status_code, 404)
        self.assertEqual(self.open(job).status_code, 409)

    def test_window_archive_requires_visible_owning_project_even_when_recruitment_ends(
        self,
    ):
        job = self.job()
        window = self.envelope(self.open(job))["id"]
        url = f"/v1/recommendations/windows/{window}"
        with self.engine.begin() as c:
            c.execute(update(job_table).where(job_table.c.id == job).values(status=4))
        self.assertTrue(
            self.envelope(self.client.get(url, params={"historical": "true"}))[
                "archived"
            ]
        )
        with self.engine.begin() as c:
            c.execute(text("UPDATE job SET is_deleted=1 WHERE id=:id"), {"id": job})
        self.assertEqual(
            self.client.get(url, params={"historical": "true"}).status_code, 404
        )
        self.assertEqual(self.client.get(url + "/exclusions/1").status_code, 404)

    def test_changed_job_blocks_recommendations_until_its_current_portrait_is_ready(
        self,
    ):
        job = self.job()
        window = self.envelope(self.open(job))["id"]
        with self.engine.begin() as c:
            c.execute(
                text("UPDATE job SET facts_token=2, confirmed_at=NULL WHERE id=:id"),
                {"id": job},
            )
        self.assertEqual(self.open(job).status_code, 409)
        with self.engine.begin() as c:
            c.execute(
                text("UPDATE job SET confirmed_at=CURRENT_TIMESTAMP WHERE id=:id"),
                {"id": job},
            )
        self.assertEqual(self.open(job).status_code, 409)
        self.assertEqual(
            self.client.get(f"/v1/recommendations/windows/{window}").status_code, 409
        )
        self.assertEqual(
            self.client.post(
                f"/v1/recommendations/windows/{window}/refill"
            ).status_code,
            409,
        )
        with self.engine.begin() as c:
            self.publish_job_portrait(c, job, self.jobs[job][0], 2)
        published = self.envelope(self.open(job))
        self.assertNotIn("jobVersion", published)
        self.assertNotIn("jobPortraitVersion", published)

    def test_window_recalculates_when_the_current_portrait_changes(self):
        job = self.job()
        self.applicant(months=12)
        first = self.envelope(self.open(job))
        self.assertEqual(first["items"], [])
        with self.engine.begin() as c:
            replacement = self.publish_job_portrait(
                c, job, self.jobs[job][0], 1, min_years=1
            )
        second = self.envelope(
            self.client.get(f"/v1/recommendations/windows/{first['id']}")
        )
        self.assertNotEqual(first["id"], second["id"])
        self.assertEqual(len(second["items"]), 1)
        with self.engine.connect() as c:
            windows = recommend_window.c
            pinned = c.scalars(
                select(windows.job_portrait_token)
                .where(windows.id.in_((int(first["id"]), int(second["id"]))))
                .order_by(windows.id)
            ).all()
        self.assertEqual(len(pinned), 2)
        self.assertNotEqual(pinned[0], pinned[1])
        self.assertEqual(pinned[1], replacement)

    def test_calibrating_a_minimum_refreshes_existing_recommendations_and_keeps_the_source(
        self,
    ):
        job = self.job()
        ready = self.applicant()
        within_relaxed_limit = self.applicant(months=12)
        old_window = self.envelope(self.open(job))
        self.assertEqual(
            [int(item["talentId"]) for item in old_window["items"]], [ready]
        )

        path = f"/v1/job-portraits/{job}"
        original = self.envelope(self.client.get(path))
        minimum = next(
            row for row in original["conditions"] if row["kind"] == "work_years"
        )
        payload = {
            "expectedChangeToken": original["changeToken"],
            "condition": {
                "conditionId": minimum["id"],
                "kind": "work_years",
                "label": "工作经验",
                "tier": "hard",
                "minValue": 12,
                "unit": "month",
                "priority": 3,
            },
        }
        calibrated = self.envelope(self.client.put(path, json=payload))
        self.assertEqual(calibrated["id"], original["id"])
        self.assertNotEqual(calibrated["changeToken"], original["changeToken"])
        condition = next(
            row for row in calibrated["conditions"] if row["kind"] == "work_years"
        )
        self.assertEqual(condition["label"], "至少 12 个月工作经验")
        self.assertTrue(condition["requiredForRecommendation"])
        self.assertEqual(condition["talentTarget"], "人才画像 · 累计工作月数")
        self.assertEqual(condition["adjustment"]["operation"], "relaxed")
        self.assertTrue(condition["adjustment"]["originalDiffers"])
        self.assertEqual(condition["evidence"], minimum["evidence"])
        tenure = next(
            fact
            for fact in calibrated["basicRequirements"]
            if fact["kind"] == "work_years"
        )
        self.assertEqual(
            tenure["entries"],
            [
                {
                    "label": condition["label"],
                    "tier": "hard",
                    "use": "qualification",
                    "requirementId": condition["id"],
                    "adjusted": True,
                    "evidence": minimum["evidence"],
                }
            ],
        )
        self.assertEqual(self.client.put(path, json=payload).status_code, 409)

        window_path = f"/v1/recommendations/windows/{old_window['id']}"
        refreshed = self.envelope(self.client.get(window_path))
        self.assertNotEqual(refreshed["id"], old_window["id"])
        self.assertEqual(
            refreshed["criteria"]["basicRequirements"], calibrated["basicRequirements"]
        )
        self.assertCountEqual(
            [int(item["talentId"]) for item in refreshed["items"]],
            [ready, within_relaxed_limit],
        )
        self.assertEqual(self.envelope(self.client.get(window_path)), refreshed)
        with self.engine.connect() as c:
            self.assertEqual(
                c.scalar(
                    select(job_qualification.c.qualifications).where(
                        job_qualification.c.job_id == job
                    )
                ),
                ["2 年以上工作经验"],
            )
            windows = recommend_window.c
            self.assertEqual(
                c.scalar(
                    select(windows.job_portrait_token).where(
                        windows.id == int(old_window["id"])
                    )
                ),
                original["changeToken"],
            )

    def test_priority_change_reorders_candidates_and_cancels_the_running_generation(
        self,
    ):
        job = self.job(min_years=None)
        tenure = self.applicant(months=48, practice="single")
        both_tools = self.applicant(months=28)
        opening = self.envelope(self.open(job))
        self.assertEqual(
            [int(item["talentId"]) for item in opening["items"]], [both_tools, tenure]
        )
        path = f"/v1/job-portraits/{job}"
        original = self.envelope(self.client.get(path))
        with self.engine.begin() as connection:
            dao = JobPortraitDAO(connection)
            model = f"refresh-{self.marker}"
            dao.enqueue(job, 1, model, self.marker)
            claimed = dao.claim(
                self.marker, model, database_now(connection), 60, job_id=job
            )
            self.assertIsNotNone(claimed)
        new_condition = {
            "kind": "work_years",
            "label": "工作经验",
            "tier": "preferred",
            "minValue": 3,
            "unit": "year",
            "priority": 3,
        }
        result = self.envelope(
            self.client.put(
                path,
                json={
                    "expectedChangeToken": original["changeToken"],
                    "condition": new_condition,
                },
            )
        )
        addition = next(
            row for row in result["conditions"] if row["kind"] == "work_years"
        )
        self.assertEqual(addition["evidence"], [])
        self.assertEqual(addition["adjustment"]["operation"], "added")
        url = f"/v1/recommendations/windows/{opening['id']}"
        first = self.envelope(self.client.get(url))
        self.assertEqual(
            [int(item["talentId"]) for item in first["items"]], [tenure, both_tools]
        )
        changed = self.envelope(
            self.client.put(
                path,
                json={
                    "expectedChangeToken": result["changeToken"],
                    "condition": new_condition
                    | {"conditionId": addition["id"], "priority": 1},
                },
            )
        )
        second = self.envelope(self.client.post(url + "/refill"))
        self.assertEqual(
            [int(item["talentId"]) for item in second["items"]], [both_tools, tenure]
        )
        self.assertNotEqual(first["id"], second["id"])

        with self.engine.begin() as connection:
            dao = JobPortraitDAO(connection)
            self.assertEqual(dao.finish(claimed, conditions=[]), "deferred")
            self.assertEqual(
                dao.enqueue(job, 1, "another-model", self.marker)["change_token"],
                changed["changeToken"],
            )
        self.assertEqual(self.envelope(self.client.get(path)), changed)

    def test_correction_back_to_the_quoted_source_is_marked_as_aligned(self):
        job = self.job()
        profile, _, snapshot = self.jobs[job]
        condition = job_portrait_requirement.c
        evidence = job_portrait_requirement_evidence.c
        with self.engine.begin() as connection:
            connection.execute(
                update(job_portrait_requirement_evidence)
                .where(
                    evidence.requirement_id.in_(
                        select(condition.id).where(
                            condition.job_profile_id == profile,
                            condition.kind == "work_years",
                        )
                    )
                )
                .values(
                    source_table="job_parse_snapshot",
                    source_id=snapshot,
                    source_field="input_text",
                    quote="工作年限：1年以上",
                    line_no=3,
                )
            )
        path = f"/v1/job-portraits/{job}"
        old = self.envelope(self.client.get(path))
        minimum = next(row for row in old["conditions"] if row["kind"] == "work_years")
        changed = self.envelope(
            self.client.put(
                path,
                json={
                    "expectedChangeToken": old["changeToken"],
                    "condition": {
                        "conditionId": minimum["id"],
                        "kind": "work_years",
                        "tier": "hard",
                        "label": "工作经验",
                        "minValue": 12,
                        "unit": "month",
                    },
                },
            )
        )
        updated = next(
            row for row in changed["conditions"] if row["kind"] == "work_years"
        )
        self.assertFalse(updated["adjustment"]["originalDiffers"])
        self.assertEqual(updated["evidence"][0]["quote"], "工作年限：1年以上")

    def test_same_experience_group_and_relaxed_alternative_use_talent_evidence(self):
        job = self.job(min_years=None)
        same = self.applicant(practice="together")
        split = self.applicant(practice="separate")
        path = f"/v1/job-portraits/{job}"
        initial = self.envelope(self.client.get(path))
        rule = {
            "operator": "all",
            "sameExperience": True,
            "terms": [{"kind": "tool", "label": name} for name in self.names],
        }
        condition = {
            "kind": "tool",
            "label": "月报工具实践",
            "tier": "preferred",
            "rule": rule,
        }
        current = self.envelope(
            self.client.put(
                path,
                json={
                    "expectedChangeToken": initial["changeToken"],
                    "condition": condition,
                },
            )
        )
        added = next(row for row in current["conditions"] if row["rule"])
        self.assertEqual(
            [term["conceptCode"] for term in added["rule"]["terms"]], self.codes
        )
        opened = self.envelope(self.open(job))
        self.assertEqual(
            [int(item["talentId"]) for item in opened["items"]], [same, split]
        )
        self.assertEqual(
            [row["talent_id"] for row in self.seat_rows(opened["id"])], [same, split]
        )
        match = next(
            row
            for row in opened["items"][0]["requirements"]
            if row["requirement"] == "月报工具实践"
        )
        self.assertEqual(match["state"], "supported")
        self.assertEqual(len({ref["recordId"] for ref in match["evidence"]}), 1)

        relaxed = condition | {
            "conditionId": added["id"],
            "rule": rule | {"operator": "any", "sameExperience": False},
        }
        self.envelope(
            self.client.put(
                path,
                json={
                    "expectedChangeToken": current["changeToken"],
                    "condition": relaxed,
                },
            )
        )
        updated = self.envelope(
            self.client.get(f"/v1/recommendations/windows/{opened['id']}")
        )
        self.assertCountEqual(
            [int(item["talentId"]) for item in updated["items"]], [same, split]
        )

    def test_live_page_recalculates_caps_and_fills_matches_only_for_this_job(self):
        job = self.job()
        other_job = self.job()

        def live(job_id, page_no=1):
            return self.envelope(
                self.client.post(
                    f"/v1/recommendations/jobs/{job_id}/live",
                    json={"pageNo": page_no, "pageSize": 1},
                )
            )

        def fit(page, verdict):
            candidate = page["items"][0]["talentId"]
            return self.envelope(
                self.client.post(
                    f"/v1/recommendations/windows/{page['id']}/candidates/{candidate}/feedback",
                    json={
                        "requestKey": str(uuid4()),
                        "kind": "fit",
                        "verdict": verdict,
                        "reason": "本次核验",
                    },
                )
            )

        first = self.applicant()
        original = live(job)
        self.assertEqual(
            (original["size"], original["total"], original["pageSize"]), (200, 1, 1)
        )
        primary = original["items"][0]["occupationalMatches"][0]
        self.assertEqual(
            (primary["relation"], primary["evidence"]["resumeId"]),
            ("same_position", str(self.owners[first])),
        )
        history = self.envelope(
            self.client.get(
                f"/v1/recommendations/windows/{original['id']}",
                params={"historical": "true"},
            )
        )
        self.assertEqual(history["items"][0]["occupationalMatches"], [primary])
        # Both would sort ahead of the later candidates if refill skipped the hard gate.
        missing = self.applicant(months=None)
        conflict = self.applicant(months=12)
        second = self.applicant()
        third = self.applicant()
        with patch.object(recommendation, "LIVE_WINDOW_SIZE", 2):
            current = live(job)
            self.assertEqual(
                (current["total"], current["items"][0]["talentId"]), (2, str(first))
            )
            self.assertEqual(live(job, 2)["items"][0]["talentId"], str(second))
            fit(current, 1)
            refilled = live(job, 2)
            self.assertEqual(
                (refilled["total"], refilled["items"][0]["talentId"]), (2, str(third))
            )
            self.assertEqual(len(self.seat_rows(refilled["id"])), 1)
            self.assertEqual(live(other_job)["items"][0]["talentId"], str(first))
            page = live(job)
            receipt = fit(page, 3)
            self.assertEqual(live(job)["items"][0]["feedback"], [receipt])
            fit(page, 1)
            last_page = live(job, 2)
            self.assertEqual((last_page["total"], last_page["pageNo"]), (1, 1))
            self.assertEqual(last_page["items"][0]["talentId"], str(third))
            self.assertTrue({missing, conflict}.isdisjoint(self.match_rows(job)))

    def test_old_window_items_keep_their_evidence_without_review_questions(self):
        job = self.job()
        self.applicant()
        page = self.envelope(
            self.client.post(f"/v1/recommendations/jobs/{job}/live", json={})
        )
        with self.engine.begin() as conn:
            snapshot = recommend_match_item.c
            seat = recommend_window_item.c
            item_id, result = conn.execute(
                select(snapshot.id, snapshot.result)
                .where(
                    snapshot.window_item_id == seat.id,
                    seat.window_id == int(page["id"]),
                )
                .limit(1)
            ).one()
            conn.execute(
                update(recommend_match_item)
                .where(snapshot.id == item_id)
                .values(result=result | {"reviewQuestion": "旧版追问"})
            )
        archived = self.envelope(
            self.client.get(
                f"/v1/recommendations/windows/{page['id']}",
                params={"historical": "true"},
            )
        )
        self.assert_no_review_payload(archived)
        self.assertEqual(
            archived["items"][0]["requirements"], page["items"][0]["requirements"]
        )

    def test_live_demographic_hard_filters_accept_only_match_or_unknown(self):
        job = self.job(
            demographic_labels=(
                ("age_declaration", "年龄要求 18–35岁"),
                ("gender_declaration", "性别要求 女"),
            )
        )
        year = datetime.now().year
        ready = self.applicant(demographics={"gender_code": 2, "birth_year": year - 26})
        unknown = self.applicant()
        wrong_age = self.applicant(
            demographics={"gender_code": 2, "birth_year": year - 43}
        )
        wrong_gender = self.applicant(demographics={"gender_code": 1})
        missing_experience = self.applicant(months=None)

        page = self.envelope(
            self.client.post(f"/v1/recommendations/jobs/{job}/live", json={})
        )
        by_owner = {row["talentId"]: row for row in page["items"]}
        self.assertEqual(set(by_owner), {str(ready), str(unknown)})
        self.assertEqual(page["total"], 2)
        self.assertTrue(
            {wrong_age, wrong_gender, missing_experience}.isdisjoint(
                self.match_rows(job)
            )
        )
        for owner, expected in ((ready, "supported"), (unknown, "unknown")):
            gates = [
                row
                for row in by_owner[str(owner)]["requirements"]
                if row["allowUnknown"]
            ]
            self.assertEqual(
                {row["facetCode"] for row in gates}, {"BASIC.AGE", "BASIC.GENDER"}
            )
            self.assertTrue(
                all(
                    row["required"]
                    and row["tier"] == "hard"
                    and row["state"] == expected
                    for row in gates
                )
            )

        # Reopening a compatible current window must also retain the unknown seat.
        window = self.envelope(self.open(job))
        current = self.envelope(
            self.client.get(f"/v1/recommendations/windows/{window['id']}")
        )
        self.assertEqual({row["talentId"] for row in current["items"]}, set(by_owner))

    def test_live_only_returns_proven_matches_and_rechecks_republished_evidence(self):
        job = self.job()
        endpoint = f"/v1/recommendations/jobs/{job}/live"
        self.assertEqual(
            self.client.post(endpoint, json={"pendingPageNo": 1}).status_code, 422
        )
        missing = self.applicant(months=None)
        self.applicant(months=12)
        self.applicant(practice="none")
        # Lack of a preferred tool does not disqualify a proven hard match.
        ready = self.applicant(practice="single")

        def live():
            page = self.envelope(
                self.client.post(
                    endpoint,
                    json={"pageNo": 8, "pageSize": 20},
                )
            )
            self.assert_no_review_payload(page)
            self.assertEqual(page["pageNo"], 1)
            return page

        first = live()
        self.assertEqual(first["total"], 1)
        self.assertEqual([item["talentId"] for item in first["items"]], [str(ready)])
        self.assertEqual(
            [row["talent_id"] for row in self.seat_rows(first["id"])], [ready]
        )
        self.assertEqual(set(self.match_rows(job)), {ready})

        self.envelope(
            self.client.post(
                f"/v1/recommendations/windows/{first['id']}/candidates/{ready}/feedback",
                json={
                    "requestKey": str(uuid4()),
                    "kind": "fit",
                    "verdict": 1,
                    "reason": "匹配",
                },
            )
        )
        empty = live()
        self.assertEqual((empty["total"], empty["items"]), (0, []))
        self.assertFalse(self.seat_rows(empty["id"]))
        self.assertEqual(set(self.match_rows(job)), {ready})

        with self.engine.begin() as conn:
            resume_id = self.owners[missing]
            conn.execute(
                update(resume_basic)
                .where(resume_basic.c.resume_id == resume_id)
                .values(total_work_months=36)
            )
            conn.execute(
                update(resume_archive_state)
                .where(resume_archive_state.c.resume_id == resume_id)
                .values(revision=2)
            )
            mark_profile_pending(conn, missing, self.marker)
        self.publish(missing)
        refreshed = live()
        self.assertEqual(refreshed["total"], 1)
        self.assertEqual(
            [item["talentId"] for item in refreshed["items"]], [str(missing)]
        )
        self.assertEqual(
            [row["talent_id"] for row in self.seat_rows(refreshed["id"])], [missing]
        )

    def test_partial_role_tenure_does_not_override_total_work_gate(self):
        job = self.job()
        candidate = self.applicant(months=60)
        # The applicant has held this role, but the work record has no dates.
        path = f"/v1/job-portraits/{job}"
        current = self.envelope(self.client.get(path))
        self.envelope(
            self.client.put(
                path,
                json={
                    "expectedChangeToken": current["changeToken"],
                    "condition": {
                        "kind": "role",
                        "label": "业务数据专员",
                        "tier": "preferred",
                        "minValue": 1,
                        "unit": "year",
                    },
                },
            )
        )
        page = self.envelope(
            self.client.post(
                f"/v1/recommendations/jobs/{job}/live",
                json={"pageNo": 1, "pageSize": 20},
            )
        )
        self.assert_no_review_payload(page)
        self.assertEqual([int(t["talentId"]) for t in page["items"]], [candidate])
        self.assertEqual(page["total"], 1)

    def test_skill_recall_reads_approved_current_proof_without_external_indexes(self):
        job = self.job()
        both = self.applicant()
        one = self.applicant(practice="single")
        unrelated = self.applicant(practice="none")
        with self.engine.begin() as conn:
            _, requirements = recommendation.read_job_requirements(conn, job)
            today = database_now(conn).date()
            hits = recommendation._job_skill_lane(conn, requirements, today)
            self.assertEqual([hit["talent_id"] for hit in hits], [both, one])
            self.assertTrue(all(hit["channel"] == "skill" for hit in hits))
            verified = recommendation._verified_recall(conn, [hits], today, unrelated)
            self.assertEqual({row["id"] for row in verified}, {both, one})

            # A standard tool mentioned in duties is useful for recall even
            # before it becomes a condition. Disabling that tool takes priority.
            duty = Observation(
                self.names[0], "TOOL", "job_basic.description", self.names[0]
            )
            publish_skill_candidates(conn, "job", job, [duty], self.marker)
            duty_hits = recommendation._job_skill_lane(conn, [], today, job_id=job)
            self.assertEqual({hit["talent_id"] for hit in duty_hits}, {both, one})
            muted = {"kind": "tool", "label": self.names[0], "enabled": False}
            self.assertEqual(
                recommendation._job_skill_lane(conn, [muted], today, job_id=job), []
            )
            publish_skill_candidates(conn, "job", job, [], self.marker)

            # Stale profile facts can outlive a term's review decision.
            conn.execute(
                text("UPDATE kb_skill SET state=3 WHERE concept_code IN (:a,:b)"),
                {"a": self.codes[0], "b": self.codes[1]},
            )
            self.assertEqual(
                recommendation._job_skill_lane(conn, requirements, today), []
            )
