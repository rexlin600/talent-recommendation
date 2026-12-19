"""Regression for PDF reading order, bounded skills and real campus employment."""

import json
import os
import unittest
from io import BytesIO
from time import monotonic
from unittest.mock import Mock, patch
from uuid import uuid4

import httpx
from pypdf import PdfReader, PdfWriter
from pypdf.generic import DecodedStreamObject, DictionaryObject, NameObject
from sqlalchemy import create_engine, text

from app.common.util.resume_disclosures import disclosures
from app.common.util.resume_file_util import SourceText, detect_format
from app.common.util.resume_mapping_util import (
    restore_paired_pdf_rows,
    validate_structured_mapping,
)
from app.common.util.resume_pdf import pdf_source
from app.common.util.resume_pdf_order import PageCoordinates, order_conflict
from app.common.util.resume_recovery import validate_extracted_profile
from app.exception.resume_errors import CloudError
from app.schemas.resume.response import EvidenceItem
from app.services.resume.cloud import CloudResume
from app.services.resume.parsing import Parser
from app.services.resume.skill_evidence import original_disclosures
from app.services.talent.profile.dimensions import WORK
from app.services.talent.profile.labels import extract_labels
from app.services.talent.profile.worker import ProfileWorker
from tests import test_knowledge_mapping_workflow, test_resume_workflow
from tests.resume_settings import ResumeTestSettings


def synthetic_pdf(phone="13900001111"):
    # A PDF can paint its columns independently from top to bottom. The text
    # layer's next line after the *job* dates is the university, not the brand.
    cells = [
        (30, 785, "姓名：陈示例"),
        (30, 765, f"电话：{phone}"),
        (30, 735, "教育经历"),
        (30, 715, "2018.09 - 2022.06"),
        (30, 665, "工作经历"),
        (30, 645, "2023.12 - 2024.05"),
        (210, 715, "甲大学"),
        (210, 695, "信息与计算科学 | 本科"),
        (210, 645, "DemoLab"),
        (210, 625, "销售顾问（内容运营）"),
        (30, 605, "独立完成门店鞋包服饰穿搭实拍，撰写小红书图文脚本与种草文案。"),
        (30, 585, "负责货品清点、出入库核对、台账整理。"),
        (30, 560, "相关技能"),
        (30, 535, "熟悉小红书、抖音、视 频 号等平台内容策划、图文拍摄与文案创作。"),
        (30, 515, "使用蒲 公英做数据监测与复盘。"),
        (
            30,
            495,
            "•语言能力：维 吾尔 语母语，中文流利，具备基础英语读写能力，可听懂乌 兹 别克语等突厥系语言。",
        ),
    ]
    writer = PdfWriter()
    page = writer.add_blank_page(width=700, height=820)
    font = DictionaryObject(
        {
            NameObject(key): NameObject(value)
            for key, value in (
                ("/Type", "/Font"),
                ("/Subtype", "/Type0"),
                ("/BaseFont", "/STSong-Light"),
                ("/Encoding", "/UniGB-UCS2-H"),
            )
        }
    )
    page[NameObject("/Resources")] = DictionaryObject(
        {
            NameObject("/Font"): DictionaryObject(
                {NameObject("/F1"): writer._add_object(font)}
            )
        }
    )
    content = DecodedStreamObject()
    content.set_data(
        "\n".join(
            f"BT /F1 10 Tf 1 0 0 1 {x} {y} Tm <{line.encode('utf-16-be').hex()}> Tj ET"
            for x, y, line in cells
        ).encode()
    )
    page[NameObject("/Contents")] = writer._add_object(content)
    doc = BytesIO()
    writer.write(doc)
    return doc.getvalue()


_TOOLS = {"小红书", "抖音", "视频号", "蒲公英"}
_LANGUAGES = {
    ("维吾尔语", None, "母语"),
    ("中文", None, "流利"),
    ("英语", "读写", "基础"),
    ("乌兹别克语", None, "可听懂"),
}


class SectionTests(unittest.TestCase):
    def test_only_study_related_columns_trigger_assistance(self):
        self.assertTrue(order_conflict("工 作 经 历\n甲 大 学\n信息工程 | 本 科"))
        self.assertTrue(
            order_conflict("工作经验\n2021.09 - 2024.06 甲大学｜信息工程｜硕士")
        )
        self.assertFalse(order_conflict("工作经历\n甲大学\n信息工程讲师 | 本科"))
        self.assertFalse(
            order_conflict("工作经历\n甲医院\n护理助理\n教育背景\n甲大学\n护理 | 本科")
        )

    def test_reorder_real_pdf_without_external_calls(self):
        blob = synthetic_pdf()
        native = PdfReader(BytesIO(blob)).pages[0].extract_text()
        self.assertIn("2023.12 - 2024.05\n甲大学", native)
        parser = Parser(ResumeTestSettings(), Mock())
        parser.cloud = Mock()
        outcome = parser.parse({"file_extension": "pdf"}, 7, blob)
        self.assertFalse(parser.cloud.mock_calls)
        self.assertFalse(outcome.failure_code)
        self.assertIn("2018.09 - 2022.06  甲大学\n信息与计算科学", outcome.raw_text)
        self.assertIn("2023.12 - 2024.05  DemoLab\n销售顾问", outcome.raw_text)
        profile = outcome.profile
        (school,) = profile.education
        self.assertEqual(
            (
                school.school_name,
                school.major_name,
                school.education_level,
                school.start_date.year,
            ),
            ("甲大学", "信息与计算科学", 3, 2018),
        )
        (work,) = profile.work
        self.assertEqual((work.company_name, work.start_date.year), ("DemoLab", 2023))
        self.assertNotIn("语言能力", work.work_content)
        self.assertEqual(
            {
                (row.language_name, row.ability_name, row.proficiency_text)
                for row in profile.languages
            },
            _LANGUAGES,
        )
        self.assertEqual(
            {row.skill_name for row in profile.skills if row.skill_type == 2}, _TOOLS
        )
        self.assertTrue(
            {"图文拍摄", "文案创作", "内容策划"}
            <= {row.skill_name for row in profile.skills}
        )
        self.assertTrue(
            all(
                e.quote in outcome.raw_text and e.location == "第 1 页"
                for e in outcome.evidence
            )
        )
        for group in ("languages", "skills"):
            for i, row in enumerate(getattr(profile, group)):
                for field in row.model_dump(exclude_defaults=True, by_alias=True):
                    self.assertIn(
                        f"{group}.{i}.{field}", {e.field for e in outcome.evidence}
                    )

    def test_coordinate_pass_matches_layout_and_uncertain_cells_never_replace_text(
        self,
    ):
        blob = synthetic_pdf()
        page = PdfReader(BytesIO(blob)).pages[0]
        native = page.extract_text()
        extract = type(page).extract_text
        modes = []

        def observe(page, *args, **kwargs):
            modes.append(kwargs.get("extraction_mode", "plain"))
            return extract(page, *args, **kwargs)

        with patch.object(type(page), "extract_text", observe):
            first = pdf_source(blob)
            self.assertEqual(modes, ["plain"])
            with patch.object(PageCoordinates, "display", return_value="缺失部分单元"):
                second = pdf_source(blob)
                self.assertEqual(modes, ["plain", "plain", "layout"])
                self.assertEqual(
                    (first.value, first.pages), (second.value, second.pages)
                )
                with patch.object(
                    type(page), "extract_text", side_effect=[native, "错误替代内容"]
                ):
                    self.assertEqual(pdf_source(blob).value, native.strip())

    def test_cloud_only_for_unresolved_conflict_and_verified_whole_document(self):
        blob = synthetic_pdf()
        record = {"file_extension": "pdf", "id": 17}
        parser = Parser(ResumeTestSettings(resume_parser_cloud_enabled=True), Mock())
        parser.cloud = Mock()

        def extract():
            return parser._extract(record, 5, blob, detect_format(blob, "pdf"))

        fixed = extract()
        parser.cloud.document.assert_not_called()
        with patch(
            "app.common.util.resume_pdf.visual_page",
            side_effect=lambda _, raw, coords: raw,
        ):
            parser.cloud.document.return_value = (fixed.value, False)
            repaired = extract()
            parser.cloud.document.assert_called_once_with(record, 5, blob, "pdf")
            self.assertEqual(repaired.value, fixed.value)
            self.assertEqual(repaired.pages, fixed.pages)
            for response in [
                (fixed.value, True),
                (fixed.value.replace("甲大学", "乙大学"), False),
                (fixed.value.replace("蒲 公英", ""), False),
                (
                    fixed.value.replace("2018.09 - 2022.06", "TEMP")
                    .replace("2023.12 - 2024.05", "2018.09 - 2022.06")
                    .replace("TEMP", "2023.12 - 2024.05"),
                    False,
                ),
                ("", False),
            ]:
                parser.cloud.document.return_value = response
                result = extract()
                self.assertIn("甲大学", result.value)
                self.assertIn("蒲 公英", result.value)
                self.assertTrue(any("顺序" in notice for notice in result.warnings))
            parser.cloud.document.side_effect = CloudError("CLOUD_TIMEOUT")
            self.assertTrue(any("顺序" in w for w in extract().warnings))
            parser.cloud.document.side_effect = CloudError("CLOUD_LEASE_ENDED")
            with self.assertRaises(CloudError) as raised:
                extract()
            self.assertEqual(raised.exception.code, "CLOUD_LEASE_ENDED")

    def test_residual_collision_uses_files_then_maps_the_verified_source(self):
        blob = synthetic_pdf()
        fixed = pdf_source(blob)
        settings = ResumeTestSettings(
            resume_parser_cloud_enabled=True,
            dashscope_api_key="synthetic",
        )
        calls = []

        def transport(request):
            if request.url.path.endswith("/chat/completions"):
                payload = json.loads(request.content)
                model = payload["model"]
                calls.append(model)
                if model == "qwen-doc-turbo":
                    self.assertIn(
                        "fileid://file-test",
                        [m["content"] for m in payload["messages"]],
                    )
                    content = fixed.value
                else:
                    self.assertEqual(model, settings.resume_mapping_model)
                    self.assertEqual(
                        json.loads(payload["messages"][-1]["content"])["sourceText"],
                        fixed.value,
                    )
                    content = json.dumps(
                        {
                            "profile": {"basic": {"name": "陈示例"}},
                            "evidence": [
                                {"field": "basic.name", "quote": "姓名：陈示例"}
                            ],
                        }
                    )
                return httpx.Response(
                    200, json={"choices": [{"message": {"content": content}}]}
                )
            calls.append(request.method)
            if request.method == "POST":
                self.assertIn(b"file-extract", request.content)
                self.assertIn(blob, request.content)
                return httpx.Response(200, json={"id": "file-test"})
            self.assertTrue(request.url.path.endswith("/files/file-test"))
            return httpx.Response(200, json={"status": "processed", "deleted": True})

        engine = create_engine("sqlite://")
        self.addCleanup(engine.dispose)
        parser = Parser(settings, engine)
        parser.cloud = CloudResume(
            settings, engine, transport=httpx.MockTransport(transport)
        )
        with (
            patch.object(parser.cloud, "_deadline", return_value=monotonic() + 30),
            patch(
                "app.common.util.resume_pdf.visual_page",
                side_effect=lambda _, raw, coords: raw,
            ),
        ):
            result = parser.parse({"id": 17, "file_extension": "pdf"}, 5, blob)
        self.assertEqual(
            calls,
            ["POST", "GET", "qwen-doc-turbo", "DELETE", settings.resume_mapping_model],
        )
        self.assertFalse(result.failure_code)
        self.assertEqual(result.raw_text, fixed.value)
        self.assertEqual([w.company_name for w in result.profile.work], ["DemoLab"])
        self.assertEqual([s.school_name for s in result.profile.education], ["甲大学"])

    def test_partial_mapping_recovers_proven_rows_but_never_across_people(self):
        blob = synthetic_pdf()
        parser = Parser(ResumeTestSettings(resume_parser_cloud_enabled=True), Mock())
        parser.cloud = Mock()
        raw = {
            "profile": {"basic": {"name": "陈示例"}},
            "evidence": [{"field": "basic.name", "quote": "姓名：陈示例"}],
            "multiplePeople": False,
            "notResume": False,
        }

        def parse():
            parser.cloud.mapping.return_value = (json.dumps(raw), False)
            return parser.parse({"file_extension": "pdf"}, 1, blob)

        result = parse()
        self.assertFalse(result.failure_code)
        (school,) = result.profile.education
        (work,) = result.profile.work
        self.assertEqual(
            (school.major_name, school.start_date.year), ("信息与计算科学", 2018)
        )
        self.assertEqual((work.company_name, work.start_date.year), ("DemoLab", 2023))
        self.assertEqual(
            _TOOLS, {s.skill_name for s in result.profile.skills if s.skill_type == 2}
        )
        self.assertTrue(all(item.quote in result.raw_text for item in result.evidence))
        self.assertIn("work.0.positionTitle", {p.field for p in result.evidence})
        raw["profile"]["languages"] = [{"languageName": "英语"}]
        raw["evidence"].append(
            {"field": "languages.0.languageName", "quote": "具备基础英语读写能力"}
        )
        result = parse()
        (english,) = [
            row for row in result.profile.languages if row.language_name == "英语"
        ]
        self.assertEqual(
            (english.ability_name, english.proficiency_text), ("读写", "基础")
        )
        self.assertTrue(
            {"languages.0.abilityName", "languages.0.proficiencyText"}
            <= {p.field for p in result.evidence if p.quote == "具备基础英语读写能力"}
        )
        raw["profile"].pop("languages")
        raw["evidence"].pop()
        raw["profile"]["work"] = [{"companyName": "DemoLab"}]
        raw["evidence"].append(
            {"field": "work.0.companyName", "quote": "2023.12 - 2024.05  DemoLab"}
        )
        partial = parse()
        (job,) = partial.profile.work
        self.assertEqual(job.position_title, "销售顾问（内容运营）")
        self.assertEqual(job.start_date.year, 2023)
        self.assertEqual(
            sum(p.field == "work.0.companyName" for p in partial.evidence), 1
        )
        raw["multiplePeople"] = True
        result = parse()
        self.assertTrue(any("多人" in w for w in result.warnings))
        self.assertFalse(result.profile.education)
        self.assertFalse(result.profile.languages)
        self.assertFalse(result.profile.skills)

    def test_visual_pair_does_not_overwrite_or_guess_between_episodes(self):
        source = pdf_source(synthetic_pdf())
        for jobs in (
            [{"companyName": "DemoLab", "positionTitle": "不同的岗位"}],
            [{"companyName": "DemoLab", "startDate": "2020-11-01"}],
            [{"companyName": "DemoLab"}, {"companyName": "DemoLab"}],
        ):
            data = {"work": [dict(row) for row in jobs]}
            evidence = []
            restore_paired_pdf_rows(data, source, evidence)
            self.assertEqual(data["work"], jobs)
            self.assertFalse(any(item.field.startswith("work.") for item in evidence))

    def test_self_report_clauses_keep_scope_and_ignore_negation_or_team(self):
        def parse(text):
            parser = Parser(ResumeTestSettings(), Mock())
            return parser.parse(
                {"file_extension": "txt"}, 1, ("姓名：陈示例\n" + text).encode()
            ).profile

        profile = parse(
            "语言能力：维吾尔语母语，中文流利，具备基础英语读写能力，"
            "可听懂乌兹别克语等突厥系语言，支持跨语种内容沟通\n"
            "相关技能\n熟悉小红书、视频号运营，未使用抖音\n"
            "使用 Excel / Figma，团队使用Python\n"
        )
        self.assertEqual(
            _LANGUAGES,
            {
                (l.language_name, l.ability_name, l.proficiency_text)
                for l in profile.languages
            },
        )
        self.assertEqual(
            {"Excel", "Figma", "小红书", "视频号"},
            {s.skill_name for s in profile.skills},
        )
        profile = parse(
            "语言能力：不会英语，会西班牙语、普通话二级甲等、日语 N1\n相关技能：小红书、视频号、抖音、蒲公英"
        )
        self.assertEqual(
            _TOOLS, {s.skill_name for s in profile.skills if s.skill_type == 2}
        )
        self.assertEqual(
            [("西班牙语", None), ("普通话", "二级甲等"), ("日语", "N1")],
            [(l.language_name, l.proficiency_text) for l in profile.languages],
        )
        profile = parse("自我评价\n英语流利，中文母语，日语可日常交流。")
        self.assertEqual(
            {l.language_name for l in profile.languages}, {"英语", "中文", "日语"}
        )

    def test_column_collision_cannot_create_an_extra_job(self):
        source = SourceText(
            "工作经历\n2024.02 - 2025.04\n甲大学\n财务管理 | 本科\n教育经历\n甲大学\n财务管理"
        )
        raw = {
            "profile": {
                "work": [{"companyName": "甲大学", "positionTitle": "财务管理 | 本科"}],
                "education": [{"schoolName": "甲大学", "majorName": "财务管理"}],
            },
            "evidence": [
                {"field": field, "quote": quote}
                for field, quote in (
                    ("work.0.companyName", "甲大学"),
                    ("work.0.positionTitle", "财务管理 | 本科"),
                    ("education.0.schoolName", "教育经历\n甲大学"),
                    ("education.0.majorName", "教育经历\n甲大学\n财务管理"),
                )
            ],
        }
        result = validate_structured_mapping(json.dumps(raw), source)
        self.assertFalse(result.profile.work)
        self.assertEqual(result.profile.education[0].major_name, "财务管理")
        self.assertFalse(any(e.field.startswith("work.") for e in result.evidence))

    def test_compaction_preserves_jobs_projects_and_evidence(self):
        profile = validate_extracted_profile(
            {
                "education": [{"schoolName": "甲大学", "majorName": "历史学"}],
                "work": [
                    {"companyName": "甲大学", "positionTitle": "历史学"},
                    {"positionTitle": "历史学｜本科"},
                    {"companyName": "甲大学", "positionTitle": "历史学讲师"},
                    {"companyName": "乙学校", "positionTitle": "行政实习生"},
                    {"companyName": "乙企业", "positionTitle": "历史学"},
                ],
                "projects": [
                    {"projectName": "甲课题", "workIndex": 2},
                    {"projectName": "乙课题", "workIndex": 0},
                ],
            }
        )
        proof = [
            EvidenceItem(
                field=f"work.{i}.positionTitle", quote=str(i), location="第 1 页"
            )
            for i in range(5)
        ]
        profile.retain(proof)
        self.assertEqual(
            [(x.field, x.quote) for x in proof],
            [(f"work.{i}.positionTitle", str(i + 2)) for i in range(3)],
        )
        self.assertEqual([x.work_index for x in profile.profile.projects], [0, None])

    def test_industry_and_tool_spans_never_invent_live_streaming(self):
        jobs = [
            (
                "销售顾问（内容运营/素材）",
                "独立完成门店鞋包服饰穿搭实拍。撰 写小红书图文脚本。",
            ),
            (
                "品牌门店助理（PT）",
                "维护门店奢侈品牌陈列。负责成衣、鞋履、包袋配饰的货品盘点、出入库核对。",
            ),
            (
                "运营助理 / 店主助理",
                "负责护肤品包装，参与抖音平台内容协同，完成供应商对接。",
            ),
        ]
        frozen = {
            "primary_resume_id": 1,
            "facts": {
                WORK: [
                    {
                        "id": i + 1,
                        "resume_id": 1,
                        "position_title": t,
                        "work_content": d,
                    }
                    for i, (t, d) in enumerate(jobs)
                ]
            },
            "knowledge": {},
        }
        labels = extract_labels(frozen)
        actual = {l.name for l in labels}
        self.assertFalse(
            {
                "鞋包服饰零售",
                "门店",
                "鞋包服饰",
                "奢侈品零售",
                "成衣",
                "鞋履",
                "包袋配饰",
                "护肤品",
                "抖音",
                "小红书",
            }
            - actual
        )
        for item in labels:
            self.assertNotIn(item.name, {"仓储管理", "运营"})
            if item.name in ("鞋包服饰零售", "奢侈品零售"):
                self.assertTrue(item.inferred)
                self.assertIsNone(item.catalog)
        self.assertFalse(any("直播" in label for label in actual))

    def test_boundaries_deletions_and_source_identity(self):
        text = "民族：维吾尔族\n相关技能\n团队使用抖音。不会使用视频号\n课程：Python\n岗位要求\n熟悉小红书\n"
        self.assertFalse(list(disclosures(text)))
        native = pdf_source(synthetic_pdf())
        snapshot = {
            "id": 21,
            "raw_text": native.value,
            "manual_profile_protection": {"fields": ["work.2.companyName"]},
        }
        with patch(
            "app.services.resume.skill_evidence.disclosure_snapshot",
            return_value=snapshot,
        ):
            self.assertTrue(
                _TOOLS <= {i.name for i in original_disclosures(None, 5, 1, [], [])}
            )
            snapshot["manual_profile_protection"] = {
                "deleted": {"skills": [{}]},
                "fields": ["languages.1.languageName"],
            }
            self.assertFalse(original_disclosures(None, 5, 1, [], []))
            snapshot["manual_profile_protection"] = {"unknownHistory": True}
            self.assertFalse(original_disclosures(None, 5, 1, [], []))


@unittest.skipUnless(
    os.environ.get("RESUME_WORKFLOW_TEST_URL"), "Requires isolated MySQL and MinIO"
)
class SectionIntakeTests(unittest.TestCase):
    fixture = test_resume_workflow.ResumeWorkflowTests
    setUpClass = classmethod(fixture.setUpClass.__func__)
    delete_test_bucket = classmethod(fixture.delete_test_bucket.__func__)
    setUp = fixture.setUp
    envelope = fixture.envelope
    upload = fixture.upload
    parse = fixture.parse
    wait_for = fixture.wait_for
    detail = fixture.detail
    confirm = fixture.confirm
    save = fixture.save
    page = test_knowledge_mapping_workflow.KnowledgeMappingWorkflowTests.page

    def test_retry_of_misordered_raw_only_snapshot_reads_the_pdf_again(self):
        blob = synthetic_pdf("139" + str(uuid4().int)[:8])
        result = self.upload([("合成错序.pdf", blob, "application/pdf")], allowed=True)
        doc = result["items"][0]["resumeId"]
        task = int(self.detail(doc)["latestTask"]["id"])
        old = self.service.archive.claim(int(doc), task, "legacy-test", 360)
        with (
            patch(
                "app.common.util.resume_pdf.visual_page",
                side_effect=lambda _, raw, coords: raw,
            ),
            patch(
                "app.services.resume.parsing.map_local_profile",
                side_effect=RuntimeError("interrupted"),
            ),
        ):
            self.assertTrue(self.service._parse_one(old, task, "legacy-test"))
        retry = self.envelope(
            self.client.post(
                f"/v1/parsing/records/{doc}/retry",
                json={
                    "purpose": "resume",
                    "expectedRevision": self.detail(doc)["revision"],
                    "reason": "核对双栏顺序",
                },
            ),
            202,
        )
        new_task = int(retry["latestTask"]["id"])
        claimed = self.service.archive.claim(int(doc), new_task, "layout-test", 360)
        self.assertNotIn("reusable_raw_text", claimed)
        self.assertTrue(self.service._parse_one(claimed, new_task, "layout-test"))
        profile = self.detail(doc)["profile"]
        self.assertEqual(
            [row.get("companyName") for row in profile["work"]], ["DemoLab"]
        )
        self.assertEqual(profile["education"][0]["schoolName"], "甲大学")

    def test_pdf_archive_publication_and_manual_removal(self):
        blob = synthetic_pdf("139" + str(uuid4().int)[:8])
        result = self.upload([("合成简历.pdf", blob, "application/pdf")], allowed=True)
        doc = result["items"][0]["resumeId"]
        (first,) = self.parse([doc])
        if not first.get("talentId"):
            first = self.confirm(first)
        owner = first["talentId"]
        self.assertTrue(owner)
        self.assertFalse(ProfileWorker(self.engine, "test").build(100)["errors"])
        detail = self.detail(doc)
        self.assertFalse(detail["educationWorkIndexes"])
        self.assertFalse(detail["originalDisclosures"])
        self.assertEqual(len(detail["profile"]["work"]), 1)
        self.assertIn("出入库核对", {s["label"] for s in detail["skillEvidence"]})
        portrait = self.envelope(self.client.get(f"/v1/talent-portraits/{owner}"))
        dims = {
            d["key"]: {row["label"] for row in d["items"]}
            for d in portrait["dimensions"]
        }
        self.assertTrue(_TOOLS <= dims["skill_method"])
        self.assertEqual(dims["credential_language"], {x[0] for x in _LANGUAGES})
        self.assertIn("鞋包服饰", dims["industry_company"])
        self.assertIn("销售顾问（内容运营）", dims["position"])
        self.assertFalse(any("计算科学" in term for term in dims["position"]))

        def pending(catalog):
            result = self.page(
                "occurrences", status="pending", catalog=catalog, resumeId=doc
            )
            self.assertTrue(
                all(r["current"] and r["resumeId"] == doc for r in result["list"])
            )
            return {r["original"] for r in result["list"]}

        self.assertTrue(_TOOLS <= pending("skill"))
        self.assertEqual(pending("company"), {"DemoLab"})
        self.assertEqual(pending("position"), {"销售顾问（内容运营）"})
        with self.engine.connect() as c:

            def select(sql):
                return c.execute(
                    text(sql + " WHERE resume_id=:doc AND is_deleted=0"), {"doc": doc}
                ).all()

            self.assertEqual(
                set(
                    select(
                        "SELECT language_name, ability_name, proficiency_text FROM resume_language"
                    )
                ),
                _LANGUAGES,
            )
            self.assertEqual(
                {
                    name
                    for name, kind in select(
                        "SELECT skill_name, skill_type FROM resume_skill"
                    )
                    if kind == 2
                },
                _TOOLS,
            )
            self.assertEqual(
                select("SELECT company_name FROM resume_work_experience"),
                [("DemoLab",)],
            )
            self.assertEqual(
                select("SELECT school_name FROM resume_education"), [("甲大学",)]
            )
        edited = detail["profile"]
        edited["skills"] = [s for s in edited["skills"] if s["skillName"] != "蒲公英"]
        edited["languages"] = [
            s for s in edited["languages"] if s["languageName"] != "中文"
        ]
        self.save(doc, detail["revision"], edited)
        self.assertFalse(self.detail(doc)["originalDisclosures"])
