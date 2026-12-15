import unittest
from datetime import datetime

from sqlalchemy import create_engine

from app.common.constants.talent_constants import DIMENSION_KEYS
from app.dao.talent.profile import _read_catalog, input_digest
from app.services.talent.profile.dimensions import generate_dimension
from app.services.talent.profile.display import item_fields
from app.services.talent.profile.findings import summarize
from app.services.talent.profile.service import _portrait_contents

AS_OF = datetime(2026, 12, 3)


def portrait(facts=None, knowledge=None):
    frozen = {
        "primary_resume_id": 1,
        "facts": facts or {},
        "knowledge": knowledge or {},
    }
    dimensions = {key: generate_dimension(key, frozen, AS_OF) for key in DIMENSION_KEYS}
    summary = summarize(frozen, dimensions, AS_OF)
    publication = {
        "assessed_at": AS_OF,
        "generated_at": AS_OF,
        "source_manifest": {
            "sources": [
                {"resume_id": 1, "revision": 2},
                {"resume_id": 2, "revision": 7},
            ]
        },
    }
    dto = _portrait_contents(publication, dimensions, summary)
    return (
        {g.key: g.items for g in dto["feature_groups"]},
        dto["featured_features"],
        summary,
    )


def row(number, **facts):
    return {"id": number, "resume_id": 1, **facts}


def term(ref, label, **values):
    return {"id": 1, "reference": ref, "label": label, **values}


def fields(feature):
    return {field.key: field.value for field in feature.fields}


class FeatureTests(unittest.TestCase):
    def test_education_modes_keep_each_records_disclosures_independent(self):
        facts = {
            "resume_education": [
                row(
                    1,
                    school_id=1,
                    school_name="甲校",
                    start_date="2020-09-01",
                    is_full_time=0,
                    is_unified_admission=0,
                ),
                row(2, school_name="乙校", is_full_time=1, is_unified_admission=2),
                row(3, school_name="丙校", is_full_time=2, is_unified_admission=1),
                row(4, school_id=1, school_name="甲校"),
            ]
        }
        knowledge = {"school": {"1": term("1", "甲校", is_double=1)}}
        groups, _, summary = portrait(facts, knowledge)
        records = {
            feature.evidence[0].record_id: feature
            for feature in groups["education"]
            if feature.basis == "education_record"
        }
        for record_id, study_mode, admission_mode in (
            ("1", "非全日制", "非统招"),
            ("2", "全日制", None),
            ("3", None, "统招"),
            ("4", None, None),
        ):
            with self.subTest(record_id=record_id):
                displayed = fields(records[record_id])
                self.assertEqual(displayed.get("studyMode"), study_mode)
                self.assertEqual(displayed.get("admissionMode"), admission_mode)
        self.assertEqual(records["1"].evidence[0].snippet, "甲校 · 非全日制 · 非统招")
        self.assertEqual(
            [attr["label"] for attr in summary["education_summary"]["attributes"]],
            ["双一流", "非全日制", "非统招"],
        )
        dimensions = generate_dimension(
            "education",
            {"primary_resume_id": 1, "facts": facts, "knowledge": knowledge},
            AS_OF,
        )
        education_fields = {
            field["key"]: field["value"] for field in item_fields(dimensions[0])
        }
        self.assertEqual(education_fields["is_full_time"], "非全日制")
        self.assertEqual(education_fields["is_unified_admission"], "非统招")

    def test_only_enabled_exact_school_id_confers_an_explicit_positive_flag(self):
        engine = create_engine("sqlite://")
        with engine.begin() as c:
            c.exec_driver_sql(
                "CREATE TABLE kb_school (id INT, school_name TEXT, school_level TEXT, is_985 INT, is_211 INT, is_double INT, state INT, is_deleted INT, qs_rank TEXT, qs_year INT)"
            )
            c.exec_driver_sql(
                "INSERT INTO kb_school (id,school_name,school_level,is_985,is_211,is_double,state,is_deleted) VALUES (1,'甲校',NULL,1,NULL,0,1,0),(2,'乙校',NULL,1,1,1,2,0),(3,'丙校',NULL,1,1,1,1,1)"
            )
            schools = _read_catalog(c, "school", {1, 2, 3})
            self.assertEqual(set(schools), {"1"})
            self.assertIsNone(schools["1"]["is_211"])
            c.exec_driver_sql("UPDATE kb_school SET is_985=0 WHERE id=1")
            self.assertNotEqual(
                input_digest(schools),
                input_digest(_read_catalog(c, "school", {1, 2, 3})),
            )
        groups, _, _ = portrait(
            {
                "resume_education": [
                    row(
                        1,
                        school_id=1,
                        school_name="甲校",
                        major_name="设计",
                        degree_name="本科",
                        start_date="2020-01-01",
                        start_precision=1,
                        is_ongoing=2,
                    ),
                    row(2, school_name="甲校学院"),
                    row(3, school_id=2, school_name="乙校"),
                ]
            },
            {"school": schools},
        )
        record, attrs, unlinked, disabled = groups["education"]
        self.assertEqual(fields(record)["degree"], "本科")
        self.assertNotIn("至今", fields(record)["period"])
        self.assertEqual((attrs.basis, attrs.value), ("school_directory", "985 工程"))
        self.assertEqual(
            (
                attrs.catalog_refs[0].reference,
                attrs.evidence[0].record_id,
                attrs.evidence[0].revision,
            ),
            ("1", "1", 2),
        )
        self.assertEqual(unlinked.catalog_refs, [])
        self.assertEqual(disabled.basis, "education_record")

    def test_context_badges_keep_selected_primary_records_and_resume_evidence(self):
        facts = {
            "resume_education": [
                row(
                    1,
                    school_id=1,
                    school_name="甲校",
                    education_level=4,
                    start_date="2018-09-01",
                ),
                row(
                    2,
                    school_id=2,
                    school_name="乙校",
                    major_name="专业",
                    start_date="2022-09-01",
                    is_ongoing=1,
                ),
            ],
            "resume_work_experience": [
                row(
                    3,
                    company_name="现任公司",
                    start_date="2021-01-01",
                    is_ongoing=1,
                    position_title="开发工程师",
                    employment_type=1,
                    team_size=6,
                    responsibilities="跨部门协作。计划提高产出20%。",
                    work_achievements="提升产出15%。",
                ),
                row(
                    4,
                    company_name="旧公司",
                    start_date="2022-03-01",
                    is_ongoing=0,
                    position_title="工程师",
                    employment_type=3,
                ),
            ],
        }
        knowledge = {"school": {"2": term("2", "乙校", school_level="本科", is_985=1)}}
        groups, _, result = portrait(facts, knowledge)
        school = result["education_summary"]
        self.assertEqual((school["school"], school["major"]), ("乙校", "专业"))
        self.assertEqual(
            [attr["label"] for attr in school["attributes"]], ["本科", "985"]
        )
        degrees = [
            fields(item).get("degree")
            for item in groups["education"]
            if item.basis == "education_record"
        ]
        self.assertEqual(degrees, ["硕士", None])
        work = result["latest_employment_attributes"]
        self.assertEqual(
            [attr["label"] for attr in work],
            ["全职", "所在团队 6 人", "跨团队协作", "有量化成果"],
        )
        self.assertEqual(work[-1]["detail"], "提升产出15%")
        derived = {tag["values"]["tag_type"]: tag for tag in result["derived_tags"]}
        self.assertEqual(derived[19]["evidence"][0]["source_record_id"], 3)
        self.assertEqual(derived[19]["values"]["attribute_json"][0], work[-1])

    def test_industry_origin_and_role_keep_actual_catalog_record(self):
        facts = {
            "resume_work_experience": [
                row(
                    1,
                    company_id=1,
                    company_name="原企业",
                    position_title="客户顾问",
                    industry_name="服务业",
                    industry_concept_code="A",
                    position_concept_code="P",
                )
            ]
        }
        catalog = {
            "industry": {"A": term("A", "商务服务"), "B": term("B", "软件开发")},
            "company": {"1": term("1", "标准企业", industry_json=["B"])},
            "position": {"P": term("P", "服务顾问")},
        }
        groups, _, _ = portrait(facts, catalog)
        raw, directory = groups["industry"]
        self.assertEqual(
            (raw.basis, fields(raw)["rawIndustry"]), ("resume_industry", "服务业")
        )
        self.assertEqual(
            (directory.basis, [r.catalog for r in directory.catalog_refs]),
            ("company_directory", ["company", "industry"]),
        )
        self.assertNotIn("rawIndustry", fields(directory))
        self.assertEqual(
            (groups["role"][0].label, fields(groups["role"][0])["rawRole"]),
            ("服务顾问", "客户顾问"),
        )

    def test_management_requires_an_actor_and_a_people_object_and_own_scope(self):
        responsibility = "直接下属0人。管理仓储工具。管理团队成员资料。管理团队的资料和档案。配合总监管理15人团队。岗位要求：带领20人团队。计划带领9人团队。"
        groups, _, _ = portrait(
            {
                "resume_work_experience": [
                    row(
                        1,
                        position_title="部门经理",
                        team_size=40,
                        responsibilities=responsibility,
                    )
                ]
            }
        )
        self.assertEqual([f.basis for f in groups["management"]], ["team_context"])
        self.assertEqual(fields(groups["management"][0])["teamSize"], "40")
        groups, featured, _ = portrait(
            {
                "resume_work_experience": [
                    row(
                        1,
                        position_title="主管",
                        team_size=40,
                        responsibilities="带领5名工程师联调上线。主导商城改造项目。与产品团队共同核对验收要求。直接下属：3人。负责6人团队日常管理。",
                    )
                ]
            }
        )
        self.assertEqual(
            [i.basis for i in groups["management"]],
            [
                "team_context",
                "people_management",
                "project_lead",
                "collaboration",
                "people_management",
                "people_management",
            ],
        )
        self.assertEqual(
            [fields(i).get("managedScope") for i in groups["management"]],
            [None, "5名", None, None, "3人", "6人"],
        )
        self.assertEqual(featured[0].basis, "people_management")
        self.assertIn("5名工程师", featured[0].evidence[0].snippet)

    def test_people_actions_recompute_from_the_stored_facts(self):
        action = "指导三名员工使用工单管理系统"
        groups, featured, summary = portrait(
            {
                "resume_work_experience": [
                    row(
                        1,
                        position_title="实施专员",
                        team_size=8,
                        responsibilities=action
                        + "。管理团队编制指导手册。与产品团队共同编制指南。",
                    )
                ]
            }
        )
        facts = groups["management"]
        self.assertEqual(
            [fields(item).get("peopleActions") for item in facts],
            [None, "人员带教", "团队管理", None],
        )
        self.assertEqual(fields(featured[0])["peopleActions"], "人员带教")
        self.assertEqual(featured[0].evidence[0].snippet, action)
        self.assertEqual(featured[0].evidence[0].revision, 2)
        # The stored facts carry no people actions; they are derived when reading.
        self.assertNotIn("peopleActions", str(summary))

    def test_exam_skill_language_and_historical_grades_are_distinct(self):
        groups, featured, _ = portrait(
            {
                "resume_skill": [
                    row(1, skill_name="Excel", skill_type=2, proficiency_code=3),
                    row(2, skill_name="SQL", skill_type=1, proficiency_code=0),
                    row(
                        3,
                        resume_id=2,
                        supplement_id=80,
                        skill_name="历史工具",
                        proficiency_code=5,
                    ),
                ],
                "resume_language": [
                    row(1, language_name="普通话", proficiency_text="二级甲等")
                ],
                "resume_certificate": [
                    row(1, certificate_name="大学英语四级"),
                    row(2, certificate_name="CET-4备考课程结业证书"),
                ],
                "resume_project_experience": [
                    row(
                        1,
                        project_name="表格核算",
                        project_content="使用Excel整理库存。",
                    )
                ],
            }
        )
        exam, course, spoken = groups["language"]
        self.assertEqual(
            (exam.basis, course.basis, spoken.basis, spoken.value),
            ("exam_certificate", "credential", "language_record", "二级甲等"),
        )
        self.assertNotIn("level", fields(exam))
        excel, sql, previous, practice = groups["skill"]
        self.assertEqual((excel.value, practice.basis), ("熟练", "skill_practice"))
        for i in (sql, previous, practice):
            self.assertNotIn("level", fields(i))
        self.assertTrue(previous.historical)
        self.assertEqual(previous.evidence[0].revision, 7)
        self.assertEqual(len(featured), len({f.group_key for f in featured}))

    def test_outcomes_preserve_scope_exclude_expectations_and_obsolete_examples(self):
        groups, featured, _ = portrait(
            {
                "resume_project_experience": [
                    row(
                        1,
                        project_name="排程升级",
                        responsibilities="目标是提升效率50%。调整批处理，节省10小时。",
                        project_achievements="完成华东试点交付。",
                    ),
                    row(
                        2,
                        resume_id=2,
                        supplement_id=8,
                        project_name="历史项目",
                        project_achievements="降低故障率20%",
                    ),
                    row(
                        3,
                        resume_id=2,
                        project_name="未采纳的记录",
                        project_achievements="完成错误项目",
                    ),
                ],
                "resume_language": [
                    row(
                        1,
                        language_name="法语",
                        proficiency_text="B2",
                        valid_until="2024-12-03",
                    )
                ],
            }
        )
        outcomes = [i for i in groups["experience"] if i.basis == "outcome"]
        self.assertEqual(
            [i.value for i in outcomes],
            ["调整批处理，节省10小时", "完成华东试点交付", "降低故障率20%"],
        )
        self.assertEqual(outcomes[2].historical, True)
        self.assertEqual([i.basis for i in featured], ["outcome"])
        self.assertNotIn("未采纳", str(groups))

    def test_empty_portrait_has_empty_groups(self):
        groups, featured, summary = portrait()
        self.assertEqual(len(groups), 7)
        self.assertFalse(any(groups.values()))
        self.assertFalse(featured)
        del (
            summary["feature_groups"],
            summary["featured_feature_refs"],
        )
        self.assertEqual(summary.get("feature_groups", []), [])
