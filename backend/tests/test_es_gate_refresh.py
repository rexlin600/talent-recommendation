"""Gate-only daily refresh keeps the stored packet and respects ES editions."""

import os
import unittest
from datetime import date, timedelta
from decimal import Decimal
from unittest.mock import Mock, patch
from urllib.parse import urlsplit
from uuid import uuid4

from app.core.config import Settings
from app.core.search.connection import create_elasticsearch
from app.services.job.search.documents import JOB_MAPPING
from app.services.recommendation import es_gate_refresh
from app.services.recommendation.early_proof import (
    DATED,
    DAY_MARKER,
    GateCatalog,
    day_marker,
    predicates,
)
from app.services.recommendation.es_evidence import (
    LIGHT_FIELDS,
    decode_rank_input,
    split_talent,
)
from app.services.recommendation.es_store import RecommendationStore
from app.services.recommendation.job_fit import Criterion
from app.services.recommendation.occupational_index import query_tokens
from app.services.search.es_sync import _mapping
from app.services.talent.search.documents import TALENT_MAPPING
from tests.test_es_plan_b import document

DAY = date(2026, 10, 12)
NEXT = DAY + timedelta(days=1)


def job():
    header = {"title": "销售岗"}
    return {
        "job_id": 1,
        "header": header,
        "tenant_id": 0,
        "ready": True,
        "expansions": [],
        "query_tokens": {k: sorted(v) for k, v in query_tokens(header, []).items()},
        "requirements": [
            {"id": i, "tier": "hard", "basis": "explicit", "kind": k, "label": label}
            for i, (k, label) in enumerate(
                [("certificate", "健康证"), ("experience", "快消品经验")], 1
            )
        ],
    }


def catalog(day):
    result = GateCatalog(day)
    result.observe([job()])
    return result


def published(owner=1, day=DAY):
    source = document(owner) | {"source_key": "same"}
    return split_talent(source, day, templates=catalog(day).templates(source))[0]


def hit():
    source = published()
    packet = source.pop("rank_input")
    return {
        "_index": "test-physical",
        "_seq_no": 4,
        "_primary_term": 1,
        "_id": "1",
        "_source": source,
        "fields": {"rank_input": [packet]},
    }


class GateDayTests(unittest.TestCase):
    def test_fresh_build_equals_partial_refresh(self):
        previous = hit()
        tokens = previous["_source"]["gate_denials"]
        # A certificate and industry experience no longer supply daily vetoes.
        self.assertNotIn(DAY_MARKER, tokens)
        self.assertNotIn(day_marker(DAY), tokens)
        self.assertFalse(any(k.startswith(DATED) for k in tokens))
        action = es_gate_refresh._action(previous, catalog(NEXT))
        self.assertEqual(action["_index"], "test-physical")
        self.assertEqual(action["_if_seq_no"], 4)
        self.assertEqual(action["_if_primary_term"], 1)
        new = action["_source"]
        self.assertEqual(new, published(day=NEXT))
        self.assertNotIn(day_marker(NEXT), new["gate_denials"])
        self.assertEqual(new["rank_input"], previous["fields"]["rank_input"][0])
        self.assertEqual(decode_rank_input(new.copy())["proof_key"], new["proof_key"])

    def test_duration_boundary_within_one_calendar_month(self):
        source = document(1, title="销售")
        source["facts"]["occupational_facts"]["experiences"][0].update(
            start_date="2025-10-14", start_precision=3, ongoing=True
        )
        rule = Criterion(
            "销售至少1年",
            True,
            "销售",
            "role",
            years=Decimal(1),
            facet_code="ROLE.POSITION",
            requirement_id="1000",
        )
        token = next(predicates([rule], DAY))[0]
        light, _ = split_talent(source, DAY, templates=[(token, rule)])
        self.assertIn(token, light["gate_denials"])
        tomorrow = next(predicates([rule], NEXT))[0]
        self.assertNotIn(tomorrow, light["gate_denials"])
        dynamic = Mock(today=NEXT)
        dynamic.templates.return_value = [(tomorrow, rule)]
        packet = light.pop("rank_input")
        refreshed = es_gate_refresh._action(
            hit() | {"_source": light, "fields": {"rank_input": [packet]}}, dynamic
        )
        self.assertFalse(
            any(k.startswith(DATED) for k in refreshed["_source"]["gate_denials"])
        )

    def test_bad_packet_is_retryable_and_never_overwrites_edition(self):
        for bad in ["invalid", published(2)["rank_input"]]:
            store = Mock()
            store.client.search.side_effect = [
                {"hits": {"hits": [hit() | {"fields": {"rank_input": [bad]}}]}},
                {"hits": {"hits": [{"_source": job()}]}},
            ]
            with patch.object(es_gate_refresh, "streaming_bulk") as write:
                self.assertEqual(
                    es_gate_refresh.refresh_due(store, NEXT, 30)["es_gate_deferred"], 1
                )
                write.assert_not_called()

    def test_conflicted_write_retried_at_next_tick(self):
        store = Mock()
        store.client.search.side_effect = [
            {"hits": {"hits": [hit()]}},
            {"hits": {"hits": [{"_source": job()}]}},
        ] * 2
        with patch.object(
            es_gate_refresh,
            "streaming_bulk",
            side_effect=[[(False, {"index": {"status": 409}})], [(True, {})]],
        ) as write:
            self.assertEqual(
                es_gate_refresh.refresh_due(store, NEXT, 999)["es_gate_deferred"], 1
            )
            self.assertEqual(
                es_gate_refresh.refresh_due(store, NEXT, 999)["es_gate_refreshed"], 1
            )
            self.assertEqual(write.call_count, 2)
        self.assertLessEqual(store.client.search.call_args_list[0].kwargs["size"], 128)
        store.client.indices.refresh.assert_called_once()


@unittest.skipUnless(os.environ.get("RECOMMENDATION_ES_TEST") == "1", "Needs local ES")
class GateDayElasticTests(unittest.TestCase):
    def test_one_page_per_tick_keeps_stored_packet_and_skips_current_day(self):
        prefix = "test_gate_day_" + uuid4().hex
        settings = Settings(
            recommendation_es_prefix=prefix, recommendation_vector_enabled=False
        )
        self.assertIn(
            urlsplit(settings.elasticsearch_url).hostname,
            {"localhost", "127.0.0.1", "::1"},
        )
        client = self.enterContext(create_elasticsearch(settings))
        store = RecommendationStore(client, settings)
        for name, mapping in (
            (store.jobs, JOB_MAPPING),
            (
                store.talents,
                _mapping(TALENT_MAPPING, **LIGHT_FIELDS)
                | {"_source": {"excludes": ["rank_input"]}},
            ),
        ):
            self.assertTrue(name.startswith(prefix + "_"))
            client.indices.create(
                index=name, mappings=mapping, settings={"number_of_replicas": 0}
            )
            self.addCleanup(client.indices.delete, index=name)
        client.index(index=store.jobs, id="0:1", document=job())
        # This old, date-bound role threshold was withdrawn. A fresh publication
        # no longer creates a day marker for the remaining undated requirements.
        role = Criterion(
            "销售至少1年",
            True,
            "销售",
            "role",
            years=Decimal(1),
            facet_code="ROLE.POSITION",
            requirement_id="1000",
        )
        token = next(predicates([role], DAY))[0]
        for owner in range(1, 4):
            source = document(owner) | {"source_key": "same"}
            dated, _ = split_talent(source, DAY, templates=[(token, role)])
            self.assertIn(day_marker(DAY), dated["gate_denials"])
            client.index(index=store.talents, id=f"0:{owner}", document=dated)
        client.indices.refresh(index=[store.jobs, store.talents])
        self.assertEqual(es_gate_refresh.refresh_due(store, DAY, 2), {})
        for count in (2, 1):
            self.assertEqual(
                es_gate_refresh.refresh_due(store, NEXT, 2),
                {"es_gate_refreshed": count, "es_gate_deferred": 0},
            )
        self.assertEqual(es_gate_refresh.refresh_due(store, NEXT, 2), {})
        for owner in range(1, 4):
            doc = client.get(
                index=store.talents,
                id=f"0:{owner}",
                stored_fields=["rank_input"],
                source=True,
            )
            self.assertNotIn("rank_input", doc["_source"])
            self.assertEqual(
                doc["_source"] | {"rank_input": doc["fields"]["rank_input"][0]},
                published(owner, NEXT),
            )
