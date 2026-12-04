import json
import unittest
from threading import Barrier
from unittest.mock import patch

import httpx
from sqlalchemy import create_engine

from app.core.config import Settings
from app.prompts.talent import read_prompt
from app.schemas.talent_occupational_facts import (
    ExperienceConfidenceCandidate,
    OccupationalFacts,
)
from app.services.talent.profile_assistance import ProfileAssistanceService
from app.services.talent.profile_semantics import with_talent_semantics

WORK = "resume_work_experience"
PROJECT = "resume_project_experience"


def inputs():
    return {
        "primary_resume_id": 1,
        "sources": [{"resume_id": 1, "revision": 5}, {"resume_id": 2, "revision": 3}],
        "knowledge": {},
        "facts": {
            WORK: [
                {
                    "resume_id": 1,
                    "id": 10,
                    "position_title": "工程师",
                    "work_content": "负责订单迁移的对账校验。联系电话：13500001111\n姓名：样例候选人",
                    "original_evidence": [
                        {
                            "field": "work_content",
                            "quote": "负责订单迁移的对账校验。整理结果供财务复核。",
                            "location": "第 1 页",
                        }
                    ],
                },
                {
                    "resume_id": 2,
                    "id": 20,
                    "position_title": "运维技术员",
                    "supplement_id": 99,
                    "work_content": "团队使用SQL进行核算。",
                },
                {
                    "resume_id": 2,
                    "id": 21,
                    "position_title": "未采纳记录",
                    "work_content": "这些职责未获采纳。",
                },
            ]
        },
    }


def occupation(*, covered=False):
    facts = OccupationalFacts.model_validate(
        {
            "experiences": [
                {
                    "kind": "work",
                    "source": {
                        "sourceType": WORK,
                        "resumeId": "1",
                        "recordId": "10",
                        "revision": 5,
                    },
                    "historical": False,
                    "industries": [],
                    "skills": [],
                    "industryCandidates": [
                        {
                            "conceptCode": "HY123456",
                            "name": "软件服务",
                            "confidence": 0.51,
                            "evidence": [
                                {
                                    "basis": "responsibility",
                                    "snippet": "订单迁移",
                                    "relationship": "customer_industry",
                                }
                            ],
                        }
                    ],
                }
            ],
            "industryDurations": [],
            "credentials": [],
            "jobIntentOptions": [],
        }
    )
    if covered:
        (current,) = facts.experiences
        current.position_candidates.append(
            ExperienceConfidenceCandidate.model_validate(
                {
                    "conceptCode": "ZW000001",
                    "name": "采购专员",
                    "confidence": 0.96,
                    "evidence": [
                        {"basis": "position_reference", "snippet": "采购专员"}
                    ],
                }
            )
        )
        history = current.model_copy(
            update={
                "source": current.source.model_copy(
                    update={
                        "resume_id": "2",
                        "record_id": "20",
                        "revision": 3,
                        "supplement_id": "99",
                    }
                ),
                "historical": True,
            }
        )
        facts.experiences.append(history)
    return facts


def request_content(request):
    system, user = json.loads(request.content)["messages"]
    return system["content"], json.loads(user["content"])


def response(payload):
    return httpx.Response(
        200, json={"choices": [{"message": {"content": json.dumps(payload)}}]}
    )


def run_status(result):
    return {run.task: run.status for run in result.assistance.runs}


class ProfileAssistanceTests(unittest.TestCase):
    def setUp(self):
        self.engine = create_engine("sqlite://")
        self.addCleanup(self.engine.dispose)

    def generate(self, frozen, provider, *, covered=False):
        settings = Settings(_env_file=None, dashscope_api_key="test-semantic")
        assistance = ProfileAssistanceService(
            settings, transport=httpx.MockTransport(provider)
        )
        return assistance.generate(frozen, occupation(covered=covered), self.engine)

    def test_runs_only_eligible_episodes_in_parallel_and_checks_every_reference(self):
        frozen = inputs()
        calls = []
        same_time = Barrier(2, timeout=5)

        def provider(request):
            self.assertNotIn(b"13500001111", request.content)
            prompt, payload = request_content(request)
            self.assertEqual(prompt, read_prompt("experience"))
            self.assertIn("json", prompt.casefold())
            (episode,) = payload["experiences"]
            calls.append(episode["scope"])
            same_time.wait()
            if episode["scope"] == "historical":
                return response(
                    {
                        "experiences": [
                            {
                                "experienceRef": episode["experienceRef"],
                                "candidates": [
                                    {
                                        "catalog": "function",
                                        "relation": "owned_role",
                                        "rawTerm": "对账校验",
                                        "lookupTerm": "交易对账",
                                        "evidenceIds": ["x1.e1"],
                                        "basis": "从另一份经历偷换证据",
                                        "relevance": 0.9,
                                        "confidence": 0.9,
                                    }
                                ],
                            }
                        ]
                    }
                )
            self.assertEqual(
                {item["origin"] for item in episode["evidence"]},
                {"original", "structured"},
            )
            self.assertEqual(
                episode["ruleCandidates"]["industry"][0]["conceptCode"], "HY123456"
            )
            original = next(
                item["id"]
                for item in episode["evidence"]
                if item["origin"] == "original"
            )
            return response(
                {
                    "experiences": [
                        {
                            "experienceRef": episode["experienceRef"],
                            "candidates": [
                                {
                                    "catalog": "function",
                                    "relation": "owned_role",
                                    "rawTerm": "对账校验",
                                    "lookupTerm": "交易对账",
                                    "evidenceIds": [original],
                                    "basis": "本人负责对账校验",
                                    "relevance": 0.9,
                                    "confidence": 0.91,
                                }
                            ],
                            "observations": [
                                {
                                    "category": "responsibility",
                                    "evidenceId": original,
                                    "excerpt": "整理结果供财务复核。",
                                },
                                {
                                    "category": "responsibility",
                                    "evidenceId": original,
                                    "excerpt": "负责订单迁移的对账校验。",
                                },
                            ],
                        }
                    ]
                }
            )

        entries = {
            "ZN000001": {
                "concept_code": "ZN000001",
                "concept_name": "交易对账",
                "aliases": [],
            }
        }
        with patch(
            "app.services.resume.archive_semantics._eligible_entries",
            return_value=entries,
        ):
            result = self.generate(frozen, provider)
        current, historical = result.semantics["experiences"].values()
        self.assertCountEqual(calls, ["current", "historical"])
        self.assertEqual(
            run_status(result), {"experience": "partial", "conflicts": "insufficient"}
        )
        self.assertEqual(current["accepted"][0]["confidence"], 0.91)
        self.assertEqual(current["accepted"][0]["evidence"][0]["location"], "第 1 页")
        self.assertEqual(historical["status"], "partial")
        self.assertNotIn("accepted", historical)
        self.assertEqual(list(result.grounded), [f"1/{WORK}/10"])
        (observation,) = result.assistance.items
        self.assertEqual(observation.evidence[0].snippet, "整理结果供财务复核。")
        self.assertEqual(observation.evidence[0].revision, 5)

    def test_skips_complete_archive_and_episodes_without_new_evidence(self):
        frozen = inputs()
        frozen["knowledge"]["archived_semantics"] = {f"1/{WORK}/10": []}
        del frozen["facts"][WORK][1]["work_content"]
        result = self.generate(
            frozen, lambda _: self.fail("调用了无待推理证据的模型"), covered=True
        )
        self.assertEqual(
            run_status(result),
            {"experience": "insufficient", "conflicts": "insufficient"},
        )
        self.assertIs(with_talent_semantics(frozen, result.semantics), frozen)

    def test_industry_and_position_confidence_uses_relationship_and_evidence(self):
        frozen = inputs()
        current, historical, _ = frozen["facts"][WORK]
        del historical["work_content"]
        del historical["position_title"]
        current.update(
            company_name="零售公司",
            responsibilities="负责电子商务业务运营。",
            work_content="服务于零售客户。团队负责市场推广。未担任市场经理。",
            work_achievements="负责电子商务业务扩展并取得成果。",
            original_evidence=[],
        )

        def provider(request):
            _, payload = request_content(request)
            (episode,) = payload["experiences"]
            self.assertEqual(
                episode["ruleCandidates"]["industry"][0]["confidence"], 0.51
            )
            proof = {clip["field"]: clip["id"] for clip in episode["evidence"]}

            def proposal(catalog, relation, term, *fields):
                return {
                    "catalog": catalog,
                    "relation": relation,
                    "rawTerm": term,
                    "lookupTerm": term,
                    "evidenceIds": [proof[field] for field in fields],
                    "basis": "当前经历的原文",
                }

            candidates = [
                proposal(
                    "industry",
                    "direct_business",
                    "电子商务",
                    "work_achievements",
                ),
                proposal(
                    "industry",
                    "direct_business",
                    "电子商务",
                    "responsibilities",
                ),
                proposal("industry", "customer_industry", "零售", "work_content")
                | {"relevance": 0.01, "confidence": "invalid legacy score"},
                proposal("position", "stated_role", "工程师", "position_title"),
                proposal("industry", "employer_industry", "零售", "company_name"),
                proposal("industry", "direct_business", "零售", "work_content"),
                proposal("position", "owned_role", "市场推广", "work_content"),
                proposal("position", "stated_role", "市场经理", "work_content"),
                proposal("function", "stated_role", "工程师", "position_title")
                | {"confidence": 0.9},
            ]
            return response(
                {
                    "experiences": [
                        {
                            "experienceRef": episode["experienceRef"],
                            "candidates": candidates,
                        }
                    ]
                }
            )

        entries = {
            "industry": {
                "HY000001": {
                    "concept_code": "HY000001",
                    "concept_name": "电子商务",
                    "aliases": [],
                },
                "HY000002": {
                    "concept_code": "HY000002",
                    "concept_name": "零售",
                    "aliases": [],
                },
            },
            "position": {
                "ZW000001": {
                    "concept_code": "ZW000001",
                    "concept_name": "工程师",
                    "aliases": [],
                },
            },
        }
        with patch(
            "app.services.resume.archive_semantics._eligible_entries",
            side_effect=lambda _conn, catalog, **_: entries[catalog],
        ):
            result = self.generate(frozen, provider)

        (current_result,) = result.semantics["experiences"].values()
        self.assertEqual(current_result["status"], "partial")
        self.assertEqual(
            {
                item["relation"]: item["confidence"]
                for item in current_result["accepted"]
            },
            {"direct_business": 0.90, "customer_industry": 0.78, "stated_role": 0.96},
        )
        grounded = result.grounded[f"1/{WORK}/10"]
        self.assertTrue(all("relevance" not in item for item in grounded))
        direct_business = [
            item for item in grounded if item["relation"] == "direct_business"
        ]
        self.assertEqual([item["confidence"] for item in direct_business], [0.90, 0.90])
        self.assertEqual(direct_business[0]["evidence"], direct_business[1]["evidence"])

    def test_complete_archive_only_sends_and_accepts_the_missing_catalog(self):
        frozen = inputs()
        frozen["knowledge"]["archived_semantics"] = {
            f"1/{WORK}/10": [
                {
                    "catalog": "industry",
                    "name": "软件服务",
                    "conceptCode": "HY123456",
                    "relation": "work_industry",
                }
            ]
        }
        frozen["facts"][WORK][0]["responsibilities"] = "负责维护办公用品库存。"
        del frozen["facts"][WORK][1]["work_content"]
        del frozen["facts"][WORK][1]["position_title"]

        def provider(request):
            _, payload = request_content(request)
            (episode,) = payload["experiences"]
            self.assertEqual(episode["missingCatalogs"], ["position"])
            original = next(
                clip["id"]
                for clip in episode["evidence"]
                if clip["origin"] == "original"
            )
            position = {
                "catalog": "position",
                "relation": "owned_role",
                "lookupTerm": "交易对账专员",
                "evidenceIds": [original],
                "basis": "本人负责对账校验",
                "confidence": 0.99,
            }
            return response(
                {
                    "experiences": [
                        {
                            "experienceRef": episode["experienceRef"],
                            "candidates": [
                                position,
                                position | {"catalog": "function", "relevance": 0.99},
                            ],
                            "observations": [
                                {
                                    "category": "responsibility",
                                    "evidenceId": original,
                                    "excerpt": "整理结果供财务复核。",
                                }
                            ],
                        }
                    ]
                }
            )

        entries = {
            "ZW000001": {
                "concept_code": "ZW000001",
                "concept_name": "交易对账专员",
                "aliases": [],
            },
        }
        with patch(
            "app.services.resume.archive_semantics._eligible_entries",
            return_value=entries,
        ):
            result = self.generate(frozen, provider)
        (candidate,) = result.semantics["experiences"][f"1/{WORK}/10"]["accepted"]
        self.assertEqual(
            (candidate["catalog"], candidate["confidence"]), ("position", 0.86)
        )
        self.assertEqual(result.assistance.items, [])

    def test_structured_fields_only_open_the_missing_supported_catalog(self):
        frozen = inputs()
        current, historical, _ = frozen["facts"][WORK]
        current["position_title"] = "生产计划专员"
        del current["work_content"]
        del current["original_evidence"]
        del historical["work_content"]
        del historical["position_title"]
        historical["company_name"] = "只有公司名称的经历"
        frozen["facts"][PROJECT] = [
            {"resume_id": 1, "id": 30, "project_name": "电子商务"}
        ]
        frozen["knowledge"]["archived_semantics"] = {f"1/{PROJECT}/30": []}

        def provider(request):
            _, payload = request_content(request)
            (episode,) = payload["experiences"]
            if episode["kind"] == "project":
                catalog, relation, field = "industry", "project_context", "project_name"
            else:
                self.assertEqual(episode["scope"], "current")
                catalog, relation, field = "position", "stated_role", "position_title"
            self.assertEqual(episode["missingCatalogs"], [catalog])
            proof = next(clip for clip in episode["evidence"] if clip["field"] == field)
            return response(
                {
                    "experiences": [
                        {
                            "experienceRef": episode["experienceRef"],
                            "candidates": [
                                {
                                    "catalog": catalog,
                                    "relation": relation,
                                    "lookupTerm": proof["quote"],
                                    "evidenceIds": [proof["id"]],
                                    "basis": "结构化原字段",
                                }
                            ],
                        }
                    ]
                }
            )

        entries = {
            "industry": {
                "HY000001": {
                    "concept_code": "HY000001",
                    "concept_name": "电子商务",
                    "aliases": [],
                }
            },
            "position": {
                "ZW000001": {
                    "concept_code": "ZW000001",
                    "concept_name": "生产计划专员",
                    "aliases": [],
                }
            },
        }
        with patch(
            "app.services.resume.archive_semantics._eligible_entries",
            side_effect=lambda _conn, catalog, **_: entries[catalog],
        ):
            result = self.generate(frozen, provider)
        self.assertEqual(
            {
                ref: [(item["catalog"], item["confidence"]) for item in row["accepted"]]
                for ref, row in result.semantics["experiences"].items()
            },
            {
                f"1/{WORK}/10": [("position", 0.96)],
                f"1/{PROJECT}/30": [("industry", 0.85)],
            },
        )

    def test_surfaces_unresolved_catalog_terms_with_evidence_for_manual_review(self):
        frozen = inputs()
        quote = "负责订单迁移、交易对账和开票校验。"
        row = frozen["facts"][WORK][0] | {
            "work_content": quote,
            "original_evidence": [],
        }
        frozen["facts"][WORK] = [row]

        def provider(request):
            _, payload = request_content(request)
            (episode,) = payload["experiences"]
            evidence = next(
                clip["id"] for clip in episode["evidence"] if clip["quote"] == quote
            )
            candidates = [
                {
                    "catalog": "function",
                    "rawTerm": term,
                    "lookupTerm": term,
                    "relation": "owned_role",
                    "evidenceIds": [evidence],
                    "basis": "本人负责的工作",
                    "relevance": 0.95,
                    "confidence": confidence,
                }
                for term, confidence in (
                    ("开票校验", 0.9),
                    ("交易对账", 0.9),
                    ("订单迁移", 0.5),
                )
            ]
            return response(
                {
                    "experiences": [
                        {
                            "experienceRef": episode["experienceRef"],
                            "candidates": candidates,
                        }
                    ]
                }
            )

        entries = {
            code: {"concept_code": code, "concept_name": "交易对账", "aliases": []}
            for code in ("ZN000001", "ZN000002")
        }
        with patch(
            "app.services.resume.archive_semantics._eligible_entries",
            return_value=entries,
        ):
            result = self.generate(frozen, provider)

        self.assertEqual(run_status(result)["experience"], "completed")
        self.assertIs(with_talent_semantics(frozen, result.semantics), frozen)
        missing, ambiguous = result.assistance.items
        self.assertIn("开票校验", missing.title)
        self.assertIn("暂无对应的启用词条", missing.detail)
        self.assertIn("交易对账", ambiguous.title)
        self.assertIn("多个有效词条", ambiguous.detail)
        for item in (missing, ambiguous):
            self.assertEqual(item.category, "catalog_mapping")
            (evidence,) = item.evidence
            self.assertEqual((evidence.record_id, evidence.revision), ("10", 5))
            self.assertEqual(evidence.snippet, quote)

    def test_conflict_request_only_compares_two_sources_of_the_same_anchored_event(
        self,
    ):
        frozen = inputs()
        left, right, _unused = frozen["facts"][WORK]
        shared = {
            "company_name": "示例公司",
            "position_title": "采购专员",
            "start_date": "2024-01-01",
            "start_precision": 2,
            "end_date": "2024-07-31",
            "end_precision": 3,
        }
        left.update(shared, work_content="职责仅为采购签署。")
        right.update(shared, work_content="仅处理售后，采购合同从不由本人签署。")
        frozen["knowledge"]["archived_semantics"] = {
            f"1/{WORK}/10": [],
            f"2/{WORK}/20": [],
        }
        calls = []

        def provider(request):
            prompt, payload = request_content(request)
            calls.append(prompt)
            (pair,) = payload["pairs"]
            ids = [item["id"] for item in pair["evidence"]]
            return response(
                {
                    "conflicts": [
                        {"pairRef": pair["pairRef"], "evidenceIds": ids},
                        {"pairRef": pair["pairRef"], "evidenceIds": [ids[0], "p9.e1"]},
                    ]
                }
            )

        result = self.generate(frozen, provider, covered=True)
        self.assertEqual(calls, [read_prompt("conflicts")])
        self.assertEqual(
            run_status(result), {"experience": "insufficient", "conflicts": "partial"}
        )
        (conflict,) = result.assistance.items
        self.assertEqual({ref.resume_id for ref in conflict.evidence}, {"1", "2"})
        right["start_date"] = "2023-05-01"
        self.assertEqual(
            run_status(
                self.generate(
                    frozen, lambda _: self.fail("不同事件被送去比对"), covered=True
                )
            )["conflicts"],
            "insufficient",
        )

    def test_provider_failure_leaves_rules_available(self):
        frozen = inputs()

        def provider(_):
            return httpx.Response(503)

        result = self.generate(frozen, provider)
        self.assertEqual(
            run_status(result),
            {"experience": "unavailable", "conflicts": "insufficient"},
        )
        self.assertEqual(result.assistance.items, [])
        self.assertIs(with_talent_semantics(frozen, result.semantics), frozen)

    def test_team_usage_does_not_become_personal_practice_or_override_weak_evidence(
        self,
    ):
        frozen = inputs()
        frozen["knowledge"]["archived_semantics"] = {f"1/{WORK}/10": []}
        del frozen["facts"][WORK][0]["work_content"]
        del frozen["facts"][WORK][0]["original_evidence"]
        del frozen["facts"][WORK][0]["position_title"]

        def provider(request):
            _, payload = request_content(request)
            (episode,) = payload["experiences"]
            proof = next(
                clip["id"]
                for clip in episode["evidence"]
                if clip["field"] == "work_content"
            )
            skill = {
                "catalog": "skill",
                "rawTerm": "SQL",
                "lookupTerm": "SQL",
                "relation": "practiced_skill",
                "evidenceIds": [proof],
                "basis": "本段仅描述团队使用",
                "relevance": 0.9,
                "confidence": 0.95,
                "skillKind": "TOOL",
                "usage": "resume_performed",
                "polarity": "positive",
            }
            return response(
                {
                    "experiences": [
                        {
                            "experienceRef": episode["experienceRef"],
                            "candidates": [skill, skill | {"confidence": 0.05}],
                        }
                    ]
                }
            )

        result = self.generate(frozen, provider)
        (history,) = result.semantics["experiences"].values()
        self.assertFalse(history["accepted"])
        self.assertEqual(
            [item["status"] for item in history["diagnostics"]],
            ["non_practical", "below_threshold"],
        )
        enriched = with_talent_semantics(frozen, result.semantics)
        self.assertEqual(
            enriched["knowledge"]["talent_nonpractice_terms"],
            {f"2/{WORK}/20": ["sql"]},
        )
