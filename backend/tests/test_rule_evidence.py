"""Acceptance cases for source-bound duties, negative evidence and compensation."""

from datetime import date
from types import SimpleNamespace
from unittest import TestCase

from app.exception.errors import BusinessError
from app.schemas.recommendation.parallel import DecisionEvidence
from app.services.job.portrait.duties import core_rows, prefill
from app.services.recommendation import decision, parallel_funnel
from app.services.recommendation.es_windows import _validated_excerpts
from app.services.recommendation.evidence_rules import EventChecks
from app.services.recommendation.plan import _literal_experience
from app.services.talent.search.events import attach_events

TODAY = date(2026, 12, 18)
QUOTE = "独立开发新经销商，负责商务谈判并完成签约，维护母婴门店并跟进回款。"


def records(*paragraphs):
    units = {}
    passages = []
    for n, text in enumerate(paragraphs, 1):
        key = f"9/resume_work_experience/{n}"
        units[key] = {
            "scope_id": key,
            "kind": "work",
            "start_date": "2026-01-01",
            "end_date": "2026-06-30",
            "start_precision": 2,
            "end_precision": 2,
        }
        passages.append(
            {
                "passage_id": f"w{n}",
                "text": text,
                "scope_key": key,
                "section": "work",
                "source_ref": key + "/responsibilities",
                "revision": 2,
            }
        )
    person = {
        "evidence_passages": passages,
        "experiences": list(units.values()),
        "evidence_coverage": {key: {"records": 1} for key in ("work", "project")},
        "resume_sources": [{"resume_id": 9, "revision": 2}],
    }
    attach_events(units, person)
    return person


def item(spec, **settings):
    return {
        "kind": "responsibility_scope",
        "sections": ["work", "project"],
        "check": {**spec, **settings},
        "label": "工作内容",
    }


def evaluate(person, rule):
    return EventChecks(person, TODAY).check(rule, None)


class RuleEvidenceTests(TestCase):
    def test_nested_objects_sharing_one_observation_earn_only_the_highest_weight(self):
        def assess(*paragraphs, other="客户关系", verb="维护", responsibility="owner"):
            person = records(*paragraphs)
            rules = [
                item(
                    {
                        "responsibility": level,
                        "actions": [
                            {"action": action, "objects": [obj]},
                        ],
                    }
                )
                | {
                    "tier": "core",
                    "requirement_id": key,
                    "label": action + obj,
                    "points": points,
                }
                for key, action, obj, points, level in (
                    ("a", "维护", "客户", 20, "owner"),
                    ("b", verb, other, 30, responsibility),
                )
            ]
            verdict = decision.decide(
                {"key_groups": {}, "checks": rules},
                {r["requirement_id"]: evaluate(person, r) for r in rules},
            )
            policy = {"items": rules, "match_points": 50}
            detail = parallel_funnel.score_detail(policy, verdict, "confirmed")
            self.assertEqual(detail["total"], sum(i["earned"] for i in detail["items"]))
            self.assertNotIn("_action_span", str(verdict))
            return verdict, policy, detail

        text = "本人负责维护客户关系。"
        verdict, policy, detail = assess(text)
        self.assertEqual(detail["supported_duties"], 1)
        self.assertEqual([i["earned"] for i in detail["items"]], [0, 30])
        self.assertIn("不重复计分", detail["items"][0]["reason"])
        self.assertEqual(
            [i["state"] for i in detail["items"]], ["supported", "supported"]
        )
        # The source judgment is reusable when the job changes weights.
        policy["items"][0]["points"] = 30
        after = parallel_funnel.score_detail(policy, verdict, "confirmed")
        self.assertEqual([i["earned"] for i in after["items"]], [30, 0])
        self.assertEqual(assess(text, "本人负责维护客户。")[2]["total"], 50)
        self.assertEqual(assess(text, responsibility="participant")[2]["total"], 50)
        self.assertEqual(
            assess("本人负责维护客户及渠道。", other="渠道")[2]["total"], 50
        )
        self.assertEqual(
            assess("本人负责维护客户并开发经销商。", other="经销商", verb="开发")[2][
                "total"
            ],
            50,
        )

    def setUp(self):
        self.core = list(
            core_rows([{"text": QUOTE, "duty_id": "9/job_duty/2/responsibilities/1"}])
        )
        self.assertEqual(
            [r["label"] for r in self.core],
            ["独立开发新经销商", "负责商务谈判并完成签约", "维护母婴门店并跟进回款"],
        )
        self.first, self.second, self.third = [row["check"] for row in self.core]

    def test_single_duty_only_exposes_its_own_verified_clause(self):
        person = records("主管负责商务谈判。本人独立开发新经销商，完成签约。")
        person["source_key"] = "adopted"
        verdict = evaluate(person, item(self.first))
        self.assertEqual(verdict["state"], "supported")
        (saved,) = verdict["evidence_refs"]
        self.assertNotIn("excerpt", saved)

        def render(**change):
            ref = DecisionEvidence(**(saved | change))
            score = SimpleNamespace(
                items=[SimpleNamespace(evidence_refs=[ref])], evidence_refs=[]
            )
            _validated_excerpts(
                SimpleNamespace(score_breakdown=score), person, "adopted"
            )
            return ref.excerpt

        self.assertEqual(render(), "本人独立开发新经销商")
        for change in (
            {"clause_end": None},
            {"clause_end": 555},
            {"clause_start": 20},
            {"passage_id": "w2"},
            {"revision": 3},
            {"source_ref": "another_field"},
            {"scope_key": "another_work"},
            {"section": "project"},
        ):
            with self.subTest(change=change), self.assertRaises(BusinessError):
                render(**change)
        person["source_key"] = "newer"
        with self.assertRaises(BusinessError):
            render()

    def test_reference_case_75_85_100_and_no_preference_override(self):
        p = _literal_experience(
            {"kind": "experience", "label": "有奶粉渠道销售经验优先"},
            ["work", "project"],
        )
        self.assertIsNotNone(p)
        definitions = [
            item(self.first, key_group=1),
            item(self.second),
            item(self.third, scope="record"),
            item(p),
            {"label": "实际驾驶经验", "kind": "other", "sections": ["work", "project"]},
        ]
        rules = [
            {
                "requirement_id": str(n),
                "tier": tier,
                "label": row["label"],
                "check": row.get("check"),
                "points": points,
            }
            for n, (row, tier, points) in enumerate(
                zip(
                    definitions,
                    ["core"] * 3 + ["preferred", "tag"],
                    [35, 20, 15, 20, 10],
                    strict=True,
                )
            )
        ]
        plan = {"checks": rules, "key_groups": {"1": ["0"]}}
        policy = {
            "items": rules,
            "match_points": 70,
            "preferred_points": 20,
            "bonus_points": 10,
        }

        def result(first, more):
            person = records(
                "本人负责婴幼儿配方奶粉渠道销售，"
                + first
                + "。本人负责与上述经销商商务谈判并完成签约。维护母婴门店。"
                + more,
                "团队负责拓客，本人只整理合同，由司机开车送货。持有C1驾驶证。",
            )
            findings = {
                str(n): evaluate(person, row) for n, row in enumerate(definitions)
            }
            verdict = decision.decide(plan, findings)
            detail = parallel_funnel.score_detail(policy, verdict, "confirmed")
            return verdict["status"], detail["total"], detail["pending_points"]

        driver = "本人驾驶车辆拜访客户。"
        self.assertEqual(result("独立开发区域新经销商", ""), ("eligible", 75, 25))
        self.assertEqual(result("独立开发区域新经销商", driver), ("eligible", 85, 15))
        all_more = driver + "本人负责跟进母婴门店回款。"
        self.assertEqual(result("独立开发区域新经销商", all_more), ("eligible", 100, 0))
        self.assertEqual(result("仅协助团队整理合同", all_more), ("review", 65, 35))

    def test_modifier_is_not_an_additional_responsibility(self):
        for heading in (
            "标注规范",
            "标注标准及质量要求",
            "完整记录调解全过程",
            "服务质量要求",
            "标注标准及质量要求，按时完成阶段性考核与测试",
        ):
            self.assertIsNone(prefill(heading), heading)
        for label, verb, target in (
            ("负责销售团队管理工作", "管理", "销售团队"),
            ("负责所在项目的销售物业日常管理工作", "管理", "销售物业"),
            ("负责原料、成品出入库验收", "验收", "出入库"),
            ("整理销售数据", "整理", "销售数据"),
            ("负责销售数据分析", "分析", "销售数据"),
            ("负责制定标注规范", "制定", "标注规范"),
            ("定制专项调解方案", "定制", "专项调解方案"),
            ("正式参与平台视频内容标注⼯作", "标注", "平台视频内容"),
        ):
            spec = prefill(label)
            self.assertIsNotNone(spec, label)
            self.assertEqual(
                [(r["action"], r["objects"]) for r in spec["actions"]],
                [(verb, [target])],
                label,
            )
        manager = records("负责销售团队管理工作")
        self.assertEqual(
            evaluate(manager, item(prefill("管理销售团队")))["state"], "supported"
        )
        self.assertEqual(
            evaluate(manager, item(prefill("销售产品")))["state"], "unknown"
        )
        self.assertEqual(
            evaluate(records("团队负责销售产品"), item(prefill("销售产品")))["state"],
            "unknown",
        )

    def test_partial_local_and_global_negatives(self):
        rule = item(self.first)
        strong = "本人独立开发新经销商。"
        weak = "本人协助开发新经销商。"
        never = "本人从未独立开发新经销商。"
        local = "在该公司未独立开发新经销商。"
        for paragraphs, status in [
            ((strong, weak), "supported"),
            ((weak,), "unknown"),
            ((never,), "gap"),
            ((local,), "unknown"),
            ((local, strong), "supported"),
            ((never, strong), "conflict"),
            (("团队独立开发新经销商。",), "unknown"),
            (("本人计划独立开发新经销商。",), "unknown"),
            (("本人独立开发新产品及维护新经销商。",), "unknown"),
            (("本人独立开发新经销商培训课程。",), "unknown"),
            (("本人独立开发新经销商。", "同事从未开发新经销商。"), "supported"),
        ]:
            with self.subTest(paragraphs=paragraphs):
                verdict = evaluate(records(*paragraphs), rule)
                self.assertEqual(verdict["state"], status)
                if status == "conflict":
                    self.assertEqual(len(verdict["evidence_refs"]), 2)

    def test_event_record_scope_isolation_and_section(self):
        first, second = "本人负责商务谈判。", "本人完成签约。"
        self.assertEqual(
            evaluate(records(first, second), item(self.second, scope="record"))[
                "state"
            ],
            "unknown",
        )
        self.assertEqual(
            evaluate(records(first + second), item(self.second))["state"], "unknown"
        )
        self.assertEqual(
            evaluate(records(first + second), item(self.second, scope="record"))[
                "state"
            ],
            "supported",
        )
        self.assertEqual(
            evaluate(records(first), item(self.second, operator="any"))["state"],
            "supported",
        )
        self.assertEqual(
            evaluate(
                records("本人负责商务谈判并完成签约。"),
                item(self.second) | {"sections": ["project"]},
            )["state"],
            "unknown",
        )
        self.assertEqual(
            evaluate(records("本人负责商务谈判并计划完成签约。"), item(self.second))[
                "state"
            ],
            "unknown",
        )

    def test_timing_precision_and_month_deduplication(self):
        work = "任职期间一直独立开发新经销商。"
        profile = records(work, work)
        self.assertEqual(
            evaluate(profile, item(self.first, min_months=6))["state"], "supported"
        )
        self.assertEqual(
            evaluate(profile, item(self.first, min_months=7))["state"], "unknown"
        )
        self.assertEqual(
            evaluate(profile, item(self.first, recency_months=6))["state"], "unknown"
        )
        precise = records("2026年11月本人独立开发新经销商。")
        precise["experiences"][0]["end_date"] = "2026-12-01"
        self.assertEqual(
            evaluate(precise, item(self.first, recency_months=2))["state"], "supported"
        )
        old = records("2025年11月本人独立开发新经销商。")
        self.assertEqual(
            evaluate(old, item(self.first, recency_months=12))["state"], "unknown"
        )
        self.assertEqual(
            evaluate(precise, item(self.first, min_months=2))["state"], "unknown"
        )

    def test_coverage_is_not_a_negative_finding(self):
        for kind in (
            "limited",
            "missing_revision",
            "failed",
            "incomplete",
            "changed",
            "invalid_offset",
        ):
            person = records("独立开发新经销商。")
            if kind == "changed":
                person["resume_sources"][0]["revision"] += 1
            elif kind == "invalid_offset":
                person["experiences"][0]["events"][0]["end"] += 10
            else:
                person["evidence_coverage"]["project"][kind] = 1
            result = evaluate(person, item(self.first))
            self.assertEqual(
                (result["material"], result["state"]), ("incomplete", "unknown")
            )

    def test_keyword_alone_does_not_support_practice_or_independent_work(self):
        skill = {
            "kind": "tool",
            "label": "Spring Boot",
            "sections": ["work", "project", "skill"],
        }
        for text, state in [
            ("参加Spring Boot培训。", "unknown"),
            ("本人使用Spring Boot开发订单系统。", "supported"),
            ("负责组织Spring Boot培训。", "unknown"),
            ("技术栈：Spring Boot。", "unknown"),
        ]:
            person = records(text)
            person["evidence_coverage"]["skill"] = {"records": 0}
            self.assertEqual(evaluate(person, skill)["state"], state)
        sales = item(prefill("保险销售"))
        for text in (
            "本人负责统计保险销售数据。",
            "保险销售经理。",
            "负责监督保险销售。",
        ):
            self.assertEqual(evaluate(records(text), sales)["state"], "unknown")

    def test_two_critical_groups_need_a_supported_alternative_in_each_group(self):
        plan = {
            "checks": [{"requirement_id": key} for key in "abc"],
            "key_groups": {"1": ["a", "b"], "2": ["c"]},
        }
        strong = evaluate(records("独立开发新经销商。"), item(self.first))
        missing = evaluate(records("参与拓客。"), item(self.first))
        negative = evaluate(records("本人从未独立开发新经销商。"), item(self.first))
        for first, second, last, expected in [
            (negative, strong, strong, "eligible"),
            (strong, missing, negative, "mismatch"),
            (missing, negative, strong, "review"),
            (negative, negative, strong, "mismatch"),
        ]:
            status = decision.decide(plan, {"a": first, "b": second, "c": last})
            self.assertEqual(status["status"], expected)


class CapacityTests(TestCase):
    def test_supplement_budget_is_visible_on_portrait_and_matches_template(self):
        from app.services.job.portrait.condition_rules import recall_methods
        from app.services.recommendation import plan

        rows = [
            {
                "id": i,
                "tier": "preferred",
                "kind": "experience",
                "use_recall": True,
                "use_rank": True,
                "enabled": True,
                "label": f"开发第{i}类客户",
                "rule_spec": {
                    "sections": ["work"],
                    "experience_query": f"开发第{i}类客户",
                },
            }
            for i in range(1, 11)
        ]
        rows.insert(1, dict(rows[0], id=20))
        notices = plan.describe_condition_budget(rows, set(), None)
        self.assertEqual(len(notices), 8)
        self.assertIn("D2 经历语义", rows[2]["recall_methods"])
        self.assertNotIn("D2 经历语义", rows[3]["recall_methods"])
        self.assertIn("D2 上限 2 条", rows[3]["coverage_status"])
        self.assertIn("D1 指定章节原文", rows[8]["recall_methods"])
        self.assertIn("D1 上限 8 条", rows[9]["coverage_status"])
        self.assertEqual(rows[9]["recall_methods"], ["仅核实"])
        self.assertNotIn("经历语义", recall_methods(dict(rows[0], rule_spec=None))[0])

    def test_static_city_and_degree_do_not_invalidate_at_midnight(self):
        from app.services.recommendation.run_cache import time_sensitive

        def changes(kind, **props):
            return time_sensitive(
                {
                    "execution_plan": {
                        "condition_routes": [dict(kind=kind, use_gate=True, **props)]
                    }
                }
            )

        for kind in (
            "education",
            "gender_declaration",
            "expected_city",
            "current_city",
        ):
            self.assertFalse(changes(kind))
        self.assertTrue(changes("age_declaration"))
        self.assertTrue(
            changes("education", terms=[{"kind": "education"}, {"kind": "work_years"}])
        )
        self.assertTrue(changes("other", predicates=[{"path": "credentials"}]))
        self.assertTrue(changes("experience", check={"recency_months": 24}))

    def test_bounded_verification_reads_preserve_every_id(self):
        from app.services.recommendation.parallel_search import _verification_batches

        sizes = {1: 1000000, 2: 1097152, 3: 1, 4: 3000000, 5: 1}
        self.assertEqual(
            list(_verification_batches(range(1, 7), sizes)),
            [[1, 2], [3], [4], [5], [6]],
        )
        sizes = {k: 10 for k in range(103)}
        chunks = list(_verification_batches(sizes, sizes))
        self.assertEqual([len(part) for part in chunks], [50, 50, 3])
        self.assertEqual([key for group in chunks for key in group], list(sizes))
