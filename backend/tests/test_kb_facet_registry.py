import unittest

from sqlalchemy import create_engine, insert, select, update

from app.common.facets import FACETS, LEGACY_FACET_NAMES, RECOMMENDATION_FACETS
from app.models.knowledge import kb_facet
from app.services.concepts import facet_registry_rows, prune_kb_facets, seed_facets
from app.services.talent.job_fit import catalog_criteria, published_hard_requirement


class RecommendationFacetRegistryTest(unittest.TestCase):
    def setUp(self):
        self.engine = create_engine("sqlite://")
        self.addCleanup(self.engine.dispose)
        with self.engine.begin() as connection:
            connection.exec_driver_sql(
                "CREATE TABLE kb_facet ("
                "version INTEGER, facet_code TEXT, facet_name TEXT, dimension TEXT, "
                "pair_kind TEXT, value_kind TEXT, comparator TEXT, catalogs JSON, "
                "allowed_uses JSON, qualifier TEXT, unit TEXT, "
                "PRIMARY KEY(version, facet_code))"
            )

    @staticmethod
    def legacy_registry():
        rows = facet_registry_rows(FACETS)
        for code, name in LEGACY_FACET_NAMES.items():
            rows[code]["facet_name"] = name
        return rows

    def test_new_seed_has_only_recommendation_facets(self):
        with self.engine.begin() as connection:
            seed_facets(connection)
            seed_facets(connection)
            codes = set(connection.scalars(select(kb_facet.c.facet_code)))
        self.assertEqual(codes, set(RECOMMENDATION_FACETS))
        self.assertTrue(
            {
                "BASIC.EDU_LEVEL",
                "BASIC.EDU_STUDY_MODE",
                "ROLE.FUNCTION",
                "SKILL.USED",
                "INTENT.CITY",
                "INTENT.FUNCTION",
                "INTENT.TRAVEL",
                "COMPANY.ATTR",
            }
            <= codes
        )
        self.assertTrue(
            {
                "BASIC.SCHOOL",
                "BASIC.SCHOOL_ATTR",
                "BASIC.STAGE",
                "BASIC.EDU_ADMISSION",
                "CRED.HONOR",
                "MISC.NOTE",
                "INTENT.ACTIVITY",
                "ROLE.SENIORITY",
                "COMPLIANCE.CONTACTABLE",
            }.isdisjoint(codes)
        )
        self.assertFalse(any(code.startswith("RISK.") for code in codes))

    def test_preview_apply_reapply_and_preserve_old_hard_gates(self):
        older = self.legacy_registry()
        expected = facet_registry_rows(RECOMMENDATION_FACETS)
        with self.engine.begin() as connection:
            connection.execute(insert(kb_facet), list(older.values()))
            self.assertEqual(
                set(prune_kb_facets(connection)["would_rename"]),
                set(LEGACY_FACET_NAMES),
            )
            self.assertEqual(
                set(prune_kb_facets(connection)["would_remove"]),
                older.keys() - expected.keys(),
            )
            self.assertEqual(
                set(connection.scalars(select(kb_facet.c.facet_code))), set(older)
            )
            self.assertEqual(
                set(prune_kb_facets(connection, apply=True)["removed"]),
                older.keys() - expected.keys(),
            )
            self.assertEqual(
                connection.scalar(
                    select(kb_facet.c.facet_name).where(
                        kb_facet.c.facet_code == "BASIC.EDU_LEVEL"
                    )
                ),
                "学历",
            )
            self.assertEqual(prune_kb_facets(connection, apply=True)["renamed"], {})
            self.assertEqual(prune_kb_facets(connection, apply=True)["removed"], [])
            seed_facets(connection)
        for code, kind, label in (
            ("BASIC.STAGE", "candidate_stage", "不接受应届生"),
            ("BASIC.EDU_ADMISSION", "education_mode", "必须统招"),
        ):
            hard = {
                "id": 1,
                "facet_code": code,
                "kind": kind,
                "label": label,
                "tier": "hard",
                "basis": "explicit",
                "use_gate": False,
            }
            self.assertTrue(published_hard_requirement(hard))
            [criterion] = catalog_criteria(
                {"portrait_token": "test"}, [hard], enforce_published_hard=True
            )
            self.assertTrue(criterion.required)
            self.assertEqual(criterion.kind, "review")

    def test_reject_unknown_version_or_changed_metadata_without_deleting(self):
        older = self.legacy_registry()
        with self.engine.begin() as connection:
            connection.execute(insert(kb_facet), list(older.values()))
            connection.execute(
                update(kb_facet)
                .where(kb_facet.c.facet_code == "MISC.NOTE")
                .values(facet_name="changed")
            )
            with self.assertRaisesRegex(ValueError, "未执行清理"):
                prune_kb_facets(connection, apply=True)
            self.assertEqual(
                len(connection.scalars(select(kb_facet.c.facet_code)).all()), len(older)
            )
            connection.execute(
                insert(kb_facet).values(older["MISC.NOTE"] | {"version": 2})
            )
            with self.assertRaisesRegex(ValueError, "未知字段字典版本"):
                prune_kb_facets(connection)
