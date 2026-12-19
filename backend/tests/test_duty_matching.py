"""Default duties should match local phrasing without inferring unrelated tasks."""

import json
from copy import deepcopy
from pathlib import Path
from unittest import TestCase
from unittest.mock import Mock, patch

from app.core.config import LOCAL_JOB_RULES, Settings
from app.core.vector.embedding import _encode
from app.core.vector.schema import VectorError, embedding_model
from app.services.job.portrait.duties import core_rows, prefill
from app.services.job.portrait.facts import prepare_portrait_inputs
from app.services.job.portrait.scoring import score_policy
from app.services.job.portrait.service import JobPortraitWorker
from app.services.job.portrait.workplace import address_only, workplace_choice
from app.services.recommendation import decision
from app.services.recommendation.parallel_queries import _activity
from app.services.talent.search.events import attach_events
from tests.test_rule_evidence import evaluate, item, records

STOCK = "负责原料、成品出入库验收"


def duties(label):
    return [{"duty_id": "7/job_duty/2/responsibilities/1", "text": label}]


def check(label):
    return next(core_rows(duties(label)))["check"]


class FrontlineDutiesTests(TestCase):
    def test_default_alternatives_are_scoped_to_the_vacancy_and_evidence(self):
        def primary(title, lines):
            policy = score_policy([], duties=[duties(lines)[0] | {"job_title": title}])
            self.assertEqual(policy["state"], "active")
            self.assertEqual(sum(i["points"] for i in policy["items"]), 100)
            return [
                i["label"]
                for i in policy["items"]
                if (i["check"] or {}).get("key_group")
            ]

        sales = "市场开发；开拓客户；客户拜访；负责销售数据分析"
        self.assertEqual(
            primary("销售代表", sales), ["市场开发", "开拓客户", "客户拜访"]
        )
        self.assertEqual(primary("销售经理", sales), ["市场开发"])
        self.assertEqual(
            primary("销售", "独立开发经销商；开拓市场"), ["独立开发经销商"]
        )
        self.assertEqual(
            primary("店员", "顾客接待；商品陈列；收银对账"),
            ["顾客接待", "商品陈列", "收银对账"],
        )
        self.assertEqual(primary("店员", "收银对账；顾客接待"), ["收银对账"])
        self.assertEqual(primary("带货主播", "直播带货；负责直播工作"), ["直播带货"])
        self.assertEqual(
            primary("主播", "月直播时长（按排期执行）；负责售后支持"),
            ["月直播时长（按排期执行）"],
        )
        self.assertFalse(
            any(
                r["check"]
                for r in core_rows(duties("提升销售额；完成销售目标；执行服务步骤"))
            )
        )

    def test_supported_actions_and_unrelated_work(self):
        for duty, positive, indirect in (
            (
                "顾客接待",
                ("顾客接待", "接待零售客户", "本人负责接待到店客户"),
                ("制定顾客接待流程", "协助顾客接待", "团队负责接待顾客"),
            ),
            (
                "销售货品",
                ("售卖商品", "负责商品销售"),
                ("负责商品销售数据分析", "负责商品销售系统"),
            ),
            (
                "解答顾客咨询",
                ("回答顾客问题", "解答顾客咨询"),
                ("负责统计顾客咨询", "本人解答顾客投诉"),
            ),
            (
                "推荐合适的产品",
                ("负责推荐商品",),
                ("负责开发商品推荐算法", "负责推荐产品系统"),
            ),
            (
                "开发渠道",
                ("负责销售渠道拓展", "主导拓展销售渠道"),
                (
                    "负责销售渠道拓展方案",
                    "负责开发商渠道",
                    "销售渠道拓展培训",
                    "负责开发渠道系统",
                    "协助渠道拓展",
                    "负责渠道管理工具开发",
                ),
            ),
            (
                "独立开发经销商",
                ("本人独立开拓经销商",),
                ("本人负责开发经销商", "负责渠道开拓"),
            ),
            (
                "负责直播工作",
                ("本人负责直播工作", "直播讲解", "出镜直播", "直播带货"),
                (
                    "负责直播间运营",
                    "负责直播平台",
                    "负责直播设备",
                    "负责直播工作安排",
                    "本人直播间选品",
                    "本人负责直播带货运营",
                    "协助主播直播",
                    "本人直播间跟播",
                ),
            ),
        ):
            rule = item(check(duty))
            for text in positive + indirect:
                with self.subTest(label=duty, text=text):
                    self.assertEqual(
                        evaluate(records(text), rule)["state"],
                        "supported" if text in positive else "unknown",
                    )

    def test_ownership_constraints_conflicts_and_scope(self):
        cashier = item(check("收银对账"))
        self.assertEqual(evaluate(records("收银，对账"), cashier)["state"], "supported")
        self.assertEqual(
            evaluate(records("负责收银", "负责对账"), cashier)["state"], "unknown"
        )
        self.assertEqual(
            evaluate(records("负责收银，负责开发对账系统"), cashier)["state"], "unknown"
        )
        host = item(check("负责直播工作"))
        denial = "本人从未负责直播"
        self.assertEqual(evaluate(records(denial), host)["state"], "gap")
        self.assertEqual(
            evaluate(records("本人负责直播工作", denial), host)["state"], "conflict"
        )
        # User-confirmed checks retain their literal vocabulary.
        literal = item({"actions": [{"action": "接待", "objects": ["顾客"]}]})
        self.assertEqual(
            evaluate(records("负责接待零售客户"), literal)["state"], "unknown"
        )


class SourceBoundMatchingTests(TestCase):
    def test_equivalents_appear_in_the_job_and_the_retrieval_query(self):
        action = check(STOCK)["actions"][0]
        self.assertEqual(action["objects"], ["出入库", "进出库"])
        baseline = {
            "key_actions": [action],
            "other_actions": [
                {"action": "管理", "objects": [f"产品{i}"]} for i in range(40)
            ],
            "business_codes": [],
            "business": [],
            "actions": ["验收"],
        }
        query = json.dumps(
            _activity(baseline)["nested"]["query"]["bool"]["must"], ensure_ascii=False
        )
        for phrase in ("出入库验收", "验收出入库", "进出库验收", "验收进出库"):
            self.assertIn(phrase, query)
        self.assertEqual(query.count('"match_phrase": {"experiences.activities"'), 32)

    def test_evidence_distinguishes_goods_from_software_and_paperwork(self):
        required = item(check(STOCK))
        for description in (
            "负责进出库系统验收",
            "负责出入库验收报告归档",
            "本人负责验收出入库系统",
            "负责进出库数据的验收记录",
            "本人接受过货物进出库验收培训",
            "负责验收入库货物",
            "本人未验收进出库货物",
            "1、未负责进出库验收",
            "出入库验收由同事负责",
            "团队负责出入库验收",
            "本人协助货物出入库验收",
            "熟悉进出库验收规范",
            "负责进出库登记，验收办公设备",
            "负责出入库系统测试并验收",
            "记录出入库验收结果",
            "本人负责开发出入库验收模块",
        ):
            self.assertEqual(
                evaluate(records(description), required)["state"],
                "unknown",
                description,
            )
        for description in (
            "负责进出库货物验收",
            "1、验收进出库的货物",
            "（2）验收出入库货品",
            "负责货物进出库的验收工作",
        ):
            result = evaluate(records(description), required)
            self.assertEqual(result["state"], "supported", description)
            self.assertIn("验收", result["reason"])
            self.assertIn(
                "进出库" if "进出库" in description else "出入库", result["reason"]
            )
        neg = "本人从未负责货物出入库的验收"
        self.assertEqual(evaluate(records(neg), required)["state"], "gap")
        self.assertEqual(
            evaluate(records("负责进出库验收", neg), required)["state"], "conflict"
        )

    def test_same_clause_is_shown_once_and_other_experiences_are_independent(self):
        clause = "负责货物进出库的验收工作"
        person = records(clause, clause)
        passage = person["evidence_passages"][0]
        raw = passage | {
            "source_ref": passage["scope_key"] + "/source_content",
            "passage_id": "original",
        }
        person["evidence_passages"].insert(0, raw)
        units = {u["scope_id"]: u for u in person["experiences"]}
        attach_events(units, person)
        result = evaluate(person, item(check(STOCK)))
        self.assertEqual(
            [r["passage_id"] for r in result["evidence_refs"]], ["w1", "w2"]
        )
        raw["text"] = "本人从未负责验收进出库货物"
        attach_events(units, person)
        self.assertEqual(evaluate(person, item(check(STOCK)))["state"], "conflict")
        raw["revision"] += 1
        attach_events(units, person)
        self.assertEqual(evaluate(person, item(check(STOCK)))["material"], "incomplete")

    def test_same_concept_only_with_the_configured_action(self):
        for jd, description in [
            ("及时处理客户投诉", "本人负责处理客诉"),
            ("定期核对库存台账", "本人负责库存台帐核对"),
            ("编制运维报告", "本人编制运行维护报告"),
        ]:
            self.assertEqual(
                evaluate(records(description), item(check(jd)))["state"],
                "supported",
                jd,
            )
        for jd, description in [
            ("处理好日常的保险客户投诉", "本人负责处理客诉"),
            ("编制运维报告", "本人负责整理运维报告"),
            ("核对库存台账", "本人负责录入库存台帐"),
        ]:
            self.assertEqual(
                evaluate(records(description), item(check(jd)))["state"], "unknown", jd
            )

    def test_shared_objects_and_purpose_phrases_do_not_create_spurious_matches(self):
        spec = check("负责客户档案的整理、完善")
        self.assertEqual(
            [(a["action"], a["objects"]) for a in spec["actions"]],
            [("整理", ["客户档案"]), ("完善", ["客户档案"])],
        )
        for text in ["负责整理并完善客户档案", "负责客户档案的整理、完善"]:
            self.assertEqual(
                evaluate(records(text), item(spec))["state"], "supported", text
            )
        for text in [
            "负责整理客户档案和完善月度报表",
            "负责整理报表和完善客户档案",
            "负责客户档案的整理",
        ]:
            self.assertEqual(
                evaluate(records(text), item(spec))["state"], "unknown", text
            )
        for jd, verb, obj in [
            ("确保设计落地", "落地", "设计"),
            ("编制详细报价清单", "编制", "报价清单"),
            ("处理好日常的保险客户投诉", "处理", "保险客户投诉"),
        ]:
            self.assertEqual(
                [(a["action"], a["objects"]) for a in check(jd)["actions"]],
                [(verb, [obj])],
            )
        self.assertIsNone(prefill("提升门店设计口碑"))
        self.assertIn(
            "及时处理客户投诉",
            [
                r["label"]
                for r in core_rows(duties("负责管理客户资料，及时处理客户投诉"))
            ],
        )

    def test_deleted_object_is_not_backfilled_in_custom_checks_or_verification(self):
        opts = {"duties": duties(STOCK)}
        first = score_policy([], **opts)
        entry = first["items"][0]
        key = entry["requirement_id"]
        explicit = deepcopy(entry["check"])
        explicit["actions"][0]["objects"] = ["出入库"]
        custom = score_policy(
            [], assignments={key: 100}, checks={key: explicit}, match_points=100, **opts
        )
        prior = custom | {"policy_version": 1, "policy_mode": "custom"}
        actual = score_policy([], prior, **opts)
        self.assertEqual(actual["items"][0]["check"], explicit)
        candidate = records("负责货物进出库的验收工作")
        plan = {"checks": actual["items"], "key_groups": {"1": [key]}}
        verdict = decision.decide(
            plan, {key: evaluate(candidate, item(actual["items"][0]["check"]))}
        )
        self.assertEqual(verdict["status"], "review")
        stale = score_policy([], prior | {"rules_version": "old"}, **opts)
        self.assertEqual(stale["state"], "pending")
        self.assertEqual(stale["items"][0]["check"], explicit)

    def test_software_and_research_do_not_establish_business_development(self):
        for obj in ("市场", "客户", "渠道"):
            spec = item(check(f"{obj}开发"))
            self.assertEqual(
                evaluate(records(f"本人负责{obj}开发"), spec)["state"], "supported"
            )
            for text in (
                f"开发{obj}关系管理平台",
                f"负责{obj}开发系统的测试",
                f"负责开发项目的{obj}调研工作",
                f"本人维护新开发{obj}的存量业务",
            ):
                self.assertEqual(
                    evaluate(records(text), spec)["state"], "unknown", text
                )

    def test_object_phrases_and_first_duties_keep_their_scope(self):
        for jd, verb, obj in [
            ("全面风险管理体系落地实施", "落地", "全面风险管理体系"),
            ("按客户管理制度完成客户路线拜访", "拜访", "客户路线"),
            ("出入库管理系统验收", "验收", "出入库管理系统"),
            ("负责门店日常运营管理", "运营", "门店"),
            ("受理客户升级投诉，规范录入工单", "受理", "客户升级投诉"),
        ]:
            self.assertEqual(
                [(a["action"], a["objects"]) for a in check(jd)["actions"]],
                [(verb, [obj])],
            )
        self.assertIsNone(prefill("费用管理模块"))
        self.assertEqual(
            evaluate(
                records("负责质量管理体系维护"), item(check("全面风险管理体系落地实施"))
            )["state"],
            "unknown",
        )

    def test_only_default_work_addresses_accept_either_city_source(self):
        source = {
            "kind": "current_location",
            "label": "杭州或金华",
            "evidence": [{"source_table": "job_work_address", "field": "work_city"}],
            "rule": {
                "operator": "any",
                "same_experience": False,
                "terms": [
                    {"kind": "current_location", "label": city}
                    for city in ["杭州", "金华"]
                ],
            },
        }
        self.assertTrue(address_only(source))
        choice = workplace_choice([source])
        self.assertEqual(
            {(t["kind"], t["label"]) for t in choice["rule"]["terms"]},
            {
                (k, c)
                for k in ("current_location", "expected_city")
                for c in ("杭州", "金华")
            },
        )
        self.assertTrue(address_only(source | {"rule": None}))
        for change in [
            {"adjustment": {"operation": "changed"}},
            {"rule": source["rule"] | {"operator": "all"}},
            {"rule": source["rule"] | {"same_experience": True}},
            {"kind": "expected_city"},
            {"evidence": source["evidence"] + [{"source_table": "job_qualification"}]},
            {"evidence": []},
        ]:
            self.assertFalse(address_only(source | change))


class LocalPublicationTests(TestCase):
    def test_local_job_rule_publication_does_not_call_an_external_client(self):
        settings = Settings(
            _env_file=None,
            job_portrait_model=LOCAL_JOB_RULES,
            job_portrait_model_enabled=True,
            dashscope_api_key=None,
        )
        self.assertTrue(settings.job_portrait_available)
        self.assertFalse(
            settings.model_copy(
                update={"job_portrait_model_enabled": False}
            ).job_portrait_available
        )
        self.assertFalse(
            settings.model_copy(
                update={"job_portrait_model": "remote"}
            ).job_portrait_available
        )
        prepared = prepare_portrait_inputs(
            {
                "title": "仓库主管",
                "responsibilities": STOCK,
                "qualification_text": "学历要求：大专及以上",
            },
            {},
            field_source_ids={"job_basic": 1, "job_duty": 2, "job_qualification": 3},
        )
        fake = Mock(side_effect=AssertionError("unexpected external inference"))
        rows = JobPortraitWorker(Mock(), settings, generate=fake)._infer(
            prepared, LOCAL_JOB_RULES, 0
        )
        self.assertTrue(any(r["kind"] == "education" for r in rows))
        fake.assert_not_called()

    def test_bad_local_vector_settings_fail_closed(self):
        remote = Settings(
            _env_file=None, dashscope_api_key=None, vector_local_bge_dir=None
        )
        local = remote.model_copy(
            update={"vector_local_bge_dir": Path(__file__) / "no-model"}
        )
        self.assertNotEqual(embedding_model(local), embedding_model(remote))
        self.assertEqual(
            embedding_model(local),
            embedding_model(
                local.model_copy(update={"dashscope_embedding_model": "another"})
            ),
        )
        with patch("app.core.vector.embedding.httpx.Client") as client:
            for dimension in (1024, 512):
                cfg = local.model_copy(
                    update={"dashscope_embedding_dimension": dimension}
                )
                with self.assertRaises(VectorError):
                    list(_encode(cfg, "job", ["工作内容"]))
            client.assert_not_called()
