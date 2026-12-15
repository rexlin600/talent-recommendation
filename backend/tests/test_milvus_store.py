"""Isolated contract tests. No Docker, provider call or persistent data."""

import unittest
from hashlib import sha256
from unittest.mock import Mock, patch

from app.core.config import Settings
from app.core.vector import VectorError, VectorStore, field_names, prepare_row
from app.core.vector.schema import collection_schema, indexes, verify_schema


def segment(**fields):
    text = fields.get("embedding_text", "负责 SQL 报表")
    return {
        "tenant_id": 0,
        "scope_type": "work",
        "scope_id": "1/resume_work_experience/1",
        "embedding_text": text,
        "input_hash": sha256(text.encode()).hexdigest(),
        "generation": 1,
        "talent_id": 1,
        "profile_version": 1,
    } | fields


class MilvusContract(unittest.TestCase):
    def setUp(self):
        self.cfg = Settings(_env_file=None, dashscope_embedding_dimension=2)
        self.store = VectorStore(self.cfg)
        self.store._client = self.client = Mock()

    def test_contracts_are_closed_and_dimensionality_is_checked(self):
        for domain in ("talent", "job"):
            schema = collection_schema(domain, 1024).to_dict()
            verify_schema(domain, 1024, schema)
            self.assertEqual(
                indexes(domain)["embedding"],
                {"index_type": "FLAT", "metric_type": "COSINE"},
            )
            self.assertFalse(schema["enable_dynamic_field"])
            with self.assertRaises(VectorError):
                verify_schema(domain, 512, schema)
            self.assertEqual(len(schema["fields"]), 12)
            self.assertFalse(any(f.get("nullable") for f in schema["fields"]))
            self.assertNotIn("vector_type", field_names(domain))
        self.assertNotIn("embedding", field_names("talent"))

    def test_same_slot_retry_and_generation_isolation(self):
        base = prepare_row(self.cfg, "talent", segment())
        for changes in ({"generation": 2}, {"embedding_text": "内容更新"}):
            self.assertEqual(
                base["id"], prepare_row(self.cfg, "talent", segment(**changes))["id"]
            )
        for changes in (
            {"tenant_id": 1},
            {"scope_id": "1/resume_work_experience/2"},
            {"talent_id": 2},
        ):
            self.assertNotEqual(
                base["id"], prepare_row(self.cfg, "talent", segment(**changes))["id"]
            )

    def test_reject_invalid_text_type_or_binding_before_encoding(self):
        for changes in (
            {"scope_type": "other"},
            {"scope_type": "project"},
            {"scope_id": "work/1"},
            {"profile_version": None},
            {"input_hash": "f" * 64},
            {"embedding_text": "中" * 11000},
        ):
            with self.assertRaises(VectorError):
                self.store.upsert("talent", [segment(**changes)])
        with self.assertRaises(VectorError):
            self.store.upsert("talent", [segment(), segment()])
        self.assertFalse(self.client.mock_calls)

    def test_cached_text_reuses_only_vector_and_publishes_current_provenance(self):
        old = prepare_row(self.cfg, "talent", segment()) | {"embedding": [0.0, 1.0]}
        self.client.upsert.return_value = {"upsert_count": 1}
        self.client.query.side_effect = [[old], [old]]
        with patch("app.core.vector.embedding._encode") as encode:
            self.store.upsert("talent", [segment(generation=2, profile_version=2)])
            encode.assert_not_called()
            for read in self.client.query.call_args_list:
                self.assertIn("model_version", read.kwargs["filter"])
                self.assertIn("embedding_version", read.kwargs["filter"])
        row = self.client.upsert.call_args.kwargs["data"][0]
        self.assertEqual(row["id"], old["id"])
        self.assertEqual(row["generation"], 2)
        self.assertEqual(row["profile_version"], 2)

    def test_chunking_and_embedding_role(self):
        from app.core.vector.embedding import _encode

        with patch("app.core.vector.embedding.BailianClient") as mock:
            mock.return_value.embed_many.side_effect = lambda texts, **kwargs: (
                [[1, 0]] * len(texts)
            )
            for domain, mode in (("talent", "document"), ("job", "query")):
                self.assertEqual(len(list(_encode(self.cfg, domain, ["SQL"] * 23))), 23)
                ops = mock.return_value.embed_many.call_args_list
                self.assertEqual(sorted(len(op.args[0]) for op in ops), [3, 10, 10])
                self.assertTrue(all(op.kwargs["text_type"] == mode for op in ops))
                self.assertTrue(all(op.kwargs["domain"] == domain for op in ops))
                mock.reset_mock()

    def test_online_projection_requests_only_needed_columns(self):
        self.client.query.return_value = []
        self.store.query(
            "job",
            0,
            [7],
            generation=3,
            include_embedding=True,
            expected_count=6,
            output_fields=("scope_id", "generation"),
        )
        args = self.client.query.call_args.kwargs
        self.assertEqual(args["limit"], 7)
        self.assertEqual(args["output_fields"], ["scope_id", "generation", "embedding"])
        self.assertIn("generation == 3", args["filter"])
        self.client.query_iterator.assert_not_called()
        self.client.search.return_value = [[]]
        self.store.search(
            "talent", 0, [[0, 1]], output_fields=["talent_id", "scope_id"]
        )
        self.assertEqual(
            self.client.search.call_args.kwargs["output_fields"],
            ["talent_id", "scope_id"],
        )
        self.store.search("talent", 0, [[0, 1]], group_by_owner=True)
        self.assertEqual(
            self.client.search.call_args.kwargs["group_by_field"], "talent_id"
        )
        for fields in (["unknown"], [], ["embedding"]):
            with self.assertRaises(VectorError):
                self.store.search("talent", 0, [[0, 1]], output_fields=fields)

    def test_recall_keeps_scope_query_order_and_filters(self):
        self.client.search.return_value = [
            [],
            [{"id": "a", "distance": 0.8, "entity": {"scope_id": "work/1"}}],
        ]
        hits = self.store.search("talent", 0, [[1, 0], [0, 1]], entity_ids=[1])
        self.assertEqual(
            hits[1][0],
            {
                "scope_id": "work/1",
                "score": 0.8,
                "id": "a",
                "query_index": 1,
                "rank": 1,
            },
        )
        expr = self.client.search.call_args.kwargs["filter"]
        for term in (
            "tenant_id == 0",
            "model_version ==",
            "embedding_version ==",
            "talent_id in [1]",
        ):
            self.assertIn(term, expr)
        self.assertEqual(self.store.search("talent", 0, [[1, 0]], entity_ids=[]), [[]])
        self.client.search.assert_called_once()
        with self.assertRaises(VectorError):
            self.store.search("talent", 0, [[1, 0]], entity_ids=["1 or true"])
        self.assertNotIn("scope_type", expr)

    def test_retire_only_priors_and_close_iterator_on_error(self):
        self.client.delete.return_value = {"delete_count": 0}
        self.assertEqual(self.store.withdraw("job", 0, 7, before=4), 0)
        self.assertEqual(
            self.client.delete.call_args.kwargs["filter"],
            "tenant_id == 0 and job_id == 7 and generation < 4",
        )
        it = self.client.query_iterator.return_value
        it.next.side_effect = RuntimeError("private")
        with self.assertRaises(VectorError) as failure:
            self.store.query("job", 0, [7])
        self.assertNotIn("private", str(failure.exception))
        it.close.assert_called_once()

    def test_bounded_lookup_reads_one_payload_per_digest_even_after_overflow(self):
        a = prepare_row(self.cfg, "talent", segment())
        b = prepare_row(
            self.cfg,
            "talent",
            segment(embedding_text="B", scope_id="1/resume_work_experience/2"),
        )
        repeated = prepare_row(self.cfg, "talent", segment(talent_id=2))
        self.client.query.side_effect = [
            [a, repeated],
            [repeated | {"embedding": [1, 0]}, b | {"embedding": [0, 1]}],
        ]
        self.client.upsert.return_value = {"upsert_count": 2}
        with (
            patch("app.core.vector.embedding._CANDIDATES", 2),
            patch.object(self.store, "_rows", return_value=[a, b]) as overflow,
            patch("app.core.vector.embedding._encode") as encode,
        ):
            self.store.upsert("talent", [a, b])
        encode.assert_not_called()
        self.assertEqual(overflow.call_args.args[2], ["id", "input_hash"])
        first, second = self.client.query.call_args_list
        self.assertEqual(first.kwargs["output_fields"], ["id", "input_hash"])
        self.assertIn("embedding", second.kwargs["output_fields"])
        expr = second.kwargs["filter"]
        self.assertNotIn(a["id"], expr)
        self.assertIn(repeated["id"], expr)
        self.assertIn(b["id"], expr)

    def test_payload_change_cannot_silently_trigger_reencoding_or_publication(self):
        old = prepare_row(self.cfg, "talent", segment())
        self.client.query.side_effect = [[old], []]
        with (
            patch("app.core.vector.embedding._encode") as encode,
            self.assertRaises(VectorError),
        ):
            self.store.upsert("talent", [segment()])
        encode.assert_not_called()
        self.client.upsert.assert_not_called()

    def test_reuse_is_bounded_to_publisher_tenant_role_and_model(self):
        from app.core.vector.embedding import attach_embeddings

        def attach(domain="talent", tenant=0):
            attach_embeddings(
                self.store,
                domain,
                [prepare_row(self.cfg, "talent", segment(tenant_id=tenant))],
            )

        self.client.query.return_value = []
        with (
            patch("app.core.vector.embedding._CACHE_ENTRIES", 2),
            patch(
                "app.core.vector.embedding._encode", return_value=[[0.0, 1.0]]
            ) as encode,
        ):
            attach()
            attach()
            self.assertEqual(encode.call_count, 1)
            self.assertEqual(self.client.query.call_count, 1)
            attach(tenant=1)
            attach(domain="job")
            self.assertEqual(len(self.store._embedding_cache), 2)
            attach()
            self.cfg.vector_embedding_version = "new"
            attach()
            self.assertEqual(encode.call_count, 5)
            self.assertNotIn("SQL", repr(self.store._embedding_cache))
            self.store.close()
            self.assertFalse(self.store._embedding_cache)

    def test_bailian_meters_publication_under_source_domain(self):
        from contextlib import nullcontext

        from app.cli.bailian_cli import BailianClient

        client = BailianClient.__new__(BailianClient)
        client.settings = self.cfg
        with (
            patch(
                "app.cli.bailian_cli.provider_call", return_value=nullcontext({})
            ) as meter,
            patch.object(
                client,
                "_post",
                return_value={"output": {"embeddings": [{"embedding": [0.0, 1.0]}]}},
            ),
        ):
            for domain, kind in (("job", "query"), ("talent", "document")):
                client.embed_many(["SQL"], text_type=kind, domain=domain)
                meter.assert_called_with(
                    domain, "embedding_" + kind, self.cfg.dashscope_embedding_model
                )
            client.embed("SQL", text_type="query")
            self.assertEqual(meter.call_args.args[0], "diagnostics")
