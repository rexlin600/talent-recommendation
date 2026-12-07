import os
import unittest
from datetime import datetime
from hashlib import sha256
from unittest.mock import Mock, patch
from uuid import uuid4

from app.apps.web.main import create_app
from app.common.enums.resume_enums import ResumeStatus
from app.common.util.database_util import inserted
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.dao.job_portrait import JobPortraitDAO
from app.dao.talent_construction import mark_profile_pending
from app.dao.talent_profile import refresh_resume_portrait_knowledge
from app.models.job import job_basic, job_qualification, job_recruiting
from app.models.job_portrait import job_portrait_build, job_portrait_condition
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
from app.services.job.service import JobService
from app.services.talent import recommendation
from app.services.talent.profile_worker import ProfileWorker
from app.services.talent.search_projection import candidate_rows
from cryptography.fernet import Fernet
from fastapi.testclient import TestClient
from sqlalchemy import delete, select, text, update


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
            c.execute(delete(recommend_window_item).where(i.window_id.in_(windows)))
            c.execute(delete(recommend_window).where(w.job_id.in_(self.jobs)))
            c.execute(delete(talent_job_match).where(m.job_id.in_(self.jobs)))
            for job, (profile, task, snapshot) in self.jobs.items():
                for table in (job_basic, job_qualification, job_recruiting):
                    c.execute(delete(table).where(table.c.job_id == job))
                c.execute(
                    text("DELETE FROM job_portrait_condition WHERE job_profile_id=:id"),
                    {"id": profile},
                )
                c.execute(
                    text("DELETE FROM job_portrait_build WHERE job_profile_id=:id"),
                    {"id": profile},
                )
                c.execute(text("DELETE FROM job_profile WHERE id=:id"), {"id": profile})
                c.execute(
                    text("DELETE FROM job_parse_snapshot WHERE id=:id"),
                    {"id": snapshot},
                )
                c.execute(text("DELETE FROM job_parse_task WHERE id=:id"), {"id": task})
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
                job_basic.insert().values(job_id=job, title=f"合成岗位 {self.marker}")
            )
            c.execute(
                job_qualification.insert().values(job_id=job, work_years_min=min_years)
            )
            c.execute(job_recruiting.insert().values(job_id=job, status=2))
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
                text("INSERT INTO job_profile(job_id) VALUES (:job)"),
                {"job": job},
            ).lastrowid
            self.jobs[job] = profile, task, snapshot
            c.execute(
                text("UPDATE job SET parse_snapshot_id=:snapshot WHERE id=:job"),
                {"job": job, "snapshot": snapshot},
            )
            self.publish_job_portrait(c, job, profile, 1, 1, min_years=min_years)
        return job

    def publish_job_portrait(
        self, conn, job, profile, facts_token, build_key, *, min_years=2
    ):
        portrait = conn.execute(
            text("""
            INSERT INTO job_portrait_build(job_profile_id,facts_token,
                input_digest,model_version,producer_version,state)
            VALUES (:profile,:token,:digest,'fixture','fixture',3)
        """),
            {
                "profile": profile,
                "token": facts_token,
                "digest": sha256(f"{job}:{facts_token}:{build_key}".encode()).digest(),
            },
        ).lastrowid
        proof = (
            '[{"sourceTable":"job","sourceId":"'
            + str(job)
            + '","field":"title","quote":"测试依据"}]'
        )
        conn.execute(
            text("""
            INSERT INTO job_portrait_condition (
                job_profile_id,job_portrait_build_id,sort_order,tier,dimension,kind,label,concept_code,min_value,unit,
                experience_group,basis,evidence
            ) VALUES (:profile,:portrait,:sort_order,:tier,:dimension,:kind,:label,:code,:minimum,:unit,
                :group_key,'explicit',:proof)
        """),
            [
                {
                    "profile": profile,
                    "portrait": portrait,
                    "sort_order": index + 1,
                    "tier": "required" if index == 0 else "bonus",
                    "dimension": "capability",
                    "kind": "tool",
                    "label": name,
                    "code": code,
                    "minimum": None,
                    "unit": None,
                    "group_key": "same-delivery",
                    "proof": proof,
                }
                for index, (code, name) in enumerate(
                    zip(self.codes, self.names, strict=True)
                )
            ]
            + (
                [
                    {
                        "profile": profile,
                        "portrait": portrait,
                        "sort_order": len(self.codes) + 1,
                        "tier": "hard",
                        "dimension": "basic",
                        "kind": "work_years",
                        "label": "工作经验",
                        "code": None,
                        "minimum": min_years,
                        "unit": "year",
                        "group_key": None,
                        "proof": proof,
                    }
                ]
                if min_years is not None
                else []
            ),
        )
        conn.execute(
            text("UPDATE job_profile SET current_build_id=:build WHERE id=:profile"),
            {"build": portrait, "profile": profile},
        )
        return portrait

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

    def test_no_explicit_requirements_preserves_candidates_and_skips_enhanced_recall(
        self,
    ):
        job = self.job()
        candidate = self.applicant(months=None)
        with self.engine.begin() as c:
            c.execute(
                text("""
                    DELETE c FROM job_portrait_condition c
                    JOIN job_profile p ON p.id=c.job_profile_id
                    WHERE p.job_id=:job AND c.sort_order<>1
                """),
                {"job": job},
            )
            c.execute(
                text("""
                    UPDATE job_portrait_condition c
                    JOIN job_profile p ON p.id=c.job_profile_id
                    SET c.label='工作经验不限',c.kind='experience',c.concept_code=NULL
                    WHERE p.job_id=:job
                """),
                {"job": job},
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
            self.publish_job_portrait(c, job, self.jobs[job][0], 2, 2)
        published = self.envelope(self.open(job))
        self.assertNotIn("jobVersion", published)
        self.assertNotIn("jobPortraitVersion", published)

    def test_window_keeps_independent_portrait_generation_for_same_fact(self):
        job = self.job()
        first = self.envelope(self.open(job))
        with self.engine.begin() as c:
            replacement = self.publish_job_portrait(c, job, self.jobs[job][0], 1, 2)
        second = self.envelope(self.open(job))
        first_again = self.envelope(
            self.client.get(f"/v1/recommendations/windows/{first['id']}")
        )
        self.assertEqual(first_again, first)
        with self.engine.connect() as c:
            windows = recommend_window.c
            pinned = c.scalars(
                select(windows.job_portrait_id)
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
            "expectedPortraitId": original["id"],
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
        self.assertEqual(calibrated["baseBuildId"], original["id"])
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
                    select(job_qualification.c.work_years_min).where(
                        job_qualification.c.job_id == job
                    )
                ),
                2,
            )
            windows = recommend_window.c
            self.assertEqual(
                c.scalar(
                    select(windows.job_portrait_id).where(
                        windows.id == int(old_window["id"])
                    )
                ),
                int(original["id"]),
            )

    def test_priority_change_reorders_supported_candidates_and_running_ai_keeps_the_manual_version(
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
                json={"expectedPortraitId": original["id"], "condition": new_condition},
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
                    "expectedPortraitId": result["id"],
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
            p = job_portrait_build.c
            profile = self.jobs[job][0]
            later_build = inserted(
                connection,
                job_portrait_build,
                job_profile_id=profile,
                facts_token=1,
                state=3,
                input_digest=sha256(b"late-ai").digest(),
                model_version="fixture",
                producer_version="fixture",
            )
            JobPortraitDAO(connection)._advance_publication(
                {"job_profile_id": profile, "facts_token": 1, "id": later_build},
                self.marker,
            )
            self.assertEqual(
                connection.scalar(
                    select(p.base_build_id).where(p.id == int(changed["id"]))
                ),
                int(original["id"]),
            )
        self.assertEqual(self.envelope(self.client.get(path))["id"], changed["id"])

    def test_correction_back_to_the_quoted_source_is_marked_as_aligned(self):
        job = self.job()
        profile, _, snapshot = self.jobs[job]
        condition = job_portrait_condition.c
        with self.engine.begin() as connection:
            connection.execute(
                update(job_portrait_condition)
                .where(
                    condition.job_profile_id == profile, condition.kind == "work_years"
                )
                .values(
                    evidence=[
                        {
                            "source_table": "job_parse_snapshot",
                            "source_id": str(snapshot),
                            "field": "input_text",
                            "quote": "工作年限：1年以上",
                            "line_no": 3,
                        }
                    ]
                )
            )
        path = f"/v1/jobs/{job}/portrait"
        old = self.envelope(self.client.get(path))
        minimum = next(row for row in old["conditions"] if row["kind"] == "work_years")
        changed = self.envelope(
            self.client.put(
                path,
                json={
                    "expectedPortraitId": old["id"],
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
            "tier": "required",
            "rule": rule,
        }
        current = self.envelope(
            self.client.put(
                path, json={"expectedPortraitId": initial["id"], "condition": condition}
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
                path, json={"expectedPortraitId": current["id"], "condition": relaxed}
            )
        )
        updated = self.envelope(
            self.client.get(f"/v1/recommendations/windows/{opened['id']}")
        )
        self.assertCountEqual(
            [int(item["talentId"]) for item in updated["items"]], [same, split]
        )
