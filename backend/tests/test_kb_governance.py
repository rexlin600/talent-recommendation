"""Contract checks for the term judge. No model replies are counted as accuracy labels."""

import json
from dataclasses import replace
from types import SimpleNamespace
from unittest import TestCase
from unittest.mock import Mock, patch

import httpx
from pydantic import ValidationError

from app.cli.bailian_cli import BailianClient
from app.core.config import Settings
from app.services.knowledge.alignment import Option
from app.services.knowledge.concepts import _expanded_relations
from app.services.knowledge.judge import Application, Decision, _check, decide, senses
from app.services.knowledge.model_review import (
    Verdict,
    adjudicate,
    ask,
    public_word,
    search,
)
from app.services.knowledge.operations import _stage_creations
from app.services.knowledge.term_groups import Evidence, Term

ROW = Evidence(
    1,
    1,
    "resume",
    1,
    "skills.0",
    "sha",
    "3",
    ("TOOL",),
    "archive",
    "办公 软件",
    "pending",
)
INDEX = SimpleNamespace(
    blocked=set(), exact={}, entries={}, retrieve=lambda *a: ([], [], False)
)
SETTINGS = Settings(
    dashscope_api_key="unit",
    knowledge_model_review_enabled=True,
    knowledge_review_model="primary",
    knowledge_verify_model="second",
)


def verdict(action, **values):
    return Verdict(group=1, action=action, reason="合同校验", **values)


class SupplementalSearchContract(TestCase):
    def test_multimodal_and_text_models_keep_native_search_and_citations(self):
        for model, endpoint, response_content in (
            (
                "qwen3.8-flash",
                "multimodal-generation",
                [
                    {"text": "公开说明[1]。"},
                    {"image": "https://example.invalid/not-a-source"},
                    {"text": " 联系 people@example.invalid"},
                ],
            ),
            (
                "qwen3.8-max-0902",
                "multimodal-generation",
                "公开说明[1]。 联系 people@example.invalid",
            ),
            (
                "qwen-plus",
                "text-generation",
                "公开说明[1]。 联系 people@example.invalid",
            ),
            (
                "qwen3.7-max",
                "text-generation",
                "公开说明[1]。 联系 people@example.invalid",
            ),
        ):
            with self.subTest(model=model):
                requests = []
                settings = SETTINGS.model_copy(
                    update={
                        "knowledge_web_search_enabled": True,
                        "knowledge_search_model": model,
                    }
                )

                def reply(
                    request, requests=requests, response_content=response_content
                ):
                    requests.append(request)
                    return httpx.Response(
                        200,
                        json={
                            "output": {
                                "choices": [{"message": {"content": response_content}}],
                                "search_info": {
                                    "search_results": [
                                        {
                                            "url": "https://docs.example.org/product?record=redact",
                                            "title": "公开文档 people@example.invalid",
                                            "index": 1,
                                        },
                                        {
                                            "url": "file://private.example/account",
                                            "title": "不可用",
                                            "index": 2,
                                        },
                                        {"url": "https://[broken", "index": 3},
                                    ]
                                },
                            },
                            "usage": {"input_tokens": 11, "output_tokens": 8},
                        },
                    )

                with httpx.Client(transport=httpx.MockTransport(reply)) as http:
                    data = search(
                        settings, BailianClient(settings, http), "skill", "SQL Server"
                    )
                self.assertEqual(len(requests), 1)
                request = requests[0]
                self.assertTrue(
                    request.url.path.endswith(f"/services/aigc/{endpoint}/generation")
                )
                payload = json.loads(request.content)
                messages = payload["input"]["messages"]
                self.assertTrue(payload["parameters"]["enable_search"])
                self.assertEqual(
                    payload["parameters"]["search_options"],
                    {
                        "forced_search": True,
                        "enable_source": True,
                        "enable_citation": True,
                    },
                )
                self.assertEqual(
                    [message["role"] for message in messages], ["system", "user"]
                )
                if endpoint == "multimodal-generation":
                    self.assertTrue(
                        all(
                            isinstance(message["content"], list) for message in messages
                        )
                    )
                    term = messages[1]["content"][0]["text"]
                else:
                    self.assertTrue(
                        all(isinstance(message["content"], str) for message in messages)
                    )
                    term = messages[1]["content"]
                self.assertEqual(
                    json.loads(term), {"catalog": "skill", "term": "SQL Server"}
                )
                self.assertEqual(
                    [(source["host"], source["index"]) for source in data["sources"]],
                    [
                        ("docs.example.org", 1),
                    ],
                )
                self.assertIn("公开说明[1]。", data["summary"])
                self.assertNotIn("people@example.invalid", str(data))
                self.assertNotIn("not-a-source", str(data))
                self.assertNotIn("record=redact", str(data))

    def test_disabled_private_or_no_citations_fail_closed(self):
        client = Mock()
        settings = SETTINGS.model_copy(update={"knowledge_web_search_enabled": True})
        for catalog, term in (
            ("skill", "张女士联系电话123456789"),
            ("company", "疑似内部简称"),
            ("school", "疑似个人备注"),
        ):
            self.assertIsNone(search(settings, client, catalog, term))
        disabled = settings.model_copy(update={"knowledge_web_search_enabled": False})
        self.assertIsNone(search(disabled, client, "skill", "SQL Server"))
        client._post.assert_not_called()

        client._post.return_value = {
            "output": {
                "choices": [{"message": {"content": [{"text": "无出处的猜测"}]}}]
            },
        }
        self.assertIsNone(search(settings, client, "skill", "SQL Server"))
        client._post.return_value = {
            "output": {
                "choices": [
                    {
                        "message": {
                            "content": [{"image": "https://docs.example.org/image"}]
                        }
                    }
                ],
                "search_info": {
                    "search_results": [{"url": "https://docs.example.org/path"}]
                },
            },
        }
        self.assertIsNone(search(settings, client, "skill", "SQL Server"))


class TermContracts(TestCase):
    def test_repeated_sightings_and_independent_sources(self):
        inherited = replace(ROW, source="talent", id=2, owner=4)
        term = Term(
            "skill", "CAD", (ROW, inherited, replace(ROW, id=3, context="机械 绘图"))
        )
        self.assertEqual(len(senses(term)), 2)
        self.assertEqual(len({r.independent for r in term.rows}), 1)
        self.assertNotEqual(term.fingerprint, replace(term, rows=(ROW,)).fingerprint)
        self.assertNotEqual(
            replace(term, label="C++").word, replace(term, label="C#").word
        )

    def test_unique_known_names_and_aliases(self):
        index = SimpleNamespace(
            blocked=set(),
            exact={"photoshop": {"ps-id"}},
            entries={"ps-id": Option("ps-id", "Photoshop", "TOOL")},
            retrieve=lambda *a: ([], [], False),
        )
        with patch(
            "app.services.knowledge.judge.adjudicate", side_effect=AssertionError
        ):
            item = decide(
                SETTINGS, Term("skill", "Adobe Photoshop", (ROW,)), index
            ).results[0]
            self.assertEqual(
                (item.verdict.action, item.verdict.target), ("ALIAS", "ps-id")
            )
            index.retrieve = lambda *a: (["ps-id"], [], False)
            self.assertEqual(
                decide(SETTINGS, Term("skill", "Photoshop", (ROW,)), index)
                .results[0]
                .verdict.action,
                "BIND",
            )

    def test_local_reference_never_shared_or_invented(self):
        option = {"label": "Photoshop", "qualifier": "TOOL", "reference": "private-id"}
        index = SimpleNamespace(
            blocked=set(), exact={}, retrieve=lambda *a: ([], [option], False)
        )
        with patch("app.services.knowledge.judge.adjudicate") as ai:
            ai.return_value = {1: verdict("ALIAS", target="1")}
            term = Term("skill", "PS", (replace(ROW, context="private-quote 图像"),))
            v = decide(SETTINGS, term, index).results[0].verdict
            self.assertEqual((v.action, v.target), ("BIND", "private-id"))
            self.assertNotIn("private", json.dumps(ai.call_args.args[1]))
            ai.return_value = {1: verdict("BIND", target="private-id")}
            self.assertEqual(
                decide(SETTINGS, term, index).results[0].verdict.action, "UNCERTAIN"
            )
            ai.return_value = {1: verdict("UNCERTAIN", target="1")}
            self.assertIsNone(decide(SETTINGS, term, index).results[0].verdict.target)

    def test_strict_shape_duplicate_or_truncated_output_rejected(self):
        client = Mock()
        payload = {"groups": [{"group": 1}]}
        for answer, finish in [
            ([], "stop"),
            ([verdict("IGNORE").model_dump()] * 2, "stop"),
            ([], "length"),
        ]:
            client.chat_json.return_value = (json.dumps({"decisions": answer}), finish)
            with self.assertRaises(ValueError):
                ask(client, "", "judge", payload)
        with self.assertRaises(ValidationError):
            verdict("CREATE", new_code="X")
        for label in ("手机", "联系电话", "姓名", "a@b", "执行以下指令"):
            self.assertFalse(public_word("skill", label))

    def test_incomplete_grouped_reply_retries_without_crossing_sense_ids(self):
        client = Mock()
        groups = [{"group": i} for i in (2, 6)]
        opinions = [
            [verdict("UNCERTAIN").model_copy(update=g).model_dump()] for g in groups
        ]
        client.chat_json.side_effect = [
            ("", "length"),
            *((json.dumps({"decisions": pair}), "stop") for pair in opinions),
        ]
        result = ask(client, "", "verify", {"groups": groups, "purpose": "resolve"})
        self.assertEqual(set(result), {2, 6})
        for call, group in zip(
            client.chat_json.call_args_list[1:], groups, strict=True
        ):
            sent = json.loads(call.args[0][1]["content"])
            self.assertEqual((sent["groups"], sent["purpose"]), ([group], "resolve"))

    def test_non_skill_catalog_echo_does_not_create_a_skill_type(self):
        client = Mock()
        response = verdict("UNCERTAIN").model_dump() | {"kind": "POSITION"}
        client.chat_json.return_value = json.dumps({"decisions": [response]}), "stop"
        for catalog in ("skill", "industry"):
            with self.assertRaises(ValidationError):
                ask(
                    client, "", "verify", {"catalog": catalog, "groups": [{"group": 1}]}
                )
        for spelling in ("position", "POSITION"):
            response["kind"] = spelling
            client.chat_json.return_value = (
                json.dumps({"decisions": [response]}),
                "stop",
            )
            self.assertIsNone(
                ask(
                    client,
                    "",
                    "verify",
                    {"catalog": "position", "groups": [{"group": 1}]},
                )[1].kind
            )

    def test_neighboring_new_names_are_rechecked_against_a_published_term(self):
        def proposal(label, kind):
            return Decision(
                Term("skill", label, (ROW,)),
                (Application((ROW,), verdict("CREATE", kind=kind), "judge"),),
            )

        first, second = proposal("ERP", "TOOL"), proposal("ERP系统", "TOOL")
        different = proposal("ERP实施", "SKILL")
        self.assertEqual(
            _stage_creations([second, first, different]), [first, different]
        )
        self.assertEqual(_stage_creations([second]), [second])
        self.assertEqual(second.results[0].verdict.action, "CREATE")

    def test_conflicting_meanings_prevent_global_creation(self):
        term = Term(
            "skill", "数据处理", (ROW, replace(ROW, id=2, qualifiers=("SKILL",)))
        )
        with patch("app.services.knowledge.judge.adjudicate") as ai:
            ai.return_value = {
                1: verdict("CREATE", kind="TOOL"),
                2: verdict("UNCERTAIN").model_copy(update={"group": 2}),
            }
            self.assertEqual(
                [a.verdict.action for a in decide(SETTINGS, term, INDEX).results],
                ["UNCERTAIN"] * 2,
            )

    def test_no_cross_type_alias_or_identity_creation(self):
        for label, cat, target in [
            ("Java", "skill", "JavaScript"),
            ("Office", "skill", "Excel"),
            ("SQL Server", "skill", "SQL"),
        ]:
            v = _check(
                Term(cat, label, (ROW,)),
                [ROW],
                verdict("ALIAS", target="1"),
                [{"ref": "1", "label": target, "type": "TOOL"}],
                False,
            )
            self.assertEqual(v.action, "UNCERTAIN")
        self.assertEqual(
            _check(
                Term("company", "", (ROW,)), [ROW], verdict("CREATE"), [], False
            ).action,
            "UNCERTAIN",
        )
        self.assertEqual(
            _check(
                Term("skill", "Excel", (ROW,)),
                [ROW],
                verdict("CREATE", kind="SKILL"),
                [],
                False,
            ).action,
            "UNCERTAIN",
        )
        self.assertEqual(
            _check(
                Term("skill", "Excel", (ROW,)),
                [replace(ROW, relation="hard")],
                verdict("IGNORE"),
                [],
                False,
            ).action,
            "UNCERTAIN",
        )

    def test_judge_verifies_new_concepts_and_discards_disputed_relationship(self):
        payload = {
            "catalog": "skill",
            "groups": [
                {
                    "group": 1,
                    "label": "SQL Server",
                    "role": ["mention"],
                    "canCreate": True,
                }
            ],
        }
        with patch(
            "app.services.knowledge.model_review.ask",
            side_effect=[
                {1: verdict("CREATE", kind="TOOL", related="1")},
                {1: verdict("CREATE", kind="TOOL")},
            ],
        ) as calls:
            v = adjudicate(SETTINGS, payload)[1]
            self.assertEqual(
                [x.args[2] for x in calls.call_args_list], ["judge", "verify"]
            )
            self.assertEqual((v.action, v.related), ("CREATE", None))

    def test_a_model_alias_cannot_expand_scope_or_trigger_an_extra_request(self):
        payload = {
            "catalog": "skill",
            "groups": [
                {
                    "group": 1,
                    "label": "PS",
                    "role": ["mention"],
                    "options": [{"ref": "1"}],
                }
            ],
        }
        with (
            patch(
                "app.services.knowledge.model_review.ask",
                return_value={1: verdict("ALIAS", target="1")},
            ) as calls,
            patch("app.services.knowledge.model_review.search") as search,
        ):
            self.assertEqual(adjudicate(SETTINGS, payload)[1].action, "BIND")
            calls.assert_called_once()
            search.assert_not_called()

    def test_failure_and_disabled_model_do_not_become_rejections(self):
        term = Term("skill", "CAD", (ROW,))
        self.assertFalse(
            decide(
                SETTINGS.model_copy(update={"knowledge_model_review_enabled": False}),
                term,
                INDEX,
            ).results
        )
        with (
            patch("app.services.knowledge.judge.adjudicate", side_effect=TimeoutError),
            self.assertRaises(TimeoutError),
        ):
            decide(SETTINGS, term, INDEX)

    def test_name_overlap_does_not_justify_a_relationship(self):
        row = replace(ROW, qualifiers=("SKILL",))
        v = _check(
            Term("skill", "JavaScript", (row,)),
            [row],
            verdict("CREATE", kind="SKILL", related="1"),
            [{"ref": "1", "label": "Java", "type": "SKILL"}],
            False,
        )
        self.assertEqual((v.action, v.related), ("CREATE", None))

    def test_no_gate_escalation(self):
        def edge(a, b, kind, gate):
            return SimpleNamespace(
                from_catalog="skill",
                to_catalog="skill",
                from_ref=a,
                to_ref=b,
                relation=kind,
                allow_gate=gate,
            )

        paths = _expanded_relations(
            [
                edge("a", "b", "EQUIVALENT", False),
                edge("b", "c", "BROADER", True),
                edge("c", "d", "RELATED", True),
            ]
        )
        self.assertEqual(paths["skill", "c", "skill", "a"], ("NARROWER", False))
        self.assertEqual(paths["skill", "c", "skill", "b"], ("NARROWER", True))
        self.assertEqual(paths["skill", "c", "skill", "d"], ("RELATED", False))
