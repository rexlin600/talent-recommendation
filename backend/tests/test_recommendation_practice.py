"""Parity of the compact prefilter, SQL postings and full evidence verification."""

import json
import unittest
from dataclasses import replace
from datetime import date
from types import SimpleNamespace

from app.schemas.talent.occupational_facts import OccupationalExperience
from app.services.recommendation.job_fit import Criterion, compare_criteria
from app.services.recommendation.occupational_index import (
    PRACTICE_PREFIX,
    posting_tokens,
    query_tokens,
)
from app.services.recommendation.relevance import (
    occupation_relevance,
    practice_projection,
)


def profile(text, *, project=False, historical=False):
    episode = OccupationalExperience.model_validate(
        {
            "kind": "project" if project else "work",
            "source": {
                "resume_id": "5",
                "revision": 2,
                "record_id": "9",
                "source_type": "resume_project_experience"
                if project
                else "resume_work_experience",
            },
            "activity" if project else "responsibilities": text,
            "historical": historical,
            "skills": [],
            "industries": [],
        }
    )
    return SimpleNamespace(
        occupational_facts=SimpleNamespace(
            experiences=[episode],
            credentials=[],
            industry_durations=[],
            job_intent_options=[],
        ),
        feature_groups=[],
    )


def target(title, *duties):
    return {
        "occupational_target": {
            "positions": [{"label": title}],
            "work_content": [{"label": label} for label in duties],
        }
    }


SALES = target("销售岗", "销售目标达成", "客户拜访", "客户关系维护")


class PracticeProjectionTests(unittest.TestCase):
    def assert_proved(self, job, candidate, label):
        projection = json.loads(json.dumps(practice_projection(candidate)))
        full = occupation_relevance(job, candidate, [])
        self.assertEqual(set(full), {"experience"})
        self.assertEqual(full["experience"].target, label)
        self.assertEqual(
            full, occupation_relevance(job, candidate, [], practices=projection)
        )
        proof = full["experience"].evidence
        self.assertEqual(
            (proof.resume_id, proof.record_id, proof.revision), ("5", "9", 2)
        )
        terms = query_tokens(job, [])["work_content"]
        index = posting_tokens(candidate)["work_content"]
        self.assertTrue(any(k.startswith(PRACTICE_PREFIX) for k in terms & index))
        self.assertTrue(all(len(bytes.fromhex(k)) == 32 for k in terms | index))
        return full["experience"]

    def test_new_practices_are_cited_and_searchable_without_an_exact_title(self):
        for text in (
            "负责服装销售以及来货补货盘点收银等工作",
            "做过服装销售 女装和童装店长",
            "工作内容：客户接待、会员卡销售",
            "1.负责直播间的直播成交任务",
            "负责直播成交",
            "根据客人要求销售不同套票",
            "负责店内产品推销",
            "推销产品优势达成合作",
        ):
            with self.subTest(text=text):
                hit = self.assert_proved(SALES, profile(text), "销售岗")
                self.assertEqual(hit.work_basis, "role_practice")
                self.assertEqual(hit.evidence.snippet, text)

    def test_clause_bound_duty_and_role_practices_across_professions(self):
        for job, text, label in (
            (SALES, "多次完成月销售目标", "销售目标达成"),
            (SALES, "主要工作为拜访武汉市的终端门店（终端客户）", "客户拜访"),
            (SALES, "维护良好的客情关系", "客户关系维护"),
            (target("客服", "客户投诉处理"), "处理用户提出的投诉", "客户投诉处理"),
            (target("仓管", "库存盘点"), "对门店商品进行月度盘点", "库存盘点"),
            (target("采购专员"), "负责原材料采购", "采购专员"),
            (target("维修工程师"), "负责机电设备维修", "维修工程师"),
            (target("配送岗"), "商品配送", "配送岗"),
            (target("安装工程师"), "家电安装", "安装工程师"),
        ):
            with self.subTest(text=text):
                hit = self.assert_proved(job, profile("前台接待，" + text), label)
                self.assertEqual(hit.evidence.snippet, text)

    def test_concatenated_tags_do_not_prove_a_duty_or_shift_other_clauses(self):
        heading = "人员培训成本控制投诉处理"
        job = target("客服", "客户投诉处理")
        for body, expected in (
            ("安排生产并监督设备维护", False),
            ("安排生产。负责处理客户投诉", True),
        ):
            candidate = profile(heading + "\n" + body)
            episode = candidate.occupational_facts.experiences[0]
            candidate.occupational_facts.experiences[0] = episode.model_copy(
                update={"activity": body}
            )
            postings = practice_projection(candidate)
            for plan in (None, postings):
                matches = occupation_relevance(job, candidate, [], practices=plan)
                self.assertEqual(bool(matches), expected)
                if expected:
                    self.assertIn(
                        "处理客户投诉", matches["experience"].evidence.snippet
                    )

    def test_ranking_credits_sales_practice_but_no_title_tenure_or_gate(self):
        role = Criterion(
            "销售岗",
            False,
            "销售岗",
            kind="role",
            tier="preferred",
            related_role=True,
            facet_code="ROLE.POSITION",
        )
        criteria = [
            role,
            replace(role, required=True, tier="hard"),
            replace(role, subject="销售经理"),
            replace(role, months_threshold=12),
            replace(role, related_role=False),
        ]
        for text in ("会员卡销售", "多次完成月销售目标", "负责直播成交"):
            with self.subTest(text=text):
                candidate = profile(text)
                results = [
                    compare_criteria(
                        candidate, [rule], None, date.today(), strict=True
                    )[0]
                    for rule in criteria
                ]
                self.assertEqual(results[0].state, "supported")
                self.assertEqual(results[0].match_grade, "RELATED")
                self.assertEqual(results[0].evidence[0].snippet, text)
                self.assertTrue(all(r.state != "supported" for r in results[1:]))
                self.assertEqual(
                    set(occupation_relevance(SALES, candidate, results)), {"experience"}
                )

    def test_customer_development_as_duty_not_as_third_party_action(self):
        job = target("销售岗", "客户开发", "客户关系维护")
        for action in ("新客户开发", "大客户开发", "客户开发", "负责客户开发与维护"):
            with self.subTest(action=action):
                candidate = profile(action + ",重点客户销售规划,客情维护。")
                projection = practice_projection(candidate)
                hit = occupation_relevance(job, candidate, [], practices=projection)
                self.assertEqual(hit, occupation_relevance(job, candidate, []))
                self.assertEqual(hit["experience"].target, "客户开发")
                self.assertEqual(hit["experience"].evidence.snippet, action)
                self.assertEqual(
                    hit["experience"].additional_matches[0].target, "客户关系维护"
                )
                self.assertTrue(
                    query_tokens(job, [])["work_content"]
                    & posting_tokens(candidate)["work_content"]
                )
        for other in (
            "由客户开发",
            "客户开发了管理工具",
            "协助客户开发",
            "同事负责客户开发",
        ):
            self.assertFalse(occupation_relevance(job, profile(other), []))

    def test_indirect_hypothetical_and_unowned_work_is_never_proof(self):
        for text in (
            "辅助直播间完成销售目标",
            "协助销售经理开展门店拜访",
            "负责培训销售人员完成销售目标",
            "负责统计销售目标达成率",
            "同事负责销售商品",
            "团队完成销售目标",
            "负责销售数据分析",
            "未完成月销售目标",
            "模拟销售任务",
            "销售成功单监听",
            "负责直播成交数据统计",
            "负责销售人员招聘",
            "负责销售系统开发",
            "客户拜访记录",
            "招聘销售人员、会员卡销售",
            "销售商品话术培训",
            "不负责销售商品，会员卡销售",
            "非本人负责服装销售",
            "项目背景：客户拜访系统",
        ):
            with self.subTest(text=text):
                candidate = profile(text)
                self.assertFalse(occupation_relevance(SALES, candidate, []))
                self.assertFalse(
                    occupation_relevance(
                        SALES, candidate, [], practices=practice_projection(candidate)
                    )
                )

    def test_projects_require_a_personal_action_and_historical_sources_are_ignored(
        self,
    ):
        for candidate in (
            profile("会员卡销售", project=True),
            profile("负责会员卡销售", historical=True),
        ):
            self.assertEqual(practice_projection(candidate), [])
            self.assertFalse(occupation_relevance(SALES, candidate, []))
        self.assert_proved(SALES, profile("负责会员卡销售", project=True), "销售岗")

    def test_misleading_projected_labels_cannot_replace_source_evidence(self):
        projection = practice_projection(profile("负责服装销售"))
        projection[0].update(activities=["客户拜访"], aliases=["客户关系维护"])
        self.assertFalse(
            occupation_relevance(SALES, profile("前台接待"), [], practices=projection)
        )

    def test_duplicate_source_locators_fall_back_to_complete_text(self):
        candidate = profile("会员卡销售")
        candidate.occupational_facts.experiences.extend(
            profile("商品配送").occupational_facts.experiences
        )
        projected = practice_projection(candidate)
        self.assertEqual(len(projected), 2)
        for job in (SALES, target("配送岗")):
            full = occupation_relevance(job, candidate, [])
            self.assertTrue(full)
            self.assertEqual(
                full, occupation_relevance(job, candidate, [], practices=projected)
            )
