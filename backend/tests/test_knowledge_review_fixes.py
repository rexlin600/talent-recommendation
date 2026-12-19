"""Regression cases for the v3 abstentions and slow knowledge requests."""

from collections import Counter
from dataclasses import replace
from types import SimpleNamespace
from unittest import TestCase
from unittest.mock import Mock, patch

import httpx

from app.cli.bailian_cli import BailianClient
from app.prompts.knowledge import review_prompt
from app.services.knowledge.alignment import Option
from app.services.knowledge.judge import _certificate_reference, decide, prepare
from app.services.knowledge.model_review import ask, batches, review_timeout
from app.services.knowledge.operations import _review_batch
from app.services.knowledge.term_groups import Term, _recheck
from tests.test_knowledge_review_prompts import (
    ROW,
    SETTINGS,
    answer,
    call_payload,
    reply,
)


def activity_index():
    def retrieve(cat, word, *_):
        generic = {"label": "管理", "qualifier": None, "reference": "wide"}
        return [], [generic] if word.endswith("管理") else [], False

    return SimpleNamespace(blocked=set(), exact={}, retrieve=retrieve)


class ReviewGuardTests(TestCase):
    def test_retired_catalog_cannot_submit_or_create_terms(self):
        with patch.object(BailianClient, "chat_json") as model:
            group = prepare(
                SETTINGS, Term("function", "考勤管理", (ROW,)), activity_index()
            )
            self.assertFalse(group.groups)
            model.assert_not_called()

    def test_never_share_name_decisions_across_restricted_or_indirect_senses(self):
        for other in (
            replace(ROW, id=2, relation="hard"),
            replace(ROW, id=2, context="不负责考勤管理"),
        ):
            plan = prepare(
                SETTINGS, Term("position", "考勤管理", (ROW, other)), activity_index()
            )
            self.assertTrue(plan.groups)
            self.assertTrue(
                all(
                    not g.get("definitionOnly") and not g["canCreate"]
                    for g in plan.groups
                )
            )
        index = activity_index()
        index.retrieve = lambda *_: (
            [],
            [{"label": "考勤记录管理", "reference": "specific", "qualifier": None}],
            False,
        )
        plan = prepare(
            SETTINGS,
            Term("position", "考勤管理", (ROW, replace(ROW, id=2, signals=("人事",)))),
            index,
        )
        self.assertEqual(len(plan.groups), 2)
        self.assertTrue(all(g["options"] for g in plan.groups))

    def test_certificate_requires_concordant_identity_and_rank(self):
        index = SimpleNamespace(
            entries={
                "four": Option("four", "大学英语四级", "甲机构"),
                "six": Option("six", "大学英语六级", "甲机构"),
                "rank": Option("rank", "初级会计师证书", "乙机构"),
            },
            exact={
                "全国大学英语四级考试": {"four"},
                "cet4": {"four"},
                "cet6": {"six"},
                "初级会计职称": {"rank"},
            },
            retrieve=lambda *_: ([], [], False),
            blocked=set(),
        )

        def verdict(name, relation="archive"):
            term = Term("certificate", name, (replace(ROW, relation=relation),))
            return decide(SETTINGS, term, index).results[0].verdict

        with patch.object(BailianClient, "chat_json") as model:
            self.assertEqual(verdict("全国大学英语四级考试（CET4）").target, "four")
            self.assertEqual(verdict("会计初级职称").target, "rank")
            self.assertIsNone(
                _certificate_reference(index, "会计初级职称", ("甲机构",))
            )
            for name in (
                "全国大学英语四级考试(CET6)",
                "全国大学英语四级考试(未登记)",
                "会计中级职称",
                "会计初级职称培训",
            ):
                self.assertEqual(verdict(name).action, "UNCERTAIN")
            self.assertEqual(verdict("会计初级职称", "hard").action, "UNCERTAIN")
            index.exact["cet4"].add("six")
            self.assertEqual(verdict("全国大学英语四级考试(CET4)").action, "UNCERTAIN")
            index.entries["rank"] = Option("rank", "初级会计师证书", None)
            self.assertEqual(verdict("会计初级职称").action, "UNCERTAIN")
        model.assert_not_called()

    def test_retired_reason_is_scoped_by_catalog_method_and_version(self):
        old = "实体或发证机构尚未唯一确定"
        self.assertTrue(_recheck("manual", "judge", "3", "certificate", old))
        for status, method, version, cat in (
            ("manual", "manual", 3, "certificate"),
            ("manual", "rule", 3, "certificate"),
            ("manual", "judge", 3, "company"),
            ("manual", "judge", 4, "certificate"),
            ("deferred", "judge", 3, "certificate"),
            ("mapped", "judge", 3, "certificate"),
        ):
            self.assertFalse(_recheck(status, method, version, cat, old))
        self.assertFalse(
            _recheck("manual", "judge", 3, "certificate", old + "，需核对")
        )
        self.assertNotIn("MySQL", review_prompt("judge", "industry"))
        self.assertNotIn("考勤管理", review_prompt("judge", "industry"))
        self.assertIn('"need":"SOURCE"', review_prompt("judge", "skill"))
        self.assertNotIn('"need":"SOURCE"', review_prompt("verify", "skill"))


class ReviewTransportTests(TestCase):
    def test_timeout_is_applied_on_the_wire_for_knowledge_only(self):
        requests = []

        def send(req):
            requests.append(req.extensions["timeout"])
            return httpx.Response(
                200,
                json={
                    "choices": [{"message": {"content": "{}"}, "finish_reason": "stop"}]
                },
            )

        s = SETTINGS.model_copy(
            update={
                "dashscope_timeout_seconds": 30,
                "knowledge_review_timeout_seconds": None,
            }
        )
        with httpx.Client(transport=httpx.MockTransport(send)) as http:
            for timeout in (
                None,
                review_timeout(s),
                review_timeout(
                    s.model_copy(update={"knowledge_review_timeout_seconds": 75})
                ),
            ):
                BailianClient(s, http, timeout=timeout).chat_json(
                    [], model="mock", max_tokens=10
                )
        self.assertEqual(
            [(r["connect"], r["read"]) for r in requests],
            [(30, 30), (10, 60), (10, 75)],
        )
        self.assertEqual(
            review_timeout(s.model_copy(update={"dashscope_timeout_seconds": 90})).read,
            90,
        )

    def test_heavy_batches_preserve_order_and_small_simple_terms_stay_together(self):
        groups = [
            {
                "group": i,
                "label": str(i // 2 if i < 36 else i),
                "options": [{}] if i < 10 else [{}, {}],
            }
            for i in range(44)
        ]
        parts = list(batches(groups))
        self.assertEqual([len(part) for part in parts], [24, 20])
        self.assertEqual([g for part in parts for g in part], groups)
        self.assertEqual(len(list(batches([{"label": str(i)} for i in range(50)]))), 1)

    def test_only_the_failed_half_gets_timeout_receipts_after_one_split(self):
        terms = [
            Term("position", name, (replace(ROW, id=i),))
            for i, name in enumerate(
                ("流程核对", "项目交付", "需求收集", "报表编制"), 1
            )
        ]
        index = activity_index()
        index.retrieve = lambda _, word, *a: (
            [],
            [{"reference": "ref-" + word, "label": word + "工作", "qualifier": None}],
            False,
        )
        metrics = Counter()
        with patch.object(
            BailianClient,
            "chat_json",
            side_effect=[
                httpx.ReadTimeout("large batch"),
                reply(answer(1, "BIND", "1"), answer(2, "BIND", "2")),
                httpx.ReadTimeout("second half"),
            ],
        ) as model:
            out = list(
                _review_batch(
                    SETTINGS, terms, {"position": index}, None, metrics=metrics
                )
            )
        self.assertEqual(
            [
                [g["group"] for g in call_payload(call)["groups"]]
                for call in model.call_args_list
            ],
            [[1, 2, 3, 4], [1, 2], [3, 4]],
        )
        self.assertEqual(
            metrics, {"judge_calls": 3, "judge_read_timeouts": 2, "judge_splits": 1}
        )
        self.assertEqual(
            [d.results[0].verdict.action for _, d, _ in out if d], ["BIND", "BIND"]
        )
        self.assertEqual(
            [err for _, _, err in out],
            [None, None, ("request_timeout", None), ("request_timeout", None)],
        )

    def test_do_not_split_singletons_or_connection_errors(self):
        for size, exc in (
            (1, httpx.ReadTimeout("wait")),
            (5, httpx.ConnectTimeout("connect")),
        ):
            client = Mock()
            client.chat_json.side_effect = exc
            failures = {}
            results = ask(
                client,
                "mock",
                "judge",
                {"catalog": "skill", "groups": [{"group": i} for i in range(size)]},
                failures=failures,
            )
            self.assertEqual(results, {})
            self.assertEqual(set(failures), set(range(size)))
            client.chat_json.assert_called_once()

    def test_a_free_text_need_gets_one_repair_and_cannot_supply_a_target(self):
        client = Mock()
        client.chat_json.side_effect = [
            reply(
                answer(
                    1,
                    "UNCERTAIN",
                    need="需核实具体范围",
                    unknown_private_key="private-value",
                )
            ),
            reply(answer(1, "UNCERTAIN", need="SOURCE")),
        ]
        payload = {"catalog": "skill", "groups": [{"group": 1, "options": []}]}
        with self.assertLogs(
            "app.services.knowledge.model_review", level="WARNING"
        ) as logs:
            result = ask(client, "mock", "judge", payload)
        self.assertIn("need", logs.output[0])
        self.assertNotIn("private", logs.output[0])
        self.assertNotIn("需核实具体范围", logs.output[0])
        self.assertEqual(result[1].need, "SOURCE")
        self.assertIn("AMBIGUOUS", call_payload(client.chat_json.call_args)["repair"])
        self.assertEqual(client.chat_json.call_count, 2)

    def test_optional_relation_is_never_chosen_from_several_or_another_group(self):
        client = Mock()
        payload = {
            "catalog": "skill",
            "groups": [{"group": i, "options": [{"ref": str(i)}]} for i in range(1, 5)],
        }
        client.chat_json.return_value = reply(
            *(
                answer(i, "CREATE", kind="SKILL", related=related)
                for i, related in enumerate(([], ["2"], ["2"], ["3", "4"]), 1)
            )
        )
        errors = {}
        result = ask(client, "mock", "judge", payload, failures=errors)
        self.assertEqual({i: v.related for i, v in result.items()}, {1: None, 2: "2"})
        self.assertEqual(set(errors), {3, 4})
        self.assertEqual(client.chat_json.call_count, 2)
