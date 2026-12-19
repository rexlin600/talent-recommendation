"""Synthetic requests at the boundary between business terms and model batches."""

import json
from contextlib import nullcontext
from dataclasses import replace
from types import SimpleNamespace
from unittest import TestCase
from unittest.mock import MagicMock, patch

from app.cli.bailian_cli import BailianClient
from app.services.knowledge import catalog_review, operations
from app.services.knowledge.model_review import MAX_GROUP_BYTES, batches
from app.services.knowledge.operations import _review_batch
from app.services.knowledge.term_groups import Term, _recheck
from tests.test_knowledge_review_prompts import (
    ROW,
    SETTINGS,
    answer,
    call_payload,
    reply,
)


def retrieve(cat, word, *_):
    return (
        [],
        [
            {
                "reference": f"private-{cat}-{word}",
                "label": word + ("能力" if cat == "skill" else "标准"),
                "qualifier": "SKILL" if cat == "skill" else None,
            }
        ],
        False,
    )


def bind(g):
    return answer(g["group"], "BIND", g["options"][0]["ref"])


class BatchReviewTests(TestCase):
    def test_v3_only_rechecks_older_machine_abstentions(self):
        for method in ("judge", "rule"):
            for policy in (None, 1, "1", 2, "2"):
                with self.subTest(method=method, policy=policy):
                    self.assertTrue(_recheck("manual", method, policy))
            for policy in (3, "3", 4, "unknown"):
                self.assertFalse(_recheck("manual", method, policy))
        for method in ("manual", None, "alias", "name"):
            self.assertFalse(_recheck("manual", method, 2))
        for status in ("pending", "deferred", "ignored", "mapped"):
            self.assertFalse(_recheck(status, "judge", 2))

    def test_scheduled_review_only_uses_spare_slots_for_same_catalog_pairs(self):
        settings = SETTINGS.model_copy(update={"knowledge_governance_mode": "shadow"})
        engine = MagicMock()
        pairs = [
            {
                "catalog": cat,
                "left": {"label": f"目录项{i}"},
                "right": {"label": f"候选名{i}"},
            }
            for i, cat in enumerate(("skill", "skill", "skill", "position"))
        ]

        def keep(messages, **_):
            items = json.loads(messages[1]["content"])["pairs"]
            return json.dumps(
                {
                    "opinions": [
                        {"pair": p["pair"], "action": "keep", "reason": "范围不同"}
                        for p in items
                    ]
                }
            ), "stop"

        with (
            patch.object(operations, "review", return_value={"selected": 48}),
            patch.object(operations, "database_lock", return_value=nullcontext(True)),
            patch.object(catalog_review, "candidates", return_value=pairs),
            patch.object(BailianClient, "chat_json", side_effect=keep) as model,
        ):
            self.assertEqual(
                operations.run(engine, settings, "review", 48), {"selected": 48}
            )
            model.assert_not_called()
            self.assertEqual(
                operations.run(engine, settings, "review", 50)["pair_keep"], 2
            )
            self.assertEqual(
                operations.run(engine, settings, "review", 60)["pair_keep"], 3
            )
            self.assertEqual(
                [call_payload(c)["catalog"] for c in model.call_args_list],
                ["skill", "skill"],
            )

    def review(self, terms, simulate):
        indexes = {
            t.catalog: SimpleNamespace(blocked=set(), exact={}, retrieve=retrieve)
            for t in terms
        }
        with patch.object(BailianClient, "chat_json", side_effect=simulate) as model:
            results = list(_review_batch(SETTINGS, terms, indexes, None))
        self.assertNotIn("private-", repr(model.call_args_list))
        self.assertEqual([t for t, _, _ in results], terms)
        return results, [call_payload(c) for c in model.call_args_list]

    def test_catalogs_do_not_mix_and_local_rules_stay_out_of_model_batches(self):
        terms = [
            Term("position", "实施", (ROW,)),
            Term("skill", "实施", (replace(ROW, id=2),)),
            Term("position", "其他职位", (replace(ROW, id=3),)),
            Term("position", "开发", (replace(ROW, id=4),)),
        ]

        def simulate(messages, **kwargs):
            groups = json.loads(messages[1]["content"])["groups"]
            return reply(*(bind(g) for g in reversed(groups)))

        rows, calls = self.review(terms, simulate)
        self.assertEqual(
            [(p["catalog"], [g["label"] for g in p["groups"]]) for p in calls],
            [("position", ["实施", "开发"]), ("skill", ["实施"])],
        )
        self.assertEqual(
            [d.results[0].verdict.target for _, d, _ in rows],
            [
                "private-position-实施",
                "private-skill-实施",
                None,
                "private-position-开发",
            ],
        )
        self.assertEqual(rows[2][1].results[0].verdict.action, "IGNORE")

    def test_only_unresolved_senses_share_a_bounded_same_catalog_recheck(self):
        terms = [
            Term(
                "position",
                "前台",
                (
                    replace(ROW, signals=("入住",)),
                    replace(ROW, id=2, signals=("访客",)),
                    replace(ROW, id=3, signals=("接待",)),
                ),
            ),
            Term("position", "咨询", (replace(ROW, id=4),)),
            Term("position", "经理", (replace(ROW, id=5),)),
        ]

        def simulate(messages, **kwargs):
            payload = json.loads(messages[1]["content"])
            if "purpose" in payload:
                return reply(*(bind(g) for g in payload["groups"]))
            return reply(
                bind(payload["groups"][0]),
                *(answer(i, "UNCERTAIN", need="AMBIGUOUS") for i in (2, 3, 4)),
                answer(5, "UNCERTAIN", need="SOURCE"),
            )

        rows, calls = self.review(terms, simulate)
        self.assertEqual(len(calls), 2)
        self.assertCountEqual(
            [[g["group"] for g in p["groups"]] for p in calls[1:]],
            [[2, 3, 4]],
        )
        self.assertTrue(all(p["purpose"] == "resolve" for p in calls[1:]))
        self.assertTrue(
            all(a.verdict.action == "BIND" for _, d, _ in rows[:2] for a in d.results)
        )
        self.assertEqual(rows[2][1].results[0].verdict.action, "UNCERTAIN")

    def test_cross_term_and_duplicate_replies_cannot_release_a_partial_spelling(self):
        terms = [
            Term("position", "前台", (ROW, replace(ROW, id=2, signals=("入住",)))),
            Term("position", "主管", (replace(ROW, id=3),)),
            Term("position", "助理", (replace(ROW, id=4),)),
        ]
        invalid = answer(2, "BIND", "3")
        duplicate = answer(3, "BIND", "3")
        rows, calls = self.review(
            terms,
            [
                reply(
                    answer(1, "BIND", "1"),
                    invalid,
                    duplicate,
                    duplicate,
                    answer(4, "BIND", "4"),
                ),
                reply(invalid, duplicate),
            ],
        )
        self.assertEqual(len(calls), 2)
        self.assertEqual([g["group"] for g in calls[1]["groups"]], [2, 3])
        self.assertIn("repair", calls[1])
        self.assertEqual(rows[0][1:], (None, ("processing_error", None)))
        self.assertEqual(
            [d.results[0].verdict.target for _, d, _ in rows[1:]],
            ["private-position-主管", "private-position-助理"],
        )

    def test_new_concepts_share_one_publication_check_and_require_agreement(self):
        terms = [
            Term("skill", word, (replace(ROW, id=i),))
            for i, word in enumerate(("流程分析", "流程审批", "流程改进"), 1)
        ]
        rows, calls = self.review(
            terms,
            [
                reply(
                    answer(1, "CREATE", kind="SKILL"),
                    answer(2, "BIND", "2"),
                    answer(3, "CREATE", kind="SKILL"),
                ),
                reply(
                    answer(3, "CREATE", kind="TOOL"), answer(1, "CREATE", kind="SKILL")
                ),
            ],
        )
        self.assertEqual(len(calls), 2)
        self.assertEqual(calls[1]["purpose"], "publish")
        self.assertEqual([g["group"] for g in calls[1]["groups"]], [1, 3])
        self.assertEqual(
            [d.results[0].verdict.action for _, d, _ in rows],
            ["CREATE", "BIND", "UNCERTAIN"],
        )

    def test_impossible_publication_and_disabled_search_do_not_launch_rechecks(self):
        terms = [
            Term("skill", "那个流程分析啊", (ROW,)),
            Term("skill", "组织分析", (replace(ROW, id=2, relation="hard"),)),
            Term("skill", "办公软件", (replace(ROW, id=3),)),
        ]
        rows, calls = self.review(
            terms,
            [
                reply(
                    answer(1, "CREATE", kind="SKILL"),
                    answer(2, "CREATE", kind="SKILL"),
                    answer(3, "UNCERTAIN", need="PUBLIC"),
                )
            ],
        )
        self.assertEqual(len(calls), 1)
        self.assertEqual(
            [(g["label"], g["canCreate"]) for g in calls[0]["groups"]],
            [("流程分析", False), ("组织分析", False), ("办公软件", True)],
        )
        self.assertTrue(
            all(d.results[0].verdict.action == "UNCERTAIN" for _, d, _ in rows)
        )

    def test_utf8_size_splits_candidate_heavy_groups_before_the_count_limit(self):
        groups = [
            {"group": i, "label": "词" * (MAX_GROUP_BYTES // 8)} for i in range(3)
        ]
        self.assertEqual(list(batches(groups)), [groups[:2], groups[2:]])
