import json
import os
import unittest
from datetime import timedelta
from decimal import Decimal
from hashlib import sha256
from time import monotonic
from unittest.mock import patch
from uuid import uuid4

from sqlalchemy import delete, select, update

from app.common.enums.job_enums import JobQualityStatus, JobStatus
from app.common.facets import facet_for_job_kind
from app.common.util.database_util import database_now
from app.common.util.work_pattern_util import work_acceptance_options
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.dao.job.archive import JobDAO
from app.dao.job.portrait import JobPortraitDAO, _recruiting_job
from app.dao.job.requirements import requirement_uses
from app.dao.system.operations import write_operation_log
from app.exception.errors import BusinessError
from app.models.job import (
    JOB_ARCHIVE_FIELD_TABLES,
    job,
    job_duty,
    job_parse_snapshot,
    job_parse_task,
    job_portrait,
    job_portrait_requirement,
    job_portrait_requirement_evidence,
    job_portrait_requirement_term,
    job_qualification,
)
from app.models.knowledge import audit_kb_mapping_occurrence
from app.models.system import sys_operation_log
from app.schemas.job.portrait import (
    PORTRAIT_DIMENSIONS,
    PORTRAIT_KIND_DIMENSIONS,
    JobPortraitState,
    JobPortraitView,
    UpdateJobPortrait,
)
from app.services.job.archive_write import materialize_current, save_current
from app.services.job.portrait.facts import (
    InvalidPortraitOutput,
    PortraitOriginal,
    prepare_portrait_inputs,
    revalidate_publication,
    validated_conditions,
)
from app.services.job.portrait.rules import (
    condition_metadata,
    project_conditions,
    published_hard_requirement,
)
from app.services.job.portrait.service import JobPortraitWorker

_FIELD_SOURCE_IDS = {"job_duty": 19, "job_qualification": 21}


def _response(payload, *, phrase="SQL", tier="required", group="facts", kind="tool"):
    segment = next(row for row in json.loads(payload)[group] if phrase in row["text"])
    return json.dumps(
        {
            "conditions": [
                {
                    "tier": tier,
                    "kind": kind,
                    "label": phrase,
                    "evidence": [{"ref": segment["ref"], "quote": segment["text"]}],
                }
            ]
        },
        ensure_ascii=False,
    )


class JobPortraitEvidenceTests(unittest.TestCase):
    def test_prerequisite_experience_keeps_its_scope_and_work_history_evidence(self):
        source = prepare_portrait_inputs(
            {
                "title": "销售岗",
                "industry_name": "饮料",
                "qualification_text": "相关岗位/行业经验：有\n硬性要求：必须负责过客户拜访\n"
                "加分项：有终端路线拜访经验，熟悉 Excel\n任职要求：曾担任销售经理\n"
                "快消品、饮料行业门店拜访/终端销售经验优先\n"
                "1年以上快消品、饮料门店拜访经验优先\n需具备3年客户拜访经验",
            },
            {},
            field_source_ids={"job_basic": 5, **_FIELD_SOURCE_IDS},
        )
        rows = project_conditions(validated_conditions(source, '{"conditions":[]}'))
        by_label = {r["label"]: r for r in rows}
        self.assertEqual(by_label["必须负责过客户拜访"]["tier"], "hard")
        self.assertEqual(by_label["有终端路线拜访经验"]["tier"], "preferred")
        self.assertEqual(by_label["销售经理"]["tier"], "preferred")
        self.assertEqual(by_label["Excel"]["tier"], "tag")
        months = by_label["客户拜访"]
        self.assertEqual(
            (months["tier"], months["kind"], months["min_value"], months["unit"]),
            ("hard", "experience", 3, "year"),
        )
        related = by_label["销售岗任职 或 饮料行业经历"]
        self.assertEqual(
            (related["tier"], related["rule"]["operator"]), ("preferred", "any")
        )
        self.assertEqual(
            {t["kind"] for t in related["rule"]["terms"]}, {"role", "industry"}
        )
        self.assertEqual(
            {p["field"] for p in related["evidence"]},
            {"qualification_text", "title", "industry_name"},
        )
        scoped = by_label["快消品、饮料行业门店拜访/终端销售经验优先"]
        self.assertEqual(
            {t["label"] for t in scoped["rule"]["terms"]},
            {
                "快消品行业门店拜访",
                "快消品行业终端销售",
                "饮料行业门店拜访",
                "饮料行业终端销售",
            },
        )
        timed = by_label["1年以上快消品、饮料门店拜访经验优先"]
        self.assertEqual(
            [(t["label"], t["min_value"], t["unit"]) for t in timed["rule"]["terms"]],
            [("快消品行业门店拜访", 1, "year"), ("饮料行业门店拜访", 1, "year")],
        )
        self.assertEqual(
            (scoped["tier"], scoped["rule"]["operator"], timed["tier"]),
            ("preferred", "any", "preferred"),
        )

    def test_candidate_work_acceptance_retains_whole_predicate_and_source_strength(
        self,
    ):
        inputs = prepare_portrait_inputs(
            {
                "qualification_text": (
                    "须接受夜班或轮班；必须接受在西安长期驻场；必须接受每月出差至少10天。\n"
                    "必须接受出差，每月不少于10天。\n可以接受三班倒者优先。\n"
                    "无需接受出差。\n须配合夜班人员提交记录。\n加分项：能接受夜班"
                ),
            },
            {"job_work_time": [{"id": 7, "schedule_text": "夜班"}]},
            field_source_ids=_FIELD_SOURCE_IDS,
        )
        proposal = _response(inputs.model_text(), phrase="轮班", kind="work_schedule")
        rows = {
            row["label"]: row
            for row in project_conditions(validated_conditions(inputs, proposal))
        }
        hard = {label for label, row in rows.items() if published_hard_requirement(row)}
        self.assertFalse(hard)
        self.assertEqual(
            {label for label in rows if label.startswith(("须接受", "必须接受"))},
            {
                "须接受夜班或轮班",
                "必须接受在西安长期驻场",
                "必须接受每月出差至少10天",
                "必须接受出差，每月不少于10天",
            },
        )
        for label in (text for text in rows if text.startswith(("须接受", "必须接受"))):
            self.assertEqual(requirement_uses(rows[label]), (False, True, False))
            self.assertEqual(rows[label]["evidence"][0]["quote"], label)
        for label, tier in [
            ("可以接受三班倒者优先", "preferred"),
            ("能接受夜班", "tag"),
        ]:
            self.assertEqual(rows[label]["tier"], tier)
            self.assertEqual(requirement_uses(rows[label]), (False, True, False))
        self.assertEqual(requirement_uses(rows["夜班"]), (False, False, False))
        self.assertEqual(condition_metadata(rows["夜班"])["use"], "opportunity")
        self.assertEqual(
            facet_for_job_kind("work_schedule", "必须接受在西安长期驻场"),
            "INTENT.TRAVEL",
        )

    def test_work_acceptance_compares_only_the_bounds_stated_in_each_branch(self):
        cases = [
            (
                "必须接受夜班和轮班",
                ("all", [{"night_shift": True}, {"rotating_shift": True}]),
            ),
            (
                "须夜班、轮班任选其一",
                ("any", [{"night_shift": True}, {"rotating_shift": True}]),
            ),
            (
                "必须接受每月出差至少10天",
                ("all", [{"travel": True, "travel_days": 10}]),
            ),
            ("须驻场西安", ("all", [{"assignment": True, "unresolved": True}])),
            (
                "必须接受长期出差或轮班",
                (
                    "any",
                    [{"travel": True, "unresolved": True}, {"rotating_shift": True}],
                ),
            ),
            ("必须接受夜班或轮班和出差", ("all", [None])),
            ("不要求接受夜班", None),
            ("工作时间：夜班", None),
            ("须配合出差人员", None),
        ]
        for label, expected in cases:
            with self.subTest(label=label):
                self.assertEqual(work_acceptance_options(label), expected)

    def test_v23_work_pattern_upgrade_preserves_edited_and_disabled_evidence(self):
        phrase = "必须接受夜班或轮班"
        inputs = prepare_portrait_inputs(
            {"qualification_text": phrase}, {}, field_source_ids=_FIELD_SOURCE_IDS
        )
        (anchor,) = validated_conditions(inputs, '{"conditions":[]}')
        shortened = anchor | {"tier": "tag", "label": "夜班", "enabled": True}
        (restored,) = revalidate_publication(inputs, [shortened])
        self.assertEqual((restored["tier"], restored["label"]), ("hard", phrase))
        for edit in [
            shortened | {"enabled": False},
            shortened
            | {
                "label": "轮班",
                "tier": "preferred",
                "adjustment": {
                    "operation": "calibrated",
                    "baseline": {"kind": "work_schedule", "label": "夜班"},
                },
            },
        ]:
            self.assertEqual(revalidate_publication(inputs, [edit]), [edit])

        current = prepare_portrait_inputs(
            {"qualification_text": "不要求夜班"},
            {},
            original=PortraitOriginal(9, "raw_text", "任职资格：" + phrase),
            qualification_edited=True,
            field_source_ids=_FIELD_SOURCE_IDS,
        )
        self.assertFalse(
            any(
                published_hard_requirement(r)
                for r in revalidate_publication(current, [shortened])
            )
        )

    def test_recruiter_wording_decides_eligibility_and_examples_remain_optional(self):
        inputs = prepare_portrait_inputs(
            {
                "qualification_text": (
                    "硬性要求：快消品经验\n其他要求：熟练使用办公软件及营销系统\n"
                    "一定要有销售经验（例如地产销售经验），希望熟悉 Excel\n"
                    "有一定的零售行业经验\n不一定要掌握 Python，但要求熟悉 SQL\n"
                    "经验不限，有保险客诉经验优先。叉车证并非必需。最好有电工证。\n"
                    "岗位职责：必须按时完成回访。\n"
                    "优先条件：持有驾驶证\n加分项：掌握 Tableau"
                ),
            },
            {},
            field_source_ids=_FIELD_SOURCE_IDS,
        )
        proposal = _response(
            inputs.model_text(), phrase="地产销售经验", kind="experience"
        )
        rows = validated_conditions(inputs, proposal)
        by_tier = {
            tier: {r["label"] for r in rows if r["tier"] == tier}
            for tier in ("hard", "preferred", "tag")
        }
        self.assertEqual(by_tier["hard"], {"快消品经验", "销售", "SQL"})
        self.assertTrue(
            {"办公软件", "营销系统", "Excel", "零售", "持有驾驶证"}
            <= by_tier["preferred"]
        )
        self.assertTrue({"Python", "叉车证"}.isdisjoint(r["label"] for r in rows))
        self.assertIn("Tableau", by_tier["tag"])
        self.assertTrue(
            all(not requirement_uses(r)[0] for r in rows if r["tier"] != "hard")
        )

    def test_fixed_thresholds_require_positive_evidence_and_respect_a_preference(self):
        def rows(text):
            inputs = prepare_portrait_inputs(
                {"qualification_text": text}, {}, field_source_ids=_FIELD_SOURCE_IDS
            )
            return validated_conditions(inputs, '{"conditions":[]}')

        self.assertEqual(rows("学历不限，工龄无硬性要求"), [])
        self.assertEqual(rows(""), [])
        actual = rows("要求本科及以上，一定要有3年工作经验。工作年限5年以上优先。")
        self.assertCountEqual(
            [(r["kind"], r["tier"], r["min_value"]) for r in actual],
            [
                ("education", "hard", 3),
                ("work_years", "hard", 3),
                ("work_years", "preferred", 5),
            ],
        )

    def test_version_upgrade_reevaluates_strength_preserving_edits_and_disables(self):
        inputs = prepare_portrait_inputs(
            {"qualification_text": "熟悉 Excel。熟练使用 SQL。希望掌握 Python。"},
            {},
            field_source_ids=_FIELD_SOURCE_IDS,
        )
        old = [
            row | {"tier": "hard", "enabled": True}
            for row in validated_conditions(inputs, '{"conditions":[]}')
        ]
        for row in old:
            if row["label"] == "SQL":
                row["adjustment"] = {"operation": "calibrated"}
            elif row["label"] == "Python":
                row["enabled"] = False
        new = {r["label"]: r for r in revalidate_publication(inputs, old)}
        self.assertEqual(new["Excel"]["tier"], "preferred")
        self.assertEqual(requirement_uses(new["Excel"])[:2], (False, True))
        self.assertEqual(new["SQL"]["tier"], "hard")
        self.assertEqual(new["SQL"]["adjustment"], {"operation": "calibrated"})
        self.assertEqual(requirement_uses(new["Python"]), (False, False, False))

    def test_job_title_is_a_recall_signal_and_only_independent_evidence_can_add_a_bonus(
        self,
    ):
        title = {"source_table": "job_basic", "field": "title", "quote": "销售专员"}
        tag = {
            "kind": "function",
            "tier": "tag",
            "label": "销售专员",
            "basis": "inferred",
            "use_rank": True,
            "evidence": [title],
        }
        self.assertFalse(condition_metadata(tag)["use_rank"])
        self.assertEqual(requirement_uses(tag), (False, False, True))
        experience = {
            "source_table": "job_qualification",
            "field": "qualification_text",
            "quote": "有销售专员经验者加分",
        }
        self.assertTrue(requirement_uses(tag | {"evidence": [title, experience]})[1])
        self.assertEqual(requirement_uses(tag | {"label": "有"}), (False, False, False))

    def test_condition_catalog_uses_the_same_names_as_the_talent_portrait(self):
        self.assertEqual(
            [(item.key, item.label) for item in PORTRAIT_DIMENSIONS],
            [
                ("education", "教育经历"),
                ("intent", "求职意向"),
                ("industry_company", "行业与企业"),
                ("position_function", "岗位与职能"),
                ("experience", "经历与项目"),
                ("credential_language", "证书与语言"),
                ("skill_method", "技能与方法"),
                ("risk", "风险提示"),
            ],
        )
        kinds = {
            item.kind: group.key
            for group in PORTRAIT_DIMENSIONS
            for item in group.types
        }
        self.assertEqual(set(kinds), set(PORTRAIT_KIND_DIMENSIONS))
        self.assertEqual(kinds["work_years"], "experience")
        self.assertEqual(kinds["certificate"], kinds["language"])
        self.assertEqual(PORTRAIT_KIND_DIMENSIONS["work_years"], "basic")

    def test_migrated_qualification_preserves_its_admission_and_preference_scope(self):
        qualification = (
            "最低学历：大专\n工作年限至少 1.0 年\n自考学历不限\n"
            "不接受实习生\n不接受应届生\n新能源业务、光伏、储能，综合能源管理\n"
            "有新能源相关业务经验（如光伏储能、综合能源管理等）可适当放宽面试要求\n"
            "优先：电工\n优先：电气自动化\n优先：新能源相关专业优先"
        )
        source = prepare_portrait_inputs(
            {"qualification_text": qualification},
            {},
            field_source_ids=_FIELD_SOURCE_IDS,
            original=PortraitOriginal(
                9,
                "raw_text",
                "最低学历\t大专\n工作年限要求\t1年以上\n接受自考学历\t不限\n"
                "是否接受实习生\t否\n是否接受应届生\t否\n"
                "相关岗位/行业经验\t新能源业务、光伏、储能，综合能源管理\n"
                "有新能源相关业务经验（如光伏储能、综合能源管理等）可适当放宽面试要求\n"
                "专业要求\t电工、电气自动化、新能源相关专业优先\n"
                "硬性要求\t必须有国家应急处办理的高压低压登高证件"
                "（如果高压把低压囊括，就只要高压和登高），最好也有安全员的证"
                "（如果是备考状态，3个月内必须能拿到证件）",
            ),
            qualification_edited=False,
        )
        payload = source.model_text()
        proposals = [
            json.loads(_response(payload, phrase=label, tier=tier, kind=kind))[
                "conditions"
            ][0]
            for label, tier, kind in (
                ("电工", "hard", "certificate"),
                ("电气自动化", "requirement", "major"),
                ("新能源相关专业优先", "required", "major"),
                ("新能源相关业务经验", "required", "experience"),
                ("应届生", "requirement", "candidate_stage"),
                ("工作年限至少 1.0 年", "requirement", "work_years"),
                ("自考学历", "hard", "education_mode"),
            )
        ]
        major_source = next(
            row for row in json.loads(payload)["original"] if "专业要求" in row["text"]
        )
        proposals.append(
            {
                "tier": "requirement",
                "kind": "major",
                "label": "电气自动化专业",
                "evidence": [
                    {"ref": major_source["ref"], "quote": major_source["text"]}
                ],
            }
        )
        rows = validated_conditions(source, json.dumps({"conditions": proposals}))
        self.assertEqual(
            {(row["kind"], row["label"]) for row in rows if row["tier"] == "hard"},
            {
                ("education", "大专及以上"),
                ("work_years", "至少 1 年工作经验"),
                ("candidate_stage", "不接受实习生"),
                ("candidate_stage", "不接受应届生"),
            },
        )
        self.assertCountEqual(
            [
                row["label"]
                for row in rows
                if row["tier"] == "preferred" and row["kind"] == "major"
            ],
            ["电工", "电气自动化", "新能源相关专业"],
        )
        [relaxed] = [
            row
            for row in rows
            if row["tier"] == "preferred" and row["kind"] == "experience"
        ]
        self.assertEqual(relaxed["label"], "新能源相关业务经验（可放宽面试要求）")
        self.assertIn("如光伏储能、综合能源管理等", relaxed["evidence"][0]["quote"])
        self.assertCountEqual(
            [
                row["label"]
                for row in rows
                if row["tier"] == "preferred" and row["kind"] == "business_domain"
            ],
            ["新能源业务", "光伏", "储能", "综合能源管理"],
        )
        self.assertFalse(
            any(
                row["kind"] in {"work_years", "major"} and row["tier"] == "tag"
                for row in rows
            )
        )

    def test_unedited_archive_and_whole_jd_cover_all_condition_strengths(self):
        source = prepare_portrait_inputs(
            {"qualification_text": "学历要求：大专及以上"},
            {},
            field_source_ids=_FIELD_SOURCE_IDS,
            original=PortraitOriginal(
                9,
                "raw_text",
                "任职资格：大专及以上，电工证或焊工证，必须有设备维护经验。\n"
                "硬性规则：必须持有叉车证。\n"
                "优先条件：协作沟通能力\n"
                "加分：持有特种作业证。\n"
                "工作职责：使用 PLC 调试设备。\n"
                "招聘备注：应聘者必须具备夜间设备检修经验。",
            ),
            qualification_edited=False,
        )
        payload = source.model_text()
        rows = json.loads(
            _response(payload, phrase="PLC", kind="tool", group="original")
        )["conditions"]
        rows = validated_conditions(source, json.dumps({"conditions": rows}))
        grouped = {
            tier: {row["label"] for row in rows if row["tier"] == tier}
            for tier in ("hard", "preferred", "tag")
        }
        self.assertEqual(
            grouped["hard"],
            {
                "大专及以上",
                "必须持有叉车证",
                "必须有设备维护经验",
                "应聘者必须具备夜间设备检修经验",
            },
        )
        self.assertEqual(grouped["preferred"], {"协作沟通能力", "电工证或焊工证"})
        self.assertIn("持有特种作业证", grouped["tag"])
        self.assertIn("PLC", grouped["tag"])

    def test_edited_qualification_keeps_raw_context_without_restoring_old_gates(self):
        source = prepare_portrait_inputs(
            {"qualification_text": "大专及以上。无需 PMP 证书。"},
            {},
            field_source_ids=_FIELD_SOURCE_IDS,
            original=PortraitOriginal(
                10,
                "raw_text",
                "任职资格：本科及以上，必须持有电工证。\n"
                "优先条件：设备改造经验优先，PMP 证书优先。\n"
                "工作职责：使用 Excel 核对设备台账。",
            ),
            qualification_edited=True,
        )
        payload = source.model_text()
        self.assertTrue(
            all(row["supplemental"] for row in json.loads(payload)["original"])
        )
        proposals = []
        for phrase, tier, kind in (
            ("电工证", "hard", "certificate"),
            ("PMP 证书", "preferred", "certificate"),
            ("Excel", "requirement", "tool"),
        ):
            proposals.extend(
                json.loads(
                    _response(
                        payload, phrase=phrase, tier=tier, kind=kind, group="original"
                    )
                )["conditions"]
            )
        rows = validated_conditions(source, json.dumps({"conditions": proposals}))
        self.assertEqual(
            [row["label"] for row in rows if row["tier"] == "hard"], ["大专及以上"]
        )
        self.assertIn("设备改造经验优先", {row["label"] for row in rows})
        self.assertIn("Excel", {row["label"] for row in rows})
        self.assertFalse(
            any(
                any(stale in row["label"] for stale in ("本科", "电工证", "PMP"))
                for row in rows
            )
        )

    def test_inferred_education_echo_is_merged_without_losing_explicit_preference(self):
        source = prepare_portrait_inputs(
            {"qualification_text": "大专及以上学历\n本科优先"},
            {},
            field_source_ids=_FIELD_SOURCE_IDS,
        )
        payload = source.model_text()
        proposals = json.loads(
            _response(payload, phrase="大专及以上学历", kind="education")
        )["conditions"]
        rows = validated_conditions(source, json.dumps({"conditions": proposals}))
        self.assertEqual(
            [(row["tier"], row["label"]) for row in rows],
            [("hard", "大专及以上"), ("preferred", "本科优先")],
        )

    def test_explicit_experience_requirement_is_a_gate_but_preference_is_soft(self):
        prepared = prepare_portrait_inputs(
            {
                "qualification_text": "任职要求：要求有生产设备维护经验，有自动化改造经验优先。"
            },
            {},
            field_source_ids=_FIELD_SOURCE_IDS,
        )
        conditions = validated_conditions(prepared, '{"conditions":[]}')
        self.assertEqual(
            [(item["tier"], item["label"]) for item in conditions],
            [
                ("hard", "生产设备维护经验"),
                ("preferred", "有自动化改造经验优先"),
            ],
        )

    def test_only_a_stated_candidate_qualification_creates_a_project_gate(self):
        source = prepare_portrait_inputs(
            {
                "responsibilities": ["必须完成设备故障巡检项目。"],
                "qualification_text": "必须具备车间改造项目经验。对仓储自动化项目经历加分。",
            },
            {},
            field_source_ids=_FIELD_SOURCE_IDS,
        )
        conditions = [
            *json.loads(
                _response(
                    source.model_text(),
                    phrase="车间改造项目经验",
                    tier="tag",
                    kind="project",
                )
            )["conditions"],
            *json.loads(
                _response(
                    source.model_text(),
                    phrase="设备故障巡检项目",
                    tier="hard",
                    kind="project",
                )
            )["conditions"],
            *json.loads(
                _response(
                    source.model_text(),
                    phrase="仓储自动化项目经历",
                    tier="bonus",
                    kind="project",
                )
            )["conditions"],
        ]
        rows = validated_conditions(source, json.dumps({"conditions": conditions}))
        projects = {
            row["label"]: row["tier"] for row in rows if row["kind"] == "project"
        }
        self.assertEqual(
            projects,
            {
                "车间改造项目经验": "hard",
                "仓储自动化项目经历": "preferred",
                "设备故障巡检项目": "tag",
            },
        )
        self.assertTrue(all(row["dimension"] == "industry_role" for row in rows))

    def test_risk_tags_require_an_explicit_candidate_review_with_source(self):
        source = prepare_portrait_inputs(
            {"responsibilities": ["负责核验项目时间冲突。"]},
            {},
            field_source_ids=_FIELD_SOURCE_IDS,
            original=PortraitOriginal(
                9,
                "raw_text",
                "招聘备注：录用前核验任职经历的时间冲突。\n"
                "工作职责：负责核验项目时间冲突。",
            ),
        )
        conditions = [
            *json.loads(
                _response(
                    source.model_text(),
                    phrase="核验任职经历的时间冲突",
                    tier="hard",
                    group="original",
                    kind="risk",
                )
            )["conditions"],
            *json.loads(
                _response(
                    source.model_text(),
                    phrase="负责核验项目时间冲突",
                    tier="hard",
                    kind="risk",
                )
            )["conditions"],
        ]
        rows = validated_conditions(source, json.dumps({"conditions": conditions}))
        risk = [row for row in rows if row["kind"] == "risk"]
        self.assertEqual(len(risk), 1)
        self.assertEqual((risk[0]["dimension"], risk[0]["tier"]), ("risk", "tag"))
        self.assertIn("录用前核验任职经历的时间冲突", risk[0]["evidence"][0]["quote"])

    def test_compensation_components_and_onboarding_are_archive_only(self):
        prepared = prepare_portrait_inputs(
            {"salary_notes": "底薪5000元、社保/全额"},
            {},
            field_source_ids={"job_compensation": 11},
            original=PortraitOriginal(
                9,
                "input_text",
                "薪资构成：底薪5000元、社保/全额\n入职材料：毕业证原件\n"
                "岗位职责：负责设备巡检\n薪资：到手8000元/月",
            ),
        )
        source = prepared.model_text()
        self.assertNotIn("底薪5000元", source)
        self.assertNotIn("毕业证原件", source)
        self.assertIn("到手8000元/月", source)

    def test_grounded_alternative_replaces_the_quoted_sentence_with_one_rule(self):
        original = PortraitOriginal(
            9, "input_text", "任职要求\n必须持有叉车证或焊工证\n"
        )
        prepared = prepare_portrait_inputs(
            {}, {}, field_source_ids={}, original=original
        )
        segment = json.loads(prepared.model_text())["original"][0]
        candidate = {
            "kind": "certificate",
            "tier": "required",
            "label": "持有叉车证或焊工证",
            "evidence": [{"ref": segment["ref"], "quote": segment["text"]}],
            "rule": {
                "operator": "any",
                "terms": [
                    {"kind": "certificate", "label": "叉车证"},
                    {"kind": "certificate", "label": "焊工证"},
                ],
            },
        }
        conditions = validated_conditions(
            prepared, json.dumps({"conditions": [candidate]})
        )
        self.assertEqual(len(conditions), 1)
        self.assertEqual(conditions[0]["tier"], "hard")
        self.assertEqual(conditions[0]["rule"]["operator"], "any")
        self.assertEqual(conditions[0]["evidence"][0]["line_no"], 2)
        candidate["rule"]["operator"] = "all"
        with self.assertRaises(InvalidPortraitOutput):
            validated_conditions(prepared, json.dumps({"conditions": [candidate]}))

    def test_high_school_bucket_generates_a_high_school_minimum(self):
        source = prepare_portrait_inputs(
            {"qualification_text": "高中及以上"}, {}, field_source_ids=_FIELD_SOURCE_IDS
        )
        conditions = validated_conditions(source, '{"conditions": []}')
        self.assertEqual(
            [(row["tier"], row["label"], row["min_value"]) for row in conditions],
            [("hard", "高中及以上", 1)],
        )

    def test_roles_have_typed_anchors_and_grounded_priority(self):
        source = prepare_portrait_inputs(
            {
                "id": 12,
                "title": "仓储专员",
                "qualification_text": "本科及以上\n2 年以上工作经验\n必须熟练使用 Excel。",
                "responsibilities": ["日常独立编写 SQL 查询。", "能独立完成仓储调度。"],
            },
            {},
            field_source_ids=_FIELD_SOURCE_IDS,
        )
        sql = json.loads(_response(source.model_text(), tier="hard"))["conditions"][0]
        excel = json.loads(_response(source.model_text(), phrase="Excel"))[
            "conditions"
        ][0]
        result = [
            row
            for row in validated_conditions(
                source, json.dumps({"conditions": [sql, excel]})
            )
            if row["kind"] != "function"
        ]
        self.assertEqual(
            [(row["tier"], row["kind"], row["basis"]) for row in result],
            [
                ("hard", "education", "explicit"),
                ("hard", "work_years", "explicit"),
                ("hard", "tool", "explicit"),
                ("tag", "tool", "inferred"),
            ],
        )
        self.assertEqual(result[0]["min_value"], 3)
        self.assertEqual(result[0]["evidence"][0]["source_table"], "job_qualification")
        self.assertEqual(result[0]["evidence"][0]["source_id"], "21")
        self.assertEqual(result[1]["unit"], "year")
        self.assertEqual(result[2]["evidence"][0]["source_id"], "21")
        self.assertEqual(result[3]["evidence"][0]["quote"], "日常独立编写 SQL 查询")
        self.assertEqual(result[3]["evidence"][0]["source_table"], "job_duty")
        self.assertEqual(result[3]["evidence"][0]["source_id"], "19")

    def test_protected_material_is_shielded_and_an_or_clause_never_becomes_mandatory(
        self,
    ):
        source = prepare_portrait_inputs(
            {
                "id": 12,
                "responsibilities": "必须掌握 SQL，或者拥有 Excel 证书。"
                "联系微信号 hr2026。年龄不超过35岁。编号 110101199001011234。",
            },
            {},
            field_source_ids=_FIELD_SOURCE_IDS,
        )
        payload = source.model_text()
        self.assertNotIn("hr2026", payload)
        self.assertNotIn("35岁", payload)
        self.assertNotIn("110101199001011234", payload)
        narrow = _response(payload).replace("，或者拥有 Excel 证书", "")
        self.assertEqual(validated_conditions(source, narrow)[0]["tier"], "tag")
        invented = narrow.replace("掌握 SQL", "掌握 XYZ")
        with self.assertRaises(InvalidPortraitOutput):
            validated_conditions(source, invented)

    def test_preference_requires_a_qualified_source_and_explicit_bonus_is_preserved(
        self,
    ):
        source = prepare_portrait_inputs(
            {
                "id": 12,
                "responsibilities": "熟悉 SQL 的分析任务。Excel 认证是加分项。",
            },
            {},
            field_source_ids=_FIELD_SOURCE_IDS,
        )
        payload = source.model_text()
        rows = [
            *json.loads(_response(payload, tier="preferred"))["conditions"],
            *json.loads(_response(payload, phrase="Excel", tier="bonus"))["conditions"],
        ]
        result = validated_conditions(source, json.dumps({"conditions": rows}))
        self.assertEqual(
            [(row["tier"], row["basis"]) for row in result],
            [("tag", "inferred"), ("tag", "explicit")],
        )

    def test_preferences_and_sensitive_qualifiers_keep_distinct_tiers(self):
        source = prepare_portrait_inputs(
            {
                "qualification_text": (
                    "985/211优先\n必须全日制本科\n必须是党员\n仅限女性，年龄不超过35岁"
                ),
            },
            {},
            field_source_ids=_FIELD_SOURCE_IDS,
        )
        payload = source.model_text()
        self.assertNotIn("党员", payload)
        self.assertNotIn("女性", payload)
        self.assertNotIn("35岁", payload)
        self.assertEqual(
            [
                (row["tier"], row["kind"])
                for row in validated_conditions(source, '{"conditions":[]}')
            ],
            [
                ("hard", "education_mode"),
                ("hard", "gender_declaration"),
                ("hard", "age_declaration"),
                ("preferred", "school_tier"),
            ],
        )

    def test_candidate_terms_keep_scope_strength_alternatives_and_local_demographics(
        self,
    ):
        from app.dao.job.requirements import requirement_uses
        from app.services.recommendation.job_fit import portrait_criteria

        source = prepare_portrait_inputs(
            {
                "qualification_text": (
                    "现居城市：上海市\n行业要求：汽车行业\n岗位经验要求：3年以上销售经理经验\n"
                    "必备技能：Python、SQL\n优先条件：熟悉 Excel\n加分项：熟练使用 Tableau\n"
                    "任职要求：必须使用 Polars，或熟悉 Pandas\n"
                    "硬性要求：仅限女性，需持有电工证\n年龄区间：20—35 岁"
                )
            },
            {
                "job_work_address": [
                    {"id": 99, "work_city": "北京市", "city_code": "110100"}
                ]
            },
            field_source_ids=_FIELD_SOURCE_IDS,
        )
        rows = validated_conditions(source, '{"conditions":[]}')
        conditions = {(row["kind"], row["label"]): row for row in rows}
        for key in (
            ("industry", "汽车"),
            ("current_location", "上海市"),
            ("skill", "Python"),
            ("skill", "SQL"),
        ):
            self.assertEqual(conditions[key]["tier"], "hard")
        self.assertEqual(conditions[("role", "销售经理")]["min_value"], 3)
        self.assertEqual(conditions[("work_city", "北京市")]["tier"], "tag")
        self.assertEqual(conditions[("tool", "Excel")]["tier"], "preferred")
        self.assertEqual(conditions[("tool", "Tableau")]["tier"], "tag")
        alternatives = next(row["rule"] for row in rows if row.get("rule"))
        self.assertEqual(alternatives["operator"], "any")
        self.assertEqual(
            {term["label"] for term in alternatives["terms"]}, {"Polars", "Pandas"}
        )
        self.assertNotIn("女性", source.model_text())
        self.assertNotIn("35 岁", source.model_text())
        self.assertTrue(
            any(row["kind"] == "certificate" and row["tier"] == "hard" for row in rows)
        )
        declarations = [
            row
            for row in rows
            if row["kind"] in {"age_declaration", "gender_declaration"}
        ]
        from app.services.job.portrait.declarations import local_declarations

        self.assertEqual(
            next(local_declarations("性别要求\t优先女"))[:3],
            ("gender_declaration", "性别要求 女", "hard"),
        )
        self.assertEqual(len(declarations), 2)
        self.assertTrue(
            all(requirement_uses(row) == (True, False, False) for row in declarations)
        )
        self.assertEqual(
            {
                rule.facet_code
                for rule in portrait_criteria(declarations, enforce_published_hard=True)
            },
            {"BASIC.AGE", "BASIC.GENDER"},
        )

    def test_examples_are_open_choices_and_context_is_not_a_gate(self):
        lines = [
            "熟练掌握至少一种主流前端框架，例如 React、VueJS 或其他 MVVM 框架",
            "熟练使用 Webpack、Fis 等构建、工程化工具",
            "具有一定的后端能力，熟悉 nodejs 等",
            "熟练掌握React及其核心生态",
            "熟悉至少一种主流状态管理库（如Redux）及UI组件库（如Ant Design, Material-UI）",
            "掌握前端性能优化常用方法（如减少HTTP请求、代码压缩、资源优化）",
            "热爱客服行业",
            "需同时具备本地客情资源与行业经验",
            "能在一周内熟悉公司框架进入实际项目开发",
            "四川省以外的人不要",
            "3年以上风控测试经验",
        ]
        inputs = prepare_portrait_inputs(
            {"qualification_text": "\n".join(lines)},
            {},
            field_source_ids=_FIELD_SOURCE_IDS,
        )
        rows = validated_conditions(inputs, '{"conditions":[]}')
        single = {
            (r["kind"], r["label"])
            for r in rows
            if r["tier"] == "hard" and not r.get("rule")
        }
        self.assertTrue(
            {
                ("region_declaration", "四川省以外的人不要"),
                ("experience", "风控测试"),
            }
            <= single
        )
        self.assertIn(("React", "preferred"), [(r["label"], r["tier"]) for r in rows])
        self.assertFalse(
            any(
                label
                in {
                    "Webpack",
                    "nodejs",
                    "Redux",
                    "资源优化",
                    "热爱客服",
                    "同时具备本地客情资源与",
                    "公司框架进入实际项目开发",
                }
                for _, label in single
            )
        )
        self.assertEqual(
            next(r["min_value"] for r in rows if r["label"] == "风控测试"), 3
        )
        groups = {
            r["label"]: {t["label"] for t in r["rule"]["terms"]}
            for r in rows
            if r.get("rule")
        }
        self.assertEqual(groups["后端能力"], {"后端能力", "nodejs"})
        self.assertEqual(groups["构建、工程化工具"], {"工程化工具", "Webpack", "Fis"})
        self.assertEqual(groups["状态管理库"], {"状态管理库", "Redux"})
        self.assertEqual(groups["UI组件库"], {"UI组件库", "Ant Design", "Material-UI"})
        self.assertIn("React", groups["前端框架"])
        self.assertIn("前端性能优化常用方法", groups["前端性能优化常用方法"])

    def test_named_skills_keep_proficiency_without_inventing_mandatory_wording(self):
        lines = [
            "1.前端开发经验丰富，前端基础扎实，熟练掌握 HTML、CSS、JavaScript等",
            "熟悉语义化标签、响应式设计、动画等特性",
            "精通Python、Go及Java等",
            "熟练掌握至少一种主流前端框架，例如 React、VueJS 或其他 MVVM 框架",
            "熟悉Webpack、Vite等前端构建工具",
        ]
        inputs = prepare_portrait_inputs(
            {"qualification_text": "\n".join(lines)},
            {},
            field_source_ids=_FIELD_SOURCE_IDS,
        )
        rows = validated_conditions(inputs, '{"conditions":[]}')
        single = {
            r["label"]: r
            for r in rows
            if r["tier"] == "preferred" and not r.get("rule")
        }
        self.assertTrue(
            {
                "HTML",
                "CSS",
                "JavaScript",
                "语义化标签",
                "响应式设计",
                "动画",
                "Python",
                "Go",
                "Java",
            }
            <= single.keys()
        )
        self.assertTrue(
            all(
                single[n]["min_proficiency_code"] == 3
                for n in ("HTML", "CSS", "JavaScript")
            )
        )
        choices = {
            r["label"]: {t["label"] for t in r["rule"]["terms"]}
            for r in rows
            if r.get("rule")
        }
        self.assertEqual(
            choices["前端框架"], {"前端框架", "React", "VueJS", "MVVM 框架"}
        )
        self.assertEqual(choices["前端构建工具"], {"前端构建工具", "Webpack", "Vite"})
        self.assertNotIn("前端基础", choices)
        self.assertTrue(all("熟悉" not in label for label in choices))

    def test_industry_and_role_bounds_follow_each_actual_alternative(self):
        source = prepare_portrait_inputs(
            {
                "qualification_text": "必备汽车行业背景经验\n半年以上汽车行业经验\n零售或连锁行业5年以上经验\n"
                "一年及以上销售经验\n1年及以上汽车行业或零部件检验检测行业销售经验"
            },
            {},
            field_source_ids=_FIELD_SOURCE_IDS,
        )
        rows = validated_conditions(source, '{"conditions":[]}')
        subjects = {(row["kind"], row["label"]): row for row in rows}
        self.assertEqual(subjects[("industry", "汽车")]["min_value"], Decimal("0.5"))
        self.assertEqual(subjects[("role", "销售")]["min_value"], 1)
        self.assertNotIn(("industry", "半年以上汽车"), subjects)
        choices = [r for r in rows if r.get("rule")]
        self.assertEqual([r["rule"]["operator"] for r in choices], ["any", "any"])
        self.assertEqual(
            [
                [(term["label"], term["min_value"]) for term in r["rule"]["terms"]]
                for r in choices
            ],
            [
                [("零售", 5), ("连锁", 5)],
                [("汽车行业销售", 1), ("零部件检验检测行业销售", 1)],
            ],
        )

    def test_education_allowance_preserves_source_wording_beside_degree(self):
        source = prepare_portrait_inputs(
            {"qualification_text": "最低学历：大专\n接受自考学历"},
            {},
            field_source_ids=_FIELD_SOURCE_IDS,
        )
        rows = validated_conditions(source, '{"conditions":[]}')
        self.assertIn(
            ("education", "hard", "大专及以上"),
            [(row["kind"], row["tier"], row["label"]) for row in rows],
        )
        self.assertEqual(
            [
                (row["tier"], row["label"])
                for row in rows
                if row["kind"] == "education_mode"
            ],
            [("tag", "接受自考学历")],
        )

    def test_original_is_scoped_and_cannot_promote_a_standalone_gate(self):
        raw = (
            "岗位职责\r\n负责维护 DuckDB 数据查询流程。\r\n熟悉 Grafana 优先。\r\n"
            "联系邮箱 hr@example.test\r\n公开招聘联系方式\r\n张三，渠道 131 2345 6789\r\n"
            "任职要求：必须使用 Polars，或熟悉 Pandas。\r\n年龄 35 岁，硕士及以上。\r\n"
            "Requirements: male candidates only.\r\n学历要求：博士及以上优先。"
        )
        raw += "\n学历要求：本科及以上。"
        original = PortraitOriginal(35, "input_text", raw)
        fact = {"id": 12, "title": "仓储专员"}
        source = prepare_portrait_inputs(
            fact, {}, field_source_ids=_FIELD_SOURCE_IDS, original=original
        )
        payload = source.model_text()
        lines = json.loads(payload)["original"]
        self.assertEqual([item["line"] for item in lines], [2, 3, 7, 8, 10, 11])
        self.assertEqual(lines[3]["text"], "硕士及以上")
        self.assertNotIn("hr@example.test", payload)
        self.assertNotIn("131 2345 6789", payload)
        self.assertNotIn("张三", payload)
        self.assertNotIn("35 岁", payload)
        self.assertNotIn("male candidates", payload)

        proposals = []
        for phrase, tier, kind in (
            ("DuckDB", "hard", "tool"),
            ("Grafana", "preferred", "tool"),
            ("Polars", "required", "tool"),
            ("博士", "hard", "education"),
        ):
            proposals += json.loads(
                _response(
                    payload, phrase=phrase, tier=tier, group="original", kind=kind
                )
            )["conditions"]
        result = [
            row
            for row in validated_conditions(
                source, json.dumps({"conditions": proposals})
            )
            if row["kind"] != "function"
        ]
        self.assertEqual(
            [(row["label"], row["tier"], row["basis"]) for row in result],
            [
                ("必须使用 Polars，或熟悉 Pandas", "hard", "explicit"),
                ("本科及以上", "hard", "explicit"),
                ("博士及以上优先", "preferred", "explicit"),
                ("Grafana", "preferred", "explicit"),
                ("DuckDB", "tag", "inferred"),
            ],
        )
        choice = next(row["rule"] for row in result if row.get("rule"))
        self.assertEqual(choice["operator"], "any")
        self.assertEqual(
            {term["label"] for term in choice["terms"]}, {"Polars", "Pandas"}
        )
        self.assertFalse(
            any(row["label"] == "Polars" and not row.get("rule") for row in result)
        )
        self.assertEqual(
            next(row["evidence"][0] for row in result if row["label"] == "DuckDB"),
            {
                "source_table": "job_parse_snapshot",
                "source_id": "35",
                "field": "input_text",
                "line_no": 2,
                "quote": "负责维护 DuckDB 数据查询流程。",
            },
        )
        updated = prepare_portrait_inputs(
            fact,
            {},
            field_source_ids=_FIELD_SOURCE_IDS,
            original=PortraitOriginal(35, "input_text", raw.replace("张三", "李四")),
        )
        self.assertEqual(payload, updated.model_text())
        self.assertNotEqual(source.digest("test"), updated.digest("test"))

    def test_confirmed_facts_use_dimensions_relevant_to_the_source(self):
        source = prepare_portrait_inputs(
            {
                "title": "仓储主管",
                "company_name": "远岭物流",
                "industry_concept_code": "HY123456",
                "qualification_text": (
                    "本科及以上\n工作年限：2–4年\n有仓储项目实施经验\n"
                    "必须持有电工证\n熟练使用 WMS"
                ),
                "work_mode": 1,
                "employment_type": 1,
                "salary_min": Decimal("7000.00"),
                "salary_max": Decimal("9000.00"),
                "salary_currency": "CNY",
                "salary_period": 1,
                "responsibilities": "1、带领 8 人仓储团队，优化日清流程。\n2、梳理退货问题，反馈仓库管理。",
            },
            {
                "job_work_address": [
                    {"id": 23, "work_city": "江苏/苏州市", "city_code": "320500"}
                ],
                "job_work_schedule": [
                    {"id": 22, "schedule_text": "早晚轮班（07:00–15:00，15:00–23:00）"}
                ],
            },
            field_source_ids=_FIELD_SOURCE_IDS
            | {"job_basic": 20, "job_work_address": 23, "job_compensation": 24},
            industry_name="物流与仓储",
        )
        rows = validated_conditions(
            source, _response(source.model_text(), phrase="WMS", kind="tool")
        )
        self.assertEqual(
            {row["dimension"] for row in rows},
            {"basic", "intent", "industry_role", "skill_method", "certificate"},
        )
        self.assertNotIn("education_mode", {row["kind"] for row in rows})
        self.assertNotIn("candidate_stage", {row["kind"] for row in rows})
        by_kind = {row["kind"]: row for row in rows}
        self.assertEqual(by_kind["salary"]["unit"], "CNY/month")
        self.assertEqual(by_kind["salary"]["label"], "7000–9000元/月")
        self.assertEqual(by_kind["work_years"]["max_value"], Decimal("4.0"))
        self.assertEqual(by_kind["certificate"]["tier"], "hard")
        self.assertEqual(by_kind["tool"]["tier"], "preferred")
        self.assertEqual(by_kind["tool"]["min_proficiency_code"], 3)
        self.assertEqual(
            by_kind["responsibility_scope"]["label"], "带领 8 人仓储团队，优化日清流程"
        )
        self.assertEqual(by_kind["function"]["label"], "梳理退货问题，反馈仓库管理")
        self.assertEqual(
            by_kind["work_schedule"]["label"], "早晚轮班（07:00–15:00，15:00–23:00）"
        )

    def test_late_qualification_kept_and_only_complete_alternative_is_necessary(self):
        duties = "\n".join(f"{i + 1}、维护工单流程第 {i + 1} 项" for i in range(165))
        raw = (
            f"岗位职责\n{duties}\n"
            "任职要求\n学历不限，若持外籍身份，联系微信 123abc\n"
            "必须持有焊工证或电工证\n普通话二级甲等优先"
        )
        source = prepare_portrait_inputs(
            {},
            {},
            field_source_ids={},
            original=PortraitOriginal(33, "raw_text", raw),
        )
        payload = source.model_text()
        self.assertNotIn("123abc", payload)
        split = json.loads(
            _response(payload, phrase="焊工证", kind="certificate", group="original")
        )["conditions"]
        rows = validated_conditions(source, json.dumps({"conditions": split}))
        necessary = [row["label"] for row in rows if row["tier"] == "hard"]
        self.assertEqual(necessary, ["必须持有焊工证或电工证"])
        self.assertIn("普通话二级甲等优先", {row["label"] for row in rows})
        self.assertNotIn("education", {row["kind"] for row in rows})

    def test_scope_cannot_steal_a_preference_and_schedule_subsets_are_merged(self):
        schedule = "早晚轮班（07:00–15:00，15:00–23:00，含休息一小时"
        source = prepare_portrait_inputs(
            {"qualification_text": "客服经验，有保险客诉经验优先"},
            {"job_work_schedule": [{"id": 31, "schedule_text": schedule}]},
            field_source_ids=_FIELD_SOURCE_IDS,
        )
        facts = json.loads(source.model_text())["facts"]
        proposals = [
            {
                "tier": "requirement",
                "kind": "work_schedule",
                "label": "早晚轮班（07:00–15:00，15:00–23:00）",
                "evidence": [{"ref": facts[1]["ref"], "quote": schedule}],
            },
            {
                "tier": "preferred",
                "kind": "experience",
                "label": "客服经验优先",
                "evidence": [{"ref": facts[0]["ref"], "quote": facts[0]["text"]}],
            },
        ]
        rows = validated_conditions(source, json.dumps({"conditions": proposals}))
        schedules = [row for row in rows if row["kind"] == "work_schedule"]
        self.assertEqual([row["label"] for row in schedules], [schedule + "）"])
        self.assertEqual(schedules[0]["evidence"][0]["quote"], schedule)
        self.assertEqual(
            [row["label"] for row in rows if row["tier"] == "preferred"],
            ["客服", "有保险客诉经验优先"],
        )


@unittest.skipUnless(
    os.getenv("RESUME_WORKFLOW_TEST_URL"), "Needs an isolated MySQL database"
)
class JobPortraitMySQLTests(unittest.TestCase):
    actor = "job-portrait-test"

    def setUp(self):
        self.key = uuid4().hex
        self.settings = Settings(
            database_url=os.environ["RESUME_WORKFLOW_TEST_URL"],
            job_portrait_model_enabled=True,
            job_portrait_model=f"test-{self.key}",
            dashscope_api_key=None,
        )
        url = self.settings.require_database_url()
        self.assertIn(url.host, {"127.0.0.1", "localhost", "::1"})
        self.assertNotEqual(url.database, Settings().require_database_url().database)
        self.engine = database_engine(self.settings)
        self.addCleanup(self.engine.dispose)
        self.addCleanup(self.delete_test_rows)
        self.job_id = None
        self.enterContext(
            patch(
                "app.dao.job.portrait._recruiting_job",
                side_effect=lambda: _recruiting_job() & (job.c.id == self.job_id),
            )
        )

    def delete_test_rows(self):
        if self.job_id is None:
            return
        with self.engine.begin() as connection:
            owned_profiles = select(job_portrait.c.id).where(
                job_portrait.c.job_id == self.job_id
            )
            condition_ids = select(job_portrait_requirement.c.id).where(
                job_portrait_requirement.c.job_profile_id.in_(owned_profiles)
            )
            for table in (
                job_portrait_requirement_term,
                job_portrait_requirement_evidence,
            ):
                connection.execute(
                    delete(table).where(table.c.requirement_id.in_(condition_ids))
                )
            connection.execute(
                delete(job_portrait_requirement).where(
                    job_portrait_requirement.c.job_profile_id.in_(owned_profiles)
                )
            )
            connection.execute(
                delete(audit_kb_mapping_occurrence).where(
                    audit_kb_mapping_occurrence.c.subject_type == "job",
                    audit_kb_mapping_occurrence.c.subject_id == self.job_id,
                )
            )
            connection.execute(
                delete(job_portrait).where(job_portrait.c.job_id == self.job_id)
            )
            for table in dict.fromkeys(JOB_ARCHIVE_FIELD_TABLES.values()):
                connection.execute(delete(table).where(table.c.job_id == self.job_id))
            batches = connection.scalars(
                select(job_parse_snapshot.c.parse_task_id).where(
                    job_parse_snapshot.c.job_id == self.job_id
                )
            ).all()
            connection.execute(
                delete(job_parse_snapshot).where(
                    job_parse_snapshot.c.job_id == self.job_id
                )
            )
            connection.execute(
                delete(job_parse_task).where(job_parse_task.c.id.in_(batches))
            )
            connection.execute(
                delete(sys_operation_log).where(
                    sys_operation_log.c.domain == "job",
                    sys_operation_log.c.subject_id == self.job_id,
                )
            )
            connection.execute(delete(job).where(job.c.id == self.job_id))

    def set_status(self, dao, status):
        head = dao.get(self.job_id)
        dao.update_recruiting(
            self.job_id,
            head.change_token,
            self.actor,
            status=status,
            open_headcount=head.open_headcount,
        )

    def prepare_fact(
        self, *, degree="本科", additional_qualification="", published=True
    ):
        with self.engine.begin() as connection:
            parsed_source = (
                "岗位职责\n日常独立编写 SQL 查询。\n负责维护 DuckDB 数据查询流程。"
            )
            dao = JobDAO(connection)
            receipt = dao.ingest(
                "portrait-test",
                self.key,
                "1",
                sha256(parsed_source.encode()).hexdigest(),
                1,
                "job-parse-test",
                self.actor,
                jd_text=parsed_source,
            )
            self.job_id = receipt["job_id"]
            now = database_now(connection)
            self.assertTrue(
                dao.claim_task(
                    receipt["task_id"], self.actor, now, now + timedelta(minutes=1)
                )
            )
            self.assertTrue(
                dao.finish_task(
                    receipt["task_id"],
                    self.actor,
                    now,
                    parsed_json={"fields": {}},
                    quality_status=JobQualityStatus.PASSED,
                    raw_text="日常独立编写 SQL 查询。",
                )
            )
            materialize_current(
                dao,
                self.job_id,
                receipt["task_id"],
                self.actor,
                fields={
                    "title": "数据审核员",
                    "responsibilities": ["日常独立编写 SQL 查询。"],
                    "qualification_text": f"{degree}及以上\n{additional_qualification}".strip(),
                },
            )
            if published:
                self.set_status(dao, JobStatus.RECRUITING)
            return receipt["task_id"]

    def enqueue(self):
        with self.engine.begin() as connection:
            return JobPortraitDAO(connection).enqueue(
                self.job_id,
                JobDAO(connection).get(self.job_id).facts_token,
                self.settings.job_portrait_model,
                self.actor,
            )

    def test_calibration_changes_a_tool_layer_without_changing_its_dimension(self):
        self.prepare_fact()
        self.enqueue()

        def generate(_model, _prompt, payload, _timeout):
            return _response(payload, tier="tag")

        worker = JobPortraitWorker(self.engine, self.settings, generate=generate)
        self.assertEqual(worker.dispatch(1)["succeeded"], 1)
        with self.engine.begin() as connection:
            portraits = JobPortraitDAO(connection)
            current = portraits.current(self.job_id, ready_only=True)
            for tier, use in (("preferred", "ranking"), ("tag", "recall")):
                tool = next(
                    row for row in current["conditions"] if row["kind"] == "tool"
                )
                current = portraits.calibrate(
                    self.job_id,
                    UpdateJobPortrait.model_validate(
                        {
                            "expected_change_token": current["change_token"],
                            "condition": {
                                "condition_id": str(tool["id"]),
                                "tier": tier,
                                "kind": "tool",
                                "label": "SQL",
                            },
                        }
                    ),
                    self.actor,
                )
                updated = next(
                    row for row in current["conditions"] if row["kind"] == "tool"
                )
                self.assertEqual(
                    (updated["tier"], updated["dimension"], updated["use"]),
                    (tier, "skill_method", use),
                )
                self.assertEqual(updated["adjustment"]["baseline_tier"], "tag")

    def test_backfill_queues_published_jobs_only(self):
        self.prepare_fact(published=False)
        with self.assertRaisesRegex(BusinessError, "先发布"):
            self.enqueue()
        with self.engine.begin() as connection:
            portraits = JobPortraitDAO(connection)
            model = self.settings.job_portrait_model
            self.assertEqual(portraits.seed_current(model, self.actor, 1), 0)
            self.set_status(JobDAO(connection), JobStatus.RECRUITING)
            self.assertEqual(portraits.seed_current(model, self.actor, 1), 1)

    def test_legacy_original_recovers_omitted_conditions_until_qualification_is_edited(
        self,
    ):
        snapshot_id = self.prepare_fact(published=False)
        with self.engine.begin() as connection:
            connection.execute(
                update(job_parse_snapshot)
                .where(job_parse_snapshot.c.id == snapshot_id)
                .values(
                    input_text="任职资格：本科及以上，必须持有电工证。\n优先条件：有设备改造经验。"
                )
            )
            portraits = JobPortraitDAO(connection)
            prepared = portraits._prepare(self.job_id)
            self.assertIn(
                "必须持有电工证",
                {row["label"] for row in prepared.anchors if row["tier"] == "hard"},
            )

            dao = JobDAO(connection)
            self.assertTrue(
                save_current(
                    dao,
                    self.job_id,
                    dao.get(self.job_id).change_token,
                    self.actor,
                    fields={"qualification_text": None},
                )
            )
            write_operation_log(
                connection, "job", self.job_id, action="edit_profile", actor=self.actor
            )
            for parsed_json in (
                {"fields": {}},
                {"profile": {"qualification_text": "本科及以上"}},
            ):
                with self.subTest(parsed_json=parsed_json):
                    connection.execute(
                        update(job_parse_snapshot)
                        .where(job_parse_snapshot.c.id == snapshot_id)
                        .values(parsed_json=parsed_json)
                    )
                    prepared = portraits._prepare(self.job_id)
                    self.assertFalse(
                        any(row["tier"] == "hard" for row in prepared.anchors)
                    )
                    self.assertIn(
                        "有设备改造经验", {row["label"] for row in prepared.anchors}
                    )

    def test_independent_chain_failure_retry_and_publication(self):
        self.prepare_fact(degree="高中")
        item = self.enqueue()
        self.assertEqual(item["id"], self.enqueue()["id"])
        self.assertEqual(
            JobPortraitWorker(self.engine, self.settings).dispatch(1)["unavailable"], 1
        )

        calls = []

        def bad_provider(*args):
            calls.append(args)
            return "not JSON"

        self.assertEqual(
            JobPortraitWorker(
                self.engine, self.settings, generate=bad_provider
            ).dispatch(1)["failed"],
            1,
        )
        self.assertEqual(len(calls), 2)
        with self.engine.begin() as connection:
            dao = JobPortraitDAO(connection)
            failed = dao.current(self.job_id)
            self.assertEqual(failed["state"], JobPortraitState.FAILED)
            self.assertEqual(
                JobPortraitView.model_validate(failed).basic_requirements, []
            )
            self.assertEqual(failed["failure_code"], "PORTRAIT_EVIDENCE_INVALID")
            self.assertIsNone(dao.current(self.job_id, ready_only=True))
            self.assertEqual(
                dao.retry(self.job_id, item["id"], self.actor)["state"],
                JobPortraitState.QUEUED,
            )

        def generate(_model, _prompt, payload, _timeout):
            return _response(payload, tier="requirement")

        self.assertEqual(
            JobPortraitWorker(self.engine, self.settings, generate=generate).dispatch(
                1
            )["succeeded"],
            1,
        )
        with self.engine.begin() as connection:
            dao = JobPortraitDAO(connection)
            connection.execute(
                update(job_portrait_requirement_term)
                .where(
                    job_portrait_requirement_term.c.requirement_id.in_(
                        select(job_portrait_requirement.c.id).where(
                            job_portrait_requirement.c.job_profile_id == item["id"]
                        )
                    ),
                    job_portrait_requirement_term.c.kind == "education",
                )
                .values(label="高中及以下及以上")
            )
            available = JobPortraitView.model_validate(
                dao.current(self.job_id, ready_only=True)
            )
            self.assertEqual(available.job_profile_id, str(item["job_profile_id"]))
            self.assertNotIn("factVersion", available.model_dump(by_alias=True))
            self.assertNotIn("portraitVersion", available.model_dump(by_alias=True))
            self.assertEqual(available.attempt_no, 2)
            self.assertEqual(
                {row.tier for row in available.conditions}, {"hard", "tag"}
            )
            self.assertEqual(
                JobDAO(connection).get(self.job_id).responsibilities,
                ["日常独立编写 SQL 查询。"],
            )
            proof = next(
                condition
                for condition in available.conditions
                if condition.tier == "hard"
            )
            self.assertEqual(proof.label, "高中及以上")
            qualification_id = connection.scalar(
                select(job_qualification.c.id).where(
                    job_qualification.c.job_id == self.job_id
                )
            )
            self.assertEqual(proof.evidence[0].source_table, "job_qualification")
            self.assertEqual(proof.evidence[0].source_id, str(qualification_id))
            responsibility = next(
                condition
                for condition in available.conditions
                if condition.kind == "tool"
            )
            basic_id = connection.scalar(
                select(job_duty.c.id).where(job_duty.c.job_id == self.job_id)
            )
            self.assertEqual(responsibility.evidence[0].source_table, "job_duty")
            self.assertEqual(responsibility.evidence[0].source_id, str(basic_id))
            self.assertEqual(responsibility.evidence[0].field, "responsibilities")

    def test_portrait_uses_original_of_confirmed_fact_after_source_replacement(self):
        confirmed_snapshot = self.prepare_fact()
        self.enqueue()
        with self.engine.begin() as connection:
            dao = JobDAO(connection)
            claimed = JobPortraitDAO(connection).claim(
                self.actor,
                self.settings.job_portrait_model,
                database_now(connection),
                60,
                job_id=self.job_id,
            )
            replacement = "岗位职责：负责维护 PostgreSQL。"
            receipt = dao.ingest(
                "portrait-test",
                self.key,
                "2",
                sha256(replacement.encode()).hexdigest(),
                1,
                "job-parse-test",
                self.actor,
                jd_text=replacement,
            )
            self.assertNotEqual(
                dao.get(self.job_id).current_input_id, receipt["source_id"]
            )
            with self.assertRaisesRegex(BusinessError, "暂停招聘"):
                dao.select_source(
                    self.job_id,
                    receipt["source_id"],
                    dao.get(self.job_id).change_token,
                    self.actor,
                )
            self.set_status(dao, JobStatus.PAUSED)
            dao.select_source(
                self.job_id,
                receipt["source_id"],
                dao.get(self.job_id).change_token,
                self.actor,
            )
            self.assertEqual(dao.get(self.job_id).jd_text, replacement)

        calls = []

        def generate(_model, _prompt, payload, _timeout):
            calls.append(payload)
            self.assertIn("DuckDB", payload)
            self.assertIn("SQL", payload)
            self.assertNotIn("PostgreSQL", payload)
            return _response(payload, phrase="DuckDB", group="original")

        worker = JobPortraitWorker(self.engine, self.settings, generate=generate)
        self.assertEqual(worker._run(claimed, monotonic() + 30), "succeeded")
        self.assertEqual(len(calls), 1)
        with self.engine.connect() as connection:
            view = JobPortraitView.model_validate(
                JobPortraitDAO(connection).current(self.job_id, ready_only=True)
            )
            condition = next(item for item in view.conditions if item.label == "DuckDB")
            self.assertEqual(condition.tier, "tag")
            self.assertEqual(condition.evidence[0].source_id, str(confirmed_snapshot))
            self.assertEqual(condition.evidence[0].source_table, "job_parse_snapshot")
            self.assertEqual(condition.evidence[0].line_no, 3)
            self.assertEqual(condition.evidence[0].field, "input_text")

    def test_stale_model_result_cannot_publish_against_new_current_facts(self):
        self.prepare_fact()
        self.enqueue()

        def generate(_model, _prompt, payload, _timeout):
            with self.engine.begin() as connection:
                dao = JobDAO(connection)
                self.set_status(dao, JobStatus.PAUSED)
                save_current(
                    dao,
                    self.job_id,
                    dao.get(self.job_id).change_token,
                    self.actor,
                    fields={"title": "不同岗位事实"},
                )
                self.set_status(dao, JobStatus.RECRUITING)
            return _response(payload)

        self.assertEqual(
            JobPortraitWorker(self.engine, self.settings, generate=generate).dispatch(
                1
            )["superseded"],
            1,
        )
        with self.engine.connect() as connection:
            dao = JobPortraitDAO(connection)
            self.assertIsNone(dao.current(self.job_id, ready_only=True))

    def test_late_earlier_inference_cannot_replace_a_published_result(self):
        self.prepare_fact()
        first = self.enqueue()
        later_model = f"new-{self.key}"
        with self.engine.begin() as connection:
            dao = JobPortraitDAO(connection)
            token = JobDAO(connection).get(self.job_id).facts_token
            now = database_now(connection)
            old = dao.claim(
                self.actor, first["model_version"], now, 60, job_id=self.job_id
            )
            second = dao.enqueue(self.job_id, token, later_model, self.actor)
            self.assertEqual(second["id"], first["id"])
            new = dao.claim(
                self.actor, second["model_version"], now, 60, job_id=self.job_id
            )
        with self.engine.begin() as connection:
            dao = JobPortraitDAO(connection)
            inputs = dao.inputs(new)
            conditions = validated_conditions(inputs, _response(inputs.model_text()))
            self.assertEqual(dao.finish(new, conditions=conditions), "succeeded")
            published = dao.current(self.job_id, ready_only=True)
            self.assertEqual(published["id"], first["id"])
            self.assertEqual(published["model_version"], later_model)
            self.assertEqual(dao.finish(old, conditions=[]), "deferred")
            self.assertEqual(dao.current(self.job_id, ready_only=True), published)
            self.assertEqual(
                connection.scalars(
                    select(job_portrait.c.id).where(
                        job_portrait.c.job_id == self.job_id
                    )
                ).all(),
                [first["id"]],
            )

    def test_generation_upgrade_revalidates_previous_evidence_without_provider_call(
        self,
    ):
        self.prepare_fact(
            additional_qualification="须接受在西安长期驻场。能接受夜班者优先。"
        )
        previous = self.enqueue()
        with self.engine.begin() as connection:
            dao = JobPortraitDAO(connection)
            pending = dao.claim(
                self.actor,
                previous["model_version"],
                database_now(connection),
                60,
                job_id=self.job_id,
            )
            inputs = dao.inputs(pending)
            conditions = validated_conditions(inputs, _response(inputs.model_text()))
            self.assertEqual(dao.finish(pending, conditions=conditions), "succeeded")
            connection.execute(
                update(job_portrait)
                .where(job_portrait.c.id == previous["id"])
                .values(
                    producer_version="job-portrait-legacy-test",
                    published_producer_version="job-portrait-legacy-test",
                    input_digest=sha256(b"previous-prompt").digest(),
                )
            )
            old = dao.current(self.job_id)
            self.assertFalse(old["coverage_complete"])
            self.assertTrue(old["refresh_available"])

            self.assertEqual(
                dao.seed_current(previous["model_version"], self.actor, 1), 1
            )
            current = JobPortraitView.model_validate(dao.current(self.job_id))
            self.assertEqual(current.id, str(previous["id"]))
            self.assertNotEqual(current.change_token, old["change_token"])
            self.assertEqual(current.state, JobPortraitState.READY)
            self.assertTrue(current.coverage_complete)
            self.assertFalse(current.refreshing)
            self.assertTrue(current.conditions)
            self.assertTrue(all(item.evidence for item in current.conditions))
            conditions = {
                condition.label: condition for condition in current.conditions
            }
            assignment = conditions["须接受在西安长期驻场"]
            self.assertFalse(assignment.required_for_recommendation)
            self.assertFalse(assignment.use_gate)
            self.assertTrue(assignment.use_rank)
            self.assertEqual(assignment.facet_code, "INTENT.TRAVEL")
            self.assertFalse(conditions["能接受夜班者优先"].required_for_recommendation)
            self.assertTrue(conditions["能接受夜班者优先"].use_rank)
            self.assertIsNone(
                dao.claim(
                    self.actor,
                    previous["model_version"],
                    database_now(connection),
                    60,
                    job_id=self.job_id,
                )
            )
            self.assertEqual(
                dao.seed_current(previous["model_version"], self.actor, 1), 0
            )
            self.assertEqual(
                [(group.key, group.label) for group in current.dimensions],
                [(group.key, group.label) for group in PORTRAIT_DIMENSIONS],
            )

    def test_edit_updates_the_current_archive_and_invalidates_current_portrait(self):
        snapshot_id = self.prepare_fact(additional_qualification="SQL 优先")
        self.enqueue()
        worker = JobPortraitWorker(
            self.engine,
            self.settings,
            generate=lambda _model, _prompt, payload, _timeout: _response(payload),
        )
        self.assertEqual(worker.dispatch(1, job_id=self.job_id)["succeeded"], 1)
        with self.engine.begin() as connection:
            dao = JobDAO(connection)
            self.set_status(dao, JobStatus.PAUSED)
            save_current(
                dao,
                self.job_id,
                dao.get(self.job_id).change_token,
                self.actor,
                fields={"title": "新档案"},
            )
            profile = connection.execute(
                select(job_portrait).where(job_portrait.c.job_id == self.job_id)
            ).one()
            self.assertIsNone(profile.change_token)
            self.assertIsNone(profile.state)
            published = connection.scalar(
                select(job_portrait_requirement.c.id)
                .where(job_portrait_requirement.c.job_profile_id == profile.id)
                .limit(1)
            )
            self.assertIsNotNone(published)
            self.assertIsNone(JobPortraitDAO(connection).current(self.job_id))
            current = dao.read_current_fact(self.job_id)
            self.assertEqual(current["profile"]["title"], "新档案")
            self.assertEqual(current["profile"]["parse_snapshot_id"], snapshot_id)
