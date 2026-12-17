"""Offline check that the published reference is the actual publisher contract."""

import json
import unittest
from pathlib import Path

from app.core.config import Settings
from app.core.search.indices import SearchStore, index_body
from app.core.vector.schema import collection_schema, indexes
from app.services.resume.search.mapping import RESUME_MAPPING
from app.services.search.es_sync import business_mappings

DOCS = Path(__file__).resolve().parents[2] / "docs" / "02 功能设计" / "以岗找人"


class SearchSchemaTests(unittest.TestCase):
    def test_console_examples_cover_live_names_and_use_read_only_requests(self):
        store = SearchStore(
            None, Settings(_env_file=None, recommendation_es_prefix="tr")
        )
        text = (DOCS / "ES只读查询.txt").read_text(encoding="utf-8")
        paths = {}
        for block in text.strip().split("\n\n"):
            lines = [line for line in block.splitlines() if not line.startswith("#")]
            if not lines:
                continue
            self.assertTrue(lines[0].startswith("GET /"), lines[0])
            path = lines[0].split("?")[0]
            body = json.loads("\n".join(lines[1:])) if len(lines) > 1 else {}
            paths.setdefault(path, []).append(body)
        for name in (
            store.resumes,
            store.talents,
            store.jobs,
            store.windows,
            store.feedback,
        ):
            with self.subTest(index=name):
                self.assertIn(f"GET /{name}/_settings", paths)
                self.assertIn(f"GET /{name}/_mapping", paths)
                searches = paths[f"GET /{name}/_search"]
                self.assertTrue(
                    any({"from", "size", "sort"} <= q.keys() for q in searches)
                )
                self.assertTrue(
                    any(q.get("size") == 1 and "query" in q for q in searches)
                )

    def test_elasticsearch_contract(self):
        job, talent = business_mappings()
        self.assertEqual(
            json.loads((DOCS / "ES-mappings.json").read_text(encoding="utf-8")),
            {
                "tr_resume": index_body(RESUME_MAPPING, 1),
                "tr_talent": index_body(talent, 1, order="talent_id"),
                "tr_job": index_body(job, 1, order="job_id"),
            },
        )

    def test_milvus_contract(self):
        from pymilvus import DataType

        defaults = Settings.model_fields
        reference = json.loads(
            (DOCS / "Milvus-schema.json").read_text(encoding="utf-8")
        )
        self.assertEqual(set(reference), {"job_vector", "talent_vector"})
        example = (Path(__file__).parents[1] / ".env.example").read_text().splitlines()
        for domain, mode in (("talent", "document"), ("job", "query")):
            name = defaults[f"milvus_{domain}_collection"].default
            self.assertEqual(name, f"{domain}_vector")
            self.assertIn(f"MILVUS_{domain.upper()}_COLLECTION={name}", example)
            spec = reference[name]
            data = collection_schema(
                domain, defaults["dashscope_embedding_dimension"].default
            ).to_dict()
            self.assertEqual(spec["database"], defaults["milvus_database"].default)
            self.assertEqual(spec["input_mode"], mode)
            self.assertRegex(data["description"], "[一-鿿]")
            self.assertEqual(spec["description"], data["description"])
            self.assertFalse(spec["auto_id"] or spec["enable_dynamic_field"])
            self.assertEqual(len(spec["fields"]), len(data["fields"]))
            for field, actual in zip(spec["fields"], data["fields"], strict=True):
                self.assertEqual(field["name"], actual["name"])
                self.assertRegex(actual["description"], "[一-鿿]", field["name"])
                self.assertEqual(field["description"], actual["description"])
                self.assertEqual(field["type"], DataType(actual["type"]).name)
                self.assertEqual(
                    field.get("is_primary", False), actual.get("is_primary", False)
                )
                self.assertEqual(field["nullable"], actual.get("nullable", False))
                self.assertEqual(field.get("index"), indexes(domain).get(field["name"]))
                if "element_type" in actual:
                    self.assertEqual(
                        field["element_type"], DataType(actual["element_type"]).name
                    )
                for key, value in actual.get("params", {}).items():
                    self.assertEqual(field[key], value)
