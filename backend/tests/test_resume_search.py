"""Isolated résumé publication tests. No developer database or ES access."""

import json
import unittest
from copy import deepcopy
from datetime import datetime
from hashlib import sha256
from types import SimpleNamespace
from unittest.mock import MagicMock, patch

from cryptography.fernet import Fernet
from pydantic import SecretStr
from sqlalchemy import create_engine

from app.common.util.resume_crypto_util import ResumeCrypto
from app.common.util.value_util import fingerprint
from app.core.search.indices import SearchStore
from app.models import resume as tables
from app.models.talent import talent, talent_resume
from app.services.resume import search
from app.services.resume.search.mapping import RESUME_MAPPING, SECTIONS
from app.services.resume.search.source import documents, headers


class ResumeArchiveIndexTests(unittest.TestCase):
    def setUp(self):
        self.settings = SimpleNamespace(
            resume_data_key=SecretStr(Fernet.generate_key().decode()),
            recommendation_es_prefix="test_archive",
            recommendation_es_batch_size=5,
            recommendation_es_shards=1,
        )
        self.engine = create_engine("sqlite://")
        self.addCleanup(self.engine.dispose)
        # Keep the actual SQL selectors and JSON types. SQLite only needs a
        # minimal table per selector and the digest function for these tests.
        with self.engine.begin() as conn:
            conn.connection.driver_connection.create_function(
                "sha2",
                2,
                lambda value, _: sha256(value.encode()).hexdigest() if value else None,
            )
            for table in (
                tables.resume,
                tables.resume_archive_state,
                talent,
                talent_resume,
                *(table for table, _ in SECTIONS.values()),
            ):
                names = ", ".join(f'"{column.key}"' for column in table.c)
                conn.exec_driver_sql(f'CREATE TABLE "{table.name}" ({names})')
            now = datetime(2026, 1, 1)
            conn.exec_driver_sql(
                "INSERT INTO resume (id,status,is_deleted,channel_code,platform_code,updated_at) "
                "VALUES (1,3,0,100,500,?)",
                (now.isoformat(),),
            )
            conn.exec_driver_sql("INSERT INTO talent (id,is_deleted) VALUES (7,0)")
            conn.exec_driver_sql(
                "INSERT INTO talent_resume (resume_id,talent_id,is_deleted) VALUES (1,7,0)"
            )
            snapshot = {
                "skill_refresh": ["test", 9, 1],
                "original_evidence": {
                    "1/resume_work_experience/12": [
                        {
                            "field": "responsibilities",
                            "quote": "库存管理",
                            "location": "电话 13800000000",
                        },
                        {"field": "responsibilities", "quote": "已经修订的历史片段"},
                    ]
                },
            }
            conn.exec_driver_sql(
                "INSERT INTO resume_archive_state (resume_id,confirmed_at,revision,portrait_knowledge_snapshot) "
                "VALUES (1,?,1,?)",
                (now.isoformat(), json.dumps(snapshot)),
            )
            cipher = ResumeCrypto(self.settings.resume_data_key).encrypt_contact(
                "private-contact"
            )
            conn.exec_driver_sql(
                "INSERT INTO resume_basic (resume_id,id,is_deleted,current_city_code,contact_entries,self_evaluation) "
                "VALUES (1,2,0,'110100',?,?)",
                (
                    json.dumps([{"contact_type": 3, "value_cipher": cipher.hex()}]),
                    "private-contact 13800000000 user@example.org 身份证号 110101199001010011",
                ),
            )
            conn.exec_driver_sql(
                "INSERT INTO resume_work_experience (resume_id,id,is_deleted,responsibilities) "
                "VALUES (1,12,0,'库存管理'), (1,13,1,'已删除')"
            )
            conn.exec_driver_sql(
                "INSERT INTO resume_project_experience (resume_id,id,is_deleted,work_experience_id) "
                "VALUES (1,23,0,12)"
            )
            conn.exec_driver_sql(
                "INSERT INTO resume_skill (resume_id,id,is_deleted,proficiency_code,source_proficiency_code) "
                "VALUES (1,31,0,2,3)"
            )
            conn.exec_driver_sql(
                "INSERT INTO resume_link (resume_id,id,is_deleted,url,title) "
                "VALUES (1,49,0,'https://private.invalid','作品')"
            )
        self.client = MagicMock()
        self.store = SearchStore(self.client, self.settings)
        self.alias = self.store.resumes
        self.client.indices.exists_alias.return_value = True
        self.client.indices.get_alias.return_value = {
            "physical": {"aliases": {self.alias: {}}}
        }
        self.client.count.return_value = {"count": 1, "_shards": {"failed": 0}}
        self.index = {}
        for name in ("_refresh", "_publish_aliases", "_new_index"):
            self.enterContext(patch.object(search, name))
        self.enterContext(patch.object(search, "_write", side_effect=self.write))
        self.enterContext(patch.object(search, "scan", side_effect=self.scan))

    def write(self, client, index, docs, remove=(), **kwargs):
        for key in remove:
            self.index.pop(key, None)
        self.index.update(deepcopy(docs))

    def scan(self, client, **kwargs):
        return [
            {"_id": str(key), "_source": deepcopy(row)}
            for key, row in self.index.items()
        ]

    def sync(self, *, limit=1, rebuild=False):
        return search._sync(self.engine, self.store, rebuild=rebuild, limit=limit)

    def test_nested_rows_redaction_and_evidence(self):
        with self.engine.connect() as conn:
            doc = documents(conn, headers(conn), self.settings)[1]
        self.assertEqual(doc["lexicon_version"], 9)
        self.assertEqual(doc["basic"]["current_city_code"], "110100")
        self.assertEqual(len(doc["work_experiences"]), 1)
        self.assertEqual(doc["project_experiences"][0]["work_experience_id"], 12)
        self.assertEqual(doc["skills"][0]["source_proficiency_code"], 3)
        self.assertEqual(doc["skills"][0]["proficiency_code"], 2)
        self.assertEqual(len(doc["evidence"]["1/resume_work_experience/12"]), 1)
        encoded = json.dumps(doc, ensure_ascii=False)
        for needle in (
            "private-contact",
            "13800000000",
            "user@example.org",
            "110101199001010011",
            "https://",
            "value_cipher",
            "contact_entries",
            "已删除",
            "历史片段",
        ):
            self.assertNotIn(needle, encoded)
        properties = RESUME_MAPPING["properties"]
        self.assertEqual(set(doc), set(properties))
        self.assertFalse(properties["works"]["enabled"])
        self.assertFalse(properties["evidence"]["enabled"])
        for field in SECTIONS.keys() - {"works", "basic"}:
            self.assertEqual(properties[field]["type"], "nested")
        self.assertEqual(doc.pop("source_hash"), fingerprint(doc))

    def test_refresh_edit_rebind_and_withdraw_without_rebuild(self):
        self.assertEqual(self.sync()["es_resumes"], 1)
        self.assertEqual(self.sync()["es_resumes"], 0)
        self.assertEqual(self.index[1]["talent_id"], 7)
        with self.engine.begin() as c:
            c.exec_driver_sql("UPDATE talent_resume SET is_deleted=1")
        self.assertEqual(self.sync()["es_resumes"], 1)
        self.assertIsNone(self.index[1]["talent_id"])
        with self.engine.begin() as c:
            c.exec_driver_sql("UPDATE resume_archive_state SET revision=2")
            c.exec_driver_sql("UPDATE resume_skill SET source_proficiency_code=4")
        self.assertEqual(self.sync()["es_resumes"], 1)
        self.assertEqual(self.index[1]["skills"][0]["source_proficiency_code"], 4)
        self.index[1]["basic"]["name"] = "stale"
        self.assertEqual(self.sync(limit=None)["es_resumes"], 1)
        self.assertNotIn("name", self.index[1]["basic"])
        with self.engine.begin() as c:
            c.exec_driver_sql("UPDATE resume SET status=6")
        self.assertEqual(self.sync()["es_resume_withdrawn"], 1)
        self.assertFalse(self.index)

    def test_competing_edits_defer_and_concurrent_revocation_withdraws(self):
        with self.engine.connect() as conn:
            rows = headers(conn)
        updated = {1: dict(rows[1], revision=2)}
        with patch.object(search, "headers", side_effect=[rows, rows, updated]):
            self.assertEqual(self.sync()["es_resume_deferred"], 1)
        self.assertFalse(self.index)
        self.sync()
        with patch.object(search, "headers", side_effect=[updated, updated, {}]):
            self.assertEqual(self.sync(limit=None)["es_resume_withdrawn"], 1)
        self.assertFalse(self.index)

    def test_invalid_or_unconfirmed_or_deleted_does_not_publish(self):
        for sql in (
            "UPDATE talent SET is_deleted=1",
            "UPDATE talent SET retention_until='2000-01-01'",
            "UPDATE resume_archive_state SET confirmed_at=NULL",
            "UPDATE resume SET is_deleted=1",
            "UPDATE resume SET status=5",
        ):
            with self.subTest(sql=sql), self.engine.connect() as c:
                c.exec_driver_sql(sql)
                self.assertEqual(headers(c), {})

    def test_rebuild_uses_next_daily_index_even_with_orphaned_indices(self):
        with patch("app.core.search.indices.datetime") as clock:
            clock.now.return_value = datetime(2026, 12, 16)
            self.client.indices.get_settings.return_value = {
                f"{self.alias}-20261216-009": {},
                f"{self.alias}-20261216-002": {},
                f"{self.alias}-20261216-bad": {},
                f"{self.alias}-20261216-test-100": {},
            }
            self.sync(rebuild=True)
        target = f"{self.alias}-20261216-010"
        self.assertEqual(search._new_index.call_args.args[1], target)
        search._publish_aliases.assert_called_once_with(
            self.client, {self.alias: target}
        )

    def test_partial_rebuild_does_not_switch_alias(self):
        self.client.indices.get_alias.side_effect = lambda *, index: {
            index: {"aliases": {}}
        }
        self.client.count.return_value["count"] = 0
        with self.assertRaisesRegex(RuntimeError, "Incomplete"):
            self.sync(rebuild=True)
        search._publish_aliases.assert_not_called()
        self.client.indices.delete.assert_called_once_with(
            index=search._new_index.call_args.args[1]
        )
        self.client.count.return_value["count"] = 1
        self.sync(rebuild=True)
        search._publish_aliases.assert_called_once()

    def test_late_arrivals_wait_for_increment_but_edits_invalidate_rebuild(self):
        with self.engine.connect() as conn:
            rows = headers(conn)
        latest = {**rows, 2: dict(rows[1], resume_id=2)}
        with patch.object(search, "headers", side_effect=[rows, rows, latest]):
            self.assertEqual(self.sync(rebuild=True)["es_resume_deferred"], 1)
        search._publish_aliases.assert_called_once()
        with (
            patch.object(search, "headers", side_effect=[rows, rows, {}]),
            self.assertRaisesRegex(RuntimeError, "roster changed"),
        ):
            self.sync(rebuild=True)
        search._publish_aliases.assert_called_once()

    def test_ambiguous_alias_update_never_deletes_a_live_index(self):
        self.client.indices.get_alias.side_effect = lambda *, index: {
            index: {"aliases": {self.alias: {}}}
        }
        search._publish_aliases.side_effect = RuntimeError("acknowledgment lost")
        with self.assertRaisesRegex(RuntimeError, "acknowledgment"):
            self.sync(rebuild=True)
        self.client.indices.delete.assert_not_called()
