"""Catalog-only mutations and frozen, single-catalog batch membership."""

import json
import os
from types import SimpleNamespace
from unittest import TestCase, skipUnless
from uuid import uuid4

from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import ValidationError
from sqlalchemy import create_engine, text

from app.apps.web.api.dependencies import get_knowledge_service
from app.apps.web.api.knowledge.management.routes import router
from app.core.config import Settings
from app.exception.handlers import register_exception_handlers
from app.models.knowledge import CATALOGS, ops_kb_mapping_review_event
from app.schemas.knowledge.management import CandidateBatchDecision, DirectoryQuery
from app.schemas.knowledge.skill_candidates import SkillDecision
from app.services.knowledge.candidate_batches import decide, preview
from app.services.knowledge.service import KnowledgeService
from app.services.knowledge.skill_review import decide_skill


class CandidateBatchTests(TestCase):
    def setUp(self):
        self.engine = create_engine("sqlite://")
        self.addCleanup(self.engine.dispose)
        self.c = self.enterContext(self.engine.begin())
        raw = self.c.connection.driver_connection
        raw.create_function(
            "JSON_CONTAINS",
            2,
            lambda document, candidate: int(
                document is not None and json.loads(candidate) in json.loads(document)
            ),
        )
        for spec in CATALOGS.values():
            kb = spec.table
            names = []
            for col in kb.columns:
                name = col.key
                kind = {
                    "id": "INTEGER PRIMARY KEY",
                    "state": "INTEGER DEFAULT 3",
                    "is_deleted": "INTEGER DEFAULT 0",
                    "catalog_revision": "INTEGER DEFAULT 0",
                    "updated_at": "TIMESTAMP DEFAULT CURRENT_TIMESTAMP",
                }.get(name, "TEXT")
                names.append(f'"{name}" {kind}')
            self.c.exec_driver_sql(f"CREATE TABLE {kb.name} ({', '.join(names)})")
        self.c.exec_driver_sql(
            "CREATE TABLE ops_kb_mapping_review_event (id INTEGER PRIMARY KEY, subject_type TEXT, "
            "request_key TEXT, request_hash TEXT, catalog TEXT, action TEXT, reason TEXT, "
            "result JSON, decision_source TEXT, target_reference TEXT, decision_scope TEXT, "
            "created_by TEXT, created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP)"
        )
        self.c.exec_driver_sql(
            "CREATE TABLE ops_kb_mapping_occurrence (id, path, status, reference)"
        )
        self.c.exec_driver_sql(
            "INSERT INTO ops_kb_mapping_occurrence VALUES "
            "(1, 'mention.SK0000000001', 'manual', NULL),"
            "(2, 'mention.SK0000000002', 'pending', NULL)"
        )

    def _skill(self, serial, *, state=3):
        code = f"SK{serial:010}"
        self.c.execute(
            CATALOGS["skill"]
            .table.insert()
            .values(
                concept_code=code,
                concept_name=f"candidate{serial}",
                skill_kind="METHOD",
                state=state,
            )
        )
        return code

    def test_approve_merge_reject_do_not_change_any_business_occurrence(self):
        first, second, third = [self._skill(i) for i in range(1, 4)]
        before = self.c.exec_driver_sql(
            "SELECT * FROM ops_kb_mapping_occurrence"
        ).all()
        result = decide_skill(self.c, first, SkillDecision(action="approve"), "test")
        self.assertEqual(
            (result.state, result.jobs_updated, result.talents_queued), (1, 0, 0)
        )
        result = decide_skill(
            self.c, second, SkillDecision(action="merge", targetCode=first), "test"
        )
        self.assertEqual((result.state, result.target_code), (2, first))
        decide_skill(self.c, third, SkillDecision(action="reject"), "test")
        self.assertEqual(
            self.c.exec_driver_sql("SELECT * FROM ops_kb_mapping_occurrence").all(),
            before,
        )
        events = self.c.execute(ops_kb_mapping_review_event.select()).mappings().all()
        self.assertEqual([r["action"] for r in events], ["approve", "merge", "reject"])

    def test_scope_does_not_include_new_arrivals_or_changed_rows_or_other_catalogs(
        self,
    ):
        original, changed = self._skill(1), self._skill(2)
        self.c.exec_driver_sql(
            "INSERT INTO kb_position (concept_code, concept_name) VALUES ('P1', 'candidate1')"
        )
        scope = preview(
            self.c, DirectoryQuery(catalog="skill", state="3"), "reject", "test"
        )
        self.assertEqual(scope.total, 2)
        # Leave total unchanged: one arrives and one becomes enabled; a third
        # change keeps the second row pending but alters its content revision.
        newcomer = self._skill(3)
        self.c.execute(
            text("UPDATE kb_skill SET catalog_revision = 1 WHERE concept_code = :code"),
            {"code": changed},
        )
        body = CandidateBatchDecision(
            catalog="skill", action="reject", token=scope.token
        )
        result = decide(self.c, body, "test")
        self.assertEqual((result.applied, result.skipped), (1, 1))
        self.assertEqual([r.code for r in result.conflicts], [changed])
        self.assertEqual(decide(self.c, body, "test"), result)
        self.assertEqual(
            dict(
                self.c.exec_driver_sql("SELECT concept_code, state FROM kb_skill").all()
            ),
            {original: 2, changed: 3, newcomer: 3},
        )
        self.assertEqual(
            self.c.exec_driver_sql("SELECT state FROM kb_position").scalar(), 3
        )

    def test_explicit_list_skips_stale_revision_and_only_updates_selected_row(self):
        a, b, c = [self._skill(i) for i in range(1, 4)]
        result = decide(
            self.c,
            CandidateBatchDecision(
                catalog="skill",
                action="reject",
                references=[a, b],
                revisions={a: 0, b: 1},
            ),
            "test",
        )
        self.assertEqual((result.applied, result.skipped), (1, 1))
        self.assertEqual(
            dict(
                self.c.exec_driver_sql("SELECT concept_code, state FROM kb_skill").all()
            ),
            {a: 2, b: 3, c: 3},
        )

    def test_enable_disable_only_changes_selected_current_catalog_rows(self):
        enabled, stale, parent = [self._skill(i, state=1) for i in range(1, 4)]
        pending = self._skill(4)
        child = self._skill(5, state=1)
        self.c.execute(
            text("UPDATE kb_skill SET parent_code=:parent WHERE concept_code=:child"),
            {"parent": parent, "child": child},
        )
        self.c.exec_driver_sql(
            "INSERT INTO kb_position (concept_code, concept_name, state) VALUES ('P1', 'position', 1)"
        )

        def act(action, refs, revisions):
            return decide(
                self.c,
                CandidateBatchDecision(
                    catalog="skill", action=action, references=refs, revisions=revisions
                ),
                "test",
            )

        receipt = act(
            "disable",
            [enabled, stale, parent, pending],
            {enabled: 0, stale: 1, parent: 0, pending: 0},
        )
        self.assertEqual((receipt.applied, receipt.skipped), (1, 3))
        self.assertTrue(
            any(
                c.code == parent and "关系指向本词" in c.reason
                for c in receipt.conflicts
            )
        )
        states = dict(
            self.c.exec_driver_sql("SELECT concept_code, state FROM kb_skill").all()
        )
        self.assertEqual(
            states, {enabled: 2, stale: 1, parent: 1, pending: 3, child: 1}
        )
        self.assertEqual(
            self.c.exec_driver_sql("SELECT state FROM kb_position").scalar(), 1
        )

        revision = self.c.execute(
            text("SELECT catalog_revision FROM kb_skill WHERE concept_code=:ref"),
            {"ref": enabled},
        ).scalar_one()
        self.assertGreater(revision, 0)
        self.assertEqual(act("enable", [enabled], {enabled: 0}).skipped, 1)
        self.c.execute(
            text("UPDATE kb_skill SET aliases=:aliases WHERE concept_code=:ref"),
            {"aliases": json.dumps(["candidate1"]), "ref": stale},
        )
        result = act("enable", [enabled], {enabled: revision})
        self.assertEqual(result.skipped, 1)
        self.assertIn("名称或别名", result.conflicts[0].reason)
        self.c.execute(
            text("UPDATE kb_skill SET aliases=NULL WHERE concept_code=:ref"),
            {"ref": stale},
        )
        self.assertEqual(act("enable", [enabled], {enabled: revision}).applied, 1)
        self.assertEqual(
            self.c.exec_driver_sql(
                "SELECT action FROM ops_kb_mapping_review_event ORDER BY id"
            )
            .scalars()
            .all(),
            ["disable", "enable"],
        )
        self.assertEqual(
            self.c.exec_driver_sql(
                "SELECT status FROM ops_kb_mapping_occurrence ORDER BY id"
            )
            .scalars()
            .all(),
            ["manual", "pending"],
        )

    def test_lifecycle_requires_explicit_versions(self):
        for action in ("enable", "disable"):
            with self.assertRaises(ValidationError):
                CandidateBatchDecision(
                    catalog="skill", action=action, references=["SK0000000001"]
                )


@skipUnless(os.getenv("KB_BULK_TEST_URL"), "requires isolated KB_BULK_TEST_URL")
class CandidateBulkHttpTests(TestCase):
    """Actual Management routes against an isolated MySQL baseline."""

    def setUp(self):
        from sqlalchemy.engine import make_url

        url = make_url(os.environ["KB_BULK_TEST_URL"])
        if url.host != "127.0.0.1" or url.database != "kb_scope_test":
            self.fail(
                "this fixture must be the local disposable kb_scope_test database"
            )
        self.engine = create_engine(url)
        self.addCleanup(self.engine.dispose)
        self.kb = CATALOGS["skill"].table
        self.prefix = uuid4().hex[:7].upper()
        self.actor = "bulk_fixture_" + self.prefix
        self.addCleanup(self.clean_records)
        self.settings = Settings()
        app = FastAPI()
        register_exception_handlers(app)
        app.include_router(router, prefix="/v1")
        self.actor_context = SimpleNamespace(actor=self.actor)
        app.dependency_overrides[get_knowledge_service] = lambda: KnowledgeService(
            self.engine, self.settings, self.actor_context
        )
        self.client = self.enterContext(TestClient(app))

    def clean_records(self):
        with self.engine.begin() as c:
            c.execute(
                self.kb.delete().where(
                    self.kb.c.concept_code.like("SK" + self.prefix + "%")
                )
            )
            c.execute(
                ops_kb_mapping_review_event.delete().where(
                    ops_kb_mapping_review_event.c.created_by == self.actor
                )
            )

    def add(self, i, state=3, origin=2, kind="METHOD", **fields):
        code = f"SK{self.prefix}{i:03d}"
        with self.engine.begin() as c:
            c.execute(
                self.kb.insert().values(
                    concept_code=code,
                    concept_name=f"{self.prefix}-{i}",
                    state=state,
                    origin=origin,
                    skill_kind=kind,
                    **fields,
                )
            )
        return code

    def states(self):
        with self.engine.connect() as c:
            return dict(
                c.execute(
                    self.kb.select()
                    .with_only_columns(self.kb.c.concept_code, self.kb.c.state)
                    .where(self.kb.c.concept_code.like("SK" + self.prefix + "%"))
                ).all()
            )

    def req(self, method, route, status=200, **data):
        result = self.client.request(
            method, "/v1/knowledge/management/" + route, **data
        )
        self.assertEqual(result.status_code, status, result.text)
        if status == 200:
            return result.json()["data"]
        return None

    def scope(self, action, state, **filters):
        return self.req(
            "POST",
            "candidates/batch-preview",
            json={
                "catalog": "skill",
                "action": action,
                "state": state,
                "filters": {"q": self.prefix, **filters},
            },
        )

    def apply(self, scope, action, **kwargs):
        return self.req(
            "POST",
            "candidates/batch-decisions",
            json={
                "catalog": "skill",
                "action": action,
                "token": scope["token"],
            },
            **kwargs,
        )

    def test_status_scope_matches_directory_and_freezes_token_membership(self):
        a, changed = self.add(1), self.add(2)
        wrong_origin = self.add(3, origin=3)
        wrong_kind = self.add(4, kind="TOOL")
        inactive = self.add(5, state=2)
        filters = {"q": self.prefix, "origin": 2, "skillKind": "METHOD"}
        directory_result = self.req(
            "GET",
            "directory",
            params={
                "catalog": "skill",
                "state": 3,
                "pageSize": 1,
                **filters,
            },
        )
        scope = self.scope("approve", 3, **filters)
        self.assertEqual(scope["total"], directory_result["total"])
        self.assertEqual(scope["total"], 2)
        self.assertEqual(len(directory_result["list"]), 1)
        self.assertEqual(set(scope), {"total", "token"})
        newcomer = self.add(6)
        with self.engine.begin() as c:
            c.execute(
                self.kb.update()
                .where(self.kb.c.concept_code == changed)
                .values(catalog_revision=7)
            )
        self.apply(scope, "reject", status=409)
        self.actor_context.actor = self.actor + "_other"
        self.apply(scope, "approve", status=409)
        self.actor_context.actor = self.actor
        result = self.apply(scope, "approve")
        self.assertEqual((result["applied"], result["skipped"]), (1, 1))
        self.assertEqual(self.apply(scope, "approve"), result)
        self.assertEqual(
            self.states(),
            {
                a: 1,
                changed: 3,
                wrong_origin: 3,
                wrong_kind: 3,
                inactive: 2,
                newcomer: 3,
            },
        )

    def test_lifecycle_keeps_relationship_and_alias_integrity(self):
        disabled, alias_dupe = self.add(1, state=2), self.add(2, state=2)
        enabled = self.add(3, state=1, aliases=[f"{self.prefix}-2"])
        parent = self.add(4, state=1)
        child = self.add(5, state=1, parent_code=parent)
        result = self.apply(self.scope("enable", 2), "enable")
        self.assertEqual((result["applied"], result["skipped"]), (1, 1))
        self.assertEqual(result["conflicts"][0]["code"], alias_dupe)
        scope = self.scope("disable", 1, reference=parent)
        self.assertEqual(scope["total"], 1)
        result = self.apply(scope, "disable")
        self.assertEqual((result["applied"], result["skipped"]), (0, 1))
        self.assertEqual(result["conflicts"][0]["code"], parent)
        result = self.apply(self.scope("disable", 1, reference=enabled), "disable")
        self.assertEqual((result["applied"], result["skipped"]), (1, 0))
        self.assertEqual(
            self.states(), {disabled: 1, alias_dupe: 2, enabled: 2, parent: 1, child: 1}
        )

    def test_one_batch_cannot_enable_duplicate_aliases_or_disable_json_target(self):
        first = self.add(1, aliases=[f"{self.prefix}-共同别名"])
        second = self.add(2, aliases=[f"{self.prefix}-共同别名"])
        target = self.add(3, state=1)
        related = self.add(4, state=1, related_json=[[target]])
        approved = self.apply(self.scope("approve", 3), "approve")
        self.assertEqual((approved["applied"], approved["skipped"]), (1, 1))
        self.assertEqual(approved["conflicts"][0]["code"], second)
        disabled = self.apply(self.scope("disable", 1, reference=target), "disable")
        self.assertEqual((disabled["applied"], disabled["skipped"]), (0, 1))
        self.assertEqual(self.states(), {first: 1, second: 3, target: 1, related: 1})

    def test_filtered_reject_and_invalid_actions(self):
        one, other = self.add(1), self.add(2, origin=3)
        for action, state in (("approve", 1), ("enable", 3), ("merge", 3)):
            self.req(
                "POST",
                "candidates/batch-preview",
                status=422,
                json={
                    "catalog": "skill",
                    "action": action,
                    "state": state,
                },
            )
        scope = self.scope("reject", 3, origin=2)
        self.assertEqual(scope["total"], 1)
        self.assertEqual(self.apply(scope, "reject")["applied"], 1)
        self.assertEqual(self.states(), {one: 2, other: 3})
