"""核对实体、业务别名和初始化 DDL，测试只读取隔离库的元数据。"""

import os
import unittest
from importlib import import_module
from pkgutil import walk_packages
from typing import get_args

from sqlalchemy import Table, UniqueConstraint, create_engine, inspect

from app import models
from app.models.knowledge import CATALOGS
from app.models.knowledge.catalog import relation_fields
from app.schemas.knowledge.mapping import CatalogName


class ModelContractTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.tables = {
            item
            for info in walk_packages(models.__path__, models.__name__ + ".")
            for item in vars(import_module(info.name)).values()
            if isinstance(item, Table)
        }

    def test_table_and_column_comments(self):
        self.assertTrue(self.tables)
        for table in self.tables:
            self.assertTrue(table.comment, table.name)
            for column in table.columns:
                self.assertTrue(column.comment, str(column))

    def test_directory_fields_belong_to_declared_catalog(self):
        self.assertEqual(set(get_args(CatalogName)), set(CATALOGS))
        for name, spec in CATALOGS.items():
            with self.subTest(catalog=name):
                self.assertIn(spec.reference, spec.table.c)
                self.assertIn(spec.label, spec.table.c)
                if spec.qualifier:
                    self.assertIn(spec.qualifier, spec.table.c)
                for field, (_, target) in relation_fields(name).items():
                    self.assertIn(field, spec.table.c)
                    self.assertIn(target, CATALOGS)

    @unittest.skipUnless(os.getenv("RESUME_WORKFLOW_TEST_URL"), "Needs isolated MySQL")
    def test_mappings_match_installed_schema(self):
        engine = create_engine(os.environ["RESUME_WORKFLOW_TEST_URL"])
        self.addCleanup(engine.dispose)
        with engine.connect() as connection:
            db = inspect(connection)
            self.assertEqual({t.name for t in self.tables}, set(db.get_table_names()))
            for table in self.tables:
                with self.subTest(table=table.name):
                    # 共享解析表在不同域下的 Column.key 各异，SQL 使用物理列名。
                    columns = db.get_columns(table.name)
                    self.assertEqual(
                        {
                            c.name: (c.nullable, c.computed is not None)
                            for c in table.columns
                        },
                        {c["name"]: (c["nullable"], "computed" in c) for c in columns},
                    )
                    self.assertEqual(
                        [c.name for c in table.primary_key],
                        db.get_pk_constraint(table.name)["constrained_columns"],
                    )
                    self.assertEqual(
                        {
                            idx.name: (bool(idx.unique), [c.name for c in idx.columns])
                            for idx in table.indexes
                        }
                        | {
                            # MySQL 将表级唯一约束也作为唯一索引返回。
                            key.name: (True, [c.name for c in key.columns])
                            for key in table.constraints
                            if isinstance(key, UniqueConstraint)
                        },
                        {
                            idx["name"]: (bool(idx["unique"]), idx["column_names"])
                            for idx in db.get_indexes(table.name)
                        },
                    )
