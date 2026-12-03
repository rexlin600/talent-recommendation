import os
import unittest
from datetime import date, datetime
from unittest.mock import Mock

from sqlalchemy import insert, select, update
from sqlalchemy.exc import IntegrityError
from sqlalchemy.pool import NullPool

from app.core.config import Settings
from app.core.database.engine import database_engine
from app.dao import talent_profile as dao
from app.dao.talent_construction import mark_revised_source_pending
from app.models import resume as r
from app.models.talent import (
    talent,
    talent_profile,
    talent_profile_supplement,
    talent_resume,
)
from app.models.talent.profile_versioning import (
    DIMENSION_TABLES,
    talent_profile_version,
    talent_profile_version_evidence,
)
from app.services.talent.profile_dimensions import generate_dimension
from app.services.talent.profile_findings import summarize


def seven_dimensions():
    return {name: [] for name in DIMENSION_TABLES}


class ProfilePersistenceRules(unittest.TestCase):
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
            seven_dimensions() | {"skill_method": [{"label": "X"}]},
            *[
                seven_dimensions()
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
            connection = Mock()
            with self.subTest(dims=dims), self.assertRaises(ValueError):
                dao.write_version(
                    connection,
                    profile_version=1,
                    build_id=1,
                    digest=b"a" * 32,
                    assessed_at=datetime(2026, 1, 1),
                    frozen=frozen,
                    summary={},
                    dimensions=dims,
                )
            connection.execute.assert_not_called()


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
            talent_profile,
            r.resume,
            *dao._FACT_COLUMNS,
            talent_profile_supplement,
            talent_profile_version,
            *DIMENSION_TABLES.values(),
            talent_profile_version_evidence,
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
                    confirmed_at=datetime(2025, 1, 2),
                    status=3,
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
            insert(r.resume_certificate).values(
                id=102, resume_id=22, certificate_name="证书甲"
            )
        )
        self.c.execute(
            insert(r.resume_certificate).values(
                id=103, resume_id=22, certificate_name="未采纳"
            )
        )
        self.c.execute(
            insert(r.resume_certificate).values(
                id=104, resume_id=23, certificate_name="不同归属"
            )
        )
        self.c.execute(
            insert(talent_profile_supplement).values(
                id=7,
                talent_id=1,
                supplement_type=1,
                fact_key="cert",
                fact_label="证书甲",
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

    def test_only_live_adopted_secondary_revision_queues_its_own_profile(self):
        for owner, primary in [(1, 21), (2, 23)]:
            self.c.execute(
                insert(talent_profile).values(
                    talent_id=owner,
                    resume_primary_id=primary,
                    profile_version=2,
                    state=2,
                )
            )

        def states():
            return list(
                self.c.scalars(
                    select(talent_profile.c.state).order_by(talent_profile.c.talent_id)
                )
            )

        mark_revised_source_pending(self.c, 22, "test")
        self.assertEqual(states(), [6, 2])
        self.c.execute(update(talent_profile).values(state=2))
        self.c.execute(
            update(talent_profile_supplement).values(revoked_at=datetime(2025, 2, 1))
        )
        mark_revised_source_pending(self.c, 22, "test")
        self.assertEqual(states(), [2, 2])
        self.c.execute(
            update(talent_profile_supplement).values(revoked_at=None, is_deleted=7)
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
        changed = dao.freeze_inputs(self.c, 1)
        self.assertEqual(changed["knowledge"]["skill"], {})
        self.assertNotEqual(dao.input_digest(changed), dao.input_digest(frozen))
        self.c.execute(
            update(r.resume_certificate)
            .where(r.resume_certificate.c.id == 102)
            .values(certificate_name="变更")
        )
        changed = dao.freeze_inputs(self.c, 1)
        self.assertEqual(changed["facts"]["resume_certificate"], [])
        self.assertEqual(changed["sources"], [{"resume_id": 21, "revision": 21}])
        self.c.execute(
            update(r.resume).where(r.resume.c.id == 21).values(confirmed_at=None)
        )
        self.assertIsNone(dao.freeze_inputs(self.c, 1))

    def test_version_keeps_evidence_and_does_not_overwrite_on_retry_or_cross_owners(
        self,
    ):
        frozen = dao.freeze_inputs(self.c, 1)
        dims = seven_dimensions()
        dims["skill_method"] = [
            {
                "label": "职业技能",
                "evidence": [
                    {
                        "source_type": "resume_skill",
                        "source_resume_id": 21,
                        "source_record_id": 101,
                        "snippet": "职业技能",
                    }
                ],
            }
        ]
        kw = {
            "profile_version": 1,
            "build_id": 1,
            "assessed_at": datetime(2026, 1, 1),
            "digest": dao.input_digest(frozen),
            "frozen": frozen,
            "summary": {"description": "七维画像"},
            "dimensions": dims,
        }
        dao.write_version(self.c, **kw)
        with self.assertRaises(IntegrityError):
            dao.write_version(self.c, **kw)
        row = dao.read_version(self.c, 1, 1)
        self.assertEqual(row["dimensions"], dims)
        self.assertEqual(row["source_manifest"]["supplement_ids"], [7])
        self.assertIsNone(dao.read_version(self.c, 2, 1))
        self.c.execute(
            update(talent)
            .where(talent.c.id == 1)
            .values(retention_until=date(2000, 1, 1))
        )
        self.assertIsNone(dao.read_version(self.c, 1, 1))
        self.assertIsNone(dao.freeze_inputs(self.c, 1))

    def test_risk_evidence_is_published_with_the_same_editions_source_revision(self):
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
        dimensions = {
            key: generate_dimension(key, frozen, assessed) for key in DIMENSION_TABLES
        }
        dao.write_version(
            self.c,
            profile_version=1,
            build_id=91,
            digest=dao.input_digest(frozen),
            assessed_at=assessed,
            frozen=frozen,
            summary=summarize(frozen, dimensions, assessed),
            dimensions=dimensions,
        )
        stored = dao.read_version(self.c, 1, 1)
        assessment = stored["summary"]["risk_assessment"]
        self.assertEqual(assessment["assessed_on"], "2024-12-15")
        gap = next(c for c in assessment["checks"] if c["key"] == "employment_gap")
        self.assertEqual(gap["status"], "triggered")
        refs = gap["items"][0]["evidence"]
        self.assertEqual(
            [(r["source_resume_id"], r["source_record_id"]) for r in refs],
            [(21, 201), (21, 202)],
        )
        self.assertIn(
            {"resume_id": 21, "revision": 21}, stored["source_manifest"]["sources"]
        )
