"""Contract checks for the offline job projection and ES-only workspace reads."""

import json
import unittest
from datetime import UTC, date, datetime
from decimal import Decimal
from types import SimpleNamespace
from unittest.mock import Mock, patch

from app.common.enums.job_enums import JobStatus
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.schemas.recommendation.workspace import (
    RecommendationCriterion,
    RecommendationProjectSearch,
)
from app.services.job.search import documents as jobs
from app.services.recommendation import es_jobs as projects


class StoredCriterionTests(unittest.TestCase):
    def test_previous_scope_hint_is_readable_but_does_not_become_a_gate(self):
        for key in ("project_scope_pending", "projectScopePending"):
            source = {"text": "项目经历", "tier": "preferred", key: True}
            item = RecommendationCriterion.model_validate(source)
            self.assertFalse(item.project_requirement)
            self.assertEqual(item.tier, "preferred")
            self.assertIn(key, source)
            self.assertNotIn(key, item.model_dump())
        with self.assertRaises(ValueError):
            RecommendationCriterion.model_validate(
                {"text": "项目经历", "tier": "preferred", "undefined_flag": True}
            )


def publication(**changes):
    fields = {
        "id": 5,
        "tenant_id": 0,
        "now": datetime(2026, 6, 1, 8),
        "facts_token": 3,
        "status": JobStatus.RECRUITING,
        "valid_until": None,
        "company_name": "示例企业",
        "title": "门店销售",
        "confirmed_at": datetime(2026, 5, 30, 12),
        "change_token": "v1",
        "facet_version": 1,
        "parse_snapshot_id": 33,
        "open_headcount": 2,
        "planned_headcount": 5,
    }
    return SimpleNamespace(**(fields | changes))


class RecommendationJobDocuments(unittest.TestCase):
    def setUp(self):
        self.summary = self.enterContext(patch.object(jobs, "_summary"))
        self.store = SimpleNamespace(
            get=Mock(),
            client=Mock(),
            jobs="sample-jobs",
            now=datetime(2026, 6, 1, tzinfo=UTC),
        )

    def project(self, row):
        self.summary.return_value = row
        doc = jobs.job_document(object(), 5, self.store.now.date())
        if doc is not None:
            self.assertLessEqual(doc.keys(), jobs.JOB_MAPPING["properties"].keys())
        self.store.get.return_value = json.loads(json.dumps(doc))
        return self.store.get.return_value

    def test_stopped_and_missing_jobs_do_not_expose_criteria(self):
        for row in (
            None,
            publication(status=JobStatus.CLOSED),
            publication(valid_until=datetime(2026, 6, 1, 8)),
        ):
            with self.subTest(row=row):
                doc = self.project(row)
                if row:
                    self.assertEqual(doc["job_id"], 5)
                    self.assertFalse(doc["ready"])
                    self.assertNotIn("requirements", doc)
                else:
                    self.assertIsNone(doc)
                with self.assertRaises(BusinessError) as cm:
                    projects.get_project(self.store, 5)
                self.assertEqual(cm.exception.code, ErrorCode.NOT_FOUND)

    def test_active_but_unpublished_and_expiring_projects(self):
        doc = self.project(
            publication(change_token=None, valid_until=datetime(2026, 6, 1, 8, 0, 1))
        )
        self.assertFalse(projects.get_project(self.store, 5).ready)
        self.assertIsNone(projects.get_project(self.store, 5).criteria)
        with self.assertRaises(BusinessError) as cm:
            projects.require_job(self.store, 5)
        self.assertEqual(cm.exception.code, ErrorCode.VERSION_CONFLICT)
        self.assertFalse(jobs.active_job(dict(doc, tenant_id=1), self.store.now))
        self.store.now = datetime(2026, 6, 1, 0, 0, 1, tzinfo=UTC)
        self.assertFalse(jobs.active_job(doc, self.store.now))
        with self.assertRaises(BusinessError):
            projects.get_project(self.store, 5)

    def test_legacy_basic_fields_show_both_cities_and_only_explicit_travel(self):
        doc = self.project(publication(change_token=None))
        doc["ready"] = doc["project"]["ready"] = True
        travel = {"kind": "travel", "entries": []}
        doc["criteria"] = {
            "hard": [],
            "preferred": [],
            "bonus": [],
            "basic_requirements": [{"kind": "current_location", "entries": []}, travel],
        }

        def fields():
            return {
                f.kind: f.entries
                for f in projects.get_project(self.store, 5).criteria.basic_requirements
            }

        self.assertEqual(fields(), {"expected_city": [], "current_location": []})
        travel["entries"].append(
            {"label": "须能出差", "tier": "hard", "use": "qualification"}
        )
        self.assertEqual(fields()["travel"][0].label, "须能出差")

    def test_complete_inputs_survive_a_json_round_trip(self):
        header = {
            "job_id": 5,
            "title": "门店销售",
            "confirmed_at": datetime(2026, 5, 30, 12),
            "salary_min": Decimal("6200.50"),
            "expected_start_date": date(2026, 6, 9),
            "position_family_codes": frozenset({"p2", "p1"}),
            "industry_neighbors": {"i1": frozenset({"i2"})},
            "occupational_target": {
                "positions": [
                    {
                        "label": "门店销售",
                        "concept_code": "P01",
                        "evidence": {
                            "source_table": "job_basic",
                            "source_id": "5",
                            "field": "title",
                            "quote": "门店销售",
                        },
                    }
                ],
                "industries": [],
                "work_content": [],
            },
        }
        requirements = [
            {
                "id": 10,
                "kind": "education",
                "label": "高中",
                "tier": "hard",
                "basis": "explicit",
                "unit": "degree",
                "min_value": Decimal("1.00"),
                "use_gate": True,
            }
        ]
        expansions = {("position", "p1"): [("position", "p2", "RELATED", False)]}
        with (
            patch.object(
                jobs, "read_job_requirements", return_value=(header, requirements)
            ),
            patch.object(jobs, "current_lexicon_version", return_value=9),
            patch.object(jobs, "requirement_expansions", return_value=expansions),
            patch.object(jobs, "approved_skill_refs", return_value=["s1"]),
            patch.object(jobs, "job_hints", return_value={}),
        ):
            doc = self.project(publication())
        self.assertEqual(doc["skill_refs"], ["s1"])
        self.assertIn("门店销售", doc["lexical_terms"])
        self.assertIn("position:P01", doc["concepts"])
        self.assertTrue(doc["query_tokens"]["position"])
        self.assertEqual(
            jobs.decode_job(doc),
            (header | {"comparison_lexicon_version": 9}, requirements, expansions),
        )
        self.assertEqual(
            projects.get_project(self.store, 5).criteria.hard, ["高中及以上"]
        )
        self.assertEqual(self.store.get.call_args.args, ("sample-jobs", "5"))

    def test_es_filter_escapes_literals_and_limits_payload(self):
        self.store.client.search.return_value = {
            "hits": {
                "total": {"value": 21},
                "hits": [{"_source": {"project": {"id": "8"}}}],
            }
        }
        self.assertEqual(
            projects.list_projects(
                self.store,
                RecommendationProjectSearch(search=" *?_100% ", pageNo=2, pageSize=20),
            ),
            ([{"id": "8"}], 21),
        )
        query = self.store.client.search.call_args.kwargs
        self.assertEqual(query["source_includes"], ["project"])
        self.assertEqual(query["from_"], 20)
        self.assertFalse(query["allow_partial_search_results"])
        filters = query["query"]["bool"]["filter"]
        self.assertIn({"term": {"tenant_id": 0}}, filters)
        self.assertIn({"term": {"status": 2}}, filters)
        for clause, name in zip(
            filters[-1]["bool"]["should"],
            ("title.keyword", "company.keyword"),
            strict=True,
        ):
            self.assertEqual(clause["wildcard"][name]["value"], r"*\*\?_100%*")
        self.store.client.search.return_value = {"timed_out": True}
        with self.assertRaises(BusinessError) as cm:
            projects.list_jobs(self.store, "CRM")
        self.assertEqual(cm.exception.code, ErrorCode.DEPENDENCY_UNAVAILABLE)

    def test_deep_pagination_uses_single_sort_and_no_offset_after_cursor(self):
        def hits(**query):
            size = query["size"]
            top = (query["search_after"] or [10052])[0]
            if query["search_after"]:
                self.assertFalse(query.get("from_"))
            return {
                "hits": {
                    "total": {"value": 10051},
                    "hits": [
                        {"sort": [k], "_source": {"project": {"id": str(k)}}}
                        for k in range(top - 1, max(0, top - size - 1), -1)
                    ],
                }
            }

        self.store.client.search.side_effect = hits
        rows, total = projects.list_projects(
            self.store, RecommendationProjectSearch(pageNo=201, pageSize=50)
        )
        self.assertEqual(total, 10051)
        self.assertEqual([r["id"] for r in rows], [str(i) for i in range(51, 1, -1)])
