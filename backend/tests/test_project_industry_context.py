import os
import unittest
from datetime import datetime

from sqlalchemy.pool import NullPool

from app.common.util.project_industry_context import (
    project_contexts,
    resolve_catalog_terms,
)
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.dao.talent.profile import _knowledge
from app.services.talent.profile.dimensions import generate_dimension


class ProjectIndustryContextTests(unittest.TestCase):
    def test_only_explicit_product_descriptions_and_domain_contexts(self):
        row = {
            "project_name": "春天",
            "project_content": "所属行业：电子商务。项目是一款美妆系列产品。服务于仓储物流行业的客户。",
        }
        groups = dict(project_contexts(row))
        self.assertIn("电子商务", groups["所属行业：电子商务"])
        self.assertIn("美妆", groups["项目是一款美妆系列产品"])
        self.assertIn("仓储物流", groups["服务于仓储物流行业的客户"])
        for example in (
            "不是一款游戏",
            "希望进入电商行业",
            "竞品是一款游戏",
            "参与人员喜欢玩游戏",
            "尚未面向化妆品行业",
            "从未服务于电子游戏行业",
            "仅研究竞品，一款电子游戏",
            "未来可能转型，服务于电子游戏行业",
        ):
            self.assertFalse(list(project_contexts({"project_content": example})))
        self.assertFalse(
            list(
                project_contexts(
                    {"project_name": "未参与的项目", "project_content": "一款游戏"}
                )
            )
        )

    def test_exact_names_dominate_and_ambiguous_aliases_are_omitted(self):
        rows = [
            {
                "concept_code": "A",
                "concept_name": "化妆品",
                "aliases": ["美妆行业", "共享名"],
            },
            {
                "concept_code": "B",
                "concept_name": "其他",
                "aliases": ["化妆品", "共享名"],
            },
        ]
        self.assertEqual(
            resolve_catalog_terms(["化妆品", "美妆", "共享名", "无记录"], rows),
            {"美妆": "A", "化妆品": "A"},
        )

    @unittest.skipUnless(
        os.environ.get("RESUME_DAO_MYSQL_TEST") == "1", "Requires configured MySQL"
    )
    def test_frozen_project_context_uses_active_catalog_and_exact_source(self):
        engine = database_engine(Settings(), poolclass=NullPool)
        self.addCleanup(engine.dispose)
        with engine.connect() as db:
            db.exec_driver_sql(
                "CREATE TEMPORARY TABLE kb_industry (id INT, concept_code VARCHAR(16),"
                "concept_name VARCHAR(64),aliases JSON,state INT,is_deleted INT,level_no INT)"
            )
            db.exec_driver_sql(
                """INSERT INTO kb_industry VALUES (1,'A','化妆品','["美妆行业"]',1,0,1),
                (2,'B','游戏','[]',0,0,1),(3,'C','仓储物流','[]',1,1,1)"""
            )
            row = {
                "id": 4,
                "resume_id": 1,
                "project_name": "示范项目",
                "project_content": "该项目是一款美妆系列产品。所属行业：游戏。面向仓储物流行业。",
            }
            facts = {"resume_project_experience": [row]}
            kb = _knowledge(db, facts)
            self.assertEqual(kb["project_industry_terms"], {"美妆": "A"})
            items = generate_dimension(
                "industry_company",
                {"primary_resume_id": 1, "knowledge": kb, "facts": facts},
                datetime(2026, 1, 1),
            )
            # The confirmed project keeps its disclosed sectors when the catalog
            # entry is disabled or deleted. Only the active alias gets a code.
            by_label = {item["label"]: item for item in items}
            self.assertEqual(
                {label: item["concept_code"] for label, item in by_label.items()},
                {"化妆品": "A", "游戏": None, "仓储物流": None},
            )
            self.assertTrue(
                all(item["facts"]["origin"] == "project_context" for item in items)
            )
            self.assertEqual(
                by_label["化妆品"]["evidence"][0],
                {
                    "source_type": "resume_project_experience",
                    "source_resume_id": 1,
                    "source_record_id": 4,
                    "snippet": "该项目是一款美妆系列产品",
                },
            )
