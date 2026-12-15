"""Acceptance tests using synthetic job and candidate evidence only."""

import unittest
from datetime import date
from types import SimpleNamespace

from app.schemas.talent.occupational_facts import (
    OccupationalExperience,
    OccupationalFacts,
)
from app.services.job.portrait.diagnostics import source_notices
from app.services.job.portrait.facts import PortraitOriginal
from app.services.job.portrait.project_scope import (
    project_admissions,
    role_rows,
    scope_requirements,
)
from app.services.job.portrait.workplace import workplace_choice
from app.services.knowledge.school_ownership import school_ownership
from app.services.recommendation.job_fit import compare_criteria
from app.services.recommendation.rules import recommendation_criteria
from app.services.talent.profile.work_proof import employment_proof
from tests.test_job_requirement_recompile import compiled, sourced

DAY = date(2026, 12, 14)
SHOP = "1-3年珠宝销售经验或者奢侈品、中高端设计师品牌零售经验"
LIVE = "3c数码类1年直播经验或个人能力较为突出"
SIDE = "只看甲方经验：电销、电话客服、话务员、客服热线（非金融行业亦可）"
RISK = "简历+电话初筛即核验乙方背景（近1年乙方经验排除）、车贷催收/AB贷/后端催收背景及M1/M2/S1风险"
EMPLOYER = "介意美团、橘朵朵、信盟内催等经历"
DECLARATION = "裸露部位不要有纹身"


def work(title, duties="", number=1, **extra):
    data = {
        "kind": "work",
        "historical": False,
        "position": title,
        "responsibilities": duties,
        "start_date": "2024-01-01",
        "end_date": "2025-02-28",
        "start_precision": 3,
        "end_precision": 3,
        "industries": [],
        "skills": [],
        "source": {
            "resume_id": "1",
            "revision": 1,
            "source_type": "resume_work_experience",
            "record_id": str(number),
            "snippet": title,
        },
    }
    data.update(
        employment_proof({"position_title": title, "responsibilities": duties}, {})
    )
    data.update(extra)
    return OccupationalExperience.model_validate(data)


def result(label, *items, kind="experience", **kwargs):
    rule = compiled(sourced(kind, label, **kwargs))
    profile = SimpleNamespace(
        feature_groups=[],
        occupational_facts=OccupationalFacts(
            experiences=list(items),
            credentials=[],
            industry_durations=[],
            job_intent_options=[],
        ),
    )
    (match,) = compare_criteria(profile, [rule], None, DAY, strict=True)
    assert not match.required and match.tier == "preferred" and match.use_rank
    return "met" if match.state == "supported" and match.evidence else "missing"


class VerificationTests(unittest.TestCase):
    def test_duration_intersection_and_union(self):
        self.assertEqual(result(SHOP, work("珠宝销售")), "met")
        self.assertEqual(result(SHOP, work("奢侈品导购")), "met")
        self.assertEqual(
            result(SHOP, work("珠宝设计师"), work("服装销售", number=2)), "missing"
        )
        self.assertEqual(result(SHOP, work("奢侈品批发销售")), "missing")
        self.assertEqual(result(SHOP, work("珠宝销售", end_date=None)), "missing")
        self.assertEqual(
            result(SHOP, work("珠宝销售", start_precision=1, start_date="2024")),
            "missing",
        )
        self.assertEqual(
            result(
                SHOP,
                work("珠宝销售", start_date="2024-08-01"),
                work("珠宝销售", number=2, start_date="2024-08-01"),
            ),
            "missing",
        )
        self.assertEqual(
            result(SHOP, work("珠宝销售", start_date="2018-01-01")), "missing"
        )
        self.assertEqual(result(SHOP, work("珠宝销售", historical=True)), "missing")

    def test_sector_alternatives_must_each_satisfy_duration(self):
        self.assertEqual(result(SHOP, work("珠宝销售系统开发")), "missing")
        self.assertEqual(
            result(
                SHOP,
                work("奢侈品导购", start_date="2024-08-01"),
                work("高端设计师品牌零售", number=2, end_date="2024-06-30"),
            ),
            "missing",
        )
        for duration in ["1—3年", "1年以上"]:
            text = duration + "商业地产、写字楼或购物中心招商运营经验"
            self.assertEqual(result(text, work("写字楼招商运营")), "met")
            self.assertEqual(
                result(text, work("写字楼销售"), work("招商运营", number=2)), "missing"
            )

    def test_admission_is_not_inferred_from_school_ownership(self):
        rows = project_admissions(
            PortraitOriginal(
                5,
                "input_text",
                "硬性要求\\t公办学校，统招本科，学信网可查".replace("\\t", "\t"),
            )
        )
        self.assertEqual([r["label"] for r in rows], ["公办学校", "统招本科"])
        self.assertEqual(
            project_admissions(
                PortraitOriginal(5, "input_text", "加分项 公办学校，统招本科")
            ),
            (),
        )
        self.assertEqual(
            result("统招本科", kind="education_mode", evidence=rows[1]["evidence"]),
            "missing",
        )
        self.assertEqual(
            result("调剂员正式 中药房、代煎中心相关经验", work("代煎中心文员")),
            "missing",
        )
        self.assertEqual(
            result("调剂员正式 中药房、代煎中心相关经验", work("中药房实习药师")),
            "missing",
        )

    def test_unverifiable_or_ambiguous_clauses_are_source_only(self):
        for text in [
            LIVE,
            RISK,
            EMPLOYER,
            DECLARATION,
            "1—3年以上商业地产、写字楼或购物中心招商运营经验",
            "试岗3天",
            "个人沟通表达以及明确的职业规划",
            "形象良好",
        ]:
            for kind in ("other", "experience"):
                with self.subTest(text=text, kind=kind):
                    self.assertEqual(recommendation_criteria([sourced(kind, text)]), [])

    def test_principal_scope(self):
        self.assertEqual(result(SIDE, work("电话客服", "作为甲方自营客服")), "met")
        self.assertEqual(
            result(SIDE, work("客服", "服务于甲方电话客服团队")), "missing"
        )
        self.assertEqual(
            result(SIDE, work("销售", "作为甲方团队"), work("话务员", number=2)),
            "missing",
        )
        self.assertEqual(
            result(SIDE, work("电话客服", "作为甲方团队。作为乙方客服")), "missing"
        )

    def test_operational_role_and_project_scope(self):
        self.assertEqual(
            result(
                "之前做纯管理的不要", work("主管", "负责拣货团队管理"), kind="other"
            ),
            "missing",
        )
        self.assertEqual(
            result("之前做纯管理的不要", work("主管", "本人参与理货"), kind="other"),
            "met",
        )
        self.assertEqual(
            result(
                "调剂员正式 中药房、代煎中心相关经验", work("中药师", "负责中药房调剂")
            ),
            "met",
        )
        self.assertEqual(
            result(
                "调剂员正式 中药房、代煎中心相关经验", work("学生", "中药房调剂课程")
            ),
            "missing",
        )
        self.assertEqual(
            result(
                "店长：家装旧改、局改施工管理经验", work("门店店长", "负责家装施工管理")
            ),
            "missing",
        )
        self.assertEqual(
            result(
                "店长：家装旧改、局改施工管理经验", work("店长", "负责家装旧改施工管理")
            ),
            "met",
        )
        self.assertEqual(
            result(
                "设计师：家装旧改、局改toc设计经验",
                work("设计师", "负责业主家装旧改方案设计"),
            ),
            "met",
        )

    def test_school_identity_and_evidence(self):
        self.assertEqual(
            school_ownership("4111010001", "北京大学")["ownership"], "公办"
        )
        self.assertFalse(school_ownership("4111010001", "北京大学某学院"))
        self.assertFalse(school_ownership("", "北京大学"))
        self.assertEqual(result("公办学校", kind="school_tier"), "missing")

    def test_role_heading_is_pinned_and_shared_rows_stay(self):
        source = PortraitOriginal(
            5,
            "input_text",
            "硬性要求\\t店长：家装旧改、局改施工管理经验，门店管理经验\\n设计师：家装旧改、局改toc设计经验".replace(
                "\\t", "\t"
            ).replace("\\n", "\n"),
        )
        excluded, selected = role_rows("设计师", source)
        self.assertEqual(excluded, {1: 5})
        self.assertEqual(selected[0]["evidence"][0]["line_no"], 2)
        other = {
            "tier": "hard",
            "label": "门店管理经验",
            "evidence": [
                {"source_table": "job_parse_snapshot", "line_no": 1, "source_id": "5"}
            ],
        }
        common = sourced("experience", "汽车直播")
        self.assertEqual(
            scope_requirements([other, common], excluded, selected), [common, *selected]
        )
        self.assertEqual(role_rows("其他岗位", source), ({}, ()))
        self.assertEqual(role_rows("门店店长", source)[0], {2: 5})

    def test_conflicts_and_legacy_city(self):
        alerts = list(
            source_notices(
                {"input_text": "硬性要求\t试岗3天\n试岗期\t关"},
                {"work_content": []},
                [],
            )
        )
        self.assertEqual(alerts[0]["lines"], [1, 2])
        row = {
            "kind": "current_location",
            "tier": "hard",
            "evidence": [{"source_table": "job_work_address"}],
            "rule": {
                "operator": "any",
                "terms": [
                    {"kind": k, "label": "成都"}
                    for k in ("expected_city", "current_location")
                ],
            },
        }
        for source in (row, row | {"adjustment": {"operation": "added"}}):
            choice = workplace_choice([source])
            self.assertEqual(choice["label"], "成都")
            self.assertEqual(
                [t["kind"] for t in choice["rule"]["terms"]],
                ["current_location", "expected_city"],
            )
