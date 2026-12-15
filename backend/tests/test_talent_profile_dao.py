import os
import unittest
from datetime import date, datetime
from unittest.mock import patch

from sqlalchemy import create_engine, insert, select, update
from sqlalchemy.pool import NullPool

from app.common.constants.talent_constants import DIMENSION_KEYS
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.dao.talent import profile as dao
from app.dao.talent.construction import mark_revised_source_pending
from app.models import resume as r
from app.models.knowledge import audit_kb_mapping_occurrence
from app.models.system import sys_talent_search_refresh
from app.models.talent import (
    talent,
    talent_portrait,
    talent_portrait_evidence,
    talent_portrait_finding,
    talent_portrait_signal,
    talent_portrait_supplement,
    talent_resume,
)
from app.services.talent.profile.assistance import _display_value, _safe_text
from app.services.talent.profile.dimensions import (
    generate_dimension,
    generate_dimensions,
)
from app.services.talent.profile.facts import write_facts
from app.services.talent.profile.findings import summarize
from app.services.talent.profile.semantics import _row_clips

DIMENSION_KEYS_SET = {key: [] for key in DIMENSION_KEYS}


class ProfilePersistenceRules(unittest.TestCase):
    def test_selected_employer_business_only_fills_unambiguous_directory_industries(
        self,
    ):
        engine = create_engine("sqlite://")
        self.addCleanup(engine.dispose)
        with engine.begin() as connection:
            connection.exec_driver_sql(
                "CREATE TABLE kb_company (id INTEGER, company_name TEXT, state INTEGER, "
                "is_deleted INTEGER, industry_json JSON, aliases JSON, main_business TEXT, "
                "fortune_cn_rank INT, fortune_cn_year INT, fortune_global_rank INT, fortune_global_year INT)"
            )
            connection.exec_driver_sql(
                "CREATE TABLE kb_industry (id INTEGER, concept_code TEXT, concept_name TEXT, "
                "aliases JSON, state INTEGER, is_deleted INTEGER, level_no INTEGER, "
                "parent_code TEXT, review_status INTEGER)"
            )
            connection.exec_driver_sql(
                "INSERT INTO kb_industry VALUES (?, ?, ?, ?, 1, 0, 1, NULL, ?)",
                [
                    (1, "HY000001", "半导体", '["共有领域"]', 1),
                    (2, "HY000002", "银行业", '["银行","共有领域"]', 1),
                    (3, "HY000003", "游戏", "[]", 2),
                ],
            )
            connection.exec_driver_sql(
                "INSERT INTO kb_company (id,company_name,state,is_deleted,industry_json,aliases,main_business) VALUES (?, ?, 1, 0, ?, '[]', ?)",
                [
                    (1, "甲公司", None, "主营半导体的研发与生产。电话 13812345678"),
                    (2, "乙公司", '["HY000002"]', "主营半导体的研发与生产。"),
                    (3, "丙公司", None, "主营共有领域。"),
                    (4, "丁公司", None, "为银行提供软件服务。"),
                    (5, "戊公司", None, "主营游戏开发。"),
                    (6, "己公司", None, "主营银行业的软件开发。"),
                ],
            )
            facts = {
                dao.WORK: [
                    {"id": key, "resume_id": 11, "company_id": key}
                    for key in range(1, 7)
                ]
            }
            snapshot = {
                "1": {
                    "id": 1,
                    "industry_json": None,
                    "label": "甲公司",
                    "reference": "1",
                }
            }
            knowledge = dao._knowledge(
                connection,
                facts,
                resolved_fields=True,
                primary_resume_id=11,
                confirmed_companies=snapshot,
            )

        directory = knowledge["company"]
        self.assertNotIn("13812345678", directory["1"]["main_business"])
        self.assertEqual(
            directory["1"]["main_business_industry"],
            {"concept_code": "HY000001", "snippet": "主营半导体的研发与生产"},
        )
        self.assertTrue(
            all("main_business_industry" not in directory[str(i)] for i in range(2, 7))
        )
        items = generate_dimension(
            "industry_company",
            {"primary_resume_id": 11, "facts": facts, "knowledge": knowledge},
            datetime(2025, 1, 1),
        )
        industries = [item for item in items if item["kind"] == "industry"]
        self.assertEqual(
            [(item["label"], item["facts"]["origin"]) for item in industries],
            [("半导体", "company_directory"), ("银行业", "company_directory")],
        )
        self.assertEqual(
            industries[0]["evidence"][0]["snippet"], "主营半导体的研发与生产"
        )

    def test_archived_candidates_respect_the_exact_source_and_adoption(self):
        def episode(row_id, status="completed"):
            return {
                "sourceTable": dao.WORK,
                "sourceRowId": str(row_id),
                "status": status,
                "candidates": [],
            }

        def snapshot(episodes):
            return {
                "format": dao._KNOWLEDGE_SNAPSHOT_FORMAT,
                "knowledge": {},
                "catalog_fields": {},
                "portrait_terms": [],
                "portrait_references": [],
                "semantic": {"version": 1, "experiences": episodes},
            }

        frozen = {
            "primary_resume_id": 11,
            "sources": [{"resume_id": 11}, {"resume_id": 12}],
            "facts": {
                dao.WORK: [
                    {"id": 3, "resume_id": 11},
                    {"id": 4, "resume_id": 11},
                    {"id": 5, "resume_id": 12, "supplement_id": 7},
                ]
            },
        }
        dao._restore_source_knowledge(
            frozen,
            {
                11: snapshot([episode(3), episode(4, "failed"), episode(5)]),
                12: snapshot([episode(5), episode(6)]),
            },
        )
        self.assertEqual(
            frozen["knowledge"]["archived_semantics"],
            {f"11/{dao.WORK}/3": [], f"12/{dao.WORK}/5": []},
        )

    def test_original_experience_quote_requires_the_same_applied_fact_and_period(self):
        original = {
            "company_name": "甲公司",
            "position_title": "技术工程师",
            "responsibilities": "交付车载充电模块",
            "start_date": "2023-04-01",
        }
        applied = {"id": 25, "resume_id": 21, **original}
        item = {
            "field": "work.0.responsibilities",
            "quote": "交付车载充电模块。联系人电话 13812345678。",
            "location": "第 2 页",
        }
        matched = dao._match_original_experience_evidence(
            {dao.WORK: [applied]}, [original], [], [None, item | {"quote": True}, item]
        )
        self.assertEqual(len(matched["21/resume_work_experience/25"]), 1)
        evidence = matched["21/resume_work_experience/25"][0]
        self.assertEqual(evidence["field"], "responsibilities")
        self.assertEqual(evidence["location"], "第 2 页")
        self.assertNotIn("13812345678", evidence["quote"])
        captured = _row_clips(
            applied | {"original_evidence": [evidence]},
            ("responsibilities",),
            safe_text=_safe_text,
            display_value=_display_value,
        )
        self.assertEqual(captured[0]["quote"], evidence["quote"])
        self.assertEqual(captured[0]["location"], "第 2 页")
        for edits in (
            {"start_date": "2024-04-01"},
            {"responsibilities": "交付换电站"},
        ):
            with self.subTest(edits=edits):
                self.assertEqual(
                    dao._match_original_experience_evidence(
                        {dao.WORK: [applied | edits]}, [original], [], [item]
                    ),
                    {},
                )

    def test_hash_tracks_business_values_and_ignores_reorder_or_audits(self):
        row = {
            "certificate_name": "职业证书",
            "issued_on": date(2020, 1, 1),
            "sort_no": 2,
        }
        base = dao.source_content_hash("resume_certificate", row)
        self.assertEqual(
            base,
            dao.source_content_hash(
                "resume_certificate",
                row
                | {"sort_no": 1, "updated_at": "2026-01-01", "issued_on": "2020-01-01"},
            ),
        )
        self.assertNotEqual(
            base,
            dao.source_content_hash(
                "resume_certificate", row | {"certificate_name": "证书 B"}
            ),
        )

    def test_new_certificate_disclosures_keep_the_hash_of_unchanged_adoptions(self):
        row = {"certificate_name": "机动车驾驶证", "certificate_id": 10}
        legacy = dao.input_digest(
            {
                **row,
                "issuer_name": None,
                "issued_on": None,
                "valid_from": None,
                "valid_until": None,
            }
        )
        self.assertEqual(
            dao.source_content_hash(
                "resume_certificate",
                row | {"credential_scope": None, "validity_note": None},
            ),
            legacy,
        )
        self.assertNotEqual(
            dao.source_content_hash(
                "resume_certificate", row | {"credential_scope": "准驾 C1"}
            ),
            legacy,
        )

    def test_unknown_admission_mode_preserves_existing_education_adoptions(self):
        row = {"school_name": "甲校", "is_full_time": 0}
        old_fields = (
            "start_date end_date start_precision end_precision is_ongoing school_id school_name "
            "major_name major_concept_code degree_name education_level is_full_time "
            "coursework activity_description"
        )
        old_hash = dao.input_digest(dict.fromkeys(old_fields.split()) | row)
        for value in (None, 2):
            self.assertEqual(
                dao.source_content_hash(
                    "resume_education", row | {"is_unified_admission": value}
                ),
                old_hash,
            )
        hashes = {old_hash}
        for value in (0, 1):
            hashes.add(
                dao.source_content_hash(
                    "resume_education", row | {"is_unified_admission": value}
                )
            )
        self.assertEqual(len(hashes), 3)

    def test_rejects_incomplete_dimensions_or_foreign_evidence_before_any_write(self):
        frozen = {
            "talent_id": 1,
            "facts": {"resume_skill": [{"id": 2, "resume_id": 5}]},
        }
        valid = {
            "source_type": "resume_skill",
            "source_resume_id": 5,
            "source_record_id": 2,
            "snippet": "技能X",
        }
        for dims in [
            {},
            DIMENSION_KEYS_SET | {"skill_method": [{"label": "X"}]},
            *[
                DIMENSION_KEYS_SET
                | {"skill_method": [{"evidence": [valid | mutation]}]}
                for mutation in [
                    {"source_resume_id": 4},
                    {"source_type": "resume_contact"},
                    {"source_record_id": 3},
                    {"snippet": ""},
                    {"snippet": "长" * 501},
                ]
            ],
        ]:
            with (
                self.subTest(dims=dims),
                self.assertRaises(ValueError),
            ):
                dao.validate_evidence(frozen, dims)


@unittest.skipUnless(
    os.environ.get("RESUME_DAO_MYSQL_TEST") == "1", "Requires configured MySQL"
)
class PortraitDAOMySQLTests(unittest.TestCase):
    def setUp(self):
        engine = database_engine(Settings(), poolclass=NullPool)
        self.addCleanup(engine.dispose)
        self.c = self.enterContext(engine.connect())
        models = [
            talent,
            talent_resume,
            talent_portrait,
            talent_portrait_evidence,
            talent_portrait_finding,
            talent_portrait_signal,
            sys_talent_search_refresh,
            r.resume,
            r.resume_archive_state,
            r.resume_award,
            *(
                model
                for model in dao._FACT_COLUMNS
                if model not in (dao._awards, dao._certificates, dao._evaluations)
            ),
            talent_portrait_supplement,
            audit_kb_mapping_occurrence,
        ]
        for name in [model.name for model in models] + ["kb_skill"]:
            ddl = self.c.exec_driver_sql(f"SHOW CREATE TABLE `{name}`").one()[1]
            self.c.exec_driver_sql(
                ddl.replace("CREATE TABLE", "CREATE TEMPORARY TABLE", 1)
            )
        for owner, primary in [(1, 21), (2, 23)]:
            self.c.execute(insert(talent).values(id=owner, resume_primary_id=primary))
        for doc_id, owner in [(21, 1), (22, 1), (23, 2)]:
            self.c.execute(
                insert(r.resume).values(
                    id=doc_id,
                    channel_code=100,
                    source_key=str(doc_id),
                    sha256="0" * 64,
                    fetched_at=datetime(2025, 1, 1),
                    status=3,
                )
            )
            self.c.execute(
                insert(r.resume_archive_state).values(
                    resume_id=doc_id,
                    confirmed_at=datetime(2025, 1, 2),
                    revision=doc_id,
                )
            )
            self.c.execute(
                insert(talent_resume).values(
                    talent_id=owner, resume_id=doc_id, bind_method=1, bind_reason={}
                )
            )
        self.c.execute(
            insert(r.resume_skill).values(
                id=101,
                resume_id=21,
                skill_name="职业技能",
                concept_code="skill-test",
                skill_type=1,
            )
        )
        self.c.exec_driver_sql(
            "INSERT INTO kb_skill(concept_code,concept_name,skill_kind) VALUES ('skill-test','标准技能','SKILL')"
        )
        self.c.execute(
            insert(r.resume_basic).values(
                resume_id=21,
                name="未采用",
                political_status="未采用",
                total_work_months=24,
            )
        )
        self.c.execute(
            insert(r.resume_award).values(
                kind=2, id=102, resume_id=22, award_name="证书甲"
            )
        )
        self.c.execute(
            insert(r.resume_award).values(
                kind=2, id=103, resume_id=22, award_name="未采纳"
            )
        )
        self.c.execute(
            insert(r.resume_award).values(
                kind=2, id=104, resume_id=23, award_name="不同归属"
            )
        )
        self.c.execute(
            insert(talent_portrait_supplement).values(
                id=7,
                talent_id=1,
                supplement_type=1,
                fact_key="cert",
                source_type="resume_certificate",
                source_record_id=102,
                source_resume_id=22,
                source_content_hash=dao.source_content_hash(
                    "resume_certificate", {"certificate_name": "证书甲"}
                ),
                adoption_method=2,
                adopted_by="test",
                adoption_reason="校验通过",
            )
        )
        for doc_id in (21, 22, 23):
            dao.refresh_resume_portrait_knowledge(self.c, doc_id)

    def _profile(self, owner, primary):
        self.c.execute(
            insert(talent_portrait).values(
                talent_id=owner,
                published_resume_id=primary,
                published_resume_revision=primary,
                profile_version=2,
                state=2,
            )
        )

    def test_only_live_adopted_secondary_revision_queues_its_own_profile(self):
        for owner, primary in [(1, 21), (2, 23)]:
            self._profile(owner, primary)

        def states():
            return list(
                self.c.scalars(
                    select(talent_portrait.c.state).order_by(
                        talent_portrait.c.talent_id
                    )
                )
            )

        mark_revised_source_pending(self.c, 22, "test")
        self.assertEqual(states(), [6, 2])
        self.c.execute(update(talent_portrait).values(state=2))
        self.c.execute(
            update(talent_portrait_supplement).values(revoked_at=datetime(2025, 2, 1))
        )
        mark_revised_source_pending(self.c, 22, "test")
        self.assertEqual(states(), [2, 2])
        self.c.execute(
            update(talent_portrait_supplement).values(revoked_at=None, is_deleted=7)
        )
        mark_revised_source_pending(self.c, 22, "test")
        self.assertEqual(states(), [2, 2])

    def test_freeze_only_confirmed_primary_and_adopted_rows_with_active_knowledge(self):
        frozen = dao.freeze_inputs(self.c, 1)
        self.assertEqual([s["resume_id"] for s in frozen["sources"]], [21, 22])
        (cert,) = frozen["facts"]["resume_certificate"]
        self.assertEqual((cert["id"], cert["supplement_id"]), (102, 7))
        (basic,) = frozen["facts"]["resume_basic"]
        self.assertNotIn("name", basic)
        self.assertNotIn("political_status", basic)
        self.assertEqual(
            frozen["knowledge"]["skill"]["skill-test"]["label"], "标准技能"
        )
        self.assertEqual(
            dao.input_digest(frozen), dao.input_digest(dao.freeze_inputs(self.c, 1))
        )
        self.c.exec_driver_sql("UPDATE kb_skill SET state=2")
        with (
            patch.object(dao, "_knowledge", side_effect=AssertionError("live KB read")),
            patch.object(
                dao, "resolve_fact_fields", side_effect=AssertionError("repeat binding")
            ),
        ):
            unchanged = dao.freeze_inputs(self.c, 1)
            self.assertEqual(dao.input_digest(unchanged), dao.input_digest(frozen))
        dao.refresh_resume_portrait_knowledge(self.c, 21)
        refreshed = dao.freeze_inputs(self.c, 1)
        self.assertEqual(refreshed["knowledge"]["skill"], {})
        self.assertNotEqual(dao.input_digest(refreshed), dao.input_digest(frozen))
        self.c.execute(
            update(r.resume_award)
            .where(r.resume_award.c.id == 102)
            .values(award_name="变更")
        )
        changed = dao.freeze_inputs(self.c, 1)
        self.assertEqual(changed["facts"]["resume_certificate"], [])
        self.assertEqual(changed["sources"], [{"resume_id": 21, "revision": 21}])
        self.c.execute(
            update(r.resume_archive_state)
            .where(r.resume_archive_state.c.resume_id == 21)
            .values(confirmed_at=None)
        )
        self.assertIsNone(dao.freeze_inputs(self.c, 1))

    def test_publication_writes_typed_facts_and_the_risk_verdicts(self):
        assessed = datetime(2024, 12, 15)
        for key, employer, start, end in (
            (201, "甲", date(2023, 1, 1), date(2024, 3, 1)),
            (202, "乙", date(2024, 10, 1), date(2024, 12, 1)),
        ):
            self.c.execute(
                insert(r.resume_work_experience).values(
                    id=key,
                    resume_id=21,
                    company_name=employer,
                    start_date=start,
                    end_date=end,
                    start_precision=2,
                    end_precision=2,
                )
            )
        frozen = dao.freeze_inputs(self.c, 1)
        dimensions = generate_dimensions(frozen, assessed)
        dao.validate_evidence(frozen, dimensions)
        summary = summarize(frozen, dimensions, assessed)
        from app.services.talent.profile.occupational_facts import occupational_facts

        self._profile(1, 21)
        profile_id = self.c.scalar(
            select(talent_portrait.c.id).where(talent_portrait.c.talent_id == 1)
        )
        occupation = occupational_facts(frozen, dimensions, assessed)

        def publish(version):
            write_facts(
                self.c,
                frozen,
                summary,
                "test",
                profile_id=profile_id,
                profile_version=version,
                occupational_facts=occupation,
            )

        publish(3)
        t = talent_portrait_signal.c
        self.assertIn(
            "credential_validity",
            self.c.scalars(
                select(t.signal_type).where(t.profile_id == profile_id)
            ).all(),
        )
        e = talent_portrait_evidence.c
        evidence = self.c.execute(
            select(e.source_record_id, e.source_revision).where(
                e.profile_id == profile_id
            )
        ).all()
        self.assertIn((102, 22), evidence)
        f = talent_portrait_finding.c
        self.assertEqual(
            self.c.scalar(
                select(f.verdict).where(
                    f.profile_id == profile_id,
                    f.finding_type == 3,
                    f.finding_code == "employment_gap",
                )
            ),
            "triggered",
        )
        first = self.c.execute(
            select(f.id, f.finding_key)
            .where(
                f.profile_id == profile_id,
                f.finding_type == 2,
                f.evidence_digest.is_not(None),
            )
            .limit(1)
        ).one()
        self.c.execute(
            update(talent_portrait_finding)
            .where(f.id == first.id)
            .values(review_status=1)
        )
        publish(4)
        self.assertEqual(
            self.c.execute(
                select(f.profile_version, f.review_status)
                .where(
                    f.profile_id == profile_id,
                    f.finding_key == first.finding_key,
                )
                .order_by(f.profile_version)
            ).all(),
            [(3, 1), (4, 1)],
        )

    def test_source_manifest_names_primary_sources_and_supplements(self):
        frozen = dao.freeze_inputs(self.c, 1)
        manifest = dao.source_manifest(frozen)
        self.assertEqual(manifest["primary_resume_id"], 21)
        self.assertEqual(
            manifest["sources"],
            [{"resume_id": 21, "revision": 21}, {"resume_id": 22, "revision": 22}],
        )
        self.assertEqual(manifest["supplement_ids"], [7])
        self.c.exec_driver_sql(
            "UPDATE kb_skill SET concept_name='后来审核的名称' WHERE concept_code='skill-test'"
        )
        published = dao.freeze_inputs(self.c, 1, published_manifest=manifest)
        self.assertEqual(
            published["knowledge"]["skill"]["skill-test"]["label"], "标准技能"
        )
        self.assertEqual(
            dao.freeze_inputs(self.c, 1)["knowledge"]["skill"]["skill-test"]["label"],
            "标准技能",
        )
        dao.refresh_resume_portrait_knowledge(self.c, 21)
        self.assertEqual(
            dao.freeze_inputs(self.c, 1)["knowledge"]["skill"]["skill-test"]["label"],
            "后来审核的名称",
        )

    def test_old_publication_is_readable_until_missing_resume_snapshot_is_backfilled(
        self,
    ):
        manifest = dao.source_manifest(dao.freeze_inputs(self.c, 1))
        self.c.execute(
            update(r.resume_archive_state)
            .where(r.resume_archive_state.c.resume_id == 21)
            .values(portrait_knowledge_snapshot=None)
        )
        with self.assertRaises(dao.MissingResumeKnowledgeSnapshot):
            dao.freeze_inputs(self.c, 1)
        unchanged = dao.freeze_inputs(self.c, 1, published_manifest=manifest)
        self.assertEqual(unchanged["knowledge"], manifest["knowledge"])
        dao.refresh_resume_portrait_knowledge(self.c, 21)
        self.assertEqual(
            dao.freeze_inputs(self.c, 1)["knowledge"], manifest["knowledge"]
        )
