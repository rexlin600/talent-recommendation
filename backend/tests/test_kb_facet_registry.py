import unittest

from app.common.facets import RECOMMENDATION_FACETS
from app.services.recommendation.job_fit import (
    catalog_criteria,
    published_hard_requirement,
)


class RecommendationFacetRegistryTest(unittest.TestCase):
    def test_recommendation_registry_contains_only_matching_facets(self):
        codes = set(RECOMMENDATION_FACETS)
        self.assertTrue(
            {
                "BASIC.EDU_LEVEL",
                "BASIC.EDU_STUDY_MODE",
                "SKILL.USED",
                "INTENT.CITY",
                "INTENT.TRAVEL",
                "COMPANY.ATTR",
            }
            <= codes
        )
        self.assertTrue(
            {
                "ROLE.FUNCTION",
                "INTENT.FUNCTION",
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

    def test_non_basic_requirements_never_gate_even_on_old_versions(self):
        for code, kind, label in (
            ("BASIC.STAGE", "candidate_stage", "仅面向特定招录批次"),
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
            self.assertFalse(published_hard_requirement(hard))
            criteria = list(
                catalog_criteria(
                    {"portrait_token": "test"}, [hard], enforce_published_hard=True
                )
            )
            self.assertFalse(any(rule.required for rule in criteria))
