import json
import os
import unittest
from unittest.mock import Mock

from app.core.config import Settings
from app.core.database.engine import database_engine
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.schemas.resume.mapping import NewTerm, TermSearch
from app.services.resume.dictionary import CATALOGS
from app.services.resume.mapping_catalog import (
    catalog_transaction,
    create_term,
    publish_alias,
    resolve_target,
    search_terms,
)
from sqlalchemy import text


class MappingCatalogInputTest(unittest.TestCase):
    def test_rejects_invalid_new_term_without_writing(self):
        cases = (
            ("ethnicity", NewTerm(label="民族"), []),
            ("ethnicity", NewTerm(label="民族", code="ABC"), []),
            ("company", NewTerm(label="企业"), []),
            ("company", NewTerm(label="企业", code="invalid"), []),
            ("industry", NewTerm(label="行业", code="local"), []),
            ("position", NewTerm(label="职位", code="local"), []),
            ("function", NewTerm(label="职能", code="invalid"), []),
            ("school", NewTerm(label="院校", qualifier="额外字段"), []),
            ("major", NewTerm(label="专业", qualifier="本科"), [{"研究生"}]),
            ("skill", NewTerm(label="技能", qualifier="SKILL"), [{"TOOL"}]),
            ("skill", NewTerm(label="技能"), [{"SKILL", "METHOD"}]),
            ("language", NewTerm(label="语种", code="lang-invalid"), []),
            ("certificate", NewTerm(label="证书", certificateType=2), []),
            (
                "certificate",
                NewTerm(label="证书", qualifier="机构", certificateType=4),
                [],
            ),
        )
        for catalog, term, qualifiers in cases:
            with self.subTest(catalog=catalog):
                connection = Mock()
                with self.assertRaises(BusinessError) as raised:
                    create_term(connection, catalog, term, qualifiers, "tester")
                self.assertEqual(raised.exception.code, ErrorCode.INVALID_REQUEST)
                connection.execute.assert_not_called()


@unittest.skipUnless(os.getenv("RESUME_DAO_MYSQL_TEST") == "1", "requires Docker MySQL")
class MappingCatalogMySQLTest(unittest.TestCase):
    def test_supported_catalogs_and_alias_ambiguity(self):
        engine = database_engine(Settings())
        self.addCleanup(engine.dispose)
        with engine.connect() as connection:
            for catalog in CATALOGS.values():
                ddl = connection.exec_driver_sql(
                    f"SHOW CREATE TABLE {catalog.name}"
                ).one()[1]
                connection.exec_driver_sql(
                    ddl.replace("CREATE TABLE", "CREATE TEMPORARY TABLE", 1)
                )
            connection.commit()
            self.assert_catalog_actions(connection)
            connection.rollback()
            with catalog_transaction(connection, "company"):
                self.assert_alias_conflict(connection)

    def assert_catalog_actions(self, connection):
        data = {
            "ethnicity": ({"code": "ZY"}, ()),
            "industry": ({}, ()),
            "position": ({}, ()),
            "school": ({}, ()),
            "major": ({}, ({"本科"},)),
            "company": ({"code": "911100000000000001"}, ()),
            "function": ({}, ()),
            "skill": ({"qualifier": "TOOL"}, ({"TOOL"},)),
            "language": ({}, ()),
            "certificate": ({"certificateType": 2}, ({"合成发证机构"},)),
        }
        refs = {}
        for catalog, (fields, qualifiers) in data.items():
            with (
                self.subTest(catalog=catalog),
                catalog_transaction(connection, catalog),
            ):
                if catalog == "position":
                    fields = {"industryCode": refs["industry"]}
                term = NewTerm(label=f"合成词条 {catalog}", **fields)
                ref = create_term(connection, catalog, term, qualifiers, "author")
                refs[catalog] = ref
                self.assertEqual(
                    resolve_target(connection, catalog, ref, qualifiers), ref
                )
                alias = f"合成别名_{catalog}"
                publish_alias(connection, catalog, ref, alias, qualifiers, "reviewer")
                publish_alias(connection, catalog, ref, alias, qualifiers, "reviewer")
                result = search_terms(
                    connection, catalog, alias, TermSearch(catalog=catalog, pageSize=1)
                )
                self.assertEqual(result.total, 1)
                self.assertEqual(result.items[0].reference, ref)
                self.assertEqual(
                    search_terms(
                        connection, catalog, "%", TermSearch(catalog=catalog)
                    ).total,
                    0,
                )
                with self.assertRaises(BusinessError):
                    create_term(connection, catalog, term, qualifiers, "duplicate")
                spec = CATALOGS[catalog]
                row = connection.execute(
                    text(
                        f"SELECT created_by, updated_by FROM {spec.name} "
                        f"WHERE {spec.reference}=:ref"
                    ),
                    {"ref": ref},
                ).one()
                self.assertEqual(tuple(row), ("author", "reviewer"))
        industries = connection.execute(
            text("SELECT industry_json FROM kb_position WHERE concept_code=:ref"),
            {"ref": refs["position"]},
        ).scalar_one()
        self.assertEqual(json.loads(industries), [refs["industry"]])

    def assert_alias_conflict(self, connection):
        first = create_term(
            connection,
            "company",
            NewTerm(label="标准企业甲", code="911100000000000002"),
            (),
            "author",
        )
        second = create_term(
            connection,
            "company",
            NewTerm(label="标准企业乙", code="911100000000000003"),
            (),
            "author",
        )
        publish_alias(connection, "company", first, "宽　字 别名", (), "reviewer")
        with self.assertRaises(BusinessError):
            publish_alias(connection, "company", second, "宽 字 别名", (), "reviewer")
        connection.execute(
            text("UPDATE kb_company SET state=2 WHERE id=:ref"), {"ref": first}
        )
        with self.assertRaises(BusinessError):
            resolve_target(connection, "company", first, ())
        publish_alias(connection, "company", second, "宽 字 别名", (), "reviewer")
        result = search_terms(
            connection, "company", "宽 字", TermSearch(catalog="company")
        )
        self.assertEqual([row.reference for row in result.items], [second])
        connection.execute(
            text(
                "INSERT INTO kb_company(company_name, company_code) "
                "VALUES (:name, :code)"
            ),
            {"name": "标准企业乙", "code": "911100000000000004"},
        )
        with self.assertRaises(BusinessError):
            publish_alias(connection, "company", second, "标准企业乙", (), "reviewer")
