"""Compare PIT filter aggregations with the same uncapped, unpruned ES union."""

import os
import unittest
from datetime import date
from types import SimpleNamespace
from unittest.mock import patch
from urllib.parse import urlsplit
from uuid import uuid4

from elasticsearch.helpers import bulk

from app.core.config import Settings
from app.core.search.connection import create_elasticsearch
from app.exception.errors import BusinessError
from app.services.recommendation import es_live
from app.services.recommendation.es_evidence import (
    LIGHT_FIELDS,
    RANK_VERSION,
    decode_rank_input,
    split_talent,
)
from app.services.recommendation.es_rank import Checks
from app.services.recommendation.es_store import RecommendationStore
from app.services.recommendation.es_windows import FEEDBACK_MAPPING
from app.services.recommendation.funnel import FunnelCounts
from app.services.recommendation.occupational_index import (
    OCCUPATIONAL_INDEX_VERSION,
    PRACTICE_PREFIX,
    query_tokens,
)
from app.services.recommendation.rules import match_order
from app.services.search.es_sync import _mapping
from app.services.talent.search.documents import TALENT_MAPPING
from tests.test_city_policy import option
from tests.test_es_plan_b import document
from tests.test_recommendation_residence import facts


class RankEditionTests(unittest.TestCase):
    def test_unknown_packet_formats_fall_back_but_cross_edition_reads_are_rejected(
        self,
    ):
        light, _ = split_talent(document(1), date.today())
        for version in (None, RANK_VERSION - 1, RANK_VERSION + 1):
            p = light | {"rank_version": version, "rank_input": "not-a-packet"}
            self.assertIsNone(decode_rank_input(p))
            self.assertNotIn("rank_input", p)
        self.assertIsNone(decode_rank_input(light | {"rank_input": "not-a-packet"}))
        with self.assertRaises(BusinessError):
            decode_rank_input(light | {"proof_key": "different edition"})


def sales_job():
    header = {"title": "销售岗"}
    tokens = {k: sorted(v) for k, v in query_tokens(header, []).items()}
    tokens["industry"] = ["direct"]
    return {
        "job_id": 1,
        "header": header,
        "requirements": [
            {
                "id": 1,
                "kind": "current_location",
                "tier": "hard",
                "basis": "explicit",
                "label": "四川省/成都市",
                "concept_code": "510100",
                "facet_code": "BASIC.LOCATION",
            }
        ],
        "expansions": [],
        "query_tokens": tokens,
        "index_version": OCCUPATIONAL_INDEX_VERSION,
        "business_refs": ["sector"],
        "skill_refs": ["skill"],
        "skill_hint_refs": ["hint"],
        "practice_refs": ["practice"],
        "lexical_terms": ["销售"],
        "concepts": [],
        "boosts": {},
    }


@unittest.skipUnless(
    os.environ.get("RECOMMENDATION_ES_TEST") == "1", "Needs local Elasticsearch"
)
class NarrowPITTests(unittest.TestCase):
    def setUp(self):
        prefix = "test_narrow_" + uuid4().hex
        settings = Settings(
            recommendation_es_prefix=prefix,
            recommendation_vector_enabled=False,
            recommendation_funnel_enabled=True,
        )
        self.assertIn(
            urlsplit(settings.elasticsearch_url).hostname,
            {"localhost", "127.0.0.1", "::1"},
        )
        client = self.enterContext(create_elasticsearch(settings))
        self.enterContext(patch.object(es_live, "memo", Checks()))
        store = self.store = RecommendationStore(client, settings)
        for index, mapping in (
            (
                store.talents,
                _mapping(
                    TALENT_MAPPING,
                    practices={"type": "object", "enabled": False},
                    **LIGHT_FIELDS,
                ),
            ),
            (store.feedback, FEEDBACK_MAPPING),
        ):
            self.assertTrue(index.startswith(prefix + "_"))
            client.indices.create(
                index=index,
                mappings=mapping,
                settings={
                    "number_of_shards": 2 if index == store.talents else 1,
                    "number_of_replicas": 0,
                },
            )
            self.addCleanup(client.indices.delete, index=index)

    def test_filter_buckets_and_exact_results_match_unpruned_edition(self):
        store = self.store
        job = sales_job()
        work = next(
            token
            for token in job["query_tokens"]["work_content"]
            if not token.startswith(PRACTICE_PREFIX)
        )
        signals = {
            "signals": [{"label": "销售"}],
            "skills": ["skill"],
            "skill_hints": ["hint"],
            "practice_refs": ["practice"],
        }
        overlap = signals | {"business_refs": ["sector"], "industry_tokens": ["direct"]}
        actions = []

        def add(
            owner, title="销售岗", *, outside=False, legacy=False, duty=None, **extra
        ):
            doc = document(owner, title=title, duty=duty) | extra
            occupation = doc["facts"]["occupational_facts"]
            city = facts("深圳市", "440300") if outside else facts("成都市", "510100")
            occupation["current_location"] = (
                city.occupational_facts.current_location.model_dump(mode="json")
            )
            # Only a known conflict on BOTH fields can fail the city prefilter.
            if outside and not legacy:
                occupation["job_intent_options"] = [
                    option("420100").model_dump(mode="json")
                ]
            light, proof = split_talent(doc, None if legacy else store.today)
            if owner == 9:
                # Simulate an unreadable packet in a previously supported format.
                light.update(rank_version=RANK_VERSION - 1, rank_input="AQ==")
            if owner == 13:
                light.pop("rank_input")
            actions.append(
                {"_index": store.talents, "_id": f"0:{owner}", "_source": light | proof}
            )

        add(1, outside=True, duty="会员卡销售", **overlap)
        add(2, "前台", business_refs=["sector"])
        add(3, "前台", **signals)
        add(4, "前台", outside=True, **signals)  # both negatives, count hard only
        add(5, duty="会员卡销售", **overlap)
        add(6, "店员", duty="会员卡销售", **signals)
        add(7, "前台", legacy=True, skills=["skill"])
        add(8, legacy=True)
        add(9)
        add(10, "前台")  # no recall lane
        add(11, active=False, **overlap)
        add(12, legacy=True, outside=True)
        add(13)
        add(14, "前台", work_content_tokens=[work])  # false-positive posting
        add(15, "前台", index_version=OCCUPATIONAL_INDEX_VERSION - 1)
        bulk(store.client, actions, refresh=True)

        # Run the original union through full evidence, then run the real narrow
        # plan with filter aggregations and two PIT slices on the same editions.
        reference = FunnelCounts()
        # Verify all city decisions on the original evidence before comparing
        # them to the two early denials and one unverified city in the PIT plan.
        with patch.object(es_live, "residence_denials", return_value=()):
            expected = sorted(es_live.evaluate(store, job, reference), key=match_order)
        self.assertEqual(
            reference.hard_reason_details,
            {
                "四川省/成都市": {"city_both_mismatch": 2, "city_intent_unknown": 1},
            },
        )
        counts = FunnelCounts()
        matcher = es_live._Matcher(store, job)
        page = SimpleNamespace(page_no=1, page_size=20)
        with patch.object(es_live, "read_proofs", wraps=es_live.read_proofs) as reads:
            leaders = es_live._leaders(store, job, counts, page, matcher=matcher)
        fetched = [
            p["talent_id"] for call in reads.call_args_list for p in call.args[1]
        ]
        self.assertCountEqual(fetched, [7, 8, 9, 12, 13])
        self.assertEqual(
            (counts.early_hard_count, counts.early_occupation_count), (0, 2)
        )
        self.assertEqual(
            (counts.base, counts.hard_pass, counts.candidates), (14, 12, 11)
        )
        self.assertEqual(sum(counts.missed_signals.values()), 1)
        self.assertEqual(
            sum(counts.occupation_sources.values()), counts.occupation_rejected
        )
        self.assertEqual(sum(counts.hard_reasons.values()), counts.hard_rejected)
        self.assertEqual(counts.prefilter_first, {"工作城市": 2})
        self.assertEqual(
            counts.hard_reason_details, {"四川省/成都市": {"city_intent_unknown": 1}}
        )
        self.assertEqual(
            (counts.checked, counts.rank_input_count, counts.proof_count), (9, 4, 5)
        )
        self.assertEqual(
            counts.candidates,
            counts.hard_rejected + counts.occupation_rejected + counts.qualified,
        )
        self.assertEqual(
            counts.candidates,
            counts.checked + counts.early_hard_count + counts.early_occupation_count,
        )
        self.assertEqual(
            (counts.business, counts.direct_industry, counts.channels["industry"]),
            (2, 1, 2),
        )
        self.assertEqual(
            (counts.channels["lexical"], counts.practice_count, counts.skill_hint),
            (3, 3, 3),
        )
        self.assertEqual(
            counts.pre_channels,
            {
                "position": 6,
                "industry": 3,
                "work_content": 1,
                "practice": 5,
                "skill": 6,
                "skill_hint": 5,
            },
        )
        # Owners 1 and 4 now fail the same evidence predicate before union.
        self.assertEqual(reference.candidates - counts.candidates, 2)
        self.assertEqual(reference.supplemental - counts.supplemental, 1)
        self.assertEqual(reference.hard_rejected - counts.hard_rejected, 2)
        for name, lost in (
            ("position", 1),
            ("industry", 1),
            ("work_content", 0),
            ("lexical", 2),
            ("skill", 2),
        ):
            self.assertEqual(
                reference.channels.get(name, 0) - counts.channels.get(name, 0),
                lost,
                name,
            )
            self.assertEqual(
                reference.hard_channels.get(name, 0)
                - counts.hard_channels.get(name, 0),
                lost,
                name,
            )
        for field in (
            "occupation_channels",
            "occupation_sources",
            "missed_signals",
            "eligible_channels",
            "exclusive",
            "fallback",
            "supplemental_qualified",
            "practice_qualified",
            "occupation_rejected",
            "qualified",
        ):
            self.assertEqual(getattr(counts, field), getattr(reference, field), field)

        _, _, seats = leaders.selected(counts.qualified)
        es_live._complete_page(matcher, seats, counts)
        # Two current-edition cards reused their request-local verification.
        self.assertEqual(counts.proof_count, 5)
        self.assertEqual(
            [seat.proof.unpack(-seat.order[-2])["score_detail"] for seat in seats],
            [row["score_detail"] for row in expected],
        )
        self.assertCountEqual([r["talent_id"] for r in expected], [5, 6, 8, 9, 13])
        for seat, row in zip(seats, expected, strict=True):
            self.assertEqual(seat.pointer["talent_id"], row["talent_id"])
            self.assertEqual(seat.pointer["recall_channels"], row["recall_channels"])
            self.assertNotIn("rank_input", seat.pointer)
            if row["talent_id"] == 6:
                self.assertIn("lexical_proof", row["recall_channels"])
                self.assertEqual(seat.pointer["channels"], {"lexical", "skill"})
