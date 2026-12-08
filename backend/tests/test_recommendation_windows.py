import os
import unittest
from datetime import datetime
from hashlib import sha256
from unittest.mock import Mock, patch
from uuid import uuid4

from cryptography.fernet import Fernet
from fastapi.testclient import TestClient
from sqlalchemy import delete, select, text, update

from app.apps.web.main import create_app
from app.common.enums.recommendation_enums import RecommendationDecision
from app.common.enums.resume_enums import ResumeStatus
from app.common.util.database_util import database_now, inserted
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.dao.job_portrait import JobPortraitDAO
from app.dao.talent_construction import mark_profile_pending
from app.dao.talent_profile import refresh_resume_portrait_knowledge
from app.models.job import job_basic, job_qualification
from app.models.job_portrait import (
    job_portrait,
    job_requirement,
    job_requirement_evidence,
    job_requirement_term,
)
from app.models.knowledge import kb_mapping_occurrence
from app.models.recommendation import (
    recommend_window,
    recommend_window_item,
    talent_job_match,
    talent_job_match_feedback,
    talent_job_match_item,
)
from app.models.resume import resume, resume_basic, resume_work_experience
from app.models.system import sys_operation_log, sys_talent_search_refresh
from app.models.talent import (
    talent,
    talent_portrait,
    talent_portrait_evidence,
    talent_portrait_finding,
    talent_portrait_signal,
    talent_resume,
)
from app.schemas.portrait_fit import RequirementResult
from app.schemas.talent_profile import ProfileEvidence
from app.services.job.service import JobService
from app.services.talent import recommendation
from app.services.talent.profile_worker import ProfileWorker
from app.services.talent.search_projection import candidate_rows


class RecommendationOrderingTests(unittest.TestCase):
    def test_verified_preferences_then_bonus_then_intent(self):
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
        ]
        self.assertEqual(
            [row["talent_id"] for row in sorted(rows, key=recommendation._match_order)],
            [5, 2, 4, 3, 6, 1],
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


@unittest.skipUnless(
    os.getenv("RESUME_WORKFLOW_TEST_URL"), "Requires an isolated migrated MySQL schema"
)
class RecommendationWindowMySQLTests(unittest.TestCase):
    def setUp(self):
        settings = Settings(
            database_url=os.environ["RESUME_WORKFLOW_TEST_URL"],
            recommendation_vector_enabled=True,
            resume_data_key=Fernet.generate_key().decode(),
        )
        url = settings.require_database_url()
        self.assertIn(url.host, {"127.0.0.1", "localhost", "::1"})
        self.assertNotEqual(url.database, Settings().require_database_url().database)
        self.engine = database_engine(settings)
        self.addCleanup(self.engine.dispose)
        self.marker = f"window-test-{uuid4().hex}"
        self.names = [
            f"{prefix}{uuid4().hex[:10]}" for prefix in ("ProofTool", "ExtraTool")
        ]
        self.codes = [f"T{uuid4().hex[:7].upper()}" for _ in self.names]
        self.owners = {}
        self.jobs = {}
        self.addCleanup(self.remove_fixtures)
        self.worker = ProfileWorker(self.engine, self.marker)
        job_service = JobService(self.engine, settings, intake=object())
        self.client = self.enterContext(
            TestClient(
                create_app(
                    Mock(engine=self.engine, settings=settings), job_service=job_service
                )
            )
        )
        self.lexical = self.enterContext(
            patch.object(recommendation, "lexical_candidates", return_value=[])
        )
        self.vector = self.enterContext(
            patch.object(recommendation, "vector_candidates", return_value=[])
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
            i, w, m = recommend_window_item.c, recommend_window.c, talent_job_match.c
            windows = select(w.id).where(w.job_id.in_(self.jobs))
            items = select(i.id).where(i.window_id.in_(windows))
            for table in (talent_job_match_feedback, talent_job_match_item):
                c.execute(delete(table).where(table.c.window_item_id.in_(items)))
            c.execute(delete(recommend_window_item).where(i.window_id.in_(windows)))
            c.execute(delete(recommend_window).where(w.job_id.in_(self.jobs)))
            c.execute(delete(talent_job_match).where(m.job_id.in_(self.jobs)))
            for job, (profile, task, snapshot) in self.jobs.items():
                for table in (job_basic, job_qualification):
                    c.execute(delete(table).where(table.c.job_id == job))
                requirements = select(job_requirement.c.id).where(
                    job_requirement.c.job_profile_id == profile
                )
                for table in (job_requirement_evidence, job_requirement_term):
                    c.execute(
                        delete(table).where(table.c.requirement_id.in_(requirements))
                    )
                c.execute(
                    delete(job_requirement).where(
                        job_requirement.c.job_profile_id == profile
                    )
                )
                c.execute(
                    text("DELETE FROM job_portrait WHERE id=:id"), {"id": profile}
                )
                c.execute(
                    text("DELETE FROM job_parse_snapshot WHERE id=:id"),
                    {"id": snapshot},
                )
                c.execute(text("DELETE FROM job_parse_task WHERE id=:id"), {"id": task})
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
                delete(sys_talent_search_refresh).where(
                    sys_talent_search_refresh.c.talent_id.in_(list(self.owners))
                )
            )
            c.execute(
                delete(sys_operation_log).where(
                    sys_operation_log.c.domain == "talent",
                    sys_operation_log.c.subject_id.in_(list(self.owners)),
                )
            )
            c.execute(
                delete(kb_mapping_occurrence).where(
                    kb_mapping_occurrence.c.source_resume_id.in_(
                        list(self.owners.values())
                    )
                )
            )
            for table in (resume_basic, resume_work_experience):
                c.execute(
                    delete(table).where(
                        table.c.resume_id.in_(list(self.owners.values()))
                    )
                )
            c.execute(delete(talent).where(talent.c.id.in_(list(self.owners))))
            c.execute(delete(resume).where(resume.c.id.in_(list(self.owners.values()))))
            c.execute(
                text("DELETE FROM kb_skill WHERE concept_code=:code"),
                [{"code": code} for code in self.codes],
            )

    def applicant(self, *, months=36, practice="together"):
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
                confirmed_at=datetime(2024, 1, 1),
                revision=1,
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
            )
            if practice != "none":
                quotes = [f"使用{self.names[0]}整理数据。"]
                if practice == "together":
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

    def job(self, *, min_years=2, skill_kind="tool"):
        with self.engine.begin() as c:
            job = c.execute(
                text("""
                INSERT INTO job(source_system,source_job_key,facts_token,confirmed_at)
                VALUES (:marker,:key,1,CURRENT_TIMESTAMP)
                """),
                {
                    "marker": self.marker,
                    "key": uuid4().hex,
                },
            ).lastrowid
            c.execute(
                job_basic.insert().values(
                    job_id=job, title=f"合成岗位 {self.marker}", status=2
                )
            )
            if min_years is not None:
                c.execute(
                    job_qualification.insert().values(
                        job_id=job, qualification_text=f"{min_years} 年以上工作经验"
                    )
                )
            task = c.execute(
                text("""
                INSERT INTO job_parse_task(tenant_id, submitted_at)
                VALUES (0,CURRENT_TIMESTAMP)
            """),
            ).lastrowid
            snapshot = c.execute(
                text("""
                INSERT INTO job_parse_snapshot(
                    parse_task_id, job_id, input_id, source_version, ingest_method, input_text,
                    sha256, attempt_no, status, parser_version, parsed_json, quality_status
                ) VALUES (:task,:job,:job,'1',1,'模拟岗位要求',:digest,1,3,'recommendation-fixture',JSON_OBJECT(),1)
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
                c, job, profile, 1, min_years=min_years, skill_kind=skill_kind
            )
        return job

    def publish_job_portrait(
        self, conn, job, profile, facts_token, *, min_years=2, skill_kind="tool"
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
                    select(talent_job_match).where(talent_job_match.c.job_id == job)
                ).mappings()
            }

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
        self.assertEqual((opening["unknownCount"], opening["excludedCount"]), (1, 1))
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
                update(resume)
                .where(resume.c.id == self.owners[keep])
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

    def test_refill_ranks_visible_seats_again_without_rewriting_admission_history(self):
        job = self.job()
        withdrawn = self.applicant(practice="separate")
        retained = self.applicant(practice="separate")
        strong = self.applicant()
        with patch.object(recommendation, "_BATCH_SIZE", 2):
            opened = self.envelope(self.open(job))
            self.assertEqual(
                [item["talentId"] for item in opened["items"]],
                [str(withdrawn), str(retained)],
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
            [(str(strong), 3), (str(retained), 2)],
        )
        history = self.envelope(self.client.get(url, params={"historical": "true"}))
        self.assertEqual(
            [item["talentId"] for item in history["items"]],
            [str(retained), str(strong)],
        )

    def test_no_explicit_requirements_preserves_candidates_and_skips_enhanced_recall(
        self,
    ):
        job = self.job(min_years=None)
        candidate = self.applicant(months=None)
        profile = self.jobs[job][0]
        with self.engine.begin() as c:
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
        response = self.envelope(self.open(job))
        self.assertEqual((response["unknownCount"], response["excludedCount"]), (0, 0))
        self.assertEqual(
            [int(row["talentId"]) for row in response["items"]], [candidate]
        )
        self.assertEqual(response["items"][0]["requirements"], [])
        self.assertEqual(response["items"][0]["reason"], "岗位未设置必备筛选条件")
        self.lexical.assert_not_called()
        self.vector.assert_not_called()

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

    def test_recall_deduplicates_and_rejects_old_generation_and_profile_version(self):
        job = self.job()
        base = self.applicant()
        current = self.applicant()
        old_generation = self.applicant()
        old_profile = self.applicant()
        vector_lag = self.applicant()
        q = sys_talent_search_refresh.c
        with self.engine.begin() as c:
            c.execute(
                update(sys_talent_search_refresh)
                .where(q.talent_id.in_(list(self.owners)))
                .values(
                    generation=10, applied_generation=10, vector_applied_generation=10
                )
            )
            c.execute(
                update(sys_talent_search_refresh)
                .where(q.talent_id == vector_lag)
                .values(vector_applied_generation=9)
            )

        def record(owner, generation=10, version=1, channel="lexical"):
            return {
                "talent_id": owner,
                "generation": generation,
                "profile_version": version,
                "channel": channel,
            }

        self.lexical.return_value = [
            record(old_generation, generation=9),
            record(current),
            record(current),
            record(old_profile, version=0),
        ]
        self.vector.return_value = [
            record(vector_lag, channel="vector"),
            record(current, channel="vector"),
        ]
        with patch.object(recommendation, "_BATCH_SIZE", 1):
            opening = self.envelope(self.open(job))
        self.assertEqual(
            [int(item["talentId"]) for item in opening["items"]], [base, current]
        )
        self.assertEqual(set(self.match_rows(job)), {base, current})
        c = recommend_window_item.c
        with self.engine.connect() as conn:
            owners = conn.scalars(
                select(c.talent_id).where(c.window_id == int(opening["id"]))
            ).all()
        self.assertCountEqual(owners, [base, current])

    def test_current_seats_can_identify_people_without_leaking_contacts_or_historical_names(
        self,
    ):
        job = self.job()
        owner = self.applicant()
        contactlike = self.applicant()
        with self.engine.begin() as conn:
            conn.execute(
                update(resume_basic)
                .where(resume_basic.c.resume_id == self.owners[contactlike])
                .values(name="person@example.test")
            )
            inserted(
                conn,
                resume_work_experience,
                resume_id=self.owners[owner],
                sort_no=0,
                is_ongoing=1,
                company_name="示例企业 person@example.test",
                position_title="运营专员",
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
        job = self.job(min_years=None, skill_kind="method")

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
        self.assertTrue(window["hasQualificationRules"])
        self.assertTrue(window["hasEffectiveCriteria"])
        self.assertEqual(
            [int(item["talentId"]) for item in window["items"]], [best, eligible]
        )
        self.assertEqual(
            [int(item["talentId"]) for item in window["pending"]], [uncertain]
        )
        self.assertTrue(window["items"][0]["requirements"][0]["evidence"][0]["snippet"])
        self.assertGreater(
            sum(window["items"][0]["preferredHits"]),
            sum(window["items"][1]["preferredHits"]),
        )

    def test_review_pagination_survives_withdrawal_and_filters_evidence_and_permission(
        self,
    ):
        job = self.job()
        withdrawn = self.applicant(months=None)
        first_pending = self.applicant(months=None)
        next_pending = self.applicant(months=None)
        rejected = self.applicant(months=1)
        eligible = self.applicant()
        opening = self.envelope(self.open(job, size=1))
        self.assertEqual((opening["unknownCount"], opening["excludedCount"]), (3, 1))
        self.assertEqual(len(opening["pendingConditions"]), 1)
        missing = opening["pendingConditions"][0]["requirementId"]
        self.assertTrue(opening["scanComplete"])
        self.assertFalse(opening["canRefill"])
        self.assertEqual(int(opening["items"][0]["talentId"]), eligible)
        self.assertEqual(len(opening["items"][0]["preferredHits"]), 3)
        with self.engine.begin() as conn:
            conn.execute(
                update(talent)
                .where(talent.c.id == withdrawn)
                .values(contact_consent_status=2)
            )
            conn.execute(
                update(talent)
                .where(talent.c.id == next_pending)
                .values(contact_consent_status=1)
            )
        path = f"/v1/recommendations/windows/{opening['id']}/reviews"
        selector = {"decision": "pending", "requirementId": missing, "pageSize": 1}
        first = self.envelope(self.client.get(path, params=selector))
        self.assertEqual(
            [str(first_pending)], [row["talentId"] for row in first["items"]]
        )
        self.assertEqual(first["items"][0]["contactPermission"], "unknown")
        self.assertTrue(first["nextCursor"])
        second = self.envelope(
            self.client.get(path, params={**selector, "afterId": first["nextCursor"]})
        )
        self.assertEqual(
            [str(next_pending)], [row["talentId"] for row in second["items"]]
        )
        self.assertEqual(second["items"][0]["contactPermission"], "confirmed")
        self.assertIsNone(second["nextCursor"])
        eligible_contact = self.envelope(
            self.client.get(path, params={**selector, "contactPermission": "confirmed"})
        )
        self.assertEqual(eligible_contact, second)
        none = self.envelope(
            self.client.get(
                path, params={**selector, "requirementId": "9007199254740993"}
            )
        )
        self.assertEqual(none, {"items": [], "nextCursor": None})
        excluded = self.envelope(
            self.client.get(
                path, params={"decision": "excluded", "requirementId": missing}
            )
        )
        self.assertEqual(
            [str(rejected)], [row["talentId"] for row in excluded["items"]]
        )
        self.assertEqual(
            self.client.get(path, params={"decision": "eligible"}).status_code, 422
        )

    def test_history_discovery_survives_close_and_keeps_candidate_data_private(self):
        job = self.job()
        self.applicant()
        first = self.envelope(self.open(job))
        second = self.envelope(self.open(job))
        with self.engine.begin() as conn:
            conn.execute(
                update(job_basic).where(job_basic.c.job_id == job).values(status=4)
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
            conn.execute(text("UPDATE job SET tenant_id=5 WHERE id=:id"), {"id": job})
        self.assertEqual(
            self.envelope(self.client.get(path, params=params))["total"], 0
        )

    def test_workspace_readiness_and_last_window_follow_published_basis(self):
        job = self.job()
        path = f"/v1/recommendations/projects/{job}"

        def project():
            detail = self.envelope(self.client.get(path))
            listed = self.envelope(
                self.client.get(
                    "/v1/recommendations/projects", params={"search": self.marker}
                )
            )
            self.assertEqual(listed["list"], [detail])
            return detail["ready"], detail["latestWindowId"]

        self.assertEqual(project(), (True, None))
        first = self.envelope(self.open(job))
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
            c.execute(
                update(job_basic).where(job_basic.c.job_id == job).values(status=3)
            )
        self.assertEqual(self.client.get(path).status_code, 404)
        self.assertEqual(self.open(job).status_code, 409)

    def test_window_archive_requires_visible_owning_project_even_when_recruitment_ends(
        self,
    ):
        job = self.job()
        window = self.envelope(self.open(job))["id"]
        url = f"/v1/recommendations/windows/{window}"
        with self.engine.begin() as c:
            c.execute(
                update(job_basic).where(job_basic.c.job_id == job).values(status=4)
            )
        self.assertTrue(
            self.envelope(self.client.get(url, params={"historical": "true"}))[
                "archived"
            ]
        )
        with self.engine.begin() as c:
            c.execute(text("UPDATE job SET tenant_id=2 WHERE id=:id"), {"id": job})
        self.assertEqual(
            self.client.get(url, params={"historical": "true"}).status_code, 404
        )
        self.assertEqual(self.client.get(url + "/exclusions/1").status_code, 404)
        with self.engine.begin() as c:
            c.execute(
                text("UPDATE job SET tenant_id=0,is_deleted=1 WHERE id=:id"),
                {"id": job},
            )
        self.assertEqual(
            self.client.get(url, params={"historical": "true"}).status_code, 404
        )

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

        path = f"/v1/jobs/{job}/portrait"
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
        self.assertEqual(condition["talentTarget"], "人才画像 · 累计工作月数")
        self.assertEqual(condition["adjustment"]["operation"], "relaxed")
        self.assertTrue(condition["adjustment"]["originalDiffers"])
        self.assertEqual(condition["evidence"], minimum["evidence"])
        self.assertEqual(self.client.put(path, json=payload).status_code, 409)

        window_path = f"/v1/recommendations/windows/{old_window['id']}"
        refreshed = self.envelope(self.client.get(window_path))
        self.assertNotEqual(refreshed["id"], old_window["id"])
        self.assertCountEqual(
            [int(item["talentId"]) for item in refreshed["items"]],
            [ready, within_relaxed_limit],
        )
        self.assertEqual(self.envelope(self.client.get(window_path)), refreshed)
        with self.engine.connect() as c:
            self.assertEqual(
                c.scalar(
                    select(job_qualification.c.qualification_text).where(
                        job_qualification.c.job_id == job
                    )
                ),
                "2 年以上工作经验",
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
        path = f"/v1/jobs/{job}/portrait"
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
        condition = job_requirement.c
        evidence = job_requirement_evidence.c
        with self.engine.begin() as connection:
            connection.execute(
                update(job_requirement_evidence)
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
        path = f"/v1/jobs/{job}/portrait"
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
        path = f"/v1/jobs/{job}/portrait"
        initial = self.envelope(self.client.get(path))
        rule = {
            "operator": "all",
            "sameExperience": True,
            "terms": [{"kind": "tool", "label": name} for name in self.names],
        }
        condition = {
            "kind": "tool",
            "label": "月报工具实践",
            "tier": "hard",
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
        self.assertEqual([int(item["talentId"]) for item in opened["items"]], [same])
        self.assertEqual(opened["unknownCount"], 1)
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
