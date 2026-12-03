import unittest
from datetime import datetime
from unittest.mock import MagicMock, Mock, patch

from fastapi.testclient import TestClient
from sqlalchemy import create_engine

from app.apps.web.main import create_app
from app.common.enums.talent_enums import ProfileState
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.schemas.talent_profile import ProfileEvidence, ProfileFinding, RebuildPortrait
from app.services.talent import profile
from app.services.talent.profile_display import published_tags_and_strengths

_BASE = {
    "id": 8,
    "version": 3,
    "profile_state": ProfileState.AVAILABLE,
    "profile_version": 2,
    "primary_resume_id": 5,
    "state": 1,
}
_ACTION = {
    "expectedTalentVersion": 3,
    "expectedProfileVersion": 2,
    "reason": "  复核职业经历  ",
}
_URL = "/v1/talents/8/profile"
_REF = {
    "source_resume_id": 5,
    "source_type": "resume_skill",
    "source_record_id": 6,
    "snippet": "运维自动化",
}


class ProfileWebContractTests(unittest.TestCase):
    def setUp(self):
        self.service = Mock()
        self.client = self.enterContext(TestClient(create_app(self.service)))

    def test_profile_response_and_id_validation(self):
        with patch(
            "app.apps.web.api.talent_api.get_profile", return_value=profile._base(_BASE)
        ) as get:
            self.assertEqual(self.client.get("/v1/talents/00/profile").status_code, 422)
            self.assertEqual(
                self.client.get(_URL, params={"profileVersion": 1}).status_code, 422
            )
            get.assert_not_called()
            response = self.client.get(_URL)
            get.assert_called_once_with(self.service.engine, 8)
            self.assertEqual(response.status_code, 200, response.text)
            self.assertEqual(response.headers["cache-control"], "no-store")
            data = response.json()["data"]
            self.assertEqual(data["talentId"], "8")
            self.assertEqual(
                (data["profileVersion"], data["primaryResumeId"]), (2, "5")
            )
            self.assertNotIn("inputDigest", data)

    def test_rebuild_requires_strict_versions_and_reason(self):
        with patch(
            "app.apps.web.api.talent_api.rebuild_profile",
            return_value=profile._base(_BASE),
        ) as rebuild:
            for changes in (
                {"expectedProfileVersion": "2"},
                {"expectedTalentVersion": True},
                {"reason": " "},
                {"actor": "override"},
            ):
                self.assertEqual(
                    self.client.post(
                        _URL + "/rebuild", json=_ACTION | changes
                    ).status_code,
                    422,
                )
            rebuild.assert_not_called()
            self.assertEqual(
                self.client.post(_URL + "/rebuild", json=_ACTION).status_code, 200
            )
            rebuild.assert_called_once_with(
                self.service.engine,
                8,
                RebuildPortrait.model_validate(_ACTION),
                self.service.settings.resume_actor,
            )
            rebuild.side_effect = BusinessError(ErrorCode.VERSION_CONFLICT)
            self.assertEqual(
                self.client.post(_URL + "/rebuild", json=_ACTION).status_code, 409
            )

    def test_available_portrait_serialization_uses_public_fields_and_frozen_revision(
        self,
    ):
        dims = {key: [] for key in profile.DIMENSION_LABELS}
        dims["skill_method"] = [
            {
                "label": "自动化",
                "detail": "部署",
                "private_score": 100,
                "facts": {"proficiency_code": 3},
                "evidence": [_REF],
            }
        ]
        findings = [
            {
                "code": "SKILL",
                "title": "技能",
                "detail": "运维自动化",
                "evidence": [_REF],
            }
        ]
        publication = {
            "assessed_at": datetime(2026, 1, 1),
            "generated_at": datetime(2026, 1, 1),
            "risk_rule_version": None,
            "risk_assessed_on": None,
            "risk_employment_gap": None,
            "risk_date_conflict": None,
            "risk_industry_change": None,
            "risk_frequent_moves": None,
            "summary_text": "旧版描述",
            "generator_version": "previous-version",
            "source_manifest": {"sources": [{"resume_id": 5, "revision": 9}]},
        }
        summary = {
            "summary_text": "运维经验",
            "strengths": findings,
            "risks": [],
            "dimensions": {
                key: {
                    "score": 2 if key == "skill_method" else None,
                    "basis": "1条证据",
                }
                for key in dims
            },
        }
        with (
            patch.object(profile, "_row", return_value=_BASE),
            patch.object(profile, "freeze_inputs", return_value={}),
            patch.object(profile, "generate_dimensions", return_value=dims),
            patch.object(profile, "summarize", return_value=summary),
            patch.object(
                profile, "current_publications", return_value={8: publication}
            ),
            patch.object(
                profile,
                "published_tags_and_strengths",
                return_value=(
                    [],
                    [
                        ProfileFinding(
                            code="SKILL",
                            title="旧版描述",
                            detail="旧版描述",
                            evidence=[
                                ProfileEvidence(
                                    resume_id="5",
                                    revision=9,
                                    source_type="resume_skill",
                                    record_id="6",
                                    snippet="运维自动化",
                                )
                            ],
                        )
                    ],
                ),
            ),
        ):
            data = profile.get_profile(MagicMock(), 8).model_dump(by_alias=True)
        self.assertEqual(len(data["dimensions"]), 7)
        self.assertEqual(len(data["coverageScores"]), 7)
        coverage = {axis["key"]: axis for axis in data["coverageScores"]}
        self.assertEqual(coverage["basic"]["total"], 10)
        self.assertEqual(coverage["skill_method"]["score"], 0.3)
        skill = next(dim for dim in data["dimensions"] if dim["key"] == "skill_method")
        self.assertEqual(skill["score"], 2)
        self.assertEqual(skill["items"][0]["disclosedLevel"], 3)
        self.assertNotIn("private_score", skill["items"][0])
        self.assertEqual(data["summaryText"], "运维经验")
        self.assertEqual(
            data["strengths"][0]["evidence"][0],
            {
                "resumeId": "5",
                "recordId": "6",
                "revision": 9,
                "sourceType": "resume_skill",
                "snippet": "运维自动化",
                "supplementId": None,
                "confidence": None,
            },
        )
        self.assertTrue(
            all(dim["score"] is None for dim in data["dimensions"] if not dim["items"])
        )

    def test_published_label_and_statement_read_their_own_evidence(self):
        engine = create_engine("sqlite://")
        self.addCleanup(engine.dispose)
        with engine.begin() as c:
            c.exec_driver_sql(
                "create table talent_profile_tag (id int, talent_id int, tag_type int, tag_name text, concept_code text, attribute_json text, is_deleted int)"
            )
            c.exec_driver_sql(
                "create table talent_profile_finding (id int, talent_id int, finding_type int, finding_code text, title text, finding_text text, is_deleted int)"
            )
            c.exec_driver_sql(
                "create table talent_profile_evidence (id int, item_type text, item_id int, talent_id int, source_type text, source_record_id int, source_resume_id int, evidence_snippet text, supplement_id int, confidence numeric, is_deleted int)"
            )
            c.exec_driver_sql(
                "insert into talent_profile_tag values (1,8,11,'Python','PY',null,0),(2,8,11,'新工具',null,null,0),(3,9,11,'其他人才',null,null,0),(4,8,14,'QS50',null,?,0)",
                ('[{"kind":"qs_rank","label":"QS50","detail":"2027 年 · 第 36 名"}]',),
            )
            c.exec_driver_sql(
                "insert into talent_profile_finding values (1,8,1,'PRACTICE','Python 实践','使用 Python 开发',0)"
            )
            c.exec_driver_sql(
                "insert into talent_profile_evidence values (1,'talent_profile_tag',1,8,'resume_skill',5,9,'Python',7,1,0),(2,'talent_profile_finding',1,8,'resume_work_experience',12,10,'Python 开发',null,null,0),(3,'talent_profile_tag',1,9,'resume_skill',1,9,'其他人才',null,1,0)"
            )
            c.exec_driver_sql(
                "insert into talent_profile_evidence values (4,'talent_profile_tag',2,8,'resume_skill',6,9,'新工具',null,1,0)"
            )
            c.exec_driver_sql(
                "create table kb_mapping_occurrence (id int, subject_type text, subject_id int, is_active bool, source_resume_id int, source_field text, catalog text, term_key text, path text, status text)"
            )
            c.exec_driver_sql(
                "insert into kb_mapping_occurrence values (1,'talent',8,1,9,'resume_skill.6','skill','新工具','portrait.skill.abc','pending'),(2,'talent',9,1,9,'resume_skill.6','skill','新工具','other','ignored')"
            )
            tags, strengths = published_tags_and_strengths(
                c,
                8,
                {
                    "knowledge": {},
                    "sources": [
                        {"resume_id": 9, "revision": 4},
                        {"resume_id": 10, "revision": 3},
                    ],
                },
            )
        self.assertEqual(
            [(tag.name, tag.concept_code) for tag in tags],
            [("Python", "PY"), ("新工具", None), ("QS50", None)],
        )
        self.assertEqual(tags[2].attributes[0].detail, "2027 年 · 第 36 名")
        (proof,) = tags[0].evidence
        self.assertEqual(
            (proof.supplement_id, proof.confidence, proof.revision), ("7", 1.0, 4)
        )
        self.assertEqual(strengths[0].evidence[0].snippet, "Python 开发")
        self.assertIsNone(strengths[0].evidence[0].confidence)
        self.assertIsNone(tags[0].review)
        self.assertEqual(tags[1].review.path, "portrait.skill.abc")
        self.assertEqual(tags[1].review.resume_id, "9")

    def test_unavailable_source_hides_stored_facts_and_version_mismatch_never_writes(
        self,
    ):
        with (
            patch.object(profile, "_row", return_value=_BASE),
            patch.object(profile, "freeze_inputs") as frozen,
            patch.object(profile, "current_publications", return_value={}),
        ):
            data = profile.get_profile(MagicMock(), 8)
            self.assertEqual(
                (data.state, data.dimensions, data.strengths),
                (ProfileState.UPDATE_PENDING, [], []),
            )
            frozen.assert_not_called()
        with (
            patch.object(profile, "_row", return_value=_BASE),
            patch.object(profile, "lock_talents"),
            patch.object(profile, "mark_profile_pending") as queue,
            patch.object(profile, "write_operation_log") as audit,
        ):
            request = RebuildPortrait.model_validate(
                _ACTION | {"expectedTalentVersion": 1}
            )
            with self.assertRaises(BusinessError) as failed:
                profile.rebuild_profile(MagicMock(), 8, request, "test")
            self.assertEqual(failed.exception.code, ErrorCode.VERSION_CONFLICT)
            queue.assert_not_called()
            audit.assert_not_called()
