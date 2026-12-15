"""Offline check that the published reference is the actual publisher contract."""

import json
import unittest
from pathlib import Path

from app.core.config import Settings
from app.core.search.indices import index_body
from app.core.vector.schema import collection_schema, indexes
from app.services.resume.search.mapping import RESUME_MAPPING
from app.services.search.es_sync import business_mappings

DOCS = Path(__file__).resolve().parents[2] / "docs" / "02 功能设计" / "以岗找人"


class SearchSchemaTests(unittest.TestCase):
    def test_elasticsearch_contract(self):
        job, talent = business_mappings()
        self.assertEqual(
            json.loads((DOCS / "ES-mappings.json").read_text(encoding="utf-8")),
            {
                "tr_dev_resume": index_body(RESUME_MAPPING, 1),
                "tr_dev_talent": index_body(talent, 1, order="talent_id"),
                "tr_dev_job": index_body(job, 1, order="job_id"),
            },
        )

    def test_milvus_contract(self):
        from pymilvus import DataType

        defaults = Settings.model_fields
        reference = json.loads(
            (DOCS / "Milvus-schema.json").read_text(encoding="utf-8")
        )
        self.assertEqual(len(reference), 2)
        for domain, mode in (("talent", "document"), ("job", "query")):
            spec = reference[defaults[f"milvus_{domain}_collection"].default]
            data = collection_schema(
                domain, defaults["dashscope_embedding_dimension"].default
            ).to_dict()
            self.assertEqual(spec["database"], defaults["milvus_database"].default)
            self.assertEqual(spec["input_mode"], mode)
            self.assertFalse(spec["auto_id"] or spec["enable_dynamic_field"])
            self.assertEqual(len(spec["fields"]), len(data["fields"]))
            for field, actual in zip(spec["fields"], data["fields"], strict=True):
                self.assertEqual(field["name"], actual["name"])
                self.assertEqual(field["type"], DataType(actual["type"]).name)
                self.assertEqual(
                    field.get("is_primary", False), actual.get("is_primary", False)
                )
                self.assertEqual(field["nullable"], actual.get("nullable", False))
                self.assertEqual(field.get("index"), indexes(domain).get(field["name"]))
                for key, value in actual.get("params", {}).items():
                    self.assertEqual(field[key], value)
