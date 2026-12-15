import unittest
from dataclasses import dataclass
from datetime import date
from decimal import Decimal

from app.common.util.resume_detail_mapping import (
    apply_resume_details,
    parse_notice_days,
    parse_team_size,
)
from app.common.util.resume_file_util import SourceText
from app.common.util.resume_mapping_util import map_local_profile
from app.schemas.resume.profile import ResumeProfile


@dataclass(frozen=True)
class Tag:
    key: str
    value: str
    quote: str
    offset: int
    scope: str | None


def profile_from(*observations):
    lines = [quote for _, quote, _ in observations]
    source = SourceText("\n".join(lines))
    tags = []
    offset = 0
    for key, quote, scope in observations:
        value = quote.partition("：")[-1] if "：" in quote else quote
        tags.append(Tag(key, value, quote, offset, scope))
        offset += len(quote) + 1
    data, evidence = {}, []
    apply_resume_details(data, tags, source, evidence)
    for item in evidence:
        assert item.quote in lines
    return ResumeProfile.model_validate(data), {
        item.field: item.quote for item in evidence
    }


class ResumeDetailMappingTests(unittest.TestCase):
    def test_certificate_and_award_fields_remain_in_their_owner(self):
        profile, evidence = profile_from(
            ("certificate", "证书：示例资质", "certificate"),
            ("certificate_issuer", "发证机构：甲机构", "certificate"),
            ("certificate_issued", "取得日期：2020年2月29日", "certificate"),
            ("certificate_validity", "有效期：2020-02-29 至 2028-02-29", "certificate"),
            ("certificate", "证书：示例资质", "certificate"),
            ("certificate_issuer", "发证机构：乙机构", "certificate"),
            ("certificate_issued", "取得日期：2023年2月", "certificate"),
            ("detail_expiry", "到期日期：2025-02-29", "certificate"),
            ("award", "奖项：示例荣誉", "award"),
            ("award_issuer", "授予单位：丙机构", "award"),
            ("award_date", "获奖日期：2023-05-12", "award"),
            ("detail_expiry", "有效期至：2028-05-12", "award"),
            ("award_description", "说明：项目交付后获得", "award"),
            ("award_description", "说明：其他教育信息", "education"),
        )
        first, second = profile.certificates
        self.assertEqual(first.issuer_name, "甲机构")
        self.assertEqual(
            (first.issued_on, first.valid_from, first.valid_until),
            (date(2020, 2, 29), date(2020, 2, 29), date(2028, 2, 29)),
        )
        self.assertEqual(second.issuer_name, "乙机构")
        self.assertIsNone(second.issued_on)
        self.assertIsNone(second.valid_until)
        award = profile.awards[0]
        self.assertEqual(
            (award.issuer_name, award.awarded_on, award.description),
            ("丙机构", date(2023, 5, 12), "项目交付后获得"),
        )
        self.assertEqual(award.valid_until, date(2028, 5, 12))
        self.assertEqual(evidence["awards.0.validUntil"], "有效期至：2028-05-12")
        self.assertEqual(evidence["certificates.1.issuerName"], "发证机构：乙机构")
        self.assertNotIn("certificates.1.issuedOn", evidence)
        self.assertIn("awards.0.description", evidence)

    def test_language_scores_and_skill_fields_are_separate(self):
        profile, evidence = profile_from(
            ("language", "语言：英语", "language"),
            ("detail_proficiency", "熟练度：精通", "language"),
            ("language_grade", "语言等级：CET-6", "language"),
            ("detail_expiry", "有效期至：2028.04.22", "language"),
            ("language", "语言：汉语（母语）", "language"),
            ("language", "日语 JLPT N2", "language"),
            ("tool", "工具：Excel（熟练）", "tool"),
            ("skill_years", "使用年限：3.5年", "tool"),
            ("skill_last_used", "最近使用日期：2025-02-01", "tool"),
            ("skill", "技能：Python、SQL", "skill"),
            ("detail_proficiency", "熟练度：专家", "skill"),
        )
        english, chinese, japanese = profile.languages
        self.assertEqual(
            (
                english.language_name,
                english.proficiency_code,
                english.proficiency_text,
                english.valid_until,
            ),
            ("英语", 4, "CET-6", date(2028, 4, 22)),
        )
        self.assertEqual(
            (chinese.language_name, chinese.proficiency_code, chinese.proficiency_text),
            ("汉语", 0, "母语"),
        )
        self.assertEqual(
            (japanese.language_name, japanese.proficiency_text), ("日语", "JLPT N2")
        )
        tool, python, sql = profile.skills
        self.assertEqual(
            (
                tool.skill_name,
                tool.skill_type,
                tool.proficiency_code,
                tool.years_of_experience,
                tool.last_used_date,
            ),
            ("Excel", 2, 3, Decimal("3.5"), date(2025, 2, 1)),
        )
        self.assertEqual((python.proficiency_code, sql.proficiency_code), (0, 0))
        self.assertEqual(evidence["languages.0.proficiencyText"], "语言等级：CET-6")
        self.assertNotIn("skills.2.proficiencyCode", evidence)

    def test_links_preserve_labelled_type_and_title(self):
        profile, evidence = profile_from(
            ("link_title", "链接标题：示例作品", "link"),
            ("link_type", "链接类型：作品集", "link"),
            ("link_address", "链接地址：https://github.com/example/gallery", "link"),
            ("link_title", "链接标题：示例文章", "link"),
            ("publication_link", "论文链接：https://example.invalid/paper", "link"),
            ("link_address", "链接地址：https://github.com/example", "link"),
            (
                "link_address",
                "链接地址：https://example.invalid/github.com/example",
                "link",
            ),
            ("link_address", "链接地址：not a URL", "link"),
        )
        self.assertEqual(
            [(link.link_type, link.title) for link in profile.links],
            [(3, "示例作品"), (4, "示例文章"), (2, None), (5, None)],
        )
        self.assertEqual(evidence["links.0.linkType"], "链接类型：作品集")

    def test_count_only_converts_explicit_whole_units(self):
        self.assertEqual(parse_team_size("8 人"), {"teamSize": 8})
        self.assertEqual(parse_team_size("8 位"), {"teamSize": 8})
        self.assertEqual(parse_team_size("8–10 人"), {})
        self.assertEqual(parse_team_size("4294967296人"), {})
        self.assertEqual(parse_notice_days("３日"), {"noticePeriodDays": 3})
        self.assertEqual(parse_notice_days("2 星期"), {"noticePeriodDays": 14})
        self.assertEqual(parse_notice_days("2 个工作日"), {})
        self.assertEqual(parse_notice_days("立即到岗"), {"noticePeriodDays": 0})
        self.assertEqual(parse_notice_days("一个月内"), {"noticePeriodDays": 30})

    def test_arrival_preset_buckets_and_ambiguity(self):
        for words, days in (
            ("随时", 0),
            ("一周内", 7),
            ("两周内", 14),
            ("一月内", 30),
            ("两月内", 60),
            ("三月内", 90),
            ("半年内", 180),
        ):
            with self.subTest(words=words):
                self.assertEqual(parse_notice_days(words), {"noticePeriodDays": days})
        for ambiguous in (
            "到岗时间面议",
            "1月内",
            "一到两周",
            "2个工作日",
            "下个月",
            "最近",
        ):
            self.assertEqual(parse_notice_days(ambiguous), {})

    def test_validity_type_is_explicit_and_date_conflict_does_not_drop_record(self):
        parsed, evidence = profile_from(
            ("certificate", "证书：示例资质", "certificate"),
            ("certificate_validity", "有效期：长期有效", "certificate"),
            ("certificate", "证书：示例无期限说明", "certificate"),
            ("certificate", "证书：示例冲突资质", "certificate"),
            ("certificate_validity", "有效期：长期有效", "certificate"),
            ("detail_expiry", "到期日期：2028-03-01", "certificate"),
            ("award", "奖项：示例奖项", "award"),
            ("award_expiry", "奖项有效期：非长期", "award"),
        )
        self.assertEqual([r.perpetual for r in parsed.certificates], [1, None, None])
        self.assertEqual(parsed.certificates[2].valid_until, date(2028, 3, 1))
        self.assertEqual(parsed.awards[0].perpetual, 0)
        self.assertEqual(evidence["certificates.0.perpetual"], "有效期：长期有效")
        self.assertNotIn("certificates.2.perpetual", evidence)
        self.assertEqual(evidence["awards.0.perpetual"], "奖项有效期：非长期")

    def test_local_parser_preserves_collection_names_with_adjacent_metadata(self):
        source = SourceText(
            "姓名：合成候选人\n证书与资质\n"
            "证书：示例资质  发证机构：甲机构  取得日期：2020年2月29日\n"
            "有效期：2020-02-29 至 2028-02-29\n"
            "工作经历\n公司：甲科技有限公司\n团队人数：8位\n角色：流程负责人\n"
            "求职意向：采购助理\n到岗时间：2周"
        )
        profile, evidence, _ = map_local_profile(source)
        certificate = profile.certificates[0]
        self.assertEqual(
            (certificate.certificate_name, certificate.issuer_name),
            ("示例资质", "甲机构"),
        )
        self.assertEqual(certificate.issued_on, date(2020, 2, 29))
        self.assertEqual(profile.work[0].team_size, 8)
        self.assertEqual(profile.work[0].role_name, "流程负责人")
        self.assertEqual(profile.intents[0].notice_period_days, 14)
        self.assertTrue(all(item.quote in source.value for item in evidence))

    def test_local_parser_attaches_labelled_credential_scope_and_validity(self):
        source = SourceText(
            "姓名：合成候选人\n证书与资质\n"
            "证书：机动车驾驶证  准驾车型：C1\n"
            "有效期：至2028年2月\n"
            "证书：另一资质\n"
            "执业地域：中国\n"
            "有效期：2028年2月\n"
            "证照状态：已吊销\n"
            "语言：英语\n"
            "准驾车型：C2\n"
        )
        profile, evidence, _ = map_local_profile(source)
        license_, other = profile.certificates
        self.assertEqual(license_.credential_scope, "C1")
        self.assertEqual(license_.validity_note, "至2028年2月")
        self.assertIsNone(license_.valid_until)
        self.assertEqual(other.credential_scope, "中国")
        self.assertEqual(other.validity_note, "已吊销")
        quotes = {item.field: item.quote for item in evidence}
        self.assertEqual(quotes["certificates.0.credentialScope"], "准驾车型：C1")
        self.assertEqual(quotes["certificates.1.validityNote"], "证照状态：已吊销")

    def test_local_credential_values_and_evidence_mask_document_numbers(self):
        source = SourceText(
            "姓名：合成候选人\n证书与资质\n"
            "证书：机动车驾驶证（证号：AB-123456789）\n"
            "证照范围：中国（身份证号码：11010119900101123X）\n"
            "有效期说明：长期有效（驾驶证号码：AB-123456789）\n"
        )
        profile, evidence, _ = map_local_profile(source)
        (certificate,) = profile.certificates
        self.assertEqual(
            (
                certificate.certificate_name,
                certificate.credential_scope,
                certificate.validity_note,
            ),
            (
                "机动车驾驶证（证号：****）",
                "中国（身份证号码：****）",
                "长期有效（驾驶证号码：****）",
            ),
        )
        quotes = " ".join(item.quote for item in evidence or ())
        self.assertNotIn("AB-123456789", quotes)
        self.assertNotIn("11010119900101123X", quotes)
