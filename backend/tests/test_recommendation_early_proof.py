"""Only a complete, version-current negative may skip the exact verifier."""

import unittest
from dataclasses import replace
from datetime import date, timedelta
from decimal import Decimal
from unittest.mock import Mock

from app.services.recommendation.early_proof import GateCatalog, predicates
from app.services.recommendation.es_evidence import split_talent
from app.services.recommendation.es_gates import (
    gate_projection,
    reject_queries,
)
from app.services.recommendation.es_narrow import _necessary_occupation
from app.services.recommendation.job_fit import Criterion
from app.services.recommendation.occupational_index import (
    OCCUPATIONAL_INDEX_VERSION,
    _token,
    query_tokens,
)
from app.services.recommendation.rules import recommendation_criteria
from app.services.search.es_sync import _seed_incremental_catalog
from app.services.talent.search.documents import _FACTS
from tests.test_es_gates import strict_pass
from tests.test_es_plan_b import document

TODAY = date(2026, 12, 13)
LATER = TODAY + timedelta(days=1)


def token(rule, day=TODAY):
    (item,) = predicates([rule], day)
    return item[0]


class SharedProofTests(unittest.TestCase):
    def test_specialized_experience_cannot_generate_an_early_veto(self):
        rule = {
            "id": 1,
            "tier": "hard",
            "basis": "explicit",
            "kind": "experience",
            "label": "快消品经验",
        }
        header = {"title": "销售岗"}
        job = {
            "ready": True,
            "header": header,
            "requirements": [rule],
            "expansions": [],
            "query_tokens": query_tokens(header, []),
        }
        catalog = GateCatalog(TODAY)
        catalog.observe([job, {**job, "requirements": [dict(rule, id=90)]}])
        self.assertEqual(catalog.templates({}), [])
        talent = document(1)
        templates = catalog.templates(talent)
        self.assertEqual(templates, [])
        light, proof = split_talent(talent, TODAY, templates=templates)
        before, _ = split_talent(talent, TODAY)
        self.assertEqual(light["proof_key"], proof["proof_key"])
        self.assertEqual(light["proof_key"], before["proof_key"])
        for source in [rule, dict(rule, id=900)]:
            criteria = recommendation_criteria([source])
            self.assertEqual(criteria[0].tier, "preferred")
            self.assertFalse(criteria[0].required)
            self.assertFalse(list(reject_queries(criteria, TODAY)))
            self.assertEqual(light["gate_denials"], before["gate_denials"])

    def test_incremental_seed_bounded_once_and_optional(self):
        job = {
            "ready": True,
            "requirements": [
                {
                    "id": 1,
                    "kind": "skill",
                    "label": "Java",
                    "tier": "hard",
                    "basis": "explicit",
                }
            ],
            "expansions": [],
            "query_tokens": {"position": ["p"]},
        }
        store = Mock()
        search = store.client.options.return_value.search
        search.return_value = {"hits": {"hits": [{"_source": job}]}}
        catalog = GateCatalog(TODAY)
        _seed_incremental_catalog(store, catalog)
        _seed_incremental_catalog(store, catalog)
        search.assert_called_once()
        self.assertLessEqual(search.call_args.kwargs["size"], 128)
        self.assertEqual(catalog.templates({"position_tokens": ["p"]}), [])
        search.return_value = {"hits": {"hits": [{}]}}
        fresh = GateCatalog(TODAY)
        with self.assertLogs("app.services.search.es_sync", level="WARNING"):
            _seed_incremental_catalog(store, fresh)
        self.assertEqual(fresh.templates({"position_tokens": ["p"]}), [])

    def test_time_threshold_knowledge_and_identity(self):
        base = Criterion("销售", True, "销售", "role", requirement_id="1", term_id="2")
        self.assertEqual(
            token(base), token(replace(base, requirement_id="4", term_id="8"), LATER)
        )
        for rule in [
            replace(base, years=Decimal("1.5")),
            replace(base, recency_months=6),
            replace(base, kind="certificate"),
        ]:
            self.assertNotEqual(token(rule), token(rule, LATER))
        for rule in [
            replace(base, level=3),
            replace(base, ref="abc"),
            replace(base, expansions=(("kb", "NEAR", True),)),
        ]:
            self.assertNotEqual(token(base), token(rule))
        for rule in [
            replace(base, experience_group="one"),
            replace(base, required=False),
            replace(base, acceptance_options=((),)),
            replace(base, kind="candidate_stage"),
        ]:
            self.assertEqual(list(predicates([rule], TODAY)), [])
        self.assertEqual(
            list(predicates([base, replace(base, level=3)], TODAY)),
            list(predicates([base], TODAY)),
        )

    def test_skill_threshold_and_any_all_compatibility(self):
        raw = document(1)["facts"]
        raw["feature_groups"] = [
            {
                "key": "skill",
                "label": "技能",
                "items": [
                    {
                        "group_key": "skill",
                        "label": "Java",
                        "value": "Java",
                        "basis": "skill_declared",
                        "historical": False,
                        "fields": [
                            {"key": "level", "label": "熟练度", "value": "熟练"}
                        ],
                        "catalog_refs": [],
                        "evidence": [
                            {
                                "resume_id": "1",
                                "record_id": "1",
                                "source_type": "resume_skill",
                                "revision": 1,
                                "snippet": "熟练使用 Java",
                            }
                        ],
                    }
                ],
            }
        ]
        facts = _FACTS.validate_python(raw)
        skill = Criterion("Java", True, "Java", "skill", level=3)
        expert = replace(skill, level=4)
        other = replace(skill, text="Python", subject="Python")
        any_rule = Criterion(
            "Java 或 Python", True, "", "group", options=(skill, other), operator="any"
        )
        all_rule = replace(any_rule, operator="all")
        same = replace(any_rule, same_experience=True)
        self.assertNotEqual(token(any_rule), token(same))
        self.assertTrue(strict_pass(facts, skill, TODAY))
        self.assertFalse(strict_pass(facts, expert, TODAY))
        self.assertTrue(strict_pass(facts, any_rule, TODAY))
        self.assertFalse(strict_pass(facts, all_rule, TODAY))
        probes = [skill, expert, any_rule, all_rule, same]
        templates = [
            (token(r), replace(r, requirement_id=str(1000 + i)))
            for i, r in enumerate(probes)
        ]
        denied = gate_projection(facts, TODAY, templates=templates)["gate_denials"]
        for rule in probes:
            self.assertEqual(token(rule) in denied, not strict_pass(facts, rule, TODAY))
        self.assertNotIn(token(other), denied)


def occupational_doc(title):
    target = {
        "positions": [{"label": title}],
        "industries": [{"label": "银行"}],
        "work_content": [{"label": "客户投诉处理"}, {"label": "测试验收"}],
    }
    header = {"occupational_target": target}
    tokens = {k: sorted(v) for k, v in query_tokens(header, []).items()}
    return {
        "header": header,
        "query_tokens": tokens,
        "index_version": OCCUPATIONAL_INDEX_VERSION,
    }


class SpecialistProofTests(unittest.TestCase):
    def test_industry_only_not_sufficient_for_bank_or_specialist(self):
        original = {"match_all": {}}
        for title in ["综合维修工", "银行客诉客服", "Java开发"]:
            doc = occupational_doc(title)
            necessary = _necessary_occupation(doc, [], original)
            should = necessary["bool"]["should"]
            posting = {k: v for arm in should for k, v in arm.get("terms", {}).items()}
            self.assertNotIn("industry_tokens", posting)
            self.assertEqual(
                posting["position_tokens"], doc["query_tokens"]["position"]
            )
            self.assertIn(
                {
                    "bool": {
                        "must_not": [
                            {"term": {"index_version": OCCUPATIONAL_INDEX_VERSION}}
                        ]
                    }
                },
                should,
            )
            work = posting["work_content_tokens"]
            if title == "综合维修工":
                self.assertIn(_token("duty", "维修工单处理"), work)
                self.assertNotIn(_token("duty", "客户投诉处理"), work)
            if title == "银行客诉客服":
                self.assertEqual(work, doc["query_tokens"]["work_content"])
            self.assertEqual(
                _necessary_occupation(doc | {"index_version": 0}, [], original),
                original,
            )
        self.assertEqual(
            _necessary_occupation(occupational_doc("销售"), [], original), original
        )

    def test_condition_derived_position_retains_work_proofs(self):
        rule = Criterion(
            "综合维修工", True, "综合维修工", "role", facet_code="ROLE.POSITION"
        )
        doc = occupational_doc("综合维修工")
        necessary = _necessary_occupation(doc, [rule], {"match_all": {}})
        self.assertIn(
            {"terms": {"work_content_tokens": doc["query_tokens"]["work_content"]}},
            necessary["bool"]["should"],
        )
