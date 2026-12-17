"""Validate the ES candidate boundary against published conditions and real mappings."""

import os
import unittest
from dataclasses import replace
from datetime import date
from decimal import Decimal
from time import perf_counter
from types import SimpleNamespace
from unittest.mock import patch
from urllib.parse import urlsplit
from uuid import uuid4

from elasticsearch.helpers import bulk

from app.core.config import Settings
from app.core.search.connection import create_elasticsearch
from app.exception.errors import BusinessError
from app.services.job.portrait.declarations import DemographicRequirement
from app.services.recommendation import es_bitmaps, es_live
from app.services.recommendation.es_evidence import RANK_VERSION
from app.services.recommendation.es_gates import GATE_VERSION
from app.services.recommendation.es_store import RecommendationStore
from app.services.recommendation.es_windows import FEEDBACK_MAPPING
from app.services.recommendation.funnel import FunnelCounts
from app.services.recommendation.job_fit import Criterion
from app.services.recommendation.occupational_index import OCCUPATIONAL_INDEX_VERSION
from app.services.search.es_sync import _add_birth_bounds, _mapping
from app.services.talent.search import MAIN_PROPERTIES
from app.services.talent.search.documents import TALENT_MAPPING
from tests.test_compiled_serving import record

TODAY = date(2026, 6, 15)
AGE = Criterion(
    "18–35 岁",
    True,
    "年龄",
    "age_declaration",
    demographic=DemographicRequirement("age_declaration", min_age=18, max_age=35),
)
JOB = {
    "job_id": 8,
    "index_version": OCCUPATIONAL_INDEX_VERSION,
    "query_tokens": {
        "position": ["sales"],
        "industry": ["retail"],
        "work_content": ["visit"],
    },
    "lexical_terms": [],
    "boosts": {},
    "concepts": [],
    "skill_refs": [],
}


class FilterContracts(unittest.TestCase):
    def test_unrecalled_and_unverified_people_are_distinct_even_with_overlapping_channels(
        self,
    ):
        fields = [
            {},
            {"position_tokens": ["other"]},
            {"position_tokens": ["other"], "work_content_tokens": ["other"]},
            {
                "position_tokens": ["other"],
                "industry_tokens": ["other"],
                "work_content_tokens": ["other"],
            },
            {},
            {},
            {},
            {},
            {"position_tokens": ["sales"]},
            {"active": False},
            {"birth_year": 1970},
        ]
        hits = []
        for owner, values in enumerate(fields, 1):
            row = {
                "index_version": OCCUPATIONAL_INDEX_VERSION,
                "rank_version": RANK_VERSION,
            } | values
            _add_birth_bounds(row, TODAY)
            hits.append(record(owner, **row))
        store = SimpleNamespace(
            today=TODAY, settings=SimpleNamespace(recommendation_funnel_enabled=True)
        )
        votes = {"lexical": [5, 6, 7, 9], "vector": [7, 8]}
        counts = FunnelCounts()
        with (
            patch.object(es_live, "excluded_ids", return_value=[]),
            patch.object(es_live, "_extra", return_value=(votes, {})),
        ):
            plan = es_live._plan(store, JOB, [AGE], counts, True, None, optimize=True)
        page = es_bitmaps.Snapshot(hits).scan(plan)
        es_live._count_roster(page, counts)
        for hit in page["hits"]["hits"]:
            es_live._accepted(counts, es_live._pointer(hit, counts))
        self.assertEqual(
            (counts.base, counts.hard_pass, counts.candidates, counts.qualified),
            (10, 9, 5, 1),
        )
        self.assertEqual(
            counts.missed_signals,
            {
                "none": 1,
                "position": 1,
                "position+work_content": 1,
                "position+industry+work_content": 1,
            },
        )
        self.assertEqual(
            counts.occupation_sources, {"lexical": 2, "vector": 1, "lexical+vector": 1}
        )
        self.assertEqual(counts.occupation_channels, {"lexical": 3, "vector": 2})
        self.assertEqual(
            sum(counts.missed_signals.values()), counts.hard_pass - counts.candidates
        )
        self.assertEqual(
            sum(counts.occupation_sources.values()), counts.occupation_rejected
        )

    def test_prefilter_counts_the_same_roster_once_per_reason_and_once_overall(self):
        people = {
            # Both the basic and versioned gates deny the same person's degree.
            1: {"education_level": 1, "gate_denials": ["degree_3"], "birth_year": 1980},
            2: {"birth_year": 1980, "work_months": 1},
            3: {"gate_months": 1, "gate_regions": ["110000"]},
            4: {"gate_denials": ["residence"]},
            5: {"gate_version": GATE_VERSION - 1, "gate_denials": ["residence"]},
            6: {"education_level": 1, "active": False},
            7: {"education_level": 1},  # matched on this job
        }
        hits = []
        for owner, fields in people.items():
            row = {
                "gate_version": GATE_VERSION,
                "position_tokens": ["sales"],
            } | fields
            _add_birth_bounds(row, TODAY)
            hits.append(record(owner, **row))
        rules = [
            Criterion("现居深圳", True, "深圳", "current_location", ref="440300"),
            AGE,
            Criterion("本科及以上", True, "本科", "degree"),
            Criterion("五年以上", True, "工作经验", "years", years=Decimal(5)),
            Criterion("不接受实习生", True, "不接受实习生", "candidate_stage"),
        ]
        store = SimpleNamespace(
            today=TODAY, settings=SimpleNamespace(recommendation_funnel_enabled=True)
        )
        counts = FunnelCounts()
        with patch.object(es_live, "excluded_ids", return_value=[7]):
            plan = es_live._plan(store, JOB, rules, counts, False, None, optimize=True)
            store.settings.recommendation_funnel_enabled = False
            _, _, disabled = es_live._plan(
                store, JOB, rules, counts, False, None, optimize=True
            )
        self.assertNotIn("aggs", disabled["roster"]["aggs"]["base"])
        page = es_bitmaps.Snapshot(hits).scan(plan)
        es_live._count_roster(page, counts)
        self.assertEqual((counts.base, counts.hard_pass), (5, 1))
        self.assertEqual(counts.pre_channels["position"], 5)
        reasons = counts.result(perf_counter()).prefilter_reasons
        self.assertEqual(
            [(r.label, r.count, r.first_count) for r in reasons],
            [
                ("学历", 1, 1),
                ("年龄", 2, 1),
                ("工作年限", 2, 1),
                ("所在地", 2, 1),
                ("实习生", 0, 0),
            ],
        )
        self.assertEqual(
            sum(r.first_count for r in reasons), counts.base - counts.hard_pass
        )

    def test_preserve_ambiguous_and_optional_requirements_until_full_verification(self):
        lower = Criterion("至少一年", True, "总工龄", "years", years=Decimal(1))
        upper = replace(lower, text="不超过两年", years=Decimal(2), maximum=True)
        for rule in [
            replace(lower, options=(lower, upper), operator="any"),
            replace(lower, options=(lower, AGE), operator="all"),
            replace(lower, experience_group="g"),
            replace(lower, recency_months=18),
            replace(lower, same_experience=True),
            replace(upper, max_soft=True),
            replace(AGE, required=False),
            replace(AGE, text="不限"),
        ]:
            with self.subTest(rule=rule):
                query = es_live.filters(JOB, TODAY, [], criteria=[rule])
                self.assertEqual(query["hard"]["bool"]["must_not"], [])
        both = replace(lower, options=(lower, upper), operator="all")
        self.assertEqual(
            list(es_live._contradictions(both, TODAY)),
            [
                {
                    "bool": {
                        "filter": [{"range": {"work_months": {"lt": 12}}}],
                        "must_not": [
                            {"range": {"ongoing_confirmed_ym": {"lt": 202606}}}
                        ],
                    }
                },
                {"range": {"work_months": {"gt": 24}}},
            ],
        )

    def test_partial_results_cannot_be_presented_as_an_empty_pool(self):
        for issue in [
            {"error": {"type": "failure"}},
            {"timed_out": True},
            {"_shards": {"failed": 1}},
        ]:
            with self.subTest(issue=issue), self.assertRaises(BusinessError):
                es_live._checked(issue | {"hits": {"hits": []}})


@unittest.skipUnless(
    os.environ.get("RECOMMENDATION_ES_TEST") == "1", "Needs local Elasticsearch"
)
class LiveRecallTests(unittest.TestCase):
    def setUp(self):
        config = Settings(
            recommendation_es_prefix="test_rec_live_" + uuid4().hex,
            recommendation_vector_enabled=False,
            recommendation_funnel_enabled=True,
        )
        self.assertIn(
            urlsplit(config.elasticsearch_url).hostname,
            {"127.0.0.1", "localhost", "::1"},
        )
        es = self.enterContext(create_elasticsearch(config))
        store = self.store = RecommendationStore(es, config)
        store.today = TODAY
        for index, mapping in [
            (
                store.talents,
                _mapping(
                    TALENT_MAPPING,
                    **MAIN_PROPERTIES,
                    proof_key={"type": "keyword"},
                    born_from={"type": "date"},
                    born_to={"type": "date"},
                ),
            ),
            (store.feedback, FEEDBACK_MAPPING),
        ]:
            es.indices.create(
                index=index, mappings=mapping, settings={"number_of_replicas": 0}
            )
            self.addCleanup(es.indices.delete, index=index)

    def publish(self, people):
        actions = []
        for owner, fields in people.items():
            doc = {
                "talent_id": owner,
                "active": True,
                "profile_version": 1,
                "generation": 2,
                "proof_key": "current",
                "profile_id": 123,
                "index_version": OCCUPATIONAL_INDEX_VERSION,
            } | fields
            _add_birth_bounds(doc, TODAY)
            actions.append(
                {"_index": self.store.talents, "_id": f"{owner}", "_source": doc}
            )
        bulk(self.store.client, actions, refresh=True)

    def recall(self, job=JOB, rules=()):
        counts = FunnelCounts()
        items = es_live._documents(self.store, job, rules, counts, True)
        scores = {row["talent_id"]: score for row, score in items}
        self.assertEqual(counts.candidates, len(scores))
        return scores, counts

    def test_closed_age_range_and_imprecise_birth_dates(self):
        dates = [
            (2008, 6, 15),
            (2008, 6, 16),
            (1990, 6, 16),
            (1990, 6, 15),
            (2008, 6, None),
            (1990, None, None),
            (1990, 5, None),
            (2009, None, None),
            (None, None, None),
            (1980, 2, 31),
        ]
        self.publish(
            {
                owner: {
                    "position_tokens": ["sales"],
                    "birth_year": y,
                    "birth_month": m,
                    "birth_day": d,
                }
                for owner, (y, m, d) in enumerate(dates, 1)
            }
        )
        scores, counts = self.recall(rules=[AGE])
        self.assertEqual(set(scores), {1, 3, 5, 6, 9, 10})
        self.assertEqual((counts.base, counts.hard_pass), (10, 6))
        self.assertEqual(counts.prefilter_hits, {"年龄": 4})
        self.assertEqual(counts.prefilter_first, {"年龄": 4})

    def test_overlapping_prefilter_reasons_in_elasticsearch(self):
        self.publish(
            {
                1: {"education_level": 1, "birth_year": 1970},
                2: {"birth_year": 1970, "work_months": 3},
                3: {"work_months": 3},
                4: {"position_tokens": ["sales"]},
                5: {"work_months": 1, "active": False},
            }
        )
        scores, counts = self.recall(
            rules=[
                Criterion("一年以上", True, "工作经验", "years", years=Decimal(1)),
                AGE,
                Criterion("本科及以上", True, "本科", "degree"),
            ]
        )
        self.assertEqual(set(scores), {4})
        self.assertEqual((counts.base, counts.hard_pass), (4, 1))
        self.assertEqual(counts.prefilter_first, {"学历": 1, "年龄": 1, "工作年限": 1})
        self.assertEqual(counts.prefilter_hits, {"学历": 1, "年龄": 2, "工作年限": 2})

    def test_uncapped_postings_merged_once_across_pages_and_version_fallback(self):
        stale = OCCUPATIONAL_INDEX_VERSION - 1
        self.publish(
            {i: {"position_tokens": ["sales"]} for i in range(1, 131)}
            | {
                131: {"industry_tokens": ["retail"], "work_content_tokens": ["visit"]},
                132: {"work_content_tokens": ["visit"]},
                133: {"index_version": stale},
                134: {},
                135: {"active": False},
                136: {"next_recheck_on": TODAY.isoformat()},
                137: {"retention_until": "2020-01-01"},
            }
        )
        scores, counts = self.recall()
        self.assertEqual(set(scores), set(range(1, 134)))
        self.assertEqual(
            counts.channels, {"position": 130, "industry": 1, "work_content": 2}
        )
        self.assertEqual(counts.fallback, 1)
        for change in [{"index_version": stale}, {"query_tokens": None}]:
            scores, counts = self.recall(JOB | change)
            self.assertEqual(set(scores), set(range(1, 135)))
            self.assertEqual(counts.fallback, 134)

    def test_lexical_skill_and_verified_experience_votes(self):
        self.publish(
            {
                1: {"skills": ["crm"]},
                2: {"skills": ["crm"], "practiced_skills": ["crm"]},
                3: {"skills": ["crm", "erp"]},
                4: {"signals": [{"label": "渠道销售"}]},
                5: {
                    "experiences": [
                        {"activities": ["渠道销售"]},
                        {"activities": ["渠道销售"]},
                    ]
                },
                6: {},
                7: {},
                8: {},
                9: {"active": False, "experiences": [{"activities": ["渠道销售"]}]},
            }
        )
        scores, counts = self.recall(
            JOB
            | {
                "lexical_terms": ["销售"],
                "skill_refs": ["crm", "erp"],
            }
        )
        self.assertEqual(counts.channels, {"skill": 3, "lexical": 2})
        self.assertEqual(
            scores, {1: 1 / 23, 2: 1 / 22, 3: 1 / 21, 4: 1 / 21, 5: 1 / 22}
        )

    def test_full_supplemental_membership_across_pit_pages_including_score_tail(self):
        self.publish(
            {
                i: {
                    "signals": [{"label": "渠道销售"}],
                    "skills": ["crm"],
                    "skill_hints": ["待审"],
                }
                for i in range(1, 516)
            }
        )
        scores, counts = self.recall(
            JOB
            | {
                "lexical_terms": ["渠道销售"],
                "skill_refs": ["crm"],
                "skill_hint_refs": ["待审"],
            }
        )
        self.assertEqual(counts.channels, {"lexical": 515, "skill": 515})
        self.assertEqual(counts.skill_hint, 515)
        self.assertEqual(set(scores), set(range(1, 516)))
        self.assertEqual(scores[515], 0)
