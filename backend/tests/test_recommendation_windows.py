import os
import unittest
from datetime import datetime
from hashlib import sha256
from unittest.mock import Mock, patch
from uuid import uuid4

from fastapi.testclient import TestClient
from sqlalchemy import delete, select, text, update

from app.apps.web.main import create_app
from app.common.enums.resume_enums import ResumeStatus
from app.common.util.database_util import inserted
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.dao.talent_construction import mark_profile_pending
from app.dao.talent_profile import refresh_resume_portrait_knowledge
from app.models.knowledge import kb_mapping_occurrence
from app.models.recommendation import (
    recommend_window,
    recommend_window_item,
    talent_job_match,
)
from app.models.resume import resume, resume_basic, resume_work_experience
from app.models.system import sys_operation_log, sys_talent_search_refresh
from app.models.talent import (
    talent,
    talent_profile,
    talent_profile_evidence,
    talent_profile_finding,
    talent_profile_signal,
    talent_resume,
)
from app.services.talent import recommendation
from app.services.talent.profile_worker import ProfileWorker
from app.services.talent.search_projection import candidate_rows


@unittest.skipUnless(
    os.getenv("RESUME_WORKFLOW_TEST_URL"), "Requires an isolated migrated MySQL schema"
)
class RecommendationWindowMySQLTests(unittest.TestCase):
    def setUp(self):
        settings = Settings(
            database_url=os.environ["RESUME_WORKFLOW_TEST_URL"],
            recommendation_vector_enabled=True,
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
        self.client = self.enterContext(
            TestClient(create_app(Mock(engine=self.engine, settings=settings)))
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
            c.execute(delete(recommend_window_item).where(i.window_id.in_(windows)))
            c.execute(delete(recommend_window).where(w.job_id.in_(self.jobs)))
            c.execute(delete(talent_job_match).where(m.job_id.in_(self.jobs)))
            for job, (source, task, snapshot) in self.jobs.items():
                c.execute(
                    text(
                        "DELETE FROM job_requirement WHERE job_profile_id IN (SELECT id FROM job_profile WHERE job_id=:id)"
                    ),
                    {"id": job},
                )
                c.execute(text("DELETE FROM job_profile WHERE job_id=:id"), {"id": job})
                c.execute(
                    text("DELETE FROM job_parse_snapshot WHERE id=:id"),
                    {"id": snapshot},
                )
                c.execute(text("DELETE FROM job_parse_task WHERE id=:id"), {"id": task})
                c.execute(text("DELETE FROM job_source WHERE id=:id"), {"id": source})
                c.execute(text("DELETE FROM job WHERE id=:id"), {"id": job})
            profiles = select(talent_profile.c.id).where(
                talent_profile.c.talent_id.in_(list(self.owners))
            )
            for table in (
                talent_profile_evidence,
                talent_profile_signal,
                talent_profile_finding,
            ):
                c.execute(delete(table).where(table.c.profile_id.in_(profiles)))
            c.execute(
                delete(talent_profile).where(
                    talent_profile.c.talent_id.in_(list(self.owners))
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

    def job(self, *, min_years=2):
        with self.engine.begin() as c:
            job = c.execute(
                text(
                    "INSERT INTO job(source_system,source_job_key,current_profile_version,status) VALUES (:marker,:key,1,2)"
                ),
                {"marker": self.marker, "key": uuid4().hex},
            ).lastrowid
            source = c.execute(
                text("""
                INSERT INTO job_source(job_id, source_version, ingest_method, jd_text, sha256)
                VALUES (:job,'1',1,'模拟岗位要求',:digest)
            """),
                {"job": job, "digest": sha256(self.marker.encode()).hexdigest()},
            ).lastrowid
            task = c.execute(
                text("""
                INSERT INTO job_parse_task(job_source_id, attempt_no, status, parser_version)
                VALUES (:source,1,3,'recommendation-fixture')
            """),
                {"source": source},
            ).lastrowid
            snapshot = c.execute(
                text("""
                INSERT INTO job_parse_snapshot(parse_task_id, parsed_json, quality_status)
                VALUES (:task,JSON_OBJECT(),1)
            """),
                {"task": task},
            ).lastrowid
            self.jobs[job] = source, task, snapshot
            profile = c.execute(
                text(
                    "INSERT INTO job_profile(job_id,profile_version,parse_snapshot_id,state,title,confirmed_at,work_years_min) VALUES (:job,1,:snapshot,2,:title,CURRENT_TIMESTAMP,:years)"
                ),
                {
                    "job": job,
                    "snapshot": snapshot,
                    "title": f"合成岗位 {self.marker}",
                    "years": min_years,
                },
            ).lastrowid
            c.execute(
                text("""
                INSERT INTO job_requirement(job_profile_id,requirement_type,concept_code,requirement_name,evidence_origin,experience_group,is_must_have)
                VALUES (:profile,2,:code,:name,1,'same-delivery',:mandatory)
            """),
                [
                    {
                        "profile": profile,
                        "code": code,
                        "name": name,
                        "mandatory": index == 0,
                    }
                    for index, (code, name) in enumerate(
                        zip(self.codes, self.names, strict=True)
                    )
                ],
            )
        return job

    def open(self, job, size=2, version=1):
        return self.client.post(
            f"/v1/recommendations/jobs/{job}/windows",
            json={"jobVersion": version, "size": size},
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

    def test_job_versions_must_be_current_and_confirmed_when_opened_or_refilled(self):
        job = self.job()
        self.assertEqual(self.open(job, version=2).status_code, 409)
        window = self.envelope(self.open(job))["id"]
        with self.engine.begin() as c:
            c.execute(
                text(
                    "INSERT INTO job_profile(job_id,profile_version,parse_snapshot_id,state,title) VALUES (:id,2,:snapshot,1,'新版草稿')"
                ),
                {"id": job, "snapshot": self.jobs[job][2]},
            )
            c.execute(
                text("UPDATE job SET current_profile_version=2 WHERE id=:id"),
                {"id": job},
            )
        self.assertEqual(self.open(job, version=2).status_code, 409)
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
            c.execute(
                text(
                    "UPDATE job_profile SET state=2,confirmed_at=CURRENT_TIMESTAMP WHERE job_id=:id AND profile_version=2"
                ),
                {"id": job},
            )
        self.assertEqual(self.envelope(self.open(job, version=2))["jobVersion"], 2)
