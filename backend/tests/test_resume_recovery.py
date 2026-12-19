"""Field isolation and evidence preservation, with synthetic documents only."""

import json
import unittest
from types import SimpleNamespace
from unittest.mock import Mock, patch

from pydantic import ValidationError

from app.common.constants.resume_parser_constants import (
    REVIEW_FALLBACK,
    REVIEW_FILENAME,
    REVIEW_HEADER,
    REVIEW_MISSING,
)
from app.common.util.resume_file_util import SourceText
from app.common.util.resume_mapping_util import (
    map_local_profile,
    parse_structured_profile,
    validate_structured_mapping,
)
from app.common.util.resume_profile_util import identity_match_profile
from app.common.util.resume_recovery import validate_extracted_profile
from app.exception.resume_errors import CloudError, ParseFailure
from app.schemas.resume.profile import ResumeProfile
from app.services.resume.parsing import Parser


def answer(profile, proof):
    return json.dumps(
        {
            "profile": profile,
            "evidence": [
                {"field": path, "quote": quote} for path, quote in proof.items()
            ],
        }
    )


class FieldRecoveryTests(unittest.TestCase):
    def test_empty_employer_row_does_not_shift_project_or_company_proof(self):
        result = parse_structured_profile(
            {
                "work": [
                    {"companyName": "未填写公司名称"},
                    {"companyName": "甲科技有限公司", "positionTitle": "工程师"},
                    {"companyName": "未填写公司名称", "positionTitle": "专员"},
                ],
                "projects": [
                    {"projectName": "甲项目", "workIndex": 0},
                    {"projectName": "乙项目", "workIndex": 1},
                ],
            }
        )
        self.assertIn("未填写公司名称", result.raw_text)
        first, second = result.profile.work
        self.assertEqual(first.company_name, "甲科技有限公司")
        self.assertIsNone(second.company_name)
        self.assertEqual(second.position_title, "专员")
        self.assertEqual([p.work_index for p in result.profile.projects], [None, 0])
        proof = {item.field: item.quote for item in result.evidence}
        self.assertEqual(proof["work.0.companyName"], '"甲科技有限公司"')
        self.assertNotIn("work.1.companyName", proof)
        self.assertNotIn("projects.1.workIndex", proof)

    def test_text_replay_cannot_use_a_number_refresh_notice_as_work_history(self):
        source = SourceText("将在2025.03.03 21:34后更新\n工作经历\n仓管员")
        mapped = validate_structured_mapping(
            answer(
                {
                    "work": [
                        {
                            "positionTitle": "仓管员",
                            "endDate": "2025-03-03",
                            "endPrecision": 3,
                        }
                    ]
                },
                {"work.0.positionTitle": "仓管员", "work.0.endDate": "2025.03.03"},
            ),
            source,
        )
        self.assertEqual(mapped.profile.work[0].position_title, "仓管员")
        self.assertIsNone(mapped.profile.work[0].end_date)

    def setUp(self):
        self.parser = Parser(
            SimpleNamespace(
                object_store_bucket="unit",
                resume_object_prefix="test",
                resume_parser_cloud_enabled=True,
                resume_mapping_model="unit",
            ),
            Mock(),
        )
        self.parser.cloud = Mock(spec=["mapping"])

    def parse(self, text, raw, filename="sample.jpg"):
        self.parser.cloud.mapping.return_value = raw, False
        result = self.parser.parse(
            {
                "file_name": filename,
                "file_extension": filename.split(".")[-1],
                "reusable_raw_text": text,
            },
            12,
            None,
        )
        self.assertEqual(result.raw_text, text)
        self.assertTrue(all(item.quote in text for item in result.evidence))
        return result

    def assert_parsed(self, result, *, automatic=False):
        self.assertIsNone(result.failure_code)
        self.assertIsNotNone(result.profile)
        self.assertTrue(result.evidence)
        _, eligible = identity_match_profile(
            result.profile, result.evidence, result.raw_text, result.warnings
        )
        self.assertEqual(eligible, automatic)

    def test_bad_website_skips_only_that_row_and_reindexes_github(self):
        github = "https://github.com/example"
        text = f"姓名：陈样例\n手机：13800138000\n主页：www.example.invalid\n{github}"
        payload = answer(
            {
                "basic": {"name": "陈样例"},
                "links": [
                    {"linkType": 1, "url": "www.example.invalid"},
                    {"linkType": 2, "url": github},
                ],
            },
            {
                "basic.name": "陈样例",
                "links.0.linkType": "主页",
                "links.0.url": "www.example.invalid",
                "links[1].linkType": github,
                "links[1].url": github,
            },
        )
        with self.assertLogs("app.services.resume.parsing", "WARNING") as logs:
            result = self.parse(text, payload)
        self.assert_parsed(result, automatic=True)
        self.assertEqual(self.parser.cloud.mapping.call_count, 1)
        self.assertEqual(result.profile.basic.name, "陈样例")
        self.assertEqual(len(result.profile.contacts), 1)
        self.assertEqual([link.url for link in result.profile.links], [github])
        self.assertEqual(
            {e.field: e.quote for e in result.evidence if e.field.startswith("links.")},
            {"links.0.linkType": github, "links.0.url": github},
        )
        self.assertIn("个人作品", result.warnings[0])
        self.assertIn("网址", result.warnings[0])
        self.assertIn("links.0.url:string_pattern_mismatch", str(logs.output))
        for secret in ["陈样例", "13800138000", "www.example.invalid", github]:
            self.assertNotIn(secret, str(logs.output) + str(result.warnings))

    def test_incomplete_birth_and_work_dates_do_not_block_verified_identity(self):
        text = "姓 名：陈样例\n出生日期：6.15\n电话号码：13800138000"
        payload = answer(
            {
                "basic": {
                    "name": "陈样例",
                    "birthMonth": 6,
                    "birthDay": 15,
                    "workStartMonth": 4,
                }
            },
            {
                "basic.name": "陈样例",
                "basic.birthMonth": "6.15",
                "basic.birthDay": "6.15",
            },
        )
        result = self.parse(text, payload)
        self.assert_parsed(result, automatic=True)
        self.assertEqual(result.profile.basic.name, "陈样例")
        self.assertEqual(len(result.profile.contacts), 1)
        self.assertIn("出生日期", result.warnings[0])
        self.assertIsNone(result.profile.basic.birth_day)
        self.assertIsNone(result.profile.basic.birth_month)
        self.assertIsNone(result.profile.basic.work_start_month)
        self.assertEqual(
            {e.field for e in result.evidence}, {"basic.name", "contacts.0.value"}
        )

    def test_conflicting_education_dates_keep_school_and_start(self):
        text = "陈样例\nCHENYANG\n电话：13800138000\n邮箱：a@example.invalid\n教育经历\n2022年9月 - 2024年6月  示例大学 本科(在读)"
        payload = answer(
            {
                "basic": {"name": "陈样例"},
                "education": [
                    {
                        "schoolName": "示例大学",
                        "startDate": "2022年9月",
                        "startPrecision": 2,
                        "endDate": "2024年6月",
                        "endPrecision": 2,
                        "isOngoing": True,
                    }
                ],
            },
            {
                "basic.name": "陈样例",
                "education.0.schoolName": "示例大学",
                "education.0.startDate": "2022年9月",
                "education.0.endDate": "2024年6月",
                "education.0.isOngoing": "在读",
            },
        )
        accepted = self.parse(text, payload, "陈样例.jpg")
        self.assert_parsed(accepted, automatic=True)
        result = self.parse(text, payload, "陈某某.jpg")
        self.assert_parsed(result)
        self.assertIn(REVIEW_FILENAME, result.warnings)
        row = result.profile.education[0]
        self.assertEqual(row.school_name, "示例大学")
        self.assertEqual((str(row.start_date), row.start_precision), ("2022-09-01", 2))
        self.assertEqual(
            (row.end_date, row.end_precision, row.is_ongoing), (None, None, None)
        )
        self.assertFalse(
            any(
                e.field.endswith(("endDate", "endPrecision", "isOngoing"))
                for e in result.evidence
            )
        )

    def test_null_grades_and_invalid_experience_leave_unrated_skills(self):
        text = "办公技能：Excel、Word\n语言：英语"
        payload = answer(
            {
                "skills": [
                    {"skillName": "Excel", "skillType": 1, "proficiencyCode": None},
                    {"skillName": "Word", "skillType": 1, "yearsOfExperience": "1.234"},
                ],
                "languages": [{"languageName": "英语", "proficiencyCode": None}],
            },
            {
                "skills.0.skillName": "Excel",
                "skills.0.skillType": "办公技能：Excel",
                "skills.1.skillName": "Word",
                "skills.1.skillType": "办公技能：Excel、Word",
                "languages.0.languageName": "英语",
            },
        )
        result = self.parse(text, payload, "林样例.pdf")
        self.assert_parsed(result)
        self.assertIsNone(result.profile.basic.name)
        self.assertIn(REVIEW_MISSING, result.warnings)
        self.assertEqual(
            [(s.skill_name, s.proficiency_code) for s in result.profile.skills],
            [("Excel", 0), ("Word", 0)],
        )
        self.assertIsNone(result.profile.skills[1].years_of_experience)
        self.assertEqual(result.profile.languages[0].proficiency_code, 0)
        self.assertFalse(any("proficiencyCode" in e.field for e in result.evidence))

    def test_schema_and_proof_compaction_keep_original_work_and_project_links(self):
        text = SourceText(
            "公司：原文公司\n为原文公司维护系统\n甲项目\n乙项目\n技能：开发"
        )
        result = validate_structured_mapping(
            answer(
                {
                    "work": [
                        None,
                        {"companyName": "虚构公司"},
                        {
                            "companyName": "原文公司",
                            "startDate": "bad",
                            "startPrecision": 1,
                        },
                    ],
                    "projects": [
                        {"workIndex": 2, "projectName": "甲项目"},
                        {"workIndex": 0, "projectName": "乙项目"},
                    ],
                    "skills": [
                        {"skillName": "旧行"},
                        {"skillName": "开发", "skillType": 1},
                    ],
                    "awards": 23,
                },
                {
                    "work.0.companyName": "原文公司",
                    "work.2.companyName": "公司：原文公司",
                    "projects.0.projectName": "甲项目",
                    "projects.0.workIndex": "为原文公司维护系统",
                    "projects.1.projectName": "乙项目",
                    "projects.1.workIndex": "为原文公司维护系统",
                    "skills.0.skillName": "旧行",
                    "skills.1.skillName": "开发",
                    "skills.1.skillType": "技能：开发",
                },
            ),
            text,
        )
        self.assertEqual([r.company_name for r in result.profile.work], ["原文公司"])
        self.assertEqual([p.work_index for p in result.profile.projects], [0, None])
        self.assertEqual([s.skill_name for s in result.profile.skills], ["开发"])
        self.assertEqual(
            {i.field for i in result.evidence},
            {
                "work.0.companyName",
                "projects.0.projectName",
                "projects.0.workIndex",
                "projects.1.projectName",
                "skills.0.skillName",
                "skills.0.skillType",
            },
        )

    def test_discarded_row_cannot_sponsor_another_row(self):
        result = validate_structured_mapping(
            answer(
                {
                    "work": [False, {"companyName": "样例公司"}],
                    "basic": {"name": "陈样例"},
                },
                {"work.0.companyName": "样例公司", "basic.name": "陈样例"},
            ),
            SourceText("陈样例\n样例公司"),
        )
        self.assertEqual(result.profile.work, [])
        self.assertEqual([e.field for e in result.evidence], ["basic.name"])

    def test_local_template_error_preserves_independent_fields_and_proof(self):
        source = SourceText("姓名：陈样例\n学校：样例大学\n在校时间不明")

        def overlay(data, source, evidence):
            data["education"][0].update(startDate="无效", startPrecision=2)
            evidence.append(source.evidence("education.0.startDate", "在校时间不明"))

        with patch(
            "app.common.util.resume_mapping_util.apply_html_template_fields", overlay
        ):
            profile, evidence, warnings = map_local_profile(source)
        self.assertEqual(profile.education[0].school_name, "样例大学")
        self.assertIsNone(profile.education[0].start_date)
        self.assertIsNone(profile.education[0].start_precision)
        self.assertIn("教育经历（起止时间）", warnings[0])
        self.assertEqual(
            {item.field for item in evidence}, {"basic.name", "education.0.schoolName"}
        )

    def test_bounded_collections_and_relationships_still_validate_strictly(self):
        data = {
            "work": [{"companyName": str(i)} for i in range(105)],
            "intents": [
                {"expectedTitle": title, "isPrimary": True}
                for title in ("设计", "运营")
            ],
            "projects": [{"projectName": "项目", "workIndex": 103}],
            "certificates": [
                {
                    "certificateName": "证书",
                    "validFrom": "2025-01-01",
                    "validUntil": "2022-01-01",
                }
            ],
        }
        result = validate_extracted_profile(data)
        self.assertEqual(len(result.profile.work), 100)
        self.assertIsNone(result.profile.projects[0].work_index)
        self.assertFalse(any(i.is_primary for i in result.profile.intents))
        self.assertEqual(result.profile.certificates[0].certificate_name, "证书")
        self.assertIsNone(result.profile.certificates[0].valid_from)
        self.assertIsNone(result.path("work.103.companyName"))
        self.assertIsNone(result.path("projects.0.workIndex"))
        self.assertIsNone(result.path("intents.0.isPrimary"))
        for invalid in (
            data,
            {"basic": {"birthMonth": 6, "birthDay": 15}},
            {"links": [{"url": "www.example.invalid", "linkType": 1}]},
        ):
            with self.assertRaises(ValidationError):
                ResumeProfile.model_validate(invalid)
            with self.assertRaises(ParseFailure):
                parse_structured_profile(invalid)

    def test_repair_receives_bounded_paths_and_does_not_erase_better_attempt(self):
        text = "姓名：陈样例\n公司：样例公司\n学校：样例大学\n主页：www.private.invalid"
        partial = answer(
            {
                "basic": {"name": "陈样例"},
                "work": [{"companyName": "样例公司", "positionTitle": "未证实"}],
                "links": [{"url": "www.private.invalid", "linkType": 1}],
            },
            {"basic.name": "陈样例", "work.0.companyName": "样例公司"},
        )
        for second in [
            ("bad JSON", False),
            ("truncated", True),
            CloudError("CLOUD_BUSY", transient=True),
            (answer({"basic": {"name": "陈样例"}}, {"basic.name": "陈样例"}), False),
            (
                answer(
                    {
                        "basic": {"name": "陈样例"},
                        "education": [{"schoolName": "样例大学"}],
                    },
                    {"basic.name": "陈样例", "education.0.schoolName": "样例大学"},
                ),
                False,
            ),
        ]:
            with self.subTest(repair=type(second).__name__):
                self.parser.cloud.mapping.reset_mock()
                self.parser.cloud.mapping.side_effect = [(partial, False), second]
                result = self.parse(text, partial)
                self.assert_parsed(result)
                self.assertEqual(result.profile.work[0].company_name, "样例公司")
                self.assertIsNone(result.profile.work[0].position_title)
                self.assertEqual(self.parser.cloud.mapping.call_count, 2)
                instruction = self.parser.cloud.mapping.call_args.args[1]
                self.assertIn("links.0.url:string_pattern_mismatch", instruction)
                self.assertIn("work.0.positionTitle:unverified", instruction)
                self.assertNotIn("www.private.invalid", instruction)

    def test_optional_repair_cannot_bypass_an_expired_lease(self):
        partial = answer(
            {"basic": {"name": "陈样例", "nativePlace": "未证实"}},
            {"basic.name": "陈样例"},
        )
        self.parser.cloud.mapping.side_effect = [
            (partial, False),
            CloudError("CLOUD_LEASE_ENDED"),
        ]
        result = self.parse("姓名：陈样例", partial)
        self.assertEqual(result.failure_code, "CLOUD_LEASE_ENDED")
        self.assertIsNone(result.profile)

    def test_only_known_non_identity_notices_can_pass(self):
        raw = "姓名：陈样例\n电话：13800138000"
        accepted = self.parse(
            raw,
            answer(
                {"basic": {"name": "陈样例", "birthMonth": 6, "birthDay": 15}},
                {"basic.name": "陈样例"},
            ),
        )
        self.assert_parsed(accepted, automatic=True)
        for extra in (
            "转写内容疑似多人合件，请核对姓名与经历归属。",
            accepted.warnings[0] + "另有风险。",
            REVIEW_FILENAME,
            REVIEW_HEADER,
        ):
            self.assertFalse(
                identity_match_profile(
                    accepted.profile,
                    accepted.evidence,
                    raw,
                    [*accepted.warnings, extra],
                )[1]
            )
        invalid = []
        validate_extracted_profile(
            {"basic": {"name": "样" * 129, "birthDay": 15}}
        ).warn(invalid)
        self.assertFalse(
            identity_match_profile(accepted.profile, accepted.evidence, raw, invalid)[1]
        )

    def test_oversized_email_in_header_does_not_abort_extraction(self):
        text = (
            "姓名：陈样例\n电话：13800138000\n邮箱：" + "a" * 320 + "@example.invalid"
        )
        result = self.parse(
            text, answer({"basic": {"name": "陈样例"}}, {"basic.name": "陈样例"})
        )
        self.assertIsNone(result.failure_code)
        self.assertEqual([c.contact_type for c in result.profile.contacts], [1])

    def test_two_unreadable_responses_use_safe_header_only(self):
        for label in ("电话号码", "联系电话", "手机号码"):
            result = self.parse(
                f"个人简历\n姓 名：陈样例\n出生日期：6.15\n{label}：13800138000", "bad"
            )
            self.assertEqual(result.profile.basic.name, "陈样例")
            self.assertEqual(len(result.profile.contacts), 1)
        for header in [
            "\ue6ae\n陈样例\n努力学习。\n"
            + " \n" * 7
            + "男\n31岁\n本科\n13800138000\nabc@example.invalid",
            "陈样例\nCHENYANG\n电话号码：13800138000\n电子邮箱：abc@example.invalid",
        ]:
            result = self.parse(header + "\n教育经历", "bad", "简历.pdf")
            self.assert_parsed(result)
            self.assertIn(REVIEW_HEADER, result.warnings)
            self.assertEqual(result.profile.basic.name, "陈样例")
            self.assertEqual(len(result.profile.contacts), 2)

    def test_anonymous_education_retained_without_borrowing_body_contacts(self):
        text = "个人简历\n教育经历\n学校：示例大学\n工作经历\n客户电话：13800138000"
        result = self.parse(text, "invalid", "周样例.pdf")
        self.assert_parsed(result)
        self.assertIn(REVIEW_FALLBACK, result.warnings)
        self.assertIsNone(result.profile.basic.name)
        self.assertEqual(result.profile.contacts, [])
        self.assertEqual(result.profile.education[0].school_name, "示例大学")

    def test_empty_structured_response_does_not_create_an_empty_success(self):
        empty = answer({}, {})
        result = self.parse("教育经历\n学校：示例大学", empty)
        self.assert_parsed(result)
        self.assertEqual(result.profile.education[0].school_name, "示例大学")
        self.assertEqual(
            self.parse("内容无法识别", empty).failure_code, "STRUCTURE_INVALID"
        )

    def test_no_usable_facts_or_third_party_only_stays_failed(self):
        for raw in (
            "无可核对资料",
            "推荐人\n陈样例\nCHENYANG\n电话：13800138000\n邮箱：a@example.invalid",
            "姓名：陈样例\n公司电话号码：13800138000",
        ):
            result = self.parse(raw, "not json")
            self.assertEqual(result.failure_code, "STRUCTURE_INVALID")
            self.assertIsNone(result.profile)
