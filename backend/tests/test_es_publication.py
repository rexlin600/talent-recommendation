"""Single-shard publication fence, partial failures and bounded roster deltas."""

import json
import os
import unittest
from unittest.mock import Mock, patch
from urllib.parse import urlsplit
from uuid import uuid4

from app.core.config import Settings
from app.core.search.connection import create_elasticsearch
from app.services.recommendation import es_bitmaps, es_gate_refresh
from app.services.recommendation import es_publication as pub
from app.services.recommendation.es_evidence import LIGHT_FIELDS
from app.services.search import es_sync
from app.services.talent.search.documents import TALENT_MAPPING
from tests.test_es_gate_refresh import NEXT, job, published
from tests.test_es_gate_refresh import hit as day_hit


def hit(owner=7, seq=15, *, marker=True, count=4, previous=None, changed=None):
    token = json.dumps(["b" * 32, count, previous, changed])
    return {
        "_index": "people-physical",
        "_id": f"{owner}",
        "_seq_no": seq,
        "_primary_term": 1,
        "_source": {
            "talent_id": owner,
            "source_key": "current",
            **({pub.FIELD: token} if marker else {}),
        },
        "fields": {
            "rank_input": ["binary"],
            **({pub.FIELD: [token]} if marker else {}),
        },
    }


def page(row, count=4):
    return {
        "_shards": {"failed": 0, "total": 1, "successful": 1},
        "timed_out": False,
        "hits": {
            "total": {"relation": "eq", "value": count},
            "hits": [row] if row else [],
        },
    }


def writer(*pages):
    client = Mock()
    client.indices.get_mapping.return_value = {
        "people-physical": {"mappings": {"properties": pub.MAPPING}}
    }
    client.search.side_effect = pages
    client.index.return_value = {"_shards": {"failed": 0}}
    return pub.Publisher(client, "people")


class PublicationTests(unittest.TestCase):
    def test_one_result_same_pit_and_physical_edition(self):
        query = pub.probe({"id": "pit"})
        self.assertEqual(query["pit"]["id"], "pit")
        self.assertEqual(query["size"], 1)
        self.assertFalse(query["_source"])
        self.assertTrue(query["track_total_hits"])
        self.assertEqual(query["sort"], [{"_seq_no": "desc"}])
        release = pub.read(page(hit()))
        self.assertEqual(release.index, "people-physical")
        self.assertEqual(release.count, 4)
        self.assertIsNone(release.previous)
        # An out-of-band update that left the marker field on the document
        # cannot reuse an old snapshot because metadata is part of the token.
        for item in (
            hit(seq=17),
            hit(owner=12),
            hit() | {"_primary_term": 2},
            hit() | {"_index": "another"},
        ):
            self.assertNotEqual(release.token, pub.read(page(item)).token)

    def test_incomplete_probes_and_invalid_delta_never_certify_an_old_image(self):
        for response in (
            page(hit(), 3),
            page(hit(), 5),
            page(None, 0),
            page(hit(marker=False)),
            page(hit(seq=23, marker=False)),
            page(hit()) | {"timed_out": True},
            page(hit()) | {"terminated_early": True},
            page(hit()) | {"_shards": {"total": 2, "successful": 2, "failed": 0}},
            page(hit()) | {"_shards": {"total": 1, "successful": 0, "failed": 1}},
            page(hit() | {"fields": {pub.FIELD: ["not-json"]}}),
            page(hit(previous="a" * 64, changed=[1, 2])),
            page(hit(previous="a" * 64, changed=[7, 7])),
            page(hit(previous="a" * 64, changed=[7, "bad"])),
            page(hit(previous="a" * 64, changed=[7, 8, 2])),
            page(hit(previous="a" * 64)),
            page(hit(changed=[7])),
            {},
        ):
            self.assertIsNone(pub.read(response))

    def test_empty_tick_and_unmigrated_indices_are_untouched(self):
        release = writer()
        release.finish()
        self.assertEqual(release.client.mock_calls, [])
        release.client.indices.get_mapping.return_value["people-physical"]["mappings"][
            "properties"
        ] = {}
        release.touch([1, 2])
        release.finish()
        release.client.search.assert_not_called()
        release.client.index.assert_not_called()

    def test_repair_only_restamps_an_unpublished_full_sync(self):
        complete = writer(page(hit()))
        complete.recover()
        complete.finish()
        complete.client.index.assert_not_called()
        interrupted = writer(page(hit(marker=False)), page(hit(marker=False)))
        interrupted.recover()
        interrupted.finish()
        stamp = interrupted.client.index.call_args.kwargs["document"][pub.FIELD]
        self.assertEqual(json.loads(stamp)[2:4], [None, None])
        self.assertEqual(json.loads(stamp)[4]["es_seq"], 1)

    def test_an_unrelated_success_cannot_stamp_a_pending_publication(self):
        p = writer(page(hit(marker=False)))
        p.client.count.return_value = {"count": 1, "_shards": {"failed": 0}}
        p.touch([5])
        p.finish(jobs="positions")
        p.client.index.assert_not_called()

    def test_only_complete_releases_include_a_delta(self):
        old = page(hit())
        last = hit(5, 18, marker=False)
        p = writer(old, page(last, 3))
        self.assertEqual(p.touch({11}), 7)
        p.touch({5})
        self.assertEqual(p.client.index.call_count, 1)
        first = p.client.index.call_args.kwargs
        self.assertTrue(first["refresh"])
        self.assertNotIn(pub.FIELD, first["document"])
        self.assertEqual(first["document"]["rank_input"], "binary")
        self.assertEqual(first["if_seq_no"], 15)
        p.finish()
        final = p.client.index.call_args.kwargs
        self.assertTrue(final["refresh"])
        self.assertEqual(final["if_primary_term"], 1)
        self.assertEqual(final["if_seq_no"], 18)
        self.assertEqual(final["document"]["rank_input"], "binary")
        self.assertEqual(final["index"], "people-physical")
        observed = pub.read(
            page(
                last
                | {
                    "_seq_no": 19,
                    "fields": {pub.FIELD: [final["document"][pub.FIELD]]},
                },
                3,
            )
        )
        self.assertEqual(observed.previous, pub.read(old).token)
        self.assertEqual(observed.changed, (5, 7, 11))
        self.assertEqual(observed.inputs, {5, 11})

    def test_only_verified_vector_inputs_advance_the_delivery_cursor(self):
        from dataclasses import replace

        from app.services.recommendation import progress

        old = pub.read(page(hit()))
        previous = {"dataset": "d" * 32, "token": old.token, "vector_seq": 6}
        release = replace(
            old,
            token="b" * 64,
            previous=old.token,
            changed=(1, 7),
            stamp_only=(7,),
            dataset="d" * 32,
            es_seq=7,
        )
        store = Mock()
        store.windows = "receipts"
        with (
            patch.object(progress, "latest", return_value=release),
            patch.object(progress, "_record", return_value=previous),
            patch.object(progress, "_id", return_value="progress"),
        ):
            progress.delivered(store, release, [7])
            store.client.index.assert_not_called()
            progress.delivered(store, release, [1])
            self.assertEqual(
                store.client.index.call_args.kwargs["document"]["snapshot"][
                    "vector_seq"
                ],
                7,
            )

    def test_metadata_only_reseal_keeps_search_progress(self):
        source = hit()
        raw = json.loads(source["fields"][pub.FIELD][0])
        raw.append({"dataset": "a" * 32, "es_seq": 17})
        source["fields"][pub.FIELD] = [json.dumps(raw)]
        last = hit(12, 24, marker=False)
        p = writer(page(source), page(last))
        p.touch([12], metadata=True)
        p.finish()
        last["fields"][pub.FIELD] = [
            p.client.index.call_args.kwargs["document"][pub.FIELD]
        ]
        observed = pub.read(page(last))
        self.assertEqual(observed.es_seq, 17)
        self.assertEqual(observed.changed, (7, 12))
        self.assertEqual(observed.inputs, set())
        raw = json.loads(last["fields"][pub.FIELD][0])
        raw[-1]["stamp_only"].append(22)
        last["fields"][pub.FIELD] = [json.dumps(raw)]
        self.assertIsNone(pub.read(page(last)))

    def test_changed_limit_or_absent_witness_requires_full_reload(self):
        for old, owners in (
            (page(hit()), range(1, pub.MAX_CHANGED + 2)),
            (page(hit(marker=False)), {2, 3}),
            (page(hit(), 3), {2, 3}),
        ):
            p = writer(old, page(hit(marker=False)))
            p.touch(owners)
            p.finish()
            new = p.client.index.call_args.kwargs["document"][pub.FIELD]
            self.assertEqual(json.loads(new)[2:4], [None, None])
            self.assertTrue(json.loads(new)[4]["dataset"])

    def test_withdrawal_stops_before_any_write_on_failed_fence(self):
        p = writer(page(hit()))
        p.client.index.return_value = {"_shards": {"failed": 1}}
        store = Mock(client=p.client)
        with (
            patch.object(es_sync, "_write") as write,
            self.assertRaises(RuntimeError),
        ):
            p.touch([11])
            es_sync._write(store.client, store.talents, {}, [11])
        write.assert_not_called()

    def test_alias_change_fails_before_stamping_the_new_target(self):
        p = writer(page(hit()), page(hit() | {"_index": "switched"}))
        p.touch([2])
        with self.assertRaises(RuntimeError):
            p.finish()
        self.assertEqual(p.client.index.call_count, 1)
        self.assertNotIn(pub.FIELD, p.client.index.call_args.kwargs["document"])

    def test_daily_refresh_reloads_cas_after_invalidating_same_owner(self):
        before = day_hit()
        after = before | {"_seq_no": 22}
        before["_source"][pub.FIELD] = "old"
        publisher = Mock()
        publisher.touch.side_effect = [1, None]
        store = Mock()
        store.client.search.side_effect = [
            page(before),
            page(after),
            {"hits": {"hits": [{"_source": job()}]}},
        ]
        store.client.indices.refresh.return_value = {"_shards": {"failed": 0}}
        with patch.object(
            es_gate_refresh, "streaming_bulk", return_value=[(True, {})]
        ) as bulk:
            result = es_gate_refresh.refresh_due(
                store, NEXT, 128, publication=publisher
            )
        self.assertEqual(result["es_gate_refreshed"], 1)
        (action,) = bulk.call_args.args[1]
        self.assertEqual(action["_if_seq_no"], 22)
        self.assertNotIn(pub.FIELD, action["_source"])


@unittest.skipUnless(os.environ.get("RECOMMENDATION_ES_TEST") == "1", "Needs local ES")
class PublicationElasticTests(unittest.TestCase):
    def test_single_shard_mutations_alias_binding_and_interrupted_recovery(self):
        name = "test_release_" + uuid4().hex
        cfg = Settings(
            recommendation_es_prefix=name, recommendation_vector_enabled=False
        )
        self.assertIn(
            urlsplit(cfg.elasticsearch_url).hostname, {"localhost", "127.0.0.1", "::1"}
        )
        client = self.enterContext(create_elasticsearch(cfg))
        alias = name + "_live"
        client.indices.create(
            index=name,
            aliases={alias: {"is_write_index": True}},
            mappings=es_sync._mapping(TALENT_MAPPING, **LIGHT_FIELDS, **pub.MAPPING)
            | {"_source": {"excludes": ["rank_input"]}},
            settings={
                "number_of_replicas": 0,
                "number_of_shards": 1,
                "refresh_interval": "-1",
            },
        )
        self.addCleanup(client.indices.delete, index=name)

        def observe():
            pid = client.open_point_in_time(index=alias, keep_alive="30s")["id"]
            try:
                response = client.msearch(
                    searches=[{}, pub.probe({"id": pid, "keep_alive": "30s"})]
                )["responses"][0]
                pid = response.get("pit_id", pid)
                return pub.read(response)
            finally:
                client.close_point_in_time(id=pid)

        for owner in range(1, 4):
            client.index(index=name, id=f"{owner}", document=published(owner))
        client.indices.refresh(index=name)
        self.assertIsNone(observe())
        pub.Publisher(client, name, rebuild=True).finish()
        release = observe()
        self.assertEqual((release.index, release.count), (name, 3))
        self.assertEqual(client.count(index=alias)["count"], 3)
        first = es_bitmaps.load(client, alias, 100)
        self.assertEqual(first.publication, release)
        self.assertEqual(
            first.pointers[first.slots[3]]["rank_input"], [published(3)["rank_input"]]
        )

        update = pub.Publisher(client, alias)
        update.touch([2, 4])
        self.assertIsNone(observe())
        client.delete(index=alias, id="2")
        client.index(index=alias, id="4", document=published(4))
        client.indices.refresh(index=alias)
        update.finish()
        next_release = observe()
        self.assertEqual(next_release.previous, release.token)
        self.assertEqual(next_release.changed, (2, 3, 4))
        second = es_bitmaps.load(client, alias, 100, previous=first)
        self.assertEqual(set(first.owners), {1, 2, 3})
        self.assertEqual(set(second.owners), {1, 3, 4})
        self.assertEqual(second.versions, es_bitmaps.load(client, alias, 100).versions)
        # Bypassing the publisher cannot leave the old version certified.
        client.index(index=alias, id="1", document=published(1), refresh=True)
        self.assertIsNone(observe())
        recovered = pub.Publisher(client, alias)
        recovered.recover()
        recovered.finish()
        self.assertIsNone(observe().previous)
        client.delete(index=alias, id="3", refresh=True)
        self.assertIsNone(observe())

    def test_parallel_multishard_stamp_detects_unpublished_edit_and_interruption(self):
        from types import SimpleNamespace

        from app.services.recommendation.parallel_search import (
            IncompleteSearch,
            snapshot,
        )

        name = "test_release_" + uuid4().hex
        cfg = Settings(recommendation_es_prefix=name, recommendation_es_shards=2)
        self.assertIn(
            urlsplit(cfg.elasticsearch_url).hostname, {"localhost", "127.0.0.1", "::1"}
        )
        client = self.enterContext(create_elasticsearch(cfg))
        alias = name + "_live"
        client.indices.create(
            index=name,
            aliases={alias: {"is_write_index": True}},
            mappings=es_sync._mapping(TALENT_MAPPING, **LIGHT_FIELDS, **pub.MAPPING)
            | {"_source": {"excludes": ["rank_input"]}},
            settings={
                "number_of_replicas": 0,
                "number_of_shards": 2,
                "refresh_interval": "-1",
            },
        )
        self.addCleanup(client.indices.delete, index=name)
        store = SimpleNamespace(client=client, talents=alias)

        def version():
            with snapshot(store) as (_, token):
                return token

        for owner in range(1, 11):
            client.index(index=alias, id=str(owner), document=published(owner))
        client.indices.refresh(index=alias)
        with self.assertRaises(IncompleteSearch):
            version()
        pub.Publisher(client, name, rebuild=True).finish()
        initial = version()
        self.assertEqual(version(), initial)
        release = pub.Publisher(client, alias)
        release.touch([2])
        with self.assertRaises(IncompleteSearch):
            version()
        client.index(index=alias, id="2", document=published(2), refresh=True)
        release.finish()
        updated = version()
        self.assertNotEqual(updated, initial)
        # Direct write to a different person, while keeping the same count.
        head = pub._latest(client, alias)["hits"]["hits"][0]["_id"]
        other = 2 if head == "1" else 1
        client.index(
            index=alias, id=str(other), document=published(other), refresh=True
        )
        with self.assertRaises(IncompleteSearch):
            version()
        repair = pub.Publisher(client, alias)
        repair.recover()
        repair.finish()
        self.assertNotEqual(version(), updated)
        self.assertEqual(client.count(index=alias)["count"], 10)
