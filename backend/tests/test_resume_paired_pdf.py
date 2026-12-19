"""Observation-level checks for double-printed PDF exports."""

from unittest import TestCase

from app.common.util.resume_file_util import SourceText
from app.common.util.resume_mapping_util import map_local_profile


def bold(text):
    return text + "\n" + text + "\n"


HEADER = (
    "应聘职位：区域经理\n男\n|\n30岁(1995年8月)\n|\n工作8年\n|\n本科\n|\n现居住地：上海\n"
    + bold("求职意向")
    + bold("导购员")
    + bold("广州")
    + "5千-1万/月\n|\n全职\n"
    + bold("工作经历")
)
FIRST = (
    bold("合成零售有限公司")
    + bold("店员")
    + bold("(营业员)")
    + "5000 - 8000 元/月\n2022.11 -\n2024.06\n(1年8个月)\n工作描述\n负责到店顾客接待。\n"
)
SECOND = (
    bold("合成商贸公司")
    + bold("销售代表")
    + "2024.07 - 至今\n(8个月)\n工作描述\n负责拓展新客户。\n"
)
EDUCATION = (
    bold("教育经历") + bold("样例大学") + bold("市场营销") + "2018.09 - 2022.06\n本科\n"
)


def parse(*pages):
    offsets = []
    prefix = ""
    for page, text in enumerate(pages, 1):
        offsets.append((len(prefix), len(prefix) + len(text), page))
        prefix += text
    return map_local_profile(SourceText(prefix, pages=offsets))


class PairedExportTests(TestCase):
    def test_same_row_anchors_with_physical_quotes_and_no_role_leakage(self):
        profile, evidence, _ = parse(HEADER + FIRST, SECOND + EDUCATION)
        self.assertEqual(profile.basic.birth_year, 1995)
        self.assertEqual(profile.basic.birth_month, 8)
        self.assertEqual(profile.basic.gender_code, 1)
        self.assertEqual(
            [(r.expected_title, r.expected_city) for r in profile.intents],
            [("导购员", "广州")],
        )
        self.assertEqual(
            [(w.company_name, w.position_title, w.work_content) for w in profile.work],
            [
                ("合成零售有限公司", "店员", "负责到店顾客接待。"),
                ("合成商贸公司", "销售代表", "负责拓展新客户。"),
            ],
        )
        self.assertEqual(str(profile.work[0].end_date), "2024-06-01")
        self.assertTrue(profile.work[1].is_ongoing)
        self.assertEqual(
            [
                (r.school_name, r.major_name, r.education_level)
                for r in profile.education
            ],
            [("样例大学", "市场营销", 3)],
        )
        proofs = {p.field: p for p in evidence}
        self.assertEqual(proofs["work.1.workContent"].location, "第 2 页")
        self.assertEqual(proofs["work.0.startDate"].quote, "2022.11 -\n2024.06")
        for proof in evidence:
            self.assertIn(proof.quote, HEADER + FIRST + SECOND + EDUCATION)

    def test_broken_record_cannot_supply_previous_actions_or_misplaced_dates(self):
        for broken in (
            SECOND.replace("2024.07 - 至今", "2024.07 - 2023.09"),
            SECOND.replace("2024.07 - 至今", "2024.13 - 至今"),
            SECOND.replace(bold("销售代表"), "销售代表\n"),
            SECOND.replace("工作描述", "项目描述"),
        ):
            with self.subTest(broken=broken):
                profile, _, _ = parse(HEADER + FIRST + broken)
                self.assertEqual(
                    [x.work_content for x in profile.work], ["负责到店顾客接待。"]
                )
                self.assertEqual(len(profile.education), 1)
                self.assertIsNone(profile.education[0].school_name)
                self.assertIsNone(profile.education[0].end_date)

    def test_do_not_join_across_pages_or_multiple_applicants(self):
        profile, _, _ = parse(
            HEADER + FIRST.split("2022.11")[0], "2022.11" + FIRST.split("2022.11")[1]
        )
        self.assertFalse(profile.work)
        profile, _, _ = parse(HEADER + FIRST, HEADER + SECOND)
        self.assertFalse(profile.work)
        self.assertFalse(profile.intents)
        profile, _, _ = parse(HEADER.replace(bold("广州"), "广州\n") + FIRST)
        self.assertFalse(profile.intents)
