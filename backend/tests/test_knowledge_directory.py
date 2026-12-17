"""Directory facets and direct children should be computed before pagination."""

import unittest
from unittest.mock import patch

from sqlalchemy import create_engine

from app.dao.knowledge import directory
from app.exception.errors import BusinessError
from app.models.knowledge import CATALOGS
from app.schemas.knowledge.directory import DirectoryResult
from app.schemas.knowledge.management import DirectoryQuery
from app.services.knowledge.service import KnowledgeService


class DirectoryTests(unittest.TestCase):
    def setUp(self):
        engine = create_engine("sqlite://")
        self.addCleanup(engine.dispose)
        self.connection = engine.connect()
        self.addCleanup(self.connection.close)
        skill = CATALOGS["skill"]
        self.enterContext(patch.dict(CATALOGS, {"skill": skill}, clear=True))
        self.enterContext(patch.object(directory, "_counts", return_value={}))
        columns = ", ".join(column.name for column in skill.table.columns)
        self.connection.exec_driver_sql(f"CREATE TABLE kb_skill ({columns})")
        self.connection.exec_driver_sql(
            "INSERT INTO kb_skill (id, concept_code, concept_name, skill_kind, "
            "parent_code, state, origin, is_deleted, catalog_revision, updated_at) "
            "VALUES (?, ?, ?, ?, ?, ?, 4, ?, 1, '2026-12-10 10:00:00')",
            [
                (1, "a", "运营", "SKILL", None, 1, 0),
                (2, "b", "运营经验", "EXPERIENCE", "a", 1, 0),
                (3, "c", "项目经验", "EXPERIENCE", "a", 1, 0),
                (4, "d", "业务分析", "METHOD", "a", 3, 0),
                (5, "e", "已删除", "TOOL", "a", 1, 1),
                (6, "f", "子项", "TOOL", "d", 1, 0),
            ],
        )

    def directory(self, **params):
        query = DirectoryQuery(catalog="skill", **params)
        data = directory.directory(self.connection, query, None)
        return DirectoryResult.model_validate(data)

    def test_skill_counts_ignore_page_and_category_but_follow_other_filters(self):
        page = self.directory(
            parentCode="a", state="1", skillKind="EXPERIENCE", pageSize=1, pageNo=2
        )
        self.assertEqual(page.catalogs, {"skill": 4})
        self.assertEqual(page.total, 2)
        self.assertEqual(page.skill_kind_counts, {"EXPERIENCE": 2})
        self.assertEqual([item.reference for item in page.items], ["b"])
        self.assertEqual(page.items[0].relations["parent_code"].labels, ["运营"])
        empty = self.directory(parentCode="a", skillKind="TOOL")
        self.assertEqual(empty.total, 0)
        self.assertEqual(empty.items, [])
        self.assertEqual(empty.skill_kind_counts, {"EXPERIENCE": 2, "METHOD": 1})

    def test_catalog_sidebar_counts_follow_state_not_other_filters(self):
        self.assertEqual(self.directory().catalogs, {"skill": 5})
        self.assertEqual(self.directory(state="2").catalogs, {"skill": 0})
        pending = self.directory(state="3", parentCode="a")
        self.assertEqual(pending.catalogs, {"skill": 1})
        self.assertEqual(pending.state_counts, {"1": 2, "2": 0, "3": 1})
        self.assertEqual(pending.total, 1)
        self.assertEqual([item.state for item in pending.items], [3])

    def test_only_direct_undeleted_children_count(self):
        page = self.directory(skillKind="SKILL")
        self.assertEqual(page.items[0].child_count, 3)
        children = self.directory(parentCode="a")
        self.assertEqual(children.total, 3)
        self.assertEqual({item.reference for item in children.items}, {"b", "c", "d"})

    def test_filters_require_compatible_catalog(self):
        service = KnowledgeService(self.connection.engine, None, None)
        for params in ({"skillKind": "TOOL"}, {"catalog": "school", "parentCode": "a"}):
            with self.assertRaises(BusinessError):
                service.list_directory(DirectoryQuery(**params))


class PositionSourceDirectoryTests(unittest.TestCase):
    def test_source_filters_rows_and_totals_before_pagination(self):
        position = CATALOGS["position"]
        engine = create_engine("sqlite://")
        self.addCleanup(engine.dispose)
        self.enterContext(patch.dict(CATALOGS, {"position": position}, clear=True))
        self.enterContext(patch.object(directory, "_counts", return_value={}))
        with engine.connect() as connection:
            columns = ", ".join(column.name for column in position.table.columns)
            connection.exec_driver_sql(f"CREATE TABLE kb_position ({columns})")
            connection.exec_driver_sql(
                "INSERT INTO kb_position (id, concept_code, concept_name, source, "
                "level_no, state, origin, is_deleted, catalog_revision, industry_json, updated_at) "
                "VALUES (?, ?, ?, ?, 1, 1, ?, 0, 1, '[]', '2026-12-10 10:00:00')",
                [(1, "a", "岗位甲", 10, 4), (2, "b", "岗位乙", 100, 4),
                 (3, "c", "岗位丙", 11, 1), (4, "d", "岗位丁", 10, 1)],
            )
            for code, page, refs, total in (
                ("10", 2, ["d"], 2), ("100", 1, ["b"], 1), ("11", 1, ["c"], 1)
            ):
                with self.subTest(source=code):
                    query = DirectoryQuery(catalog="position", source=code, pageNo=page, pageSize=1)
                    result = DirectoryResult.model_validate(directory.directory(connection, query, None))
                    self.assertEqual(result.total, total)
                    self.assertEqual([item.reference for item in result.items], refs)

    def test_source_is_position_only(self):
        service = KnowledgeService(None, None, None)
        for catalog in ("skill", None):
            with self.assertRaises(BusinessError):
                service.list_directory(DirectoryQuery(catalog=catalog, source="10"))


class LanguageDirectoryTests(unittest.TestCase):
    def test_language_kind_and_named_direct_children_are_paginated(self):
        language = CATALOGS["language"]
        engine = create_engine("sqlite://")
        self.addCleanup(engine.dispose)
        self.enterContext(patch.dict(CATALOGS, {"language": language}, clear=True))
        self.enterContext(patch.object(directory, "_counts", return_value={}))
        with engine.connect() as connection:
            columns = ", ".join(column.name for column in language.table.columns)
            connection.exec_driver_sql(f"CREATE TABLE kb_language ({columns})")
            values = [(1, "A", "合成母语", None, "大语种", 0)]
            values += [(i + 2, f"B{i}", f"方言 {i}", "A", "方言", 0) for i in range(6)]
            values += [(8, "C", "无关子级", "B0", "小语种", 0), (9, "D", "已删除", "A", None, 1)]
            connection.exec_driver_sql(
                "INSERT INTO kb_language (id, concept_code, concept_name, parent_code, "
                "language_tag, is_deleted, state, origin, catalog_revision, updated_at) "
                "VALUES (?, ?, ?, ?, ?, ?, 1, 4, 1, '2026-12-10 10:00:00')", values,
            )

            def fetch(**kwargs):
                query = DirectoryQuery(catalog="language", **kwargs)
                return DirectoryResult.model_validate(directory.directory(connection, query, None))

            item = fetch().items[0]
            self.assertEqual(item.fields["language_tag"], "大语种")
            self.assertEqual(item.child_count, 6)
            self.assertEqual(item.relations["direct_children"].refs, ["B0", "B1", "B2", "B3"])
            self.assertEqual(item.relations["direct_children"].labels, [f"方言 {i}" for i in range(4)])
            children = fetch(parentCode="A", pageSize=5, pageNo=2)
            self.assertEqual(children.total, 6)
            self.assertEqual(children.items[0].relations["parent_code"].labels, ["合成母语"])
            filtered = fetch(languageTag="方言", pageSize=5, pageNo=2)
            self.assertEqual(filtered.total, 6)
            self.assertEqual([r.reference for r in filtered.items], ["B5"])
            self.assertEqual(set(filtered.language_kinds), {"大语种", "方言", "小语种"})
            self.assertEqual(fetch(languageTag="标准语").total, 0)
