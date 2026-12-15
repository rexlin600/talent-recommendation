import unittest
from datetime import datetime
from unittest.mock import MagicMock, Mock, patch

from fastapi.testclient import TestClient
from sqlalchemy import create_engine

from app.apps.web.main import create_app
from app.common.enums.talent_enums import ProfileState
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.schemas.talent.profile import RebuildPortrait
from app.services.talent.profile import service as profile
from app.services.talent.profile.display import portrait_tags, published_findings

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
_URL = "/v1/talent-portraits/8"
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
            "app.services.talent.service.get_profile",
            return_value=profile._base(_BASE),
        ) as get:
            self.assertEqual(self.client.get("/v1/talent-portraits/00").status_code, 422)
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

    def test_rebuild_validates_versions_and_defaults_reason(self):
        with patch(
            "app.services.talent.service.rebuild_profile",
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
            without_note = {
                key: value for key, value in _ACTION.items() if key != "reason"
            }
            self.assertEqual(
                self.client.post(_URL + "/rebuild", json=without_note).status_code, 200
            )
            self.assertEqual(rebuild.call_args.args[2].reason, "重新生成")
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
            patch.object(profile, "freeze_inputs", return_value={"knowledge": {}}),
            patch.object(profile, "generate_dimensions", return_value=dims),
            patch.object(profile, "summarize", return_value=summary),
            patch.object(
                profile, "current_publications", return_value={8: publication}
            ),
            patch.object(
                profile,
                "restore_published_semantics",
                side_effect=lambda connection, publication, inputs: inputs,
            ),
            patch.object(profile, "occupational_facts"),
            patch.object(profile, "portrait_tags", return_value=[]),
            patch.object(
                profile, "published_findings", return_value=([], [], {}, None)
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

    def test_labels_read_source_evidence_and_findings_match_the_published_edition(self):
        engine = create_engine("sqlite://")
        self.addCleanup(engine.dispose)
        manifest = {
            "knowledge": {},
            "sources": [
                {"resume_id": 9, "revision": 4},
                {"resume_id": 10, "revision": 3},
            ],
            "supplement_ids": [7],
        }
        raw = {
            "source_type": "resume_skill",
            "source_record_id": 6,
            "source_resume_id": 9,
            "snippet": "新工具",
        }
        dimensions = {
            "skill_method": [
                {
                    "evidence": [raw],
                    "projections": [
                        {
                            "kind": "tag",
                            "values": {
                                "tag_type": 11,
                                "tag_name": "新工具",
                                "concept_code": None,
                            },
                        },
                    ],
                }
            ]
        }
        with engine.begin() as c:
            c.exec_driver_sql(
                "create table talent_portrait_finding (id int, profile_id int, profile_version int, facet_code text, finding_key blob, evidence_digest blob, method text, producer_key text, verdict text, display_order int, finding_type int, finding_code text, severity int, review_status int, reviewed_by text, reviewed_at datetime, title text, finding_text text, created_by text, created_at datetime, updated_by text, updated_at datetime, is_deleted int)"
            )
            c.exec_driver_sql(
                "create table talent_portrait_evidence (id int, profile_id int, profile_version int, target_kind text, target_id int, is_deleted int, source_type text, source_record_id int, source_resume_id int, source_revision int, redacted_snippet text, supplement_id int, source_field text, source_locator text, evidence_role text)"
            )
            c.exec_driver_sql(
                "insert into talent_portrait_finding (id,profile_id,profile_version,finding_type,finding_code,title,finding_text,is_deleted,display_order) values (1,8,4,1,'PRACTICE','Python 实践','使用 Python 开发',0,0),(2,8,3,1,'OLD','旧结果','旧结果',0,0)"
            )
            c.exec_driver_sql(
                "insert into talent_portrait_evidence values (1,8,4,'finding',1,0,'resume_work_experience',12,10,3,'Python 开发',null,null,null,'support'),(2,8,3,'finding',1,0,'resume_work_experience',12,10,3,'旧版本',null,null,null,'support'),(3,8,4,'finding',1,0,'resume_work_experience',12,10,2,'过期修订',null,null,null,'support')"
            )
            c.exec_driver_sql(
                "create table audit_kb_mapping_occurrence (id int, subject_type text, subject_id int, is_active bool, source_resume_id int, source_field text, catalog text, term_key text, path text, status text)"
            )
            c.exec_driver_sql(
                "insert into audit_kb_mapping_occurrence values (1,'talent',8,1,9,'resume_skill.6','skill','新工具','portrait.skill.abc','pending'),(2,'talent',9,1,9,'resume_skill.6','skill','新工具','other','ignored')"
            )
            (tag,) = portrait_tags(
                c, 8, manifest, dimensions, {}, {("resume_skill", 9, 6): "7"}
            )
            strengths, _, _, _ = published_findings(
                c, {"profile_id": 8, "profile_version": 4, "source_manifest": manifest}
            )
        self.assertEqual(
            (tag.name, tag.review.path, tag.review.resume_id),
            ("新工具", "portrait.skill.abc", "9"),
        )
        (tag_ref,) = tag.evidence
        self.assertEqual((tag_ref.supplement_id, tag_ref.revision), ("7", 4))
        (strength,) = strengths
        (ref,) = strength.evidence
        self.assertEqual((ref.snippet, ref.revision), ("Python 开发", 3))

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
