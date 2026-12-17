import json
import os
import unittest
from unittest.mock import Mock

from pydantic import ValidationError
from sqlalchemy import text

from app.core.config import Settings
from app.core.database.engine import database_engine
from app.dao.knowledge.catalog import current_lexicon_version
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.schemas.knowledge.mapping import MappingDecision, MappingOccurrence, NewTerm, TermSearch
from app.services.knowledge.mapping_catalog import (
    catalog_transaction,
    create_term,
    populate_mapping_suggestions,
    publish_alias,
    resolve_target,
    search_terms,
)
from app.services.knowledge.mapping_review import mapping_request_hash
from app.services.resume.dictionary import CATALOGS


class MappingCatalogInputTest(unittest.TestCase):
    def test_create_alias_input_is_bounded(self):
        for aliases in (["a"] * 21, ["x" * 193], ["  "]):
            with self.subTest(aliases=aliases), self.assertRaises(ValidationError):
                NewTerm(label="合成词条", aliases=aliases)
        self.assertIsNone(NewTerm(label="合成词条").aliases)

    def test_industry_selection_input_and_legacy_replay(self):
        first, second = "HYQA00000001", "HYQA00000002"
        for invalid_fields in (
            {"industryCodes": []},
            {"industryCodes": ["wrong"]},
            {"industryCodes": [first] * 51},
            {"industryCode": second, "industryCodes": [first, second]},
        ):
            with self.subTest(fields=invalid_fields), self.assertRaises(ValidationError):
                NewTerm(label="合成岗位", **invalid_fields)

        def digest(**fields):
            return mapping_request_hash(MappingDecision(
                requestKey="169a87ed-bb28-4da9-ad8a-0829bb3502a2",
                action="create", catalog="position", items=[{"id": "1", "revision": 0}],
                newTerm={"label": "合成岗位", **fields}, reason="合成审核",
            ))

        self.assertEqual(digest(industryCode=first), digest(industryCodes=[first, first]))
        self.assertEqual(digest(industryCodes=[first, second]), digest(industryCodes=[first, second, first]))
        self.assertNotEqual(digest(industryCodes=[first, second]), digest(industryCodes=[second, first]))

    def test_certificate_validity_is_optional_exclusive_and_bounded(self):
        for fields in (
            {"validityMonths": -1}, {"validityDays": 0}, {"validityDays": 65536},
            {"validityMonths": 1.5}, {"validityMonths": True},
            {"validityMonths": 0, "validityDays": 7},
        ):
            with self.subTest(fields=fields), self.assertRaises(ValidationError):
                NewTerm(label="合成证书", **fields)

        def digest(**fields):
            return mapping_request_hash(MappingDecision(
                requestKey="169a87ed-bb28-4da9-ad8a-0829bb3502a2",
                action="create", catalog="certificate", items=[{"id": "1", "revision": 0}],
                newTerm={"label": "合成证书", "certificateType": 2, **fields}, reason="合成审核",
            ))

        self.assertEqual(digest(), digest(validityMonths=None, validityDays=None))
        self.assertNotEqual(digest(), digest(validityMonths=0))
        self.assertNotEqual(digest(validityMonths=12), digest(validityDays=12))

    def test_rejects_invalid_new_term_without_writing(self):
        cases = (
            ("ethnicity", NewTerm(label="民族"), []),
            ("ethnicity", NewTerm(label="民族", code="ABC"), []),
            ("ethnicity", NewTerm(label="民族", code="ZY"), []),
            ("company", NewTerm(label="企业"), []),
            ("company", NewTerm(label="企业", code="invalid"), []),
            ("industry", NewTerm(label="行业", code="local"), []),
            ("industry", NewTerm(label="行业", industryCodes=["HYQA00000001"]), []),
            ("position", NewTerm(label="职位", code="local"), []),
            ("function", NewTerm(label="职能", code="invalid"), []),
            ("school", NewTerm(label="院校", qualifier="额外字段"), []),
            ("school", NewTerm(label="院校", validityMonths=0), []),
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
    def test_create_certificate_persists_optional_validity(self):
        engine = database_engine(Settings())
        self.addCleanup(engine.dispose)
        with engine.connect() as connection:
            ddl = connection.exec_driver_sql("SHOW CREATE TABLE kb_certificate").one()[1]
            connection.exec_driver_sql(ddl.replace("CREATE TABLE", "CREATE TEMPORARY TABLE", 1))
            connection.commit()
            for index, fields, expected in (
                (1, {}, (None, None)),
                (2, {"validityMonths": 0}, (0, None)),
                (3, {"validityMonths": 24}, (24, None)),
                (4, {"validityDays": 7}, (None, 7)),
            ):
                with self.subTest(fields=fields), catalog_transaction(connection, "certificate"):
                    ref = create_term(
                        connection, "certificate",
                        NewTerm(label=f"合成证书{index}", qualifier="合成机构", certificateType=2, **fields),
                        (), "tester",
                    )
                    row = connection.execute(
                        text("SELECT validity_months, validity_days FROM kb_certificate WHERE id=:ref"),
                        {"ref": ref},
                    ).one()
                    self.assertEqual(tuple(row), expected)

    def test_create_persists_unique_aliases_and_conflict_does_not_insert(self):
        engine = database_engine(Settings())
        self.addCleanup(engine.dispose)
        with engine.connect() as connection:
            ddl = connection.exec_driver_sql("SHOW CREATE TABLE kb_school").one()[1]
            connection.exec_driver_sql(
                ddl.replace("CREATE TABLE", "CREATE TEMPORARY TABLE", 1)
            )
            connection.commit()
            with catalog_transaction(connection, "school"):
                ref = create_term(
                    connection, "school",
                    NewTerm(label="合成院校甲", aliases=["Synthetic College", "Ｓｙｎｔｈｅｔｉｃ College", "合成院校甲"]),
                    (), "author",
                )
                alias_data = connection.execute(
                    text("SELECT aliases FROM kb_school WHERE id=:ref"), {"ref": ref}
                ).scalar_one()
                self.assertEqual(json.loads(alias_data), ["Synthetic College"])
                with self.assertRaises(BusinessError):
                    create_term(
                        connection, "school",
                        NewTerm(label="合成院校乙", aliases=["合成新别名", "synthetic college"]),
                        (), "editor",
                    )
                self.assertEqual(
                    connection.scalar(text("SELECT COUNT(*) FROM kb_school")), 1
                )

    def test_position_uses_all_active_industries_in_selection_order(self):
        engine = database_engine(Settings())
        self.addCleanup(engine.dispose)
        with engine.connect() as connection:
            for table in ("kb_industry", "kb_position"):
                ddl = connection.exec_driver_sql(f"SHOW CREATE TABLE {table}").one()[1]
                connection.exec_driver_sql(
                    ddl.replace("CREATE TABLE", "CREATE TEMPORARY TABLE", 1)
                )
            connection.commit()
            with catalog_transaction(connection, "industry"):
                first = create_term(connection, "industry", NewTerm(label="合成行业甲"), (), "author")
                second = create_term(connection, "industry", NewTerm(label="合成行业乙"), (), "author")
                disabled = create_term(connection, "industry", NewTerm(label="合成行业丙"), (), "author")
                connection.execute(text(
                    "UPDATE kb_industry SET state=2 WHERE concept_code=:ref"
                ), {"ref": disabled})
            with catalog_transaction(connection, "position"):
                ref = create_term(
                    connection, "position",
                    NewTerm(label="合成岗位甲", industryCodes=[second, first, second]),
                    (), "author",
                )
                industries = connection.execute(text(
                    "SELECT industry_json FROM kb_position WHERE concept_code=:ref"
                ), {"ref": ref}).scalar_one()
                self.assertEqual(json.loads(industries), [second, first])
                for codes in (None, [first, disabled], [first, "HYQA00000000"]):
                    with self.subTest(codes=codes), self.assertRaises(BusinessError):
                        create_term(
                            connection, "position",
                            NewTerm(label="合成岗位乙", industryCodes=codes), (), "author",
                        )
                self.assertEqual(connection.scalar(text("SELECT COUNT(*) FROM kb_position")), 1)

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
            self.assert_mapping_suggestions(connection)
            connection.rollback()
            with catalog_transaction(connection, "company"):
                self.assert_alias_conflict(connection)

    def assert_catalog_actions(self, connection):
        data = {
            "industry": ({}, ()),
            "position": ({}, ()),
            "school": ({}, ()),
            "major": ({}, ({"本科"},)),
            "company": ({"code": "911100000000000001"}, ()),
            "function": ({}, ()),
            "skill": ({"qualifier": "TOOL"}, ({"TOOL"},)),
            "language": ({"languageTag": "小语种"}, ()),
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
                before = current_lexicon_version(connection)
                ref = create_term(connection, catalog, term, qualifiers, "author")
                self.assertEqual(current_lexicon_version(connection), before + 1)
                refs[catalog] = ref
                self.assertEqual(
                    resolve_target(connection, catalog, ref, qualifiers), ref
                )
                alias = f"合成别名_{catalog}"
                publish_alias(connection, catalog, ref, alias, qualifiers, "reviewer")
                publish_alias(connection, catalog, ref, alias, qualifiers, "reviewer")
                # Publishing the same spelling twice changes only one effective term.
                self.assertEqual(current_lexicon_version(connection), before + 2)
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

    def assert_mapping_suggestions(self, connection):
        connection.execute(
            text("""
                INSERT INTO kb_skill(concept_code, concept_name, skill_kind, aliases, state)
                VALUES ('SKQA00000001', '合成停用词条', 'TOOL', NULL, 2),
                       ('SKQA00000002', '合成工具甲', 'TOOL', JSON_ARRAY('合成歧义词'), 1),
                       ('SKQA00000003', '合成工具乙', 'TOOL', JSON_ARRAY('合成歧义词'), 1)
            """)
        )
        cases = (
            ("合成词条 skill", ["TOOL"], True, "bind"),
            ("合成别名_skill", ["TOOL"], True, "bind"),
            ("合成别名_skill", ["METHOD"], True, "defer"),
            ("合成歧义词", ["TOOL"], True, "defer"),
            ("合成工具", ["TOOL"], True, "defer"),
            ("合成停用词条", ["TOOL"], True, "defer"),
            ("新合成词条", ["TOOL"], True, "create"),
            ("合成词条 skill", ["TOOL"], False, None),
        )
        items = [
            MappingOccurrence(
                id=str(index),
                revision=0,
                current=True,
                editable=editable,
                confirmed=False,
                candidate_name="合成样本",
                catalog="skill",
                path="skills.0.conceptCode",
                source_field="skills.0.skillName",
                original=original,
                term_key=original,
                qualifiers=qualifiers,
                status="pending" if editable else "mapped",
            )
            for index, (original, qualifiers, editable, _) in enumerate(cases, 1)
        ]
        populate_mapping_suggestions(connection, items)
        self.assertEqual(
            [item.suggestion.action if item.suggestion else None for item in items],
            [action for *_, action in cases],
        )
        self.assertEqual(items[0].suggestion.target, items[1].suggestion.target)
        self.assertEqual(items[0].suggestion.target.label, "合成词条 skill")
        self.assertEqual(items[0].suggestion.target.qualifier, "TOOL")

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
