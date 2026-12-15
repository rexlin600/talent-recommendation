import unittest

from app.common.util.resume_backfill import backfill_profile, compare_backfill_fields
from app.common.util.resume_file_util import SourceText
from app.common.util.resume_manual_protection import ManualEditProtection
from app.common.util.resume_mapping_util import map_local_profile
from app.schemas.resume.profile import ResumeProfile
from app.schemas.resume.response import EvidenceItem, ParseBackfill
from app.services.resume.archive import ArchiveService
from app.services.resume.reparse_review import (
    ReviewAttempt,
    apply_review_decisions,
    build_review_changes,
    describe_review_changes,
)


def profile(**sections):
    return ResumeProfile.model_validate(sections)


def apply(current, parsed, quotes, **kwargs):
    evidence = [
        EvidenceItem(field=field, quote=quote) for field, quote in quotes.items()
    ]
    return backfill_profile(
        current, parsed, evidence, "\n".join(dict.fromkeys(quotes.values())), **kwargs
    )


class ResumeBackfillTests(unittest.TestCase):
    def test_same_homepage_keeps_category_only_with_proven_identical_url(self):
        url = "https://github.com/example"
        old = profile(links=[{"linkType": 1, "url": url}])
        parsed = profile(links=[{"linkType": 2, "url": url}])
        proof = {"links.0.url": url, "links.0.linkType": url}
        result = apply(old, parsed, proof)
        self.assertEqual(result.profile, old)
        self.assertFalse(result.filled)
        self.assertFalse(result.conflicts)
        self.assertEqual(set(result.paths), set(proof))
        before, after = [p.model_dump(by_alias=True) for p in (old, parsed)]
        for key in proof:
            self.assertTrue(ArchiveService._same_reviewed_value(key, before, after))
        guard = ManualEditProtection(None, 1, {"fields": ["links.0.linkType"]})
        protected = apply(old, parsed, proof, protection=guard)
        self.assertIn("links.0.linkType", protected.conflicts)
        self.assertTrue(apply(old, parsed, {"links.0.linkType": url}).conflicts)
        for changed in (
            {"linkType": 3, "url": url},
            {"linkType": 2, "url": url, "title": "新标题"},
            {"linkType": 2, "url": url + "/different"},
        ):
            other = {"links": [changed]}
            self.assertFalse(
                ArchiveService._same_reviewed_value(
                    "links.0.url", before, profile(**other).model_dump(by_alias=True)
                )
            )
        spoof = "https://example.invalid/github.com/example"
        result = apply(
            profile(links=[{"linkType": 1, "url": spoof}]),
            profile(links=[{"linkType": 2, "url": spoof}]),
            {key: spoof for key in proof},
        )
        self.assertTrue(result.conflicts)

    def test_reparse_review_groups_coupled_dates_and_matches_reordered_work(self):
        archive = profile(
            work=[
                {"companyName": "乙公司"},
                {
                    "companyName": "甲公司",
                    "positionTitle": "主管",
                    "startDate": "2020-01-01",
                    "startPrecision": 1,
                    "endDate": "2021-01-01",
                    "endPrecision": 1,
                },
            ]
        )
        parsed = profile(
            work=[
                {
                    "companyName": "甲公司",
                    "positionTitle": "主管",
                    "startDate": "2021-12-01",
                    "startPrecision": 2,
                    "endDate": "2024-01-01",
                    "endPrecision": 1,
                },
                {"companyName": "乙公司"},
            ]
        )
        attempts = [
            ReviewAttempt(9, 3, parsed, ["work.0.startDate", "work.0.endDate"]),
            ReviewAttempt(8, 2, parsed, ["work.0.startDate"]),
        ]
        [change] = build_review_changes(archive, attempts)
        self.assertEqual(change.target_path, "work.1")
        self.assertEqual(change.attempt_id, 9)
        result, _ = apply_review_decisions(archive, [change], {change.id: "parsed"})
        self.assertEqual(result.work[0], archive.work[0])
        self.assertEqual(result.work[1], parsed.work[0])

    def test_reparse_review_can_add_unmatched_education_and_mask_contact_changes(self):
        archive = profile(
            contacts=[{"contactType": 2, "value": "archive@example.invalid"}]
        )
        parsed = profile(
            contacts=[{"contactType": 2, "value": "latest@example.invalid"}],
            education=[{"educationLevel": 1}],
        )
        attempts = [
            ReviewAttempt(
                9, 2, parsed, ["education.0.educationLevel", "contacts.0.value"]
            )
        ]
        changes = build_review_changes(archive, attempts)
        [education, contact], masked = describe_review_changes(
            archive, attempts, changes, mask_contacts=True
        )
        self.assertTrue(masked)
        self.assertTrue(education.adoption_note)
        self.assertIsNone(education.unavailable_reason)
        value = next(
            field for field in contact.fields if field.field.endswith(".value")
        )
        self.assertTrue(value.changed)
        self.assertEqual((value.archive.value, value.parsed.value), ("****", "****"))
        result, _ = apply_review_decisions(
            archive, changes, {contact.id: "archive", education.id: "parsed"}
        )
        self.assertEqual(result.education, parsed.education)
        self.assertEqual(result.contacts, archive.contacts)

    def test_comparison_matches_reordered_work_and_masks_contacts_across_snapshots(
        self,
    ):
        previous = profile(
            work=[
                {"companyName": "甲公司", "responsibilities": "旧版甲职责"},
                {"companyName": "乙公司", "responsibilities": "旧版乙职责"},
            ],
            contacts=[{"contactType": 2, "value": "previous@example.invalid"}],
        )
        parsed = profile(
            work=[
                {"companyName": "乙公司", "responsibilities": "新版乙职责"},
                {"companyName": "甲公司", "responsibilities": "新版甲职责"},
            ],
            contacts=[{"contactType": 2, "value": "latest@example.invalid"}],
        )
        archive = profile(
            work=[{"companyName": "乙公司", "responsibilities": "已确认乙职责"}],
            contacts=[{"contactType": 2, "value": "archive@example.invalid"}],
        )
        fields, masked = compare_backfill_fields(
            parsed,
            previous,
            archive,
            ParseBackfill(
                filled=[],
                conflicts=["work.0.responsibilities", "contacts.0.value"],
                paths={},
            ),
            mask_contacts=True,
        )
        self.assertTrue(masked)
        work, contact = fields
        self.assertEqual(work.previous.field, "work.1.responsibilities")
        self.assertEqual(work.previous.value, "旧版乙职责")
        self.assertEqual(work.archive.value, "已确认乙职责")
        self.assertTrue(contact.changed)
        self.assertEqual(
            [contact.previous.value, contact.parsed.value, contact.archive.value],
            ["****", "****", "****"],
        )

    def test_word_education_modes_fill_matching_rows_without_replacing_known_values(
        self,
    ):
        raw = (
            "林样例点击此处联系候选人\n教育经历\n"
            "甲学院   市场营销\n2017.09 - 2020.06    大专    非全日制    统招\n"
            "乙学院   软件工程\n2020.09 - 2024.06    本科    全日制    非统招"
        )
        parsed, proof, _ = map_local_profile(SourceText(raw))
        current = profile(
            education=[
                {"schoolName": "乙学院", "isFullTime": False},
                {"schoolName": "甲学院"},
            ],
        )
        result = backfill_profile(current, parsed, proof, raw)
        self.assertEqual(
            [
                (row.school_name, row.is_full_time, row.is_unified_admission)
                for row in result.profile.education
            ],
            [("乙学院", False, False), ("甲学院", False, True)],
        )
        self.assertIn("education.1.isFullTime", result.conflicts)

    def test_matches_sparse_roles_after_reordering_and_appends_education(self):
        old = profile(work=[{"positionTitle": "销售"}, {"positionTitle": "顾问"}])
        new = profile(
            work=[
                {
                    "companyName": "乙公司",
                    "positionTitle": "顾问",
                    "workContent": "完成交接",
                    "startDate": "2020-01-01",
                    "startPrecision": 1,
                },
                {"companyName": "甲公司", "positionTitle": "销售"},
            ],
            education=[{"schoolName": "北院", "majorName": "管理"}],
            projects=[{"projectName": "项目甲", "workIndex": 0}],
        )
        quotes = {
            "work.0.companyName": "乙公司 顾问",
            "work.0.positionTitle": "乙公司 顾问",
            "work.0.workContent": "完成交接",
            "work.0.startDate": "2020—2022",
            "work.0.startPrecision": "2020—2022",
            "work.1.companyName": "甲公司 销售",
            "work.1.positionTitle": "甲公司 销售",
            "education.0.schoolName": "北院",
            "education.0.majorName": "管理",
            "projects.0.projectName": "乙公司 项目甲",
            "projects.0.workIndex": "乙公司 项目甲",
        }
        first = apply(old, new, quotes)
        self.assertFalse(first.conflicts)
        self.assertEqual(
            [row.company_name for row in first.profile.work], ["甲公司", "乙公司"]
        )
        self.assertEqual(first.profile.work[1].work_content, "完成交接")
        self.assertEqual(first.profile.projects[0].work_index, 1)
        self.assertEqual(first.profile.education[0].major_name, "管理")
        self.assertEqual(first.paths["work.0.workContent"], "work.1.workContent")
        self.assertEqual(first.paths["work.1.positionTitle"], "work.0.positionTitle")
        self.assertEqual(first.paths["projects.0.workIndex"], "projects.0.workIndex")
        self.assertIsNone(old.work[1].company_name)
        again = apply(first.profile, new, quotes)
        self.assertEqual(again.profile, first.profile)
        self.assertFalse(again.filled)
        self.assertFalse(again.conflicts)

    def test_ambiguous_sparse_rows_do_not_share_facts_or_associations(self):
        old = profile(work=[{"positionTitle": "顾问"}, {"positionTitle": "顾问"}])
        new = profile(
            work=[{"positionTitle": "顾问", "companyName": "甲公司"}],
            projects=[{"projectName": "甲项目", "workIndex": 0}],
        )
        result = apply(
            old,
            new,
            {
                "work.0.positionTitle": "甲公司 顾问",
                "work.0.companyName": "甲公司 顾问",
                "projects.0.projectName": "甲公司 甲项目",
                "projects.0.workIndex": "甲公司 甲项目",
            },
        )
        self.assertEqual(result.profile.work, old.work)
        self.assertIsNone(result.profile.projects[0].work_index)
        self.assertIn("work.0.companyName", result.conflicts)
        self.assertIn("projects.0.workIndex", result.conflicts)
        self.assertNotIn("work.0.positionTitle", result.paths)

    def test_preserves_manual_content_clears_deleted_rows_and_absent_proof(self):
        old = profile(work=[{"companyName": "甲公司", "positionTitle": "人工岗位"}])
        base = profile(
            work=[{"companyName": "甲公司", "workContent": "已清空的说明"}],
            education=[{"schoolName": "已删除学校"}],
        )
        new = profile(
            work=[
                {
                    "companyName": "甲公司",
                    "positionTitle": "原岗位",
                    "workContent": "重新提取的说明",
                    "workCity": "杭州",
                    "teamSize": 4,
                }
            ],
            education=[{"schoolName": "已删除学校"}],
        )
        quotes = {
            "work.0.companyName": "甲公司",
            "work.0.positionTitle": "原岗位",
            "work.0.workContent": "重新提取的说明",
            "work.0.workCity": "杭州",
            "work.0.teamSize": "无关文字",
            "education.0.schoolName": "已删除学校",
        }
        result = apply(old, new, quotes, baseline=base, manual_edits=True)
        self.assertEqual(result.profile.work[0].position_title, "人工岗位")
        self.assertEqual(result.profile.education, [])
        self.assertIsNone(result.profile.work[0].work_content)
        self.assertIsNone(result.profile.work[0].team_size)
        self.assertNotIn("work.0.teamSize", result.paths)
        self.assertIn("education.0.schoolName", result.conflicts)
        blocked = apply(old, new, quotes, manual_edits=True)
        self.assertFalse(blocked.filled)

    def test_respects_explicit_user_field_and_row_tombstones(self):
        class Deleted:
            def blocks_field(self, path):
                return path == "work.0.workCity"

            def blocks_row(self, section, incoming):
                return section == "awards" and incoming["awardName"] == "优秀奖"

        old = profile(work=[{"companyName": "甲公司"}])
        new = profile(
            work=[{"companyName": "甲公司", "workCity": "武汉"}],
            awards=[{"awardName": "优秀奖"}],
        )
        result = apply(
            old,
            new,
            {
                "work.0.companyName": "甲公司",
                "work.0.workCity": "武汉",
                "awards.0.awardName": "优秀奖",
            },
            protection=Deleted(),
        )
        self.assertFalse(result.filled)
        self.assertEqual(result.profile, old)
        self.assertEqual(
            set(result.conflicts), {"work.0.workCity", "awards.0.awardName"}
        )

    def test_date_pair_and_ongoing_state_remain_consistent(self):
        old = profile(work=[{"companyName": "甲公司", "isOngoing": True}])
        new = profile(
            work=[
                {
                    "companyName": "甲公司",
                    "startDate": "2020-02-01",
                    "startPrecision": 2,
                    "endDate": "2022-01-01",
                    "endPrecision": 1,
                }
            ]
        )
        result = apply(
            old,
            new,
            {
                "work.0.companyName": "甲公司",
                "work.0.startDate": "2020年2月",
                "work.0.endDate": "2022年",
                "work.0.endPrecision": "2022年",
            },
        )
        self.assertEqual(result.profile.work, old.work)
        self.assertIn("work.0.startDate", result.conflicts)
        self.assertIn("work.0.endDate", result.conflicts)

    def test_only_verified_unique_missing_contact_type_is_eligible(self):
        old = profile(
            basic={"name": "林样例"},
            contacts=[{"contactType": 1, "value": "13800000000"}],
        )
        new = profile(
            basic={"name": "林样例", "reportedAge": 28},
            contacts=[
                {"contactType": 1, "value": "13900000000"},
                {"contactType": 2, "value": "sample@example.org"},
                {"contactType": 3, "value": "wechat_unverified"},
            ],
        )
        quotes = {
            "basic.name": "林样例",
            "basic.reportedAge": "28岁",
            "contacts.0.value": "13900000000",
            "contacts.1.value": "sample@example.org",
        }
        result = apply(old, new, quotes, allow_new_contacts=True)
        self.assertEqual(
            [(c.contact_type, c.value) for c in result.profile.contacts],
            [(1, "13800000000"), (2, "sample@example.org")],
        )
        self.assertIsNone(result.profile.basic.reported_age)
        self.assertNotIn("basic.reportedAge", result.paths)
        self.assertEqual(result.conflicts, ("contacts.0.value",))
        self.assertNotIn("contacts.2.value", result.paths)
        self.assertEqual(apply(old, new, quotes).profile.contacts, old.contacts)

    def test_secondary_groups_keep_evidence_and_exclude_catalog_identifiers(self):
        old = profile()
        new = profile(
            certificates=[{"certificateName": "证书甲", "certificateId": "2"}],
            awards=[{"awardName": "奖项甲"}],
            skills=[{"skillName": "Python", "skillType": 1}],
            languages=[{"languageName": "英语", "abilityName": "读写"}],
            intents=[{"expectedTitle": "测试工程师"}],
            evaluation={"summary": "喜欢协作"},
            links=[{"linkType": 1, "url": "https://example.org/cv"}],
        )
        quotes = {
            "certificates.0.certificateName": "证书甲",
            "awards.0.awardName": "奖项甲",
            "skills.0.skillName": "技能：Python",
            "skills.0.skillType": "技能：Python",
            "languages.0.languageName": "英语",
            "languages.0.abilityName": "读写",
            "intents.0.expectedTitle": "测试工程师",
            "evaluation.summary": "喜欢协作",
            "links.0.linkType": "个人网站",
            "links.0.url": "https://example.org/cv",
        }
        result = apply(old, new, quotes)
        self.assertEqual(result.profile.skills, new.skills)
        self.assertEqual(result.profile.awards, new.awards)
        self.assertEqual(result.profile.languages, new.languages)
        self.assertEqual(result.profile.intents, new.intents)
        self.assertEqual(result.profile.evaluation, new.evaluation)
        self.assertIsNone(result.profile.certificates[0].certificate_id)
        self.assertEqual(result.profile.links, new.links)

    def test_dates_keep_endpoint_and_precision_and_decimal_values_compare_numerically(
        self,
    ):
        old = profile(
            work=[{"companyName": "甲公司"}],
            intents=[
                {
                    "expectedTitle": "销售",
                    "salaryMin": "8000.00",
                    "salaryMax": "15000.00",
                }
            ],
        )
        new = profile(
            basic={
                "workStartYear": 2022,
                "workStartMonth": 1,
                "workStartYearInferred": True,
            },
            work=[
                {
                    "companyName": "甲公司",
                    "startDate": "2022-01-01",
                    "startPrecision": 1,
                    "endDate": "2022-01-01",
                    "endPrecision": 1,
                    "isOngoing": False,
                }
            ],
            intents=[{"expectedTitle": "销售", "salaryMin": 8000, "salaryMax": 15000}],
        )
        dates = "2019 - 2022 (3年)"
        quotes = dict.fromkeys(
            (
                "work.0.startDate",
                "work.0.startPrecision",
                "work.0.endDate",
                "work.0.endPrecision",
                "work.0.isOngoing",
            ),
            dates,
        )
        quotes.update(
            {
                "work.0.companyName": "甲公司",
                "intents.0.expectedTitle": "销售",
                "intents.0.salaryMin": "8千-1.5万/月",
                "intents.0.salaryMax": "8千-1.5万/月",
            }
        )
        result = apply(old, new, quotes)
        self.assertIsNone(result.profile.work[0].start_date)
        self.assertEqual(result.profile.work[0].end_date.year, 2022)
        self.assertFalse(result.profile.work[0].is_ongoing)
        self.assertEqual(
            set(result.conflicts), {"work.0.startDate", "work.0.startPrecision"}
        )
        self.assertIn("intents.0.salaryMax", result.paths)

    def test_repeated_quotes_need_a_source_location_and_other_companys_header_cannot_supply_fields(
        self,
    ):
        old = profile(work=[{"companyName": "甲公司"}, {"companyName": "乙公司"}])
        new = profile(
            work=[
                {
                    "companyName": "甲公司",
                    "departmentName": "销售部",
                    "workContent": "整理报表",
                },
                {"companyName": "乙公司", "workContent": "整理报表"},
            ]
        )
        raw = "甲公司\n整理报表\n乙公司 销售部\n整理报表"
        evidence = [
            EvidenceItem(field=field, quote=quote, location=location)
            for field, quote, location in (
                ("work.0.companyName", "甲公司", None),
                ("work.1.companyName", "乙公司", None),
                ("work.0.departmentName", "销售部", "第 3 行"),
                ("work.0.workContent", "整理报表", None),
                ("work.1.workContent", "整理报表", "第 4 行"),
            )
        ]
        result = backfill_profile(old, new, evidence, raw)
        self.assertIsNone(result.profile.work[0].department_name)
        self.assertIsNone(result.profile.work[0].work_content)
        self.assertEqual(result.profile.work[1].work_content, "整理报表")
        self.assertEqual(
            set(result.conflicts), {"work.0.departmentName", "work.0.workContent"}
        )

    def test_disjoint_terms_at_same_company_are_not_combined(self):
        old = profile(
            work=[
                {
                    "companyName": "甲公司",
                    "startDate": "2010-01-01",
                    "startPrecision": 1,
                    "endDate": "2012-01-01",
                    "endPrecision": 1,
                }
            ]
        )
        new = profile(
            work=[
                {
                    "companyName": "甲公司",
                    "startDate": "2018-01-01",
                    "startPrecision": 1,
                    "endDate": "2020-01-01",
                    "endPrecision": 1,
                }
            ]
        )
        quotes = dict.fromkeys(
            (
                "work.0.startDate",
                "work.0.startPrecision",
                "work.0.endDate",
                "work.0.endPrecision",
            ),
            "2018-2020",
        )
        quotes["work.0.companyName"] = "甲公司"
        result = apply(old, new, quotes)
        self.assertEqual(
            [row.start_date.year for row in result.profile.work], [2010, 2018]
        )
        self.assertEqual(result.paths["work.0.startDate"], "work.1.startDate")
        self.assertFalse(apply(result.profile, new, quotes).filled)

    def test_structured_input_proves_its_numeric_education_fields_by_path(self):
        from app.common.util.resume_mapping_util import parse_structured_profile

        result = parse_structured_profile(
            {
                "education": [
                    {
                        "schoolName": "合成学院",
                        "educationLevel": 3,
                        "isFullTime": True,
                        "startDate": "2017-01-01",
                        "startPrecision": 1,
                    }
                ],
            }
        )
        merged = backfill_profile(
            profile(), result.profile, result.evidence, result.raw_text
        )
        self.assertEqual(merged.profile.education, result.profile.education)
        self.assertFalse(merged.conflicts)

    def test_disclosures_match_confirmed_catalog_labels_and_do_not_change_references(
        self,
    ):
        titles = ["销售助理", "广告制作", "活动策划"]
        orig = "北京-朝阳区"
        old = profile(
            basic={
                "ethnicity": "汉族",
                "ethnicityRaw": "汉",
                "currentLocation": "朝阳区",
                "currentLocationRaw": "北京 朝阳区",
                "currentCityCode": "110105",
            },
            intents=[
                {
                    "expectedTitle": t,
                    "expectedCity": "朝阳区",
                    "expectedCityRaw": orig,
                    "expectedCityCode": "110105",
                }
                for t in titles
            ],
        )
        new = profile(
            basic={"ethnicity": "汉", "currentLocation": "北京 朝阳区"},
            intents=[
                {"expectedTitle": t, "expectedCity": orig} for t in reversed(titles)
            ],
        )
        quotes = {
            "basic.ethnicity": "民族：汉",
            "basic.currentLocation": "现居北京 朝阳区",
        }
        for i, row in enumerate(new.intents):
            quotes[f"intents.{i}.expectedTitle"] = row.expected_title
            quotes[f"intents.{i}.expectedCity"] = orig
        result = apply(old, new, quotes)
        self.assertEqual(result.profile, old)
        self.assertFalse(result.conflicts)
        self.assertFalse(result.filled)
        self.assertEqual(
            result.paths["intents.0.expectedCity"], "intents.2.expectedCity"
        )

        # A different province's district with the same label remains a real conflict.
        other = profile(basic={"currentLocation": "长春 朝阳区"})
        conflict = apply(old, other, {"basic.currentLocation": "长春 朝阳区"})
        self.assertEqual(conflict.conflicts, ("basic.currentLocation",))
        self.assertEqual(conflict.profile.basic, old.basic)

    def test_company_boundaries_block_another_job_body_but_allow_a_leading_period(self):
        old = profile(work=[{"companyName": "甲公司"}, {"companyName": "乙公司"}])
        new = profile(
            work=[
                {"companyName": "甲公司", "workContent": "乙客户支持"},
                {
                    "companyName": "乙公司",
                    "startDate": "2019-01-01",
                    "startPrecision": 1,
                    "endDate": "2020-01-01",
                    "endPrecision": 1,
                },
            ]
        )
        raw = "甲公司\n甲售后服务\n2019-2020\n乙公司\n乙客户支持"
        quotes = {
            "work.0.companyName": "甲公司",
            "work.1.companyName": "乙公司",
            "work.0.workContent": "乙客户支持",
        }
        for key in ("startDate", "startPrecision", "endDate", "endPrecision"):
            quotes[f"work.1.{key}"] = "2019-2020"
        result = backfill_profile(
            old, new, [EvidenceItem(field=k, quote=v) for k, v in quotes.items()], raw
        )
        self.assertEqual(result.conflicts, ("work.0.workContent",))
        self.assertIsNone(result.profile.work[0].work_content)
        self.assertEqual(result.profile.work[1].start_date.year, 2019)
        self.assertEqual(result.profile.work[1].end_date.year, 2020)

    def test_project_employer_alone_cannot_select_one_of_two_tenures(self):
        jobs = [
            {
                "companyName": "甲公司",
                "positionTitle": "店员",
                "startDate": "2018-01-01",
                "startPrecision": 1,
            },
            {
                "companyName": "甲公司",
                "positionTitle": "店长",
                "startDate": "2021-01-01",
                "startPrecision": 1,
            },
        ]
        old = profile(work=jobs)
        new = profile(work=jobs, projects=[{"projectName": "乙项目", "workIndex": 1}])
        quote = {
            "work.0.companyName": "甲公司 店员",
            "work.0.positionTitle": "甲公司 店员",
            "work.1.companyName": "甲公司 店长",
            "work.1.positionTitle": "甲公司 店长",
            "work.0.startDate": "2018年",
            "work.0.startPrecision": "2018年",
            "work.1.startDate": "2021年",
            "work.1.startPrecision": "2021年",
            "projects.0.projectName": "甲公司 乙项目",
            "projects.0.workIndex": "甲公司 乙项目",
        }
        first = apply(old, new, quote)
        self.assertIsNone(first.profile.projects[0].work_index)
        self.assertIn("projects.0.workIndex", first.conflicts)
