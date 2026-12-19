"""Catalog-owned create persists DDL fields, aliases, and validated relations."""

import os
import unittest
from uuid import uuid4

from sqlalchemy import create_engine, select

from app.common.util.knowledge_code import PREFIXES, valid_code
from app.exception.errors import BusinessError
from app.models.knowledge.catalog import CATALOGS
from app.schemas.knowledge.management import CreateEntry
from app.services.knowledge.management import create


@unittest.skipUnless(
    os.environ.get("RESUME_WORKFLOW_TEST_URL"), "Requires isolated MySQL"
)
class CatalogCreateTests(unittest.TestCase):
    def request(self, cat, name, *, attrs=None, term=None, links=None, aliases=()):
        return CreateEntry(
            catalog=cat,
            request_key=uuid4(),
            reason="测试新增词条",
            term={"label": name, **(term or {})},
            attributes=attrs or {},
            relations=links or {},
            aliases=list(aliases),
        )

    def test_catalog_specific_attributes_are_persisted(self):
        engine = create_engine(os.environ["RESUME_WORKFLOW_TEST_URL"])
        self.addCleanup(engine.dispose)
        token = uuid4().hex[:12]
        with engine.connect() as connection:

            def store(cat, attrs=None, term=None, links=None, aliases=()):
                req = self.request(
                    cat,
                    cat + token + str((attrs or {}).get("source", "")),
                    attrs=attrs,
                    term=term,
                    links=links,
                    aliases=aliases,
                )
                result = create(connection, req, "test")
                self.assertEqual(create(connection, req, "test"), result)
                spec = CATALOGS[cat]
                row = (
                    connection.execute(
                        select(spec.table).where(
                            spec.table.c[spec.reference] == result["reference"]
                        )
                    )
                    .mappings()
                    .one()
                )
                connection.rollback()
                for key, val in (attrs or {}).items():
                    self.assertEqual(row[key], val)
                self.assertEqual(row["origin"], 4)
                if cat in PREFIXES:
                    column = "major_code" if cat == "major" else "concept_code"
                    self.assertTrue(valid_code(cat, row[column]))
                return result["reference"], row

            industry, _ = store("industry", {"source": 10, "level_no": 2})
            with self.assertRaises(ValueError):
                store("function", {"level_no": 2})
            school, school_row = store(
                "school",
                {"country_code": "CN", "is_985": 0, "qs_rank": "=50", "qs_year": 2026},
            )
            _, major = store(
                "major",
                {"level_no": 2},
                {"qualifier": "本科"},
                {"school_json": [school]},
            )
            self.assertEqual(major["school_json"], [school_row["school_code"]])
            _, position = store(
                "position",
                {"level_no": 2, "description": "处理合成岗位的日常职责"},
                links={"industry_json": [industry]},
            )
            for removed in ("function_json", "related_json", "relation_rules"):
                self.assertNotIn(removed, position)
            self.assertEqual(position["description"], "处理合成岗位的日常职责")
            self.assertEqual(position["industry_json"], [industry])
            self.assertEqual(position["source"], 100)
            for source in (10, 100):
                _, selected = store(
                    "position", {"source": source}, links={"industry_json": [industry]}
                )
                self.assertEqual(selected["source"], source)
            store("industry", {"source": 100})
            for catalog, source in (("position", 99), ("industry", 99)):
                with self.subTest(catalog=catalog, source=source):
                    request = self.request(
                        catalog, f"非法来源{catalog}{token}", attrs={"source": source},
                        links={"industry_json": [industry]} if catalog == "position" else None,
                    )
                    with engine.connect() as attempt, self.assertRaises(BusinessError):
                        create(attempt, request, "test-catalog")

            alias = "合成别名" + token
            _, skill = store(
                "skill",
                {"description": "合成释义"},
                {"qualifier": "SKILL"},
                aliases=[alias],
            )
            self.assertEqual(skill["aliases"], [alias])
            self.assertNotIn("review_note", skill)
            self.assertNotIn("popularity", skill)
            _, language = store("language", {}, {"language_tag": "小语种"})
            self.assertEqual(language["language_tag"], "小语种")
            store(
                "certificate",
                {"usage_scope": 2, "validity_months": 36},
                {"qualifier": "合成机构", "certificate_type": 2},
                {"industry_json": [industry]},
            )
            store(
                "company",
                {"main_business": "合成主营业务"},
                {"code": "913100" + token.upper()},
                {"industry_json": [industry]},
            )
            with self.assertRaises(BusinessError):
                store("company", {"fortune_cn_year": 2026}, {"code": "913101" + token.upper()})

            for attributes, aliases in [
                ({"origin": 2}, ()),
                ({"popularity": 256}, ()),
                ({}, (alias,)),
            ]:
                with self.subTest(attributes=attributes, aliases=aliases):
                    bad = self.request(
                        "skill",
                        "无效词条" + token,
                        attrs=attributes,
                        term={"qualifier": "SKILL"},
                        aliases=aliases,
                    )
                    with self.assertRaises(BusinessError):
                        create(connection, bad, "test")
                    kb = CATALOGS["skill"].table
                    self.assertIsNone(
                        connection.scalar(
                            select(kb.c.id).where(kb.c.concept_name == bad.term.label)
                        )
                    )
                    connection.rollback()
