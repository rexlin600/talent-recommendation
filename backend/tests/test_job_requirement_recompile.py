"""No network, model or business database is needed for compiler regressions."""

import unittest
from datetime import date
from types import SimpleNamespace as NS
from unittest.mock import MagicMock, patch

from app.dao.job.portrait import JobPortraitDAO
from app.dao.job.requirements import requirement_uses
from app.schemas.job.portrait import JobPortraitRule, JobPortraitState
from app.schemas.talent.profile import ProfileEvidence
from app.services.job.portrait.executable import exclusion_subject, match_exclusion
from app.services.job.portrait.knowledge import refine_soft_requirement
from app.services.job.portrait.rules import (
    compile_hard_requirement,
    condition_metadata,
    published_hard_requirement,
)
from app.services.recommendation.job_fit import Criterion
from app.services.recommendation.rule_policy import permits_unknown
from app.services.recommendation.rules import recommendation_criteria


def sourced(kind, label, **extra):
    return {
        "id": 12,
        "term_id": "31",
        "kind": kind,
        "label": label,
        "basis": "explicit",
        "tier": "hard",
        "enabled": True,
        "adjustment": None,
        "use_gate": False,
        "evidence": [
            {
                "source_table": "job_qualification",
                "source_id": "2",
                "field": "qualifications",
                "quote": label,
            }
        ],
    } | extra


def compiled(row):
    result = compile_hard_requirement(row)
    if result.get("rule"):
        JobPortraitRule.model_validate(result["rule"])
    gate, rank, recall = requirement_uses(result)
    item = result | {"use_gate": gate, "use_rank": rank, "use_recall": recall}
    item.update(condition_metadata(item))
    (rule,) = recommendation_criteria([item])
    return rule


class CompilerTests(unittest.TestCase):
    @patch("app.services.job.portrait.knowledge._catalog_entries")
    def test_refine_employer_preference_requires_unique_active_sector(self, lookup):
        row = sourced("experience", "消费金融公司从业经历优先", tier="preferred")
        sector = {
            "concept_code": "S1",
            "concept_name": "消费金融公司服务",
            "aliases": ["消费金融公司"],
        }
        lookup.return_value = [sector]
        term = refine_soft_requirement(None, row)
        self.assertEqual(
            (term["kind"], term["label"], term["concept_code"]),
            ("industry", "消费金融公司", "S1"),
        )
        self.assertEqual(term["evidence"], row["evidence"])
        self.assertEqual(requirement_uses(term), (False, True, True))
        self.assertIs(refine_soft_requirement(None, term), term)
        self.assertIs(refine_soft_requirement(None, row, {"31"}), row)
        for changes in (
            {"tier": "hard"},
            {"evidence": []},
            {"min_proficiency_code": 2},
            {"min_value": 1},
            {"adjustment": "edited"},
            {"enabled": False},
            {"label": "对接消费金融公司项目经验优先"},
        ):
            original = row | changes
            self.assertIs(refine_soft_requirement(None, original), original)
        lookup.return_value = [sector, sector | {"concept_code": "S2"}]
        self.assertIs(refine_soft_requirement(None, row), row)

    def test_remove_only_empty_headings_or_generic_assigned_work(self):
        for label in ("【任职要求】", "其他主管安排的基础支持事项"):
            row = sourced("responsibility_scope", label, tier="tag")
            self.assertIsNone(refine_soft_requirement(None, row))
            self.assertIs(refine_soft_requirement(None, row, {"31"}), row)
        row = sourced("responsibility_scope", "按主管安排执行设备巡查", tier="tag")
        self.assertIs(refine_soft_requirement(None, row), row)

    def test_explicit_major_exclusion_requires_direct_evidence(self):
        self.assertFalse(recommendation_criteria([sourced("major", "理科不考虑")]))
        rule = Criterion("理科不考虑", False, "理科", "major_exclusion")
        for name in (
            "必须是理科",
            "不要没有理科经验的人",
            "不排除理科",
            "不要求理科",
            "理科不考虑但数学除外",
        ):
            self.assertIsNone(exclusion_subject("major", name))
        for name, state in [
            ("理科", "gap"),
            ("计算机科学", "unknown"),
            ("理工科", "unknown"),
            ("文科", "unknown"),
        ]:
            item = NS(
                basis="education_record",
                fields=[NS(key="major", value=name)],
                evidence=[
                    ProfileEvidence(
                        resume_id="1",
                        record_id="2",
                        revision=1,
                        source_type="resume_education",
                        snippet=name,
                    )
                ],
            )
            self.assertEqual(match_exclusion(rule, [item], [])[0], state)
        self.assertEqual(match_exclusion(rule, [], [])[0], "unknown")

    def test_excluded_roles_are_active_personal_roles_only(self):
        row = sourced("major", "实习生、幼师、会计、护士 不要")
        self.assertFalse(recommendation_criteria([compile_hard_requirement(row)]))
        rule = Criterion(
            row["label"], False, "实习生、幼师、会计、护士", "experience_exclusion"
        )
        self.assertEqual(
            set(rule.subject.split("、")), {"实习生", "幼师", "会计", "护士"}
        )
        work = NS(
            kind="work",
            historical=False,
            source=NS(
                resume_id="1",
                revision=1,
                source_type="resume_work_experience",
                record_id="3",
                supplement_id=None,
            ),
            employment_type=1,
            position="会计",
            role=None,
            activity=None,
            responsibilities=None,
            start_date=None,
            end_date=None,
            ongoing=True,
        )
        day = date(2026, 1, 15)
        self.assertEqual(match_exclusion(rule, [], [work], as_of=day)[0], "gap")
        work.position = "销售"
        work.employment_type = 3
        self.assertEqual(match_exclusion(rule, [], [work], as_of=day)[0], "gap")
        work.ongoing = False
        self.assertEqual(match_exclusion(rule, [], [work], as_of=day)[0], "unknown")
        raw = sourced("experience", "一律不要外包/乙方经验")
        self.assertFalse(recommendation_criteria([raw]))
        outsourced = Criterion(
            raw["label"],
            False,
            exclusion_subject("experience", raw["label"]),
            "experience_exclusion",
        )
        for statement in (
            "负责外包团队管理",
            "为乙方提供服务",
            "我不是乙方",
            "团队是乙方",
        ):
            work.activity = statement
            self.assertEqual(match_exclusion(outsourced, [], [work])[0], "unknown")
        work.activity = "作为乙方负责交付"
        self.assertEqual(match_exclusion(outsourced, [], [work])[0], "gap")

    def test_majors_remain_alternatives_even_if_more_than_eight(self):
        names = "影视摄影、电影制作、广播电视编导、电影类、影视戏剧文学、导演、编剧、摄影、摄像、影视制作、后期剪辑"
        rule = compiled(sourced("major", names + "、⼴播电视编导等影视相关专业"))
        self.assertEqual(rule.operator, "any")
        self.assertFalse(permits_unknown(rule))
        self.assertLessEqual(len(rule.options), 8)
        self.assertEqual(
            [
                child.subject
                for option in rule.options
                for child in option.options or (option,)
            ],
            names.split("、"),
        )
        self.assertFalse(published_hard_requirement(sourced("major", "无")))

    def test_thresholds_are_local_and_not_total_tenure(self):
        rule = compiled(
            sourced("experience", "客服行业从业经验≥5年，其中团队管理经验≥3年")
        )
        self.assertEqual(rule.operator, "all")
        self.assertEqual(
            [(r.subject, r.years) for r in rule.options],
            [("客服行业", 5), ("客服行业团队管理", 3)],
        )
        rule = compiled(sourced("experience", "2年以上AI/中台产品经理相关经验"))
        self.assertEqual(rule.operator, "any")
        self.assertEqual(
            [(r.subject, r.years) for r in rule.options],
            [("AI产品经理", 2), ("中台产品经理", 2)],
        )
        rule = compiled(
            sourced("experience", "3年及以上废水/污水厂生产主管 / 生产经理同岗经验")
        )
        self.assertEqual(len(rule.options), 4)
        self.assertTrue(
            all("厂生产" in r.subject and r.years == 3 for r in rule.options)
        )
        self.assertEqual(
            compiled(sourced("experience", "两年以上经验")).months_threshold, 24
        )
        self.assertEqual(
            compiled(sourced("experience", "有一年以上销售工作经验要求")).years, 1
        )
        self.assertEqual(
            compiled(sourced("business_domain", "2年以上不动产资产管理")).years, 2
        )

    def test_all_options_keep_stated_grades(self):
        source = sourced("skill", "熟悉景别、构图、运镜、剪辑节奏等影视基础知识")
        rule = compiled(source)
        self.assertEqual(rule.operator, "all")
        self.assertEqual([r.level for r in rule.options], [2] * 4)
        tools = compiled(sourced("tool", "RabbitMQ、Kafka", min_proficiency_code=1))
        self.assertEqual([r.level for r in tools.options], [1, 1])
        self.assertEqual(
            compile_hard_requirement(source | {"evidence": []}, manual=True)["rule"],
            compile_hard_requirement(source)["rule"],
        )

    def test_preserve_manual_disabled_unverifiable_and_unsupported_branches(self):
        entry = sourced("major", "金融、会计相关专业")
        for fields in (
            {"adjustment": {"operation": "added"}},
            {"concept_code": "known"},
            {"enabled": False},
            {"evidence": []},
            {"basis": "inferred"},
        ):
            item = entry | fields
            self.assertIs(compile_hard_requirement(item), item)
        for kind, label in [
            ("experience", "3c数码类1年直播经验或个人能力较为突出"),
            ("experience", "1-3年珠宝销售经验或者奢侈品、中高端设计师品牌零售经验"),
            ("school_tier", "公办学校"),
            ("other", "形象良好"),
            ("experience", "介意外包、乙方等经历"),
        ]:
            row = sourced(kind, label)
            self.assertIs(compile_hard_requirement(row), row)
            self.assertFalse(published_hard_requirement(row))
            if label in (
                "公办学校",
                "1-3年珠宝销售经验或者奢侈品、中高端设计师品牌零售经验",
            ):
                rule = compiled(row)
                self.assertEqual((rule.kind, rule.required), ("verification", False))
            else:
                self.assertFalse(recommendation_criteria([row]))

    @patch("app.dao.job.portrait.reviewed_job_terms", return_value=set())
    @patch("app.dao.job.portrait.read_job_requirements_version")
    def test_history_plan_uses_locks_only_when_publishing_and_does_not_repeat(
        self, read, reviewed
    ):
        conn = MagicMock()
        dao = JobPortraitDAO(conn)
        dao._head = MagicMock(return_value=NS(facts_token="original"))
        dao._profile = MagicMock(
            return_value=NS(
                id=11,
                is_deleted=False,
                state=JobPortraitState.READY,
                change_token="first",
                facts_token="original",
            )
        )
        dao._publish_conditions = MagicMock(return_value={})
        dao._resolve_terms = MagicMock()
        read.side_effect = lambda *args, **kwargs: [
            sourced("major", "金融、经济、财务相关专业")
        ]
        self.assertEqual(dao.recompile_requirements(7, "audit")["status"], "planned")
        conn.execute.assert_not_called()
        dao._publish_conditions.assert_not_called()
        reviewed.return_value = {"31"}
        self.assertEqual(dao.recompile_requirements(7, "audit")["status"], "unchanged")
        reviewed.return_value = set()
        self.assertEqual(
            dao.recompile_requirements(7, "audit", apply=True)["status"], "published"
        )
        self.assertTrue(dao._head.call_args.kwargs["lock"])
        read.side_effect = None
        read.return_value = dao._publish_conditions.call_args.args[3]
        self.assertEqual(
            dao.recompile_requirements(7, "audit", apply=True)["status"], "unchanged"
        )
        dao._publish_conditions.assert_called_once()
