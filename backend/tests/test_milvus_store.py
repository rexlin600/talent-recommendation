"""Isolated contract tests. No Docker, provider call or persistent data."""

import unittest
from unittest.mock import Mock, patch

from app.core.config import Settings
from app.core.vector import VectorError, VectorStore, field_names, prepare_row
from app.core.vector.schema import collection_schema, indexes, verify_schema


def segment(**fields):
    return {
        "resume_id": 11,
        "experience_id": 1,
        "scope_type": "work",
        "content": "负责 SQL 报表",
        "education_level": 3,
        "work_months": 24,
        "current_city_codes": [310000],
        "expected_city_codes": [440300],
        "city_complete": True,
    } | fields


class MilvusContract(unittest.TestCase):
    def setUp(self):
        # Importing pymilvus can load .env into the process. This fixture
        # exercises changing remote models, even on a local-BGE workstation.
        self.cfg = Settings(
            _env_file=None, dashscope_embedding_dimension=2, vector_local_bge_dir=None
        )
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
            self.assertIn("content", field_names(domain))
            self.assertNotIn("content", indexes(domain))
            self.assertNotIn("content_truncated", field_names(domain))
            for name in ("source_content", "expanded_content"):
                self.assertIn(name, field_names(domain))
                self.assertNotIn(name, indexes(domain))
            with self.assertRaises(VectorError):
                verify_schema(domain, 512, schema)
            self.assertFalse(
                set(field_names(domain))
                & {
                    "talent_id",
                    "profile_version",
                    "scope_id",
                    "generation",
                    "model_version",
                    "embedding_version",
                    "input_hash",
                    "facts_token",
                    "portrait_token",
                }
            )
            for f in schema["fields"]:
                if (
                    f.get("nullable")
                    or f["name"].endswith("city_codes")
                    or f["name"] == "city_complete"
                ):
                    self.assertIn(f["name"], indexes(domain))
        self.assertNotIn("embedding", field_names("talent"))

    def test_identity_binds_source_and_input_but_not_filter_updates(self):
        base = prepare_row(self.cfg, "talent", segment())
        self.assertEqual(
            base["id"], prepare_row(self.cfg, "talent", segment(work_months=48))["id"]
        )
        for changes in (
            {"scope_type": "project"},
            {"experience_id": 2},
            {"resume_id": 2},
            {"content": "内容更新"},
        ):
            self.assertNotEqual(
                base["id"], prepare_row(self.cfg, "talent", segment(**changes))["id"]
            )
        self.cfg.dashscope_embedding_model = "new"
        self.assertNotEqual(
            base["id"], prepare_row(self.cfg, "talent", segment())["id"]
        )

    def test_reject_invalid_text_type_or_binding_before_encoding(self):
        for changes in (
            {"scope_type": "other"},
            {"experience_id": None},
            {"resume_id": -1},
            {"work_months": True},
            {"education_level": -1},
            {"current_city_codes": [123]},
            {"gender_code": 0},
            {"birth_year": 2000, "birth_month": 13},
            {"birth_month": 1},
            {"content": "中" * 11000},
            {"content": "a" * 8193},
            {"expanded_content": "a" * 4097},
            {"expanded_content": None},
            {"source_content": 1},
            {"source_content": None},
            {"source_content": "中" * 21846},
        ):
            with self.assertRaises(VectorError):
                self.store.upsert("talent", [segment(**changes)])
        with self.assertRaises(VectorError):
            self.store.upsert("talent", [segment(), segment()])
        self.assertFalse(self.client.mock_calls)

    def test_source_and_catalog_changes_never_enter_the_encoder_or_change_id(self):
        self.client.query.return_value = []
        self.client.upsert.return_value = {"upsert_count": 1}
        for domain, item in (
            ("job", {"job_id": 1, "content": "导购"}),
            ("talent", segment(content="店员\n受理客诉")),
        ):
            with patch(
                "app.core.vector.embedding._encode", return_value=[[0.0, 1.0]]
            ) as encode:
                self.store.upsert(
                    domain,
                    [
                        item
                        | {"source_content": "原文第一版", "expanded_content": "旧词条"}
                    ],
                )
                initial = self.client.upsert.call_args.kwargs["data"][0]
                self.store.upsert(
                    domain,
                    [
                        item
                        | {"source_content": "原文第二版", "expanded_content": "旧词条"}
                    ],
                )
                original_only = self.client.upsert.call_args.kwargs["data"][0]
                self.assertEqual(
                    original_only, initial | {"source_content": "原文第二版"}
                )
                self.store.upsert(
                    domain,
                    [
                        item
                        | {
                            "expanded_content": "新词条",
                            "source_content": "原文第二版",
                        }
                    ],
                )
                revised = self.client.upsert.call_args.kwargs["data"][0]
                encode.assert_called_once_with(self.cfg, domain, [item["content"]])
                self.assertEqual(initial["id"], revised["id"])
                self.assertEqual(initial["embedding"], revised["embedding"])
                self.assertEqual(revised["expanded_content"], "新词条")
                self.assertEqual(revised["source_content"], "原文第二版")

    def test_auxiliary_clear_reuses_published_vector_after_restart(self):
        old = prepare_row(
            self.cfg,
            "talent",
            segment(source_content="原文", expanded_content="旧词条"),
        )
        old["embedding"] = [0.0, 1.0]
        self.client.upsert.return_value = {"upsert_count": 1}
        self.client.query.side_effect = [[old], [old]]
        with patch("app.core.vector.embedding._encode") as encode:
            self.store.upsert("talent", [segment()])
            encode.assert_not_called()
        self.assertEqual(
            self.client.upsert.call_args.kwargs["data"][0],
            old | {"expanded_content": "", "source_content": ""},
        )

    def test_filter_change_reuses_embedding_without_publishing_metadata(self):
        old = prepare_row(self.cfg, "talent", segment()) | {"embedding": [0.0, 1.0]}
        self.client.upsert.return_value = {"upsert_count": 1}
        self.client.query.side_effect = [[old], [old]]
        with patch("app.core.vector.embedding._encode") as encode:
            self.store.upsert("talent", [segment(work_months=36)])
            encode.assert_not_called()
        row = self.client.upsert.call_args.kwargs["data"][0]
        self.assertEqual(row, old | {"work_months": 36})
        self.assertNotIn("SQL", str(self.client.query.call_args_list))

    @patch("app.core.vector.embedding._encode")
    def test_schema_migration_reuses_only_verified_vectors_and_never_writes_origin(
        self, encode
    ):
        for name in ("", "invalid-name", self.cfg.milvus_database):
            with self.assertRaises(VectorError):
                VectorStore(self.cfg, reuse_only_from=name)
        target = self.enterContext(VectorStore(self.cfg, reuse_only_from="previous"))
        target._client = self.client
        self.client.query.return_value = []
        self.client.upsert.return_value = {"upsert_count": 1}
        source = target.embedding_source._client = Mock()
        row = prepare_row(self.cfg, "talent", segment())
        old = {
            key: row[key]
            for key in ("id", "content", "resume_id", "experience_id", "scope_type")
        }
        old["embedding"] = [1.0, 0.0]
        source.query.side_effect = [[{"id": old["id"]}], [old], []]
        target.upsert(
            "talent", [segment(source_content="原始任职", expanded_content="扩展词")]
        )
        self.assertEqual(
            self.client.upsert.call_args.kwargs["data"][0],
            row
            | {
                "source_content": "原始任职",
                "expanded_content": "扩展词",
                "embedding": [1.0, 0.0],
            },
        )
        with self.assertRaises(VectorError):
            target.upsert("talent", [segment(content="没有对应向量的新职责")])
        source.upsert.assert_not_called()
        source.delete.assert_not_called()
        source.create_collection.assert_not_called()
        self.client.upsert.assert_called_once()
        encode.assert_not_called()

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
            [7],
            include_embedding=True,
            expected_count=1,
            output_fields=("job_id", "min_work_months"),
        )
        args = self.client.query.call_args.kwargs
        self.assertEqual(args["limit"], 2)
        self.assertEqual(
            args["output_fields"], ["job_id", "min_work_months", "embedding"]
        )
        self.assertEqual(args["filter"], "job_id in [7]")
        self.client.query_iterator.assert_not_called()
        self.client.search.return_value = [[]]
        self.store.search("talent", [[0, 1]])
        for name in ("source_content", "expanded_content"):
            self.assertNotIn(name, self.client.search.call_args.kwargs["output_fields"])
        self.store.search("talent", [[0, 1]], output_fields=["resume_id", "scope_type"])
        self.assertEqual(
            self.client.search.call_args.kwargs["output_fields"],
            ["resume_id", "scope_type"],
        )
        for fields in (["unknown"], [], ["embedding"], ["talent_id"]):
            with self.assertRaises(VectorError):
                self.store.search("talent", [[0, 1]], output_fields=fields)

    def test_recall_keeps_scope_query_order_and_prefilters_both_directions(self):
        self.client.search.return_value = [
            [],
            [{"id": "a", "distance": 0.8, "entity": {"experience_id": 2}}],
        ]
        hits = self.store.search(
            "talent",
            [[1, 0], [0, 1]],
            entity_ids=[11],
            conditions={
                "min_education_level": 3,
                "min_work_months": 0,
                "max_work_months": 60,
                "city_codes": [310000],
            },
        )
        self.assertEqual(
            hits[1][0],
            {"experience_id": 2, "score": 0.8, "id": "a", "query_index": 1, "rank": 1},
        )
        expr = self.client.search.call_args.kwargs["filter"]
        for term in (
            "resume_id in [11]",
            "(education_level is null or education_level >= 3)",
            "(work_months is null or work_months >= 0)",
            "(work_months is null or work_months <= 60)",
            "city_complete == false",
            "array_contains_any(current_city_codes, [310000])",
            "array_contains_any(expected_city_codes, [310000])",
        ):
            self.assertIn(term, expr)
        self.assertEqual(self.store.search("talent", [[1, 0]], entity_ids=[]), [[]])
        self.client.search.assert_called_once()
        with self.assertRaises(VectorError):
            self.store.search("talent", [[1, 0]], entity_ids=["1 or true"])
        for bad in ({"min_work_months": "1 or true"}, {"city_codes": ["310000"]}):
            with self.assertRaises(VectorError):
                self.store.search("talent", [[1, 0]], conditions=bad)
        self.client.search.return_value = [[]]
        self.store.search("job", [[1, 0]], conditions=segment())
        reverse = self.client.search.call_args.kwargs["filter"]
        for term in (
            "min_education_level <= 3",
            "min_work_months <= 24",
            "max_work_months >= 24",
        ):
            self.assertIn(term, reverse)

    def test_city_scope_on_direct_writes_and_reverse_search(self):
        from app.core.vector.schema import prefilter

        raw = segment(
            current_city_codes=[310115],
            expected_city_codes=[510107, 510104, 429006, 429005],
        )
        row = prepare_row(self.cfg, "talent", raw)
        self.assertEqual(row["current_city_codes"], [310000])
        self.assertEqual(row["expected_city_codes"], [429005, 429006, 510100])
        self.assertEqual(prefilter("job", raw), prefilter("job", row))
        self.assertIn("[310000, 429005, 429006, 510100]", prefilter("job", raw))
        self.assertEqual(
            prefilter("talent", {"city_codes": [510104, 510107]}),
            prefilter("talent", {"city_codes": [510100]}),
        )
        self.assertFalse(prefilter("talent", {"city_codes": [510000, 440300]}))
        self.assertFalse(
            prepare_row(self.cfg, "talent", segment(expected_city_codes=[510000]))[
                "city_complete"
            ]
        )
        self.assertEqual(raw["current_city_codes"], [310115])

    def test_work_confirmed_month_keeps_only_the_lower_limit_open(self):
        from datetime import date

        from app.core.vector.schema import prefilter

        today = date(2026, 1, 1)
        expr = prefilter(
            "talent", {"min_work_months": 60, "max_work_months": 72}, as_of=today
        )
        self.assertIn("work_months >= 60 or ongoing_confirmed_ym < 202601", expr)
        self.assertIn("(work_months is null or work_months <= 72)", expr)
        confirmed = segment(work_months=48, ongoing_confirmed_ym=202501)
        reverse = prefilter("job", confirmed, as_of=today)
        self.assertIn("min_work_months <= 60", reverse)
        self.assertIn("max_work_months >= 48", reverse)
        self.assertEqual(confirmed["work_months"], 48)
        with self.assertRaises(VectorError):
            prefilter("job", segment(ongoing_confirmed_ym=202513), as_of=today)

    def test_birth_month_filter_preserves_uncertain_leap_day(self):
        from datetime import date

        from app.core.vector.schema import prefilter

        conditions = {"min_age": 18, "max_age": 20}
        feb = date(2025, 2, 28)
        expr = prefilter("talent", conditions, as_of=feb)
        self.assertIn("birth_year == 2004", expr)
        self.assertIn("birth_month >= 2", expr)
        self.assertIn("birth_month <= 2", expr)
        person = {"birth_year": 2004, "birth_month": 2}
        reverse = prefilter("job", person, as_of=feb)
        self.assertIn("min_age <= 21", reverse)
        self.assertIn("max_age >= 20", reverse)
        self.assertIn("max_age >= 21", prefilter("job", person, as_of=date(2025, 3, 1)))
        for bad in (
            {"min_age": "1 or true"},
            {"gender_code": True},
            {"birth_year": 2000, "birth_month": 0},
        ):
            with self.assertRaises(VectorError):
                prefilter("job" if "birth_year" in bad else "talent", bad, as_of=feb)

    def test_retire_only_observed_keys_and_close_iterator_on_error(self):
        self.client.delete.return_value = {"delete_count": 0}
        key = "a" * 64
        self.assertEqual(self.store.withdraw("job", [key]), 0)
        self.assertEqual(
            self.client.delete.call_args.kwargs["filter"],
            f'id in ["{key}"]',
        )
        it = self.client.query_iterator.return_value
        it.next.side_effect = RuntimeError("private")
        with self.assertRaises(VectorError) as failure:
            self.store.query("job", [7])
        self.assertNotIn("private", str(failure.exception))
        it.close.assert_called_once()

    def test_bounded_lookup_reads_one_payload_per_digest_even_after_overflow(self):
        a = prepare_row(self.cfg, "talent", segment())
        b = prepare_row(
            self.cfg,
            "talent",
            segment(content="B", experience_id=2),
        )
        repeated = prepare_row(self.cfg, "talent", segment(resume_id=2))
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
        self.assertEqual(overflow.call_args.args[2], ["id"])
        first, second = self.client.query.call_args_list
        self.assertEqual(first.kwargs["output_fields"], ["id"])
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

    def test_reuse_is_bounded_to_publisher_role_and_model(self):
        from app.core.vector.embedding import attach_embeddings

        def attach(domain="talent", text="SQL"):
            attach_embeddings(
                self.store,
                domain,
                [prepare_row(self.cfg, domain, segment(content=text, job_id=3))],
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
            attach(text="SQL 2")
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
