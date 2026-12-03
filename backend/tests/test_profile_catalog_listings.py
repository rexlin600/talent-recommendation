import os
import unittest
from datetime import datetime
from pathlib import Path

from sqlalchemy import create_engine

from app.common.constants.talent_constants import DIMENSION_KEYS
from app.common.util.project_industry_context import work_industry_contexts
from app.dao.talent_profile import _knowledge, input_digest
from app.services.talent.profile_dimensions import generate_dimension
from app.services.talent.profile_features import occupational_features

SEEDS = Path(__file__).resolve().parents[2] / "docs/种子数据"


def listing_seed(path):
    sql = path.read_text(encoding="utf-8")
    start = sql.index("INSERT INTO kb_entity_listing")
    return sql[start : sql.index(";", start)]


def features(knowledge, facts):
    frozen = {"primary_resume_id": 1, "facts": facts, "knowledge": knowledge}
    now = datetime(2026, 12, 3)
    dims = {key: generate_dimension(key, frozen, now) for key in DIMENSION_KEYS}
    return {
        g["key"]: g["items"]
        for g in occupational_features(frozen, dims, now.date())["feature_groups"]
    }


def listing(name, rank, source):
    return {
        "listing_name": name,
        "edition_year": 2027,
        "rank_no": rank,
        "is_tied": False,
        "source_url": source,
    }


class PortraitCatalogTests(unittest.TestCase):
    def test_only_exact_rank_and_official_edition_confers_qs_band(self):
        school = {
            "label": "示例学校",
            "reference": "1",
            "id": 1,
            "qs_rank": "1-100",
            "is_211": 1,
        }
        facts = {
            "resume_education": [
                {"resume_id": 1, "id": 4, "school_id": 1, "school_name": "示例学校"}
            ]
        }

        def attributes(qs):
            entry = school | {"listings": {"QS_WUR": qs}}
            return features({"school": {"1": entry}}, facts)["education"][1]

        result = attributes(
            listing(
                "QS 世界大学排名", 100, "https://www.topuniversities.com/qs-top-uni-wur"
            )
            | {"is_tied": 1}
        )
        self.assertIn("QS 世界前100", result["value"])
        self.assertEqual(
            {f["key"]: f["value"] for f in result["fields"]}["qsRank"], "并列第 100 名"
        )
        for rank, band in (
            (1, 10),
            (10, 10),
            (11, 50),
            (50, 50),
            (51, 100),
            (100, 100),
            (101, 500),
            (500, 500),
        ):
            qs = listing("QS", rank, "https://www.topuniversities.com/qs-top-uni-wur")
            self.assertEqual(
                {f["key"]: f["value"] for f in attributes(qs)["fields"]}["qsBand"],
                f"QS{band}",
            )
        for qs in [
            listing("QS", 501, "https://www.topuniversities.com/qs-top-uni-wur"),
            listing("QS", 90, "https://topuniversities.com.invalid/test"),
            {},
        ]:
            self.assertEqual(attributes(qs)["value"], "211 工程")

    def test_verified_employment_and_work_vs_project_are_distinct(self):
        company = {
            "id": 7,
            "label": "示例乳品有限公司",
            "reference": "7",
            "listings": {
                "FORTUNE_CN_500": listing(
                    "《财富》中国500强", 56, "https://www.fortunechina.com/ranking"
                )
            },
        }
        facts = {
            "resume_work_experience": [
                {
                    "resume_id": 1,
                    "id": 9,
                    "company_id": 7,
                    "company_name": company["label"],
                    "responsibilities": "负责乳制品渠道销售。",
                },
                {
                    "resume_id": 1,
                    "id": 10,
                    "company_id": 7,
                    "company_name": "示例乳品有限公司分公司",
                    "responsibilities": "未曾从事乳制品生产。",
                },
            ],
            "resume_project_experience": [
                {
                    "resume_id": 1,
                    "id": 11,
                    "company_id": 7,
                    "company_name": company["label"],
                    "project_name": "奶制品项目",
                }
            ],
        }
        knowledge = {
            "company": {"7": company},
            "industry": {"D": {"reference": "D", "label": "乳业", "id": 8}},
            "work_industry_terms": {"乳制品": "D"},
            "project_industry_terms": {"奶制品": "D"},
        }
        items = features(knowledge, facts)["industry"]
        self.assertEqual(
            [(i["basis"], i["evidence"][0]["source_record_id"]) for i in items],
            [
                ("employer_distinction", 9),
                ("resume_industry", 9),
                ("project_context", 11),
            ],
        )
        self.assertEqual(items[0]["catalog_refs"][0]["reference"], "7")
        self.assertEqual(items[1]["catalog_refs"][0]["reference"], "D")

    def test_dairy_roles_require_actual_work_in_the_sector(self):
        for text in (
            "负责乳制品渠道销售系统开发",
            "从事乳制品生产线设备维修",
            "在乳制品行业工作经验为零",
            "任职要求：\n负责奶制品销售",
            "预计负责乳制品销售",
            "日常喝牛奶",
        ):
            self.assertEqual(
                list(work_industry_contexts({"work_content": text})), [], text
            )
        self.assertEqual(
            list(work_industry_contexts({"work_content": "从事奶制品研发业务。"})),
            [("从事奶制品研发业务", "奶制品")],
        )

    @unittest.skipUnless(
        os.getenv("RESUME_WORKFLOW_TEST_URL"), "Requires isolated migrated MySQL"
    )
    def test_listing_seeds_and_freeze_match_enabled_entities(self):
        engine = create_engine(os.environ["RESUME_WORKFLOW_TEST_URL"])
        self.addCleanup(engine.dispose)
        with engine.begin() as db:
            # Isolated schema and a rollback keep the full workflow suite independent of these fixtures.
            txn = db.begin_nested()
            try:
                db.exec_driver_sql(
                    """INSERT INTO kb_school(id,school_code,school_name,country_code,is_211,qs_rank)
                    VALUES (933001,'4131010248','上海交通大学','CN',1,'36'),
                           (933002,'9131010248','上海交通大学独立学院','CN',NULL,'1-100')"""
                )
                db.exec_driver_sql(
                    "INSERT INTO kb_company(id,company_code,company_name) VALUES (933003,'91440300192317458F','比亚迪股份有限公司'),(933004,'F01','重名企业'),(933005,'F02','重名企业')"
                )
                db.exec_driver_sql(
                    """INSERT INTO kb_industry(concept_code,concept_name,aliases,origin) VALUES ('HY999991','乳业验证','["奶制品行业","乳制品行业"]',1)"""
                )
                for filename in (
                    "07-企业名录_kb_company.sql",
                    "08-院校名录_kb_school.sql",
                ):
                    statement = listing_seed(SEEDS / filename)
                    db.exec_driver_sql(statement)
                    self.assertEqual(db.exec_driver_sql(statement).rowcount, 0)
                facts = {
                    "resume_work_experience": [
                        {
                            "id": 11,
                            "resume_id": 1,
                            "company_name": "比亚迪股份有限公司",
                            "industry_name": "奶制品",
                        },
                        {"id": 13, "resume_id": 1, "company_name": "重名企业"},
                        {
                            "id": 14,
                            "resume_id": 1,
                            "company_name": "比亚迪股份有限公司事业部",
                        },
                    ],
                    "resume_education": [
                        {
                            "id": 21,
                            "resume_id": 1,
                            "school_id": 933001,
                            "school_name": "上海交通大学",
                        },
                        {
                            "id": 22,
                            "resume_id": 1,
                            "school_id": 933002,
                            "school_name": "上海交通大学独立学院",
                        },
                    ],
                }
                kb = _knowledge(db, facts)
                self.assertEqual(
                    kb["work_employer_ids"], {"比亚迪股份有限公司": 933003}
                )
                result = features(kb, facts)
                self.assertEqual(
                    [x["basis"] for x in result["industry"]],
                    ["employer_distinction", "resume_industry"],
                )
                self.assertEqual(result["industry"][1]["label"], "乳业验证")
                attrs = [
                    x for x in result["education"] if x["basis"] == "school_directory"
                ]
                self.assertEqual(len(attrs), 1)
                self.assertIn("211", attrs[0]["value"])
                self.assertIn("36", attrs[0]["value"])
                db.exec_driver_sql(
                    "UPDATE kb_entity_listing SET state=2 WHERE catalog='company' AND entity_id=933003"
                )
                new = _knowledge(db, facts)
                self.assertNotEqual(input_digest(kb), input_digest(new))
                self.assertFalse(
                    any(
                        x["basis"] == "employer_distinction"
                        for x in features(new, facts)["industry"]
                    )
                )
            finally:
                txn.rollback()
