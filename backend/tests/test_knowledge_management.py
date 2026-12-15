"""Management and model-boundary tests use only an isolated workflow schema."""

import json
import os
import unittest
from types import SimpleNamespace
from unittest.mock import patch
from uuid import uuid4

from sqlalchemy import create_engine, text

from app.dao.knowledge.directory import detail, directory, sources
from app.exception.errors import BusinessError
from app.schemas.knowledge.directory import (
    ChangedTerm,
    CreatedTerm,
    DirectoryDetail,
    DirectoryResult,
    DirectorySources,
    GovernanceOverview,
    PairReceipt,
    PendingPairs,
)
from app.schemas.knowledge.management import (
    ChangeTerm,
    CreateEntry,
    DirectoryQuery,
    PairQuery,
    ResolvePair,
    SourcesQuery,
)
from app.services.knowledge import catalog_review as pairs
from app.services.knowledge.management import change, create
from app.services.knowledge.mapping_catalog import catalog_transaction
from app.services.knowledge.monitor import current_sources, overview
from app.services.knowledge.relations import lookup


class PairModelTests(unittest.TestCase):
    def test_independent_check_and_gate(self):
        pair = {
            "catalog": "skill",
            "left": {"label": "Java", "parent": None},
            "right": {"label": "Java 语言", "parent": None},
        }
        s = SimpleNamespace(
            dashscope_timeout_seconds=5,
            knowledge_review_model="one",
            knowledge_verify_model="two",
        )

        def answer(action):
            return json.dumps({"action": action, "reason": "测试判断"}), "stop"

        for a, b, expected in (
            ("merge", "merge", "uncertain"),
            ("related", "keep", "uncertain"),
            ("related", "related", "related"),
            ("keep", "keep", "keep"),
        ):
            with patch.object(pairs, "BailianClient") as client:
                calls = client.return_value.chat_json
                calls.side_effect = [answer(a), answer(b)]
                self.assertEqual(pairs.adjudicate(s, pair)[0], expected)
                self.assertEqual(
                    [call.kwargs["model"] for call in calls.call_args_list],
                    ["one", "two"],
                )
        with patch.object(pairs, "BailianClient") as client:
            client.return_value.chat_json.side_effect = [answer("related"), answer("related")]
            self.assertEqual(pairs.adjudicate(s, pair | {"catalog": "function"})[0], "related")
        pair["left"]["label"] = "联系人电话"
        with patch.object(pairs, "BailianClient") as client:
            self.assertEqual(pairs.adjudicate(s, pair)[0], "uncertain")
            client.assert_not_called()


@unittest.skipUnless(os.environ.get("RESUME_WORKFLOW_TEST_URL"), "Needs isolated MySQL")
class ManagementTests(unittest.TestCase):
    def setUp(self):
        self.engine = create_engine(os.environ["RESUME_WORKFLOW_TEST_URL"])
        self.addCleanup(self.engine.dispose)
        self.actor = "test-directory"
        self.prefix = uuid4().hex

    def assert_response(self, model, data):
        # The documented response must preserve field names, nulls and optional keys.
        payload = model.model_validate(data).model_dump(
            mode="json", by_alias=True, exclude_unset=True
        )
        self.assertEqual(payload, data)

    def test_directory_operating_statistics(self):
        settings = SimpleNamespace(
            knowledge_governance_mode="off", knowledge_model_review_enabled=False
        )
        with self.engine.connect() as c:
            self.assert_response(GovernanceOverview, overview(c, settings))
            self.assert_response(
                DirectorySources, sources(c, SourcesQuery(), current_sources(c))
            )

    def new(self, letter):
        body = CreateEntry(
            catalog="skill",
            request_key=uuid4(),
            term={"label": self.prefix + letter, "qualifier": "SKILL"},
            reason="管理单测",
        )
        with self.engine.connect() as c:
            result = create(c, body, self.actor)
            self.assert_response(CreatedTerm, result)
            self.assertEqual(create(c, body, self.actor), result)
            return result["reference"]

    def modify(self, ref, action="edit", **values):
        with self.engine.connect() as c:
            item = detail(c, "skill", ref, current_sources(c, "skill"))
            self.assert_response(DirectoryDetail, item)
        request = ChangeTerm(
            catalog="skill",
            reference=ref,
            revision=item["revision"],
            version=item["version"],
            action=action,
            reason="管理单测",
            request_key=uuid4(),
            **values,
        )
        with self.engine.connect() as c:
            result = change(c, request, self.actor)
            self.assert_response(ChangedTerm, result)
            self.assertEqual(change(c, request, self.actor), result)
            return request, result

    def test_alias_relationship_scope_stale_cycle_and_disable(self):
        a, b = self.new("甲"), self.new("乙")
        alias = self.prefix + "简写"
        request, result = self.modify(
            a, aliases=[alias], relations={"parent_code": [b]}
        )
        with self.engine.connect() as c:
            self.assertRaises(
                BusinessError,
                change,
                c,
                request.model_copy(update={"request_key": uuid4()}),
                self.actor,
            )
            self.assertFalse(lookup(c, request.version, [("skill", a)]))
            page = directory(
                c, DirectoryQuery(catalog="skill", q=alias), current_sources(c, "skill")
            )
            self.assert_response(DirectoryResult, page)
            self.assertEqual(
                page["list"][0]["relations"]["parent_code"]["labels"],
                [self.prefix + "乙"],
            )
            self.assertIn(
                ("skill", b, "BROADER", False),
                lookup(c, result["version"], [("skill", a)])["skill", a],
            )
        self.assertRaises(BusinessError, self.modify, b, "disable")
        _, edited = self.modify(a, relations={"related_json": [b]})
        with self.engine.connect() as c:
            links = detail(c, "skill", a, current_sources(c, "skill"))["relations"]
            self.assertEqual(links["related_json"]["refs"], [b])
            self.assertTrue(all(not gate for _, _, _, gate in lookup(
                c, edited["version"], [("skill", a)]
            )["skill", a]))
        self.modify(a, relations={"related_json": []})
        self.assertRaises(BusinessError, self.modify, b, relations={"parent_code": [a]})
        self.modify(a, relations={"parent_code": []})
        self.modify(b, "disable")
        self.modify(b, "enable")

    def test_same_catalog_identity_issue_is_durable_and_resolved_once(self):
        a, b = self.new("甲"), self.new("乙")
        with self.engine.begin() as c:
            c.execute(
                text(
                    "UPDATE kb_skill SET aliases=JSON_ARRAY(:label) WHERE concept_code=:a"
                ),
                {"label": self.prefix + "乙", "a": a},
            )
        with self.engine.connect() as c:
            pair = next(
                x for x in pairs.candidates(c, "skill") if x["left"]["reference"] == a
            )
        with self.engine.connect() as c, catalog_transaction(c, "skill"):
            pairs._save(c, pair, "uncertain", "测试同库问题")
        with self.engine.connect() as c:
            self.assertNotIn(pair, list(pairs.candidates(c, "skill")))
            pending = pairs.pending(c, PairQuery(catalog="skill"))
            self.assert_response(PendingPairs, pending)
            question = next(i for i in pending["list"] if i["left"]["reference"] == a)
        body = ResolvePair(
            request_key=uuid4(), id=question["id"], action="keep", reason="确认独立保留"
        )
        result = pairs.decide_pair(self.engine, body, self.actor)
        self.assert_response(PairReceipt, result)
        self.assertEqual(pairs.decide_pair(self.engine, body, self.actor), result)
        self.assertRaises(
            BusinessError,
            pairs.decide_pair,
            self.engine,
            body.model_copy(update={"request_key": uuid4()}),
            self.actor,
        )
        with self.engine.connect() as c:
            item = detail(c, "skill", a, current_sources(c, "skill"))
            self.assertNotIn("standard_code", item["relations"])
            self.assertNotIn(("skill", b, "EXACT", True), lookup(
                c, item["version"], [("skill", a)]
            ).get(("skill", a), []))
            self.assertNotIn(
                question, pairs.pending(c, PairQuery(catalog="skill"))["list"]
            )
