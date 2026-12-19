"""Synthetic source text through the production extractors and model validators."""

import json
from unittest import TestCase

from app.common.util.term_text import term_text
from app.prompts.knowledge import review_prompt
from app.prompts.talent import label_prompt, read_prompt
from app.services.job.portrait.facts import (
    prepare_portrait_inputs,
    validated_conditions,
)
from app.services.knowledge.mentions import extract_mentions
from app.services.knowledge.skill_candidates import job_skill_observations
from app.services.knowledge.skill_terms import extract_skill_terms
from app.services.knowledge.work_activities import work_activity_terms
from app.services.talent.profile.label_tasks import run_tasks
from app.services.talent.profile.semantics import validate_experience_response


class TermFillerTests(TestCase):
    def test_pauses_are_not_declared_tools_or_skill_candidates(self):
        for word in (
            "嗯",
            "嗯嗯",
            "呃",
            "啊呀",
            "哦哦",
            "呢",
            "嘛",
            "那个",
            "然后",
            "就是说",
            "这个嘛",
            "嗯，那个，就是啊",
        ):
            with self.subTest(word=word):
                self.assertFalse(extract_skill_terms(word, declared=True, kind="tool"))
                self.assertFalse(extract_mentions(word, declared=True, kind="tool"))
                item = {
                    "catalog": "skill",
                    "kind": "tool",
                    "label": word,
                    "evidence": [{"quote": word}],
                }
                self.assertFalse(list(job_skill_observations([item])))
        self.assertEqual(work_activity_terms("然后就是库存盘点啊"), ("库存盘点",))

    def test_spelling_and_evidence_offsets_survive_cleanup(self):
        for word in (
            "吧台",
            "网吧",
            "酒吧管理",
            "百度贴吧",
            "粗花呢",
            "哈啰",
            "饿了么",
            "娃哈哈",
            "哗啦啦",
            "卡拉OK吧",
            "C++",
            "Power BI",
        ):
            with self.subTest(word=word):
                self.assertEqual(term_text(word), word)
                self.assertEqual(term_text(f"那个{word}啊"), word)
        text = "嗯，我熟练使用那个星云平台啊、Excel呀。不熟悉那个Java啊、SQL呢"
        hits = extract_mentions(text)
        self.assertEqual(
            [hit.label for hit in hits], ["星云平台", "Excel", "Java", "SQL"]
        )
        for hit in hits:
            self.assertEqual(text[hit.start : hit.end], hit.label)
        for hit in hits[:2]:
            self.assertEqual(hit.proficiency_code, 3)
            self.assertEqual(text[hit.proficiency_start : hit.proficiency_end], "熟练")
        self.assertTrue(
            all(h.relation == "negated" and not h.proficiency_code for h in hits[2:])
        )
        self.assertEqual(extract_mentions("团队使用那个Excel呀")[0].relation, "context")

    def test_question_is_not_a_skill_assertion(self):
        quote = "熟练使用那个星云平台吗？"
        self.assertFalse(extract_mentions(quote, declared=True, kind="tool"))
        item = {
            "catalog": "skill",
            "kind": "tool",
            "label": "星云平台",
            "evidence": [{"quote": quote}],
        }
        self.assertFalse(list(job_skill_observations([item])))
        hits = extract_mentions("会用Java吗？熟练使用Excel。")
        self.assertEqual([hit.label for hit in hits], ["Excel"])

    def test_label_task_keeps_only_the_literal_term(self):
        quote = "本人负责那个订单审核啊，然后归档"
        frozen = {
            "primary_resume_id": 7,
            "sources": [{"resume_id": 7, "revision": 1}],
            "knowledge": {},
            "facts": {
                "resume_work_experience": [
                    {"id": 8, "resume_id": 7, "responsibilities": quote}
                ]
            },
        }

        def respond(_, payload, tokens):
            (episode,) = payload["episodes"]
            (clip,) = episode["evidence"]
            self.assertEqual(clip["text"], quote)
            words = (
                ["那个订单审核啊", "然后", "这个订单审核呀"]
                if payload["task"] == "skills"
                else []
            )
            items = [[clip["id"], "skill", word, "positive"] for word in words]
            return json.dumps(
                {"episodes": [{"episodeRef": episode["episodeRef"], "items": items}]}
            )

        labels, tasks = run_tasks(frozen, respond)
        self.assertEqual(
            [(label.name, label.clip.text) for label in labels], [("订单审核", quote)]
        )
        self.assertEqual(tasks["skills"]["accepted"], 1)

    def test_semantics_cannot_launder_ungrounded_words_by_trimming(self):
        quote = "本人负责那个订单审核啊，然后归档"
        proof = {
            "e1": {
                "field": "responsibilities",
                "quote": quote,
                "origin": "original",
                "location": None,
            }
        }
        candidates = [
            {
                "catalog": "position",
                "rawTerm": name,
                "lookupTerm": name,
                "relation": "owned_role",
                "basis": "本人职责",
                "evidenceIds": ["e1"],
            }
            for name in ("那个订单审核啊", "然后", "这个订单审核呀")
        ]
        rows = validate_experience_response(
            json.dumps(
                {"experiences": [{"experienceRef": "x1", "candidates": candidates}]}
            ),
            {"x1": {"input": {"kind": "work"}, "proof": proof}},
            safe_text=str.strip,
        )
        (item,) = rows["x1"][1]
        self.assertEqual(
            (item["rawTerm"], item["lookupTerm"]), ("订单审核", "订单审核")
        )
        self.assertEqual(item["evidence"][0]["snippet"], quote)

    def test_job_conditions_keep_proficiency_and_quote(self):
        quote = "熟练使用那个星云平台啊"
        inputs = prepare_portrait_inputs(
            {"qualification_text": quote},
            {},
            field_source_ids={"job_basic": 3, "job_qualification": 5},
        )
        segment = next(part for part in inputs.segments if quote in part.text)
        response = {
            "conditions": [
                {
                    "tier": "preferred",
                    "kind": "tool",
                    "label": label,
                    "evidence": [{"ref": segment.ref, "quote": quote}],
                }
                for label in ("那个", "那个星云平台啊")
            ]
        }
        (row,) = validated_conditions(inputs, json.dumps(response))
        self.assertEqual((row["label"], row["min_proficiency_code"]), ("星云平台", 3))
        self.assertIn(quote, row["evidence"][0]["quote"])

    def test_all_runtime_label_prompts_cover_particles(self):
        for prompt in (
            review_prompt("judge", "skill"),
            read_prompt("experience"),
            *(label_prompt(task) for task in ("business", "skills")),
        ):
            self.assertIn("语气词", prompt)
            self.assertIn("饿了么", prompt)
