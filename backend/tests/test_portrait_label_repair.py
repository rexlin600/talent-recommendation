"""Contracts shared by normal publication and narrowly scoped label repair."""

import json
import unittest
from unittest.mock import patch

import httpx

from app.prompts.talent import label_prompt
from app.services.talent.profile import label_tasks as tasks
from app.services.talent.profile.dimensions import PROJECT, WORK
from app.services.talent.profile.labels import (
    Label,
    clips,
    extract_labels,
    merge_label_proposals,
)


def sample(*sentences):
    return {
        "primary_resume_id": 7,
        "sources": [{"resume_id": 7, "revision": 1}],
        "knowledge": {},
        "facts": {
            WORK: [
                {"id": i, "resume_id": 7, "responsibilities": text}
                for i, text in enumerate(sentences, 1)
            ]
        },
    }


def complete_except(task, *refs):
    return {
        name: {"status": "partial", "missing": list(refs)}
        if name == task
        else {"status": "completed", "missing": []}
        for name in tasks.TASKS
    }


def empty(payload):
    return json.dumps(
        {
            "episodes": [
                {"episodeRef": e["episodeRef"], "items": []}
                for e in payload["episodes"]
            ]
        }
    )


class LabelRepairTests(unittest.TestCase):
    def test_empty_work_accepts_direct_list_entries_and_an_anchored_tool(self):
        source = sample(
            "1.成本核算；2.费用报销审核；3.发票开具，台账整理。",
            "2、用Photoshop对产品照片进行处理。",
            "协助同事处理投诉，负责合同管理。",
            "岗位职责：接听电话、受理投诉。",
            "负责组装生产线故障处理.协助检修设备。",
        )
        source["facts"][WORK][0]["work_content"] = "成本核算"
        rows = extract_labels(source)
        self.assertCountEqual(
            [(v.clip.record, v.name) for v in rows],
            [(1, n) for n in ("成本核算", "费用报销审核", "发票开具", "台账整理")]
            + [
                (2, "Photoshop"),
                (3, "合同管理"),
                (4, "接听电话"),
                (4, "受理投诉"),
                (5, "故障处理"),
            ],
        )
        for label in rows:
            self.assertIn(label.name, label.clip.text)
            self.assertEqual(label.method, "RULE")
            self.assertFalse(label.inferred)
        self.assertEqual([v.name for v in rows if v.kind == "tool"], ["Photoshop"])
        self.assertEqual(extract_labels(source, rows), rows)

    def test_list_fallback_cannot_upgrade_a_requirement_or_other_actor(self):
        source = sample(
            "培训课：报表核算、凭证审核。",
            "同事用Photoshop剪辑，台账整理。",
            "协助主管，客户回访、订单审核。",
            "系统功能：单据审核、档案录入。",
            "客户要求：成本核算。",
            "用信用卡购买Photoshop。",
            "希望用Photoshop修图。未做费用审核。",
            "用FB制作笔记。",
            "客户使用Excel。旁听培训。",
        )
        source["facts"][PROJECT] = [
            {"id": 10, "resume_id": 7, "project_content": "成本核算、档案录入"}
        ]
        source["facts"][WORK][0]["work_achievements"] = "费用审核"
        self.assertEqual(extract_labels(source), [])
        blocked = sample("用Photoshop修图")
        blocked["knowledge"]["talent_nonpractice_terms"] = {
            f"7/{WORK}/1": ["photoshop"]
        }
        self.assertEqual(extract_labels(blocked), [])

    def test_short_actions_need_an_explicit_duties_heading(self):
        source = sample(
            "岗位职责：焊接",
            "工作内容: 收银",
            "焊接",
            "工作内容：协助收银",
            "期望职位：收银",
            "工作职责：信息与计算科学",
            "不用核算、费用审核",
        )
        self.assertCountEqual(
            [(v.clip.record, v.kind, v.name) for v in extract_labels(source)],
            [(1, "activity", "焊接"), (2, "activity", "收银")],
        )

    def test_list_fallback_yields_to_current_and_previous_positive_labels(self):
        source = sample("费用审核。负责物料检验。", "费用审核")
        candidate = Label(list(clips(source))[1], "skill", "物料检验", method="LLM")
        for results in (
            merge_label_proposals(source, [candidate]),
            merge_label_proposals(source, [], [candidate]),
            extract_labels(source, [candidate]),
        ):
            self.assertCountEqual(
                [(v.clip.record, v.name) for v in results],
                [(1, "物料检验"), (2, "费用审核")],
            )

    def test_identical_long_fields_keep_original_proof_and_resume_missing_window(self):
        text = "负责商品检验" + "甲" * 177 + "检查物料" + "乙" * 171 + "负责设备校准"
        source = sample(text)
        source["facts"][WORK][0]["work_content"] = text
        calls = []

        def provider(task, payload, tokens):
            (e,) = payload["episodes"]
            (visible,) = e["evidence"]
            self.assertEqual(visible["id"], "e1")
            self.assertLessEqual(len(visible["text"]), 320)
            self.assertIn("检查物料", visible["text"])
            calls.append(visible["text"])
            if len(calls) in (2, 3):
                raise httpx.ReadTimeout("second window")
            # The other term is present in the same full field, but outside
            # this window. It cannot be accepted until actually shown.
            return json.dumps(
                {
                    "episodes": [
                        {
                            "episodeRef": "r1",
                            "items": [
                                ["e1", "skill", name, "positive"]
                                for name in ("商品检验", "设备校准")
                            ],
                        }
                    ]
                }
            )

        first, state = tasks.run_tasks(
            source, provider, previous=complete_except("skills", "r1")
        )
        self.assertEqual([(v.name, v.clip.text) for v in first], [("商品检验", text)])
        self.assertEqual(state["skills"]["duplicateClips"], 1)
        self.assertEqual(state["skills"]["missingWindows"], {"e1": [1]})
        self.assertEqual(state["skills"]["missingEvidence"], {"r1": ["e1", "e2"]})
        last, status = tasks.run_tasks(source, provider, previous=state)
        self.assertEqual([(v.name, v.clip.text) for v in last], [("设备校准", text)])
        self.assertEqual(status["skills"]["missing"], [])
        self.assertEqual(len(calls), 4)
        self.assertEqual(calls[1], calls[-1])

    def test_duplicate_text_never_merges_across_episodes_or_context_fields(self):
        source = sample("负责设备验收", "负责设备验收")
        source["facts"][WORK][0].update(
            position_title="负责设备验收", work_content="负责设备验收"
        )
        groups = tasks.task_groups(source)["skills"]
        distinct, copies = tasks._distinct(groups)
        self.assertEqual(list(distinct), ["r1", "r2"])
        self.assertEqual([len(v) for v in distinct.values()], [2, 1])
        self.assertEqual(sum(map(len, copies.values())), 1)

    def test_empty_window_is_checkpointed_and_invalid_windows_cannot_skip_work(self):
        text = "甲" * 170 + "乙" * 170
        source = sample(text)
        source["facts"][WORK][0]["work_content"] = text
        prior = complete_except("skills", "r1")
        with patch.object(tasks, "_MAX_CALLS", 1):
            labels, state = tasks.run_tasks(
                source, lambda _, p, __: empty(p), previous=prior
            )
        self.assertEqual(labels, [])
        step = state["skills"]
        self.assertEqual(step["answeredParts"], 1)
        self.assertEqual(step["missingWindows"], {"e1": [1]})
        for windows in (
            {"e2": [1]},
            {"e1": [False]},
            {"e1": [1.0]},
            {"e1": [1, 1]},
        ):
            invalid = state | {"skills": step | {"missingWindows": windows}}
            with self.assertRaises(ValueError):
                tasks.run_tasks(source, lambda *_: self.fail(), previous=invalid)

        def resume(task, payload, tokens):
            text = payload["episodes"][0]["evidence"][0]["text"]
            self.assertTrue(text.endswith("乙" * 170))
            return empty(payload)

        _, final = tasks.run_tasks(source, resume, previous=state)
        self.assertEqual(final["skills"]["status"], "completed")
        self.assertEqual(final["skills"]["requests"], 1)

    def test_only_explicitly_compatible_prompt_avoids_automatic_bulk_upgrade(self):
        from app.services.talent.profile.worker import _publication_signatures

        def signatures(model="A", experience="efc632b367301dd4", conflicts="one"):
            return _publication_signatures(
                {
                    "model": model,
                    "prompts": {"experience": experience, "conflicts": conflicts},
                }
            )

        (old,) = signatures(experience="d95904e0c78cab7e")
        self.assertIn(old, signatures())
        self.assertNotEqual(old, signatures()[0])
        self.assertNotIn(old, signatures(model="B"))
        self.assertNotIn(old, signatures(experience="another"))
        self.assertNotIn(old, signatures(conflicts="two"))
        self.assertEqual(_publication_signatures(None), ())

    def test_knowledge_resolution_cannot_invalidate_source_ordinals(self):
        from app.dao.talent.profile import source_manifest
        from app.services.talent.profile.worker import _same_sources

        source = sample("负责设备验收。")
        source["resume_review_sources"] = {"37": f"{WORK}.1"}
        row = {"source_manifest": source_manifest(source)}
        current = source | {"resume_review_sources": {}}
        self.assertTrue(_same_sources(row, current))
        changed = current | {"sources": [{"resume_id": 7, "revision": 2}]}
        self.assertFalse(_same_sources(row, changed))
        reviewed = current | {"reviewed_facts": [{"id": 23, "value": {"name": "试验"}}]}
        self.assertFalse(_same_sources(row, reviewed))

    def test_rules_then_retained_then_new_candidates_within_one_source(self):
        text = "负责项目管理和物料检验，参与仓储升级项目，独立完成各地设备的试制与安装"
        source = sample(text, text)
        a, b = clips(source)
        original = Label(a, "skill", "物料检验", method="LLM")
        extra = [
            Label(c, k, t, method="LLM")
            for c in (a, b)
            for k, t in (
                ("method", "物料检验"),
                ("skill", "物料检验"),
                ("skill", "项目管理"),
                ("business", "项目管理"),
                ("activity", "独立完成各地设备的试制与安装"),
                ("skill", "仓储升级项目"),
            )
        ]
        result = merge_label_proposals(source, reversed(extra), [original])
        self.assertCountEqual(
            [(v.clip.record, v.kind, v.name) for v in result],
            [
                (1, "skill", "物料检验"),
                (2, "method", "物料检验"),
                (1, "method", "项目管理"),
                (2, "method", "项目管理"),
            ],
        )

    def test_offerings_are_distinct_from_recruited_roles_and_internal_steps(self):
        source = sample(
            "负责融资租赁业务，完成开具发票、产品安装上线和信息登记，维护平台用户",
            "负责软件测试和系统部署",
            "负责为客户提供软件测试服务",
            "成功入职多个人选包括模拟设计、销售经理，负责推荐测试主管，经营印刷设备",
        )
        rows = list(clips(source))
        proposals = [
            Label(rows[i], kind, term, method="LLM")
            for i, kind, term in (
                (0, "business", "融资租赁业务"),
                (0, "business", "融资租赁"),
                (0, "business", "开具发票"),
                (0, "skill", "开具发票"),
                (0, "business", "产品安装上线"),
                (0, "business", "信息登记"),
                (0, "channel", "平台"),
                (0, "customer", "用户"),
                (1, "business", "软件测试"),
                (1, "activity", "软件测试"),
                (2, "business", "软件测试"),
                (3, "business", "模拟设计"),
                (3, "business", "销售经理"),
                (3, "business", "测试主管"),
                (3, "business", "印刷设备"),
            )
        ]
        self.assertCountEqual(
            [
                (r.clip.record, r.kind, r.name)
                for r in merge_label_proposals(source, proposals)
            ],
            [
                (1, "business", "融资租赁"),
                (1, "skill", "开具发票"),
                (2, "activity", "软件测试"),
                (3, "business", "软件测试"),
                (4, "business", "印刷设备"),
            ],
        )
        # Normalisation is never a way to launder an ungrounded suffix.
        fabricated = Label(rows[3], "business", "印刷设备业务", method="LLM")
        self.assertEqual(merge_label_proposals(source, [fabricated]), [])

    def test_specialists_see_only_their_own_schema_and_example(self):
        for task, kinds in tasks.TASKS.items():
            prompt = label_prompt(task)
            self.assertIn("## " + task, prompt)
            self.assertIn("指令", prompt)
            self.assertIn("episodeRef", prompt)
            for other in tasks.TASKS.keys() - {task}:
                self.assertNotIn("## " + other, prompt)
            (example,) = [
                json.loads(line) for line in prompt.splitlines() if line.startswith("{")
            ]
            rows = example["episodes"]
            self.assertEqual([r["episodeRef"] for r in rows], ["r71", "r73"])
            self.assertEqual(rows[1]["items"], [])
            self.assertEqual({item[1] for item in rows[0]["items"]}, set(kinds))
            for item in rows[0]["items"]:
                self.assertEqual(len(item), 4)
                self.assertIn(item[2], prompt.split("{")[0])
                self.assertEqual((item[0], item[3]), ("e81", "positive"))
        with self.assertRaises(KeyError):
            label_prompt("unsupported")

    def test_timeout_and_output_limit_split_only_pending_episodes(self):
        source = sample(*["负责物料检验。"] * 8)
        old = complete_except("skills", "r2", "r4", "r6", "r8")
        calls = []

        def provider(task, payload, tokens):
            self.assertEqual(payload["task"], "skills")
            refs = tuple(e["episodeRef"] for e in payload["episodes"])
            calls.append(refs)
            if len(refs) == 3:
                raise httpx.ReadTimeout("no response")
            if len(refs) == 2:
                raise tasks.TruncatedResponse()
            e = payload["episodes"][0]
            return json.dumps(
                [
                    {
                        "episodeRef": refs[0],
                        "items": [
                            [e["evidence"][0]["id"], "skill", "物料检验", "positive"]
                        ],
                    }
                ]
            )

        labels, status = tasks.run_tasks(source, provider, previous=old)
        self.assertEqual([label.clip.record for label in labels], [2, 4, 6, 8])
        self.assertEqual(
            calls,
            [("r2", "r4", "r6"), ("r2",), ("r4", "r6"), ("r4",), ("r6",), ("r8",)],
        )
        self.assertEqual(status["skills"]["errors"], {"timeout": 1, "truncated": 1})
        self.assertEqual(status["skills"]["missing"], [])
        self.assertEqual(status["business"], old["business"])
        self.assertEqual(old["skills"]["missing"], ["r2", "r4", "r6", "r8"])

    def test_long_experience_retry_resumes_just_the_missing_clip(self):
        source = sample(
            "负责物料检验" + "甲" * 210 + "。负责设备校准" + "乙" * 210 + "。"
        )
        calls = []

        def provider(task, payload, tokens):
            (e,) = payload["episodes"]
            (clip,) = e["evidence"]
            calls.append(clip["id"])
            if clip["id"] == "e1" and len(calls) < 3:
                raise httpx.ReadTimeout("timed out")
            name = "设备校准" if clip["id"] == "e2" else "物料检验"
            return json.dumps([[clip["id"], "skill", name, "positive"]])

        new, stats = tasks.run_tasks(
            source, provider, previous=complete_except("skills", "r1")
        )
        self.assertEqual(calls, ["e1", "e1", "e2"])
        self.assertEqual([v.name for v in new], ["设备校准"])
        self.assertEqual(stats["skills"]["missingEvidence"], {"r1": ["e1"]})
        repaired, after = tasks.run_tasks(source, provider, previous=stats)
        self.assertEqual(calls[3:], ["e1"])
        self.assertEqual([v.name for v in repaired], ["物料检验"])
        self.assertEqual(after["skills"]["status"], "completed")
        self.assertEqual(after["skills"]["inputClips"], 1)
        tasks.run_tasks(source, provider, previous=after)
        self.assertEqual(len(calls), 4)

    def test_bare_array_must_be_unambiguous_and_grounded(self):
        groups = tasks.task_groups(
            sample("使用Metabase完成对账。", "使用Excel完成盘点。")
        )["skills"]
        item = ["e1", "tool", "Metabase", "positive"]
        single = {"r1": groups["r1"]}
        for payload, batch in (
            ([], single),
            ([item], groups),
            ([item, ["e2", *item[1:]]], single),
            ({"items": []}, single),
        ):
            with self.assertRaises(TypeError):
                tasks._validate(json.dumps(payload), "skills", batch)
        for payload in ([item], {"items": [item]}):
            validated = tasks._validate(json.dumps(payload), "skills", single)
            self.assertEqual([v.name for v in validated["r1"]], ["Metabase"])
        row = {"episodeRef": "r1", "items": [item]}
        for entries in (
            [row, row],
            [row | {"episodeRef": "r2"}],
            [row | {"items": [["e1", "business", "Metabase", "positive"]]}],
            [row | {"items": [["e1", "tool", "Excel", "positive"]]}],
            [row | {"items": [["e1", "tool", "   ", "positive"]]}],
        ):
            self.assertEqual(tasks._validate(json.dumps(entries), "skills", groups), {})

    def test_incompatible_history_and_budget_are_fail_closed(self):
        source = sample("负责台账核算。", "负责盘点。")
        prior = complete_except("skills", "r2")
        for data in ({"r2": ["e1"]}, {"r1": ["e1"]}, {}, {"r2": []}, {"r2": "e2"}):
            invalid = prior | {"skills": prior["skills"] | {"missingEvidence": data}}
            with self.assertRaises(ValueError):
                tasks.run_tasks(source, lambda *_: self.fail(), previous=invalid)
        with patch.object(tasks, "_MAX_CALLS", 1):
            _, status = tasks.run_tasks(source, lambda *_: "[]", previous=prior)
        self.assertEqual(status["skills"]["missing"], ["r2"])
        self.assertEqual(
            status["skills"]["errors"], {"invalid_response": 1, "budget": 1}
        )
        self.assertEqual(status["skills"]["requests"], 1)
        self.assertEqual(status["skills"]["answeredParts"], 0)
        first = tasks.evidence_layout(source)
        self.assertNotEqual(
            first, tasks.evidence_layout(sample("负责盘点。", "负责台账核算。"))
        )

    def test_missing_episode_does_not_repeat_a_success(self):
        source = sample("负责台账核算。", "负责盘点。")
        calls = []

        def provider(task, payload, tokens):
            calls.append([r["episodeRef"] for r in payload["episodes"]])
            if len(calls) == 1:
                return '{"episodes":[{"episodeRef":"r1","items":[]}]}'
            return empty(payload)

        _, stats = tasks.run_tasks(
            source, provider, previous=complete_except("skills", "r1", "r2")
        )
        self.assertEqual(calls, [["r1", "r2"], ["r2"]])
        self.assertEqual(stats["skills"]["status"], "completed")
