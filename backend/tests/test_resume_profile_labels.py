"""From platform export to both readers. Test inputs are fictional."""

import html
import json
import os
import unittest
from unittest.mock import Mock, patch
from uuid import uuid4

from sqlalchemy import text

from app.common.util.resume_file_util import SourceText
from app.common.util.resume_platform_work import (
    platform_descriptions,
    recover_platform_work,
)
from app.dao.talent.profile import _attach_label_proofs
from app.services.resume.parsing import Parser
from app.services.resume.platform_mapping import try_platform_mapping
from app.services.resume.skill_evidence import merge_evidence
from app.services.talent.profile.dimensions import WORK
from app.services.talent.profile.display import published_labels
from app.services.talent.profile.labels import Label, accepted, clips, extract_labels
from app.services.talent.profile.worker import ProfileWorker
from tests import test_knowledge_mapping_workflow, test_resume_workflow
from tests.resume_settings import ResumeTestSettings
from tests.test_portrait_labels import _DESCRIPTION, _EXPORT, _ROW, frozen


def export_document(phone="13800138000"):
    return {
        "user": {"id": 21, "name": "陈示例", "phone": phone, "cityName": "成都"},
        "candidate": {"userId": 21},
        "resume": {
            "workExperiences": [
                _EXPORT.copy(),
                {
                    "orgName": "示例家居有限公司",
                    "jobTitle": "渠道销售",
                    "timeLabel": "2019.07 - 至今",
                    "industryName": "家具/家居/办公制造",
                    "description": "负责客户开发，通过经销商和整装渠道拓展合作。跟进商务洽谈和订单转化。",
                },
            ],
            "educationExperiences": [
                {
                    "schoolName": "示例大学",
                    "educationTimeLabel": "2016.09 - 2019.07",
                    "educationLabel": "大专",
                    "major": "行政管理",
                },
            ],
            "purposes": [
                {"jobTypeLabel": job, "salaryLabel": "8千-1万/月", "location": "成都"}
                for job in ("销售代表", "销售顾问", "商务代表")
            ],
            "selfEvaluation": "熟悉经销商管理，擅长拓展合作渠道。",
        },
        "job": {"title": "门店导购", "description": "要求使用Instagram运营"},
        "operator": {"name": "李示例"},
    }


def export_text(payload):
    return (
        "陈示例\n电话："
        + payload["user"]["phone"]
        + "\n"
        + json.dumps(payload, ensure_ascii=False, indent=2)
    )


def html_file(payload):
    return (
        '<html><meta charset="utf-8"><body><pre>'
        + html.escape(export_text(payload))
        + "</pre></body></html>"
    ).encode()


class ExportLabelTests(unittest.TestCase):
    def test_export_fast_path_reads_only_resume_not_job_or_platform_hints(self):
        for cloud in (False, True):
            settings = ResumeTestSettings(resume_parser_cloud_enabled=cloud)
            parser = Parser(settings, Mock())
            with patch.object(
                parser,
                "_map_source",
                side_effect=AssertionError("unnecessary cloud call"),
            ):
                outcome = parser.parse(
                    {"file_extension": "html"}, 7, html_file(export_document())
                )
            self.assertIsNone(outcome.failure_code)
            self.assertFalse(outcome.warnings)
            profile = outcome.profile
            self.assertEqual(profile.basic.name, "陈示例")
            self.assertEqual(len(profile.contacts), 1)
            self.assertEqual(len(profile.education), 1)
            self.assertEqual(
                [entry.expected_title for entry in profile.intents],
                ["销售代表", "销售顾问", "商务代表"],
            )
            self.assertEqual(profile.intents[0].salary_min, 8000)
            self.assertEqual(len(profile.work), 2)
            self.assertEqual(profile.work[0].responsibilities, _DESCRIPTION)
            self.assertEqual(profile.work[0].position_title, "营销负责人")
            self.assertTrue(profile.work[1].is_ongoing)
            self.assertFalse(profile.skills)
            self.assertNotIn("门店导购", profile.model_dump_json())
            self.assertNotIn("Instagram", profile.model_dump_json())
            self.assertTrue(
                all(item.quote in outcome.raw_text for item in outcome.evidence)
            )
            self.assertEqual(
                [r["state"] for r in outcome.experience_coverage["rows"]],
                ["recovered"] * 2,
            )

    def test_wrong_owner_extra_sections_and_truncated_export_decline_fast_path(self):
        payload = export_document()
        raw = export_text(payload)
        for bad in (
            raw.replace('"userId": 21', '"userId": 22'),
            raw.replace('"resume": {', '"resume": {"userId": 22,'),
            raw.replace('"userId": 21', '"userId": 21, "resumeId": 70'),
            raw.replace("陈示例", "林示例", 1),
            raw.replace("13800138000", "13900139000", 1),
            raw[:-1],
            raw + raw,
            raw.replace('"orgName":', '"orgName":"重复","orgName":', 1),
        ):
            with self.subTest(size=len(bad)):
                self.assertIsNone(try_platform_mapping(SourceText(bad)))
                self.assertFalse(platform_descriptions(bad, [_ROW]))
        self.assertIsNone(
            try_platform_mapping(SourceText(raw, extraction_complete=False))
        )
        payload["resume"]["projectExperiences"] = [{"projectName": "项目另有专属映射"}]
        self.assertIsNone(try_platform_mapping(SourceText(export_text(payload))))
        self.assertFalse(
            platform_descriptions(
                json.dumps({"job": {"workExperiences": [_EXPORT]}}, ensure_ascii=False),
                [_ROW],
            )
        )

    def test_literal_evidence_cannot_be_borrowed_from_a_later_entry(self):
        payload = export_document()
        payload["resume"]["workExperiences"][1]["jobTitle"] = _EXPORT["jobTitle"]
        text = export_text(payload)
        literal = json.dumps(_EXPORT["jobTitle"], ensure_ascii=False)
        escaped = json.dumps(_EXPORT["jobTitle"], ensure_ascii=True)
        self.assertIsNotNone(try_platform_mapping(SourceText(text)))
        # The first source encodes its title differently. The next row's
        # identical decoded title cannot supply the first row's verbatim proof.
        self.assertIsNone(
            try_platform_mapping(SourceText(text.replace(literal, escaped, 1)))
        )

    def test_supplement_proof_is_scoped_to_one_missing_row_and_published_revision(self):
        data = frozen()
        row = data["facts"][WORK][0]
        row.update(
            company_name=_EXPORT["orgName"],
            position_title=_EXPORT["jobTitle"],
            start_date=_ROW["startDate"],
            end_date=_ROW["endDate"],
            responsibilities=None,
        )
        sample = {
            "id": 31,
            "raw_text": export_text(export_document()),
            "truncated": False,
            "warnings": [],
        }
        with patch("app.dao.talent.profile._original_primary") as current:
            for invalid in (
                None,
                sample | {"truncated": True},
                sample | {"warnings": ["多人简历"]},
            ):
                current.return_value = invalid
                _attach_label_proofs(None, data)
                self.assertNotIn("label_work_proofs", data)
            current.return_value = sample
            _attach_label_proofs(None, data)
            current.assert_called_with(None, 7, 4)
        self.assertIsNone(row["responsibilities"])
        for meta in (None, {"version": "experience-labels-1", "count": 0}):
            labels = published_labels(None, {"build_meta": {"labels": meta}}, data)
            tools = [label for label in labels if label.kind == "tool"]
            self.assertEqual([label.name for label in tools], ["FB", "TikTok"])
            self.assertTrue(
                all(l.clip.snapshot_id == 31 and l.clip.restored for l in tools)
            )
            shown = merge_evidence(data, [], tools)
            self.assertEqual(len(shown), 2)
            for e in shown:
                self.assertEqual(e["source_snapshot_id"], "31")
                self.assertEqual(e["source_excerpt"][e["start"] : e["end"]], e["label"])
                self.assertIsNone(e["proficiency_code"])
        proof = data["label_work_proofs"][tools[0].clip.scope]
        proof["parse_snapshot_id"] = 32
        self.assertEqual(merge_evidence(data, [], tools), [])
        proof["parse_snapshot_id"] = 31
        row["work_achievements"] = "人工录入"
        self.assertEqual(merge_evidence(data, [], tools), [])
        self.assertFalse(any(l.clip.restored for l in extract_labels(data)))
        row["work_achievements"] = None
        row["resume_id"] = 10
        row["supplement_id"] = 52
        self.assertFalse(any(l.clip.restored for l in extract_labels(data)))

    def test_enumerated_platforms_require_local_positive_use(self):
        data = frozen()
        row = data["facts"][WORK][0]
        for excerpt, expected in [
            ("使用FB、TikTok进行社媒获客", {"FB", "TikTok"}),
            (
                "熟练使用：FB, TikTok, Instagram 运营海外账号",
                {"FB", "TikTok", "Instagram"},
            ),
            ("运营 TikTok 海外账号", {"TikTok"}),
            ("掌握 Facebook / TikTok", {"Facebook", "TikTok"}),
            ("使用FB完成统计", set()),
            ("团队使用FB、TikTok运营", set()),
            ("不运营 TikTok 账号", set()),
            ("未使用 FB 进行社媒获客", set()),
            ("使用 FBX 模型制作短视频", set()),
            ("公司招聘TikTok运营经理", set()),
            ("使用Excel统计，客户的TikTok账号需要维护", {"Excel"}),
        ]:
            with self.subTest(excerpt=excerpt):
                row["responsibilities"] = excerpt
                tools = {l.name for l in extract_labels(data) if l.kind == "tool"}
                self.assertEqual(tools, expected)
                for clip in clips(data):
                    if clip.text != excerpt:
                        continue
                    for name in ("FB", "TikTok"):
                        self.assertEqual(
                            accepted(Label(clip, "tool", name, method="LLM")),
                            name in expected,
                        )

    def test_same_mention_keeps_grade_while_stale_or_other_resume_is_hidden(self):
        data = frozen()
        row = data["facts"][WORK][0]
        row["responsibilities"] = "熟练使用TikTok获客"
        entry = {
            "label": "TikTok",
            "source_table": WORK,
            "source_field": "responsibilities",
            "source_record_id": "1",
            "start": 4,
            "end": 10,
            "concept_code": None,
            "proficiency_code": 3,
            "months": 18,
            "relation": "practiced_skill",
        }
        labels = extract_labels(data)
        combined = merge_evidence(
            data, [entry, entry | {"source_record_id": "2"}], labels
        )
        result = [e for e in combined if e["label"] == "TikTok"]
        self.assertEqual(result, [entry | {"kind": "tool"}])
        scope = f"7/{WORK}/1"
        # A later review may supersede both the cached skill span and the
        # original extraction. Only the affected term and role are blocked.
        for knowledge in (
            {"talent_nonpractice_terms": {scope: ["tiktok"]}},
            {
                "archived_semantics": {
                    scope: [
                        {
                            "catalog": "skill",
                            "relation": "team_environment",
                            "rawTerm": "TikTok",
                        }
                    ]
                }
            },
        ):
            blocked = merge_evidence(data | {"knowledge": knowledge}, [entry], labels)
            self.assertNotIn("TikTok", {e["label"] for e in blocked})
            self.assertIn("客户开发", {e["label"] for e in blocked})
        row["responsibilities"] = "人工重新录入"
        self.assertFalse(
            any(e["label"] == "TikTok" for e in merge_evidence(data, [entry], labels))
        )
        row["resume_id"] = 8
        self.assertFalse(merge_evidence(data, [entry], []))


@unittest.skipUnless(
    os.getenv("RESUME_WORKFLOW_TEST_URL"), "Requires isolated MySQL and MinIO"
)
class LabelIntakeTests(unittest.TestCase):
    fixture = test_resume_workflow.ResumeWorkflowTests
    setUpClass = classmethod(fixture.setUpClass.__func__)
    delete_test_bucket = classmethod(fixture.delete_test_bucket.__func__)
    setUp = fixture.setUp
    envelope = fixture.envelope
    upload = fixture.upload
    parse = fixture.parse
    wait_for = fixture.wait_for
    detail = fixture.detail
    save = fixture.save
    mappings = test_knowledge_mapping_workflow.KnowledgeMappingWorkflowTests
    page = mappings.page
    occurrence = mappings.occurrence
    selection = mappings.selection
    request = mappings.request
    decide = mappings.decide
    aliases = mappings.aliases

    def intake(self, *, legacy=False):
        def legacy_mapping(profile, evidence, source):
            # Simulate the old parser dropping one multiline field. The
            # adopted transcript and the second role remain complete.
            recover_platform_work(profile, evidence, source)
            profile.work[0].responsibilities = None
            evidence[:] = [e for e in evidence if e.field != "work.0.responsibilities"]

        phone = "139" + str(uuid4().int)[:8]
        batch = self.upload(
            [("合成样本.html", html_file(export_document(phone)), "text/html")],
            allowed=True,
        )
        self.assertEqual(batch["acceptedCount"], 1)
        doc = batch["items"][0]["resumeId"]
        if legacy:
            with patch(
                "app.services.resume.parsing.recover_platform_work",
                side_effect=legacy_mapping,
            ):
                (before,) = self.parse([doc])
        else:
            (before,) = self.parse([doc])
        self.assertTrue(before["talentId"])
        return before

    def test_local_review_updates_both_readers_only_for_the_selected_source(self):
        first = self.intake(legacy=True)
        second = self.intake()
        worker = ProfileWorker(self.engine, "test")
        self.assertFalse(worker.build(100)["errors"])

        def codes(doc):
            detail = self.detail(doc["id"])
            self.assertEqual(doc["revision"], detail["revision"])
            skills = {
                e["label"]: e.get("conceptCode")
                for e in detail["skillEvidence"]
                if e["kind"] == "tool"
            }
            portrait = self.envelope(
                self.client.get(f"/v1/talent-portraits/{doc['talentId']}")
            )
            self.assertEqual(portrait["state"], 2)
            self.assertEqual(
                skills,
                {
                    e["label"]: e.get("conceptCode")
                    for d in portrait["dimensions"]
                    if d["key"] == "skill_method"
                    for e in d["items"]
                    if e["label"] in {"FB", "TikTok"}
                },
            )
            return skills

        pending = self.occurrence(first, "FB")
        self.assertEqual(pending["talentId"], first["talentId"])
        self.assertEqual(self.decide(self.request("ignore", pending))["applied"], 1)
        self.assertEqual(codes(first), {"FB": None, "TikTok": None})
        ignored = self.occurrence(first, "FB", "ignored")
        code = f"SK{uuid4().hex[:10].upper()}"
        with self.engine.begin() as connection:
            connection.execute(
                text(
                    "INSERT INTO kb_skill (concept_code,concept_name,skill_kind,aliases) "
                    "VALUES (:code,:name,'TOOL',JSON_ARRAY())"
                ),
                {"code": code, "name": f"合成平台{uuid4().hex[:8]}"},
            )
        request = self.request(
            "bind", ignored, targetReference=code, publishAlias=False
        )
        receipt = self.decide(request)
        self.assertEqual((receipt["applied"], receipt["conflicts"]), (1, []))
        self.assertEqual(self.decide(request), receipt)
        self.assertFalse(worker.build(100)["errors"])
        self.assertEqual(codes(first), {"FB": code, "TikTok": None})
        self.assertEqual(codes(second), {"FB": None, "TikTok": None})
        self.assertEqual(self.aliases(code), [])
        self.assertEqual(self.occurrence(first, "FB", "mapped")["reference"], code)

    def test_legacy_gap_keeps_proof_after_publication_without_rewriting_profile(self):
        before = self.intake(legacy=True)
        doc = before["id"]
        self.assertFalse(before["profile"]["work"][0].get("responsibilities"))
        worker = ProfileWorker(self.engine, "test")
        self.assertFalse(worker.build(100)["errors"])
        after = self.detail(doc)
        self.assertEqual(before["revision"], after["revision"])
        self.assertEqual(before["profile"], after["profile"])
        for detail in (before, after):
            tools = [row for row in detail["skillEvidence"] if row["kind"] == "tool"]
            self.assertEqual({t["label"] for t in tools}, {"FB", "TikTok"})
            for item in tools:
                self.assertEqual(item["sourceSnapshotId"], before["profileParseTaskId"])
                self.assertEqual(
                    item["sourceRecordId"], before["profileRecordIds"]["work"][0]
                )
                self.assertIn("运用FB、TikTok社媒引流", item["sourceExcerpt"])
        path = f"/v1/talent-portraits/{before['talentId']}"
        portrait = self.envelope(self.client.get(path))
        facts = next(
            d["items"] for d in portrait["dimensions"] if d["key"] == "skill_method"
        )
        restored = [f for f in facts if f["label"] in {"FB", "TikTok"}]
        self.assertEqual(len(restored), 2)
        for item in restored:
            self.assertIn(
                "原件补证", [f["value"] for f in item["fields"] if f["key"] == "origin"]
            )
            self.assertIn("运用FB、TikTok社媒引流", item["evidence"][0]["snippet"])
        # A manual revision must invalidate an older proof, even if the
        # user supplies a different work field and leaves duties blank.
        modified = after["profile"]
        modified["work"][0]["workContent"] = "维护采购合同"
        self.save(doc, after["revision"], modified)
        self.assertFalse(
            any(e.get("sourceExcerpt") for e in self.detail(doc)["skillEvidence"])
        )
        self.assertFalse(worker.build(100)["errors"])
        new = self.envelope(self.client.get(path))
        self.assertFalse(
            any(
                i["label"] in {"FB", "TikTok"}
                for d in new["dimensions"]
                for i in d["items"]
            )
        )

    def test_upload_publish_read_and_withdraw_stale_source(self):
        archived = self.intake()
        doc = archived["id"]
        owner = archived["talentId"]
        self.assertTrue(owner)
        self.assertEqual(len(archived["profile"]["work"]), 2)
        self.assertFalse(archived["profile"]["skills"])
        self.assertEqual(
            {e["label"] for e in archived["skillEvidence"] if e["kind"] == "tool"},
            {"FB", "TikTok"},
        )
        worker = ProfileWorker(self.engine, "test")
        self.assertFalse(worker.build(100)["errors"])
        path = f"/v1/talent-portraits/{owner}"
        portrait = self.envelope(self.client.get(path))
        self.assertEqual(portrait["state"], 2)
        facts = next(
            d["items"] for d in portrait["dimensions"] if d["key"] == "skill_method"
        )
        resume = self.detail(doc)
        entries = [e for e in resume["skillEvidence"] if e["kind"] == "tool"]
        self.assertEqual(len(entries), 2)
        source_id = resume["profileRecordIds"]["work"][0]
        for name in ("FB", "TikTok"):
            (e,) = [entry for entry in entries if entry["label"] == name]
            self.assertEqual(e["sourceRecordId"], source_id)
            self.assertFalse(e.get("sourceExcerpt"))
            self.assertEqual(_DESCRIPTION[e["start"] : e["end"]], name)
            (item,) = [f for f in facts if f["label"] == name]
            self.assertEqual(item["evidence"][0]["recordId"], source_id)
        with self.engine.connect() as db:
            signals = db.execute(
                text("""
                SELECT DISTINCT s.publish_status, ev.source_record_id, ev.parse_snapshot_id
                  FROM talent_portrait_signal s
                  JOIN talent_portrait_evidence ev
                    ON ev.profile_id = s.profile_id AND ev.profile_version = s.profile_version
                   AND ev.target_kind='signal' AND ev.target_id = s.id
                  JOIN talent_portrait p ON p.id = s.profile_id
                 WHERE p.talent_id=:owner AND s.signal_type='profile_label'
                   AND s.details_json->>'$.kind'='tool' AND s.is_deleted=0 AND ev.is_deleted=0
            """),
                {"owner": owner},
            ).all()
            self.assertEqual(
                signals,
                [("context", int(source_id), int(resume["profileParseTaskId"]))],
            )
        modified = resume["profile"]
        modified["work"][0]["responsibilities"] = "负责仓库盘点。"
        self.save(doc, resume["revision"], modified)
        self.assertFalse(
            any(
                e["label"] in {"FB", "TikTok"}
                for e in self.detail(doc)["skillEvidence"]
            )
        )
        self.assertFalse(worker.build(100)["errors"])
        renewed = self.envelope(self.client.get(path))
        self.assertEqual(renewed["state"], 2)
        self.assertFalse(
            any(
                i["label"] in {"FB", "TikTok"}
                for d in renewed["dimensions"]
                for i in d["items"]
            )
        )
