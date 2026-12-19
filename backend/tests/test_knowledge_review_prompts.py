"""Replay synthetic meanings at the actual prompt and response boundary."""

import json
import re
from dataclasses import replace
from types import SimpleNamespace
from unittest import TestCase
from unittest.mock import Mock, patch

from sqlalchemy import create_engine

from app.cli.bailian_cli import BailianClient
from app.core.config import Settings
from app.prompts.knowledge import read_prompt, review_prompt
from app.services.knowledge.alignment import Option
from app.services.knowledge.catalog_review import _opinions
from app.services.knowledge.decision_groups import suggestion
from app.services.knowledge.judge import Application, decide, uncertain
from app.services.knowledge.model_review import PublicName, adjudicate, ask
from app.services.knowledge.operations import _select_batch
from app.services.knowledge.term_groups import Evidence, Term
from app.services.knowledge.vocabulary import CatalogIndex

ROW = Evidence(
    1,
    1,
    "resume",
    1,
    "work.0.positionConceptCode",
    "private-hash",
    "1",
    (),
    "archive",
    "",
    "pending",
)
SETTINGS = Settings(
    dashscope_api_key="unit",
    knowledge_model_review_enabled=True,
    knowledge_web_search_enabled=False,
    knowledge_review_model="initial",
    knowledge_verify_model="independent",
)


def answer(group, action, target=None, **kwargs):
    return dict(
        group=group, action=action, target=target, reason="按本组含义核对", **kwargs
    )


def reply(*items):
    return json.dumps({"decisions": items}, ensure_ascii=False), "stop"


def call_payload(call):
    return json.loads(call.args[0][1]["content"])


class KnowledgeReviewTests(TestCase):
    def index(self, *entries, descriptions=None):
        engine = create_engine("sqlite://")
        self.addCleanup(engine.dispose)
        with engine.begin() as c:
            c.exec_driver_sql(
                "CREATE TABLE kb_position (id, concept_code, concept_name, aliases JSON, parent_code, state, is_deleted, description)"
            )
            for i, (name, aliases) in enumerate(entries, 1):
                c.exec_driver_sql(
                    "INSERT INTO kb_position VALUES (?,?,?,?,NULL,1,0,?)",
                    (
                        i,
                        f"private-{i}",
                        name,
                        json.dumps(aliases),
                        (descriptions or {}).get(name),
                    ),
                )
            return CatalogIndex(c, "position")

    def test_legacy_fillers_do_not_call_models_or_remove_a_hard_condition(self):
        index = self.index(("吧台服务员", []))
        term = Term("position", "嗯，那个", (ROW, replace(ROW, id=2, relation="hard")))
        with patch.object(BailianClient, "chat_json") as model:
            decisions = decide(SETTINGS, term, index)
        self.assertEqual(
            [r.verdict.action for r in decisions.results], ["IGNORE", "UNCERTAIN"]
        )
        self.assertIn("语气词", decisions.results[0].verdict.reason)
        model.assert_not_called()

    def test_shared_alias_does_not_hide_contextual_matches(self):
        index = self.index(
            *((f"前台{i}", ["前台"] if i < 5 else []) for i in range(12)),
            ("酒店前台", []),
            descriptions={"酒店前台": "办理入住与退房，private-text"},
        )
        row = replace(ROW, signals=("入住", "退房"))
        with patch.object(
            BailianClient, "chat_json", return_value=reply(answer(1, "UNCERTAIN"))
        ) as model:
            decide(SETTINGS, Term("position", "前台", (row,)), index)
        options = call_payload(model.call_args)["groups"][0]["options"]
        self.assertIn("酒店前台", [o["label"] for o in options])
        self.assertEqual(sum(o["match"] == "alias" for o in options), 5)
        self.assertNotIn("private", repr(model.call_args_list))

    def test_runtime_examples_parse_and_scopes_are_separate(self):
        client = Mock()
        for stage, instruction in (
            ("judge", "批量初审"),
            ("verify", "独立复核"),
        ):
            prompt = review_prompt(stage, "position")
            self.assertIn(instruction, prompt)
            self.assertEqual(
                [s for s in ("批量初审", "独立复核") if f"\n## {s}\n" in prompt],
                [instruction],
            )
            self.assertNotIn("{{", prompt)
            self.assertIn("HRBP", prompt)
            (example,) = re.findall(
                r"^```json\n(.*?)^```$", prompt, re.MULTILINE | re.DOTALL
            )
            client.chat_json.return_value = example, "stop"
            result = ask(
                client,
                "mock",
                stage,
                {
                    "catalog": "position",
                    "groups": [
                        {"group": 2, "options": [{"ref": "3"}]},
                        {"group": 7, "options": []},
                    ],
                },
            )
            self.assertEqual([v.action for v in result.values()], ["BIND", "UNCERTAIN"])
            self.assertEqual(client.chat_json.call_args.args[0][0]["content"], prompt)
        self.assertIn("MySQL", review_prompt("judge", "skill"))
        self.assertNotIn("HRBP", review_prompt("judge", "company"))
        self.assertIn("证书颁发机构", review_prompt("verify", "certificate"))

    def test_catalog_and_search_examples_match_their_response_schemas(self):
        def example(name):
            prompt = read_prompt(name)
            self.assertIn("## 角色与目标", prompt)
            self.assertIn("## 输出与自检", prompt)
            (body,) = re.findall(
                r"^```json\n(.*?)^```$", prompt, re.MULTILINE | re.DOTALL
            )
            return body

        client = Mock()
        client.chat_json.return_value = example("catalog"), "stop"
        results = _opinions(
            client, "mock", "judge", "skill", [{"pair": 3}, {"pair": 8}]
        )
        self.assertEqual([v.action for v in results.values()], ["keep", "uncertain"])
        self.assertEqual(
            client.chat_json.call_args.args[0][0]["content"], read_prompt("catalog")
        )
        self.assertIsNone(PublicName.model_validate_json(example("search")).name)
        with self.assertRaises(ValueError):
            PublicName(name="未经引用的名称", source=None)

    def test_all_catalogs_render_only_their_scope_and_stage(self):
        for scope, catalogs in (
            ("岗位消歧", ["position"]),
            ("实体身份", ["school", "company", "region", "certificate"]),
            ("概念范围", ["language", "major", "skill", "industry"]),
        ):
            for catalog in catalogs:
                for stage in ("judge", "verify"):
                    prompt = review_prompt(stage, catalog)
                    self.assertEqual(
                        re.findall(
                            r"^## (岗位消歧|实体身份|概念范围)$", prompt, re.MULTILINE
                        ),
                        [scope],
                    )
                    self.assertEqual("## 批量初审" in prompt, stage == "judge")
                    self.assertEqual("## 独立复核" in prompt, stage == "verify")
                    self.assertIn("canCreate", prompt)

    def test_one_abstention_can_be_resolved_locally_after_blind_verification(self):
        index = self.index(
            ("人力资源业务伙伴", ["HRBP"]), ("人力资源业务伙伴总监", ["HRBP"])
        )
        term = Term("position", "HRBP", (ROW,))
        with patch.object(
            BailianClient,
            "chat_json",
            side_effect=[
                reply(answer(1, "UNCERTAIN")),
                reply(answer(1, "BIND", "1")),
            ],
        ) as model:
            (result,) = decide(SETTINGS, term, index).results
        self.assertEqual(
            (result.verdict.action, result.verdict.target), ("BIND", "private-1")
        )
        self.assertEqual(
            [c.kwargs["operation"] for c in model.call_args_list],
            ["judge", "verify"],
        )
        first, second = map(call_payload, model.call_args_list)
        self.assertEqual(first["groups"], second["groups"])
        self.assertEqual(second["purpose"], "resolve")
        self.assertNotIn("opinions", second)
        self.assertNotIn("private-", repr(second))
        self.assertTrue(
            all(o["match"] == "alias" for o in first["groups"][0]["options"])
        )

    def test_exact_local_lookup_only_supplements_its_own_group(self):
        index = self.index(
            ("软件开发工程师", []), ("课程讲师", ["讲师"]), ("授课教师", ["讲师"])
        )
        rows = (
            replace(ROW, context="private-text 后端"),
            replace(ROW, id=2, context="授课"),
        )
        with patch.object(
            BailianClient,
            "chat_json",
            side_effect=[
                reply(
                    answer(
                        1,
                        "UNCERTAIN",
                        lookup=["软件开发工程师", "不存在的名称", "电话123456"],
                    ),
                    answer(2, "UNCERTAIN", lookup=["讲师"]),
                ),
                reply(answer(1, "BIND", "1")),
            ],
        ) as model:
            result = decide(SETTINGS, Term("position", "SDE", rows), index)
        self.assertEqual(
            [c.kwargs["operation"] for c in model.call_args_list],
            ["judge", "verify"],
        )
        primary, verify = map(call_payload, model.call_args_list)
        self.assertTrue(all(not g["options"] for g in primary["groups"]))
        self.assertEqual(
            [o["label"] for o in verify["groups"][0]["options"]], ["软件开发工程师"]
        )
        self.assertEqual([g["group"] for g in verify["groups"]], [1])
        self.assertNotIn("private", repr(model.call_args_list))
        self.assertNotIn("123456", repr(model.call_args_list))
        self.assertEqual(
            [a.verdict.target for a in result.results], ["private-1", None]
        )
        self.assertEqual(result.results[1].options, ())

    def test_no_candidate_after_local_lookup_does_not_trigger_unusable_requests(self):
        index = self.index(("酒店前台", []))
        with (
            patch.object(
                BailianClient,
                "chat_json",
                return_value=reply(answer(1, "UNCERTAIN", lookup=["软件开发工程师"])),
            ) as model,
            patch("app.services.knowledge.model_review.search") as search,
        ):
            (result,) = decide(SETTINGS, Term("position", "SDE", (ROW,)), index).results
        self.assertEqual(result.verdict.action, "UNCERTAIN")
        self.assertEqual(model.call_count, 1)
        search.assert_not_called()

    def test_no_candidate_can_still_be_created_for_skills_but_not_by_arbitration(self):
        payload = {
            "catalog": "skill",
            "groups": [
                {
                    "group": 1,
                    "label": "示例工具",
                    "role": ["archive"],
                    "options": [],
                    "canCreate": True,
                }
            ],
        }
        with (
            patch.object(
                BailianClient,
                "chat_json",
                side_effect=[
                    reply(answer(1, "CREATE", kind="TOOL")),
                    reply(answer(1, "UNCERTAIN")),
                ],
            ) as model,
            patch("app.services.knowledge.model_review.search") as search,
        ):
            decision = adjudicate(SETTINGS, payload)[1]
        self.assertEqual(
            (decision.action, decision.reason),
            ("UNCERTAIN", "初审建议新建，复核未通过。按本组含义核对"),
        )
        self.assertEqual(
            [c.kwargs["operation"] for c in model.call_args_list], ["judge", "verify"]
        )
        search.assert_not_called()

    def test_public_verification_replaces_rather_than_precedes_a_second_model(self):
        payload = {
            "catalog": "skill",
            "groups": [
                {
                    "group": 1,
                    "label": "图像修饰",
                    "role": ["archive"],
                    "options": [{"ref": "1", "label": "图像处理"}],
                }
            ],
        }
        settings = SETTINGS.model_copy(update={"knowledge_web_search_enabled": True})
        search = {
            "output": {
                "search_info": {
                    "search_results": [{"index": 1, "url": "https://example.org/tool"}]
                },
                "choices": [
                    {
                        "message": {
                            "content": json.dumps({"name": "图像处理", "source": 1})
                        }
                    }
                ],
            }
        }
        bind = reply(answer(1, "BIND", "1"))
        unsure = reply(answer(1, "UNCERTAIN", need="PUBLIC"))
        with (
            patch.object(BailianClient, "_post", return_value=search) as web,
            patch.object(
                BailianClient, "chat_json", side_effect=[bind, unsure, unsure]
            ) as model,
        ):
            self.assertEqual(adjudicate(settings, payload)[1].action, "BIND")
            self.assertEqual(model.call_count, 1)
            web.assert_not_called()
            self.assertEqual(adjudicate(settings, payload)[1].target, "1")
            web.assert_called_once()
            self.assertNotIn("图像处理", repr(web.call_args))
            search["output"]["search_info"]["search_results"][0]["index"] = 2
            self.assertEqual(adjudicate(settings, payload)[1].action, "UNCERTAIN")
            self.assertEqual(
                [c.kwargs["operation"] for c in model.call_args_list], ["judge"] * 3
            )

    def test_unresolved_second_opinion_never_triggers_an_arbitrator(self):
        index = self.index(("Java开发工程师", []), ("Java讲师", []), ("Java顾问", []))
        with patch.object(
            BailianClient,
            "chat_json",
            side_effect=[reply(answer(1, "UNCERTAIN")), reply(answer(1, "UNCERTAIN"))],
        ) as model:
            (result,) = decide(
                SETTINGS, Term("position", "Java", (ROW,)), index
            ).results
        self.assertEqual(result.verdict.action, "UNCERTAIN")
        self.assertIsNone(result.verdict.target)
        self.assertEqual(model.call_count, 2)

    def test_skill_lookup_respects_type_and_never_creates_from_a_hint(self):
        index = SimpleNamespace(
            blocked=set(),
            retrieve=lambda *_: ([], [], False),
            exact={"图像处理": {"method"}, "图像编辑器": {"tool"}},
            entries={
                "method": Option("method", "图像处理", "METHOD"),
                "tool": Option("tool", "图像编辑器", "TOOL"),
            },
        )
        row = replace(ROW, path="skills.0.conceptCode", qualifiers=("TOOL",))
        with patch.object(
            BailianClient,
            "chat_json",
            side_effect=[
                reply(
                    answer(
                        1,
                        "UNCERTAIN",
                        lookup=["图像处理", "图像编辑器", "不存在的工具"],
                    )
                ),
                reply(answer(1, "BIND", "1")),
            ],
        ) as model:
            (item,) = decide(SETTINGS, Term("skill", "图编工具", (row,)), index).results
        options = call_payload(model.call_args)["groups"][0]["options"]
        self.assertEqual([o["label"] for o in options], ["图像编辑器"])
        self.assertEqual((item.verdict.action, item.verdict.target), ("BIND", "tool"))

    def test_large_batches_keep_nonconsecutive_ids(self):
        ids = list(range(1, 108, 2))
        groups = [{"group": i, "role": ["archive"]} for i in ids]
        client = Mock()
        client.chat_json.side_effect = [
            reply(*(answer(i, "UNCERTAIN") for i in part))
            for part in (ids[:50], ids[50:])
        ]
        result = ask(client, "mock", "judge", {"catalog": "position", "groups": groups})
        self.assertEqual(list(result), ids)
        sent = [call_payload(c)["groups"] for c in client.chat_json.call_args_list]
        self.assertEqual(sent, [groups[:50], groups[50:]])

    def test_repeated_invalid_reference_is_a_protocol_failure(self):
        client = Mock()
        client.chat_json.return_value = reply(answer(1, "BIND", "2"))
        with self.assertRaises(ValueError):
            ask(
                client,
                "mock",
                "judge",
                {
                    "catalog": "position",
                    "groups": [{"group": 1, "options": [{"ref": "1"}]}],
                },
            )
        self.assertEqual(client.chat_json.call_count, 2)

    def test_legacy_alias_only_authorizes_a_local_binding(self):
        index = self.index(
            ("Java开发工程师", []), ("Java讲师", []), ("海军军官", ["Naval Officer"])
        )
        with patch.object(
            BailianClient,
            "chat_json",
            side_effect=[
                reply(answer(1, "ALIAS", "1")),
            ],
        ) as model:
            (result,) = decide(
                SETTINGS,
                Term("position", "Java", (replace(ROW, context="开发"),)),
                index,
            ).results
        self.assertEqual(
            (result.verdict.action, result.verdict.target), ("BIND", "private-1")
        )
        self.assertNotIn("海军军官", repr(model.call_args_list))
        self.assertEqual(model.call_count, 1)

    def test_per_source_categories_and_manual_group_scope(self):
        index = self.index(("城市经理", []), ("区域经理/主管", []))
        rows = (ROW, replace(ROW, id=2, owner=2), replace(ROW, id=3, owner=3))
        term = Term("position", "区域经理 （城市经理）", rows)
        roles = {1: "城市经理", 2: "区域经理/主管"}
        with patch.object(
            BailianClient, "chat_json", return_value=reply(answer(3, "UNCERTAIN"))
        ):
            d = decide(SETTINGS, term, index, lambda owner, _: roles.get(owner))
        self.assertEqual(
            [(a.method, a.verdict.target) for a in d.results],
            [("source", "private-1"), ("source", "private-2"), ("judge", None)],
        )

        def sense(r):
            return suggestion(term, Application((r,), uncertain(1, "范围"), "judge"))[
                "sense_key"
            ]

        self.assertEqual(sense(rows[0]), sense(rows[1]))
        self.assertNotEqual(sense(rows[0]), sense(replace(ROW, signals=("多市",))))
        self.assertNotEqual(
            sense(rows[0]),
            sense(replace(ROW, path="intents.0.expectedPositionConceptCode")),
        )

    def test_noise_is_narrow_and_hard_conditions_survive(self):
        index = self.index(("金融其他职位", []))
        with patch.object(BailianClient, "chat_json") as model:
            term = Term(
                "position",
                "其他职位",
                (ROW, replace(ROW, id=2, source="job", relation="hard")),
            )
            results = decide(SETTINGS, term, index).results
        model.assert_not_called()
        self.assertEqual([a.verdict.action for a in results], ["IGNORE", "UNCERTAIN"])

    def test_rescoring_shares_the_existing_limit(self):
        pending = [Term("position", f"新词{i}", (ROW,)) for i in range(8)]
        old = [
            Term("position", f"旧词{i}", (replace(ROW, status="manual", recheck=True),))
            for i in range(8)
        ]
        self.assertEqual(_select_batch(old + pending, 5), pending[:4] + old[:1])
        self.assertEqual(_select_batch(old + pending[:1], 5), pending[:1] + old[:4])
        self.assertEqual(_select_batch(old + pending, 1), pending[:1])
