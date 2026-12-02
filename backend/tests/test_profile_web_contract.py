import unittest
from datetime import datetime
from unittest.mock import MagicMock, Mock, patch

from app.apps.web.main import create_app
from app.common.enums.talent_enums import ProfileState
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.schemas.talent_profile import RebuildPortrait
from app.services.talent import profile
from fastapi.testclient import TestClient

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

    def test_available_edition_serialization_uses_public_fields_and_frozen_revision(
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
        edition = {
            "dimensions": dims,
            "summary": {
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
            },
            "created_at": datetime(2026, 1, 1),
            "assessed_at": datetime(2026, 1, 1),
            "source_manifest": {"sources": [{"resume_id": 5, "revision": 9}]},
        }
        with (
            patch.object(profile, "_row", return_value=_BASE),
            patch.object(profile, "current_editions", return_value={8: edition}),
            patch.object(profile, "read_version", return_value=edition),
        ):
            data = profile.get_profile(MagicMock(), 8).model_dump(by_alias=True)
        self.assertEqual(len(data["dimensions"]), 7)
        skill = next(dim for dim in data["dimensions"] if dim["key"] == "skill_method")
        self.assertEqual(skill["score"], 2)
        self.assertEqual(skill["items"][0]["disclosedLevel"], 3)
        self.assertNotIn("private_score", skill["items"][0])
        self.assertEqual(
            data["strengths"][0]["evidence"][0],
            {
                "resumeId": "5",
                "recordId": "6",
                "revision": 9,
                "sourceType": "resume_skill",
                "snippet": "运维自动化",
            },
        )
        self.assertTrue(
            all(dim["score"] is None for dim in data["dimensions"] if not dim["items"])
        )

    def test_unavailable_source_hides_old_evidence_and_version_mismatch_never_writes(
        self,
    ):
        with (
            patch.object(profile, "_row", return_value=_BASE),
            patch.object(profile, "current_editions", return_value={}),
            patch.object(profile, "read_version") as read,
        ):
            data = profile.get_profile(MagicMock(), 8)
            self.assertEqual(
                (data.state, data.dimensions, data.strengths),
                (ProfileState.UPDATE_PENDING, [], []),
            )
            read.assert_not_called()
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
