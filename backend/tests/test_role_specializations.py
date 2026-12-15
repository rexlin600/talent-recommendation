"""Exercise the actual strict matcher, including inverse and scoped failures."""

import unittest
from datetime import date
from types import SimpleNamespace
from unittest.mock import patch

from app.schemas.talent.occupational_facts import OccupationalFacts
from app.services.job.portrait.core_duties import core_duties
from app.services.job.portrait.diagnostics import (
    blocked_notices,
    project_requirements,
    source_notices,
)
from app.services.job.portrait.rules import merge_duration_repeats
from app.services.knowledge import role_specializations as roles
from app.services.recommendation.job_fit import Criterion, compare_criteria
from app.services.recommendation.rules import (
    expected_hard_ids,
    recommendation_criteria,
    summarize_criteria,
)


def work(title, code, duties, start="2024-01-01", end="2025-01-31"):
    return {
        "kind": "work",
        "historical": False,
        "position": title,
        "positionCode": code,
        "responsibilities": duties,
        "industries": [],
        "skills": [],
        "startDate": start,
        "endDate": end,
        "startPrecision": 3,
        "endPrecision": 3,
    }


def evaluate(*episodes, rule=None):
    rows = [
        {
            **item,
            "source": {
                "resumeId": "1",
                "revision": 1,
                "recordId": str(i),
                "sourceType": "resume_work_experience",
            },
        }
        for i, item in enumerate(episodes, 1)
    ]
    facts = OccupationalFacts.model_validate(
        {
            "experiences": rows,
            "industryDurations": [],
            "credentials": [],
            "jobIntentOptions": [],
        }
    )
    if rule is None:
        rule = Criterion(
            "客服一年",
            True,
            "客服",
            "role",
            ref="CS",
            facet_code="ROLE.POSITION",
            months_threshold=12,
            role_specializations=("TEL", "NET"),
        )
    return compare_criteria(
        SimpleNamespace(feature_groups=[], occupational_facts=facts),
        [rule],
        72,
        date(2026, 1, 1),
        strict=True,
    )[0]


class TestBroadRoles(unittest.TestCase):
    def test_names_and_directional_family_both_matter(self):
        req = {"kind": "role", "label": "客服", "concept_code": "CS"}
        pos = "position"
        root = {
            (pos, "CS"): [
                (pos, "ROOT", "BROADER", False),
                (pos, "NET", "RELATED", False),
            ]
        }
        variants = {
            (pos, "ROOT"): [
                (pos, c, "NARROWER", True) for c in ("CS", "TEL", "NET", "FRONT")
            ]
        }
        names = {
            (pos, c): n
            for c, n in (
                ("CS", "客服"),
                ("TEL", "电话客服"),
                ("NET", "网络客服"),
                ("FRONT", "客服前台"),
            )
        }
        with (
            patch.object(roles, "concept_expansions", side_effect=[root, variants]),
            patch.object(roles, "concept_labels", return_value=names),
        ):
            roles.attach_specializations(None, 10, [req])
        self.assertEqual(req["role_specializations"], ["TEL"])
        evidence = "本人负责接听热线，处理客户投诉"
        match = evaluate(work("电话客服", "TEL", evidence))
        self.assertEqual((match.state, match.match_grade), ("supported", "NARROWER"))
        self.assertIn("电话客服", match.evidence[0].snippet)
        self.assertIn("接听热线", match.evidence[0].snippet)
        special = Criterion(
            "电话客服一年",
            True,
            "电话客服",
            "role",
            ref="TEL",
            facet_code="ROLE.POSITION",
            months_threshold=12,
        )
        self.assertEqual(
            evaluate(work("客服", "CS", evidence), rule=special).state, "unknown"
        )

    def test_no_cross_episode_duration_or_unverified_title(self):
        duty = "本人负责处理客诉"
        for title, code, activity in [
            ("客服前台", None, duty),
            ("客服专员/助理", "TEL", duty),
            ("电话客服", "OTHER", duty),
            ("电话客服", "TEL", "同事负责接听客户来电"),
            ("电话客服", "TEL", "未负责处理客户咨询"),
            ("销售/客服", None, duty),
        ]:
            with self.subTest(title=title, code=code):
                self.assertNotEqual(
                    evaluate(work(title, code, activity)).state, "supported"
                )
        self.assertNotEqual(
            evaluate(work("电话客服", "TEL", ""), work("财务", None, duty)).state,
            "supported",
        )
        a = work("电话客服", "TEL", duty, end="2024-07-31")
        b = work("网络客服", "NET", duty, end="2024-07-31")
        self.assertEqual(evaluate(a, b).state, "partial")
        b.update(startDate="2024-08-01", endDate="2025-04-30")
        self.assertEqual(evaluate(a, b).state, "supported")

    def test_scope_suffix_and_sales(self):
        criterion = Criterion(
            "必须有客服类工作经验",
            True,
            "客服类工作经验",
            "experience",
            facet_code="EXP.EMPLOYMENT_HISTORY",
        )
        self.assertEqual(
            evaluate(work("售后客服", None, "接听客户来电"), rule=criterion).state,
            "supported",
        )
        self.assertNotEqual(
            evaluate(work("文员", None, "接听客户来电"), rule=criterion).state,
            "supported",
        )
        sales = Criterion(
            "销售经验",
            True,
            "销售",
            "role",
            ref="SALES",
            facet_code="ROLE.POSITION",
            role_specializations=("PHONE",),
        )
        self.assertEqual(
            evaluate(work("电话销售", "PHONE", "负责开发新客户"), rule=sales).state,
            "supported",
        )
        self.assertNotEqual(
            evaluate(work("销售助理", "PHONE", "负责开发新客户"), rule=sales).state,
            "supported",
        )

    def test_object_and_action_are_required(self):
        self.assertEqual(list(core_duties("按订单分拣商品")), ["商品分拣"])
        self.assertIn(
            "商业物业招商招租",
            core_duties("负责商业资产（商铺、写字楼等业态）招商、招租"),
        )
        for phrase in [
            "商业地产开发，参与医药招商",
            "不负责快递分拣",
            "加盟招商",
            "熟悉分拣订单",
        ]:
            self.assertFalse(list(core_duties(phrase)))

    def test_one_shared_tenure_clause_remains_one_verifiable_gate(self):
        proof = {
            "source_table": "job_parse_snapshot",
            "source_id": "5",
            "field": "input_text",
            "line_no": 17,
            "quote": "汽车直播经验半年以上",
        }
        tenure = {
            "id": "4",
            "tier": "hard",
            "basis": "explicit",
            "kind": "experience",
            "label": "汽车直播",
            "min_value": 0.5,
            "unit": "year",
            "evidence": [proof],
            "enabled": True,
            "use_gate": True,
        }
        copy = {
            "id": "5",
            "tier": "hard",
            "basis": "explicit",
            "kind": "project",
            "label": proof["quote"],
            "evidence": [dict(proof, quote="硬性要求\t1、汽车直播经验半年以上")],
        }
        merged = merge_duration_repeats([copy, tenure])
        self.assertEqual(len(merged), 1)
        self.assertEqual(len(merged[0]["evidence"]), 2)
        self.assertEqual(merge_duration_repeats(merged), merged)
        (rule,) = recommendation_criteria(merged)
        for title, end, passed in [
            ("汽车直播", "2024-05-31", False),
            ("汽车直播", "2024-06-30", True),
            ("汽车直播", "2024-12-31", True),
            ("食品直播", "2024-12-31", False),
        ]:
            result = evaluate(work(title, None, title, end=end), rule=rule)
            self.assertEqual(result.state == "supported", passed)
        for other in (
            dict(copy, adjustment={"operation": "calibrated"}),
            dict(copy, evidence=[dict(proof, line_no=18)]),
            dict(copy, evidence=[dict(proof, quote="禁止汽车直播经验半年以上")]),
            dict(copy, label="汽车直播项目经验半年以上"),
            dict(copy, label="汽车直播经验一年以上"),
        ):
            self.assertEqual(len(merge_duration_repeats([tenure, other])), 2)
        self.assertEqual(
            len(merge_duration_repeats([dict(tenure, min_value=1), copy])), 2
        )

    def test_project_experience_retains_its_source_as_a_preference(self):
        archive = {
            "input_text": "一、项目信息\n汽车直播半年\n二、基础及客户信息\n续保客服",
            "snapshot_id": 5,
        }
        proof = {
            "source_table": "job_parse_snapshot",
            "source_id": "5",
            "field": "raw_text",
            "line_no": 2,
            "quote": "汽车直播半年",
        }
        req = {
            "id": "4",
            "kind": "experience",
            "label": "汽车直播",
            "tier": "hard",
            "basis": "explicit",
            "enabled": True,
            "use": "qualification",
            "use_gate": True,
            "evidence": [proof],
        }
        self.assertEqual(project_requirements(archive, [req]), {"4": [2]})
        for item in [
            dict(req, adjustment={"original_differs": True}),
            dict(req, evidence=[proof, dict(proof, line_no=4)]),
            dict(req, evidence=[dict(proof, source_id="9")]),
            dict(req, tier="preferred"),
        ]:
            self.assertFalse(project_requirements(archive, [item]))
        for text in (
            "一、项目信息\n所有岗位均需汽车直播半年",
            archive["input_text"] + "\n汽车直播",
        ):
            self.assertTrue(project_requirements({"input_text": text}, [req]))
        rows = [dict(req, project_requirement=True, min_value=0.5, unit="year")]
        self.assertFalse(expected_hard_ids(rows))
        criteria = recommendation_criteria(rows)
        summary = summarize_criteria(criteria, requirements=rows)
        self.assertTrue(summary.rules[0].project_requirement)
        self.assertIn("0.5 年", summary.rules[0].text)
        self.assertIsNone(summary.rules[0].policy)
        self.assertEqual(summary.rules[0].tier, "preferred")

    def test_diagnostic_is_source_pinned_and_cannot_change_admission(self):
        archive = {
            "input_text": "一、项目信息\n硬性要求 汽车直播半年\n专业必须对口\n二、任职资格\n专业要求 不限"
        }
        req = {
            "kind": "experience",
            "label": "汽车直播",
            "id": "4",
            "required_for_recommendation": False,
            "use_rank": True,
            "evidence": [{"source_table": "job_parse_snapshot", "line_no": 2}],
        }
        notes = list(source_notices(archive, {"work_content": []}, [req]))
        self.assertEqual(
            [(i["kind"], i["lines"]) for i in notes],
            [("conflict", [3, 5]), ("scope", [2])],
        )
        self.assertFalse(req["required_for_recommendation"])
        changed = {**req, "enabled": False}
        self.assertEqual(
            len(list(source_notices(archive, {"work_content": []}, [changed]))), 1
        )
        self.assertEqual(
            next(
                blocked_notices([dict(req, policy=SimpleNamespace(executable=False))])
            )["requirement_id"],
            "4",
        )
