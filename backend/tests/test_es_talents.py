"""The ES document must be enough to verify a person without reading MySQL."""

import json
import unittest
from datetime import date
from unittest.mock import Mock, patch

from sqlalchemy import create_engine

from app.schemas.recommendation.workspace import RecommendationProfileSummary
from app.schemas.talent.occupational_facts import OccupationalFacts
from app.schemas.talent.profile import ProfileEvidence
from app.services.recommendation.demographic_qualification import PublishedDemographics
from app.services.recommendation.occupational_index import query_tokens
from app.services.talent.profile.facet_projection import PublishedMatchFacts
from app.services.talent.search import documents as es_talents


class ProjectedTalentTests(unittest.TestCase):
    def setUp(self):
        source = {
            "resume_id": "75",
            "revision": 3,
            "record_id": "89",
            "source_type": "resume_work_experience",
            "snippet": "销售代表",
        }
        self.facts = PublishedMatchFacts(
            feature_groups=[],
            occupational_facts=OccupationalFacts(
                experiences=[
                    {
                        "source": source,
                        "position": "销售代表",
                        "kind": "work",
                        "historical": False,
                        "skills": [],
                        "industries": [],
                    }
                ],
                industry_durations=[],
                credentials=[],
                job_intent_options=[
                    {
                        "source": dict(source, source_type="resume_intent"),
                        "travel_acceptance": answer,
                        "max_travel_days_per_month": days,
                        "location": {"code": city},
                        "available_on": date(2027, 1, 10),
                    }
                    for city, answer, days in (
                        ("440300", True, 8),
                        ("310000", False, 0),
                    )
                ],
            ),
            total_work_months=36,
            work_evidence=[ProfileEvidence(**source)],
            facet_version=1,
            lexicon_version=2,
        )
        self.publication = {
            "talent_id": 10,
            "profile_id": 12,
            "profile_version": 9,
            "published_resume_id": 75,
            "published_resume_revision": 3,
            "source_manifest": {"sources": [{"resume_id": 75}, {"resume_id": 90}]},
        }

    def encode(self, person):
        return es_talents._encode_talent(
            {"id": 10, "retention_until": date(2027, 2, 4), "next_recheck_on": None},
            self.publication,
            12,
            self.facts,
            person,
            ("王某", RecommendationProfileSummary(age=18)),
        )

    def test_source_round_trip_keeps_evidence_intents_and_date_precision(self):
        basics = PublishedDemographics(
            75,
            3,
            1,
            birth_year=1996,
            birth_month=1,
            birth_day=10,
            current_location_raw="São Paulo, Brasil",
        )
        document = json.loads(json.dumps(self.encode(basics)))
        self.assertEqual(document["retention_until"], "2027-02-04")
        self.assertEqual(document["source_resume_ids"], [75, 90])
        self.assertEqual(document["work_months"], 36)
        self.assertIsNone(document["gender_code"])
        self.assertIsNone(document["education_level"])
        self.assertNotIn("age", document["card"]["profile_summary"])
        self.assertFalse(set(document) - es_talents.TALENT_MAPPING["properties"].keys())
        for key in ("card", "facts", "basics"):
            self.assertFalse(es_talents.TALENT_MAPPING["properties"][key]["enabled"])
        keys = query_tokens({"title": "销售代表"}, [])["position"]
        self.assertTrue(keys.intersection(document["position_tokens"]))
        self.assertEqual(
            [
                (r["city_code"], r["travel_acceptance"], r["max_travel_days_per_month"])
                for r in document["intents"]
            ],
            [("440300", True, 8), ("310000", False, 0)],
        )
        for day, age in ((9, 30), (10, 31)):
            facts, personal, name, summary = es_talents.decode_talent(
                document, date(2027, 1, day)
            )
            self.assertEqual(facts, self.facts)
            self.assertEqual(personal, basics)
            self.assertEqual((name, summary.age), ("王某", age))

    def test_no_basic_record_and_misplaced_contact(self):
        doc = self.encode(None)
        _, basics, _, summary = es_talents.decode_talent(doc, date(2027, 1, 10))
        self.assertIsNone(basics)
        self.assertIsNone(summary.age)
        bad = PublishedDemographics(75, 3, 1, current_location="test@example.org")
        self.assertNotIn("test@example.org", json.dumps(self.encode(bad)))

    def test_inactive_or_invalid_publication_returns_no_document(self):
        with (
            patch.object(es_talents, "candidate_rows", return_value=[{"id": 10}]),
            patch.object(es_talents, "current_publications", return_value={}),
        ):
            connection = Mock()
            self.assertEqual(
                es_talents.talent_documents(connection, [10], date(2026, 12, 12)), {}
            )
            connection.execute.assert_not_called()

    def test_only_skills_with_proof_from_the_exact_edition_are_indexed(self):
        engine = create_engine("sqlite://")
        self.addCleanup(engine.dispose)
        with engine.begin() as db:
            db.exec_driver_sql(
                "CREATE TABLE talent_portrait_signal (id, profile_id, profile_version, "
                "concept_code, catalog_type, signal_type, publish_status, is_deleted, details_json)"
            )
            db.exec_driver_sql(
                "CREATE TABLE talent_portrait_evidence (id, profile_id, profile_version, "
                "target_id, target_kind, redacted_snippet, is_deleted)"
            )
            for key, category in enumerate(
                (
                    "practiced_skill",
                    "self_reported_skill",
                    "team_environment",
                    "practiced_skill",
                    "practiced_skill",
                ),
                1,
            ):
                db.exec_driver_sql(
                    "INSERT INTO talent_portrait_signal VALUES (?,12,9,?,"
                    "'skill','facet_fact','published',0,?)",
                    (key, f"S{key}", json.dumps({"relationship": category})),
                )
                db.exec_driver_sql(
                    "INSERT INTO talent_portrait_evidence VALUES (?,12,?,?,'signal',?,0)",
                    (key, 8 if key == 4 else 9, key, "" if key == 5 else "有证据"),
                )
            all_codes, practiced = es_talents._skill_codes(db, [(12, 9)])
            self.assertEqual(all_codes[12, 9], {"S1", "S2"})
            self.assertEqual(practiced[12, 9], {"S1"})
