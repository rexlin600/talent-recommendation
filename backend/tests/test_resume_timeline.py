"""Dated headers, source attribution and stable project links across reparse."""

import json
import unittest

from app.common.util.resume_backfill import backfill_profile
from app.common.util.resume_file_util import SourceText
from app.common.util.resume_mapping_util import (
    map_local_profile,
    validate_structured_mapping,
)
from app.schemas.resume.profile import ResumeProfile

WORK = """工作经验
2021.5
-
至今
远航集团
研发负责人
2020年9月
—
至今
成都星河医疗科技
高级工程师
团队协作
2019.12
-
2020.9
蓝海数据
高级工程师"""

PROJECTS = """项目经验
2020年9月
—
至今
健康服务平台
星河医疗
责任描述
建设服务平台。
2019.12
-
2020.9
出行服务系统
蓝海数据
项目描述
建设服务系统。"""


def mapped(text, profile=None, evidence=(), **flags):
    return validate_structured_mapping(
        json.dumps({"profile": profile or {}, "evidence": list(evidence), **flags}),
        SourceText(text),
    )


class TimelineTests(unittest.TestCase):
    def test_repeated_names_and_periods_recover_from_the_same_header(self):
        raw = WORK + "\n技能特长\n基础知识\n" + PROJECTS
        partial = {
            "work": [{"companyName": "远航集团"}, {"companyName": "成都星河医疗科技"}],
            "projects": [{"projectName": "健康服务平台", "workIndex": 0}],
        }
        result = mapped(
            raw,
            partial,
            [
                {"field": "work.1.positionTitle", "quote": "高级工程师"},
                {"field": "projects.0.workIndex", "quote": "远航集团"},
            ],
        )
        self.assertFalse(result.warnings)
        self.assertEqual(len(result.profile.work), 3)
        self.assertEqual([r.work_index for r in result.profile.projects], [1, 2])
        self.assertEqual(
            [r.is_ongoing for r in result.profile.work], [True, True, False]
        )
        self.assertEqual(str(result.profile.work[-1].end_date), "2020-09-01")
        self.assertEqual(result.profile.work[-1].end_precision, 2)
        self.assertEqual(result.profile.work[-1].position_title, "高级工程师")
        self.assertEqual(result.profile.projects[0].company_name, "星河医疗")
        proof = {item.field: item.quote for item in result.evidence}
        self.assertTrue(all(q in raw for q in proof.values()))
        self.assertIn("蓝海数据\n高级工程师", proof["work.2.companyName"])
        self.assertIn("出行服务系统\n蓝海数据", proof["projects.1.workIndex"])
        self.assertIn("2020年9月\n—\n至今", proof["projects.0.isOngoing"])
        self.assertNotIn("work.1.endDate", proof)
        self.assertNotIn("团队协作", "".join(proof.values()))

    def test_backfill_maps_to_archived_work_indexes_and_preserves_manual_facts(self):
        raw = WORK + "\n" + PROJECTS
        known = ResumeProfile.model_validate(
            {
                "work": [{"companyName": "蓝海数据"}, {"companyName": "远航集团"}],
                "projects": [
                    {"projectName": "出行服务系统", "projectContent": "人工核定内容"}
                ],
            }
        )
        outcome = mapped(raw)
        result = backfill_profile(known, outcome.profile, outcome.evidence, raw)
        self.assertFalse(result.conflicts)
        self.assertEqual([p.work_index for p in result.profile.projects], [0, 2])
        self.assertEqual(result.profile.work[0].start_date.year, 2019)
        self.assertTrue(result.profile.work[1].is_ongoing)
        self.assertEqual(result.profile.projects[0].project_content, "人工核定内容")
        self.assertEqual(result.paths["work.1.positionTitle"], "work.2.positionTitle")
        repeated = backfill_profile(
            result.profile, outcome.profile, outcome.evidence, raw
        )
        self.assertFalse(repeated.filled)
        self.assertFalse(repeated.conflicts)

    def test_ambiguous_disjoint_or_client_companies_do_not_create_links(self):
        work = """工作经历
2020-01 - 2022-12
北京辰光医疗科技
工程师
2021-01 - 2023-10
杭州辰光医疗科技
顾问
项目经历
"""
        for name, period in [
            ("辰光医疗", "2021.03-2021.07"),
            ("北京辰光医疗科技", "2014.03-2015.01"),
            ("客户：北京辰光医疗科技", "2021.03-2021.07"),
            ("其他公司", "2021.03-2021.07"),
        ]:
            with self.subTest(name=name):
                raw = work + f"{period}\n示例项目\n{name}\n项目描述\n交付系统。"
                result = mapped(
                    raw,
                    {"projects": [{"projectName": "示例项目"}]},
                    [{"field": "projects.0.projectName", "quote": "示例项目"}],
                )
                self.assertEqual(len(result.profile.work), 2)
                self.assertEqual(len(result.profile.projects), 1)
                self.assertIsNone(result.profile.projects[0].work_index)
                self.assertFalse(
                    any(e.field.endswith("workIndex") for e in result.evidence)
                )

    def test_dates_disambiguate_two_tenures_at_one_company(self):
        raw = """工作经历
2015年 至 2017年
远航公司
工程师
2020年 - 至今
远航公司
经理
项目经历
2022.5—2022.11
系统重构
远航公司
2016年 - 2023年
业务系统
远航公司"""
        result = mapped(raw)
        self.assertEqual(len(result.profile.work), 2)
        self.assertEqual([p.work_index for p in result.profile.projects], [1, None])
        self.assertEqual(result.profile.work[0].end_precision, 1)

    def test_same_month_same_title_distinct_companies_and_partial_overlap(self):
        raw = """工作经历
2020/04-2020/04
示范文具店
门店销售（全职）
2020/04-2020/06
远航商贸
门店销售(全职)
项目经历
2020/03-2020/05
商品推介
所属公司：远航商贸"""
        outcome = mapped(raw)
        self.assertEqual(
            [w.position_title for w in outcome.profile.work], ["门店销售"] * 2
        )
        self.assertEqual([w.employment_type for w in outcome.profile.work], [1, 1])
        self.assertEqual(outcome.profile.projects[0].work_index, 1)
        self.assertEqual(outcome.profile.projects[0].start_date.month, 3)
        self.assertEqual(outcome.profile.work[1].start_date.month, 4)

    def test_period_below_labels_local_and_cloud_share_the_same_facts(self):
        raw = """工作经历
公司：示范科技
职位：测试工程师
工作时间：2021/02/03 -
2022/05/06
项目经历
项目名称：回归测试系统
所属公司：示范科技
2021.04 - 2022.02"""
        local, _, _ = map_local_profile(SourceText(raw))
        for profile in (local, mapped(raw).profile):
            self.assertEqual(len(profile.work), 1)
            self.assertEqual(len(profile.projects), 1)
            self.assertEqual(profile.work[0].start_precision, 3)
            self.assertEqual(profile.work[0].end_date.day, 6)
            self.assertEqual(profile.projects[0].work_index, 0)

    def test_inline_ocr_columns_preserve_repeated_roles_and_periods(self):
        raw = """工作经历
2023/12-2023/12 远航文具店 门店店长
接待来访客户。
2023/12-2024/01 星河商贸 门店店长（全职）
项目经历
店铺系统 | 星河商贸 | 2023/12-2024/01"""
        result = mapped(raw, {"work": [{"companyName": "远航文具店"}]})
        local, _, _ = map_local_profile(SourceText(raw))
        for profile in (local, result.profile):
            self.assertEqual([w.position_title for w in profile.work], ["门店店长"] * 2)
            self.assertEqual([w.end_date.month for w in profile.work], [12, 1])
            self.assertEqual(profile.work[1].employment_type, 1)
            self.assertEqual(profile.projects[0].work_index, 1)
        quotes = {e.field: e.quote for e in result.evidence}
        self.assertEqual(quotes["work.0.endDate"], raw.splitlines()[1])
        self.assertEqual(quotes["work.1.startDate"], raw.splitlines()[3])
        old = ResumeProfile.model_validate(
            {"work": [{"companyName": "远航文具店"}, {"companyName": "星河商贸"}]}
        )
        filled = backfill_profile(old, result.profile, result.evidence, raw)
        self.assertFalse(filled.conflicts)
        self.assertEqual(filled.profile.work, result.profile.work)
        self.assertEqual(filled.profile.projects, result.profile.projects)

    def test_malformed_ranges_unrelated_sections_and_unsafe_sources(self):
        for raw in (
            "工作经验\n2024/05-2024/07 参与开发 服务平台",
            "工作经验\n2024/05-2024/07 甲公司 北京 研发经理",
            "技能特长\n2020.01 - 2022.01\n样例公司\n工程师",
            "工作经历\n2024.05 - 2023.10\n样例公司\n工程师",
            "工作经历\n2020.13 - 至今\n样例公司\n工程师",
            "工作经历\n2019.03\n-\n项目经历\n示例公司\n职员",
        ):
            with self.subTest(raw=raw):
                self.assertFalse(mapped(raw).profile.work)
        for flag in ("multiplePeople", "notResume"):
            self.assertFalse(mapped(WORK, **{flag: True}).profile.work)
        raw = "工作经历\n2021.01 - 2022.01\n示例公司\n工程师"
        boundary = raw.index("示例公司")
        pages = [(0, boundary, 1), (boundary, len(raw), 2)]
        local, _, _ = map_local_profile(SourceText(raw, pages=pages))
        self.assertFalse(local.work)
