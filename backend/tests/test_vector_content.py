"""Offline checks of the query and document model inputs."""

import json
import unittest
from hashlib import sha256

from sqlalchemy import create_engine

from app.core.config import Settings
from app.core.vector import VectorError, prepare_row
from app.core.vector.schema import MAX_SOURCE_BYTES, MAX_TEXT_BYTES
from app.services.job import search as jobs
from app.services.job.search.archive import _position_tasks
from app.services.job.search.content import REVIEWED_TASKS
from app.services.search.vector_inputs import vector_inputs
from app.services.talent import search as talents
from app.services.talent.search.content import passage


def rule(kind, label, **changes):
    return {
        "id": 1,
        "kind": kind,
        "tier": "tag",
        "label": label,
        "use_recall": True,
        "enabled": True,
        "basis": "explicit",
    } | changes


def quote(value):
    return [
        {
            "source_table": "job_qualification",
            "source_id": "12",
            "field": "qualification_text",
            "quote": value,
        }
    ]


def experience(*tasks, kind="work", **kwargs):
    return {"kind": kind, "activities": list(tasks), "outcomes": []} | kwargs


class JobTextTests(unittest.TestCase):
    def setUp(self):
        self.doc = {
            "job_id": 1,
            "ready": True,
            "title": "导购",
            "requirements": [rule("role", "导购", concept_code="A")],
        }
        self.archive = {
            "basic": {"title_concept_code": "A"},
            "position_task": {"concept_code": "A", "quote": REVIEWED_TASKS["导购"]},
        }

    def test_sparse_jd_keeps_literal_category_and_industry_separate_from_kb(self):
        industry = "消费品/批发/零售、进出口贸易"
        source = (
            f"所属行业\t{industry}\n职位名称\t导购\n职位类型\t销售-服务业销售-导购\n"
            "岗位职责\t-\n工作地点\t某商场\n年龄区间\t19—30 岁\n"
            "是否接受应届生\t是\n薪资区间\t4000—6000 元\n面试流程\t到店"
        )
        self.doc["requirements"].append(
            rule("industry", industry, basis="inferred", use="review", use_recall=False)
        )
        archive = self.archive | {
            "source_content": source,
            "basic": {"industry_name": industry},
        }
        doc = jobs.build(self.doc, archive)
        (row,) = vector_inputs("job", self.doc | json.loads(json.dumps(doc)))
        self.assertEqual(row["source_content"], source)
        self.assertEqual(
            row["content"].splitlines(), ["导购", "销售-服务业销售-导购", industry]
        )
        self.assertEqual(row["expanded_content"], REVIEWED_TASKS["导购"])
        self.assertEqual(doc["duties"], [])
        self.assertNotEqual(doc["semantic_sources"]["mode"], "title_only")
        self.assertEqual(doc["input_hash"], sha256(row["content"].encode()).hexdigest())
        for old, new, changes in (
            ("4000", "5000", False),
            ("服务业销售", "门店销售", True),
        ):
            other = jobs.build(
                self.doc, archive | {"source_content": source.replace(old, new)}
            )
            self.assertEqual(other["input_hash"] != doc["input_hash"], changes)

    def test_raw_jd_supplements_missing_fields_but_not_prohibitions_or_other_roles(
        self,
    ):
        source = (
            "职位名称：导购\n岗位职责：为顾客试穿搭配，维护陈列。\n"
            "技能要求：熟悉 POS 日结，能使用盘点终端\n"
            "相关岗位/行业经验：3年以上鞋服零售经验\n"
            "加分项：会商品摄影\n薪资：面议\n联系电话：13800001111\n"
            "所属行业：批发\n面试安排：制作宣传视频"
        )
        self.doc["requirements"].extend(
            [
                rule("industry", "批发", use_recall=False),
                rule("skill", "商品摄影", enabled=False),
            ]
        )
        doc = jobs.build(self.doc, self.archive | {"source_content": source})
        (row,) = vector_inputs("job", self.doc | doc)
        for phrase in (
            "为顾客试穿搭配，维护陈列",
            "熟悉 POS 日结",
            "能使用盘点终端",
            "鞋服零售经验",
        ):
            self.assertIn(phrase, row["content"])
        for word in ("批发", "商品摄影", "3年", "薪资", "宣传视频", "13800001111"):
            self.assertNotIn(word, row["content"])
        self.assertNotIn("position", doc.get("semantic_expansions", {}))
        stale = jobs.build(
            self.doc, self.archive | {"source_content": source.replace("导购", "前台")}
        )
        self.assertEqual(jobs.render(stale), "导购")

    def test_job_proficiency_does_not_erase_following_duties(self):
        work = (
            "熟悉烘焙产品制作工艺，能够独立熟练制作面包、西点，严格把控出品风味与品质"
        )
        self.doc["requirements"].append(
            rule("role", "不招学徒", evidence=quote("不招裱花师，不招学徒"))
        )
        doc = jobs.build(self.doc, {"duty": {"id": 4, "responsibilities": [work]}})
        self.assertEqual(jobs.render(doc).splitlines(), ["导购", work])

    def test_multiline_jd_keeps_tools_and_deduplicates_labeled_quotes(self):
        self.doc["requirements"].append(
            rule("experience", "商超经验", evidence=quote("相关经验：商超经验"))
        )
        source = (
            "相关岗位/行业经验\t商超经验\n任职要求：\n\n"
            "1.熟练操作库管系统、使用条码枪、沟通能力强、责任心强\n"
            "2.使用 Excel 核对进销存\n全部工作地址\n面试安排：到店"
        )
        doc = jobs.build(self.doc, self.archive | {"source_content": source})
        self.assertEqual(
            jobs.render(doc).splitlines(),
            [
                "导购",
                "商超经验",
                "1.熟练操作库管系统、使用条码枪",
                "2.使用 Excel 核对进销存",
            ],
        )
        self.assertIn("source_content[3]", doc["semantic_sources"]["paths"])
        with self.assertRaises(VectorError):
            list(
                vector_inputs(
                    "job",
                    self.doc
                    | doc
                    | {"source_content": source.replace("条码枪", "盘点机")},
                )
            )

    def test_duty_and_role_boundaries_apply_to_jd_fallback(self):
        for raw in (
            "岗位职责：不负责销售，陈列商品",
            "岗位职责：团队负责门店经营",
        ):
            doc = jobs.build(self.doc, self.archive | {"source_content": raw})
            self.assertEqual(doc["input_state"], "insufficient")
        archive = self.archive | {
            "duty": {"id": 1, "responsibilities": ["维护门店陈列"]},
            "source_content": "岗位职责：已撤销的旧职责\n任职要求：不需要理货经验",
        }
        self.assertEqual(
            jobs.render(jobs.build(self.doc, archive)), "导购\n维护门店陈列"
        )

    def test_approved_catalog_input_is_bound_once_and_not_a_duty(self):
        engine = create_engine("sqlite://")
        self.addCleanup(engine.dispose)
        with engine.begin() as conn:
            run = conn.exec_driver_sql
            run(
                "CREATE TABLE kb_position (concept_name, concept_code, description, level_no, state, is_deleted)"
            )
            run(
                "INSERT INTO kb_position VALUES ('导购','A',?,2,1,0)",
                ("在零售场景中" + REVIEWED_TASKS["导购"] + "，协助完成销售。",),
            )

            def lookup():
                return _position_tasks(conn, {1: self.doc})

            hint = lookup()["导购"]
            self.assertEqual(hint, self.archive["position_task"])
            doc = jobs.build(self.doc, self.archive | {"position_task": hint})
            self.assertEqual(doc["duties"], [])
            self.assertEqual(len(doc["requirements"]), 1)
            self.assertEqual(doc["semantic_sources"]["paths"], ["title"])
            for column, value in (
                ("state", 2),
                ("level_no", 1),
                ("is_deleted", 1),
                ("description", "不足以确认具体职责"),
                ("description", "不负责" + hint["quote"]),
            ):
                run("SAVEPOINT single_change")
                run(f"UPDATE kb_position SET {column} = ?", (value,))
                self.assertFalse(lookup())
                run("ROLLBACK TO single_change")
            run("INSERT INTO kb_position SELECT * FROM kb_position")
            self.assertFalse(lookup())
        # There is no SQL/KB dependency when reconciling the ES snapshot.
        (row,) = vector_inputs("job", self.doc | json.loads(json.dumps(doc)))
        self.assertEqual(row["content"], "导购")
        self.assertEqual(row["expanded_content"], hint["quote"])
        self.assertEqual(doc["semantic_expansions"]["position"], hint)
        self.assertEqual(doc["semantic_sources"]["mode"], "title_only")
        self.assertEqual(row["source_content"], "")
        self.assertNotIn("content_truncated", row)
        self.assertNotIn("零售", row["expanded_content"])
        self.assertEqual(doc["input_hash"], sha256("导购".encode()).hexdigest())

    def test_title_does_not_depend_on_catalog_availability_or_expansion(self):
        cfg = Settings(_env_file=None)
        expanded = jobs.build(self.doc, self.archive)
        (base,) = vector_inputs("job", self.doc | expanded)
        expected_id = prepare_row(cfg, "job", base)["id"]
        role = self.doc["requirements"][0]
        for conditions, archive in (
            ([role], {}),
            ([role | {"concept_code": "B"}], self.archive),
            ([role | {"concept_code": None}], self.archive),
            ([role, rule("skill", "介绍商品", use_recall=False)], self.archive),
            ([role], {"position_task": {"concept_code": "A", "quote": "擅自新增职责"}}),
        ):
            doc = jobs.build(self.doc | {"requirements": conditions}, archive)
            self.assertEqual(doc["input_hash"], expanded["input_hash"])
            self.assertNotIn("semantic_expansions", doc)
            (row,) = vector_inputs("job", self.doc | doc)
            self.assertEqual(row["expanded_content"], "")
            self.assertEqual(prepare_row(cfg, "job", row)["id"], expected_id)

    def test_source_has_its_own_byte_budget_and_replay_check(self):
        raw = "中" * (MAX_SOURCE_BYTES // 3)
        expected = jobs.build(self.doc, self.archive)
        for text, stored in ((raw, raw), (raw + "a", "")):
            doc = jobs.build(self.doc, self.archive | {"source_content": text})
            self.assertEqual(doc["source_content"], text)
            self.assertEqual(
                doc["semantic_sources"]["source_bytes"], len(text.encode())
            )
            self.assertEqual(doc["input_hash"], expected["input_hash"])
            (row,) = vector_inputs("job", self.doc | doc)
            self.assertEqual(row["source_content"], stored)
            self.assertEqual(row["content"], "导购")
            self.assertEqual(row["expanded_content"], REVIEWED_TASKS["导购"])
            for invalid in (None, "", "另一岗位的原文"):
                with self.assertRaises(VectorError):
                    list(
                        vector_inputs(
                            "job", self.doc | doc | {"source_content": invalid}
                        )
                    )

    def test_unpublished_source_never_enters_es(self):
        doc = jobs.build(
            self.doc | {"ready": False},
            self.archive | {"source_content": "原始岗位信息"},
        )
        self.assertNotIn("source_content", doc)
        self.assertNotIn("semantic_sources", doc)

    def test_missing_muted_or_conflicting_title_and_negative_duty(self):
        roles = self.doc["requirements"]
        for conditions in (
            [],
            [roles[0] | {"enabled": False}],
            [roles[0] | {"use_recall": False}],
            [roles[0] | {"basis": "inferred"}],
            [*roles, rule("role", "营业员", concept_code="B")],
        ):
            doc = jobs.build(self.doc | {"requirements": conditions}, self.archive)
            self.assertEqual(doc["input_state"], "insufficient", conditions)
            self.assertNotIn("semantic_sources", doc)
            self.assertNotIn("semantic_expansions", doc)
        doc = jobs.build(
            self.doc,
            self.archive | {"duty": {"id": 11, "responsibilities": ["不负责介绍商品"]}},
        )
        self.assertEqual(doc["input_state"], "insufficient")

    def test_real_duties_replace_catalog_and_hard_fields_do_not_change_the_input(self):
        self.doc["requirements"].extend(
            [
                rule("industry", "批发", use_recall=False),
                rule("method", "库存盘点", enabled=False),
                rule("tool", "ERP", use="review"),
                rule("skill", "演示样品", basis="inferred"),
                rule("education", "本科"),
                rule("work_years", "工作经验", min_value=3, unit="year"),
                rule(
                    "experience",
                    "3年以上门店销售经验",
                    evidence=quote("3年以上运动鞋服门店销售经验"),
                ),
                rule(
                    "business_domain",
                    "运动用品",
                    evidence=quote("在运动用品专柜接待顾客"),
                ),
                rule("responsibility_scope", "门店服务"),
                rule(
                    "tool",
                    "备选工具",
                    evidence=quote("能够操作 POS 或商场收银系统"),
                    rule={
                        "operator": "any",
                        "terms": [
                            {"kind": "tool", "label": "POS"},
                            {"kind": "tool", "label": "收银系统"},
                        ],
                    },
                ),
            ]
        )
        archive = self.archive | {
            "basic": {"industry_name": "批发"},
            "duty": {
                "id": 7,
                "responsibilities": [
                    "接待顾客，解答商品问题",
                    "接待顾客，解答商品问题",
                    "领导交办的其他工作",
                    "五险一金",
                ],
            },
        }
        doc = jobs.build(self.doc, archive)
        self.assertNotIn("position", doc.get("semantic_expansions", {}))
        text = jobs.render(doc)
        self.assertEqual(
            text.splitlines(),
            [
                "导购",
                "接待顾客，解答商品问题",
                "运动鞋服门店销售经验",
                "在运动用品专柜接待顾客",
                "能够操作 POS 或商场收银系统",
            ],
        )
        self.assertNotIn("门店服务", text)
        self.assertEqual(text.count("接待顾客，解答商品问题"), 1)
        for word in (
            "典型任务",
            "批发",
            "库存盘点",
            "演示样品",
            "ERP",
            "本科",
            "3年",
            "五险",
            "交办",
        ):
            self.assertNotIn(word, text)
        self.doc["requirements"][-5]["min_value"] = 5
        self.assertEqual(doc["input_hash"], jobs.build(self.doc, archive)["input_hash"])

    def test_mixed_recruitment_conditions_and_tools_are_not_duties(self):
        doc = jobs.build(
            self.doc,
            {
                "duty": {
                    "id": 2,
                    "responsibilities": [
                        "接待到店顾客，年龄25岁以上，周末双休",
                        "SQL、Redis、Java",
                        "维护商品陈列，工作地点成都",
                    ],
                }
            },
        )
        text = jobs.render(doc)
        self.assertIn("接待到店顾客", text)
        self.assertIn("维护商品陈列", text)
        for word in ("25", "双休", "SQL", "成都"):
            self.assertNotIn(word, text)
        self.assertNotIn("典型任务", text)

    def test_company_aliases_and_private_data_stay_out_of_all_inputs(self):
        self.doc["company"] = "测试机构"
        self.doc["requirements"].append(
            rule("tool", "报表", evidence=quote("使用样例品牌的报表系统"))
        )
        archive = self.archive | {
            "employer": {"aliases": ["样例品牌"]},
            "duty": {
                "id": 5,
                "responsibilities": [
                    "为测试机构受理客诉。电话：13800001111。维护销售台账。"
                ],
                "work_context": ["样例品牌旗舰店"],
            },
        }
        doc = jobs.build(self.doc, archive)
        (row,) = vector_inputs("job", self.doc | json.loads(json.dumps(doc)))
        self.assertIn("维护销售台账", row["content"])
        self.assertIn("报表系统", row["content"])
        for value in ("样例品牌", "测试机构", "13800001111"):
            self.assertNotIn(value, row["content"] + row["expanded_content"])

    def test_mixed_requirements_keep_verbatim_spans_and_never_invert_negation(self):
        self.doc["requirements"].extend(
            [
                rule(
                    "experience",
                    "零售",
                    evidence=quote(
                        "本科以上，3年以上零售经验,熟悉 POS 的日结操作，年龄30岁以下。"
                    ),
                ),
                rule("skill", "分拣", evidence=quote("不要求打包，分拣经验")),
            ]
        )
        archive = {
            "duty": {
                "id": 2,
                "responsibilities": ["核实货单,每月处理2,500笔，年龄25岁以上"],
            }
        }
        doc = jobs.build(self.doc, archive)
        (row,) = vector_inputs("job", self.doc | doc)
        self.assertEqual(
            row["content"],
            "导购\n核实货单,每月处理2,500笔\n零售经验,熟悉 POS 的日结操作",
        )

    def test_whole_sentences_survive_an_unusable_long_duty(self):
        doc = jobs.build(
            self.doc,
            {
                "duty": {
                    "id": 2,
                    "responsibilities": [
                        "审核业务单据" * 3000 + "。受理客诉。跟进工单"
                    ],
                }
            },
        )
        self.assertEqual(doc["input_state"], "eligible")
        self.assertEqual(jobs.render(doc), "导购\n受理客诉。\n跟进工单")
        (row,) = vector_inputs("job", self.doc | doc)
        self.assertNotIn("content_truncated", row)
        self.assertEqual(doc["semantic_sources"]["omitted_count"], 1)
        self.assertIn("客户投诉处理", row["expanded_content"])
        self.assertNotIn("客户投诉处理", row["content"])
        self.assertIn("审核业务单据" * 3000, doc["duties"][0]["text"])

    def test_long_source_and_unfamiliar_work_survive_without_verb_or_sentence_cap(self):
        duties = [f"第{i}道工序精磨透镜，面形误差小于0.05μm。" for i in range(24)]
        doc = jobs.build(self.doc, {"duty": {"id": 4, "responsibilities": duties}})
        (row,) = vector_inputs("job", self.doc | doc)
        self.assertEqual(row["content"].splitlines(), ["导购", *duties])
        self.assertEqual(doc["semantic_sources"]["omitted_count"], 0)
        self.assertFalse(row["expanded_content"])

    def test_untrusted_expansion_cannot_change_primary_or_be_replayed(self):
        doc = jobs.build(self.doc, self.archive)
        doc["semantic_expansions"]["position"]["quote"] = "捏造业务"
        self.assertEqual(jobs.render(doc), "导购")
        with self.assertRaises(VectorError):
            list(vector_inputs("job", self.doc | doc))

    def test_stale_selection_metadata_and_wrong_source_types_are_refused(self):
        self.doc["requirements"].extend(
            [
                rule(
                    "skill",
                    "标准标签",
                    evidence=[quote("知识库语句")[0] | {"source_table": "kb_skill"}],
                ),
                rule("skill", "禁用词", enabled=False, evidence=quote("禁用词")),
                rule("skill", "推断词", basis="inferred", evidence=quote("推断词")),
            ]
        )
        doc = jobs.build(self.doc, self.archive)
        self.assertEqual(jobs.render(doc), "导购")
        doc["semantic_sources"]["version"] = "whole_v3"
        with self.assertRaises(VectorError):
            list(vector_inputs("job", self.doc | doc))


class ExperienceTextTests(unittest.TestCase):
    def test_skills_and_negated_duties_keep_distinct_scope(self):
        self.assertEqual(talents.render(experience("熟悉 Java，Redis，SQL")), "")
        for kind in ("work", "project"):
            doc = experience("熟悉库存系统，负责仓库补货，核对入库记录。", kind=kind)
            self.assertIn("负责仓库补货，核对入库记录。", talents.render(doc))
            self.assertEqual(
                talents.render(experience("团队负责盘库，负责仓库补货", kind=kind)), ""
            )

    def test_assistance_inside_a_list_preserves_responsibility_and_following_results(
        self,
    ):
        raw = "讲解产品，引导用户停留、互动、点赞关注等、配合团队完成短视频拍摄，账号直播、短视频策划。"
        unit = experience(raw, position="主播", outcomes=["将转化率从2%提升至4%"])
        self.assertEqual(
            talents.render(unit).splitlines(), ["主播", raw, "将转化率从2%提升至4%"]
        )
        self.assertFalse(passage(unit).expanded_text())
        for unsafe in (
            "未配合团队完成投放",
            "团队负责策划、配合运营，发布视频",
            "由同事配合团队完成拍摄",
        ):
            self.assertEqual(talents.render(experience(unsafe)), "")

    def test_no_invented_activities(self):
        for line in (
            "",
            "系统用于处理客户投诉",
            "客户投诉处理系统",
            "客服系统用于处理客户投诉",
            "平台提供客户回访服务",
            "团队负责处理客户投诉，派发工单",
            "学习投诉处理流程",
            "仅查看投诉处理数据",
            "未负责处理客户投诉",
            "希望从事客户开发",
            "参与培训课程",
            "销售额100万",
            "管理能力强",
            "技术栈：Java、SQL",
        ):
            for kind in ("work", "project"):
                doc = experience(
                    line,
                    kind=kind,
                    position="客服",
                    role="工程师",
                    environment=["SQL", "Java"],
                )
                self.assertEqual(talents.render(doc), "", line)

    def test_role_project_and_business_are_independent(self):
        unit = experience(
            "使用 Java 开发客户投诉处理系统，编写工单派发接口",
            kind="project",
            role="后端开发工程师",
            position="运营主管",
            environment=["Java", "Redis"],
            employer_industries=["金融"],
            business=["客服系统"],
            outcomes=["交付分派接口及测试用例"],
            practiced_skills=[
                {"name": "客户开发", "evidence_refs": [{"path": "activities[0]"}]}
            ],
        )
        text = talents.render(unit)
        self.assertEqual(
            text.splitlines(),
            [
                "后端开发工程师",
                "使用 Java 开发客户投诉处理系统，编写工单派发接口",
                "交付分派接口及测试用例",
            ],
        )
        self.assertFalse(passage(unit).expanded_text())
        self.assertIn("使用 Java 开发客户投诉处理系统", text)
        for word in ("客户开发", "相关实践", "Redis", "运营主管", "金融"):
            self.assertNotIn(word, text)

    def test_only_selected_personal_tasks_support_skills_and_activity_aliases(self):
        unit = experience(
            "走访终端，维系老客户，受理客诉并跟进工单",
            "协助受理客诉",
            "未负责开拓新客户，只登记来电",
            "团队使用ERP处理订单",
            position="渠道业务员",
            practiced_skills=[
                {"name": "渠道拜访", "evidence_refs": [{"path": "activities[0]"}]},
                {"name": "ERP", "evidence_refs": [{"path": "activities[3]"}]},
                {"name": "拓客", "evidence_refs": [{"path": "activities[2]"}]},
            ],
        )
        text = talents.render(unit)
        terms = passage(unit).expanded_text().splitlines()
        self.assertIn("客户拜访", terms)
        self.assertIn("客户关系维护", terms)
        self.assertIn("客户投诉处理", terms)
        for phrase in ("渠道拜访", "客户拜访", "客户关系维护"):
            self.assertNotIn(phrase, text)
        self.assertIn("协助受理客诉", text)
        self.assertIn("只登记来电", text)
        for word in ("ERP", "拓客", "开拓新客户", "客户投诉处理"):
            self.assertNotIn(word, text)
        self.assertFalse(passage(experience("协助受理客诉")).expanded_text())

    def test_long_document_keeps_whole_sentences_and_sources(self):
        unit = experience(
            "维护报表" * 3000,
            "整理业务数据。编制月报。编制月报",
            "跟进工单",
            position="业务专员",
        )
        passage(unit).publish(unit, True)
        self.assertEqual(unit["input_state"], "eligible")
        text = talents.render(unit)
        self.assertEqual(text.count("编制月报"), 1)
        self.assertNotIn("维护报表", text)
        self.assertEqual(
            unit["semantic_sources"]["paths"],
            ["position", "activities[1]", "activities[2]"],
        )
        self.assertLessEqual(len(text.encode()), MAX_TEXT_BYTES)
        self.assertEqual(unit["semantic_sources"]["omitted_count"], 1)
        single = experience("维护报表" * 150)
        passage(single).publish(single, True)
        self.assertEqual(single["input_state"], "eligible")
        self.assertIn("维护报表" * 150, talents.render(single))

    def test_only_attributable_outcomes_can_stand_alone(self):
        self.assertEqual(
            talents.render(experience(outcomes=["团队完成新品上市", "业绩100万"])), ""
        )
        self.assertIn(
            "编写客服处理手册",
            talents.render(experience(outcomes=["编写客服处理手册"])),
        )

    def test_original_punctuation_figures_and_qualifiers_survive(self):
        raw = "完成初三体育课程教学任务,帮助学生进行体育中考训练"
        unit = experience(raw, position="实习体育教师")
        self.assertEqual(talents.render(unit), "实习体育教师\n" + raw)
        lines = [
            "独立校准光谱仪,每月覆盖2,500台，返修率由3.7%降至0.4%。",
            "Shipped a distributed ingestion pipeline.",
            "协助同事对账，核对金额和回款日期。",
            "课程设计与体能训练计划编制。",
            "排除设备故障，复核校准结果。",
        ]
        self.assertEqual(talents.render(experience(*lines)).splitlines(), lines)

    def test_preserve_late_responsibilities_and_outcomes_before_byte_limit(self):
        duties = [f"处理第{i}批订单并与仓库核对发货数量。" for i in range(40)]
        results = [f"将第{i}条产线良品率提升至99.2%。" for i in range(5)]
        unit = experience(*duties, outcomes=results, position="仓储专员")
        self.assertEqual(
            talents.render(unit).splitlines(), ["仓储专员", *duties, *results]
        )
        self.assertEqual(passage(unit).omitted, 0)
        unit["activities"] = duties + [f"完成批次{i}的发料登记" for i in range(500)]
        chosen = passage(unit)
        self.assertGreater(chosen.omitted, 0)
        self.assertIn(results[0], chosen.text())
        self.assertLessEqual(len(chosen.text().encode()), MAX_TEXT_BYTES)
        self.assertTrue(
            set(chosen.text().splitlines())
            <= {"仓储专员", *unit["activities"], *results}
        )

    def test_exact_utf8_boundary_and_oversize_scope(self):
        raw = "校验" + "a" * (MAX_TEXT_BYTES - 6)
        for text, expected in [(raw, "eligible"), (raw + "中", "too_long")]:
            unit = experience(text)
            passage(unit).publish(unit, True)
            self.assertEqual(unit["input_state"], expected)
            self.assertEqual(talents.render(unit), text)
        unit = experience(raw, position="测量员")
        self.assertEqual(talents.render(unit), raw)
        self.assertEqual(passage(unit).omitted, 1)
