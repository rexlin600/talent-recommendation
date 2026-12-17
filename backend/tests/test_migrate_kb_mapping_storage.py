"""Exercise offline migration and interruption recovery on disposable MySQL."""

import os
from pathlib import Path
from tempfile import TemporaryDirectory
from unittest import TestCase, skipUnless

from sqlalchemy import create_engine, inspect, text
from sqlalchemy.engine import make_url

from tools.migrate_kb_mapping_storage import (
    COLUMNS,
    NEW,
    OLD,
    MigrationError,
    _record_id,
    apply,
    preflight,
    rollback,
    verify,
)

# A fixed legacy fixture survives future changes to baseline bootstrap DDL.
_DDL = (
    """
    CREATE TABLE audit_kb_mapping_occurrence (
      id BIGINT NOT NULL PRIMARY KEY, subject_type VARCHAR(24) NOT NULL,
      subject_id BIGINT NOT NULL, path VARCHAR(128) NOT NULL, original VARCHAR(192) NOT NULL,
      context VARCHAR(256) NOT NULL, catalog VARCHAR(32) NOT NULL, status VARCHAR(16) NOT NULL,
      reference VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NULL,
      is_active TINYINT NOT NULL, review_id BIGINT NULL, auto_revision BIGINT NULL,
      updated_at DATETIME(3) DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
      qualifiers JSON NULL
    ) ENGINE=InnoDB
    """,
    """
    CREATE TABLE audit_kb_mapping_review (
      id BIGINT NOT NULL PRIMARY KEY, subject_type VARCHAR(24) NOT NULL,
      catalog VARCHAR(32) NOT NULL, action VARCHAR(16) NOT NULL,
      decision_source VARCHAR(16) NOT NULL, reason VARCHAR(1000),
      target_reference VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NULL,
      result JSON NULL
    ) ENGINE=InnoDB
    """,
    """
    CREATE TABLE ops_kb_term_occurrence (
      id BIGINT UNSIGNED NOT NULL PRIMARY KEY, source_type VARCHAR(24) NOT NULL,
      source_id BIGINT NOT NULL, source_path VARCHAR(192) NOT NULL, catalog VARCHAR(32),
      status VARCHAR(24) NOT NULL, target_ref VARCHAR(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin,
      target_name VARCHAR(192), decision_action VARCHAR(16), decision_source VARCHAR(16),
      decided_at DATETIME(3), status_reason VARCHAR(512), publish_alias TINYINT UNSIGNED NOT NULL,
      source_text TEXT NOT NULL, term_text VARCHAR(192) NOT NULL,
      term_text_masked VARCHAR(192) NOT NULL, is_deleted BIGINT UNSIGNED NOT NULL
    ) ENGINE=InnoDB
    """,
)


class CanonicalIdTests(TestCase):
    def test_accepts_only_real_positive_signed_bigint_identity(self):
        self.assertEqual(_record_id(123), 123)
        self.assertEqual(_record_id("123"), 123)
        for value in (True, 0, "0", "01", -1, 1.1, "1.0", ["1"], "一", "١", 2**63):
            self.assertIsNone(_record_id(value))


@skipUnless(os.getenv("KB_STORAGE_TEST_URL"), "requires isolated KB_STORAGE_TEST_URL")
class StorageMigrationTests(TestCase):
    def setUp(self):
        url = make_url(os.environ["KB_STORAGE_TEST_URL"])
        if url.host != "127.0.0.1" or url.database != "kb_storage_test":
            self.fail("use a disposable loopback-only kb_storage_test schema")
        self.engine = create_engine(url)
        self.addCleanup(self.engine.dispose)
        self.addCleanup(self.clean_schema)
        self.clean_schema()
        path = self.enterContext(TemporaryDirectory())
        self.manifest = Path(path) / "cutover.json"
        with self.engine.begin() as c:
            for ddl in _DDL:
                c.execute(text(ddl))
            c.execute(
                text("""
                INSERT INTO audit_kb_mapping_occurrence
                (id,subject_type,subject_id,path,original,context,catalog,status,
                 reference,is_active,review_id,auto_revision,updated_at,qualifiers)
                VALUES
                (1,'job',30,'job.a','脱敏甲','上下文甲','position','mapped','PABC',1,10,NULL,'2026-12-01 01:00:00.123',JSON_ARRAY()),
                (2,'resume',31,'resume.a','脱敏乙','上下文乙','position','mapped','PABC',1,NULL,11,'2026-12-01 01:00:00.124',NULL),
                (3,'resume',31,'resume.b','脱敏丙','上下文丙','position','mapped','PABC',1,NULL,11,'2026-12-01 01:00:00.125',JSON_ARRAY()),
                (4,'resume',32,'resume.a','脱敏丁','上下文丁','position','mapped','PABC',1,NULL,99,'2026-12-01 01:00:00.126',NULL),
                (5,'talent',33,'talent.a','脱敏戊','上下文戊','position','ignored',NULL,0,12,NULL,'2026-12-01 01:00:00.127',NULL),
                (6,'resume',31,'resume.c','脱敏己','上下文己','position','deferred',NULL,1,13,NULL,'2026-12-01 01:00:00.128',NULL),
                (7,'resume',31,'resume.d','脱敏庚','上下文庚','ethnicity','pending',NULL,1,NULL,NULL,'2026-12-01 01:00:00.129',NULL),
                (8,'resume',32,'resume.b','脱敏辛','上下文辛','position','mapped','PABC',1,NULL,12,'2026-12-01 01:00:00.129',NULL)
            """)
            )
            c.execute(
                text("""
                INSERT INTO audit_kb_mapping_review VALUES
                (10,'resume','position','bind','manual','手工决定','PABC',JSON_OBJECT()),
                (11,'mapping','position','alias','judge','模型归一','PABC',JSON_OBJECT('revision',11,'items',JSON_ARRAY('2','3'))),
                (12,'talent','position','ignore','manual','手工忽略',NULL,JSON_OBJECT()),
                (13,'resume','position','defer','manual','暂缓',NULL,JSON_OBJECT()),
                (14,'mapping','position','bind','rule','重复、不能猜','PABC',JSON_OBJECT('revision','11','items',JSON_ARRAY(3))),
                (15,'judge_attempt','position','retry','judge','重试','PABC',JSON_OBJECT('revision',99,'items',JSON_ARRAY('4'))),
                (16,'mapping','position','bind','judge','目标不符','Pxyz',JSON_OBJECT('revision',99,'items',JSON_ARRAY('4'))),
                (17,'mapping','skill','bind','judge','词库不符','PABC',JSON_OBJECT('revision',99,'items',JSON_ARRAY('4'))),
                (18,'mapping','position','bind','judge','版本不符','PABC',JSON_OBJECT('revision',1,'items',JSON_ARRAY('4'))),
                (19,'mapping','position','bind','judge','单回执重复项','PABC',JSON_OBJECT('revision',12,'items',JSON_ARRAY('8',8)))
            """)
            )
            c.execute(
                text("""
                INSERT INTO ops_kb_term_occurrence
                (id,source_type,source_id,source_path,catalog,status,target_ref,target_name,
                 decision_action,decision_source,decided_at,status_reason,publish_alias,
                 source_text,term_text,term_text_masked,is_deleted)
                SELECT id,subject_type,subject_id,path,catalog,
                       CASE status WHEN 'mapped' THEN 'resolved'
                           WHEN 'ignored' THEN 'ignored'
                           WHEN 'deferred' THEN 'pending_manual' END,
                       reference,IF(reference IS NULL,NULL,'标准名称快照'),
                       CASE status WHEN 'mapped' THEN 'bind' WHEN 'ignored' THEN 'ignore' END,
                       CASE WHEN review_id IN (10,12) THEN 'manual'
                           WHEN auto_revision IS NOT NULL THEN 'judge' END,
                       IF(status IN ('mapped','ignored'),'2026-12-01 01:10:00.456',NULL),
                       '归档原因快照',IF(id IN (1,2),1,0),'合成来源原文', '合成词条原文',original,IF(is_active,0,id)
                FROM audit_kb_mapping_occurrence WHERE catalog<>'ethnicity'
            """)
            )

    def clean_schema(self):
        with self.engine.begin() as c:
            tables = ", ".join(f"`{n}`" for n in (*OLD, *NEW))
            c.exec_driver_sql("DROP TABLE IF EXISTS " + tables)

    def test_read_only_preflight_atomic_apply_idempotence_and_rollback(self):
        with self.engine.connect() as c:
            c.exec_driver_sql("SET TRANSACTION READ ONLY")
            before = preflight(c)
            self.assertEqual(before["phase"], "legacy")
            self.assertFalse(self.manifest.exists())
            self.assertEqual(
                {
                    k: before[k]
                    for k in (
                        "manual_linked",
                        "auto_linked",
                        "auto_unlinked",
                        "auto_ambiguous",
                    )
                },
                {
                    "manual_linked": 2,
                    "auto_linked": 1,
                    "auto_unlinked": 1,
                    "auto_ambiguous": 2,
                },
            )
        with self.engine.connect() as c:
            after = apply(c, self.manifest)
            self.assertEqual(after["phase"], "cutover")
            self.assertEqual(set(inspect(c).get_table_names()), set(NEW))
            self.assertEqual(apply(c, self.manifest), after)
            self.assertEqual(verify(c, self.manifest), after)
            self.assertEqual(
                {k: after[k] for k in ("occurrence", "events", "archive")},
                {k: before[k] for k in ("occurrence", "events", "archive")},
            )
            pointers = c.execute(
                text("SELECT id,effective_review_id FROM kb_mapping_occurrence")
            ).all()
            self.assertEqual(
                dict(pointers),
                {1: 10, 2: 11, 3: None, 4: None, 5: 12, 6: None, 7: None, 8: None},
            )
            row = c.execute(
                text("""
                SELECT review_id,decision_action,decision_source,target_name_snapshot,
                       decision_reason_snapshot,publish_alias,DATE_FORMAT(decided_at,'%f'),
                       DATE_FORMAT(updated_at,'%f')
                FROM kb_mapping_occurrence WHERE id=1
            """)
            ).one()
            self.assertEqual(
                tuple(row),
                (
                    10,
                    "bind",
                    "manual",
                    "标准名称快照",
                    "归档原因快照",
                    1,
                    "456000",
                    "123000",
                ),
            )
            self.assertEqual(rollback(c, self.manifest)["phase"], "staged")
            self.assertEqual(set(inspect(c).get_table_names()), set(OLD))
            self.assertEqual(apply(c, self.manifest), after)

    def test_interruption_at_each_durable_checkpoint_is_resumable(self):
        for cut in ("manifest-written", "columns-staged", "data-staged", "renamed"):
            with self.subTest(cut=cut), self.engine.connect() as c:

                def stop(step, cut=cut):
                    if step == cut:
                        raise InterruptedError(cut)

                with self.assertRaises(InterruptedError):
                    apply(c, self.manifest, checkpoint=stop)
                self.assertEqual(apply(c, self.manifest)["phase"], "cutover")
                self.assertEqual(rollback(c, self.manifest)["phase"], "staged")

    def test_preflight_rejects_diverged_projection_before_creating_manifest(self):
        with self.engine.begin() as c:
            c.exec_driver_sql(
                "UPDATE ops_kb_term_occurrence SET source_id=99 WHERE id=2"
            )
        with self.engine.connect() as c, self.assertRaises(MigrationError):
            apply(c, self.manifest)
        self.assertFalse(self.manifest.exists())
        with self.engine.connect() as c:
            cols = {row["name"] for row in inspect(c).get_columns(OLD[0])}
            self.assertFalse(cols & COLUMNS.keys())

    def test_resume_and_rollback_fail_closed_when_rows_change(self):
        with self.engine.connect() as c:

            def stop(step):
                if step == "columns-staged":
                    raise InterruptedError(step)

            with self.assertRaises(InterruptedError):
                apply(c, self.manifest, checkpoint=stop)
        with self.engine.begin() as c:
            c.exec_driver_sql(
                "UPDATE audit_kb_mapping_review SET reason='changed' WHERE id=12"
            )
        with self.engine.connect() as c, self.assertRaises(MigrationError):
            apply(c, self.manifest)
        with self.engine.begin() as c:
            c.exec_driver_sql(
                "UPDATE audit_kb_mapping_review SET reason='手工忽略' WHERE id=12"
            )
        with self.engine.connect() as c:
            apply(c, self.manifest)
        with self.engine.begin() as c:
            c.exec_driver_sql(
                "UPDATE kb_mapping_occurrence SET decision_action='ignore' WHERE id=1"
            )
        with self.engine.connect() as c, self.assertRaises(MigrationError):
            rollback(c, self.manifest)
        with self.engine.connect() as c:
            self.assertEqual(set(inspect(c).get_table_names()), set(NEW))
