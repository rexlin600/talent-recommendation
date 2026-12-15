import json
import unittest
from threading import Barrier
from unittest.mock import patch

import httpx
from sqlalchemy import create_engine

from app.core.config import Settings
from app.prompts.talent import read_prompt
from app.schemas.talent.occupational_facts import (
    ExperienceConfidenceCandidate,
    OccupationalFacts,
)
from app.services.talent.profile.assistance import ProfileAssistanceService
from app.services.talent.profile.facts import _semantic_signals
from app.services.talent.profile.semantics import (
    validate_experience_response,
    with_talent_semantics,
)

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


def same_resume_inputs():
    frozen = inputs()
    frozen["sources"] = frozen["sources"][:1]
    first_work = frozen["facts"][WORK][0]
    frozen["facts"] = {
        WORK: [
            first_work,
            {"resume_id": 1, "id": 11, "work_content": "负责采购需求核对。"},
            {"resume_id": 1, "id": 12, "work_content": "维护退款台账。"},
        ],
        PROJECT: [{"resume_id": 1, "id": 30, "project_content": "编制月度回款表。"}],
    }
    return frozen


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


def empty_experience_results(episodes):
    return [
        {"experienceRef": episode["experienceRef"], "candidates": []}
        for episode in episodes
    ]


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

    def test_groups_eligible_episodes_by_resume_in_parallel_and_checks_references(self):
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
        self.assertEqual(current["accepted"][0]["confidence"], 0.75)
        self.assertEqual(current["accepted"][0]["relevance"], 0.65)
        self.assertEqual(current["accepted"][0]["evidence"][0]["location"], "第 1 页")
        self.assertEqual(historical["status"], "partial")
        self.assertNotIn("accepted", historical)
        self.assertEqual(list(result.grounded), [f"1/{WORK}/10"])
        (observation,) = result.assistance.items
        self.assertEqual(observation.evidence[0].snippet, "整理结果供财务复核。")
        self.assertEqual(observation.evidence[0].revision, 5)

    def test_one_request_for_work_and_projects_with_independent_evidence(self):
        calls = []

        def provider(request):
            _, payload = request_content(request)
            episodes = payload["experiences"]
            rows = empty_experience_results(episodes)
            calls.append([row["experienceRef"] for row in rows])
            self.assertEqual({episode["sourceRef"] for episode in episodes}, {"s1"})
            self.assertEqual(
                [episode["kind"] for episode in episodes],
                ["work", "work", "work", "project"],
            )
            original = next(
                clip["id"]
                for clip in episodes[0]["evidence"]
                if clip["origin"] == "original"
            )
            observation = {
                "category": "responsibility",
                "evidenceId": original,
                "excerpt": "整理结果供财务复核。",
            }
            rows[0]["observations"] = [observation]
            rows[1]["observations"] = [observation]
            return response({"experiences": rows[::-1]})

        result = self.generate(same_resume_inputs(), provider)
        self.assertEqual(calls, [["x1", "x2", "x3", "x4"]])
        self.assertEqual(
            [episode["status"] for episode in result.semantics["experiences"].values()],
            ["completed", "partial", "completed", "completed"],
        )
        (observation,) = result.assistance.items
        self.assertEqual(observation.evidence[0].record_id, "10")

    def test_retries_only_missing_or_invalid_experiences_once(self):
        calls = []

        def provider(request):
            _, payload = request_content(request)
            rows = empty_experience_results(payload["experiences"])
            calls.append([row["experienceRef"] for row in rows])
            if len(calls) == 1:
                first, _missing, duplicate, invalid = rows
                return response(
                    {
                        "experiences": [
                            first,
                            duplicate,
                            duplicate,
                            invalid | {"candidates": None},
                            {"experienceRef": "unrequested", "candidates": []},
                            None,
                        ]
                    }
                )
            return response({"experiences": rows[:-1]})

        result = self.generate(same_resume_inputs(), provider)
        self.assertEqual(calls, [["x1", "x2", "x3", "x4"], ["x2", "x3", "x4"]])
        self.assertEqual(
            [episode["status"] for episode in result.semantics["experiences"].values()],
            ["completed", "completed", "completed", "unavailable"],
        )

    def test_splits_long_input_before_sending_it(self):
        frozen = same_resume_inputs()
        frozen["facts"][WORK][1]["work_content"] = "负责核对采购需求及编号。" * 34
        calls = []
        batch_limit = 1700

        def provider(request):
            _, payload = request_content(request)
            self.assertLessEqual(
                len(json.dumps(payload, ensure_ascii=False).encode("utf-8")),
                batch_limit,
            )
            rows = empty_experience_results(payload["experiences"])
            calls.append([row["experienceRef"] for row in rows])
            return response({"experiences": rows})

        with patch(
            "app.services.talent.profile.assistance._MAX_EXPERIENCE_BATCH_BYTES",
            batch_limit,
        ):
            result = self.generate(frozen, provider)
        self.assertGreater(len(calls), 1)
        self.assertCountEqual(
            [key for batch in calls for key in batch], ["x1", "x2", "x3", "x4"]
        )
        self.assertEqual(run_status(result)["experience"], "completed")

    def test_splits_truncated_or_oversized_batch_into_smaller_requests(self):
        failures = {
            "output_truncated": httpx.Response(
                200,
                json={
                    "choices": [{"message": {"content": ""}, "finish_reason": "length"}]
                },
            ),
            "input_too_long": httpx.Response(
                400,
                json={
                    "error": {"message": "Range of input length should be [1, 4096]"}
                },
            ),
            "request_too_large": httpx.Response(413),
        }

        def check_batches(error):
            calls = []

            def provider(request):
                _, payload = request_content(request)
                rows = empty_experience_results(payload["experiences"])
                calls.append([row["experienceRef"] for row in rows])
                if len(rows) > 2:
                    return error
                return response({"experiences": rows})

            result = self.generate(same_resume_inputs(), provider)
            self.assertEqual(
                calls, [["x1", "x2", "x3", "x4"], ["x1", "x2"], ["x3", "x4"]]
            )
            self.assertEqual(run_status(result)["experience"], "completed")

        for reason, error in failures.items():
            with self.subTest(reason=reason):
                check_batches(error)

    def test_skips_complete_archive_and_episodes_without_new_evidence(self):
        frozen = inputs()
        frozen["knowledge"]["archived_semantics"] = {f"1/{WORK}/10": []}
        frozen["facts"][WORK][0].update(
            work_content="负责日常工作。", original_evidence=[]
        )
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
                proposal("function", "stated_role", "工程师", "responsibilities")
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
            self.assertEqual(episode["missingCatalogs"], ["position", "skill"])
            original = next(
                clip["id"]
                for clip in episode["evidence"]
                if clip["origin"] == "original"
            )
            position = {
                "catalog": "position",
                "relation": "owned_role",
                "inferred": True,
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
            (candidate["catalog"], candidate["confidence"], candidate["inferred"]),
            ("position", 0.75, True),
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
            self.assertEqual(len(payload["experiences"]), 2)
            proposals = []
            for episode in payload["experiences"]:
                if episode["kind"] == "project":
                    catalog, relation, field = (
                        "industry",
                        "project_context",
                        "project_name",
                    )
                else:
                    self.assertEqual(episode["scope"], "current")
                    catalog, relation, field = (
                        "position",
                        "stated_role",
                        "position_title",
                    )
                self.assertEqual(episode["missingCatalogs"], [catalog])
                proof = next(
                    clip for clip in episode["evidence"] if clip["field"] == field
                )
                proposals.append(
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
                )
            return response({"experiences": proposals})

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

    def test_work_inference_requires_cited_actions_and_an_enabled_concept(self):
        frozen = inputs()
        current = frozen["facts"][WORK][0]
        current.update(
            company_id=12,
            company_name="示例零售公司",
            position_title="线上店铺运营专员",
            work_content="本人负责维护自营线上店铺商品页，并处理线上订单与退款。",
            original_evidence=[],
        )
        frozen["facts"][WORK] = [current]
        frozen["knowledge"]["company"] = {"12": {"main_business": "经营自营网店"}}

        def provider(request):
            _, payload = request_content(request)
            (episode,) = payload["experiences"]
            self.assertEqual(
                episode["inferenceCatalogs"], ["industry", "position", "skill"]
            )
            self.assertEqual(
                episode["companyDirectory"], {"mainBusiness": "经营自营网店"}
            )
            fields = {clip["field"]: clip["id"] for clip in episode["evidence"]}
            industry = {
                "catalog": "industry",
                "lookupTerm": "电子商务",
                "relation": "direct_business",
                "evidenceIds": [fields["work_content"], fields["position_title"]],
                "basis": "职位与实际维护店铺并处理订单一致",
                "inferred": True,
            }
            skill = {
                "catalog": "skill",
                "lookupTerm": "订单处理",
                "relation": "practiced_skill",
                "evidenceIds": [fields["work_content"]],
                "basis": "本人处理店铺订单及退款",
                "inferred": True,
                "confidence": 1,
                "relevance": 0.05,
                "skillKind": "METHOD",
                "usage": "resume_performed",
                "polarity": "positive",
            }
            return response(
                {
                    "experiences": [
                        {
                            "experienceRef": episode["experienceRef"],
                            "candidates": [
                                industry,
                                industry
                                | {
                                    "evidenceIds": [
                                        fields["company_name"],
                                        fields["position_title"],
                                    ]
                                },
                                industry | {"evidenceIds": [fields["work_content"]]},
                                skill,
                                skill | {"lookupTerm": "Excel", "skillKind": "TOOL"},
                                skill | {"lookupTerm": "商家退款复核"},
                            ],
                        }
                    ]
                }
            )

        catalogs = {
            "industry": {
                "HY000003": {
                    "concept_code": "HY000003",
                    "concept_name": "电子商务",
                    "aliases": [],
                }
            },
            "skill": {
                "JN000001": {
                    "concept_code": "JN000001",
                    "concept_name": "订单处理",
                    "skill_kind": "METHOD",
                    "aliases": [],
                }
            },
        }
        with patch(
            "app.services.resume.archive_semantics._eligible_entries",
            side_effect=lambda _connection, catalog, **_: catalogs[catalog],
        ):
            result = self.generate(frozen, provider)

        (work,) = result.semantics["experiences"].values()
        self.assertEqual(work["status"], "partial")
        self.assertEqual(
            [
                (
                    item["catalog"],
                    item["inferred"],
                    item["confidence"],
                    item.get("relevance"),
                )
                for item in work["accepted"]
            ],
            [("industry", True, 0.75, None), ("skill", True, 0.75, 0.75)],
        )
        self.assertEqual([item["status"] for item in work["unresolved"]], ["no_match"])
        self.assertEqual(result.assistance.items, [])
        enriched = with_talent_semantics(frozen, result.semantics)
        self.assertEqual(
            [
                signal["publish_status"]
                for signal, _ in _semantic_signals(enriched, result.semantics)
            ],
            ["context", "context"],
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
                    "evidenceIds": [evidence_id],
                    "basis": "本人负责的工作",
                }
                for term, evidence_id in (
                    ("开票校验", evidence),
                    ("交易对账", evidence),
                    ("订单迁移", "x99.e1"),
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

        self.assertEqual(run_status(result)["experience"], "partial")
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
            f"{resume}/{WORK}/{record}": [
                {
                    "catalog": "industry",
                    "name": "批发业",
                    "conceptCode": "HY000001",
                    "relation": "work_industry",
                },
                {
                    "catalog": "skill",
                    "name": "采购管理",
                    "conceptCode": "JN000001",
                    "relation": "practiced_skill",
                },
            ]
            for resume, record in ((1, 10), (2, 20))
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
        frozen = same_resume_inputs()
        calls = []

        def provider(request):
            calls.append(request)
            return httpx.Response(503)

        result = self.generate(frozen, provider)
        self.assertEqual(
            run_status(result),
            {"experience": "unavailable", "conflicts": "insufficient"},
        )
        self.assertEqual(len(calls), 1)
        self.assertEqual(result.assistance.items, [])
        self.assertIs(with_talent_semantics(frozen, result.semantics), frozen)

    def test_function_confidence_uses_directness_and_actor_from_cited_evidence(self):
        proof = {
            "x1.e1": {
                "field": "responsibilities",
                "quote": "本人负责数据核对。",
                "origin": "structured",
                "location": None,
            },
            "x1.e2": {
                "field": "work_content",
                "quote": "本人核对预约记录。",
                "origin": "original",
                "location": None,
            },
            "x1.e3": {
                "field": "work_achievements",
                "quote": "处理采购单据。本人参加了例会。",
                "origin": "structured",
                "location": None,
            },
            "x1.e4": {
                "field": "work_achievements",
                "quote": "本人核对供应商签收记录。",
                "origin": "original",
                "location": None,
            },
            "x1.e5": {
                "field": "work_achievements",
                "quote": "本人搭建库存可视化看板。",
                "origin": "original",
                "location": None,
            },
        }
        candidate = {
            "catalog": "function",
            "rawTerm": None,
            "lookupTerm": "数据核对",
            "relation": "owned_role",
            "basis": "核对业务数据",
        }
        output = {
            "experiences": [
                {
                    "experienceRef": "x1",
                    "candidates": [
                        candidate | {"evidenceIds": ["x1.e1"]},
                        candidate
                        | {
                            "evidenceIds": ["x1.e2"],
                            "confidence": 1,
                            "relevance": 0,
                        },
                        candidate
                        | {
                            "evidenceIds": ["x1.e3"],
                            "lookupTerm": "单据处理",
                            "basis": "处理采购单据",
                            "confidence": "无效分数",
                            "relevance": 1,
                        },
                        candidate
                        | {
                            "evidenceIds": ["x1.e2", "x1.e4"],
                            "evidenceTasks": [
                                {
                                    "evidenceId": "x1.e2",
                                    "action": "核对",
                                    "object": "预约记录",
                                },
                                {
                                    "evidenceId": "x1.e4",
                                    "action": "核对",
                                    "object": "供应商签收记录",
                                },
                            ],
                        },
                        candidate
                        | {
                            "evidenceIds": ["x1.e2", "x1.e5"],
                            "evidenceTasks": [
                                {
                                    "evidenceId": "x1.e2",
                                    "action": "核对",
                                    "object": "预约记录",
                                },
                                {
                                    "evidenceId": "x1.e5",
                                    "action": "搭建",
                                    "object": "库存可视化看板",
                                },
                            ],
                        },
                    ],
                }
            ]
        }
        validated = validate_experience_response(
            json.dumps(output),
            {"x1": {"input": {"kind": "work"}, "proof": proof}},
            safe_text=str.strip,
        )
        status, candidates, _ = validated["x1"]
        self.assertEqual(status, "completed")
        self.assertEqual(
            [(item["confidence"], item["relevance"]) for item in candidates],
            [(0.88, 0.65), (0.81, 0.65), (0.75, 0.65), (0.88, 0.65), (0.81, 0.65)],
        )

    def test_skill_confidence_requires_distinct_verified_tasks_for_corroboration(self):
        proof = {
            f"x1.e{index}": {
                "field": field,
                "quote": quote,
                "origin": origin,
                "location": None,
            }
            for index, (field, quote, origin) in enumerate(
                (
                    ("responsibilities", "本人使用 Excel 核对预约记录。", "original"),
                    (
                        "project_achievements",
                        "本人使用 Excel 汇总逾期预约并编制月报。",
                        "original",
                    ),
                    (
                        "responsibilities",
                        "本人使用 Excel 审核 120 条预约记录。",
                        "structured",
                    ),
                    ("project_content", "团队使用 Excel 制作值班表。", "original"),
                    ("project_content", "本人计划使用 Excel 制作值班表。", "original"),
                    (
                        "project_content",
                        "本人使用 Excel 整理这张清单，补全了缺失字段。",
                        "original",
                    ),
                    ("tech_stack", "Redis", "structured"),
                    ("project_content", "本人自述掌握 Power BI。", "original"),
                    ("project_content", "Power BI", "original"),
                    (
                        "project_content",
                        "本人熟悉 Excel 并用 Power BI 制作值班表。",
                        "original",
                    ),
                ),
                1,
            )
        }
        (
            primary,
            independent,
            restatement,
            team,
            plan,
            same_record,
            stack,
            report,
            bare,
            different_tool,
        ) = proof

        def task(evidence_id, action, target):
            return {"evidenceId": evidence_id, "action": action, "object": target}

        first_task = task(primary, "核对", "预约记录")
        second_task = task(independent, "汇总", "逾期预约")
        candidate = {
            "catalog": "skill",
            "rawTerm": "Excel",
            "lookupTerm": "Excel",
            "relation": "practiced_skill",
            "skillKind": "TOOL",
            "usage": "resume_performed",
            "polarity": "positive",
            "basis": "本人使用 Excel 核对预约记录",
            "confidence": 1,
            "relevance": "无效分数",
        }

        def proposal(evidence_ids, evidence_tasks):
            return candidate | {
                "evidenceIds": evidence_ids,
                "evidenceTasks": evidence_tasks,
            }

        def validate(draft):
            output = {"experiences": [{"experienceRef": "x1", "candidates": [draft]}]}
            validated = validate_experience_response(
                json.dumps(output),
                {"x1": {"input": {"kind": "project"}, "proof": proof}},
                safe_text=str.strip,
            )
            status, candidates, _ = validated["x1"]
            return status, candidates

        stack_candidate = candidate | {
            "rawTerm": "Redis",
            "lookupTerm": "Redis",
            "relation": "self_reported_skill",
            "usage": "resume_unspecified",
            "polarity": "unclear",
            "basis": "仅在技术栈中列名",
            "evidenceIds": [stack],
        }
        cases = (
            ("single task", proposal([primary], [first_task]), 0.88),
            (
                "independent tasks",
                proposal([primary, independent], [first_task, second_task]),
                0.94,
            ),
            (
                "quantified paraphrase",
                proposal(
                    [primary, restatement],
                    [first_task, task(restatement, "审核", "120 条预约记录")],
                ),
                0.88,
            ),
            (
                "team task",
                proposal([primary, team], [first_task, task(team, "制作", "值班表")]),
                0.88,
            ),
            (
                "refers to the same record",
                proposal(
                    [primary, same_record],
                    [first_task, task(same_record, "整理", "这张清单")],
                ),
                0.88,
            ),
            (
                "planned task",
                proposal([primary, plan], [first_task, task(plan, "制作", "值班表")]),
                0.88,
            ),
            (
                "task uses a different tool",
                proposal(
                    [primary, different_tool],
                    [first_task, task(different_tool, "制作", "值班表")],
                ),
                0.88,
            ),
            ("uncited task", proposal([primary], [first_task, second_task]), 0.88),
            (
                "invented object",
                proposal(
                    [primary, independent],
                    [first_task, task(independent, "编制", "年度采购清单")],
                ),
                0.88,
            ),
            ("stack only", stack_candidate, 0.75),
        )
        for name, draft, confidence in cases:
            with self.subTest(name=name):
                status, grounded = validate(draft)
                self.assertEqual(status, "completed")
                (item,) = grounded
                self.assertEqual(
                    (item["confidence"], item["relevance"]), (confidence, 0.65)
                )
                self.assertEqual(
                    item.get("status"),
                    "non_practical" if draft is stack_candidate else None,
                )

        self.assertEqual(
            validate(proposal([primary], []) | {"rawTerm": None}), ("partial", [])
        )

        for evidence_id in (report, bare):
            with self.subTest(quote=proof[evidence_id]["quote"]):
                draft = candidate | {
                    "rawTerm": "Power BI",
                    "lookupTerm": "Power BI",
                    "evidenceIds": [evidence_id],
                    "basis": "本人实际使用 Power BI",
                }
                _, grounded = validate(draft)
                self.assertFalse(any(not item.get("status") for item in grounded))

    def test_team_usage_does_not_become_personal_practice_at_any_model_score(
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
        diagnostics = history["diagnostics"]
        self.assertEqual(
            [item["status"] for item in diagnostics],
            ["non_practical", "non_practical"],
        )
        self.assertEqual(diagnostics[0]["confidence"], diagnostics[1]["confidence"])
        self.assertEqual([item["relevance"] for item in diagnostics], [0.65, 0.65])
        enriched = with_talent_semantics(frozen, result.semantics)
        self.assertEqual(
            enriched["knowledge"]["talent_nonpractice_terms"],
            {f"2/{WORK}/20": ["sql"]},
        )
